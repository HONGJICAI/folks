/// 备份文件格式：一个 zip，里面
/// - `folks.json`：全部人物和回忆（唯一的数据源，恢复只认它）；
/// - `README.md`：写给人和 AI 的字段说明（见 backup_readme.dart）；
/// - `photos/`：照片和头像。
///
/// JSON 尽量写得好读：日期是 `1958-03-12` 这样的字符串，枚举是英文单词，
/// 引用别人时同时带上 id 和名字（`{"id": 3, "name": "张建国"}`，导入只认 id），
/// 空值和默认值不写。读的时候严格校验，出错就整份拒绝，错误信息指到具体位置，
/// 方便人或 AI 照着改。
///
/// 纯 Dart，不碰文件：打包 / 解包在 backup_service.dart。
library;

import '../models/event.dart';
import '../models/person.dart';

const backupFormatName = 'folks-backup';
const backupFormatVersion = 1;
const backupJsonName = 'folks.json';
const backupReadmeName = 'README.md';
const backupPhotoDir = 'photos/';

/// 备份文件不对：[message] 指到具体位置（`people[3].father: …`），给人和 AI 看。
class BackupFormatException implements Exception {
  BackupFormatException(this.message, {this.tooNew = false});
  final String message;

  /// 是更新版本的 App 导出的（升级 App 再试）。
  final bool tooNew;

  @override
  String toString() => message;
}

/// 读出来的一份备份。照片路径是 zip 里的名字（`photos/xxx.jpg`），
/// 或者原样保留的外部地址（http…）。
class BackupData {
  BackupData({required this.people, required this.events, this.exportedAt});

  final List<Person> people;
  final List<Event> events;
  final DateTime? exportedAt;

  /// 用到的所有照片路径（头像 + 回忆照片）。
  Set<String> get photoRefs => {
    for (final p in people)
      if (p.photoPath != null) p.photoPath!,
    for (final e in events) ...e.photoPaths,
  };

  int get photoCount => photoRefs.length;
}

// ============ 写 ============

/// 人和回忆 → JSON。[photoName] 把库里的照片路径换成 zip 里的名字；
/// 返回 null 的照片（找不到文件）不写进去。
Map<String, Object?> encodeBackup(
  List<Person> people,
  List<Event> events, {
  required DateTime exportedAt,
  required String? Function(String ref) photoName,
}) {
  final names = {for (final p in people) p.id: p.name};
  Map<String, Object?>? ref(int? id) =>
      id == null ? null : {'id': id, 'name': names[id]};

  final sortedPeople = [...people]..sort((a, b) => a.id.compareTo(b.id));
  final sortedEvents = [...events]..sort((a, b) => a.id.compareTo(b.id));

  return {
    'format': backupFormatName,
    'version': backupFormatVersion,
    'exportedAt': _dateTime(exportedAt),
    'about': 'Folks 身边人 backup. Field meanings and rules: README.md',
    'people': [
      for (final p in sortedPeople)
        _compact({
          'id': p.id,
          'name': p.name,
          'isMe': p.isSelf ? true : null,
          'fullName': p.realName,
          'gender': p.gender == Gender.unknown ? null : p.gender.name,
          'birthday': p.birthDisplay,
          'remindBirthday': p.remindBirthday ? null : false,
          'remindLunarBirthday': p.remindLunarBirthday ? null : false,
          'family': p.inFamily ? true : null,
          'circle': p.inCircle ? true : null,
          'father': ref(p.fatherId),
          'mother': ref(p.motherId),
          'spouse': ref(p.spouseId),
          'marriedIn': p.marriedIn ? true : null,
          'callAs': p.customAppellation,
          'tags': p.tags,
          'anniversaries': [
            for (final a in p.anniversaries)
              {'label': a.label, 'date': _dateTime(a.date)},
          ],
          'avatar': p.photoPath == null ? null : photoName(p.photoPath!),
          'notes': p.memo,
        }),
    ],
    'events': [
      for (final e in sortedEvents)
        _compact({
          'id': e.id,
          'type': e.type.name,
          'title': e.title,
          'date': _dateTime(e.occurDate),
          'people': [for (final id in e.boundPersonIds) ref(id)],
          'money':
              (e.direction == null && e.amount == null && e.currency == null)
              ? null
              : _compact({
                  'direction': e.direction?.name,
                  'amount': _number(e.amount),
                  'currency': e.currency,
                }),
          'tags': e.tags,
          'photos': [for (final ref in e.photoPaths) ?photoName(ref)],
          'notes': e.detail,
        }),
    ],
  };
}

/// 去掉 null、空串、空列表：文件更短，AI 也少看噪音。
Map<String, Object?> _compact(Map<String, Object?> m) => {
  for (final MapEntry(:key, :value) in m.entries)
    if (value != null &&
        !(value is String && value.isEmpty) &&
        !(value is List && value.isEmpty))
      key: value,
};

/// 整数金额写成整数（500 而不是 500.0）。
num? _number(double? v) => v == null
    ? null
    : (v == v.roundToDouble() && v.abs() < 1e15 ? v.toInt() : v);

/// 零点 → `2024-02-10`；带时间 → `2024-02-10T18:30:05`（到秒）。本地时间，不带时区。
String _dateTime(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final day =
      '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';
  if (d.hour == 0 && d.minute == 0 && d.second == 0) return day;
  return '${day}T${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
}

// ============ 读 ============

/// JSON → 人和回忆，严格校验。不对就抛 [BackupFormatException]。
BackupData decodeBackup(Object? json) {
  final root = _Path('');
  if (json is! Map) throw root.error('should be a JSON object');
  if (json['format'] != backupFormatName) {
    throw root.at('format').error('should be "$backupFormatName"');
  }
  final version = json['version'];
  if (version is! int || version < 1) {
    throw root.at('version').error('should be a positive integer');
  }
  if (version > backupFormatVersion) {
    throw BackupFormatException(
      'version $version is newer than this app supports ($backupFormatVersion)',
      tooNew: true,
    );
  }
  final exportedAt = json['exportedAt'] is String
      ? DateTime.tryParse(json['exportedAt'] as String)
      : null;

  final rawPeople = _list(json, 'people', root);
  final rawEvents = json['events'] == null
      ? const []
      : _list(json, 'events', root);

  // 先收 id，后面校验引用。
  final ids = <int>{};
  for (final (i, raw) in rawPeople.indexed) {
    final at = root.at('people').index(i);
    if (raw is! Map) throw at.error('should be an object');
    final id = _id(raw['id'], at.at('id'));
    if (!ids.add(id)) throw at.at('id').error('duplicate id $id');
  }

  final people = <Person>[];
  for (final (i, raw) in rawPeople.indexed) {
    final m = raw as Map;
    final at = root.at('people').index(i);
    final id = m['id'] as int;
    int? person(String key) {
      final v = m[key];
      if (v == null) return null;
      final target = _ref(v, at.at(key));
      if (!ids.contains(target)) {
        throw at.at(key).error('no person with id $target');
      }
      if (target == id) throw at.at(key).error('cannot point to themself');
      return target;
    }

    final (birth, precision) = _birthday(m['birthday'], at.at('birthday'));
    // 「家人」「圈子」至少一个。
    final inFamily = _bool(m, 'family', at, false);
    final inCircle = _bool(m, 'circle', at, false);
    if (!inFamily && !inCircle) {
      throw at.error('needs "family": true or "circle": true (or both)');
    }
    people.add(
      Person(
        id: id,
        name: _text(m, 'name', at, required: true)!,
        isSelf: _bool(m, 'isMe', at, false),
        realName: _text(m, 'fullName', at),
        gender: _enum(m, 'gender', at, Gender.values) ?? Gender.unknown,
        birthDate: birth,
        birthPrecision: precision,
        remindBirthday: _bool(m, 'remindBirthday', at, true),
        remindLunarBirthday: _bool(m, 'remindLunarBirthday', at, true),
        inFamily: inFamily,
      inCircle: inCircle,
        fatherId: person('father'),
        motherId: person('mother'),
        spouseId: person('spouse'),
        marriedIn: _bool(m, 'marriedIn', at, false),
        customAppellation: _text(m, 'callAs', at),
        tags: _strings(m, 'tags', at),
        anniversaries: [
          for (final (j, a)
              in (m['anniversaries'] == null
                      ? const []
                      : _list(m, 'anniversaries', at))
                  .indexed)
            _anniversary(a, at.at('anniversaries').index(j)),
        ],
        photoPath: _text(m, 'avatar', at),
        memo: _text(m, 'notes', at),
      ),
    );
  }

  // 整份的规则：正好一个"我"，配偶两边互相指着。
  final me = people.where((p) => p.isSelf).toList();
  if (me.length != 1) {
    throw root
        .at('people')
        .error(
          'exactly one person must have "isMe": true (found ${me.length})',
        );
  }
  final byId = {for (final p in people) p.id: p};
  for (final (i, p) in people.indexed) {
    final s = p.spouseId;
    if (s != null && byId[s]!.spouseId != p.id) {
      throw root
          .at('people')
          .index(i)
          .at('spouse')
          .error(
            'spouse must be mutual: person $s should have "spouse": {"id": ${p.id}}',
          );
    }
  }

  final eventIds = <int>{};
  final events = <Event>[];
  for (final (i, raw) in rawEvents.indexed) {
    final at = root.at('events').index(i);
    if (raw is! Map) throw at.error('should be an object');
    final id = _id(raw['id'], at.at('id'));
    if (!eventIds.add(id)) throw at.at('id').error('duplicate id $id');
    final bound = <int>[];
    for (final (j, v)
        in (raw['people'] == null ? const [] : _list(raw, 'people', at))
            .indexed) {
      final target = _ref(v, at.at('people').index(j));
      if (!ids.contains(target)) {
        throw at.at('people').index(j).error('no person with id $target');
      }
      if (!bound.contains(target)) bound.add(target);
    }
    final money = raw['money'];
    if (money != null && money is! Map) {
      throw at.at('money').error('should be an object');
    }
    final mAt = at.at('money');
    final amount = money == null ? null : money['amount'];
    if (amount != null && amount is! num) {
      throw mAt.at('amount').error('should be a number');
    }
    events.add(
      Event(
        id: id,
        type: _enum(raw, 'type', at, EventType.values, required: true)!,
        title: _text(raw, 'title', at, required: true)!,
        occurDate: _date(raw['date'], at.at('date'), required: true)!,
        boundPersonIds: bound,
        direction: money == null
            ? null
            : _enum(money, 'direction', mAt, MoneyDirection.values),
        amount: (amount as num?)?.toDouble(),
        currency: money == null ? null : _text(money, 'currency', mAt),
        tags: _strings(raw, 'tags', at),
        photoPaths: _strings(raw, 'photos', at),
        detail: _text(raw, 'notes', at),
      ),
    );
  }

  return BackupData(people: people, events: events, exportedAt: exportedAt);
}

/// 错误位置：`people[3].father`。
class _Path {
  const _Path(this.path);
  final String path;
  _Path at(String key) => _Path(path.isEmpty ? key : '$path.$key');
  _Path index(int i) => _Path('$path[$i]');
  BackupFormatException error(String what) =>
      BackupFormatException(path.isEmpty ? what : '$path: $what');
}

List<Object?> _list(Map m, String key, _Path at) {
  final v = m[key];
  if (v is! List) throw at.at(key).error('should be a list');
  return v;
}

int _id(Object? v, _Path at) {
  if (v is int && v > 0) return v;
  throw at.error('should be a positive integer');
}

/// 引用别人：`{"id": 3, "name": "…"}`（名字只给人看），也接受直接写 `3`。
int _ref(Object? v, _Path at) {
  if (v is int) return _id(v, at);
  if (v is Map) return _id(v['id'], at.at('id'));
  throw at.error('should be {"id": <person id>}');
}

String? _text(Map m, String key, _Path at, {bool required = false}) {
  final v = m[key];
  if (v == null || (v is String && v.trim().isEmpty)) {
    if (required) throw at.at(key).error('is required');
    return null;
  }
  if (v is! String) throw at.at(key).error('should be a string');
  return v;
}

bool _bool(Map m, String key, _Path at, bool fallback) {
  final v = m[key];
  if (v == null) return fallback;
  if (v is! bool) throw at.at(key).error('should be true or false');
  return v;
}

T? _enum<T extends Enum>(
  Map m,
  String key,
  _Path at,
  List<T> values, {
  bool required = false,
}) {
  final v = m[key];
  if (v == null) {
    if (required) throw at.at(key).error('is required');
    return null;
  }
  for (final e in values) {
    if (e.name == v) return e;
  }
  throw at
      .at(key)
      .error('should be one of ${values.map((e) => '"${e.name}"').join(', ')}');
}

List<String> _strings(Map m, String key, _Path at) {
  final v = m[key];
  if (v == null) return const [];
  if (v is! List || v.any((s) => s is! String)) {
    throw at.at(key).error('should be a list of strings');
  }
  return [
    for (final s in v.cast<String>())
      if (s.trim().isNotEmpty) s,
  ];
}

DateTime? _date(Object? v, _Path at, {bool required = false}) {
  if (v == null) {
    if (required) throw at.error('is required');
    return null;
  }
  final d = v is String && RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(v)
      ? DateTime.tryParse(v)
      : null;
  if (d == null) throw at.error('should be a date like "2024-02-10"');
  return d;
}

/// `1958` / `1958-03` / `1958-03-12`：写到哪一位，精度就到哪一位。
(DateTime?, BirthPrecision) _birthday(Object? v, _Path at) {
  if (v == null) return (null, BirthPrecision.full);
  final m = v is String
      ? RegExp(r'^(\d{4})(?:-(\d{2})(?:-(\d{2}))?)?$').firstMatch(v)
      : null;
  if (m == null) {
    throw at.error('should be "YYYY", "YYYY-MM" or "YYYY-MM-DD"');
  }
  final y = int.parse(m[1]!);
  final mo = m[2] == null ? null : int.parse(m[2]!);
  final d = m[3] == null ? null : int.parse(m[3]!);
  if (mo != null && (mo < 1 || mo > 12)) throw at.error('invalid month');
  if (d != null && (d < 1 || d > DateTime(y, mo! + 1, 0).day)) {
    throw at.error('invalid day');
  }
  if (d != null) return (DateTime(y, mo!, d), BirthPrecision.full);
  if (mo != null) return (DateTime(y, mo), BirthPrecision.yearMonth);
  return (DateTime(y), BirthPrecision.year);
}

Anniversary _anniversary(Object? v, _Path at) {
  if (v is! Map) throw at.error('should be {"label": …, "date": …}');
  return Anniversary(
    label: _text(v, 'label', at, required: true)!,
    date: _date(v['date'], at.at('date'), required: true)!,
  );
}
