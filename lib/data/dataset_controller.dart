/// 「我的数据」与内置示例之间切换。
///
/// 用户自己的数据只有一套（[mine]，以后是 SQLite 库）；示例由代码现生成、只放内存：
/// 进示例时新建一份，随便改，回到我的数据就扔掉 —— 下次再进又是原样。
/// 通知、备份、清空只认 [mine]，示例里的人不会给你发生日通知。
library;

import 'package:flutter/foundation.dart';

import '../models/balance.dart';
import '../models/event.dart';
import '../models/person.dart';
import 'fake_repository.dart';
import 'repository.dart';

/// 内置示例。
enum SampleKind {
  /// 小家庭：三代十来个人、几位朋友、几条回忆 —— 日常用起来的样子。
  small,

  /// 大家族：五代、双方祖辈齐全、旁系和圈子朋友很多 —— 复杂称呼、家族树、各种边界。
  large,
}

class DatasetController extends ChangeNotifier {
  DatasetController({FolksRepository? mine})
      : mine = mine ?? FakeRepository.empty();

  /// 用户自己的数据。
  final FolksRepository mine;

  SampleKind? _sample;
  FolksRepository? _sampleRepo;

  /// 正在看的示例；null = 在看我的数据。
  SampleKind? get sample => _sample;
  bool get inSample => _sample != null;

  /// 当前显示的那套数据。
  FolksRepository get active => _sampleRepo ?? mine;

  /// 打开一份全新的示例（之前在示例里的改动都不保留）。
  void openSample(SampleKind kind) {
    _sample = kind;
    _sampleRepo = switch (kind) {
      SampleKind.small => FakeRepository(),
      SampleKind.large => FakeRepository.large(),
    };
    notifyListeners();
  }

  /// 回到我的数据；示例里的改动随之丢弃。
  void backToMine() {
    if (_sample == null) return;
    _sample = null;
    _sampleRepo = null;
    notifyListeners();
  }
}

/// 给界面用的仓库：转发到 [DatasetController.active]。
/// 切换数据集时 [changes] 也会触发，各页面像数据变了一样重新加载，不用各自关心切换。
class SwitchableRepository implements FolksRepository {
  SwitchableRepository(this._data) {
    _hook();
    _data.addListener(_onSwitch);
  }

  final DatasetController _data;
  final _bus = _Bus();
  FolksRepository? _hooked;

  FolksRepository get _r => _data.active;

  void _hook() {
    _hooked?.changes.removeListener(_bus.ping);
    _hooked = _data.active;
    _hooked!.changes.addListener(_bus.ping);
  }

  void _onSwitch() {
    if (identical(_hooked, _data.active)) return;
    _hook();
    _bus.ping();
  }

  @override
  Listenable get changes => _bus;

  @override
  Future<List<Person>> getAllPersons() => _r.getAllPersons();
  @override
  Future<Person?> getPerson(int id) => _r.getPerson(id);
  @override
  Future<List<Person>> getPersonsByGroup(PersonGroup group) =>
      _r.getPersonsByGroup(group);
  @override
  Future<List<Person>> searchPersons(String query) => _r.searchPersons(query);
  @override
  Future<Person> addPerson(Person person) => _r.addPerson(person);
  @override
  Future<void> updatePerson(Person person) => _r.updatePerson(person);
  @override
  Future<void> deletePerson(int id) => _r.deletePerson(id);
  @override
  Future<List<Person>> getChildren(int parentId) => _r.getChildren(parentId);
  @override
  Future<void> setParent(int childId, int parentId, {required bool asFather}) =>
      _r.setParent(childId, parentId, asFather: asFather);
  @override
  Future<void> linkChild(int parentId, int childId,
          {required bool parentIsFather}) =>
      _r.linkChild(parentId, childId, parentIsFather: parentIsFather);
  @override
  Future<void> setSpouse(int aId, int bId) => _r.setSpouse(aId, bId);
  @override
  Future<void> clearSpouse(int personId) => _r.clearSpouse(personId);
  @override
  Future<void> linkCoParentsIfUnset(int childId) =>
      _r.linkCoParentsIfUnset(childId);
  @override
  Future<void> setBloodPrimary(int personId) => _r.setBloodPrimary(personId);
  @override
  Future<void> setSelf(int personId) => _r.setSelf(personId);
  @override
  Future<void> clearAll({required String selfName}) =>
      _r.clearAll(selfName: selfName);
  @override
  Future<void> replaceAll(List<Person> people, List<Event> events) =>
      _r.replaceAll(people, events);
  @override
  Future<List<String>> getAllTags() => _r.getAllTags();
  @override
  Future<List<Person>> getPersonsByTag(String tag) => _r.getPersonsByTag(tag);
  @override
  Future<List<Event>> getAllEvents() => _r.getAllEvents();
  @override
  Future<Event?> getEvent(int id) => _r.getEvent(id);
  @override
  Future<List<Event>> searchEvents(String query) => _r.searchEvents(query);
  @override
  Future<List<String>> getAllEventTags() => _r.getAllEventTags();
  @override
  Future<List<Event>> getEventsByPerson(int personId) =>
      _r.getEventsByPerson(personId);
  @override
  Future<Event> addEvent(Event event) => _r.addEvent(event);
  @override
  Future<void> updateEvent(Event event) => _r.updateEvent(event);
  @override
  Future<void> deleteEvent(int id) => _r.deleteEvent(id);
  @override
  Future<PersonBalance> getBalanceWith(int personId) =>
      _r.getBalanceWith(personId);
}

class _Bus extends ChangeNotifier {
  void ping() => notifyListeners();
}
