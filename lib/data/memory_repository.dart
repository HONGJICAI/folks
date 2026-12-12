/// 内存里的完整数据 + 全部业务规则（家族关系、删人清引用、父母性别收敛…）。
///
/// - [FakeRepository]：在它上面灌示例数据，不落盘（内置示例 / 测试）。
/// - [SqliteRepository]：启动时从库里整份读进来，每次改动后由 [persist] 把变化写回库。
///
/// 个人数据量小（几百人、几千条回忆），整份放内存读最快、规则也只写一遍。
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/balance.dart';
import '../models/event.dart';
import '../models/person.dart';
import '../util/person_match.dart';
import 'repository.dart';

/// 暴露 notifyListeners 的小通知器（ChangeNotifier 的该方法是 protected）。
class _ChangeBus extends ChangeNotifier {
  void ping() => notifyListeners();
}

class MemoryRepository implements FolksRepository {
  final _ChangeBus _bus = _ChangeBus();

  @protected
  final Map<int, Person> persons = {};
  @protected
  final Map<int, Event> events = {};
  @protected
  int personSeq = 0;
  @protected
  int eventSeq = 0;

  @override
  Listenable get changes => _bus;

  @protected
  int get nextPersonId => ++personSeq;
  @protected
  int get nextEventId => ++eventSeq;

  @protected
  Person put(Person p) => persons[p.id] = p;
  @protected
  Event putEvent(Event e) => events[e.id] = e;

  /// 双向设配偶（不解除旧配偶；只给灌数据用）。
  @protected
  void link(int aId, int bId) {
    final a = persons[aId];
    final b = persons[bId];
    if (a != null) persons[aId] = a.copyWith(spouseId: bId);
    if (b != null) persons[bId] = b.copyWith(spouseId: aId);
  }

  /// 把这次改动落盘。内存版什么都不做；SQLite 版在这里写库。
  @protected
  Future<void> persist() async {}

  /// 每次写操作的收尾：收敛父母性别 → 落盘 → 通知界面刷新。
  @protected
  Future<void> commit({bool notify = true}) async {
    _enforceParentGenders();
    _enforceLists();
    await persist();
    if (notify) _bus.ping();
  }

  /// 灌示例数据后的同步收尾（不落盘）。
  @protected
  void settle() {
    _enforceParentGenders();
    _enforceLists();
    _bus.ping();
  }

  /// 不变量：被引用为父亲者必为男、被引用为母亲者必为女
  /// （设计上"父/母角色决定性别"）。任何改动后调用 [_notify] 自动收敛。
  void _enforceParentGenders() {
    final fatherIds = <int>{};
    final motherIds = <int>{};
    for (final p in persons.values) {
      if (p.fatherId != null) fatherIds.add(p.fatherId!);
      if (p.motherId != null) motherIds.add(p.motherId!);
    }
    for (final id in fatherIds) {
      final p = persons[id];
      if (p != null && p.gender != Gender.male) {
        persons[id] = p.copyWith(gender: Gender.male);
      }
    }
    for (final id in motherIds) {
      final p = persons[id];
      if (p != null && p.gender != Gender.female) {
        persons[id] = p.copyWith(gender: Gender.female);
      }
    }
  }

  /// 不变量：
  /// - 和家人有亲属关系（父 / 母 / 配偶 / 子女）的人也是家人：朋友成了配偶，
  ///   连上的那一刻就进家族；她那边已经连着的父母（姻亲）也跟着进来。
  /// - 「家人」「圈子」至少一个：都没有的当作圈子。
  void _enforceLists() {
    final neighbors = <int, List<int>>{};
    void edge(int a, int? b) {
      if (b == null || !persons.containsKey(b)) return;
      neighbors.putIfAbsent(a, () => []).add(b);
      neighbors.putIfAbsent(b, () => []).add(a);
    }

    for (final p in persons.values) {
      edge(p.id, p.fatherId);
      edge(p.id, p.motherId);
      edge(p.id, p.spouseId);
    }
    final queue = [
      for (final p in persons.values)
        if (p.inFamily) p.id
    ];
    while (queue.isNotEmpty) {
      for (final n in neighbors[queue.removeLast()] ?? const <int>[]) {
        final p = persons[n]!;
        if (p.inFamily) continue;
        persons[n] = p.copyWith(inFamily: true);
        queue.add(n);
      }
    }
    for (final p in persons.values.toList()) {
      if (!p.inFamily && !p.inCircle) persons[p.id] = p.copyWith(inCircle: true);
    }
  }

  // ============ 人物 ============

  @override
  Future<List<Person>> getAllPersons() async => persons.values.toList();

  @override
  Future<Person?> getPerson(int id) async => persons[id];

  @override
  Future<List<Person>> getPersonsByGroup(PersonGroup group) async =>
      persons.values.where((p) => p.inGroup(group)).toList();

  @override
  Future<List<Person>> searchPersons(String query) async {
    if (query.trim().isEmpty) return getAllPersons();
    // 名字 / 真名 / 称呼 / 标签，支持拼音全拼、首字母（见 personMatches）。
    return persons.values.where((p) => personMatches(p, query)).toList();
  }

  @override
  Future<Person> addPerson(Person person) async {
    final created = person.copyWith(id: nextPersonId);
    persons[created.id] = created;
    await commit();
    return created;
  }

  @override
  Future<void> updatePerson(Person person) async {
    persons[person.id] = person;
    await commit();
  }

  @override
  Future<void> deletePerson(int id) async {
    if (persons[id]?.isSelf ?? false) return; // "我"是固定成员，不可删除
    persons.remove(id);
    // 清理引用：子女的父母指向、配偶指向。
    for (final p in persons.values.toList()) {
      persons[p.id] = p.copyWith(
        fatherId: p.fatherId == id ? null : p.fatherId,
        motherId: p.motherId == id ? null : p.motherId,
        spouseId: p.spouseId == id ? null : p.spouseId,
      );
    }
    // 从事件绑定中移除（按设计：解绑，不删除 event —— 留住共同回忆）。
    for (final e in events.values.toList()) {
      if (e.boundPersonIds.contains(id)) {
        events[e.id] = e.copyWith(
          boundPersonIds: e.boundPersonIds.where((x) => x != id).toList(),
        );
      }
    }
    await commit();
  }

  // ============ 家族 ============

  @override
  Future<List<Person>> getChildren(int parentId) async => persons.values
      .where((p) => p.fatherId == parentId || p.motherId == parentId)
      .toList();

  @override
  Future<void> setParent(int childId, int parentId,
      {required bool asFather}) async {
    final child = persons[childId];
    if (child == null || persons[parentId] == null) return;
    persons[childId] = asFather
        ? child.copyWith(fatherId: parentId)
        : child.copyWith(motherId: parentId);
    await commit(); // 强制父/母性别收敛
    await linkCoParentsIfUnset(childId); // 父母由此双全且都未婚配 → 自动成对
  }

  @override
  Future<void> linkChild(int parentId, int childId,
      {required bool parentIsFather}) async {
    final child = persons[childId];
    final parent = persons[parentId];
    if (child == null || parent == null) return;
    // 把孩子挂到这位家长（按父/母槽）。
    var updated = parentIsFather
        ? child.copyWith(fatherId: parentId)
        : child.copyWith(motherId: parentId);
    // 家长的配偶 = 另一位家长：仅补到孩子的空位，不覆盖已有家长。
    final coParentId = parent.spouseId;
    if (coParentId != null) {
      if (parentIsFather && updated.motherId == null) {
        updated = updated.copyWith(motherId: coParentId);
      } else if (!parentIsFather && updated.fatherId == null) {
        updated = updated.copyWith(fatherId: coParentId);
      }
    }
    persons[childId] = updated;
    await commit();
  }

  @override
  Future<void> setSpouse(int aId, int bId) async {
    if (persons[aId] == null || persons[bId] == null) return;
    // 先解除双方各自的旧配偶（若不是对方），避免留下单向悬挂指针。
    _unlinkSpouse(aId, keep: bId);
    _unlinkSpouse(bId, keep: aId);
    persons[aId] = persons[aId]!.copyWith(spouseId: bId);
    persons[bId] = persons[bId]!.copyWith(spouseId: aId);
    await commit();
  }

  @override
  Future<void> clearSpouse(int personId) async {
    _unlinkSpouse(personId);
    await commit();
  }

  @override
  Future<void> linkCoParentsIfUnset(int childId) async {
    final c = persons[childId];
    final fid = c?.fatherId;
    final mid = c?.motherId;
    if (fid == null || mid == null) return; // 父母未双全
    final f = persons[fid];
    final m = persons[mid];
    if (f == null || m == null) return;
    if (f.spouseId != null || m.spouseId != null) return; // 任一方已有配偶则不动
    await setSpouse(fid, mid); // setSpouse 内部已 _notify
  }

  /// 解除 [personId] 的配偶关系（双向清干净）。
  /// [keep]：若其当前配偶正是 keep，则跳过（用于"改成同一个人"的幂等场景）。
  void _unlinkSpouse(int personId, {int? keep}) {
    final p = persons[personId];
    if (p == null) return;
    final old = p.spouseId;
    if (old == null || old == keep) return;
    final partner = persons[old];
    if (partner != null && partner.spouseId == personId) {
      persons[old] = partner.copyWith(spouseId: null); // 清对方回指
    }
    persons[personId] = p.copyWith(spouseId: null);
  }

  @override
  Future<void> setBloodPrimary(int personId) async {
    final p = persons[personId];
    if (p == null) return;
    persons[personId] = p.copyWith(marriedIn: false);
    final spouseId = p.spouseId;
    if (spouseId != null && persons[spouseId] != null) {
      persons[spouseId] = persons[spouseId]!.copyWith(marriedIn: true);
    }
    // 不发全局通知：主副对调只是局部展示重排，刷新方式交给调用方
    // （列表行乐观就地更新；树视图自己显式 reload）。
    await commit(notify: false);
  }

  @override
  Future<void> replaceAll(List<Person> people, List<Event> evts) async {
    persons
      ..clear()
      ..addEntries(people.map((p) => MapEntry(p.id, p)));
    events
      ..clear()
      ..addEntries(evts.map((e) => MapEntry(e.id, e)));
    personSeq = persons.keys.fold(personSeq, math.max);
    eventSeq = events.keys.fold(eventSeq, math.max);
    await commit();
  }

  @override
  Future<void> clearAll({required String selfName}) async {
    persons.clear();
    events.clear();
    personSeq = 0;
    eventSeq = 0;
    final me = Person(
      id: nextPersonId,
      name: selfName,
      isSelf: true,
    );
    persons[me.id] = me;
    await commit();
  }


  @override
  Future<void> setSelf(int personId) async {
    if (persons[personId] == null) return;
    for (final p in persons.values.toList()) {
      final shouldBe = p.id == personId;
      if (p.isSelf != shouldBe) {
        persons[p.id] = p.copyWith(isSelf: shouldBe);
      }
    }
    await commit();
  }

  // ============ 圈子 ============

  @override
  Future<List<String>> getAllTags() async {
    final set = <String>{};
    for (final p in persons.values) {
      set.addAll(p.tags);
    }
    return set.toList()..sort();
  }

  @override
  Future<List<Person>> getPersonsByTag(String tag) async =>
      persons.values.where((p) => p.tags.contains(tag)).toList();

  // ============ 事件 ============

  @override
  Future<List<Event>> getAllEvents() async =>
      events.values.toList()..sort((a, b) => b.occurDate.compareTo(a.occurDate));

  @override
  Future<Event?> getEvent(int id) async => events[id];

  @override
  Future<List<String>> getAllEventTags() async {
    final set = <String>{};
    for (final e in events.values) {
      set.addAll(e.tags);
    }
    return set.toList()..sort();
  }

  @override
  Future<List<Event>> searchEvents(String query) async {
    final q = query.trim().toLowerCase();
    final all = events.values.toList()
      ..sort((a, b) => b.occurDate.compareTo(a.occurDate));
    if (q.isEmpty) return all;
    return all.where((e) {
      return e.title.toLowerCase().contains(q) ||
          (e.detail?.toLowerCase().contains(q) ?? false) ||
          e.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  @override
  Future<List<Event>> getEventsByPerson(int personId) async => events.values
      .where((e) => e.boundPersonIds.contains(personId))
      .toList()
    ..sort((a, b) => b.occurDate.compareTo(a.occurDate));

  @override
  Future<Event> addEvent(Event event) async {
    final created = event.copyWith(id: nextEventId);
    events[created.id] = created;
    await commit();
    return created;
  }

  @override
  Future<void> updateEvent(Event event) async {
    events[event.id] = event;
    await commit();
  }

  @override
  Future<void> deleteEvent(int id) async {
    events.remove(id);
    await commit();
  }

  // ============ 差额清算 ============

  @override
  Future<PersonBalance> getBalanceWith(int personId) async {
    var income = 0.0;
    var expense = 0.0;
    for (final e in events.values) {
      if (!e.isMoney || !e.boundPersonIds.contains(personId)) continue;
      if (e.direction == MoneyDirection.income) {
        income += e.amount ?? 0;
      } else if (e.direction == MoneyDirection.expense) {
        expense += e.amount ?? 0;
      }
    }
    return PersonBalance(totalIncome: income, totalExpense: expense);
  }
}
