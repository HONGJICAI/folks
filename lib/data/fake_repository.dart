/// 内存版假数据实现 —— 给 UI 先行开发用。
///
/// 数据写死在内存里，App 重启即重置；不依赖 SQLite / 任何 IO。
/// 替换为真实数据库时，只需另写一个 implements [FolksRepository] 的类。
library;

import 'package:flutter/foundation.dart';
import 'package:lunar/lunar.dart';

import '../models/balance.dart';
import '../models/event.dart';
import '../models/person.dart';
import '../util/person_match.dart';
import 'repository.dart';

/// 暴露 notifyListeners 的小通知器（ChangeNotifier 的该方法是 protected）。
class _ChangeBus extends ChangeNotifier {
  void ping() => notifyListeners();
}

class FakeRepository implements FolksRepository {
  /// 示例「小家庭」：三代、几位朋友、几条回忆。
  FakeRepository() {
    _seed();
  }

  /// 空的（新用户第一次打开）：连"我"都没有，先走欢迎页。
  FakeRepository.empty();

  /// 示例「大家族」：见 [loadSampleFamily]。
  FakeRepository.large() {
    loadSampleFamily(); // 内部没有 await，构造时同步灌好
  }

  final _ChangeBus _bus = _ChangeBus();
  final Map<int, Person> _persons = {};
  final Map<int, Event> _events = {};
  int _personSeq = 0;
  int _eventSeq = 0;

  @override
  Listenable get changes => _bus;

  int get _nextPersonId => ++_personSeq;
  int get _nextEventId => ++_eventSeq;

  // ---- 样例数据：一个有树结构的家族 + 几个圈子朋友 + 回忆/账目 ----
  void _seed() {
    // 家族：爷爷奶奶 - 爸妈/姑姑姑父 - 我/大表姐 - 表侄。全部连通，称呼自动推算；
    // 大表姐/表姐夫/表侄保留手填称呼，演示"家里另有叫法"的覆盖。
    final me = _put(Person(
      id: _nextPersonId,
      name: '我',
      gender: Gender.male,
      birthDate: DateTime(1995, 6, 1),
      group: PersonGroup.family,
      isSelf: true, // 锚点：家族树以"我"为水平中点
    ));
    final grandpa = _put(Person(
      id: _nextPersonId,
      name: '张守义',
      gender: Gender.male,
      birthDate: DateTime(1942),
      birthPrecision: BirthPrecision.year,
      group: PersonGroup.family,
    ));
    final grandma = _put(Person(
      id: _nextPersonId,
      name: '刘桂兰',
      gender: Gender.female,
      // 老人家过农历生日：出生日期按"农历生日约八天后"倒推，首页能看到「农历生日」提醒；
      // 公历生日在别的日子，详情页两个都显示。
      birthDate: _bornOnLunarDayOf(1944, DateTime.now().add(const Duration(days: 8))),
      group: PersonGroup.family,
      marriedIn: true,
    ));
    _link(grandpa.id, grandma.id);
    final dad = _put(Person(
      id: _nextPersonId,
      fatherId: grandpa.id,
      motherId: grandma.id,
      name: '张建国',
      gender: Gender.male,
      birthDate: DateTime(1968),
      birthPrecision: BirthPrecision.year, // 只知年份：算年龄、不进生日提醒
      group: PersonGroup.family,
    ));
    final mom = _put(Person(
      id: _nextPersonId,
      name: '李秀兰',
      gender: Gender.female,
      birthDate: DateTime(1970, 9, 20),
      group: PersonGroup.family,
    ));
    _persons[me.id] = me.copyWith(fatherId: dad.id, motherId: mom.id);
    _link(dad.id, mom.id); // 父母互为配偶

    // 结婚纪念日设为"约十天后"（相对当前日期，保证「近期提醒」能演示纪念日）。
    final wed = DateTime.now().add(const Duration(days: 10));
    final aunt = _put(Person(
      id: _nextPersonId,
      name: '张建英',
      gender: Gender.female,
      birthDate: DateTime(1966, 4, 3), // 比爸爸大：姑姑不分长幼，称呼都是"姑姑"
      group: PersonGroup.family,
      fatherId: grandpa.id,
      motherId: grandma.id,
    ));
    final auntHusband = _put(Person(
      id: _nextPersonId,
      name: '王志明',
      gender: Gender.male,
      birthDate: DateTime(1964),
      birthPrecision: BirthPrecision.year,
      group: PersonGroup.family,
      marriedIn: true,
    ));
    _link(aunt.id, auntHusband.id);
    final cousin = _put(Person(
      id: _nextPersonId,
      fatherId: auntHusband.id,
      motherId: aunt.id,
      name: '王丽',
      gender: Gender.female,
      birthDate: DateTime(1992, 11, 5),
      customAppellation: '大表姐',
      group: PersonGroup.family,
      photoPath: 'https://picsum.photos/seed/folks-wangli/200/200',
      anniversaries: [
        Anniversary(label: '结婚纪念日', date: DateTime(2021, wed.month, wed.day)),
      ],
    ));
    final cousinHusband = _put(Person(
      id: _nextPersonId,
      name: '赵强',
      gender: Gender.male,
      birthDate: DateTime(1990, 1, 8),
      customAppellation: '表姐夫',
      group: PersonGroup.family,
      marriedIn: true, // 姻亲（嫁娶进来的）：大表姐才是血亲，故表姐夫为副位
    ));
    _link(cousin.id, cousinHusband.id);

    final grandNephew = _put(Person(
      id: _nextPersonId,
      name: '狗蛋',
      realName: '赵狗蛋', // 演示选填真名
      gender: Gender.male,
      birthDate: DateTime(2018, 4, 18),
      customAppellation: '表侄',
      group: PersonGroup.family,
      fatherId: cousinHusband.id,
      motherId: cousin.id,
    ));

    // 圈子：朋友（平面 + 标签）
    final laochen = _put(Person(
      id: _nextPersonId,
      name: '陈晓明',
      gender: Gender.male,
      birthDate: DateTime(1995, 2, 14),
      group: PersonGroup.circle,
      email: 'laochen@example.com',
      photoPath: 'https://picsum.photos/seed/folks-laochen/200/200',
      tags: ['大学室友', '骑行搭子'],
    ));
    // 朋友的家人也记在圈子里：不打标签 → 列表里缩进挂在陈晓明名下，
    // 首页提醒也注明"陈晓明的配偶"。生日设在约十天后，保证提醒里看得到。
    final wifeBirthday = DateTime.now().add(const Duration(days: 10));
    final laochenWife = _put(Person(
      id: _nextPersonId,
      name: '王晓雯',
      gender: Gender.female,
      birthDate: DateTime(1996, wifeBirthday.month, wifeBirthday.day),
      group: PersonGroup.circle,
    ));
    _link(laochen.id, laochenWife.id);
    _put(Person(
      id: _nextPersonId,
      name: '豆豆',
      gender: Gender.male,
      birthDate: DateTime(2022, 10),
      birthPrecision: BirthPrecision.yearMonth, // 只记得年月：算年龄、不进生日提醒
      group: PersonGroup.circle,
      fatherId: laochen.id,
      motherId: laochenWife.id,
    ));
    // 生日设为"约一周后"（相对当前日期，保证「近期生日」区始终有可演示项）。
    final soon = DateTime.now().add(const Duration(days: 6));
    _put(Person(
      id: _nextPersonId,
      name: '林婷',
      gender: Gender.female,
      birthDate: DateTime(1996, soon.month, soon.day),
      group: PersonGroup.circle,
      tags: ['前公司同事'],
    ));

    // 回忆 / 人情往来：与大表姐(id=cousin.id)的金钱往来 + 一次共同经历
    _put2(Event(
      id: _nextEventId,
      type: EventType.material,
      title: '大表姐结婚随礼',
      occurDate: DateTime(2021, 10, 2),
      direction: MoneyDirection.expense,
      amount: 5000,
      boundPersonIds: [cousin.id, cousinHusband.id],
      detail: '婚礼在老家办的，随了 5000。',
      tags: const ['婚礼'],
      photoPaths: ['https://picsum.photos/seed/folks-wedding/400/400'],
    ));
    _put2(Event(
      id: _nextEventId,
      type: EventType.material,
      title: '我生日表姐回礼',
      occurDate: DateTime(2022, 6, 1),
      direction: MoneyDirection.income,
      amount: 3000,
      boundPersonIds: [cousin.id],
    ));
    _put2(Event(
      id: _nextEventId,
      type: EventType.experience,
      title: '两家自驾去迪士尼',
      occurDate: DateTime(2023, 5, 1),
      boundPersonIds: [cousin.id, cousinHusband.id],
      detail: '小辈狗蛋很喜欢，玩了一整天。',
      tags: const ['旅行', '迪士尼'],
      photoPaths: const [
        'https://picsum.photos/seed/folks-trip1/400/400',
        'https://picsum.photos/seed/folks-trip2/400/400',
        'https://picsum.photos/seed/folks-trip3/400/400',
      ],
    ));
    _put2(Event(
      id: _nextEventId,
      type: EventType.milestone,
      title: '狗蛋今天上小学',
      occurDate: DateTime(2024, 9, 1),
      boundPersonIds: [grandNephew.id], // 绑到狗蛋
    ));
    // 实物礼物（物质往来但不填金额）：只记送/收，不计入金钱差额。
    _put2(Event(
      id: _nextEventId,
      type: EventType.material,
      title: '给狗蛋买的乐高',
      occurDate: DateTime(2023, 4, 18),
      direction: MoneyDirection.expense,
      boundPersonIds: [grandNephew.id],
      detail: '生日礼物，他很喜欢。',
      tags: const ['生日'],
    ));
    _put2(Event(
      id: _nextEventId,
      type: EventType.material,
      title: '表姐回赠的土特产',
      occurDate: DateTime(2023, 2, 10),
      direction: MoneyDirection.income,
      boundPersonIds: [cousin.id],
    ));
  }

  /// 不变量：被引用为父亲者必为男、被引用为母亲者必为女
  /// （设计上"父/母角色决定性别"）。任何改动后调用 [_notify] 自动收敛。
  void _enforceParentGenders() {
    final fatherIds = <int>{};
    final motherIds = <int>{};
    for (final p in _persons.values) {
      if (p.fatherId != null) fatherIds.add(p.fatherId!);
      if (p.motherId != null) motherIds.add(p.motherId!);
    }
    for (final id in fatherIds) {
      final p = _persons[id];
      if (p != null && p.gender != Gender.male) {
        _persons[id] = p.copyWith(gender: Gender.male);
      }
    }
    for (final id in motherIds) {
      final p = _persons[id];
      if (p != null && p.gender != Gender.female) {
        _persons[id] = p.copyWith(gender: Gender.female);
      }
    }
  }

  /// 通知前先收敛父母性别不变量，保证所有写入路径都一致。
  void _notify() {
    _enforceParentGenders();
    _bus.ping();
  }

  Person _put(Person p) {
    _persons[p.id] = p;
    return p;
  }

  Event _put2(Event e) {
    _events[e.id] = e;
    return e;
  }

  // ============ 人物 ============

  @override
  Future<List<Person>> getAllPersons() async => _persons.values.toList();

  @override
  Future<Person?> getPerson(int id) async => _persons[id];

  @override
  Future<List<Person>> getPersonsByGroup(PersonGroup group) async =>
      _persons.values.where((p) => p.group == group).toList();

  @override
  Future<List<Person>> searchPersons(String query) async {
    if (query.trim().isEmpty) return getAllPersons();
    // 名字 / 真名 / 称呼 / 标签，支持拼音全拼、首字母（见 personMatches）。
    return _persons.values.where((p) => personMatches(p, query)).toList();
  }

  @override
  Future<Person> addPerson(Person person) async {
    final created = person.copyWith(id: _nextPersonId);
    _persons[created.id] = created;
    _notify();
    return created;
  }

  @override
  Future<void> updatePerson(Person person) async {
    _persons[person.id] = person;
    _notify();
  }

  @override
  Future<void> deletePerson(int id) async {
    if (_persons[id]?.isSelf ?? false) return; // "我"是固定成员，不可删除
    _persons.remove(id);
    // 清理引用：子女的父母指向、配偶指向。
    for (final p in _persons.values.toList()) {
      _persons[p.id] = p.copyWith(
        fatherId: p.fatherId == id ? null : p.fatherId,
        motherId: p.motherId == id ? null : p.motherId,
        spouseId: p.spouseId == id ? null : p.spouseId,
      );
    }
    // 从事件绑定中移除（按设计：解绑，不删除 event —— 留住共同回忆）。
    for (final e in _events.values.toList()) {
      if (e.boundPersonIds.contains(id)) {
        _events[e.id] = e.copyWith(
          boundPersonIds: e.boundPersonIds.where((x) => x != id).toList(),
        );
      }
    }
    _notify();
  }

  // ============ 家族 ============

  @override
  Future<List<Person>> getChildren(int parentId) async => _persons.values
      .where((p) => p.fatherId == parentId || p.motherId == parentId)
      .toList();

  @override
  Future<void> setParent(int childId, int parentId,
      {required bool asFather}) async {
    final child = _persons[childId];
    if (child == null || _persons[parentId] == null) return;
    _persons[childId] = asFather
        ? child.copyWith(fatherId: parentId)
        : child.copyWith(motherId: parentId);
    _notify(); // 强制父/母性别收敛
    await linkCoParentsIfUnset(childId); // 父母由此双全且都未婚配 → 自动成对
  }

  @override
  Future<void> linkChild(int parentId, int childId,
      {required bool parentIsFather}) async {
    final child = _persons[childId];
    final parent = _persons[parentId];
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
    _persons[childId] = updated;
    _notify();
  }

  @override
  Future<void> setSpouse(int aId, int bId) async {
    if (_persons[aId] == null || _persons[bId] == null) return;
    // 先解除双方各自的旧配偶（若不是对方），避免留下单向悬挂指针。
    _unlinkSpouse(aId, keep: bId);
    _unlinkSpouse(bId, keep: aId);
    _persons[aId] = _persons[aId]!.copyWith(spouseId: bId);
    _persons[bId] = _persons[bId]!.copyWith(spouseId: aId);
    _notify();
  }

  @override
  Future<void> clearSpouse(int personId) async {
    _unlinkSpouse(personId);
    _notify();
  }

  @override
  Future<void> linkCoParentsIfUnset(int childId) async {
    final c = _persons[childId];
    final fid = c?.fatherId;
    final mid = c?.motherId;
    if (fid == null || mid == null) return; // 父母未双全
    final f = _persons[fid];
    final m = _persons[mid];
    if (f == null || m == null) return;
    if (f.spouseId != null || m.spouseId != null) return; // 任一方已有配偶则不动
    await setSpouse(fid, mid); // setSpouse 内部已 _notify
  }

  /// 解除 [personId] 的配偶关系（双向清干净）。
  /// [keep]：若其当前配偶正是 keep，则跳过（用于"改成同一个人"的幂等场景）。
  void _unlinkSpouse(int personId, {int? keep}) {
    final p = _persons[personId];
    if (p == null) return;
    final old = p.spouseId;
    if (old == null || old == keep) return;
    final partner = _persons[old];
    if (partner != null && partner.spouseId == personId) {
      _persons[old] = partner.copyWith(spouseId: null); // 清对方回指
    }
    _persons[personId] = p.copyWith(spouseId: null);
  }

  @override
  Future<void> setBloodPrimary(int personId) async {
    final p = _persons[personId];
    if (p == null) return;
    _persons[personId] = p.copyWith(marriedIn: false);
    final spouseId = p.spouseId;
    if (spouseId != null && _persons[spouseId] != null) {
      _persons[spouseId] = _persons[spouseId]!.copyWith(marriedIn: true);
    }
    // 不发全局通知：主副对调只是局部展示重排，刷新方式交给调用方
    // （列表行乐观就地更新；树视图自己显式 reload）。
  }

  @override
  Future<void> clearAll({required String selfName}) async {
    _persons.clear();
    _events.clear();
    _personSeq = 0;
    _eventSeq = 0;
    final me = Person(
      id: _nextPersonId,
      name: selfName,
      group: PersonGroup.family,
      isSelf: true,
    );
    _persons[me.id] = me;
    _notify();
  }

  /// 复杂样例家族的「角色 → id」对照（名字是真名，测试/调试按角色找人）。
  static const Map<String, int> sampleFamilyRoles = {
    '太爷爷': 1,
    '太奶奶': 2,
    '爷爷': 3,
    '奶奶': 4,
    '爸': 5,
    '大伯': 6,
    '姑姑': 7,
    '大伯母': 8,
    '姑父': 9,
    '堂哥': 10,
    '外公': 11,
    '外婆': 12,
    '妈': 13,
    '舅舅': 14,
    '舅妈': 15,
    '表妹': 16,
    '我': 17,
    '爱人': 18,
    '岳父': 19,
    '岳母': 20,
    '儿子': 21,
    '女儿': 22,
    '亲家爷爷': 23,
    '亲家奶奶': 24,
    '爱人大伯': 25,
    '爱人大伯母': 26,
    '爱人堂姐': 27,
    '亲家外公': 28,
    '亲家外婆': 29,
    '爱人姨妈': 30,
    '爱人姨父': 31,
    '爱人表弟': 32,
    '小舅子': 33,
    '小舅子媳妇': 34,
    '内侄': 35,
    '弟弟': 36,
    '弟媳': 37,
    '侄女': 38,
    '堂嫂': 39,
    '堂侄': 40,
  };

  /// 清空后灌入复杂样例家族（五代、双方祖辈、旁系、缺生日、农历边界……）+ 一圈朋友。
  Future<void> loadSampleFamily() async {
    _persons.clear();
    _events.clear();
    _eventSeq = 0;
    // 名字一律用真名（称呼由 kinship 自动推算）；各人角色见 [sampleFamilyRoles]。
    // 四代、父母双方祖辈齐全、父亲是三兄妹的老二、有姻亲与旁系、女儿缺生日；
    // 爱人那边同样完整（双方祖辈 + 旁系 + 弟弟一家），我也有弟弟一家。
    const fam = PersonGroup.family;
    final people = <Person>[
      // 太祖辈（测"向上开到底"）
      Person(id: 1, name: '张德福', gender: Gender.male, birthDate: DateTime(1920), spouseId: 2, group: fam),
      Person(id: 2, name: '刘桂芝', gender: Gender.female, birthDate: DateTime(1925), spouseId: 1, marriedIn: true, group: fam),
      // 祖辈（父系）
      Person(id: 3, name: '张志刚', gender: Gender.male, birthDate: DateTime(1948, 10, 2), fatherId: 1, motherId: 2, spouseId: 4, group: fam),
      // 农历边界：孙秀英生在闰七月（今后多数年份没有闰七月，就在七月过）；
      // 张志刚生在八月三十（八月只有 29 天的年份在二十九过）。
      Person(id: 4, name: '孙秀英', gender: Gender.female, birthDate: _solarOf(1949, -7, 8), spouseId: 3, marriedIn: true, group: fam),
      // 父辈：父系三兄妹 大伯(老大)/爸(老二)/姑姑(老三)
      Person(id: 6, name: '张建军', gender: Gender.male, birthDate: DateTime(1972), fatherId: 3, motherId: 4, spouseId: 8, group: fam),
      Person(id: 8, name: '何丽华', gender: Gender.female, birthDate: DateTime(1974), spouseId: 6, marriedIn: true, group: fam),
      Person(id: 5, name: '张建国', gender: Gender.male, birthDate: DateTime(1975), fatherId: 3, motherId: 4, spouseId: 13, group: fam),
      Person(id: 7, name: '张建红', gender: Gender.female, birthDate: DateTime(1978), fatherId: 3, motherId: 4, spouseId: 9, group: fam),
      Person(id: 9, name: '周海涛', gender: Gender.male, birthDate: DateTime(1976), spouseId: 7, marriedIn: true, group: fam),
      Person(id: 10, name: '张伟', gender: Gender.male, birthDate: DateTime(2000, 1, 15), fatherId: 6, motherId: 8, spouseId: 39, group: fam),
      Person(id: 39, name: '吴静', gender: Gender.female, birthDate: DateTime(2001), spouseId: 10, marriedIn: true, group: fam),
      Person(id: 40, name: '张子轩', gender: Gender.male, birthDate: DateTime(2023), fatherId: 10, motherId: 39, group: fam),
      // 祖辈（母系）
      Person(id: 11, name: '王保国', gender: Gender.male, birthDate: DateTime(1950), spouseId: 12, group: fam),
      Person(id: 12, name: '赵淑兰', gender: Gender.female, birthDate: DateTime(1952), spouseId: 11, marriedIn: true, group: fam),
      // 母 + 舅舅一家（旁系）
      Person(id: 13, name: '王秀梅', gender: Gender.female, birthDate: DateTime(1977), fatherId: 11, motherId: 12, spouseId: 5, marriedIn: true, group: fam),
      Person(id: 14, name: '王志强', gender: Gender.male, birthDate: DateTime(1980), fatherId: 11, motherId: 12, spouseId: 15, group: fam),
      Person(id: 15, name: '林小燕', gender: Gender.female, birthDate: DateTime(1982), spouseId: 14, marriedIn: true, group: fam),
      Person(id: 16, name: '王思琪', gender: Gender.female, birthDate: DateTime(2005), fatherId: 14, motherId: 15, group: fam),
      // 我这一代 + 配偶（配偶那边的祖辈：岳父母）
      Person(id: 17, name: '张明', gender: Gender.male, birthDate: DateTime(2000, 6, 1), fatherId: 5, motherId: 13, spouseId: 18, isSelf: true, group: fam),
      Person(id: 18, name: '李婷', gender: Gender.female, birthDate: DateTime(2001, 3, 3), remindLunarBirthday: false /* 年轻人不过农历生日 */, fatherId: 19, motherId: 20, spouseId: 17, marriedIn: true, group: fam),
      Person(id: 19, name: '李国华', gender: Gender.male, birthDate: DateTime(1973), fatherId: 23, motherId: 24, spouseId: 20, group: fam),
      Person(id: 20, name: '陈美玲', gender: Gender.female, birthDate: DateTime(1975), fatherId: 28, motherId: 29, spouseId: 19, marriedIn: true, group: fam),
      // 【超复杂】爱人那边也完整：双方祖辈、岳父/岳母的兄弟姐妹及子女、爱人的弟弟一家。
      Person(id: 23, name: '李长青', gender: Gender.male, birthDate: DateTime(1945), spouseId: 24, group: fam),
      Person(id: 24, name: '郑玉珍', gender: Gender.female, birthDate: DateTime(1947), spouseId: 23, marriedIn: true, group: fam),
      Person(id: 25, name: '李国庆', gender: Gender.male, birthDate: DateTime(1970), fatherId: 23, motherId: 24, spouseId: 26, group: fam),
      Person(id: 26, name: '马红梅', gender: Gender.female, birthDate: DateTime(1971), spouseId: 25, marriedIn: true, group: fam),
      Person(id: 27, name: '李娜', gender: Gender.female, birthDate: DateTime(1996), fatherId: 25, motherId: 26, group: fam),
      Person(id: 28, name: '陈永福', gender: Gender.male, birthDate: DateTime(1948), spouseId: 29, group: fam),
      Person(id: 29, name: '黄素珍', gender: Gender.female, birthDate: DateTime(1950), spouseId: 28, marriedIn: true, group: fam),
      Person(id: 30, name: '陈美华', gender: Gender.female, birthDate: DateTime(1978), fatherId: 28, motherId: 29, spouseId: 31, group: fam),
      Person(id: 31, name: '高建平', gender: Gender.male, birthDate: DateTime(1977), spouseId: 30, marriedIn: true, group: fam),
      Person(id: 32, name: '高峰', gender: Gender.male, birthDate: DateTime(2003), fatherId: 31, motherId: 30, group: fam),
      Person(id: 33, name: '李磊', gender: Gender.male, birthDate: DateTime(2004), fatherId: 19, motherId: 20, spouseId: 34, group: fam),
      Person(id: 34, name: '徐佳', gender: Gender.female, birthDate: DateTime(2004), spouseId: 33, marriedIn: true, group: fam),
      Person(id: 35, name: '李一航', gender: Gender.male, birthDate: DateTime(2025), fatherId: 33, motherId: 34, group: fam),
      // 我的弟弟一家（我这边的同辈旁系）
      Person(id: 36, name: '张亮', gender: Gender.male, birthDate: DateTime(2003), fatherId: 5, motherId: 13, spouseId: 37, group: fam),
      Person(id: 37, name: '宋雨', gender: Gender.female, birthDate: DateTime(2004), spouseId: 36, marriedIn: true, group: fam),
      Person(id: 38, name: '张可可', gender: Gender.female, birthDate: DateTime(2024), fatherId: 36, motherId: 37, group: fam),
      // 子辈：女儿无生日 → 测"无生日靠后"
      Person(id: 21, name: '张浩然', gender: Gender.male, birthDate: DateTime(2024), fatherId: 17, motherId: 18, group: fam),
      const Person(id: 22, name: '张欣怡', gender: Gender.female, fatherId: 17, motherId: 18, group: fam),
    ];
    for (final p in people) {
      // 只写了年份的（DateTime(1990) → 1月1日）标成"只知年份"：
      // 否则会被当成 1 月 1 日的确切生日，年底时首页提醒一下子冒出几十条。
      final b = p.birthDate;
      _persons[p.id] = b != null && b.month == 1 && b.day == 1
          ? p.copyWith(birthPrecision: BirthPrecision.year)
          : p;
    }

    // 圈子：朋友、同事、邻居、老师……平面 + 标签。生日有近有远，演示首页提醒。
    final now = DateTime.now();
    DateTime inDays(int year, int days) {
      final d = now.add(Duration(days: days));
      return DateTime(year, d.month, d.day);
    }

    const circle = PersonGroup.circle;
    final friends = <Person>[
      Person(id: 41, name: '周子豪', gender: Gender.male, birthDate: DateTime(1999, 8, 12), tags: const ['大学室友', '骑行搭子'], group: circle),
      Person(id: 42, name: '林思雨', gender: Gender.female, birthDate: inDays(2000, 3), tags: const ['大学室友'], group: circle),
      Person(id: 43, name: '赵一鸣', gender: Gender.male, birthDate: DateTime(1988, 3, 20), tags: const ['前公司同事', '导师'], group: circle),
      Person(id: 44, name: '孙佳', gender: Gender.female, birthDate: inDays(1995, 12), tags: const ['现同事'], group: circle),
      Person(id: 45, name: '吴建', gender: Gender.male, birthDate: DateTime(1975), birthPrecision: BirthPrecision.year, tags: const ['邻居'], group: circle),
      Person(id: 46, name: '何晴', gender: Gender.female, birthDate: DateTime(1998, 11, 2), email: 'heqing@example.com', tags: const ['高中同学'], group: circle),
      Person(id: 47, name: '郭磊', gender: Gender.male, birthDate: inDays(1990, 20), tags: const ['客户'], group: circle),
      Person(id: 48, name: '唐小雅', gender: Gender.female, birthDate: DateTime(2001, 7, 7), tags: const ['骑行搭子'], group: circle),
      Person(id: 49, name: '马文', realName: '马文娟', gender: Gender.female, birthDate: DateTime(1965), birthPrecision: BirthPrecision.year, tags: const ['高中老师'], group: circle),
      const Person(id: 50, name: '钱多多', gender: Gender.male, tags: ['球友', '现同事'], group: circle),
      // 随行家人的几种情况（不存"附属"标记，按有没有标签推出来）：
      // ① 赵一鸣、孙佳夫妻都有标签 → 各占一行；没标签的孩子跟着认识的家长（父亲优先）。
      Person(id: 51, name: '赵小满', gender: Gender.female, birthDate: DateTime(2019, 5, 1), fatherId: 43, motherId: 44, group: circle),
      // ② 朋友的父母：周子豪的妈妈，没标签 → 挂在周子豪名下；生日临近，首页提醒注明"周子豪的母亲"。
      Person(id: 52, name: '周阿姨', gender: Gender.female, birthDate: inDays(1970, 15), group: circle),
      // ③ 一对都没标签、也不跟着谁的夫妻 → 互相指不算随行，照旧在"未分组"里各占一行。
      const Person(id: 53, name: '老李', gender: Gender.male, spouseId: 54, group: circle),
      const Person(id: 54, name: '李婶', gender: Gender.female, spouseId: 53, group: circle),
      // 拼音排序的边界：多音字姓（曾→Z、单→S，不是 C / D）、英文名、数字开头归 "#" 排最后。
      const Person(id: 55, name: '曾凡', gender: Gender.male, tags: ['球友'], group: circle),
      const Person(id: 56, name: '单雨', gender: Gender.female, tags: ['高中同学'], group: circle),
      const Person(id: 57, name: 'Tony', gender: Gender.male, tags: ['客户'], group: circle),
      const Person(id: 58, name: '7号', gender: Gender.male, tags: ['球友'], group: circle),
    ];
    for (final p in friends) {
      _persons[p.id] = p;
    }
    _personSeq = 58;
    _link(43, 44); // 赵一鸣 ⇄ 孙佳
    _persons[41] = _persons[41]!.copyWith(motherId: 52); // 周子豪的妈妈是周阿姨

    // 回忆：家人与圈子都有，含人情往来（有/无金额）。
    for (final e in [
      Event(id: _nextEventId, type: EventType.experience, title: '大学室友毕业五周年聚会', occurDate: DateTime(2025, 6, 21), boundPersonIds: const [41, 42], tags: const ['聚会']),
      Event(id: _nextEventId, type: EventType.material, title: '子豪结婚随礼', occurDate: DateTime(2025, 10, 1), direction: MoneyDirection.expense, amount: 1000, boundPersonIds: const [41], tags: const ['婚礼']),
      Event(id: _nextEventId, type: EventType.experience, title: '和老赵吃饭聊职业规划', occurDate: DateTime(2025, 3, 8), boundPersonIds: const [43], detail: '建议先把手上的项目做深。'),
      Event(id: _nextEventId, type: EventType.material, title: '邻居吴叔送的腊肉', occurDate: DateTime(2026, 1, 20), direction: MoneyDirection.income, boundPersonIds: const [45]),
      Event(id: _nextEventId, type: EventType.experience, title: '周末骑行环湖', occurDate: DateTime(2026, 4, 12), boundPersonIds: const [41, 48], tags: const ['骑行']),
      Event(id: _nextEventId, type: EventType.experience, title: '回老家给爷爷奶奶过金婚', occurDate: DateTime(2025, 10, 5), boundPersonIds: const [3, 4, 5, 13, 21, 22], tags: const ['家宴']),
      Event(id: _nextEventId, type: EventType.material, title: '给张浩然的满月红包（爷爷给）', occurDate: DateTime(2024, 2, 1), direction: MoneyDirection.income, amount: 2000, boundPersonIds: const [5, 21]),
    ]) {
      _put2(e);
    }
    _notify();
  }

  @override
  Future<void> setSelf(int personId) async {
    if (_persons[personId] == null) return;
    for (final p in _persons.values.toList()) {
      final shouldBe = p.id == personId;
      if (p.isSelf != shouldBe) {
        _persons[p.id] = p.copyWith(isSelf: shouldBe);
      }
    }
    _notify();
  }

  void _link(int aId, int bId) {
    final a = _persons[aId];
    final b = _persons[bId];
    if (a != null) _persons[aId] = a.copyWith(spouseId: bId);
    if (b != null) _persons[bId] = b.copyWith(spouseId: aId);
  }

  // ============ 圈子 ============

  @override
  Future<List<String>> getAllTags() async {
    final set = <String>{};
    for (final p in _persons.values) {
      set.addAll(p.tags);
    }
    return set.toList()..sort();
  }

  @override
  Future<List<Person>> getPersonsByTag(String tag) async =>
      _persons.values.where((p) => p.tags.contains(tag)).toList();

  // ============ 事件 ============

  @override
  Future<List<Event>> getAllEvents() async =>
      _events.values.toList()..sort((a, b) => b.occurDate.compareTo(a.occurDate));

  @override
  Future<Event?> getEvent(int id) async => _events[id];

  @override
  Future<List<String>> getAllEventTags() async {
    final set = <String>{};
    for (final e in _events.values) {
      set.addAll(e.tags);
    }
    return set.toList()..sort();
  }

  @override
  Future<List<Event>> searchEvents(String query) async {
    final q = query.trim().toLowerCase();
    final all = _events.values.toList()
      ..sort((a, b) => b.occurDate.compareTo(a.occurDate));
    if (q.isEmpty) return all;
    return all.where((e) {
      return e.title.toLowerCase().contains(q) ||
          (e.detail?.toLowerCase().contains(q) ?? false) ||
          e.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  @override
  Future<List<Event>> getEventsByPerson(int personId) async => _events.values
      .where((e) => e.boundPersonIds.contains(personId))
      .toList()
    ..sort((a, b) => b.occurDate.compareTo(a.occurDate));

  @override
  Future<Event> addEvent(Event event) async {
    final created = event.copyWith(id: _nextEventId);
    _events[created.id] = created;
    _notify();
    return created;
  }

  @override
  Future<void> updateEvent(Event event) async {
    _events[event.id] = event;
    _notify();
  }

  @override
  Future<void> deleteEvent(int id) async {
    _events.remove(id);
    _notify();
  }

  // ============ 差额清算 ============

  @override
  Future<PersonBalance> getBalanceWith(int personId) async {
    var income = 0.0;
    var expense = 0.0;
    for (final e in _events.values) {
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

/// 农历 [lunarYear] 年 [month] 月 [day] 日对应的公历日期（[month] 为负 = 闰月）。
DateTime _solarOf(int lunarYear, int month, int day) {
  final s = Lunar.fromYmd(lunarYear, month, day).getSolar();
  return DateTime(s.getYear(), s.getMonth(), s.getDay());
}

/// 生在 [year] 年、农历月日与 [target] 相同的公历日期 —— 演示数据用，
/// 让某人的农历生日正好落在 [target]。（不取闰月；三十在那年没有就取二十九。）
DateTime _bornOnLunarDayOf(int year, DateTime target) {
  final l = Solar.fromYmd(target.year, target.month, target.day).getLunar();
  final month = l.getMonth().abs();
  final days = LunarMonth.fromYm(year, month)!.getDayCount();
  return _solarOf(year, month, l.getDay() > days ? days : l.getDay());
}
