/// 统一的人物模型。
///
/// 家人和圈子里的人共用这一个模型。在哪个 Tab 出现看两个开关（界面上是两个删不掉的标签）：
/// - [inFamily]「家人」：在「家族」Tab 以树状呈现，靠 [fatherId]/[motherId]/[spouseId] 连起来。
/// - [inCircle]「圈子」：在「圈子」Tab 以平面列表呈现，靠 [tags] 聚类。
/// 两个可以都开（朋友后来成了配偶）；至少开一个。和家人有亲属关系的人自动是家人
/// （见 MemoryRepository 的收尾规则）。
///
/// 设计说明：血缘关系是固定基数的（最多一父一母一配偶），因此直接内嵌 ID，
/// 而不是单独建一张关系表 —— 树构建和「加父亲/加孩子自动反推」都更简单。
library;

// 显示用文案见 lib/l10n/l10n.dart 的本地化扩展（保持模型不依赖 Flutter / i18n）。
enum Gender { male, female, unknown }

/// 两个列表：家族（树状）/ 圈子（平面 + 标签）。一个人可以同时在两个里。
enum PersonGroup {
  family, // 家族（树状）
  circle, // 圈子（平面 + 标签）
}

/// 出生日期精度：只知年 / 知年月 / 完整。年龄永远能算；只有 full 才进生日提醒。
enum BirthPrecision { year, yearMonth, full }

/// 按年循环的纪念日（结婚纪念日 / 相识 / 忌日…）。挂在 [Person] 上，用于年度提醒。
class Anniversary {
  const Anniversary({required this.label, required this.date});

  final String label;
  final DateTime date;

  Anniversary copyWith({String? label, DateTime? date}) =>
      Anniversary(label: label ?? this.label, date: date ?? this.date);

  /// 序列化为单串（与 person 的列表字段一起存）：`label|isoDate`。
  String encode() => '$label|${date.toIso8601String()}';

  static Anniversary? decode(String s) {
    final i = s.indexOf('|');
    if (i < 0) return null;
    final d = DateTime.tryParse(s.substring(i + 1));
    if (d == null) return null;
    return Anniversary(label: s.substring(0, i), date: d);
  }
}

class Person {
  /// copyWith 哨兵：区分"参数省略"与"显式传 null"。
  static const Object _unset = Object();

  final int id;

  /// 名字（必填）：列表/树/搜索都用它。填真名或家里常叫的名字（"张建国""阿强"）。
  /// 不要填称呼（"大伯"）：称呼由 kinship 按关系自动推算，并随视角变化；
  /// 名字里写称呼，换到别人的视角就会出现"大伯 / 大爷爷"这种矛盾。
  final String name;

  /// 全名 / 证件名（选填）：与名字不同时才填（如名字是"阿强"），正式场合或 vCard 导出用。
  final String? realName;
  final Gender gender;
  final DateTime? birthDate;

  /// 出生日期精度（只知年 / 年月 / 完整）。算年龄不受影响；只有 full 进生日提醒。
  final BirthPrecision birthPrecision;

  /// 是否提醒公历生日。出生日期始终用于算年龄；关掉它只是不进"近期提醒"。
  final bool remindBirthday;

  /// 是否提醒农历生日（按公历生日自动推算）。很多人两个生日都过，默认也开着。
  final bool remindLunarBirthday;

  /// 该人的纪念日列表（每年循环），用于提醒。
  final List<Anniversary> anniversaries;

  /// 手填称呼（选填），如「大表姐」「大爹」：只在自动推算不对、或家里另有叫法时填。
  /// 以"我"为视角时优先于推算结果；其他视角不使用（这是"我"对 TA 的叫法）。
  final String? customAppellation;

  /// Markdown 格式的备注 / 手记 / 聊天避讳 / 喜好。
  final String? memo;

  /// 「家人」：在家族 Tab 出现。
  final bool inFamily;

  /// 「圈子」：在圈子 Tab 出现。
  final bool inCircle;

  /// 在不在这个列表里。
  bool inGroup(PersonGroup g) => switch (g) {
        PersonGroup.family => inFamily,
        PersonGroup.circle => inCircle,
      };

  // --- 家族结构关系 ---
  final int? fatherId;
  final int? motherId;
  final int? spouseId;

  /// 是否"姻亲"（嫁娶进来的）。用于家族树里决定一对夫妻谁显示为主：
  /// 血亲（marriedIn=false）为主、姻亲为副。引导式录入时「加配偶」默认置 true。
  final bool marriedIn;

  /// 是否为"我"（自己）。全局应仅一人为 true，作为家族树的锚点（居中点）。
  final bool isSelf;

  /// 头像图片路径（本地副本 / 远程 URL），空则用首字头像。
  final String? photoPath;


  // --- 标签：圈子里按它聚类；家人也可以有（表哥同时是骑行搭子） ---
  /// 复合标签，如 ['大学室友', '骑行搭子']。同一标签下的人天然表达「一个圈子」。
  final List<String> tags;

  const Person({
    required this.id,
    required this.name,
    this.realName,
    this.gender = Gender.unknown,
    this.birthDate,
    this.birthPrecision = BirthPrecision.full,
    this.remindBirthday = true,
    this.remindLunarBirthday = true,
    this.anniversaries = const [],
    this.customAppellation,
    this.memo,
    this.inFamily = true,
    this.inCircle = false,
    this.fatherId,
    this.motherId,
    this.spouseId,
    this.marriedIn = false,
    this.isSelf = false,
    this.photoPath,
    this.tags = const [],
  });

  /// 显示用名称：有小名时「真名(小名)」，否则真名。
  /// 显示用名称：就是 [name]。保留这个 getter 让调用方语义清晰、未来可扩展。
  String get displayName => name;

  /// 周岁。无生日时返回 null。注意：这里用注入的 [now] 以便测试，
  /// 调用方传 DateTime.now() 即可。
  int? ageAt(DateTime now) {
    final b = birthDate;
    if (b == null) return null;
    var age = now.year - b.year;
    switch (birthPrecision) {
      case BirthPrecision.year:
        break; // 只知年，不按月日修正
      case BirthPrecision.yearMonth:
        if (now.month < b.month) age--;
      case BirthPrecision.full:
        if (now.month < b.month || (now.month == b.month && now.day < b.day)) {
          age--;
        }
    }
    return age;
  }

  /// 出生日期的精度感知显示：1992 / 1992-11 / 1992-11-05。无生日返回 null。
  String? get birthDisplay {
    final b = birthDate;
    if (b == null) return null;
    final y = b.year.toString();
    final m = b.month.toString().padLeft(2, '0');
    final d = b.day.toString().padLeft(2, '0');
    return switch (birthPrecision) {
      BirthPrecision.year => y,
      BirthPrecision.yearMonth => '$y-$m',
      BirthPrecision.full => '$y-$m-$d',
    };
  }

  /// 是否可在生日当天提醒、能否推算农历（都需要完整日期）。
  bool get canRemindBirthday =>
      birthDate != null && birthPrecision == BirthPrecision.full;

  /// 关系字段（[fatherId]/[motherId]/[spouseId]）用哨兵区分"不改"与"清空"：
  /// 省略 = 保持原值；显式传 `null` = 真正清空。普通 `?? this.x` 写法做不到后者。
  Person copyWith({
    int? id,
    String? name,
    String? realName,
    Gender? gender,
    DateTime? birthDate,
    BirthPrecision? birthPrecision,
    bool? remindBirthday,
    bool? remindLunarBirthday,
    List<Anniversary>? anniversaries,
    String? customAppellation,
    String? memo,
    bool? inFamily,
    bool? inCircle,
    Object? fatherId = _unset,
    Object? motherId = _unset,
    Object? spouseId = _unset,
    bool? marriedIn,
    bool? isSelf,
    String? photoPath,
    List<String>? tags,
  }) {
    return Person(
      id: id ?? this.id,
      name: name ?? this.name,
      realName: realName ?? this.realName,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      birthPrecision: birthPrecision ?? this.birthPrecision,
      remindBirthday: remindBirthday ?? this.remindBirthday,
      remindLunarBirthday: remindLunarBirthday ?? this.remindLunarBirthday,
      anniversaries: anniversaries ?? this.anniversaries,
      customAppellation: customAppellation ?? this.customAppellation,
      memo: memo ?? this.memo,
      inFamily: inFamily ?? this.inFamily,
      inCircle: inCircle ?? this.inCircle,
      fatherId: identical(fatherId, _unset) ? this.fatherId : fatherId as int?,
      motherId: identical(motherId, _unset) ? this.motherId : motherId as int?,
      spouseId: identical(spouseId, _unset) ? this.spouseId : spouseId as int?,
      marriedIn: marriedIn ?? this.marriedIn,
      isSelf: isSelf ?? this.isSelf,
      photoPath: photoPath ?? this.photoPath,
      tags: tags ?? this.tags,
    );
  }

  /// 供未来 SQLite 持久化使用。列表字段用分号拼接（与 README CSV 导出规范一致）。
  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'real_name': realName,
        'gender': gender.name,
        'birth_date': birthDate?.toIso8601String(),
        'birth_precision': birthPrecision.name,
        'remind_birthday': remindBirthday ? 1 : 0,
        'remind_lunar_birthday': remindLunarBirthday ? 1 : 0,
        'anniversaries': anniversaries.map((a) => a.encode()).join(';;'),
        'custom_appellation': customAppellation,
        'memo': memo,
        'in_family': inFamily ? 1 : 0,
        'in_circle': inCircle ? 1 : 0,
        'father_id': fatherId,
        'mother_id': motherId,
        'spouse_id': spouseId,
        'married_in': marriedIn ? 1 : 0,
        'is_self': isSelf ? 1 : 0,
        'photo_path': photoPath,
        'tags': tags.join(';'),
      };

  factory Person.fromMap(Map<String, Object?> m) => Person(
        id: m['id'] as int,
        name: m['name'] as String,
        realName: m['real_name'] as String?,
        gender: Gender.values.byName((m['gender'] as String?) ?? 'unknown'),
        birthDate: m['birth_date'] == null
            ? null
            : DateTime.parse(m['birth_date'] as String),
        birthPrecision: BirthPrecision.values
            .byName((m['birth_precision'] as String?) ?? 'full'),
        remindBirthday: (m['remind_birthday'] as int?) != 0,
        remindLunarBirthday: (m['remind_lunar_birthday'] as int?) != 0,
        anniversaries: ((m['anniversaries'] as String?) ?? '')
            .split(';;')
            .where((s) => s.isNotEmpty)
            .map(Anniversary.decode)
            .whereType<Anniversary>()
            .toList(),
        customAppellation: m['custom_appellation'] as String?,
        memo: m['memo'] as String?,
        inFamily: (m['in_family'] as int?) != 0,
        inCircle: (m['in_circle'] as int?) == 1,
        fatherId: m['father_id'] as int?,
        motherId: m['mother_id'] as int?,
        spouseId: m['spouse_id'] as int?,
        marriedIn: (m['married_in'] as int?) == 1,
        isSelf: (m['is_self'] as int?) == 1,
        photoPath: m['photo_path'] as String?,
        tags: ((m['tags'] as String?) ?? '')
            .split(';')
            .where((t) => t.isNotEmpty)
            .toList(),
      );
}
