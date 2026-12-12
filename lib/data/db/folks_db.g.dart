// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'folks_db.dart';

// ignore_for_file: type=lint
class Person extends Table with TableInfo<Person, PersonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Person(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _realNameMeta = const VerificationMeta(
    'realName',
  );
  late final GeneratedColumn<String> realName = GeneratedColumn<String>(
    'real_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'unknown\' CHECK (gender IN (\'male\', \'female\', \'unknown\'))',
    defaultValue: const CustomExpression('\'unknown\''),
  );
  static const VerificationMeta _birthDateMeta = const VerificationMeta(
    'birthDate',
  );
  late final GeneratedColumn<String> birthDate = GeneratedColumn<String>(
    'birth_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _birthPrecisionMeta = const VerificationMeta(
    'birthPrecision',
  );
  late final GeneratedColumn<String> birthPrecision = GeneratedColumn<String>(
    'birth_precision',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'full\' CHECK (birth_precision IN (\'year\', \'yearMonth\', \'full\'))',
    defaultValue: const CustomExpression('\'full\''),
  );
  static const VerificationMeta _remindBirthdayMeta = const VerificationMeta(
    'remindBirthday',
  );
  late final GeneratedColumn<int> remindBirthday = GeneratedColumn<int>(
    'remind_birthday',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _remindLunarBirthdayMeta =
      const VerificationMeta('remindLunarBirthday');
  late final GeneratedColumn<int> remindLunarBirthday = GeneratedColumn<int>(
    'remind_lunar_birthday',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _customAppellationMeta = const VerificationMeta(
    'customAppellation',
  );
  late final GeneratedColumn<String> customAppellation =
      GeneratedColumn<String>(
        'custom_appellation',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _marriedInMeta = const VerificationMeta(
    'marriedIn',
  );
  late final GeneratedColumn<int> marriedIn = GeneratedColumn<int>(
    'married_in',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _isSelfMeta = const VerificationMeta('isSelf');
  late final GeneratedColumn<int> isSelf = GeneratedColumn<int>(
    'is_self',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _inFamilyMeta = const VerificationMeta(
    'inFamily',
  );
  late final GeneratedColumn<int> inFamily = GeneratedColumn<int>(
    'in_family',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _inCircleMeta = const VerificationMeta(
    'inCircle',
  );
  late final GeneratedColumn<int> inCircle = GeneratedColumn<int>(
    'in_circle',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    realName,
    gender,
    birthDate,
    birthPrecision,
    remindBirthday,
    remindLunarBirthday,
    customAppellation,
    memo,
    marriedIn,
    isSelf,
    photoPath,
    createdAt,
    updatedAt,
    inFamily,
    inCircle,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'person';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('real_name')) {
      context.handle(
        _realNameMeta,
        realName.isAcceptableOrUnknown(data['real_name']!, _realNameMeta),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('birth_date')) {
      context.handle(
        _birthDateMeta,
        birthDate.isAcceptableOrUnknown(data['birth_date']!, _birthDateMeta),
      );
    }
    if (data.containsKey('birth_precision')) {
      context.handle(
        _birthPrecisionMeta,
        birthPrecision.isAcceptableOrUnknown(
          data['birth_precision']!,
          _birthPrecisionMeta,
        ),
      );
    }
    if (data.containsKey('remind_birthday')) {
      context.handle(
        _remindBirthdayMeta,
        remindBirthday.isAcceptableOrUnknown(
          data['remind_birthday']!,
          _remindBirthdayMeta,
        ),
      );
    }
    if (data.containsKey('remind_lunar_birthday')) {
      context.handle(
        _remindLunarBirthdayMeta,
        remindLunarBirthday.isAcceptableOrUnknown(
          data['remind_lunar_birthday']!,
          _remindLunarBirthdayMeta,
        ),
      );
    }
    if (data.containsKey('custom_appellation')) {
      context.handle(
        _customAppellationMeta,
        customAppellation.isAcceptableOrUnknown(
          data['custom_appellation']!,
          _customAppellationMeta,
        ),
      );
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    }
    if (data.containsKey('married_in')) {
      context.handle(
        _marriedInMeta,
        marriedIn.isAcceptableOrUnknown(data['married_in']!, _marriedInMeta),
      );
    }
    if (data.containsKey('is_self')) {
      context.handle(
        _isSelfMeta,
        isSelf.isAcceptableOrUnknown(data['is_self']!, _isSelfMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('in_family')) {
      context.handle(
        _inFamilyMeta,
        inFamily.isAcceptableOrUnknown(data['in_family']!, _inFamilyMeta),
      );
    }
    if (data.containsKey('in_circle')) {
      context.handle(
        _inCircleMeta,
        inCircle.isAcceptableOrUnknown(data['in_circle']!, _inCircleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      realName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}real_name'],
      ),
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      )!,
      birthDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}birth_date'],
      ),
      birthPrecision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}birth_precision'],
      )!,
      remindBirthday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remind_birthday'],
      )!,
      remindLunarBirthday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remind_lunar_birthday'],
      )!,
      customAppellation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_appellation'],
      ),
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      ),
      marriedIn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}married_in'],
      )!,
      isSelf: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_self'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      inFamily: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}in_family'],
      )!,
      inCircle: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}in_circle'],
      )!,
    );
  }

  @override
  Person createAlias(String alias) {
    return Person(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class PersonRow extends DataClass implements Insertable<PersonRow> {
  final int id;
  final String name;
  final String? realName;
  final String gender;
  final String? birthDate;
  final String birthPrecision;
  final int remindBirthday;
  final int remindLunarBirthday;
  final String? customAppellation;
  final String? memo;
  final int marriedIn;
  final int isSelf;
  final String? photoPath;
  final String createdAt;
  final String updatedAt;

  /// 「家人」「圈子」：可以都是，至少一个（App 里保证）。
  final int inFamily;
  final int inCircle;
  const PersonRow({
    required this.id,
    required this.name,
    this.realName,
    required this.gender,
    this.birthDate,
    required this.birthPrecision,
    required this.remindBirthday,
    required this.remindLunarBirthday,
    this.customAppellation,
    this.memo,
    required this.marriedIn,
    required this.isSelf,
    this.photoPath,
    required this.createdAt,
    required this.updatedAt,
    required this.inFamily,
    required this.inCircle,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || realName != null) {
      map['real_name'] = Variable<String>(realName);
    }
    map['gender'] = Variable<String>(gender);
    if (!nullToAbsent || birthDate != null) {
      map['birth_date'] = Variable<String>(birthDate);
    }
    map['birth_precision'] = Variable<String>(birthPrecision);
    map['remind_birthday'] = Variable<int>(remindBirthday);
    map['remind_lunar_birthday'] = Variable<int>(remindLunarBirthday);
    if (!nullToAbsent || customAppellation != null) {
      map['custom_appellation'] = Variable<String>(customAppellation);
    }
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    map['married_in'] = Variable<int>(marriedIn);
    map['is_self'] = Variable<int>(isSelf);
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    map['in_family'] = Variable<int>(inFamily);
    map['in_circle'] = Variable<int>(inCircle);
    return map;
  }

  PersonCompanion toCompanion(bool nullToAbsent) {
    return PersonCompanion(
      id: Value(id),
      name: Value(name),
      realName: realName == null && nullToAbsent
          ? const Value.absent()
          : Value(realName),
      gender: Value(gender),
      birthDate: birthDate == null && nullToAbsent
          ? const Value.absent()
          : Value(birthDate),
      birthPrecision: Value(birthPrecision),
      remindBirthday: Value(remindBirthday),
      remindLunarBirthday: Value(remindLunarBirthday),
      customAppellation: customAppellation == null && nullToAbsent
          ? const Value.absent()
          : Value(customAppellation),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
      marriedIn: Value(marriedIn),
      isSelf: Value(isSelf),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      inFamily: Value(inFamily),
      inCircle: Value(inCircle),
    );
  }

  factory PersonRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      realName: serializer.fromJson<String?>(json['real_name']),
      gender: serializer.fromJson<String>(json['gender']),
      birthDate: serializer.fromJson<String?>(json['birth_date']),
      birthPrecision: serializer.fromJson<String>(json['birth_precision']),
      remindBirthday: serializer.fromJson<int>(json['remind_birthday']),
      remindLunarBirthday: serializer.fromJson<int>(
        json['remind_lunar_birthday'],
      ),
      customAppellation: serializer.fromJson<String?>(
        json['custom_appellation'],
      ),
      memo: serializer.fromJson<String?>(json['memo']),
      marriedIn: serializer.fromJson<int>(json['married_in']),
      isSelf: serializer.fromJson<int>(json['is_self']),
      photoPath: serializer.fromJson<String?>(json['photo_path']),
      createdAt: serializer.fromJson<String>(json['created_at']),
      updatedAt: serializer.fromJson<String>(json['updated_at']),
      inFamily: serializer.fromJson<int>(json['in_family']),
      inCircle: serializer.fromJson<int>(json['in_circle']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'real_name': serializer.toJson<String?>(realName),
      'gender': serializer.toJson<String>(gender),
      'birth_date': serializer.toJson<String?>(birthDate),
      'birth_precision': serializer.toJson<String>(birthPrecision),
      'remind_birthday': serializer.toJson<int>(remindBirthday),
      'remind_lunar_birthday': serializer.toJson<int>(remindLunarBirthday),
      'custom_appellation': serializer.toJson<String?>(customAppellation),
      'memo': serializer.toJson<String?>(memo),
      'married_in': serializer.toJson<int>(marriedIn),
      'is_self': serializer.toJson<int>(isSelf),
      'photo_path': serializer.toJson<String?>(photoPath),
      'created_at': serializer.toJson<String>(createdAt),
      'updated_at': serializer.toJson<String>(updatedAt),
      'in_family': serializer.toJson<int>(inFamily),
      'in_circle': serializer.toJson<int>(inCircle),
    };
  }

  PersonRow copyWith({
    int? id,
    String? name,
    Value<String?> realName = const Value.absent(),
    String? gender,
    Value<String?> birthDate = const Value.absent(),
    String? birthPrecision,
    int? remindBirthday,
    int? remindLunarBirthday,
    Value<String?> customAppellation = const Value.absent(),
    Value<String?> memo = const Value.absent(),
    int? marriedIn,
    int? isSelf,
    Value<String?> photoPath = const Value.absent(),
    String? createdAt,
    String? updatedAt,
    int? inFamily,
    int? inCircle,
  }) => PersonRow(
    id: id ?? this.id,
    name: name ?? this.name,
    realName: realName.present ? realName.value : this.realName,
    gender: gender ?? this.gender,
    birthDate: birthDate.present ? birthDate.value : this.birthDate,
    birthPrecision: birthPrecision ?? this.birthPrecision,
    remindBirthday: remindBirthday ?? this.remindBirthday,
    remindLunarBirthday: remindLunarBirthday ?? this.remindLunarBirthday,
    customAppellation: customAppellation.present
        ? customAppellation.value
        : this.customAppellation,
    memo: memo.present ? memo.value : this.memo,
    marriedIn: marriedIn ?? this.marriedIn,
    isSelf: isSelf ?? this.isSelf,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    inFamily: inFamily ?? this.inFamily,
    inCircle: inCircle ?? this.inCircle,
  );
  PersonRow copyWithCompanion(PersonCompanion data) {
    return PersonRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      realName: data.realName.present ? data.realName.value : this.realName,
      gender: data.gender.present ? data.gender.value : this.gender,
      birthDate: data.birthDate.present ? data.birthDate.value : this.birthDate,
      birthPrecision: data.birthPrecision.present
          ? data.birthPrecision.value
          : this.birthPrecision,
      remindBirthday: data.remindBirthday.present
          ? data.remindBirthday.value
          : this.remindBirthday,
      remindLunarBirthday: data.remindLunarBirthday.present
          ? data.remindLunarBirthday.value
          : this.remindLunarBirthday,
      customAppellation: data.customAppellation.present
          ? data.customAppellation.value
          : this.customAppellation,
      memo: data.memo.present ? data.memo.value : this.memo,
      marriedIn: data.marriedIn.present ? data.marriedIn.value : this.marriedIn,
      isSelf: data.isSelf.present ? data.isSelf.value : this.isSelf,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      inFamily: data.inFamily.present ? data.inFamily.value : this.inFamily,
      inCircle: data.inCircle.present ? data.inCircle.value : this.inCircle,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('realName: $realName, ')
          ..write('gender: $gender, ')
          ..write('birthDate: $birthDate, ')
          ..write('birthPrecision: $birthPrecision, ')
          ..write('remindBirthday: $remindBirthday, ')
          ..write('remindLunarBirthday: $remindLunarBirthday, ')
          ..write('customAppellation: $customAppellation, ')
          ..write('memo: $memo, ')
          ..write('marriedIn: $marriedIn, ')
          ..write('isSelf: $isSelf, ')
          ..write('photoPath: $photoPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('inFamily: $inFamily, ')
          ..write('inCircle: $inCircle')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    realName,
    gender,
    birthDate,
    birthPrecision,
    remindBirthday,
    remindLunarBirthday,
    customAppellation,
    memo,
    marriedIn,
    isSelf,
    photoPath,
    createdAt,
    updatedAt,
    inFamily,
    inCircle,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.realName == this.realName &&
          other.gender == this.gender &&
          other.birthDate == this.birthDate &&
          other.birthPrecision == this.birthPrecision &&
          other.remindBirthday == this.remindBirthday &&
          other.remindLunarBirthday == this.remindLunarBirthday &&
          other.customAppellation == this.customAppellation &&
          other.memo == this.memo &&
          other.marriedIn == this.marriedIn &&
          other.isSelf == this.isSelf &&
          other.photoPath == this.photoPath &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.inFamily == this.inFamily &&
          other.inCircle == this.inCircle);
}

class PersonCompanion extends UpdateCompanion<PersonRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> realName;
  final Value<String> gender;
  final Value<String?> birthDate;
  final Value<String> birthPrecision;
  final Value<int> remindBirthday;
  final Value<int> remindLunarBirthday;
  final Value<String?> customAppellation;
  final Value<String?> memo;
  final Value<int> marriedIn;
  final Value<int> isSelf;
  final Value<String?> photoPath;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> inFamily;
  final Value<int> inCircle;
  const PersonCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.realName = const Value.absent(),
    this.gender = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.birthPrecision = const Value.absent(),
    this.remindBirthday = const Value.absent(),
    this.remindLunarBirthday = const Value.absent(),
    this.customAppellation = const Value.absent(),
    this.memo = const Value.absent(),
    this.marriedIn = const Value.absent(),
    this.isSelf = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.inFamily = const Value.absent(),
    this.inCircle = const Value.absent(),
  });
  PersonCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.realName = const Value.absent(),
    this.gender = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.birthPrecision = const Value.absent(),
    this.remindBirthday = const Value.absent(),
    this.remindLunarBirthday = const Value.absent(),
    this.customAppellation = const Value.absent(),
    this.memo = const Value.absent(),
    this.marriedIn = const Value.absent(),
    this.isSelf = const Value.absent(),
    this.photoPath = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.inFamily = const Value.absent(),
    this.inCircle = const Value.absent(),
  }) : name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PersonRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? realName,
    Expression<String>? gender,
    Expression<String>? birthDate,
    Expression<String>? birthPrecision,
    Expression<int>? remindBirthday,
    Expression<int>? remindLunarBirthday,
    Expression<String>? customAppellation,
    Expression<String>? memo,
    Expression<int>? marriedIn,
    Expression<int>? isSelf,
    Expression<String>? photoPath,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? inFamily,
    Expression<int>? inCircle,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (realName != null) 'real_name': realName,
      if (gender != null) 'gender': gender,
      if (birthDate != null) 'birth_date': birthDate,
      if (birthPrecision != null) 'birth_precision': birthPrecision,
      if (remindBirthday != null) 'remind_birthday': remindBirthday,
      if (remindLunarBirthday != null)
        'remind_lunar_birthday': remindLunarBirthday,
      if (customAppellation != null) 'custom_appellation': customAppellation,
      if (memo != null) 'memo': memo,
      if (marriedIn != null) 'married_in': marriedIn,
      if (isSelf != null) 'is_self': isSelf,
      if (photoPath != null) 'photo_path': photoPath,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (inFamily != null) 'in_family': inFamily,
      if (inCircle != null) 'in_circle': inCircle,
    });
  }

  PersonCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? realName,
    Value<String>? gender,
    Value<String?>? birthDate,
    Value<String>? birthPrecision,
    Value<int>? remindBirthday,
    Value<int>? remindLunarBirthday,
    Value<String?>? customAppellation,
    Value<String?>? memo,
    Value<int>? marriedIn,
    Value<int>? isSelf,
    Value<String?>? photoPath,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? inFamily,
    Value<int>? inCircle,
  }) {
    return PersonCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      realName: realName ?? this.realName,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      birthPrecision: birthPrecision ?? this.birthPrecision,
      remindBirthday: remindBirthday ?? this.remindBirthday,
      remindLunarBirthday: remindLunarBirthday ?? this.remindLunarBirthday,
      customAppellation: customAppellation ?? this.customAppellation,
      memo: memo ?? this.memo,
      marriedIn: marriedIn ?? this.marriedIn,
      isSelf: isSelf ?? this.isSelf,
      photoPath: photoPath ?? this.photoPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      inFamily: inFamily ?? this.inFamily,
      inCircle: inCircle ?? this.inCircle,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (realName.present) {
      map['real_name'] = Variable<String>(realName.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (birthDate.present) {
      map['birth_date'] = Variable<String>(birthDate.value);
    }
    if (birthPrecision.present) {
      map['birth_precision'] = Variable<String>(birthPrecision.value);
    }
    if (remindBirthday.present) {
      map['remind_birthday'] = Variable<int>(remindBirthday.value);
    }
    if (remindLunarBirthday.present) {
      map['remind_lunar_birthday'] = Variable<int>(remindLunarBirthday.value);
    }
    if (customAppellation.present) {
      map['custom_appellation'] = Variable<String>(customAppellation.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (marriedIn.present) {
      map['married_in'] = Variable<int>(marriedIn.value);
    }
    if (isSelf.present) {
      map['is_self'] = Variable<int>(isSelf.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (inFamily.present) {
      map['in_family'] = Variable<int>(inFamily.value);
    }
    if (inCircle.present) {
      map['in_circle'] = Variable<int>(inCircle.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('realName: $realName, ')
          ..write('gender: $gender, ')
          ..write('birthDate: $birthDate, ')
          ..write('birthPrecision: $birthPrecision, ')
          ..write('remindBirthday: $remindBirthday, ')
          ..write('remindLunarBirthday: $remindLunarBirthday, ')
          ..write('customAppellation: $customAppellation, ')
          ..write('memo: $memo, ')
          ..write('marriedIn: $marriedIn, ')
          ..write('isSelf: $isSelf, ')
          ..write('photoPath: $photoPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('inFamily: $inFamily, ')
          ..write('inCircle: $inCircle')
          ..write(')'))
        .toString();
  }
}

class Anniversary extends Table with TableInfo<Anniversary, AnniversaryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Anniversary(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  late final GeneratedColumn<int> personId = GeneratedColumn<int>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES person(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, personId, label, date, sort];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'anniversary';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnniversaryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnniversaryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnniversaryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}person_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
    );
  }

  @override
  Anniversary createAlias(String alias) {
    return Anniversary(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class AnniversaryRow extends DataClass implements Insertable<AnniversaryRow> {
  final int id;
  final int personId;
  final String label;
  final String date;
  final int sort;
  const AnniversaryRow({
    required this.id,
    required this.personId,
    required this.label,
    required this.date,
    required this.sort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['person_id'] = Variable<int>(personId);
    map['label'] = Variable<String>(label);
    map['date'] = Variable<String>(date);
    map['sort'] = Variable<int>(sort);
    return map;
  }

  AnniversaryCompanion toCompanion(bool nullToAbsent) {
    return AnniversaryCompanion(
      id: Value(id),
      personId: Value(personId),
      label: Value(label),
      date: Value(date),
      sort: Value(sort),
    );
  }

  factory AnniversaryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnniversaryRow(
      id: serializer.fromJson<int>(json['id']),
      personId: serializer.fromJson<int>(json['person_id']),
      label: serializer.fromJson<String>(json['label']),
      date: serializer.fromJson<String>(json['date']),
      sort: serializer.fromJson<int>(json['sort']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'person_id': serializer.toJson<int>(personId),
      'label': serializer.toJson<String>(label),
      'date': serializer.toJson<String>(date),
      'sort': serializer.toJson<int>(sort),
    };
  }

  AnniversaryRow copyWith({
    int? id,
    int? personId,
    String? label,
    String? date,
    int? sort,
  }) => AnniversaryRow(
    id: id ?? this.id,
    personId: personId ?? this.personId,
    label: label ?? this.label,
    date: date ?? this.date,
    sort: sort ?? this.sort,
  );
  AnniversaryRow copyWithCompanion(AnniversaryCompanion data) {
    return AnniversaryRow(
      id: data.id.present ? data.id.value : this.id,
      personId: data.personId.present ? data.personId.value : this.personId,
      label: data.label.present ? data.label.value : this.label,
      date: data.date.present ? data.date.value : this.date,
      sort: data.sort.present ? data.sort.value : this.sort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnniversaryRow(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('label: $label, ')
          ..write('date: $date, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, personId, label, date, sort);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnniversaryRow &&
          other.id == this.id &&
          other.personId == this.personId &&
          other.label == this.label &&
          other.date == this.date &&
          other.sort == this.sort);
}

class AnniversaryCompanion extends UpdateCompanion<AnniversaryRow> {
  final Value<int> id;
  final Value<int> personId;
  final Value<String> label;
  final Value<String> date;
  final Value<int> sort;
  const AnniversaryCompanion({
    this.id = const Value.absent(),
    this.personId = const Value.absent(),
    this.label = const Value.absent(),
    this.date = const Value.absent(),
    this.sort = const Value.absent(),
  });
  AnniversaryCompanion.insert({
    this.id = const Value.absent(),
    required int personId,
    required String label,
    required String date,
    this.sort = const Value.absent(),
  }) : personId = Value(personId),
       label = Value(label),
       date = Value(date);
  static Insertable<AnniversaryRow> custom({
    Expression<int>? id,
    Expression<int>? personId,
    Expression<String>? label,
    Expression<String>? date,
    Expression<int>? sort,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personId != null) 'person_id': personId,
      if (label != null) 'label': label,
      if (date != null) 'date': date,
      if (sort != null) 'sort': sort,
    });
  }

  AnniversaryCompanion copyWith({
    Value<int>? id,
    Value<int>? personId,
    Value<String>? label,
    Value<String>? date,
    Value<int>? sort,
  }) {
    return AnniversaryCompanion(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      label: label ?? this.label,
      date: date ?? this.date,
      sort: sort ?? this.sort,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<int>(personId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnniversaryCompanion(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('label: $label, ')
          ..write('date: $date, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }
}

class Relationship extends Table with TableInfo<Relationship, RelationshipRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Relationship(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _fromIdMeta = const VerificationMeta('fromId');
  late final GeneratedColumn<int> fromId = GeneratedColumn<int>(
    'from_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES person(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _toIdMeta = const VerificationMeta('toId');
  late final GeneratedColumn<int> toId = GeneratedColumn<int>(
    'to_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES person(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fromId,
    toId,
    type,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'relationship';
  @override
  VerificationContext validateIntegrity(
    Insertable<RelationshipRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('from_id')) {
      context.handle(
        _fromIdMeta,
        fromId.isAcceptableOrUnknown(data['from_id']!, _fromIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fromIdMeta);
    }
    if (data.containsKey('to_id')) {
      context.handle(
        _toIdMeta,
        toId.isAcceptableOrUnknown(data['to_id']!, _toIdMeta),
      );
    } else if (isInserting) {
      context.missing(_toIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RelationshipRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RelationshipRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fromId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_id'],
      )!,
      toId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  Relationship createAlias(String alias) {
    return Relationship(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['CHECK(from_id <> to_id)'];
  @override
  bool get dontWriteConstraints => true;
}

class RelationshipRow extends DataClass implements Insertable<RelationshipRow> {
  final int id;
  final int fromId;
  final int toId;
  final String type;
  final String? note;
  final String createdAt;
  const RelationshipRow({
    required this.id,
    required this.fromId,
    required this.toId,
    required this.type,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['from_id'] = Variable<int>(fromId);
    map['to_id'] = Variable<int>(toId);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  RelationshipCompanion toCompanion(bool nullToAbsent) {
    return RelationshipCompanion(
      id: Value(id),
      fromId: Value(fromId),
      toId: Value(toId),
      type: Value(type),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory RelationshipRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RelationshipRow(
      id: serializer.fromJson<int>(json['id']),
      fromId: serializer.fromJson<int>(json['from_id']),
      toId: serializer.fromJson<int>(json['to_id']),
      type: serializer.fromJson<String>(json['type']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<String>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'from_id': serializer.toJson<int>(fromId),
      'to_id': serializer.toJson<int>(toId),
      'type': serializer.toJson<String>(type),
      'note': serializer.toJson<String?>(note),
      'created_at': serializer.toJson<String>(createdAt),
    };
  }

  RelationshipRow copyWith({
    int? id,
    int? fromId,
    int? toId,
    String? type,
    Value<String?> note = const Value.absent(),
    String? createdAt,
  }) => RelationshipRow(
    id: id ?? this.id,
    fromId: fromId ?? this.fromId,
    toId: toId ?? this.toId,
    type: type ?? this.type,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  RelationshipRow copyWithCompanion(RelationshipCompanion data) {
    return RelationshipRow(
      id: data.id.present ? data.id.value : this.id,
      fromId: data.fromId.present ? data.fromId.value : this.fromId,
      toId: data.toId.present ? data.toId.value : this.toId,
      type: data.type.present ? data.type.value : this.type,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RelationshipRow(')
          ..write('id: $id, ')
          ..write('fromId: $fromId, ')
          ..write('toId: $toId, ')
          ..write('type: $type, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fromId, toId, type, note, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RelationshipRow &&
          other.id == this.id &&
          other.fromId == this.fromId &&
          other.toId == this.toId &&
          other.type == this.type &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class RelationshipCompanion extends UpdateCompanion<RelationshipRow> {
  final Value<int> id;
  final Value<int> fromId;
  final Value<int> toId;
  final Value<String> type;
  final Value<String?> note;
  final Value<String> createdAt;
  const RelationshipCompanion({
    this.id = const Value.absent(),
    this.fromId = const Value.absent(),
    this.toId = const Value.absent(),
    this.type = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  RelationshipCompanion.insert({
    this.id = const Value.absent(),
    required int fromId,
    required int toId,
    required String type,
    this.note = const Value.absent(),
    required String createdAt,
  }) : fromId = Value(fromId),
       toId = Value(toId),
       type = Value(type),
       createdAt = Value(createdAt);
  static Insertable<RelationshipRow> custom({
    Expression<int>? id,
    Expression<int>? fromId,
    Expression<int>? toId,
    Expression<String>? type,
    Expression<String>? note,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fromId != null) 'from_id': fromId,
      if (toId != null) 'to_id': toId,
      if (type != null) 'type': type,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  RelationshipCompanion copyWith({
    Value<int>? id,
    Value<int>? fromId,
    Value<int>? toId,
    Value<String>? type,
    Value<String?>? note,
    Value<String>? createdAt,
  }) {
    return RelationshipCompanion(
      id: id ?? this.id,
      fromId: fromId ?? this.fromId,
      toId: toId ?? this.toId,
      type: type ?? this.type,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fromId.present) {
      map['from_id'] = Variable<int>(fromId.value);
    }
    if (toId.present) {
      map['to_id'] = Variable<int>(toId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RelationshipCompanion(')
          ..write('id: $id, ')
          ..write('fromId: $fromId, ')
          ..write('toId: $toId, ')
          ..write('type: $type, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class Tag extends Table with TableInfo<Tag, TagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Tag(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE COLLATE NOCASE',
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tag';
  @override
  VerificationContext validateIntegrity(
    Insertable<TagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  Tag createAlias(String alias) {
    return Tag(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class TagRow extends DataClass implements Insertable<TagRow> {
  final int id;
  final String name;
  const TagRow({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  TagCompanion toCompanion(bool nullToAbsent) {
    return TagCompanion(id: Value(id), name: Value(name));
  }

  factory TagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  TagRow copyWith({int? id, String? name}) =>
      TagRow(id: id ?? this.id, name: name ?? this.name);
  TagRow copyWithCompanion(TagCompanion data) {
    return TagRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagRow(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagRow && other.id == this.id && other.name == this.name);
}

class TagCompanion extends UpdateCompanion<TagRow> {
  final Value<int> id;
  final Value<String> name;
  const TagCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  TagCompanion.insert({this.id = const Value.absent(), required String name})
    : name = Value(name);
  static Insertable<TagRow> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  TagCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return TagCompanion(id: id ?? this.id, name: name ?? this.name);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class PersonTag extends Table with TableInfo<PersonTag, PersonTagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PersonTag(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  late final GeneratedColumn<int> personId = GeneratedColumn<int>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES person(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  late final GeneratedColumn<int> tagId = GeneratedColumn<int>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES tag(id)ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [personId, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'person_tag';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonTagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {personId, tagId};
  @override
  PersonTagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonTagRow(
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}person_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  PersonTag createAlias(String alias) {
    return PersonTag(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(person_id, tag_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PersonTagRow extends DataClass implements Insertable<PersonTagRow> {
  final int personId;
  final int tagId;
  const PersonTagRow({required this.personId, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['person_id'] = Variable<int>(personId);
    map['tag_id'] = Variable<int>(tagId);
    return map;
  }

  PersonTagCompanion toCompanion(bool nullToAbsent) {
    return PersonTagCompanion(personId: Value(personId), tagId: Value(tagId));
  }

  factory PersonTagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonTagRow(
      personId: serializer.fromJson<int>(json['person_id']),
      tagId: serializer.fromJson<int>(json['tag_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'person_id': serializer.toJson<int>(personId),
      'tag_id': serializer.toJson<int>(tagId),
    };
  }

  PersonTagRow copyWith({int? personId, int? tagId}) => PersonTagRow(
    personId: personId ?? this.personId,
    tagId: tagId ?? this.tagId,
  );
  PersonTagRow copyWithCompanion(PersonTagCompanion data) {
    return PersonTagRow(
      personId: data.personId.present ? data.personId.value : this.personId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonTagRow(')
          ..write('personId: $personId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(personId, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonTagRow &&
          other.personId == this.personId &&
          other.tagId == this.tagId);
}

class PersonTagCompanion extends UpdateCompanion<PersonTagRow> {
  final Value<int> personId;
  final Value<int> tagId;
  final Value<int> rowid;
  const PersonTagCompanion({
    this.personId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonTagCompanion.insert({
    required int personId,
    required int tagId,
    this.rowid = const Value.absent(),
  }) : personId = Value(personId),
       tagId = Value(tagId);
  static Insertable<PersonTagRow> custom({
    Expression<int>? personId,
    Expression<int>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (personId != null) 'person_id': personId,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonTagCompanion copyWith({
    Value<int>? personId,
    Value<int>? tagId,
    Value<int>? rowid,
  }) {
    return PersonTagCompanion(
      personId: personId ?? this.personId,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (personId.present) {
      map['person_id'] = Variable<int>(personId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<int>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonTagCompanion(')
          ..write('personId: $personId, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Event extends Table with TableInfo<Event, EventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Event(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (type IN (\'material\', \'experience\', \'milestone\'))',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _occurDateMeta = const VerificationMeta(
    'occurDate',
  );
  late final GeneratedColumn<String> occurDate = GeneratedColumn<String>(
    'occur_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (direction IN (\'income\', \'expense\'))',
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    title,
    detail,
    occurDate,
    direction,
    amountMinor,
    currency,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    if (data.containsKey('occur_date')) {
      context.handle(
        _occurDateMeta,
        occurDate.isAcceptableOrUnknown(data['occur_date']!, _occurDateMeta),
      );
    } else if (isInserting) {
      context.missing(_occurDateMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      ),
      occurDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occur_date'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      ),
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  Event createAlias(String alias) {
    return Event(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class EventRow extends DataClass implements Insertable<EventRow> {
  final int id;
  final String type;
  final String title;
  final String? detail;
  final String occurDate;
  final String? direction;
  final int? amountMinor;
  final String? currency;
  final String createdAt;
  final String updatedAt;
  const EventRow({
    required this.id,
    required this.type,
    required this.title,
    this.detail,
    required this.occurDate,
    this.direction,
    this.amountMinor,
    this.currency,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || detail != null) {
      map['detail'] = Variable<String>(detail);
    }
    map['occur_date'] = Variable<String>(occurDate);
    if (!nullToAbsent || direction != null) {
      map['direction'] = Variable<String>(direction);
    }
    if (!nullToAbsent || amountMinor != null) {
      map['amount_minor'] = Variable<int>(amountMinor);
    }
    if (!nullToAbsent || currency != null) {
      map['currency'] = Variable<String>(currency);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  EventCompanion toCompanion(bool nullToAbsent) {
    return EventCompanion(
      id: Value(id),
      type: Value(type),
      title: Value(title),
      detail: detail == null && nullToAbsent
          ? const Value.absent()
          : Value(detail),
      occurDate: Value(occurDate),
      direction: direction == null && nullToAbsent
          ? const Value.absent()
          : Value(direction),
      amountMinor: amountMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(amountMinor),
      currency: currency == null && nullToAbsent
          ? const Value.absent()
          : Value(currency),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory EventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventRow(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String>(json['title']),
      detail: serializer.fromJson<String?>(json['detail']),
      occurDate: serializer.fromJson<String>(json['occur_date']),
      direction: serializer.fromJson<String?>(json['direction']),
      amountMinor: serializer.fromJson<int?>(json['amount_minor']),
      currency: serializer.fromJson<String?>(json['currency']),
      createdAt: serializer.fromJson<String>(json['created_at']),
      updatedAt: serializer.fromJson<String>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String>(title),
      'detail': serializer.toJson<String?>(detail),
      'occur_date': serializer.toJson<String>(occurDate),
      'direction': serializer.toJson<String?>(direction),
      'amount_minor': serializer.toJson<int?>(amountMinor),
      'currency': serializer.toJson<String?>(currency),
      'created_at': serializer.toJson<String>(createdAt),
      'updated_at': serializer.toJson<String>(updatedAt),
    };
  }

  EventRow copyWith({
    int? id,
    String? type,
    String? title,
    Value<String?> detail = const Value.absent(),
    String? occurDate,
    Value<String?> direction = const Value.absent(),
    Value<int?> amountMinor = const Value.absent(),
    Value<String?> currency = const Value.absent(),
    String? createdAt,
    String? updatedAt,
  }) => EventRow(
    id: id ?? this.id,
    type: type ?? this.type,
    title: title ?? this.title,
    detail: detail.present ? detail.value : this.detail,
    occurDate: occurDate ?? this.occurDate,
    direction: direction.present ? direction.value : this.direction,
    amountMinor: amountMinor.present ? amountMinor.value : this.amountMinor,
    currency: currency.present ? currency.value : this.currency,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  EventRow copyWithCompanion(EventCompanion data) {
    return EventRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      detail: data.detail.present ? data.detail.value : this.detail,
      occurDate: data.occurDate.present ? data.occurDate.value : this.occurDate,
      direction: data.direction.present ? data.direction.value : this.direction,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('detail: $detail, ')
          ..write('occurDate: $occurDate, ')
          ..write('direction: $direction, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    title,
    detail,
    occurDate,
    direction,
    amountMinor,
    currency,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.title == this.title &&
          other.detail == this.detail &&
          other.occurDate == this.occurDate &&
          other.direction == this.direction &&
          other.amountMinor == this.amountMinor &&
          other.currency == this.currency &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class EventCompanion extends UpdateCompanion<EventRow> {
  final Value<int> id;
  final Value<String> type;
  final Value<String> title;
  final Value<String?> detail;
  final Value<String> occurDate;
  final Value<String?> direction;
  final Value<int?> amountMinor;
  final Value<String?> currency;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const EventCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.detail = const Value.absent(),
    this.occurDate = const Value.absent(),
    this.direction = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  EventCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    required String title,
    this.detail = const Value.absent(),
    required String occurDate,
    this.direction = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.currency = const Value.absent(),
    required String createdAt,
    required String updatedAt,
  }) : type = Value(type),
       title = Value(title),
       occurDate = Value(occurDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<EventRow> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? detail,
    Expression<String>? occurDate,
    Expression<String>? direction,
    Expression<int>? amountMinor,
    Expression<String>? currency,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (detail != null) 'detail': detail,
      if (occurDate != null) 'occur_date': occurDate,
      if (direction != null) 'direction': direction,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (currency != null) 'currency': currency,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  EventCompanion copyWith({
    Value<int>? id,
    Value<String>? type,
    Value<String>? title,
    Value<String?>? detail,
    Value<String>? occurDate,
    Value<String?>? direction,
    Value<int?>? amountMinor,
    Value<String?>? currency,
    Value<String>? createdAt,
    Value<String>? updatedAt,
  }) {
    return EventCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      detail: detail ?? this.detail,
      occurDate: occurDate ?? this.occurDate,
      direction: direction ?? this.direction,
      amountMinor: amountMinor ?? this.amountMinor,
      currency: currency ?? this.currency,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (occurDate.present) {
      map['occur_date'] = Variable<String>(occurDate.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('detail: $detail, ')
          ..write('occurDate: $occurDate, ')
          ..write('direction: $direction, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class EventPerson extends Table with TableInfo<EventPerson, EventPersonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  EventPerson(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  late final GeneratedColumn<int> eventId = GeneratedColumn<int>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES event(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  late final GeneratedColumn<int> personId = GeneratedColumn<int>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES person(id)ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [eventId, personId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event_person';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventPersonRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId, personId};
  @override
  EventPersonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventPersonRow(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}event_id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}person_id'],
      )!,
    );
  }

  @override
  EventPerson createAlias(String alias) {
    return EventPerson(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(event_id, person_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class EventPersonRow extends DataClass implements Insertable<EventPersonRow> {
  final int eventId;
  final int personId;
  const EventPersonRow({required this.eventId, required this.personId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<int>(eventId);
    map['person_id'] = Variable<int>(personId);
    return map;
  }

  EventPersonCompanion toCompanion(bool nullToAbsent) {
    return EventPersonCompanion(
      eventId: Value(eventId),
      personId: Value(personId),
    );
  }

  factory EventPersonRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventPersonRow(
      eventId: serializer.fromJson<int>(json['event_id']),
      personId: serializer.fromJson<int>(json['person_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'event_id': serializer.toJson<int>(eventId),
      'person_id': serializer.toJson<int>(personId),
    };
  }

  EventPersonRow copyWith({int? eventId, int? personId}) => EventPersonRow(
    eventId: eventId ?? this.eventId,
    personId: personId ?? this.personId,
  );
  EventPersonRow copyWithCompanion(EventPersonCompanion data) {
    return EventPersonRow(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      personId: data.personId.present ? data.personId.value : this.personId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventPersonRow(')
          ..write('eventId: $eventId, ')
          ..write('personId: $personId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(eventId, personId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventPersonRow &&
          other.eventId == this.eventId &&
          other.personId == this.personId);
}

class EventPersonCompanion extends UpdateCompanion<EventPersonRow> {
  final Value<int> eventId;
  final Value<int> personId;
  final Value<int> rowid;
  const EventPersonCompanion({
    this.eventId = const Value.absent(),
    this.personId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventPersonCompanion.insert({
    required int eventId,
    required int personId,
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       personId = Value(personId);
  static Insertable<EventPersonRow> custom({
    Expression<int>? eventId,
    Expression<int>? personId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (personId != null) 'person_id': personId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventPersonCompanion copyWith({
    Value<int>? eventId,
    Value<int>? personId,
    Value<int>? rowid,
  }) {
    return EventPersonCompanion(
      eventId: eventId ?? this.eventId,
      personId: personId ?? this.personId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<int>(eventId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<int>(personId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventPersonCompanion(')
          ..write('eventId: $eventId, ')
          ..write('personId: $personId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class EventTag extends Table with TableInfo<EventTag, EventTagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  EventTag(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  late final GeneratedColumn<int> eventId = GeneratedColumn<int>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES event(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  late final GeneratedColumn<int> tagId = GeneratedColumn<int>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES tag(id)ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [eventId, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event_tag';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventTagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId, tagId};
  @override
  EventTagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventTagRow(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}event_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  EventTag createAlias(String alias) {
    return EventTag(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['PRIMARY KEY(event_id, tag_id)'];
  @override
  bool get dontWriteConstraints => true;
}

class EventTagRow extends DataClass implements Insertable<EventTagRow> {
  final int eventId;
  final int tagId;
  const EventTagRow({required this.eventId, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<int>(eventId);
    map['tag_id'] = Variable<int>(tagId);
    return map;
  }

  EventTagCompanion toCompanion(bool nullToAbsent) {
    return EventTagCompanion(eventId: Value(eventId), tagId: Value(tagId));
  }

  factory EventTagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventTagRow(
      eventId: serializer.fromJson<int>(json['event_id']),
      tagId: serializer.fromJson<int>(json['tag_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'event_id': serializer.toJson<int>(eventId),
      'tag_id': serializer.toJson<int>(tagId),
    };
  }

  EventTagRow copyWith({int? eventId, int? tagId}) =>
      EventTagRow(eventId: eventId ?? this.eventId, tagId: tagId ?? this.tagId);
  EventTagRow copyWithCompanion(EventTagCompanion data) {
    return EventTagRow(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventTagRow(')
          ..write('eventId: $eventId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(eventId, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventTagRow &&
          other.eventId == this.eventId &&
          other.tagId == this.tagId);
}

class EventTagCompanion extends UpdateCompanion<EventTagRow> {
  final Value<int> eventId;
  final Value<int> tagId;
  final Value<int> rowid;
  const EventTagCompanion({
    this.eventId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventTagCompanion.insert({
    required int eventId,
    required int tagId,
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       tagId = Value(tagId);
  static Insertable<EventTagRow> custom({
    Expression<int>? eventId,
    Expression<int>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventTagCompanion copyWith({
    Value<int>? eventId,
    Value<int>? tagId,
    Value<int>? rowid,
  }) {
    return EventTagCompanion(
      eventId: eventId ?? this.eventId,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<int>(eventId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<int>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventTagCompanion(')
          ..write('eventId: $eventId, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class EventPhoto extends Table with TableInfo<EventPhoto, EventPhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  EventPhoto(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  late final GeneratedColumn<int> eventId = GeneratedColumn<int>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES event(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, eventId, path, sort];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event_photo';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventPhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventPhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventPhotoRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}event_id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
    );
  }

  @override
  EventPhoto createAlias(String alias) {
    return EventPhoto(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class EventPhotoRow extends DataClass implements Insertable<EventPhotoRow> {
  final int id;
  final int eventId;
  final String path;
  final int sort;
  const EventPhotoRow({
    required this.id,
    required this.eventId,
    required this.path,
    required this.sort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['event_id'] = Variable<int>(eventId);
    map['path'] = Variable<String>(path);
    map['sort'] = Variable<int>(sort);
    return map;
  }

  EventPhotoCompanion toCompanion(bool nullToAbsent) {
    return EventPhotoCompanion(
      id: Value(id),
      eventId: Value(eventId),
      path: Value(path),
      sort: Value(sort),
    );
  }

  factory EventPhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventPhotoRow(
      id: serializer.fromJson<int>(json['id']),
      eventId: serializer.fromJson<int>(json['event_id']),
      path: serializer.fromJson<String>(json['path']),
      sort: serializer.fromJson<int>(json['sort']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'event_id': serializer.toJson<int>(eventId),
      'path': serializer.toJson<String>(path),
      'sort': serializer.toJson<int>(sort),
    };
  }

  EventPhotoRow copyWith({int? id, int? eventId, String? path, int? sort}) =>
      EventPhotoRow(
        id: id ?? this.id,
        eventId: eventId ?? this.eventId,
        path: path ?? this.path,
        sort: sort ?? this.sort,
      );
  EventPhotoRow copyWithCompanion(EventPhotoCompanion data) {
    return EventPhotoRow(
      id: data.id.present ? data.id.value : this.id,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      path: data.path.present ? data.path.value : this.path,
      sort: data.sort.present ? data.sort.value : this.sort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventPhotoRow(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('path: $path, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, eventId, path, sort);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventPhotoRow &&
          other.id == this.id &&
          other.eventId == this.eventId &&
          other.path == this.path &&
          other.sort == this.sort);
}

class EventPhotoCompanion extends UpdateCompanion<EventPhotoRow> {
  final Value<int> id;
  final Value<int> eventId;
  final Value<String> path;
  final Value<int> sort;
  const EventPhotoCompanion({
    this.id = const Value.absent(),
    this.eventId = const Value.absent(),
    this.path = const Value.absent(),
    this.sort = const Value.absent(),
  });
  EventPhotoCompanion.insert({
    this.id = const Value.absent(),
    required int eventId,
    required String path,
    this.sort = const Value.absent(),
  }) : eventId = Value(eventId),
       path = Value(path);
  static Insertable<EventPhotoRow> custom({
    Expression<int>? id,
    Expression<int>? eventId,
    Expression<String>? path,
    Expression<int>? sort,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventId != null) 'event_id': eventId,
      if (path != null) 'path': path,
      if (sort != null) 'sort': sort,
    });
  }

  EventPhotoCompanion copyWith({
    Value<int>? id,
    Value<int>? eventId,
    Value<String>? path,
    Value<int>? sort,
  }) {
    return EventPhotoCompanion(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      path: path ?? this.path,
      sort: sort ?? this.sort,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<int>(eventId.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventPhotoCompanion(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('path: $path, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }
}

abstract class _$FolksDb extends GeneratedDatabase {
  _$FolksDb(QueryExecutor e) : super(e);
  $FolksDbManager get managers => $FolksDbManager(this);
  late final Person person = Person(this);
  late final Index personOneSelf = Index(
    'person_one_self',
    'CREATE UNIQUE INDEX person_one_self ON person (is_self) WHERE is_self = 1',
  );
  late final Anniversary anniversary = Anniversary(this);
  late final Index anniversaryPerson = Index(
    'anniversary_person',
    'CREATE INDEX anniversary_person ON anniversary (person_id)',
  );
  late final Relationship relationship = Relationship(this);
  late final Index relationshipFrom = Index(
    'relationship_from',
    'CREATE INDEX relationship_from ON relationship (from_id)',
  );
  late final Index relationshipTo = Index(
    'relationship_to',
    'CREATE INDEX relationship_to ON relationship (to_id)',
  );
  late final Index relationshipOneParent = Index(
    'relationship_one_parent',
    'CREATE UNIQUE INDEX relationship_one_parent ON relationship (from_id, type) WHERE type IN (\'father\', \'mother\')',
  );
  late final Tag tag = Tag(this);
  late final PersonTag personTag = PersonTag(this);
  late final Event event = Event(this);
  late final Index eventDate = Index(
    'event_date',
    'CREATE INDEX event_date ON event (occur_date)',
  );
  late final EventPerson eventPerson = EventPerson(this);
  late final Index eventPersonPerson = Index(
    'event_person_person',
    'CREATE INDEX event_person_person ON event_person (person_id)',
  );
  late final EventTag eventTag = EventTag(this);
  late final EventPhoto eventPhoto = EventPhoto(this);
  late final Index eventPhotoEvent = Index(
    'event_photo_event',
    'CREATE INDEX event_photo_event ON event_photo (event_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    person,
    personOneSelf,
    anniversary,
    anniversaryPerson,
    relationship,
    relationshipFrom,
    relationshipTo,
    relationshipOneParent,
    tag,
    personTag,
    event,
    eventDate,
    eventPerson,
    eventPersonPerson,
    eventTag,
    eventPhoto,
    eventPhotoEvent,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'person',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('anniversary', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'person',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('relationship', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'person',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('relationship', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'person',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('person_tag', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tag',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('person_tag', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'event',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('event_person', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'person',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('event_person', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'event',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('event_tag', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tag',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('event_tag', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'event',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('event_photo', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $PersonCreateCompanionBuilder =
    PersonCompanion Function({
      Value<int> id,
      required String name,
      Value<String?> realName,
      Value<String> gender,
      Value<String?> birthDate,
      Value<String> birthPrecision,
      Value<int> remindBirthday,
      Value<int> remindLunarBirthday,
      Value<String?> customAppellation,
      Value<String?> memo,
      Value<int> marriedIn,
      Value<int> isSelf,
      Value<String?> photoPath,
      required String createdAt,
      required String updatedAt,
      Value<int> inFamily,
      Value<int> inCircle,
    });
typedef $PersonUpdateCompanionBuilder =
    PersonCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> realName,
      Value<String> gender,
      Value<String?> birthDate,
      Value<String> birthPrecision,
      Value<int> remindBirthday,
      Value<int> remindLunarBirthday,
      Value<String?> customAppellation,
      Value<String?> memo,
      Value<int> marriedIn,
      Value<int> isSelf,
      Value<String?> photoPath,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> inFamily,
      Value<int> inCircle,
    });

final class $PersonReferences
    extends BaseReferences<_$FolksDb, Person, PersonRow> {
  $PersonReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Anniversary, List<AnniversaryRow>>
  _anniversaryRefsTable(_$FolksDb db) => MultiTypedResultKey.fromTable(
    db.anniversary,
    aliasName: 'person__id__anniversary__person_id',
  );

  $AnniversaryProcessedTableManager get anniversaryRefs {
    final manager = $AnniversaryTableManager(
      $_db,
      $_db.anniversary,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_anniversaryRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<PersonTag, List<PersonTagRow>> _personTagRefsTable(
    _$FolksDb db,
  ) => MultiTypedResultKey.fromTable(
    db.personTag,
    aliasName: 'person__id__person_tag__person_id',
  );

  $PersonTagProcessedTableManager get personTagRefs {
    final manager = $PersonTagTableManager(
      $_db,
      $_db.personTag,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_personTagRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<EventPerson, List<EventPersonRow>>
  _eventPersonRefsTable(_$FolksDb db) => MultiTypedResultKey.fromTable(
    db.eventPerson,
    aliasName: 'person__id__event_person__person_id',
  );

  $EventPersonProcessedTableManager get eventPersonRefs {
    final manager = $EventPersonTableManager(
      $_db,
      $_db.eventPerson,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_eventPersonRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $PersonFilterComposer extends Composer<_$FolksDb, Person> {
  $PersonFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get realName => $composableBuilder(
    column: $table.realName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get birthDate => $composableBuilder(
    column: $table.birthDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get birthPrecision => $composableBuilder(
    column: $table.birthPrecision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remindBirthday => $composableBuilder(
    column: $table.remindBirthday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remindLunarBirthday => $composableBuilder(
    column: $table.remindLunarBirthday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customAppellation => $composableBuilder(
    column: $table.customAppellation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memo => $composableBuilder(
    column: $table.memo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get marriedIn => $composableBuilder(
    column: $table.marriedIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isSelf => $composableBuilder(
    column: $table.isSelf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get inFamily => $composableBuilder(
    column: $table.inFamily,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get inCircle => $composableBuilder(
    column: $table.inCircle,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> anniversaryRefs(
    Expression<bool> Function($AnniversaryFilterComposer f) f,
  ) {
    final $AnniversaryFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.anniversary,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AnniversaryFilterComposer(
            $db: $db,
            $table: $db.anniversary,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> personTagRefs(
    Expression<bool> Function($PersonTagFilterComposer f) f,
  ) {
    final $PersonTagFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.personTag,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonTagFilterComposer(
            $db: $db,
            $table: $db.personTag,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventPersonRefs(
    Expression<bool> Function($EventPersonFilterComposer f) f,
  ) {
    final $EventPersonFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventPerson,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventPersonFilterComposer(
            $db: $db,
            $table: $db.eventPerson,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $PersonOrderingComposer extends Composer<_$FolksDb, Person> {
  $PersonOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get realName => $composableBuilder(
    column: $table.realName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get birthDate => $composableBuilder(
    column: $table.birthDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get birthPrecision => $composableBuilder(
    column: $table.birthPrecision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remindBirthday => $composableBuilder(
    column: $table.remindBirthday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remindLunarBirthday => $composableBuilder(
    column: $table.remindLunarBirthday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customAppellation => $composableBuilder(
    column: $table.customAppellation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memo => $composableBuilder(
    column: $table.memo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get marriedIn => $composableBuilder(
    column: $table.marriedIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isSelf => $composableBuilder(
    column: $table.isSelf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get inFamily => $composableBuilder(
    column: $table.inFamily,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get inCircle => $composableBuilder(
    column: $table.inCircle,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PersonAnnotationComposer extends Composer<_$FolksDb, Person> {
  $PersonAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get realName =>
      $composableBuilder(column: $table.realName, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get birthDate =>
      $composableBuilder(column: $table.birthDate, builder: (column) => column);

  GeneratedColumn<String> get birthPrecision => $composableBuilder(
    column: $table.birthPrecision,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remindBirthday => $composableBuilder(
    column: $table.remindBirthday,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remindLunarBirthday => $composableBuilder(
    column: $table.remindLunarBirthday,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customAppellation => $composableBuilder(
    column: $table.customAppellation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get memo =>
      $composableBuilder(column: $table.memo, builder: (column) => column);

  GeneratedColumn<int> get marriedIn =>
      $composableBuilder(column: $table.marriedIn, builder: (column) => column);

  GeneratedColumn<int> get isSelf =>
      $composableBuilder(column: $table.isSelf, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get inFamily =>
      $composableBuilder(column: $table.inFamily, builder: (column) => column);

  GeneratedColumn<int> get inCircle =>
      $composableBuilder(column: $table.inCircle, builder: (column) => column);

  Expression<T> anniversaryRefs<T extends Object>(
    Expression<T> Function($AnniversaryAnnotationComposer a) f,
  ) {
    final $AnniversaryAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.anniversary,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AnniversaryAnnotationComposer(
            $db: $db,
            $table: $db.anniversary,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> personTagRefs<T extends Object>(
    Expression<T> Function($PersonTagAnnotationComposer a) f,
  ) {
    final $PersonTagAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.personTag,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonTagAnnotationComposer(
            $db: $db,
            $table: $db.personTag,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventPersonRefs<T extends Object>(
    Expression<T> Function($EventPersonAnnotationComposer a) f,
  ) {
    final $EventPersonAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventPerson,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventPersonAnnotationComposer(
            $db: $db,
            $table: $db.eventPerson,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $PersonTableManager
    extends
        RootTableManager<
          _$FolksDb,
          Person,
          PersonRow,
          $PersonFilterComposer,
          $PersonOrderingComposer,
          $PersonAnnotationComposer,
          $PersonCreateCompanionBuilder,
          $PersonUpdateCompanionBuilder,
          (PersonRow, $PersonReferences),
          PersonRow,
          PrefetchHooks Function({
            bool anniversaryRefs,
            bool personTagRefs,
            bool eventPersonRefs,
          })
        > {
  $PersonTableManager(_$FolksDb db, Person table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PersonFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PersonOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PersonAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> realName = const Value.absent(),
                Value<String> gender = const Value.absent(),
                Value<String?> birthDate = const Value.absent(),
                Value<String> birthPrecision = const Value.absent(),
                Value<int> remindBirthday = const Value.absent(),
                Value<int> remindLunarBirthday = const Value.absent(),
                Value<String?> customAppellation = const Value.absent(),
                Value<String?> memo = const Value.absent(),
                Value<int> marriedIn = const Value.absent(),
                Value<int> isSelf = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> inFamily = const Value.absent(),
                Value<int> inCircle = const Value.absent(),
              }) => PersonCompanion(
                id: id,
                name: name,
                realName: realName,
                gender: gender,
                birthDate: birthDate,
                birthPrecision: birthPrecision,
                remindBirthday: remindBirthday,
                remindLunarBirthday: remindLunarBirthday,
                customAppellation: customAppellation,
                memo: memo,
                marriedIn: marriedIn,
                isSelf: isSelf,
                photoPath: photoPath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                inFamily: inFamily,
                inCircle: inCircle,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> realName = const Value.absent(),
                Value<String> gender = const Value.absent(),
                Value<String?> birthDate = const Value.absent(),
                Value<String> birthPrecision = const Value.absent(),
                Value<int> remindBirthday = const Value.absent(),
                Value<int> remindLunarBirthday = const Value.absent(),
                Value<String?> customAppellation = const Value.absent(),
                Value<String?> memo = const Value.absent(),
                Value<int> marriedIn = const Value.absent(),
                Value<int> isSelf = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> inFamily = const Value.absent(),
                Value<int> inCircle = const Value.absent(),
              }) => PersonCompanion.insert(
                id: id,
                name: name,
                realName: realName,
                gender: gender,
                birthDate: birthDate,
                birthPrecision: birthPrecision,
                remindBirthday: remindBirthday,
                remindLunarBirthday: remindLunarBirthday,
                customAppellation: customAppellation,
                memo: memo,
                marriedIn: marriedIn,
                isSelf: isSelf,
                photoPath: photoPath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                inFamily: inFamily,
                inCircle: inCircle,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Person, PersonRow>(table),
                  $PersonReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                anniversaryRefs = false,
                personTagRefs = false,
                eventPersonRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (anniversaryRefs) db.anniversary,
                    if (personTagRefs) db.personTag,
                    if (eventPersonRefs) db.eventPerson,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (anniversaryRefs)
                        await $_getPrefetchedDataByColumns<
                          PersonRow,
                          Person,
                          AnniversaryRow,
                          Anniversary
                        >(
                          currentTable: table,
                          referencedTable: $PersonReferences
                              ._anniversaryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $PersonReferences(db, table, p0).anniversaryRefs,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                      if (personTagRefs)
                        await $_getPrefetchedDataByColumns<
                          PersonRow,
                          Person,
                          PersonTagRow,
                          PersonTag
                        >(
                          currentTable: table,
                          referencedTable: $PersonReferences
                              ._personTagRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $PersonReferences(db, table, p0).personTagRefs,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                      if (eventPersonRefs)
                        await $_getPrefetchedDataByColumns<
                          PersonRow,
                          Person,
                          EventPersonRow,
                          EventPerson
                        >(
                          currentTable: table,
                          referencedTable: $PersonReferences
                              ._eventPersonRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $PersonReferences(db, table, p0).eventPersonRefs,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $PersonProcessedTableManager =
    ProcessedTableManager<
      _$FolksDb,
      Person,
      PersonRow,
      $PersonFilterComposer,
      $PersonOrderingComposer,
      $PersonAnnotationComposer,
      $PersonCreateCompanionBuilder,
      $PersonUpdateCompanionBuilder,
      (PersonRow, $PersonReferences),
      PersonRow,
      PrefetchHooks Function({
        bool anniversaryRefs,
        bool personTagRefs,
        bool eventPersonRefs,
      })
    >;
typedef $AnniversaryCreateCompanionBuilder =
    AnniversaryCompanion Function({
      Value<int> id,
      required int personId,
      required String label,
      required String date,
      Value<int> sort,
    });
typedef $AnniversaryUpdateCompanionBuilder =
    AnniversaryCompanion Function({
      Value<int> id,
      Value<int> personId,
      Value<String> label,
      Value<String> date,
      Value<int> sort,
    });

final class $AnniversaryReferences
    extends BaseReferences<_$FolksDb, Anniversary, AnniversaryRow> {
  $AnniversaryReferences(super.$_db, super.$_table, super.$_typedResult);

  static Person _personIdTable(_$FolksDb db) =>
      db.person.createAlias('anniversary__person_id__person__id');

  $PersonProcessedTableManager get personId {
    final $_column = $_itemColumn<int>('person_id')!;

    final manager = $PersonTableManager(
      $_db,
      $_db.person,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $AnniversaryFilterComposer extends Composer<_$FolksDb, Anniversary> {
  $AnniversaryFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  $PersonFilterComposer get personId {
    final $PersonFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonFilterComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AnniversaryOrderingComposer extends Composer<_$FolksDb, Anniversary> {
  $AnniversaryOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  $PersonOrderingComposer get personId {
    final $PersonOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonOrderingComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AnniversaryAnnotationComposer extends Composer<_$FolksDb, Anniversary> {
  $AnniversaryAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  $PersonAnnotationComposer get personId {
    final $PersonAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonAnnotationComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AnniversaryTableManager
    extends
        RootTableManager<
          _$FolksDb,
          Anniversary,
          AnniversaryRow,
          $AnniversaryFilterComposer,
          $AnniversaryOrderingComposer,
          $AnniversaryAnnotationComposer,
          $AnniversaryCreateCompanionBuilder,
          $AnniversaryUpdateCompanionBuilder,
          (AnniversaryRow, $AnniversaryReferences),
          AnniversaryRow,
          PrefetchHooks Function({bool personId})
        > {
  $AnniversaryTableManager(_$FolksDb db, Anniversary table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AnniversaryFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AnniversaryOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AnniversaryAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> personId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int> sort = const Value.absent(),
              }) => AnniversaryCompanion(
                id: id,
                personId: personId,
                label: label,
                date: date,
                sort: sort,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int personId,
                required String label,
                required String date,
                Value<int> sort = const Value.absent(),
              }) => AnniversaryCompanion.insert(
                id: id,
                personId: personId,
                label: label,
                date: date,
                sort: sort,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Anniversary, AnniversaryRow>(table),
                  $AnniversaryReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({personId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (personId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.personId,
                                referencedTable: $AnniversaryReferences
                                    ._personIdTable(db),
                                referencedColumn: $AnniversaryReferences
                                    ._personIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $AnniversaryProcessedTableManager =
    ProcessedTableManager<
      _$FolksDb,
      Anniversary,
      AnniversaryRow,
      $AnniversaryFilterComposer,
      $AnniversaryOrderingComposer,
      $AnniversaryAnnotationComposer,
      $AnniversaryCreateCompanionBuilder,
      $AnniversaryUpdateCompanionBuilder,
      (AnniversaryRow, $AnniversaryReferences),
      AnniversaryRow,
      PrefetchHooks Function({bool personId})
    >;
typedef $RelationshipCreateCompanionBuilder =
    RelationshipCompanion Function({
      Value<int> id,
      required int fromId,
      required int toId,
      required String type,
      Value<String?> note,
      required String createdAt,
    });
typedef $RelationshipUpdateCompanionBuilder =
    RelationshipCompanion Function({
      Value<int> id,
      Value<int> fromId,
      Value<int> toId,
      Value<String> type,
      Value<String?> note,
      Value<String> createdAt,
    });

final class $RelationshipReferences
    extends BaseReferences<_$FolksDb, Relationship, RelationshipRow> {
  $RelationshipReferences(super.$_db, super.$_table, super.$_typedResult);

  static Person _fromIdTable(_$FolksDb db) =>
      db.person.createAlias('relationship__from_id__person__id');

  $PersonProcessedTableManager get fromId {
    final $_column = $_itemColumn<int>('from_id')!;

    final manager = $PersonTableManager(
      $_db,
      $_db.person,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fromIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Person _toIdTable(_$FolksDb db) =>
      db.person.createAlias('relationship__to_id__person__id');

  $PersonProcessedTableManager get toId {
    final $_column = $_itemColumn<int>('to_id')!;

    final manager = $PersonTableManager(
      $_db,
      $_db.person,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_toIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $RelationshipFilterComposer extends Composer<_$FolksDb, Relationship> {
  $RelationshipFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $PersonFilterComposer get fromId {
    final $PersonFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromId,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonFilterComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $PersonFilterComposer get toId {
    final $PersonFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toId,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonFilterComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RelationshipOrderingComposer extends Composer<_$FolksDb, Relationship> {
  $RelationshipOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $PersonOrderingComposer get fromId {
    final $PersonOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromId,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonOrderingComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $PersonOrderingComposer get toId {
    final $PersonOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toId,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonOrderingComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RelationshipAnnotationComposer
    extends Composer<_$FolksDb, Relationship> {
  $RelationshipAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $PersonAnnotationComposer get fromId {
    final $PersonAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromId,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonAnnotationComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $PersonAnnotationComposer get toId {
    final $PersonAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toId,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonAnnotationComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $RelationshipTableManager
    extends
        RootTableManager<
          _$FolksDb,
          Relationship,
          RelationshipRow,
          $RelationshipFilterComposer,
          $RelationshipOrderingComposer,
          $RelationshipAnnotationComposer,
          $RelationshipCreateCompanionBuilder,
          $RelationshipUpdateCompanionBuilder,
          (RelationshipRow, $RelationshipReferences),
          RelationshipRow,
          PrefetchHooks Function({bool fromId, bool toId})
        > {
  $RelationshipTableManager(_$FolksDb db, Relationship table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $RelationshipFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $RelationshipOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $RelationshipAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> fromId = const Value.absent(),
                Value<int> toId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
              }) => RelationshipCompanion(
                id: id,
                fromId: fromId,
                toId: toId,
                type: type,
                note: note,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int fromId,
                required int toId,
                required String type,
                Value<String?> note = const Value.absent(),
                required String createdAt,
              }) => RelationshipCompanion.insert(
                id: id,
                fromId: fromId,
                toId: toId,
                type: type,
                note: note,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Relationship, RelationshipRow>(table),
                  $RelationshipReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({fromId = false, toId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (fromId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.fromId,
                                referencedTable: $RelationshipReferences
                                    ._fromIdTable(db),
                                referencedColumn: $RelationshipReferences
                                    ._fromIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (toId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.toId,
                                referencedTable: $RelationshipReferences
                                    ._toIdTable(db),
                                referencedColumn: $RelationshipReferences
                                    ._toIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $RelationshipProcessedTableManager =
    ProcessedTableManager<
      _$FolksDb,
      Relationship,
      RelationshipRow,
      $RelationshipFilterComposer,
      $RelationshipOrderingComposer,
      $RelationshipAnnotationComposer,
      $RelationshipCreateCompanionBuilder,
      $RelationshipUpdateCompanionBuilder,
      (RelationshipRow, $RelationshipReferences),
      RelationshipRow,
      PrefetchHooks Function({bool fromId, bool toId})
    >;
typedef $TagCreateCompanionBuilder =
    TagCompanion Function({Value<int> id, required String name});
typedef $TagUpdateCompanionBuilder =
    TagCompanion Function({Value<int> id, Value<String> name});

final class $TagReferences extends BaseReferences<_$FolksDb, Tag, TagRow> {
  $TagReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<PersonTag, List<PersonTagRow>> _personTagRefsTable(
    _$FolksDb db,
  ) => MultiTypedResultKey.fromTable(
    db.personTag,
    aliasName: 'tag__id__person_tag__tag_id',
  );

  $PersonTagProcessedTableManager get personTagRefs {
    final manager = $PersonTagTableManager(
      $_db,
      $_db.personTag,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_personTagRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<EventTag, List<EventTagRow>> _eventTagRefsTable(
    _$FolksDb db,
  ) => MultiTypedResultKey.fromTable(
    db.eventTag,
    aliasName: 'tag__id__event_tag__tag_id',
  );

  $EventTagProcessedTableManager get eventTagRefs {
    final manager = $EventTagTableManager(
      $_db,
      $_db.eventTag,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_eventTagRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $TagFilterComposer extends Composer<_$FolksDb, Tag> {
  $TagFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> personTagRefs(
    Expression<bool> Function($PersonTagFilterComposer f) f,
  ) {
    final $PersonTagFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.personTag,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonTagFilterComposer(
            $db: $db,
            $table: $db.personTag,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventTagRefs(
    Expression<bool> Function($EventTagFilterComposer f) f,
  ) {
    final $EventTagFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventTag,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventTagFilterComposer(
            $db: $db,
            $table: $db.eventTag,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $TagOrderingComposer extends Composer<_$FolksDb, Tag> {
  $TagOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TagAnnotationComposer extends Composer<_$FolksDb, Tag> {
  $TagAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> personTagRefs<T extends Object>(
    Expression<T> Function($PersonTagAnnotationComposer a) f,
  ) {
    final $PersonTagAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.personTag,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonTagAnnotationComposer(
            $db: $db,
            $table: $db.personTag,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventTagRefs<T extends Object>(
    Expression<T> Function($EventTagAnnotationComposer a) f,
  ) {
    final $EventTagAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventTag,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventTagAnnotationComposer(
            $db: $db,
            $table: $db.eventTag,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $TagTableManager
    extends
        RootTableManager<
          _$FolksDb,
          Tag,
          TagRow,
          $TagFilterComposer,
          $TagOrderingComposer,
          $TagAnnotationComposer,
          $TagCreateCompanionBuilder,
          $TagUpdateCompanionBuilder,
          (TagRow, $TagReferences),
          TagRow,
          PrefetchHooks Function({bool personTagRefs, bool eventTagRefs})
        > {
  $TagTableManager(_$FolksDb db, Tag table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TagFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TagOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TagAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
              }) => TagCompanion(id: id, name: name),
          createCompanionCallback:
              ({Value<int> id = const Value.absent(), required String name}) =>
                  TagCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Tag, TagRow>(table),
                  $TagReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({personTagRefs = false, eventTagRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (personTagRefs) db.personTag,
                    if (eventTagRefs) db.eventTag,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (personTagRefs)
                        await $_getPrefetchedDataByColumns<
                          TagRow,
                          Tag,
                          PersonTagRow,
                          PersonTag
                        >(
                          currentTable: table,
                          referencedTable: $TagReferences._personTagRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $TagReferences(db, table, p0).personTagRefs,
                          currentColumn: 'id',
                          referencedColumn: 'tag_id',
                          typedResults: items,
                        ),
                      if (eventTagRefs)
                        await $_getPrefetchedDataByColumns<
                          TagRow,
                          Tag,
                          EventTagRow,
                          EventTag
                        >(
                          currentTable: table,
                          referencedTable: $TagReferences._eventTagRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $TagReferences(db, table, p0).eventTagRefs,
                          currentColumn: 'id',
                          referencedColumn: 'tag_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $TagProcessedTableManager =
    ProcessedTableManager<
      _$FolksDb,
      Tag,
      TagRow,
      $TagFilterComposer,
      $TagOrderingComposer,
      $TagAnnotationComposer,
      $TagCreateCompanionBuilder,
      $TagUpdateCompanionBuilder,
      (TagRow, $TagReferences),
      TagRow,
      PrefetchHooks Function({bool personTagRefs, bool eventTagRefs})
    >;
typedef $PersonTagCreateCompanionBuilder =
    PersonTagCompanion Function({
      required int personId,
      required int tagId,
      Value<int> rowid,
    });
typedef $PersonTagUpdateCompanionBuilder =
    PersonTagCompanion Function({
      Value<int> personId,
      Value<int> tagId,
      Value<int> rowid,
    });

final class $PersonTagReferences
    extends BaseReferences<_$FolksDb, PersonTag, PersonTagRow> {
  $PersonTagReferences(super.$_db, super.$_table, super.$_typedResult);

  static Person _personIdTable(_$FolksDb db) =>
      db.person.createAlias('person_tag__person_id__person__id');

  $PersonProcessedTableManager get personId {
    final $_column = $_itemColumn<int>('person_id')!;

    final manager = $PersonTableManager(
      $_db,
      $_db.person,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Tag _tagIdTable(_$FolksDb db) =>
      db.tag.createAlias('person_tag__tag_id__tag__id');

  $TagProcessedTableManager get tagId {
    final $_column = $_itemColumn<int>('tag_id')!;

    final manager = $TagTableManager(
      $_db,
      $_db.tag,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PersonTagFilterComposer extends Composer<_$FolksDb, PersonTag> {
  $PersonTagFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $PersonFilterComposer get personId {
    final $PersonFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonFilterComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TagFilterComposer get tagId {
    final $TagFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tag,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TagFilterComposer(
            $db: $db,
            $table: $db.tag,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PersonTagOrderingComposer extends Composer<_$FolksDb, PersonTag> {
  $PersonTagOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $PersonOrderingComposer get personId {
    final $PersonOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonOrderingComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TagOrderingComposer get tagId {
    final $TagOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tag,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TagOrderingComposer(
            $db: $db,
            $table: $db.tag,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PersonTagAnnotationComposer extends Composer<_$FolksDb, PersonTag> {
  $PersonTagAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $PersonAnnotationComposer get personId {
    final $PersonAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonAnnotationComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TagAnnotationComposer get tagId {
    final $TagAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tag,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TagAnnotationComposer(
            $db: $db,
            $table: $db.tag,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PersonTagTableManager
    extends
        RootTableManager<
          _$FolksDb,
          PersonTag,
          PersonTagRow,
          $PersonTagFilterComposer,
          $PersonTagOrderingComposer,
          $PersonTagAnnotationComposer,
          $PersonTagCreateCompanionBuilder,
          $PersonTagUpdateCompanionBuilder,
          (PersonTagRow, $PersonTagReferences),
          PersonTagRow,
          PrefetchHooks Function({bool personId, bool tagId})
        > {
  $PersonTagTableManager(_$FolksDb db, PersonTag table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PersonTagFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PersonTagOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PersonTagAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> personId = const Value.absent(),
                Value<int> tagId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonTagCompanion(
                personId: personId,
                tagId: tagId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int personId,
                required int tagId,
                Value<int> rowid = const Value.absent(),
              }) => PersonTagCompanion.insert(
                personId: personId,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PersonTag, PersonTagRow>(table),
                  $PersonTagReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({personId = false, tagId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (personId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.personId,
                                referencedTable: $PersonTagReferences
                                    ._personIdTable(db),
                                referencedColumn: $PersonTagReferences
                                    ._personIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (tagId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tagId,
                                referencedTable: $PersonTagReferences
                                    ._tagIdTable(db),
                                referencedColumn: $PersonTagReferences
                                    ._tagIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $PersonTagProcessedTableManager =
    ProcessedTableManager<
      _$FolksDb,
      PersonTag,
      PersonTagRow,
      $PersonTagFilterComposer,
      $PersonTagOrderingComposer,
      $PersonTagAnnotationComposer,
      $PersonTagCreateCompanionBuilder,
      $PersonTagUpdateCompanionBuilder,
      (PersonTagRow, $PersonTagReferences),
      PersonTagRow,
      PrefetchHooks Function({bool personId, bool tagId})
    >;
typedef $EventCreateCompanionBuilder =
    EventCompanion Function({
      Value<int> id,
      required String type,
      required String title,
      Value<String?> detail,
      required String occurDate,
      Value<String?> direction,
      Value<int?> amountMinor,
      Value<String?> currency,
      required String createdAt,
      required String updatedAt,
    });
typedef $EventUpdateCompanionBuilder =
    EventCompanion Function({
      Value<int> id,
      Value<String> type,
      Value<String> title,
      Value<String?> detail,
      Value<String> occurDate,
      Value<String?> direction,
      Value<int?> amountMinor,
      Value<String?> currency,
      Value<String> createdAt,
      Value<String> updatedAt,
    });

final class $EventReferences
    extends BaseReferences<_$FolksDb, Event, EventRow> {
  $EventReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<EventPerson, List<EventPersonRow>>
  _eventPersonRefsTable(_$FolksDb db) => MultiTypedResultKey.fromTable(
    db.eventPerson,
    aliasName: 'event__id__event_person__event_id',
  );

  $EventPersonProcessedTableManager get eventPersonRefs {
    final manager = $EventPersonTableManager(
      $_db,
      $_db.eventPerson,
    ).filter((f) => f.eventId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_eventPersonRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<EventTag, List<EventTagRow>> _eventTagRefsTable(
    _$FolksDb db,
  ) => MultiTypedResultKey.fromTable(
    db.eventTag,
    aliasName: 'event__id__event_tag__event_id',
  );

  $EventTagProcessedTableManager get eventTagRefs {
    final manager = $EventTagTableManager(
      $_db,
      $_db.eventTag,
    ).filter((f) => f.eventId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_eventTagRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<EventPhoto, List<EventPhotoRow>>
  _eventPhotoRefsTable(_$FolksDb db) => MultiTypedResultKey.fromTable(
    db.eventPhoto,
    aliasName: 'event__id__event_photo__event_id',
  );

  $EventPhotoProcessedTableManager get eventPhotoRefs {
    final manager = $EventPhotoTableManager(
      $_db,
      $_db.eventPhoto,
    ).filter((f) => f.eventId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_eventPhotoRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $EventFilterComposer extends Composer<_$FolksDb, Event> {
  $EventFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurDate => $composableBuilder(
    column: $table.occurDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> eventPersonRefs(
    Expression<bool> Function($EventPersonFilterComposer f) f,
  ) {
    final $EventPersonFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventPerson,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventPersonFilterComposer(
            $db: $db,
            $table: $db.eventPerson,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventTagRefs(
    Expression<bool> Function($EventTagFilterComposer f) f,
  ) {
    final $EventTagFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventTag,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventTagFilterComposer(
            $db: $db,
            $table: $db.eventTag,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventPhotoRefs(
    Expression<bool> Function($EventPhotoFilterComposer f) f,
  ) {
    final $EventPhotoFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventPhoto,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventPhotoFilterComposer(
            $db: $db,
            $table: $db.eventPhoto,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $EventOrderingComposer extends Composer<_$FolksDb, Event> {
  $EventOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurDate => $composableBuilder(
    column: $table.occurDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $EventAnnotationComposer extends Composer<_$FolksDb, Event> {
  $EventAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<String> get occurDate =>
      $composableBuilder(column: $table.occurDate, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> eventPersonRefs<T extends Object>(
    Expression<T> Function($EventPersonAnnotationComposer a) f,
  ) {
    final $EventPersonAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventPerson,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventPersonAnnotationComposer(
            $db: $db,
            $table: $db.eventPerson,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventTagRefs<T extends Object>(
    Expression<T> Function($EventTagAnnotationComposer a) f,
  ) {
    final $EventTagAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventTag,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventTagAnnotationComposer(
            $db: $db,
            $table: $db.eventTag,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventPhotoRefs<T extends Object>(
    Expression<T> Function($EventPhotoAnnotationComposer a) f,
  ) {
    final $EventPhotoAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventPhoto,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventPhotoAnnotationComposer(
            $db: $db,
            $table: $db.eventPhoto,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $EventTableManager
    extends
        RootTableManager<
          _$FolksDb,
          Event,
          EventRow,
          $EventFilterComposer,
          $EventOrderingComposer,
          $EventAnnotationComposer,
          $EventCreateCompanionBuilder,
          $EventUpdateCompanionBuilder,
          (EventRow, $EventReferences),
          EventRow,
          PrefetchHooks Function({
            bool eventPersonRefs,
            bool eventTagRefs,
            bool eventPhotoRefs,
          })
        > {
  $EventTableManager(_$FolksDb db, Event table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $EventFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $EventOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $EventAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> detail = const Value.absent(),
                Value<String> occurDate = const Value.absent(),
                Value<String?> direction = const Value.absent(),
                Value<int?> amountMinor = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => EventCompanion(
                id: id,
                type: type,
                title: title,
                detail: detail,
                occurDate: occurDate,
                direction: direction,
                amountMinor: amountMinor,
                currency: currency,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String type,
                required String title,
                Value<String?> detail = const Value.absent(),
                required String occurDate,
                Value<String?> direction = const Value.absent(),
                Value<int?> amountMinor = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                required String createdAt,
                required String updatedAt,
              }) => EventCompanion.insert(
                id: id,
                type: type,
                title: title,
                detail: detail,
                occurDate: occurDate,
                direction: direction,
                amountMinor: amountMinor,
                currency: currency,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Event, EventRow>(table),
                  $EventReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                eventPersonRefs = false,
                eventTagRefs = false,
                eventPhotoRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (eventPersonRefs) db.eventPerson,
                    if (eventTagRefs) db.eventTag,
                    if (eventPhotoRefs) db.eventPhoto,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (eventPersonRefs)
                        await $_getPrefetchedDataByColumns<
                          EventRow,
                          Event,
                          EventPersonRow,
                          EventPerson
                        >(
                          currentTable: table,
                          referencedTable: $EventReferences
                              ._eventPersonRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $EventReferences(db, table, p0).eventPersonRefs,
                          currentColumn: 'id',
                          referencedColumn: 'event_id',
                          typedResults: items,
                        ),
                      if (eventTagRefs)
                        await $_getPrefetchedDataByColumns<
                          EventRow,
                          Event,
                          EventTagRow,
                          EventTag
                        >(
                          currentTable: table,
                          referencedTable: $EventReferences._eventTagRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $EventReferences(db, table, p0).eventTagRefs,
                          currentColumn: 'id',
                          referencedColumn: 'event_id',
                          typedResults: items,
                        ),
                      if (eventPhotoRefs)
                        await $_getPrefetchedDataByColumns<
                          EventRow,
                          Event,
                          EventPhotoRow,
                          EventPhoto
                        >(
                          currentTable: table,
                          referencedTable: $EventReferences
                              ._eventPhotoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $EventReferences(db, table, p0).eventPhotoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'event_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $EventProcessedTableManager =
    ProcessedTableManager<
      _$FolksDb,
      Event,
      EventRow,
      $EventFilterComposer,
      $EventOrderingComposer,
      $EventAnnotationComposer,
      $EventCreateCompanionBuilder,
      $EventUpdateCompanionBuilder,
      (EventRow, $EventReferences),
      EventRow,
      PrefetchHooks Function({
        bool eventPersonRefs,
        bool eventTagRefs,
        bool eventPhotoRefs,
      })
    >;
typedef $EventPersonCreateCompanionBuilder =
    EventPersonCompanion Function({
      required int eventId,
      required int personId,
      Value<int> rowid,
    });
typedef $EventPersonUpdateCompanionBuilder =
    EventPersonCompanion Function({
      Value<int> eventId,
      Value<int> personId,
      Value<int> rowid,
    });

final class $EventPersonReferences
    extends BaseReferences<_$FolksDb, EventPerson, EventPersonRow> {
  $EventPersonReferences(super.$_db, super.$_table, super.$_typedResult);

  static Event _eventIdTable(_$FolksDb db) =>
      db.event.createAlias('event_person__event_id__event__id');

  $EventProcessedTableManager get eventId {
    final $_column = $_itemColumn<int>('event_id')!;

    final manager = $EventTableManager(
      $_db,
      $_db.event,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Person _personIdTable(_$FolksDb db) =>
      db.person.createAlias('event_person__person_id__person__id');

  $PersonProcessedTableManager get personId {
    final $_column = $_itemColumn<int>('person_id')!;

    final manager = $PersonTableManager(
      $_db,
      $_db.person,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $EventPersonFilterComposer extends Composer<_$FolksDb, EventPerson> {
  $EventPersonFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $EventFilterComposer get eventId {
    final $EventFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.event,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventFilterComposer(
            $db: $db,
            $table: $db.event,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $PersonFilterComposer get personId {
    final $PersonFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonFilterComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EventPersonOrderingComposer extends Composer<_$FolksDb, EventPerson> {
  $EventPersonOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $EventOrderingComposer get eventId {
    final $EventOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.event,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventOrderingComposer(
            $db: $db,
            $table: $db.event,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $PersonOrderingComposer get personId {
    final $PersonOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonOrderingComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EventPersonAnnotationComposer extends Composer<_$FolksDb, EventPerson> {
  $EventPersonAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $EventAnnotationComposer get eventId {
    final $EventAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.event,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventAnnotationComposer(
            $db: $db,
            $table: $db.event,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $PersonAnnotationComposer get personId {
    final $PersonAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PersonAnnotationComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EventPersonTableManager
    extends
        RootTableManager<
          _$FolksDb,
          EventPerson,
          EventPersonRow,
          $EventPersonFilterComposer,
          $EventPersonOrderingComposer,
          $EventPersonAnnotationComposer,
          $EventPersonCreateCompanionBuilder,
          $EventPersonUpdateCompanionBuilder,
          (EventPersonRow, $EventPersonReferences),
          EventPersonRow,
          PrefetchHooks Function({bool eventId, bool personId})
        > {
  $EventPersonTableManager(_$FolksDb db, EventPerson table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $EventPersonFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $EventPersonOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $EventPersonAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> eventId = const Value.absent(),
                Value<int> personId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventPersonCompanion(
                eventId: eventId,
                personId: personId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int eventId,
                required int personId,
                Value<int> rowid = const Value.absent(),
              }) => EventPersonCompanion.insert(
                eventId: eventId,
                personId: personId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<EventPerson, EventPersonRow>(table),
                  $EventPersonReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eventId = false, personId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (eventId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.eventId,
                                referencedTable: $EventPersonReferences
                                    ._eventIdTable(db),
                                referencedColumn: $EventPersonReferences
                                    ._eventIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (personId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.personId,
                                referencedTable: $EventPersonReferences
                                    ._personIdTable(db),
                                referencedColumn: $EventPersonReferences
                                    ._personIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $EventPersonProcessedTableManager =
    ProcessedTableManager<
      _$FolksDb,
      EventPerson,
      EventPersonRow,
      $EventPersonFilterComposer,
      $EventPersonOrderingComposer,
      $EventPersonAnnotationComposer,
      $EventPersonCreateCompanionBuilder,
      $EventPersonUpdateCompanionBuilder,
      (EventPersonRow, $EventPersonReferences),
      EventPersonRow,
      PrefetchHooks Function({bool eventId, bool personId})
    >;
typedef $EventTagCreateCompanionBuilder =
    EventTagCompanion Function({
      required int eventId,
      required int tagId,
      Value<int> rowid,
    });
typedef $EventTagUpdateCompanionBuilder =
    EventTagCompanion Function({
      Value<int> eventId,
      Value<int> tagId,
      Value<int> rowid,
    });

final class $EventTagReferences
    extends BaseReferences<_$FolksDb, EventTag, EventTagRow> {
  $EventTagReferences(super.$_db, super.$_table, super.$_typedResult);

  static Event _eventIdTable(_$FolksDb db) =>
      db.event.createAlias('event_tag__event_id__event__id');

  $EventProcessedTableManager get eventId {
    final $_column = $_itemColumn<int>('event_id')!;

    final manager = $EventTableManager(
      $_db,
      $_db.event,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Tag _tagIdTable(_$FolksDb db) =>
      db.tag.createAlias('event_tag__tag_id__tag__id');

  $TagProcessedTableManager get tagId {
    final $_column = $_itemColumn<int>('tag_id')!;

    final manager = $TagTableManager(
      $_db,
      $_db.tag,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $EventTagFilterComposer extends Composer<_$FolksDb, EventTag> {
  $EventTagFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $EventFilterComposer get eventId {
    final $EventFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.event,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventFilterComposer(
            $db: $db,
            $table: $db.event,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TagFilterComposer get tagId {
    final $TagFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tag,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TagFilterComposer(
            $db: $db,
            $table: $db.tag,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EventTagOrderingComposer extends Composer<_$FolksDb, EventTag> {
  $EventTagOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $EventOrderingComposer get eventId {
    final $EventOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.event,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventOrderingComposer(
            $db: $db,
            $table: $db.event,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TagOrderingComposer get tagId {
    final $TagOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tag,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TagOrderingComposer(
            $db: $db,
            $table: $db.tag,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EventTagAnnotationComposer extends Composer<_$FolksDb, EventTag> {
  $EventTagAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $EventAnnotationComposer get eventId {
    final $EventAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.event,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventAnnotationComposer(
            $db: $db,
            $table: $db.event,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TagAnnotationComposer get tagId {
    final $TagAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tag,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TagAnnotationComposer(
            $db: $db,
            $table: $db.tag,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EventTagTableManager
    extends
        RootTableManager<
          _$FolksDb,
          EventTag,
          EventTagRow,
          $EventTagFilterComposer,
          $EventTagOrderingComposer,
          $EventTagAnnotationComposer,
          $EventTagCreateCompanionBuilder,
          $EventTagUpdateCompanionBuilder,
          (EventTagRow, $EventTagReferences),
          EventTagRow,
          PrefetchHooks Function({bool eventId, bool tagId})
        > {
  $EventTagTableManager(_$FolksDb db, EventTag table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $EventTagFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $EventTagOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $EventTagAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> eventId = const Value.absent(),
                Value<int> tagId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventTagCompanion(
                eventId: eventId,
                tagId: tagId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int eventId,
                required int tagId,
                Value<int> rowid = const Value.absent(),
              }) => EventTagCompanion.insert(
                eventId: eventId,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<EventTag, EventTagRow>(table),
                  $EventTagReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eventId = false, tagId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (eventId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.eventId,
                                referencedTable: $EventTagReferences
                                    ._eventIdTable(db),
                                referencedColumn: $EventTagReferences
                                    ._eventIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (tagId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tagId,
                                referencedTable: $EventTagReferences
                                    ._tagIdTable(db),
                                referencedColumn: $EventTagReferences
                                    ._tagIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $EventTagProcessedTableManager =
    ProcessedTableManager<
      _$FolksDb,
      EventTag,
      EventTagRow,
      $EventTagFilterComposer,
      $EventTagOrderingComposer,
      $EventTagAnnotationComposer,
      $EventTagCreateCompanionBuilder,
      $EventTagUpdateCompanionBuilder,
      (EventTagRow, $EventTagReferences),
      EventTagRow,
      PrefetchHooks Function({bool eventId, bool tagId})
    >;
typedef $EventPhotoCreateCompanionBuilder =
    EventPhotoCompanion Function({
      Value<int> id,
      required int eventId,
      required String path,
      Value<int> sort,
    });
typedef $EventPhotoUpdateCompanionBuilder =
    EventPhotoCompanion Function({
      Value<int> id,
      Value<int> eventId,
      Value<String> path,
      Value<int> sort,
    });

final class $EventPhotoReferences
    extends BaseReferences<_$FolksDb, EventPhoto, EventPhotoRow> {
  $EventPhotoReferences(super.$_db, super.$_table, super.$_typedResult);

  static Event _eventIdTable(_$FolksDb db) =>
      db.event.createAlias('event_photo__event_id__event__id');

  $EventProcessedTableManager get eventId {
    final $_column = $_itemColumn<int>('event_id')!;

    final manager = $EventTableManager(
      $_db,
      $_db.event,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $EventPhotoFilterComposer extends Composer<_$FolksDb, EventPhoto> {
  $EventPhotoFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  $EventFilterComposer get eventId {
    final $EventFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.event,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventFilterComposer(
            $db: $db,
            $table: $db.event,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EventPhotoOrderingComposer extends Composer<_$FolksDb, EventPhoto> {
  $EventPhotoOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  $EventOrderingComposer get eventId {
    final $EventOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.event,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventOrderingComposer(
            $db: $db,
            $table: $db.event,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EventPhotoAnnotationComposer extends Composer<_$FolksDb, EventPhoto> {
  $EventPhotoAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  $EventAnnotationComposer get eventId {
    final $EventAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.event,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EventAnnotationComposer(
            $db: $db,
            $table: $db.event,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EventPhotoTableManager
    extends
        RootTableManager<
          _$FolksDb,
          EventPhoto,
          EventPhotoRow,
          $EventPhotoFilterComposer,
          $EventPhotoOrderingComposer,
          $EventPhotoAnnotationComposer,
          $EventPhotoCreateCompanionBuilder,
          $EventPhotoUpdateCompanionBuilder,
          (EventPhotoRow, $EventPhotoReferences),
          EventPhotoRow,
          PrefetchHooks Function({bool eventId})
        > {
  $EventPhotoTableManager(_$FolksDb db, EventPhoto table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $EventPhotoFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $EventPhotoOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $EventPhotoAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> eventId = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<int> sort = const Value.absent(),
              }) => EventPhotoCompanion(
                id: id,
                eventId: eventId,
                path: path,
                sort: sort,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int eventId,
                required String path,
                Value<int> sort = const Value.absent(),
              }) => EventPhotoCompanion.insert(
                id: id,
                eventId: eventId,
                path: path,
                sort: sort,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<EventPhoto, EventPhotoRow>(table),
                  $EventPhotoReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eventId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (eventId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.eventId,
                                referencedTable: $EventPhotoReferences
                                    ._eventIdTable(db),
                                referencedColumn: $EventPhotoReferences
                                    ._eventIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $EventPhotoProcessedTableManager =
    ProcessedTableManager<
      _$FolksDb,
      EventPhoto,
      EventPhotoRow,
      $EventPhotoFilterComposer,
      $EventPhotoOrderingComposer,
      $EventPhotoAnnotationComposer,
      $EventPhotoCreateCompanionBuilder,
      $EventPhotoUpdateCompanionBuilder,
      (EventPhotoRow, $EventPhotoReferences),
      EventPhotoRow,
      PrefetchHooks Function({bool eventId})
    >;

class $FolksDbManager {
  final _$FolksDb _db;
  $FolksDbManager(this._db);
  $PersonTableManager get person => $PersonTableManager(_db, _db.person);
  $AnniversaryTableManager get anniversary =>
      $AnniversaryTableManager(_db, _db.anniversary);
  $RelationshipTableManager get relationship =>
      $RelationshipTableManager(_db, _db.relationship);
  $TagTableManager get tag => $TagTableManager(_db, _db.tag);
  $PersonTagTableManager get personTag =>
      $PersonTagTableManager(_db, _db.personTag);
  $EventTableManager get event => $EventTableManager(_db, _db.event);
  $EventPersonTableManager get eventPerson =>
      $EventPersonTableManager(_db, _db.eventPerson);
  $EventTagTableManager get eventTag =>
      $EventTagTableManager(_db, _db.eventTag);
  $EventPhotoTableManager get eventPhoto =>
      $EventPhotoTableManager(_db, _db.eventPhoto);
}
