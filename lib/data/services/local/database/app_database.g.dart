// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ContentVersionsTable extends ContentVersions
    with TableInfo<$ContentVersionsTable, ContentVersion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContentVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bundleIdMeta = const VerificationMeta(
    'bundleId',
  );
  @override
  late final GeneratedColumn<String> bundleId = GeneratedColumn<String>(
    'bundle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionCodeMeta = const VerificationMeta(
    'versionCode',
  );
  @override
  late final GeneratedColumn<int> versionCode = GeneratedColumn<int>(
    'version_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256HashMeta = const VerificationMeta(
    'sha256Hash',
  );
  @override
  late final GeneratedColumn<String> sha256Hash = GeneratedColumn<String>(
    'sha256_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _installedAtMeta = const VerificationMeta(
    'installedAt',
  );
  @override
  late final GeneratedColumn<DateTime> installedAt = GeneratedColumn<DateTime>(
    'installed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bundleId,
    versionCode,
    sha256Hash,
    installedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'content_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContentVersion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bundle_id')) {
      context.handle(
        _bundleIdMeta,
        bundleId.isAcceptableOrUnknown(data['bundle_id']!, _bundleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bundleIdMeta);
    }
    if (data.containsKey('version_code')) {
      context.handle(
        _versionCodeMeta,
        versionCode.isAcceptableOrUnknown(
          data['version_code']!,
          _versionCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_versionCodeMeta);
    }
    if (data.containsKey('sha256_hash')) {
      context.handle(
        _sha256HashMeta,
        sha256Hash.isAcceptableOrUnknown(data['sha256_hash']!, _sha256HashMeta),
      );
    } else if (isInserting) {
      context.missing(_sha256HashMeta);
    }
    if (data.containsKey('installed_at')) {
      context.handle(
        _installedAtMeta,
        installedAt.isAcceptableOrUnknown(
          data['installed_at']!,
          _installedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_installedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bundleId};
  @override
  ContentVersion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContentVersion(
      bundleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bundle_id'],
      )!,
      versionCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version_code'],
      )!,
      sha256Hash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256_hash'],
      )!,
      installedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}installed_at'],
      )!,
    );
  }

  @override
  $ContentVersionsTable createAlias(String alias) {
    return $ContentVersionsTable(attachedDatabase, alias);
  }
}

class ContentVersion extends DataClass implements Insertable<ContentVersion> {
  /// 번들 고유 식별자 (예: `k_voca_3000_core`).
  final String bundleId;

  /// 단조 증가하는 정수 버전 코드.
  final int versionCode;

  /// 번들 무결성 검증용 SHA-256 해시.
  final String sha256Hash;

  /// 로컬 DB에 설치 완료된 UTC 시각.
  final DateTime installedAt;
  const ContentVersion({
    required this.bundleId,
    required this.versionCode,
    required this.sha256Hash,
    required this.installedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bundle_id'] = Variable<String>(bundleId);
    map['version_code'] = Variable<int>(versionCode);
    map['sha256_hash'] = Variable<String>(sha256Hash);
    map['installed_at'] = Variable<DateTime>(installedAt);
    return map;
  }

  ContentVersionsCompanion toCompanion(bool nullToAbsent) {
    return ContentVersionsCompanion(
      bundleId: Value(bundleId),
      versionCode: Value(versionCode),
      sha256Hash: Value(sha256Hash),
      installedAt: Value(installedAt),
    );
  }

  factory ContentVersion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContentVersion(
      bundleId: serializer.fromJson<String>(json['bundleId']),
      versionCode: serializer.fromJson<int>(json['versionCode']),
      sha256Hash: serializer.fromJson<String>(json['sha256Hash']),
      installedAt: serializer.fromJson<DateTime>(json['installedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bundleId': serializer.toJson<String>(bundleId),
      'versionCode': serializer.toJson<int>(versionCode),
      'sha256Hash': serializer.toJson<String>(sha256Hash),
      'installedAt': serializer.toJson<DateTime>(installedAt),
    };
  }

  ContentVersion copyWith({
    String? bundleId,
    int? versionCode,
    String? sha256Hash,
    DateTime? installedAt,
  }) => ContentVersion(
    bundleId: bundleId ?? this.bundleId,
    versionCode: versionCode ?? this.versionCode,
    sha256Hash: sha256Hash ?? this.sha256Hash,
    installedAt: installedAt ?? this.installedAt,
  );
  ContentVersion copyWithCompanion(ContentVersionsCompanion data) {
    return ContentVersion(
      bundleId: data.bundleId.present ? data.bundleId.value : this.bundleId,
      versionCode: data.versionCode.present
          ? data.versionCode.value
          : this.versionCode,
      sha256Hash: data.sha256Hash.present
          ? data.sha256Hash.value
          : this.sha256Hash,
      installedAt: data.installedAt.present
          ? data.installedAt.value
          : this.installedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContentVersion(')
          ..write('bundleId: $bundleId, ')
          ..write('versionCode: $versionCode, ')
          ..write('sha256Hash: $sha256Hash, ')
          ..write('installedAt: $installedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(bundleId, versionCode, sha256Hash, installedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContentVersion &&
          other.bundleId == this.bundleId &&
          other.versionCode == this.versionCode &&
          other.sha256Hash == this.sha256Hash &&
          other.installedAt == this.installedAt);
}

class ContentVersionsCompanion extends UpdateCompanion<ContentVersion> {
  final Value<String> bundleId;
  final Value<int> versionCode;
  final Value<String> sha256Hash;
  final Value<DateTime> installedAt;
  final Value<int> rowid;
  const ContentVersionsCompanion({
    this.bundleId = const Value.absent(),
    this.versionCode = const Value.absent(),
    this.sha256Hash = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContentVersionsCompanion.insert({
    required String bundleId,
    required int versionCode,
    required String sha256Hash,
    required DateTime installedAt,
    this.rowid = const Value.absent(),
  }) : bundleId = Value(bundleId),
       versionCode = Value(versionCode),
       sha256Hash = Value(sha256Hash),
       installedAt = Value(installedAt);
  static Insertable<ContentVersion> custom({
    Expression<String>? bundleId,
    Expression<int>? versionCode,
    Expression<String>? sha256Hash,
    Expression<DateTime>? installedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bundleId != null) 'bundle_id': bundleId,
      if (versionCode != null) 'version_code': versionCode,
      if (sha256Hash != null) 'sha256_hash': sha256Hash,
      if (installedAt != null) 'installed_at': installedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContentVersionsCompanion copyWith({
    Value<String>? bundleId,
    Value<int>? versionCode,
    Value<String>? sha256Hash,
    Value<DateTime>? installedAt,
    Value<int>? rowid,
  }) {
    return ContentVersionsCompanion(
      bundleId: bundleId ?? this.bundleId,
      versionCode: versionCode ?? this.versionCode,
      sha256Hash: sha256Hash ?? this.sha256Hash,
      installedAt: installedAt ?? this.installedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bundleId.present) {
      map['bundle_id'] = Variable<String>(bundleId.value);
    }
    if (versionCode.present) {
      map['version_code'] = Variable<int>(versionCode.value);
    }
    if (sha256Hash.present) {
      map['sha256_hash'] = Variable<String>(sha256Hash.value);
    }
    if (installedAt.present) {
      map['installed_at'] = Variable<DateTime>(installedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContentVersionsCompanion(')
          ..write('bundleId: $bundleId, ')
          ..write('versionCode: $versionCode, ')
          ..write('sha256Hash: $sha256Hash, ')
          ..write('installedAt: $installedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordsTable extends Words with TableInfo<$WordsTable, Word> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _headwordMeta = const VerificationMeta(
    'headword',
  );
  @override
  late final GeneratedColumn<String> headword = GeneratedColumn<String>(
    'headword',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantsJsonMeta = const VerificationMeta(
    'variantsJson',
  );
  @override
  late final GeneratedColumn<String> variantsJson = GeneratedColumn<String>(
    'variants_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _derivativesJsonMeta = const VerificationMeta(
    'derivativesJson',
  );
  @override
  late final GeneratedColumn<String> derivativesJson = GeneratedColumn<String>(
    'derivatives_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _phoneticIpaMeta = const VerificationMeta(
    'phoneticIpa',
  );
  @override
  late final GeneratedColumn<String> phoneticIpa = GeneratedColumn<String>(
    'phonetic_ipa',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sensesJsonMeta = const VerificationMeta(
    'sensesJson',
  );
  @override
  late final GeneratedColumn<String> sensesJson = GeneratedColumn<String>(
    'senses_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _exampleSentenceIdMeta = const VerificationMeta(
    'exampleSentenceId',
  );
  @override
  late final GeneratedColumn<String> exampleSentenceId =
      GeneratedColumn<String>(
        'example_sentence_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    headword,
    level,
    variantsJson,
    derivativesJson,
    phoneticIpa,
    sensesJson,
    exampleSentenceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'words';
  @override
  VerificationContext validateIntegrity(
    Insertable<Word> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('headword')) {
      context.handle(
        _headwordMeta,
        headword.isAcceptableOrUnknown(data['headword']!, _headwordMeta),
      );
    } else if (isInserting) {
      context.missing(_headwordMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('variants_json')) {
      context.handle(
        _variantsJsonMeta,
        variantsJson.isAcceptableOrUnknown(
          data['variants_json']!,
          _variantsJsonMeta,
        ),
      );
    }
    if (data.containsKey('derivatives_json')) {
      context.handle(
        _derivativesJsonMeta,
        derivativesJson.isAcceptableOrUnknown(
          data['derivatives_json']!,
          _derivativesJsonMeta,
        ),
      );
    }
    if (data.containsKey('phonetic_ipa')) {
      context.handle(
        _phoneticIpaMeta,
        phoneticIpa.isAcceptableOrUnknown(
          data['phonetic_ipa']!,
          _phoneticIpaMeta,
        ),
      );
    }
    if (data.containsKey('senses_json')) {
      context.handle(
        _sensesJsonMeta,
        sensesJson.isAcceptableOrUnknown(data['senses_json']!, _sensesJsonMeta),
      );
    }
    if (data.containsKey('example_sentence_id')) {
      context.handle(
        _exampleSentenceIdMeta,
        exampleSentenceId.isAcceptableOrUnknown(
          data['example_sentence_id']!,
          _exampleSentenceIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Word map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Word(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      headword: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}headword'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      variantsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variants_json'],
      )!,
      derivativesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}derivatives_json'],
      )!,
      phoneticIpa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phonetic_ipa'],
      ),
      sensesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}senses_json'],
      )!,
      exampleSentenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_sentence_id'],
      ),
    );
  }

  @override
  $WordsTable createAlias(String alias) {
    return $WordsTable(attachedDatabase, alias);
  }
}

class Word extends DataClass implements Insertable<Word> {
  /// 단어 고유 식별자 (`w_0001` ~ `w_3000`).
  final String id;

  /// 대표 표제어.
  final String headword;

  /// 권장 수준 (`elementary`, `common`, `highSchool`).
  final String level;

  /// 슬래시 이형 표기 목록 JSON 배열.
  final String variantsJson;

  /// 원문 괄호 명시 파생어 목록 JSON 배열.
  final String derivativesJson;

  /// 국제음성기호(IPA) 발음 표기.
  final String? phoneticIpa;

  /// 품사별 한국어 핵심 뜻(최대 3개) JSON 배열.
  final String sensesJson;

  /// Track 1 플래시카드 대표 예문 ID.
  final String? exampleSentenceId;
  const Word({
    required this.id,
    required this.headword,
    required this.level,
    required this.variantsJson,
    required this.derivativesJson,
    this.phoneticIpa,
    required this.sensesJson,
    this.exampleSentenceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['headword'] = Variable<String>(headword);
    map['level'] = Variable<String>(level);
    map['variants_json'] = Variable<String>(variantsJson);
    map['derivatives_json'] = Variable<String>(derivativesJson);
    if (!nullToAbsent || phoneticIpa != null) {
      map['phonetic_ipa'] = Variable<String>(phoneticIpa);
    }
    map['senses_json'] = Variable<String>(sensesJson);
    if (!nullToAbsent || exampleSentenceId != null) {
      map['example_sentence_id'] = Variable<String>(exampleSentenceId);
    }
    return map;
  }

  WordsCompanion toCompanion(bool nullToAbsent) {
    return WordsCompanion(
      id: Value(id),
      headword: Value(headword),
      level: Value(level),
      variantsJson: Value(variantsJson),
      derivativesJson: Value(derivativesJson),
      phoneticIpa: phoneticIpa == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneticIpa),
      sensesJson: Value(sensesJson),
      exampleSentenceId: exampleSentenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleSentenceId),
    );
  }

  factory Word.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Word(
      id: serializer.fromJson<String>(json['id']),
      headword: serializer.fromJson<String>(json['headword']),
      level: serializer.fromJson<String>(json['level']),
      variantsJson: serializer.fromJson<String>(json['variantsJson']),
      derivativesJson: serializer.fromJson<String>(json['derivativesJson']),
      phoneticIpa: serializer.fromJson<String?>(json['phoneticIpa']),
      sensesJson: serializer.fromJson<String>(json['sensesJson']),
      exampleSentenceId: serializer.fromJson<String?>(
        json['exampleSentenceId'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'headword': serializer.toJson<String>(headword),
      'level': serializer.toJson<String>(level),
      'variantsJson': serializer.toJson<String>(variantsJson),
      'derivativesJson': serializer.toJson<String>(derivativesJson),
      'phoneticIpa': serializer.toJson<String?>(phoneticIpa),
      'sensesJson': serializer.toJson<String>(sensesJson),
      'exampleSentenceId': serializer.toJson<String?>(exampleSentenceId),
    };
  }

  Word copyWith({
    String? id,
    String? headword,
    String? level,
    String? variantsJson,
    String? derivativesJson,
    Value<String?> phoneticIpa = const Value.absent(),
    String? sensesJson,
    Value<String?> exampleSentenceId = const Value.absent(),
  }) => Word(
    id: id ?? this.id,
    headword: headword ?? this.headword,
    level: level ?? this.level,
    variantsJson: variantsJson ?? this.variantsJson,
    derivativesJson: derivativesJson ?? this.derivativesJson,
    phoneticIpa: phoneticIpa.present ? phoneticIpa.value : this.phoneticIpa,
    sensesJson: sensesJson ?? this.sensesJson,
    exampleSentenceId: exampleSentenceId.present
        ? exampleSentenceId.value
        : this.exampleSentenceId,
  );
  Word copyWithCompanion(WordsCompanion data) {
    return Word(
      id: data.id.present ? data.id.value : this.id,
      headword: data.headword.present ? data.headword.value : this.headword,
      level: data.level.present ? data.level.value : this.level,
      variantsJson: data.variantsJson.present
          ? data.variantsJson.value
          : this.variantsJson,
      derivativesJson: data.derivativesJson.present
          ? data.derivativesJson.value
          : this.derivativesJson,
      phoneticIpa: data.phoneticIpa.present
          ? data.phoneticIpa.value
          : this.phoneticIpa,
      sensesJson: data.sensesJson.present
          ? data.sensesJson.value
          : this.sensesJson,
      exampleSentenceId: data.exampleSentenceId.present
          ? data.exampleSentenceId.value
          : this.exampleSentenceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Word(')
          ..write('id: $id, ')
          ..write('headword: $headword, ')
          ..write('level: $level, ')
          ..write('variantsJson: $variantsJson, ')
          ..write('derivativesJson: $derivativesJson, ')
          ..write('phoneticIpa: $phoneticIpa, ')
          ..write('sensesJson: $sensesJson, ')
          ..write('exampleSentenceId: $exampleSentenceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    headword,
    level,
    variantsJson,
    derivativesJson,
    phoneticIpa,
    sensesJson,
    exampleSentenceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Word &&
          other.id == this.id &&
          other.headword == this.headword &&
          other.level == this.level &&
          other.variantsJson == this.variantsJson &&
          other.derivativesJson == this.derivativesJson &&
          other.phoneticIpa == this.phoneticIpa &&
          other.sensesJson == this.sensesJson &&
          other.exampleSentenceId == this.exampleSentenceId);
}

class WordsCompanion extends UpdateCompanion<Word> {
  final Value<String> id;
  final Value<String> headword;
  final Value<String> level;
  final Value<String> variantsJson;
  final Value<String> derivativesJson;
  final Value<String?> phoneticIpa;
  final Value<String> sensesJson;
  final Value<String?> exampleSentenceId;
  final Value<int> rowid;
  const WordsCompanion({
    this.id = const Value.absent(),
    this.headword = const Value.absent(),
    this.level = const Value.absent(),
    this.variantsJson = const Value.absent(),
    this.derivativesJson = const Value.absent(),
    this.phoneticIpa = const Value.absent(),
    this.sensesJson = const Value.absent(),
    this.exampleSentenceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordsCompanion.insert({
    required String id,
    required String headword,
    required String level,
    this.variantsJson = const Value.absent(),
    this.derivativesJson = const Value.absent(),
    this.phoneticIpa = const Value.absent(),
    this.sensesJson = const Value.absent(),
    this.exampleSentenceId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       headword = Value(headword),
       level = Value(level);
  static Insertable<Word> custom({
    Expression<String>? id,
    Expression<String>? headword,
    Expression<String>? level,
    Expression<String>? variantsJson,
    Expression<String>? derivativesJson,
    Expression<String>? phoneticIpa,
    Expression<String>? sensesJson,
    Expression<String>? exampleSentenceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (headword != null) 'headword': headword,
      if (level != null) 'level': level,
      if (variantsJson != null) 'variants_json': variantsJson,
      if (derivativesJson != null) 'derivatives_json': derivativesJson,
      if (phoneticIpa != null) 'phonetic_ipa': phoneticIpa,
      if (sensesJson != null) 'senses_json': sensesJson,
      if (exampleSentenceId != null) 'example_sentence_id': exampleSentenceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordsCompanion copyWith({
    Value<String>? id,
    Value<String>? headword,
    Value<String>? level,
    Value<String>? variantsJson,
    Value<String>? derivativesJson,
    Value<String?>? phoneticIpa,
    Value<String>? sensesJson,
    Value<String?>? exampleSentenceId,
    Value<int>? rowid,
  }) {
    return WordsCompanion(
      id: id ?? this.id,
      headword: headword ?? this.headword,
      level: level ?? this.level,
      variantsJson: variantsJson ?? this.variantsJson,
      derivativesJson: derivativesJson ?? this.derivativesJson,
      phoneticIpa: phoneticIpa ?? this.phoneticIpa,
      sensesJson: sensesJson ?? this.sensesJson,
      exampleSentenceId: exampleSentenceId ?? this.exampleSentenceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (headword.present) {
      map['headword'] = Variable<String>(headword.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (variantsJson.present) {
      map['variants_json'] = Variable<String>(variantsJson.value);
    }
    if (derivativesJson.present) {
      map['derivatives_json'] = Variable<String>(derivativesJson.value);
    }
    if (phoneticIpa.present) {
      map['phonetic_ipa'] = Variable<String>(phoneticIpa.value);
    }
    if (sensesJson.present) {
      map['senses_json'] = Variable<String>(sensesJson.value);
    }
    if (exampleSentenceId.present) {
      map['example_sentence_id'] = Variable<String>(exampleSentenceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordsCompanion(')
          ..write('id: $id, ')
          ..write('headword: $headword, ')
          ..write('level: $level, ')
          ..write('variantsJson: $variantsJson, ')
          ..write('derivativesJson: $derivativesJson, ')
          ..write('phoneticIpa: $phoneticIpa, ')
          ..write('sensesJson: $sensesJson, ')
          ..write('exampleSentenceId: $exampleSentenceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GrammarSentencesTable extends GrammarSentences
    with TableInfo<$GrammarSentencesTable, GrammarSentence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GrammarSentencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _englishTextMeta = const VerificationMeta(
    'englishText',
  );
  @override
  late final GeneratedColumn<String> englishText = GeneratedColumn<String>(
    'english_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _koreanTranslationMeta = const VerificationMeta(
    'koreanTranslation',
  );
  @override
  late final GeneratedColumn<String> koreanTranslation =
      GeneratedColumn<String>(
        'korean_translation',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _grammarCategoryMeta = const VerificationMeta(
    'grammarCategory',
  );
  @override
  late final GeneratedColumn<String> grammarCategory = GeneratedColumn<String>(
    'grammar_category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _curriculumFormIdMeta = const VerificationMeta(
    'curriculumFormId',
  );
  @override
  late final GeneratedColumn<int> curriculumFormId = GeneratedColumn<int>(
    'curriculum_form_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _curriculumFormNameMeta =
      const VerificationMeta('curriculumFormName');
  @override
  late final GeneratedColumn<String> curriculumFormName =
      GeneratedColumn<String>(
        'curriculum_form_name',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _recommendedSchoolLevelMeta =
      const VerificationMeta('recommendedSchoolLevel');
  @override
  late final GeneratedColumn<String> recommendedSchoolLevel =
      GeneratedColumn<String>(
        'recommended_school_level',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _chunksJsonMeta = const VerificationMeta(
    'chunksJson',
  );
  @override
  late final GeneratedColumn<String> chunksJson = GeneratedColumn<String>(
    'chunks_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _scrambleTokensJsonMeta =
      const VerificationMeta('scrambleTokensJson');
  @override
  late final GeneratedColumn<String> scrambleTokensJson =
      GeneratedColumn<String>(
        'scramble_tokens_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    englishText,
    koreanTranslation,
    grammarCategory,
    curriculumFormId,
    curriculumFormName,
    recommendedSchoolLevel,
    chunksJson,
    scrambleTokensJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grammar_sentences';
  @override
  VerificationContext validateIntegrity(
    Insertable<GrammarSentence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('english_text')) {
      context.handle(
        _englishTextMeta,
        englishText.isAcceptableOrUnknown(
          data['english_text']!,
          _englishTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_englishTextMeta);
    }
    if (data.containsKey('korean_translation')) {
      context.handle(
        _koreanTranslationMeta,
        koreanTranslation.isAcceptableOrUnknown(
          data['korean_translation']!,
          _koreanTranslationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_koreanTranslationMeta);
    }
    if (data.containsKey('grammar_category')) {
      context.handle(
        _grammarCategoryMeta,
        grammarCategory.isAcceptableOrUnknown(
          data['grammar_category']!,
          _grammarCategoryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_grammarCategoryMeta);
    }
    if (data.containsKey('curriculum_form_id')) {
      context.handle(
        _curriculumFormIdMeta,
        curriculumFormId.isAcceptableOrUnknown(
          data['curriculum_form_id']!,
          _curriculumFormIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_curriculumFormIdMeta);
    }
    if (data.containsKey('curriculum_form_name')) {
      context.handle(
        _curriculumFormNameMeta,
        curriculumFormName.isAcceptableOrUnknown(
          data['curriculum_form_name']!,
          _curriculumFormNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_curriculumFormNameMeta);
    }
    if (data.containsKey('recommended_school_level')) {
      context.handle(
        _recommendedSchoolLevelMeta,
        recommendedSchoolLevel.isAcceptableOrUnknown(
          data['recommended_school_level']!,
          _recommendedSchoolLevelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recommendedSchoolLevelMeta);
    }
    if (data.containsKey('chunks_json')) {
      context.handle(
        _chunksJsonMeta,
        chunksJson.isAcceptableOrUnknown(data['chunks_json']!, _chunksJsonMeta),
      );
    }
    if (data.containsKey('scramble_tokens_json')) {
      context.handle(
        _scrambleTokensJsonMeta,
        scrambleTokensJson.isAcceptableOrUnknown(
          data['scramble_tokens_json']!,
          _scrambleTokensJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GrammarSentence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GrammarSentence(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      englishText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english_text'],
      )!,
      koreanTranslation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}korean_translation'],
      )!,
      grammarCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grammar_category'],
      )!,
      curriculumFormId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}curriculum_form_id'],
      )!,
      curriculumFormName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}curriculum_form_name'],
      )!,
      recommendedSchoolLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recommended_school_level'],
      )!,
      chunksJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chunks_json'],
      )!,
      scrambleTokensJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scramble_tokens_json'],
      )!,
    );
  }

  @override
  $GrammarSentencesTable createAlias(String alias) {
    return $GrammarSentencesTable(attachedDatabase, alias);
  }
}

class GrammarSentence extends DataClass implements Insertable<GrammarSentence> {
  /// 문장 고유 식별자 (`s_0001` 등).
  final String id;

  /// 어휘 통제율 100% 영어 원문.
  final String englishText;

  /// 한국어 번역문.
  final String koreanTranslation;

  /// 고교 핵심 문법 8대 카테고리 키.
  final String grammarCategory;

  /// 공식 언어 형식 번호 (1 ~ 40).
  final int curriculumFormId;

  /// 공식 언어 형식 영문명.
  final String curriculumFormName;

  /// 학습 시작 권장 학교급 (`elementary`, `middle`, `high`).
  final String recommendedSchoolLevel;

  /// 인덱스 기반 끊어 읽기(ChunkToken) JSON 배열.
  final String chunksJson;

  /// 어순 배열 퀴즈용 토큰 JSON 배열.
  final String scrambleTokensJson;
  const GrammarSentence({
    required this.id,
    required this.englishText,
    required this.koreanTranslation,
    required this.grammarCategory,
    required this.curriculumFormId,
    required this.curriculumFormName,
    required this.recommendedSchoolLevel,
    required this.chunksJson,
    required this.scrambleTokensJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['english_text'] = Variable<String>(englishText);
    map['korean_translation'] = Variable<String>(koreanTranslation);
    map['grammar_category'] = Variable<String>(grammarCategory);
    map['curriculum_form_id'] = Variable<int>(curriculumFormId);
    map['curriculum_form_name'] = Variable<String>(curriculumFormName);
    map['recommended_school_level'] = Variable<String>(recommendedSchoolLevel);
    map['chunks_json'] = Variable<String>(chunksJson);
    map['scramble_tokens_json'] = Variable<String>(scrambleTokensJson);
    return map;
  }

  GrammarSentencesCompanion toCompanion(bool nullToAbsent) {
    return GrammarSentencesCompanion(
      id: Value(id),
      englishText: Value(englishText),
      koreanTranslation: Value(koreanTranslation),
      grammarCategory: Value(grammarCategory),
      curriculumFormId: Value(curriculumFormId),
      curriculumFormName: Value(curriculumFormName),
      recommendedSchoolLevel: Value(recommendedSchoolLevel),
      chunksJson: Value(chunksJson),
      scrambleTokensJson: Value(scrambleTokensJson),
    );
  }

  factory GrammarSentence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GrammarSentence(
      id: serializer.fromJson<String>(json['id']),
      englishText: serializer.fromJson<String>(json['englishText']),
      koreanTranslation: serializer.fromJson<String>(json['koreanTranslation']),
      grammarCategory: serializer.fromJson<String>(json['grammarCategory']),
      curriculumFormId: serializer.fromJson<int>(json['curriculumFormId']),
      curriculumFormName: serializer.fromJson<String>(
        json['curriculumFormName'],
      ),
      recommendedSchoolLevel: serializer.fromJson<String>(
        json['recommendedSchoolLevel'],
      ),
      chunksJson: serializer.fromJson<String>(json['chunksJson']),
      scrambleTokensJson: serializer.fromJson<String>(
        json['scrambleTokensJson'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'englishText': serializer.toJson<String>(englishText),
      'koreanTranslation': serializer.toJson<String>(koreanTranslation),
      'grammarCategory': serializer.toJson<String>(grammarCategory),
      'curriculumFormId': serializer.toJson<int>(curriculumFormId),
      'curriculumFormName': serializer.toJson<String>(curriculumFormName),
      'recommendedSchoolLevel': serializer.toJson<String>(
        recommendedSchoolLevel,
      ),
      'chunksJson': serializer.toJson<String>(chunksJson),
      'scrambleTokensJson': serializer.toJson<String>(scrambleTokensJson),
    };
  }

  GrammarSentence copyWith({
    String? id,
    String? englishText,
    String? koreanTranslation,
    String? grammarCategory,
    int? curriculumFormId,
    String? curriculumFormName,
    String? recommendedSchoolLevel,
    String? chunksJson,
    String? scrambleTokensJson,
  }) => GrammarSentence(
    id: id ?? this.id,
    englishText: englishText ?? this.englishText,
    koreanTranslation: koreanTranslation ?? this.koreanTranslation,
    grammarCategory: grammarCategory ?? this.grammarCategory,
    curriculumFormId: curriculumFormId ?? this.curriculumFormId,
    curriculumFormName: curriculumFormName ?? this.curriculumFormName,
    recommendedSchoolLevel:
        recommendedSchoolLevel ?? this.recommendedSchoolLevel,
    chunksJson: chunksJson ?? this.chunksJson,
    scrambleTokensJson: scrambleTokensJson ?? this.scrambleTokensJson,
  );
  GrammarSentence copyWithCompanion(GrammarSentencesCompanion data) {
    return GrammarSentence(
      id: data.id.present ? data.id.value : this.id,
      englishText: data.englishText.present
          ? data.englishText.value
          : this.englishText,
      koreanTranslation: data.koreanTranslation.present
          ? data.koreanTranslation.value
          : this.koreanTranslation,
      grammarCategory: data.grammarCategory.present
          ? data.grammarCategory.value
          : this.grammarCategory,
      curriculumFormId: data.curriculumFormId.present
          ? data.curriculumFormId.value
          : this.curriculumFormId,
      curriculumFormName: data.curriculumFormName.present
          ? data.curriculumFormName.value
          : this.curriculumFormName,
      recommendedSchoolLevel: data.recommendedSchoolLevel.present
          ? data.recommendedSchoolLevel.value
          : this.recommendedSchoolLevel,
      chunksJson: data.chunksJson.present
          ? data.chunksJson.value
          : this.chunksJson,
      scrambleTokensJson: data.scrambleTokensJson.present
          ? data.scrambleTokensJson.value
          : this.scrambleTokensJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GrammarSentence(')
          ..write('id: $id, ')
          ..write('englishText: $englishText, ')
          ..write('koreanTranslation: $koreanTranslation, ')
          ..write('grammarCategory: $grammarCategory, ')
          ..write('curriculumFormId: $curriculumFormId, ')
          ..write('curriculumFormName: $curriculumFormName, ')
          ..write('recommendedSchoolLevel: $recommendedSchoolLevel, ')
          ..write('chunksJson: $chunksJson, ')
          ..write('scrambleTokensJson: $scrambleTokensJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    englishText,
    koreanTranslation,
    grammarCategory,
    curriculumFormId,
    curriculumFormName,
    recommendedSchoolLevel,
    chunksJson,
    scrambleTokensJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GrammarSentence &&
          other.id == this.id &&
          other.englishText == this.englishText &&
          other.koreanTranslation == this.koreanTranslation &&
          other.grammarCategory == this.grammarCategory &&
          other.curriculumFormId == this.curriculumFormId &&
          other.curriculumFormName == this.curriculumFormName &&
          other.recommendedSchoolLevel == this.recommendedSchoolLevel &&
          other.chunksJson == this.chunksJson &&
          other.scrambleTokensJson == this.scrambleTokensJson);
}

class GrammarSentencesCompanion extends UpdateCompanion<GrammarSentence> {
  final Value<String> id;
  final Value<String> englishText;
  final Value<String> koreanTranslation;
  final Value<String> grammarCategory;
  final Value<int> curriculumFormId;
  final Value<String> curriculumFormName;
  final Value<String> recommendedSchoolLevel;
  final Value<String> chunksJson;
  final Value<String> scrambleTokensJson;
  final Value<int> rowid;
  const GrammarSentencesCompanion({
    this.id = const Value.absent(),
    this.englishText = const Value.absent(),
    this.koreanTranslation = const Value.absent(),
    this.grammarCategory = const Value.absent(),
    this.curriculumFormId = const Value.absent(),
    this.curriculumFormName = const Value.absent(),
    this.recommendedSchoolLevel = const Value.absent(),
    this.chunksJson = const Value.absent(),
    this.scrambleTokensJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GrammarSentencesCompanion.insert({
    required String id,
    required String englishText,
    required String koreanTranslation,
    required String grammarCategory,
    required int curriculumFormId,
    required String curriculumFormName,
    required String recommendedSchoolLevel,
    this.chunksJson = const Value.absent(),
    this.scrambleTokensJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       englishText = Value(englishText),
       koreanTranslation = Value(koreanTranslation),
       grammarCategory = Value(grammarCategory),
       curriculumFormId = Value(curriculumFormId),
       curriculumFormName = Value(curriculumFormName),
       recommendedSchoolLevel = Value(recommendedSchoolLevel);
  static Insertable<GrammarSentence> custom({
    Expression<String>? id,
    Expression<String>? englishText,
    Expression<String>? koreanTranslation,
    Expression<String>? grammarCategory,
    Expression<int>? curriculumFormId,
    Expression<String>? curriculumFormName,
    Expression<String>? recommendedSchoolLevel,
    Expression<String>? chunksJson,
    Expression<String>? scrambleTokensJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (englishText != null) 'english_text': englishText,
      if (koreanTranslation != null) 'korean_translation': koreanTranslation,
      if (grammarCategory != null) 'grammar_category': grammarCategory,
      if (curriculumFormId != null) 'curriculum_form_id': curriculumFormId,
      if (curriculumFormName != null)
        'curriculum_form_name': curriculumFormName,
      if (recommendedSchoolLevel != null)
        'recommended_school_level': recommendedSchoolLevel,
      if (chunksJson != null) 'chunks_json': chunksJson,
      if (scrambleTokensJson != null)
        'scramble_tokens_json': scrambleTokensJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GrammarSentencesCompanion copyWith({
    Value<String>? id,
    Value<String>? englishText,
    Value<String>? koreanTranslation,
    Value<String>? grammarCategory,
    Value<int>? curriculumFormId,
    Value<String>? curriculumFormName,
    Value<String>? recommendedSchoolLevel,
    Value<String>? chunksJson,
    Value<String>? scrambleTokensJson,
    Value<int>? rowid,
  }) {
    return GrammarSentencesCompanion(
      id: id ?? this.id,
      englishText: englishText ?? this.englishText,
      koreanTranslation: koreanTranslation ?? this.koreanTranslation,
      grammarCategory: grammarCategory ?? this.grammarCategory,
      curriculumFormId: curriculumFormId ?? this.curriculumFormId,
      curriculumFormName: curriculumFormName ?? this.curriculumFormName,
      recommendedSchoolLevel:
          recommendedSchoolLevel ?? this.recommendedSchoolLevel,
      chunksJson: chunksJson ?? this.chunksJson,
      scrambleTokensJson: scrambleTokensJson ?? this.scrambleTokensJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (englishText.present) {
      map['english_text'] = Variable<String>(englishText.value);
    }
    if (koreanTranslation.present) {
      map['korean_translation'] = Variable<String>(koreanTranslation.value);
    }
    if (grammarCategory.present) {
      map['grammar_category'] = Variable<String>(grammarCategory.value);
    }
    if (curriculumFormId.present) {
      map['curriculum_form_id'] = Variable<int>(curriculumFormId.value);
    }
    if (curriculumFormName.present) {
      map['curriculum_form_name'] = Variable<String>(curriculumFormName.value);
    }
    if (recommendedSchoolLevel.present) {
      map['recommended_school_level'] = Variable<String>(
        recommendedSchoolLevel.value,
      );
    }
    if (chunksJson.present) {
      map['chunks_json'] = Variable<String>(chunksJson.value);
    }
    if (scrambleTokensJson.present) {
      map['scramble_tokens_json'] = Variable<String>(scrambleTokensJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GrammarSentencesCompanion(')
          ..write('id: $id, ')
          ..write('englishText: $englishText, ')
          ..write('koreanTranslation: $koreanTranslation, ')
          ..write('grammarCategory: $grammarCategory, ')
          ..write('curriculumFormId: $curriculumFormId, ')
          ..write('curriculumFormName: $curriculumFormName, ')
          ..write('recommendedSchoolLevel: $recommendedSchoolLevel, ')
          ..write('chunksJson: $chunksJson, ')
          ..write('scrambleTokensJson: $scrambleTokensJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SentenceWordLinksTable extends SentenceWordLinks
    with TableInfo<$SentenceWordLinksTable, SentenceWordLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SentenceWordLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sentenceIdMeta = const VerificationMeta(
    'sentenceId',
  );
  @override
  late final GeneratedColumn<String> sentenceId = GeneratedColumn<String>(
    'sentence_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES grammar_sentences (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES words (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [sentenceId, wordId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sentence_word_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<SentenceWordLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sentence_id')) {
      context.handle(
        _sentenceIdMeta,
        sentenceId.isAcceptableOrUnknown(data['sentence_id']!, _sentenceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sentenceIdMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sentenceId, wordId};
  @override
  SentenceWordLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SentenceWordLink(
      sentenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sentence_id'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
    );
  }

  @override
  $SentenceWordLinksTable createAlias(String alias) {
    return $SentenceWordLinksTable(attachedDatabase, alias);
  }
}

class SentenceWordLink extends DataClass
    implements Insertable<SentenceWordLink> {
  /// 연결된 문장 ID.
  final String sentenceId;

  /// 문장에 포함된 기본 어휘 ID.
  final String wordId;
  const SentenceWordLink({required this.sentenceId, required this.wordId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sentence_id'] = Variable<String>(sentenceId);
    map['word_id'] = Variable<String>(wordId);
    return map;
  }

  SentenceWordLinksCompanion toCompanion(bool nullToAbsent) {
    return SentenceWordLinksCompanion(
      sentenceId: Value(sentenceId),
      wordId: Value(wordId),
    );
  }

  factory SentenceWordLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SentenceWordLink(
      sentenceId: serializer.fromJson<String>(json['sentenceId']),
      wordId: serializer.fromJson<String>(json['wordId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sentenceId': serializer.toJson<String>(sentenceId),
      'wordId': serializer.toJson<String>(wordId),
    };
  }

  SentenceWordLink copyWith({String? sentenceId, String? wordId}) =>
      SentenceWordLink(
        sentenceId: sentenceId ?? this.sentenceId,
        wordId: wordId ?? this.wordId,
      );
  SentenceWordLink copyWithCompanion(SentenceWordLinksCompanion data) {
    return SentenceWordLink(
      sentenceId: data.sentenceId.present
          ? data.sentenceId.value
          : this.sentenceId,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SentenceWordLink(')
          ..write('sentenceId: $sentenceId, ')
          ..write('wordId: $wordId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sentenceId, wordId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SentenceWordLink &&
          other.sentenceId == this.sentenceId &&
          other.wordId == this.wordId);
}

class SentenceWordLinksCompanion extends UpdateCompanion<SentenceWordLink> {
  final Value<String> sentenceId;
  final Value<String> wordId;
  final Value<int> rowid;
  const SentenceWordLinksCompanion({
    this.sentenceId = const Value.absent(),
    this.wordId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SentenceWordLinksCompanion.insert({
    required String sentenceId,
    required String wordId,
    this.rowid = const Value.absent(),
  }) : sentenceId = Value(sentenceId),
       wordId = Value(wordId);
  static Insertable<SentenceWordLink> custom({
    Expression<String>? sentenceId,
    Expression<String>? wordId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sentenceId != null) 'sentence_id': sentenceId,
      if (wordId != null) 'word_id': wordId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SentenceWordLinksCompanion copyWith({
    Value<String>? sentenceId,
    Value<String>? wordId,
    Value<int>? rowid,
  }) {
    return SentenceWordLinksCompanion(
      sentenceId: sentenceId ?? this.sentenceId,
      wordId: wordId ?? this.wordId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sentenceId.present) {
      map['sentence_id'] = Variable<String>(sentenceId.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SentenceWordLinksCompanion(')
          ..write('sentenceId: $sentenceId, ')
          ..write('wordId: $wordId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StudyProgressRecordsTable extends StudyProgressRecords
    with TableInfo<$StudyProgressRecordsTable, StudyProgressRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudyProgressRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES words (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _stabilityMeta = const VerificationMeta(
    'stability',
  );
  @override
  late final GeneratedColumn<double> stability = GeneratedColumn<double>(
    'stability',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<double> difficulty = GeneratedColumn<double>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elapsedDaysMeta = const VerificationMeta(
    'elapsedDays',
  );
  @override
  late final GeneratedColumn<int> elapsedDays = GeneratedColumn<int>(
    'elapsed_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledDaysMeta = const VerificationMeta(
    'scheduledDays',
  );
  @override
  late final GeneratedColumn<int> scheduledDays = GeneratedColumn<int>(
    'scheduled_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repetitionsMeta = const VerificationMeta(
    'repetitions',
  );
  @override
  late final GeneratedColumn<int> repetitions = GeneratedColumn<int>(
    'repetitions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReviewedAtMeta = const VerificationMeta(
    'lastReviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReviewedAt =
      GeneratedColumn<DateTime>(
        'last_reviewed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDirtyMeta = const VerificationMeta(
    'isDirty',
  );
  @override
  late final GeneratedColumn<bool> isDirty = GeneratedColumn<bool>(
    'is_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isExcludedMeta = const VerificationMeta(
    'isExcluded',
  );
  @override
  late final GeneratedColumn<bool> isExcluded = GeneratedColumn<bool>(
    'is_excluded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_excluded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    wordId,
    stability,
    difficulty,
    elapsedDays,
    scheduledDays,
    repetitions,
    lapses,
    state,
    dueAt,
    lastReviewedAt,
    updatedAt,
    isDirty,
    isExcluded,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'study_progress_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudyProgressRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('stability')) {
      context.handle(
        _stabilityMeta,
        stability.isAcceptableOrUnknown(data['stability']!, _stabilityMeta),
      );
    } else if (isInserting) {
      context.missing(_stabilityMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('elapsed_days')) {
      context.handle(
        _elapsedDaysMeta,
        elapsedDays.isAcceptableOrUnknown(
          data['elapsed_days']!,
          _elapsedDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_elapsedDaysMeta);
    }
    if (data.containsKey('scheduled_days')) {
      context.handle(
        _scheduledDaysMeta,
        scheduledDays.isAcceptableOrUnknown(
          data['scheduled_days']!,
          _scheduledDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledDaysMeta);
    }
    if (data.containsKey('repetitions')) {
      context.handle(
        _repetitionsMeta,
        repetitions.isAcceptableOrUnknown(
          data['repetitions']!,
          _repetitionsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_repetitionsMeta);
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    } else if (isInserting) {
      context.missing(_lapsesMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    } else if (isInserting) {
      context.missing(_dueAtMeta);
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
        _lastReviewedAtMeta,
        lastReviewedAt.isAcceptableOrUnknown(
          data['last_reviewed_at']!,
          _lastReviewedAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_dirty')) {
      context.handle(
        _isDirtyMeta,
        isDirty.isAcceptableOrUnknown(data['is_dirty']!, _isDirtyMeta),
      );
    }
    if (data.containsKey('is_excluded')) {
      context.handle(
        _isExcludedMeta,
        isExcluded.isAcceptableOrUnknown(data['is_excluded']!, _isExcludedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wordId};
  @override
  StudyProgressRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudyProgressRecord(
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      stability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty'],
      )!,
      elapsedDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_days'],
      )!,
      scheduledDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_days'],
      )!,
      repetitions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repetitions'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      )!,
      lastReviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_reviewed_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      isDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_dirty'],
      )!,
      isExcluded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_excluded'],
      )!,
    );
  }

  @override
  $StudyProgressRecordsTable createAlias(String alias) {
    return $StudyProgressRecordsTable(attachedDatabase, alias);
  }
}

class StudyProgressRecord extends DataClass
    implements Insertable<StudyProgressRecord> {
  /// 대상 단어 ID (1:1, 정적 번들 갱신 시 사용자 기록 보호를 위해 restrict 적용).
  final String wordId;

  /// FSRS-5 기억 안정성 (Stability, 일 단위).
  final double stability;

  /// FSRS-5 카드 난이도 (Difficulty, 1.0 ~ 10.0).
  final double difficulty;

  /// 직전 복습 이후 경과 일수.
  final int elapsedDays;

  /// 다음 복습까지 예정된 간격 일수.
  final int scheduledDays;

  /// 누적 복습 횟수.
  final int repetitions;

  /// 누적 오답(Again) 횟수 — Track 2 우선순위 조인 가중치에 활용.
  final int lapses;

  /// FSRS 상태 (`newCard`, `learning`, `review`, `relearning`).
  final String state;

  /// 다음 복습 예정 시각 (UTC).
  final DateTime dueAt;

  /// 마지막 복습 시각 (UTC).
  final DateTime? lastReviewedAt;

  /// 클라우드 LWW(Last-Write-Wins) 병합용 최종 수정 시각 (UTC).
  final DateTime updatedAt;

  /// 클라우드 미동기화 변경 여부 (`true`이면 다음 동기화 배치 대상).
  final bool isDirty;

  /// 사용자가 확실히 아는 단어로 표시해 반복 출제에서 제외할지 여부.
  final bool isExcluded;
  const StudyProgressRecord({
    required this.wordId,
    required this.stability,
    required this.difficulty,
    required this.elapsedDays,
    required this.scheduledDays,
    required this.repetitions,
    required this.lapses,
    required this.state,
    required this.dueAt,
    this.lastReviewedAt,
    required this.updatedAt,
    required this.isDirty,
    required this.isExcluded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['word_id'] = Variable<String>(wordId);
    map['stability'] = Variable<double>(stability);
    map['difficulty'] = Variable<double>(difficulty);
    map['elapsed_days'] = Variable<int>(elapsedDays);
    map['scheduled_days'] = Variable<int>(scheduledDays);
    map['repetitions'] = Variable<int>(repetitions);
    map['lapses'] = Variable<int>(lapses);
    map['state'] = Variable<String>(state);
    map['due_at'] = Variable<DateTime>(dueAt);
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_dirty'] = Variable<bool>(isDirty);
    map['is_excluded'] = Variable<bool>(isExcluded);
    return map;
  }

  StudyProgressRecordsCompanion toCompanion(bool nullToAbsent) {
    return StudyProgressRecordsCompanion(
      wordId: Value(wordId),
      stability: Value(stability),
      difficulty: Value(difficulty),
      elapsedDays: Value(elapsedDays),
      scheduledDays: Value(scheduledDays),
      repetitions: Value(repetitions),
      lapses: Value(lapses),
      state: Value(state),
      dueAt: Value(dueAt),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
      updatedAt: Value(updatedAt),
      isDirty: Value(isDirty),
      isExcluded: Value(isExcluded),
    );
  }

  factory StudyProgressRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudyProgressRecord(
      wordId: serializer.fromJson<String>(json['wordId']),
      stability: serializer.fromJson<double>(json['stability']),
      difficulty: serializer.fromJson<double>(json['difficulty']),
      elapsedDays: serializer.fromJson<int>(json['elapsedDays']),
      scheduledDays: serializer.fromJson<int>(json['scheduledDays']),
      repetitions: serializer.fromJson<int>(json['repetitions']),
      lapses: serializer.fromJson<int>(json['lapses']),
      state: serializer.fromJson<String>(json['state']),
      dueAt: serializer.fromJson<DateTime>(json['dueAt']),
      lastReviewedAt: serializer.fromJson<DateTime?>(json['lastReviewedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      isDirty: serializer.fromJson<bool>(json['isDirty']),
      isExcluded: serializer.fromJson<bool>(json['isExcluded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wordId': serializer.toJson<String>(wordId),
      'stability': serializer.toJson<double>(stability),
      'difficulty': serializer.toJson<double>(difficulty),
      'elapsedDays': serializer.toJson<int>(elapsedDays),
      'scheduledDays': serializer.toJson<int>(scheduledDays),
      'repetitions': serializer.toJson<int>(repetitions),
      'lapses': serializer.toJson<int>(lapses),
      'state': serializer.toJson<String>(state),
      'dueAt': serializer.toJson<DateTime>(dueAt),
      'lastReviewedAt': serializer.toJson<DateTime?>(lastReviewedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'isDirty': serializer.toJson<bool>(isDirty),
      'isExcluded': serializer.toJson<bool>(isExcluded),
    };
  }

  StudyProgressRecord copyWith({
    String? wordId,
    double? stability,
    double? difficulty,
    int? elapsedDays,
    int? scheduledDays,
    int? repetitions,
    int? lapses,
    String? state,
    DateTime? dueAt,
    Value<DateTime?> lastReviewedAt = const Value.absent(),
    DateTime? updatedAt,
    bool? isDirty,
    bool? isExcluded,
  }) => StudyProgressRecord(
    wordId: wordId ?? this.wordId,
    stability: stability ?? this.stability,
    difficulty: difficulty ?? this.difficulty,
    elapsedDays: elapsedDays ?? this.elapsedDays,
    scheduledDays: scheduledDays ?? this.scheduledDays,
    repetitions: repetitions ?? this.repetitions,
    lapses: lapses ?? this.lapses,
    state: state ?? this.state,
    dueAt: dueAt ?? this.dueAt,
    lastReviewedAt: lastReviewedAt.present
        ? lastReviewedAt.value
        : this.lastReviewedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    isDirty: isDirty ?? this.isDirty,
    isExcluded: isExcluded ?? this.isExcluded,
  );
  StudyProgressRecord copyWithCompanion(StudyProgressRecordsCompanion data) {
    return StudyProgressRecord(
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      stability: data.stability.present ? data.stability.value : this.stability,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      elapsedDays: data.elapsedDays.present
          ? data.elapsedDays.value
          : this.elapsedDays,
      scheduledDays: data.scheduledDays.present
          ? data.scheduledDays.value
          : this.scheduledDays,
      repetitions: data.repetitions.present
          ? data.repetitions.value
          : this.repetitions,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      state: data.state.present ? data.state.value : this.state,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isDirty: data.isDirty.present ? data.isDirty.value : this.isDirty,
      isExcluded: data.isExcluded.present
          ? data.isExcluded.value
          : this.isExcluded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudyProgressRecord(')
          ..write('wordId: $wordId, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('elapsedDays: $elapsedDays, ')
          ..write('scheduledDays: $scheduledDays, ')
          ..write('repetitions: $repetitions, ')
          ..write('lapses: $lapses, ')
          ..write('state: $state, ')
          ..write('dueAt: $dueAt, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDirty: $isDirty, ')
          ..write('isExcluded: $isExcluded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    wordId,
    stability,
    difficulty,
    elapsedDays,
    scheduledDays,
    repetitions,
    lapses,
    state,
    dueAt,
    lastReviewedAt,
    updatedAt,
    isDirty,
    isExcluded,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudyProgressRecord &&
          other.wordId == this.wordId &&
          other.stability == this.stability &&
          other.difficulty == this.difficulty &&
          other.elapsedDays == this.elapsedDays &&
          other.scheduledDays == this.scheduledDays &&
          other.repetitions == this.repetitions &&
          other.lapses == this.lapses &&
          other.state == this.state &&
          other.dueAt == this.dueAt &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.updatedAt == this.updatedAt &&
          other.isDirty == this.isDirty &&
          other.isExcluded == this.isExcluded);
}

class StudyProgressRecordsCompanion
    extends UpdateCompanion<StudyProgressRecord> {
  final Value<String> wordId;
  final Value<double> stability;
  final Value<double> difficulty;
  final Value<int> elapsedDays;
  final Value<int> scheduledDays;
  final Value<int> repetitions;
  final Value<int> lapses;
  final Value<String> state;
  final Value<DateTime> dueAt;
  final Value<DateTime?> lastReviewedAt;
  final Value<DateTime> updatedAt;
  final Value<bool> isDirty;
  final Value<bool> isExcluded;
  final Value<int> rowid;
  const StudyProgressRecordsCompanion({
    this.wordId = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.elapsedDays = const Value.absent(),
    this.scheduledDays = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.lapses = const Value.absent(),
    this.state = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isDirty = const Value.absent(),
    this.isExcluded = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StudyProgressRecordsCompanion.insert({
    required String wordId,
    required double stability,
    required double difficulty,
    required int elapsedDays,
    required int scheduledDays,
    required int repetitions,
    required int lapses,
    required String state,
    required DateTime dueAt,
    this.lastReviewedAt = const Value.absent(),
    required DateTime updatedAt,
    this.isDirty = const Value.absent(),
    this.isExcluded = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : wordId = Value(wordId),
       stability = Value(stability),
       difficulty = Value(difficulty),
       elapsedDays = Value(elapsedDays),
       scheduledDays = Value(scheduledDays),
       repetitions = Value(repetitions),
       lapses = Value(lapses),
       state = Value(state),
       dueAt = Value(dueAt),
       updatedAt = Value(updatedAt);
  static Insertable<StudyProgressRecord> custom({
    Expression<String>? wordId,
    Expression<double>? stability,
    Expression<double>? difficulty,
    Expression<int>? elapsedDays,
    Expression<int>? scheduledDays,
    Expression<int>? repetitions,
    Expression<int>? lapses,
    Expression<String>? state,
    Expression<DateTime>? dueAt,
    Expression<DateTime>? lastReviewedAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isDirty,
    Expression<bool>? isExcluded,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (wordId != null) 'word_id': wordId,
      if (stability != null) 'stability': stability,
      if (difficulty != null) 'difficulty': difficulty,
      if (elapsedDays != null) 'elapsed_days': elapsedDays,
      if (scheduledDays != null) 'scheduled_days': scheduledDays,
      if (repetitions != null) 'repetitions': repetitions,
      if (lapses != null) 'lapses': lapses,
      if (state != null) 'state': state,
      if (dueAt != null) 'due_at': dueAt,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isDirty != null) 'is_dirty': isDirty,
      if (isExcluded != null) 'is_excluded': isExcluded,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StudyProgressRecordsCompanion copyWith({
    Value<String>? wordId,
    Value<double>? stability,
    Value<double>? difficulty,
    Value<int>? elapsedDays,
    Value<int>? scheduledDays,
    Value<int>? repetitions,
    Value<int>? lapses,
    Value<String>? state,
    Value<DateTime>? dueAt,
    Value<DateTime?>? lastReviewedAt,
    Value<DateTime>? updatedAt,
    Value<bool>? isDirty,
    Value<bool>? isExcluded,
    Value<int>? rowid,
  }) {
    return StudyProgressRecordsCompanion(
      wordId: wordId ?? this.wordId,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      elapsedDays: elapsedDays ?? this.elapsedDays,
      scheduledDays: scheduledDays ?? this.scheduledDays,
      repetitions: repetitions ?? this.repetitions,
      lapses: lapses ?? this.lapses,
      state: state ?? this.state,
      dueAt: dueAt ?? this.dueAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDirty: isDirty ?? this.isDirty,
      isExcluded: isExcluded ?? this.isExcluded,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (stability.present) {
      map['stability'] = Variable<double>(stability.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<double>(difficulty.value);
    }
    if (elapsedDays.present) {
      map['elapsed_days'] = Variable<int>(elapsedDays.value);
    }
    if (scheduledDays.present) {
      map['scheduled_days'] = Variable<int>(scheduledDays.value);
    }
    if (repetitions.present) {
      map['repetitions'] = Variable<int>(repetitions.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isDirty.present) {
      map['is_dirty'] = Variable<bool>(isDirty.value);
    }
    if (isExcluded.present) {
      map['is_excluded'] = Variable<bool>(isExcluded.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudyProgressRecordsCompanion(')
          ..write('wordId: $wordId, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('elapsedDays: $elapsedDays, ')
          ..write('scheduledDays: $scheduledDays, ')
          ..write('repetitions: $repetitions, ')
          ..write('lapses: $lapses, ')
          ..write('state: $state, ')
          ..write('dueAt: $dueAt, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDirty: $isDirty, ')
          ..write('isExcluded: $isExcluded, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GrammarAttemptsTable extends GrammarAttempts
    with TableInfo<$GrammarAttemptsTable, GrammarAttempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GrammarAttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sentenceIdMeta = const VerificationMeta(
    'sentenceId',
  );
  @override
  late final GeneratedColumn<String> sentenceId = GeneratedColumn<String>(
    'sentence_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES grammar_sentences (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _isCorrectMeta = const VerificationMeta(
    'isCorrect',
  );
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
    'is_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _wrongCountMeta = const VerificationMeta(
    'wrongCount',
  );
  @override
  late final GeneratedColumn<int> wrongCount = GeneratedColumn<int>(
    'wrong_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastAttemptedAtMeta = const VerificationMeta(
    'lastAttemptedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastAttemptedAt =
      GeneratedColumn<DateTime>(
        'last_attempted_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDirtyMeta = const VerificationMeta(
    'isDirty',
  );
  @override
  late final GeneratedColumn<bool> isDirty = GeneratedColumn<bool>(
    'is_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    sentenceId,
    isCorrect,
    wrongCount,
    lastAttemptedAt,
    updatedAt,
    isDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grammar_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<GrammarAttempt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sentence_id')) {
      context.handle(
        _sentenceIdMeta,
        sentenceId.isAcceptableOrUnknown(data['sentence_id']!, _sentenceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sentenceIdMeta);
    }
    if (data.containsKey('is_correct')) {
      context.handle(
        _isCorrectMeta,
        isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta),
      );
    } else if (isInserting) {
      context.missing(_isCorrectMeta);
    }
    if (data.containsKey('wrong_count')) {
      context.handle(
        _wrongCountMeta,
        wrongCount.isAcceptableOrUnknown(data['wrong_count']!, _wrongCountMeta),
      );
    }
    if (data.containsKey('last_attempted_at')) {
      context.handle(
        _lastAttemptedAtMeta,
        lastAttemptedAt.isAcceptableOrUnknown(
          data['last_attempted_at']!,
          _lastAttemptedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastAttemptedAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_dirty')) {
      context.handle(
        _isDirtyMeta,
        isDirty.isAcceptableOrUnknown(data['is_dirty']!, _isDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sentenceId};
  @override
  GrammarAttempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GrammarAttempt(
      sentenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sentence_id'],
      )!,
      isCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_correct'],
      )!,
      wrongCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wrong_count'],
      )!,
      lastAttemptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_attempted_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      isDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_dirty'],
      )!,
    );
  }

  @override
  $GrammarAttemptsTable createAlias(String alias) {
    return $GrammarAttemptsTable(attachedDatabase, alias);
  }
}

class GrammarAttempt extends DataClass implements Insertable<GrammarAttempt> {
  /// 풀이 대상 문장 ID (1:1, 정적 문장 갱신 시 사용자 기록 보호를 위해 restrict 적용).
  final String sentenceId;

  /// 최근 풀이 정답 여부.
  final bool isCorrect;

  /// 누적 오답 횟수.
  final int wrongCount;

  /// 마지막 풀이 시각 (UTC).
  final DateTime lastAttemptedAt;

  /// 클라우드 LWW 병합용 최종 수정 시각 (UTC).
  final DateTime updatedAt;

  /// 클라우드 미동기화 변경 여부.
  final bool isDirty;
  const GrammarAttempt({
    required this.sentenceId,
    required this.isCorrect,
    required this.wrongCount,
    required this.lastAttemptedAt,
    required this.updatedAt,
    required this.isDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sentence_id'] = Variable<String>(sentenceId);
    map['is_correct'] = Variable<bool>(isCorrect);
    map['wrong_count'] = Variable<int>(wrongCount);
    map['last_attempted_at'] = Variable<DateTime>(lastAttemptedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_dirty'] = Variable<bool>(isDirty);
    return map;
  }

  GrammarAttemptsCompanion toCompanion(bool nullToAbsent) {
    return GrammarAttemptsCompanion(
      sentenceId: Value(sentenceId),
      isCorrect: Value(isCorrect),
      wrongCount: Value(wrongCount),
      lastAttemptedAt: Value(lastAttemptedAt),
      updatedAt: Value(updatedAt),
      isDirty: Value(isDirty),
    );
  }

  factory GrammarAttempt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GrammarAttempt(
      sentenceId: serializer.fromJson<String>(json['sentenceId']),
      isCorrect: serializer.fromJson<bool>(json['isCorrect']),
      wrongCount: serializer.fromJson<int>(json['wrongCount']),
      lastAttemptedAt: serializer.fromJson<DateTime>(json['lastAttemptedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      isDirty: serializer.fromJson<bool>(json['isDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sentenceId': serializer.toJson<String>(sentenceId),
      'isCorrect': serializer.toJson<bool>(isCorrect),
      'wrongCount': serializer.toJson<int>(wrongCount),
      'lastAttemptedAt': serializer.toJson<DateTime>(lastAttemptedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'isDirty': serializer.toJson<bool>(isDirty),
    };
  }

  GrammarAttempt copyWith({
    String? sentenceId,
    bool? isCorrect,
    int? wrongCount,
    DateTime? lastAttemptedAt,
    DateTime? updatedAt,
    bool? isDirty,
  }) => GrammarAttempt(
    sentenceId: sentenceId ?? this.sentenceId,
    isCorrect: isCorrect ?? this.isCorrect,
    wrongCount: wrongCount ?? this.wrongCount,
    lastAttemptedAt: lastAttemptedAt ?? this.lastAttemptedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    isDirty: isDirty ?? this.isDirty,
  );
  GrammarAttempt copyWithCompanion(GrammarAttemptsCompanion data) {
    return GrammarAttempt(
      sentenceId: data.sentenceId.present
          ? data.sentenceId.value
          : this.sentenceId,
      isCorrect: data.isCorrect.present ? data.isCorrect.value : this.isCorrect,
      wrongCount: data.wrongCount.present
          ? data.wrongCount.value
          : this.wrongCount,
      lastAttemptedAt: data.lastAttemptedAt.present
          ? data.lastAttemptedAt.value
          : this.lastAttemptedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isDirty: data.isDirty.present ? data.isDirty.value : this.isDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GrammarAttempt(')
          ..write('sentenceId: $sentenceId, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('wrongCount: $wrongCount, ')
          ..write('lastAttemptedAt: $lastAttemptedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDirty: $isDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sentenceId,
    isCorrect,
    wrongCount,
    lastAttemptedAt,
    updatedAt,
    isDirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GrammarAttempt &&
          other.sentenceId == this.sentenceId &&
          other.isCorrect == this.isCorrect &&
          other.wrongCount == this.wrongCount &&
          other.lastAttemptedAt == this.lastAttemptedAt &&
          other.updatedAt == this.updatedAt &&
          other.isDirty == this.isDirty);
}

class GrammarAttemptsCompanion extends UpdateCompanion<GrammarAttempt> {
  final Value<String> sentenceId;
  final Value<bool> isCorrect;
  final Value<int> wrongCount;
  final Value<DateTime> lastAttemptedAt;
  final Value<DateTime> updatedAt;
  final Value<bool> isDirty;
  final Value<int> rowid;
  const GrammarAttemptsCompanion({
    this.sentenceId = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.wrongCount = const Value.absent(),
    this.lastAttemptedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isDirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GrammarAttemptsCompanion.insert({
    required String sentenceId,
    required bool isCorrect,
    this.wrongCount = const Value.absent(),
    required DateTime lastAttemptedAt,
    required DateTime updatedAt,
    this.isDirty = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sentenceId = Value(sentenceId),
       isCorrect = Value(isCorrect),
       lastAttemptedAt = Value(lastAttemptedAt),
       updatedAt = Value(updatedAt);
  static Insertable<GrammarAttempt> custom({
    Expression<String>? sentenceId,
    Expression<bool>? isCorrect,
    Expression<int>? wrongCount,
    Expression<DateTime>? lastAttemptedAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isDirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sentenceId != null) 'sentence_id': sentenceId,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (wrongCount != null) 'wrong_count': wrongCount,
      if (lastAttemptedAt != null) 'last_attempted_at': lastAttemptedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isDirty != null) 'is_dirty': isDirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GrammarAttemptsCompanion copyWith({
    Value<String>? sentenceId,
    Value<bool>? isCorrect,
    Value<int>? wrongCount,
    Value<DateTime>? lastAttemptedAt,
    Value<DateTime>? updatedAt,
    Value<bool>? isDirty,
    Value<int>? rowid,
  }) {
    return GrammarAttemptsCompanion(
      sentenceId: sentenceId ?? this.sentenceId,
      isCorrect: isCorrect ?? this.isCorrect,
      wrongCount: wrongCount ?? this.wrongCount,
      lastAttemptedAt: lastAttemptedAt ?? this.lastAttemptedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDirty: isDirty ?? this.isDirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sentenceId.present) {
      map['sentence_id'] = Variable<String>(sentenceId.value);
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    if (wrongCount.present) {
      map['wrong_count'] = Variable<int>(wrongCount.value);
    }
    if (lastAttemptedAt.present) {
      map['last_attempted_at'] = Variable<DateTime>(lastAttemptedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isDirty.present) {
      map['is_dirty'] = Variable<bool>(isDirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GrammarAttemptsCompanion(')
          ..write('sentenceId: $sentenceId, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('wrongCount: $wrongCount, ')
          ..write('lastAttemptedAt: $lastAttemptedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDirty: $isDirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserPreferencesRecordsTable extends UserPreferencesRecords
    with TableInfo<$UserPreferencesRecordsTable, UserPreferencesRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserPreferencesRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedWordLevelsJsonMeta =
      const VerificationMeta('selectedWordLevelsJson');
  @override
  late final GeneratedColumn<String> selectedWordLevelsJson =
      GeneratedColumn<String>(
        'selected_word_levels_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _hideMasteredWordsMeta = const VerificationMeta(
    'hideMasteredWords',
  );
  @override
  late final GeneratedColumn<bool> hideMasteredWords = GeneratedColumn<bool>(
    'hide_mastered_words',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hide_mastered_words" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _selectedGrammarCategoriesJsonMeta =
      const VerificationMeta('selectedGrammarCategoriesJson');
  @override
  late final GeneratedColumn<String> selectedGrammarCategoriesJson =
      GeneratedColumn<String>(
        'selected_grammar_categories_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDirtyMeta = const VerificationMeta(
    'isDirty',
  );
  @override
  late final GeneratedColumn<bool> isDirty = GeneratedColumn<bool>(
    'is_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    selectedWordLevelsJson,
    hideMasteredWords,
    selectedGrammarCategoriesJson,
    updatedAt,
    isDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_preferences_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserPreferencesRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('selected_word_levels_json')) {
      context.handle(
        _selectedWordLevelsJsonMeta,
        selectedWordLevelsJson.isAcceptableOrUnknown(
          data['selected_word_levels_json']!,
          _selectedWordLevelsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_selectedWordLevelsJsonMeta);
    }
    if (data.containsKey('hide_mastered_words')) {
      context.handle(
        _hideMasteredWordsMeta,
        hideMasteredWords.isAcceptableOrUnknown(
          data['hide_mastered_words']!,
          _hideMasteredWordsMeta,
        ),
      );
    }
    if (data.containsKey('selected_grammar_categories_json')) {
      context.handle(
        _selectedGrammarCategoriesJsonMeta,
        selectedGrammarCategoriesJson.isAcceptableOrUnknown(
          data['selected_grammar_categories_json']!,
          _selectedGrammarCategoriesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_selectedGrammarCategoriesJsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_dirty')) {
      context.handle(
        _isDirtyMeta,
        isDirty.isAcceptableOrUnknown(data['is_dirty']!, _isDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserPreferencesRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserPreferencesRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      selectedWordLevelsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_word_levels_json'],
      )!,
      hideMasteredWords: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hide_mastered_words'],
      )!,
      selectedGrammarCategoriesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_grammar_categories_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      isDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_dirty'],
      )!,
    );
  }

  @override
  $UserPreferencesRecordsTable createAlias(String alias) {
    return $UserPreferencesRecordsTable(attachedDatabase, alias);
  }
}

class UserPreferencesRecord extends DataClass
    implements Insertable<UserPreferencesRecord> {
  /// 단일 설정 레코드 고정 키 (`'default'`).
  final String id;

  /// 선택된 Track 1 단어 수준 목록 JSON 배열.
  final String selectedWordLevelsJson;

  /// 확실히 아는 단어(`확실함`/`쉬움`) 숨기기 옵션 활성화 여부.
  final bool hideMasteredWords;

  /// 선택된 Track 2 문법 카테고리 목록 JSON 배열.
  final String selectedGrammarCategoriesJson;

  /// 클라우드 LWW 병합용 최종 수정 시각 (UTC).
  final DateTime updatedAt;

  /// 클라우드 미동기화 변경 여부.
  final bool isDirty;
  const UserPreferencesRecord({
    required this.id,
    required this.selectedWordLevelsJson,
    required this.hideMasteredWords,
    required this.selectedGrammarCategoriesJson,
    required this.updatedAt,
    required this.isDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['selected_word_levels_json'] = Variable<String>(selectedWordLevelsJson);
    map['hide_mastered_words'] = Variable<bool>(hideMasteredWords);
    map['selected_grammar_categories_json'] = Variable<String>(
      selectedGrammarCategoriesJson,
    );
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_dirty'] = Variable<bool>(isDirty);
    return map;
  }

  UserPreferencesRecordsCompanion toCompanion(bool nullToAbsent) {
    return UserPreferencesRecordsCompanion(
      id: Value(id),
      selectedWordLevelsJson: Value(selectedWordLevelsJson),
      hideMasteredWords: Value(hideMasteredWords),
      selectedGrammarCategoriesJson: Value(selectedGrammarCategoriesJson),
      updatedAt: Value(updatedAt),
      isDirty: Value(isDirty),
    );
  }

  factory UserPreferencesRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserPreferencesRecord(
      id: serializer.fromJson<String>(json['id']),
      selectedWordLevelsJson: serializer.fromJson<String>(
        json['selectedWordLevelsJson'],
      ),
      hideMasteredWords: serializer.fromJson<bool>(json['hideMasteredWords']),
      selectedGrammarCategoriesJson: serializer.fromJson<String>(
        json['selectedGrammarCategoriesJson'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      isDirty: serializer.fromJson<bool>(json['isDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'selectedWordLevelsJson': serializer.toJson<String>(
        selectedWordLevelsJson,
      ),
      'hideMasteredWords': serializer.toJson<bool>(hideMasteredWords),
      'selectedGrammarCategoriesJson': serializer.toJson<String>(
        selectedGrammarCategoriesJson,
      ),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'isDirty': serializer.toJson<bool>(isDirty),
    };
  }

  UserPreferencesRecord copyWith({
    String? id,
    String? selectedWordLevelsJson,
    bool? hideMasteredWords,
    String? selectedGrammarCategoriesJson,
    DateTime? updatedAt,
    bool? isDirty,
  }) => UserPreferencesRecord(
    id: id ?? this.id,
    selectedWordLevelsJson:
        selectedWordLevelsJson ?? this.selectedWordLevelsJson,
    hideMasteredWords: hideMasteredWords ?? this.hideMasteredWords,
    selectedGrammarCategoriesJson:
        selectedGrammarCategoriesJson ?? this.selectedGrammarCategoriesJson,
    updatedAt: updatedAt ?? this.updatedAt,
    isDirty: isDirty ?? this.isDirty,
  );
  UserPreferencesRecord copyWithCompanion(
    UserPreferencesRecordsCompanion data,
  ) {
    return UserPreferencesRecord(
      id: data.id.present ? data.id.value : this.id,
      selectedWordLevelsJson: data.selectedWordLevelsJson.present
          ? data.selectedWordLevelsJson.value
          : this.selectedWordLevelsJson,
      hideMasteredWords: data.hideMasteredWords.present
          ? data.hideMasteredWords.value
          : this.hideMasteredWords,
      selectedGrammarCategoriesJson: data.selectedGrammarCategoriesJson.present
          ? data.selectedGrammarCategoriesJson.value
          : this.selectedGrammarCategoriesJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isDirty: data.isDirty.present ? data.isDirty.value : this.isDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferencesRecord(')
          ..write('id: $id, ')
          ..write('selectedWordLevelsJson: $selectedWordLevelsJson, ')
          ..write('hideMasteredWords: $hideMasteredWords, ')
          ..write(
            'selectedGrammarCategoriesJson: $selectedGrammarCategoriesJson, ',
          )
          ..write('updatedAt: $updatedAt, ')
          ..write('isDirty: $isDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    selectedWordLevelsJson,
    hideMasteredWords,
    selectedGrammarCategoriesJson,
    updatedAt,
    isDirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserPreferencesRecord &&
          other.id == this.id &&
          other.selectedWordLevelsJson == this.selectedWordLevelsJson &&
          other.hideMasteredWords == this.hideMasteredWords &&
          other.selectedGrammarCategoriesJson ==
              this.selectedGrammarCategoriesJson &&
          other.updatedAt == this.updatedAt &&
          other.isDirty == this.isDirty);
}

class UserPreferencesRecordsCompanion
    extends UpdateCompanion<UserPreferencesRecord> {
  final Value<String> id;
  final Value<String> selectedWordLevelsJson;
  final Value<bool> hideMasteredWords;
  final Value<String> selectedGrammarCategoriesJson;
  final Value<DateTime> updatedAt;
  final Value<bool> isDirty;
  final Value<int> rowid;
  const UserPreferencesRecordsCompanion({
    this.id = const Value.absent(),
    this.selectedWordLevelsJson = const Value.absent(),
    this.hideMasteredWords = const Value.absent(),
    this.selectedGrammarCategoriesJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isDirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserPreferencesRecordsCompanion.insert({
    required String id,
    required String selectedWordLevelsJson,
    this.hideMasteredWords = const Value.absent(),
    required String selectedGrammarCategoriesJson,
    required DateTime updatedAt,
    this.isDirty = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       selectedWordLevelsJson = Value(selectedWordLevelsJson),
       selectedGrammarCategoriesJson = Value(selectedGrammarCategoriesJson),
       updatedAt = Value(updatedAt);
  static Insertable<UserPreferencesRecord> custom({
    Expression<String>? id,
    Expression<String>? selectedWordLevelsJson,
    Expression<bool>? hideMasteredWords,
    Expression<String>? selectedGrammarCategoriesJson,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isDirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (selectedWordLevelsJson != null)
        'selected_word_levels_json': selectedWordLevelsJson,
      if (hideMasteredWords != null) 'hide_mastered_words': hideMasteredWords,
      if (selectedGrammarCategoriesJson != null)
        'selected_grammar_categories_json': selectedGrammarCategoriesJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isDirty != null) 'is_dirty': isDirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserPreferencesRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? selectedWordLevelsJson,
    Value<bool>? hideMasteredWords,
    Value<String>? selectedGrammarCategoriesJson,
    Value<DateTime>? updatedAt,
    Value<bool>? isDirty,
    Value<int>? rowid,
  }) {
    return UserPreferencesRecordsCompanion(
      id: id ?? this.id,
      selectedWordLevelsJson:
          selectedWordLevelsJson ?? this.selectedWordLevelsJson,
      hideMasteredWords: hideMasteredWords ?? this.hideMasteredWords,
      selectedGrammarCategoriesJson:
          selectedGrammarCategoriesJson ?? this.selectedGrammarCategoriesJson,
      updatedAt: updatedAt ?? this.updatedAt,
      isDirty: isDirty ?? this.isDirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (selectedWordLevelsJson.present) {
      map['selected_word_levels_json'] = Variable<String>(
        selectedWordLevelsJson.value,
      );
    }
    if (hideMasteredWords.present) {
      map['hide_mastered_words'] = Variable<bool>(hideMasteredWords.value);
    }
    if (selectedGrammarCategoriesJson.present) {
      map['selected_grammar_categories_json'] = Variable<String>(
        selectedGrammarCategoriesJson.value,
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isDirty.present) {
      map['is_dirty'] = Variable<bool>(isDirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferencesRecordsCompanion(')
          ..write('id: $id, ')
          ..write('selectedWordLevelsJson: $selectedWordLevelsJson, ')
          ..write('hideMasteredWords: $hideMasteredWords, ')
          ..write(
            'selectedGrammarCategoriesJson: $selectedGrammarCategoriesJson, ',
          )
          ..write('updatedAt: $updatedAt, ')
          ..write('isDirty: $isDirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyStudyLogsTable extends DailyStudyLogs
    with TableInfo<$DailyStudyLogsTable, DailyStudyLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyStudyLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vocabCountMeta = const VerificationMeta(
    'vocabCount',
  );
  @override
  late final GeneratedColumn<int> vocabCount = GeneratedColumn<int>(
    'vocab_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _grammarCountMeta = const VerificationMeta(
    'grammarCount',
  );
  @override
  late final GeneratedColumn<int> grammarCount = GeneratedColumn<int>(
    'grammar_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDirtyMeta = const VerificationMeta(
    'isDirty',
  );
  @override
  late final GeneratedColumn<bool> isDirty = GeneratedColumn<bool>(
    'is_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    dateKey,
    vocabCount,
    grammarCount,
    updatedAt,
    isDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_study_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyStudyLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('vocab_count')) {
      context.handle(
        _vocabCountMeta,
        vocabCount.isAcceptableOrUnknown(data['vocab_count']!, _vocabCountMeta),
      );
    }
    if (data.containsKey('grammar_count')) {
      context.handle(
        _grammarCountMeta,
        grammarCount.isAcceptableOrUnknown(
          data['grammar_count']!,
          _grammarCountMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_dirty')) {
      context.handle(
        _isDirtyMeta,
        isDirty.isAcceptableOrUnknown(data['is_dirty']!, _isDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateKey};
  @override
  DailyStudyLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyStudyLogRow(
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      vocabCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vocab_count'],
      )!,
      grammarCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grammar_count'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      isDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_dirty'],
      )!,
    );
  }

  @override
  $DailyStudyLogsTable createAlias(String alias) {
    return $DailyStudyLogsTable(attachedDatabase, alias);
  }
}

class DailyStudyLogRow extends DataClass
    implements Insertable<DailyStudyLogRow> {
  /// 로컬 기준 날짜 키 (`YYYY-MM-DD`).
  final String dateKey;

  /// 해당 날짜에 학습(평가) 완료한 Track 1 단어 수.
  final int vocabCount;

  /// 해당 날짜에 풀이 완료한 Track 2 구문 문장 수.
  final int grammarCount;

  /// 클라우드 LWW 병합용 최종 수정 시각 (UTC).
  final DateTime updatedAt;

  /// 클라우드 미동기화 변경 여부.
  final bool isDirty;
  const DailyStudyLogRow({
    required this.dateKey,
    required this.vocabCount,
    required this.grammarCount,
    required this.updatedAt,
    required this.isDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_key'] = Variable<String>(dateKey);
    map['vocab_count'] = Variable<int>(vocabCount);
    map['grammar_count'] = Variable<int>(grammarCount);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_dirty'] = Variable<bool>(isDirty);
    return map;
  }

  DailyStudyLogsCompanion toCompanion(bool nullToAbsent) {
    return DailyStudyLogsCompanion(
      dateKey: Value(dateKey),
      vocabCount: Value(vocabCount),
      grammarCount: Value(grammarCount),
      updatedAt: Value(updatedAt),
      isDirty: Value(isDirty),
    );
  }

  factory DailyStudyLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyStudyLogRow(
      dateKey: serializer.fromJson<String>(json['dateKey']),
      vocabCount: serializer.fromJson<int>(json['vocabCount']),
      grammarCount: serializer.fromJson<int>(json['grammarCount']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      isDirty: serializer.fromJson<bool>(json['isDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateKey': serializer.toJson<String>(dateKey),
      'vocabCount': serializer.toJson<int>(vocabCount),
      'grammarCount': serializer.toJson<int>(grammarCount),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'isDirty': serializer.toJson<bool>(isDirty),
    };
  }

  DailyStudyLogRow copyWith({
    String? dateKey,
    int? vocabCount,
    int? grammarCount,
    DateTime? updatedAt,
    bool? isDirty,
  }) => DailyStudyLogRow(
    dateKey: dateKey ?? this.dateKey,
    vocabCount: vocabCount ?? this.vocabCount,
    grammarCount: grammarCount ?? this.grammarCount,
    updatedAt: updatedAt ?? this.updatedAt,
    isDirty: isDirty ?? this.isDirty,
  );
  DailyStudyLogRow copyWithCompanion(DailyStudyLogsCompanion data) {
    return DailyStudyLogRow(
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      vocabCount: data.vocabCount.present
          ? data.vocabCount.value
          : this.vocabCount,
      grammarCount: data.grammarCount.present
          ? data.grammarCount.value
          : this.grammarCount,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isDirty: data.isDirty.present ? data.isDirty.value : this.isDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyStudyLogRow(')
          ..write('dateKey: $dateKey, ')
          ..write('vocabCount: $vocabCount, ')
          ..write('grammarCount: $grammarCount, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDirty: $isDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(dateKey, vocabCount, grammarCount, updatedAt, isDirty);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyStudyLogRow &&
          other.dateKey == this.dateKey &&
          other.vocabCount == this.vocabCount &&
          other.grammarCount == this.grammarCount &&
          other.updatedAt == this.updatedAt &&
          other.isDirty == this.isDirty);
}

class DailyStudyLogsCompanion extends UpdateCompanion<DailyStudyLogRow> {
  final Value<String> dateKey;
  final Value<int> vocabCount;
  final Value<int> grammarCount;
  final Value<DateTime> updatedAt;
  final Value<bool> isDirty;
  final Value<int> rowid;
  const DailyStudyLogsCompanion({
    this.dateKey = const Value.absent(),
    this.vocabCount = const Value.absent(),
    this.grammarCount = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isDirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyStudyLogsCompanion.insert({
    required String dateKey,
    this.vocabCount = const Value.absent(),
    this.grammarCount = const Value.absent(),
    required DateTime updatedAt,
    this.isDirty = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : dateKey = Value(dateKey),
       updatedAt = Value(updatedAt);
  static Insertable<DailyStudyLogRow> custom({
    Expression<String>? dateKey,
    Expression<int>? vocabCount,
    Expression<int>? grammarCount,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isDirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dateKey != null) 'date_key': dateKey,
      if (vocabCount != null) 'vocab_count': vocabCount,
      if (grammarCount != null) 'grammar_count': grammarCount,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isDirty != null) 'is_dirty': isDirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyStudyLogsCompanion copyWith({
    Value<String>? dateKey,
    Value<int>? vocabCount,
    Value<int>? grammarCount,
    Value<DateTime>? updatedAt,
    Value<bool>? isDirty,
    Value<int>? rowid,
  }) {
    return DailyStudyLogsCompanion(
      dateKey: dateKey ?? this.dateKey,
      vocabCount: vocabCount ?? this.vocabCount,
      grammarCount: grammarCount ?? this.grammarCount,
      updatedAt: updatedAt ?? this.updatedAt,
      isDirty: isDirty ?? this.isDirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (vocabCount.present) {
      map['vocab_count'] = Variable<int>(vocabCount.value);
    }
    if (grammarCount.present) {
      map['grammar_count'] = Variable<int>(grammarCount.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isDirty.present) {
      map['is_dirty'] = Variable<bool>(isDirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyStudyLogsCompanion(')
          ..write('dateKey: $dateKey, ')
          ..write('vocabCount: $vocabCount, ')
          ..write('grammarCount: $grammarCount, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDirty: $isDirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserBookmarksTable extends UserBookmarks
    with TableInfo<$UserBookmarksTable, UserBookmarkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserBookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookmarkIdMeta = const VerificationMeta(
    'bookmarkId',
  );
  @override
  late final GeneratedColumn<String> bookmarkId = GeneratedColumn<String>(
    'bookmark_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemTypeMeta = const VerificationMeta(
    'itemType',
  );
  @override
  late final GeneratedColumn<String> itemType = GeneratedColumn<String>(
    'item_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isBookmarkedMeta = const VerificationMeta(
    'isBookmarked',
  );
  @override
  late final GeneratedColumn<bool> isBookmarked = GeneratedColumn<bool>(
    'is_bookmarked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_bookmarked" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDirtyMeta = const VerificationMeta(
    'isDirty',
  );
  @override
  late final GeneratedColumn<bool> isDirty = GeneratedColumn<bool>(
    'is_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookmarkId,
    itemType,
    itemId,
    isBookmarked,
    updatedAt,
    isDirty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserBookmarkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bookmark_id')) {
      context.handle(
        _bookmarkIdMeta,
        bookmarkId.isAcceptableOrUnknown(data['bookmark_id']!, _bookmarkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookmarkIdMeta);
    }
    if (data.containsKey('item_type')) {
      context.handle(
        _itemTypeMeta,
        itemType.isAcceptableOrUnknown(data['item_type']!, _itemTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_itemTypeMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('is_bookmarked')) {
      context.handle(
        _isBookmarkedMeta,
        isBookmarked.isAcceptableOrUnknown(
          data['is_bookmarked']!,
          _isBookmarkedMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_dirty')) {
      context.handle(
        _isDirtyMeta,
        isDirty.isAcceptableOrUnknown(data['is_dirty']!, _isDirtyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookmarkId};
  @override
  UserBookmarkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserBookmarkRow(
      bookmarkId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookmark_id'],
      )!,
      itemType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_type'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      isBookmarked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_bookmarked'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      isDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_dirty'],
      )!,
    );
  }

  @override
  $UserBookmarksTable createAlias(String alias) {
    return $UserBookmarksTable(attachedDatabase, alias);
  }
}

class UserBookmarkRow extends DataClass implements Insertable<UserBookmarkRow> {
  /// `{itemType}_{itemId}` 형식의 결정적 기본 키 (Firestore 문서 ID와 1:1 일치).
  final String bookmarkId;

  /// 북마크 대상 종류 (`word` 또는 `sentence`).
  final String itemType;

  /// 대상 항목의 고유 식별자 (`wordId` 또는 `sentenceId`).
  final String itemId;

  /// 현재 북마크 활성화 여부 (`false`는 LWW 동기화용 해제 Tombstone).
  final bool isBookmarked;

  /// 클라우드 LWW 병합용 최종 수정 시각 (UTC).
  final DateTime updatedAt;

  /// 클라우드 미동기화 변경 여부.
  final bool isDirty;
  const UserBookmarkRow({
    required this.bookmarkId,
    required this.itemType,
    required this.itemId,
    required this.isBookmarked,
    required this.updatedAt,
    required this.isDirty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bookmark_id'] = Variable<String>(bookmarkId);
    map['item_type'] = Variable<String>(itemType);
    map['item_id'] = Variable<String>(itemId);
    map['is_bookmarked'] = Variable<bool>(isBookmarked);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_dirty'] = Variable<bool>(isDirty);
    return map;
  }

  UserBookmarksCompanion toCompanion(bool nullToAbsent) {
    return UserBookmarksCompanion(
      bookmarkId: Value(bookmarkId),
      itemType: Value(itemType),
      itemId: Value(itemId),
      isBookmarked: Value(isBookmarked),
      updatedAt: Value(updatedAt),
      isDirty: Value(isDirty),
    );
  }

  factory UserBookmarkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserBookmarkRow(
      bookmarkId: serializer.fromJson<String>(json['bookmarkId']),
      itemType: serializer.fromJson<String>(json['itemType']),
      itemId: serializer.fromJson<String>(json['itemId']),
      isBookmarked: serializer.fromJson<bool>(json['isBookmarked']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      isDirty: serializer.fromJson<bool>(json['isDirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookmarkId': serializer.toJson<String>(bookmarkId),
      'itemType': serializer.toJson<String>(itemType),
      'itemId': serializer.toJson<String>(itemId),
      'isBookmarked': serializer.toJson<bool>(isBookmarked),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'isDirty': serializer.toJson<bool>(isDirty),
    };
  }

  UserBookmarkRow copyWith({
    String? bookmarkId,
    String? itemType,
    String? itemId,
    bool? isBookmarked,
    DateTime? updatedAt,
    bool? isDirty,
  }) => UserBookmarkRow(
    bookmarkId: bookmarkId ?? this.bookmarkId,
    itemType: itemType ?? this.itemType,
    itemId: itemId ?? this.itemId,
    isBookmarked: isBookmarked ?? this.isBookmarked,
    updatedAt: updatedAt ?? this.updatedAt,
    isDirty: isDirty ?? this.isDirty,
  );
  UserBookmarkRow copyWithCompanion(UserBookmarksCompanion data) {
    return UserBookmarkRow(
      bookmarkId: data.bookmarkId.present
          ? data.bookmarkId.value
          : this.bookmarkId,
      itemType: data.itemType.present ? data.itemType.value : this.itemType,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      isBookmarked: data.isBookmarked.present
          ? data.isBookmarked.value
          : this.isBookmarked,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isDirty: data.isDirty.present ? data.isDirty.value : this.isDirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserBookmarkRow(')
          ..write('bookmarkId: $bookmarkId, ')
          ..write('itemType: $itemType, ')
          ..write('itemId: $itemId, ')
          ..write('isBookmarked: $isBookmarked, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDirty: $isDirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookmarkId,
    itemType,
    itemId,
    isBookmarked,
    updatedAt,
    isDirty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserBookmarkRow &&
          other.bookmarkId == this.bookmarkId &&
          other.itemType == this.itemType &&
          other.itemId == this.itemId &&
          other.isBookmarked == this.isBookmarked &&
          other.updatedAt == this.updatedAt &&
          other.isDirty == this.isDirty);
}

class UserBookmarksCompanion extends UpdateCompanion<UserBookmarkRow> {
  final Value<String> bookmarkId;
  final Value<String> itemType;
  final Value<String> itemId;
  final Value<bool> isBookmarked;
  final Value<DateTime> updatedAt;
  final Value<bool> isDirty;
  final Value<int> rowid;
  const UserBookmarksCompanion({
    this.bookmarkId = const Value.absent(),
    this.itemType = const Value.absent(),
    this.itemId = const Value.absent(),
    this.isBookmarked = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isDirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserBookmarksCompanion.insert({
    required String bookmarkId,
    required String itemType,
    required String itemId,
    this.isBookmarked = const Value.absent(),
    required DateTime updatedAt,
    this.isDirty = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookmarkId = Value(bookmarkId),
       itemType = Value(itemType),
       itemId = Value(itemId),
       updatedAt = Value(updatedAt);
  static Insertable<UserBookmarkRow> custom({
    Expression<String>? bookmarkId,
    Expression<String>? itemType,
    Expression<String>? itemId,
    Expression<bool>? isBookmarked,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isDirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookmarkId != null) 'bookmark_id': bookmarkId,
      if (itemType != null) 'item_type': itemType,
      if (itemId != null) 'item_id': itemId,
      if (isBookmarked != null) 'is_bookmarked': isBookmarked,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isDirty != null) 'is_dirty': isDirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserBookmarksCompanion copyWith({
    Value<String>? bookmarkId,
    Value<String>? itemType,
    Value<String>? itemId,
    Value<bool>? isBookmarked,
    Value<DateTime>? updatedAt,
    Value<bool>? isDirty,
    Value<int>? rowid,
  }) {
    return UserBookmarksCompanion(
      bookmarkId: bookmarkId ?? this.bookmarkId,
      itemType: itemType ?? this.itemType,
      itemId: itemId ?? this.itemId,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      updatedAt: updatedAt ?? this.updatedAt,
      isDirty: isDirty ?? this.isDirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookmarkId.present) {
      map['bookmark_id'] = Variable<String>(bookmarkId.value);
    }
    if (itemType.present) {
      map['item_type'] = Variable<String>(itemType.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (isBookmarked.present) {
      map['is_bookmarked'] = Variable<bool>(isBookmarked.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isDirty.present) {
      map['is_dirty'] = Variable<bool>(isDirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserBookmarksCompanion(')
          ..write('bookmarkId: $bookmarkId, ')
          ..write('itemType: $itemType, ')
          ..write('itemId: $itemId, ')
          ..write('isBookmarked: $isBookmarked, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDirty: $isDirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncCheckpointsTable extends SyncCheckpoints
    with TableInfo<$SyncCheckpointsTable, SyncCheckpointRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncCheckpointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [userId, lastSyncedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_checkpoints';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncCheckpointRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSyncedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  SyncCheckpointRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncCheckpointRow(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      )!,
    );
  }

  @override
  $SyncCheckpointsTable createAlias(String alias) {
    return $SyncCheckpointsTable(attachedDatabase, alias);
  }
}

class SyncCheckpointRow extends DataClass
    implements Insertable<SyncCheckpointRow> {
  /// Firebase Authentication 사용자 식별자 (`uid`).
  final String userId;

  /// 마지막으로 성공 완료된 동기화 시작 기준 시각 (UTC).
  final DateTime lastSyncedAt;
  const SyncCheckpointRow({required this.userId, required this.lastSyncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    return map;
  }

  SyncCheckpointsCompanion toCompanion(bool nullToAbsent) {
    return SyncCheckpointsCompanion(
      userId: Value(userId),
      lastSyncedAt: Value(lastSyncedAt),
    );
  }

  factory SyncCheckpointRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncCheckpointRow(
      userId: serializer.fromJson<String>(json['userId']),
      lastSyncedAt: serializer.fromJson<DateTime>(json['lastSyncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'lastSyncedAt': serializer.toJson<DateTime>(lastSyncedAt),
    };
  }

  SyncCheckpointRow copyWith({String? userId, DateTime? lastSyncedAt}) =>
      SyncCheckpointRow(
        userId: userId ?? this.userId,
        lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      );
  SyncCheckpointRow copyWithCompanion(SyncCheckpointsCompanion data) {
    return SyncCheckpointRow(
      userId: data.userId.present ? data.userId.value : this.userId,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncCheckpointRow(')
          ..write('userId: $userId, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, lastSyncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncCheckpointRow &&
          other.userId == this.userId &&
          other.lastSyncedAt == this.lastSyncedAt);
}

class SyncCheckpointsCompanion extends UpdateCompanion<SyncCheckpointRow> {
  final Value<String> userId;
  final Value<DateTime> lastSyncedAt;
  final Value<int> rowid;
  const SyncCheckpointsCompanion({
    this.userId = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncCheckpointsCompanion.insert({
    required String userId,
    required DateTime lastSyncedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       lastSyncedAt = Value(lastSyncedAt);
  static Insertable<SyncCheckpointRow> custom({
    Expression<String>? userId,
    Expression<DateTime>? lastSyncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncCheckpointsCompanion copyWith({
    Value<String>? userId,
    Value<DateTime>? lastSyncedAt,
    Value<int>? rowid,
  }) {
    return SyncCheckpointsCompanion(
      userId: userId ?? this.userId,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncCheckpointsCompanion(')
          ..write('userId: $userId, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ContentVersionsTable contentVersions = $ContentVersionsTable(
    this,
  );
  late final $WordsTable words = $WordsTable(this);
  late final $GrammarSentencesTable grammarSentences = $GrammarSentencesTable(
    this,
  );
  late final $SentenceWordLinksTable sentenceWordLinks =
      $SentenceWordLinksTable(this);
  late final $StudyProgressRecordsTable studyProgressRecords =
      $StudyProgressRecordsTable(this);
  late final $GrammarAttemptsTable grammarAttempts = $GrammarAttemptsTable(
    this,
  );
  late final $UserPreferencesRecordsTable userPreferencesRecords =
      $UserPreferencesRecordsTable(this);
  late final $DailyStudyLogsTable dailyStudyLogs = $DailyStudyLogsTable(this);
  late final $UserBookmarksTable userBookmarks = $UserBookmarksTable(this);
  late final $SyncCheckpointsTable syncCheckpoints = $SyncCheckpointsTable(
    this,
  );
  late final Index idxWordsLevel = Index(
    'idx_words_level',
    'CREATE INDEX idx_words_level ON words (level)',
  );
  late final Index idxWordsHeadword = Index(
    'idx_words_headword',
    'CREATE INDEX idx_words_headword ON words (headword)',
  );
  late final Index idxGrammarCategory = Index(
    'idx_grammar_category',
    'CREATE INDEX idx_grammar_category ON grammar_sentences (grammar_category)',
  );
  late final Index idxSentenceWordLinksWordId = Index(
    'idx_sentence_word_links_word_id',
    'CREATE INDEX idx_sentence_word_links_word_id ON sentence_word_links (word_id)',
  );
  late final Index idxStudyProgressDueAt = Index(
    'idx_study_progress_due_at',
    'CREATE INDEX idx_study_progress_due_at ON study_progress_records (due_at)',
  );
  late final Index idxStudyProgressIsDirty = Index(
    'idx_study_progress_is_dirty',
    'CREATE INDEX idx_study_progress_is_dirty ON study_progress_records (is_dirty)',
  );
  late final Index idxGrammarAttemptsIsDirty = Index(
    'idx_grammar_attempts_is_dirty',
    'CREATE INDEX idx_grammar_attempts_is_dirty ON grammar_attempts (is_dirty)',
  );
  late final Index idxDailyStudyLogsIsDirty = Index(
    'idx_daily_study_logs_is_dirty',
    'CREATE INDEX idx_daily_study_logs_is_dirty ON daily_study_logs (is_dirty)',
  );
  late final Index idxUserBookmarksTypeActive = Index(
    'idx_user_bookmarks_type_active',
    'CREATE INDEX idx_user_bookmarks_type_active ON user_bookmarks (item_type, is_bookmarked)',
  );
  late final Index idxUserBookmarksIsDirty = Index(
    'idx_user_bookmarks_is_dirty',
    'CREATE INDEX idx_user_bookmarks_is_dirty ON user_bookmarks (is_dirty)',
  );
  late final VocabDao vocabDao = VocabDao(this as AppDatabase);
  late final GrammarDao grammarDao = GrammarDao(this as AppDatabase);
  late final StudyProgressDao studyProgressDao = StudyProgressDao(
    this as AppDatabase,
  );
  late final ContentSyncDao contentSyncDao = ContentSyncDao(
    this as AppDatabase,
  );
  late final UserActivityDao userActivityDao = UserActivityDao(
    this as AppDatabase,
  );
  late final BookmarkDao bookmarkDao = BookmarkDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    contentVersions,
    words,
    grammarSentences,
    sentenceWordLinks,
    studyProgressRecords,
    grammarAttempts,
    userPreferencesRecords,
    dailyStudyLogs,
    userBookmarks,
    syncCheckpoints,
    idxWordsLevel,
    idxWordsHeadword,
    idxGrammarCategory,
    idxSentenceWordLinksWordId,
    idxStudyProgressDueAt,
    idxStudyProgressIsDirty,
    idxGrammarAttemptsIsDirty,
    idxDailyStudyLogsIsDirty,
    idxUserBookmarksTypeActive,
    idxUserBookmarksIsDirty,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'grammar_sentences',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sentence_word_links', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'words',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sentence_word_links', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ContentVersionsTableCreateCompanionBuilder =
    ContentVersionsCompanion Function({
      required String bundleId,
      required int versionCode,
      required String sha256Hash,
      required DateTime installedAt,
      Value<int> rowid,
    });
typedef $$ContentVersionsTableUpdateCompanionBuilder =
    ContentVersionsCompanion Function({
      Value<String> bundleId,
      Value<int> versionCode,
      Value<String> sha256Hash,
      Value<DateTime> installedAt,
      Value<int> rowid,
    });

class $$ContentVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $ContentVersionsTable> {
  $$ContentVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bundleId => $composableBuilder(
    column: $table.bundleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versionCode => $composableBuilder(
    column: $table.versionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256Hash => $composableBuilder(
    column: $table.sha256Hash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContentVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ContentVersionsTable> {
  $$ContentVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bundleId => $composableBuilder(
    column: $table.bundleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versionCode => $composableBuilder(
    column: $table.versionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256Hash => $composableBuilder(
    column: $table.sha256Hash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContentVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContentVersionsTable> {
  $$ContentVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bundleId =>
      $composableBuilder(column: $table.bundleId, builder: (column) => column);

  GeneratedColumn<int> get versionCode => $composableBuilder(
    column: $table.versionCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sha256Hash => $composableBuilder(
    column: $table.sha256Hash,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => column,
  );
}

class $$ContentVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContentVersionsTable,
          ContentVersion,
          $$ContentVersionsTableFilterComposer,
          $$ContentVersionsTableOrderingComposer,
          $$ContentVersionsTableAnnotationComposer,
          $$ContentVersionsTableCreateCompanionBuilder,
          $$ContentVersionsTableUpdateCompanionBuilder,
          (
            ContentVersion,
            BaseReferences<
              _$AppDatabase,
              $ContentVersionsTable,
              ContentVersion
            >,
          ),
          ContentVersion,
          PrefetchHooks Function()
        > {
  $$ContentVersionsTableTableManager(
    _$AppDatabase db,
    $ContentVersionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContentVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContentVersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContentVersionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bundleId = const Value.absent(),
                Value<int> versionCode = const Value.absent(),
                Value<String> sha256Hash = const Value.absent(),
                Value<DateTime> installedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContentVersionsCompanion(
                bundleId: bundleId,
                versionCode: versionCode,
                sha256Hash: sha256Hash,
                installedAt: installedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bundleId,
                required int versionCode,
                required String sha256Hash,
                required DateTime installedAt,
                Value<int> rowid = const Value.absent(),
              }) => ContentVersionsCompanion.insert(
                bundleId: bundleId,
                versionCode: versionCode,
                sha256Hash: sha256Hash,
                installedAt: installedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContentVersionsTable, ContentVersion>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ContentVersionsTable,
                    ContentVersion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContentVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContentVersionsTable,
      ContentVersion,
      $$ContentVersionsTableFilterComposer,
      $$ContentVersionsTableOrderingComposer,
      $$ContentVersionsTableAnnotationComposer,
      $$ContentVersionsTableCreateCompanionBuilder,
      $$ContentVersionsTableUpdateCompanionBuilder,
      (
        ContentVersion,
        BaseReferences<_$AppDatabase, $ContentVersionsTable, ContentVersion>,
      ),
      ContentVersion,
      PrefetchHooks Function()
    >;
typedef $$WordsTableCreateCompanionBuilder = WordsCompanion Function({
  required String id,
  required String headword,
  required String level,
  Value<String> variantsJson,
  Value<String> derivativesJson,
  Value<String?> phoneticIpa,
  Value<String> sensesJson,
  Value<String?> exampleSentenceId,
  Value<int> rowid,
});
typedef $$WordsTableUpdateCompanionBuilder = WordsCompanion Function({
  Value<String> id,
  Value<String> headword,
  Value<String> level,
  Value<String> variantsJson,
  Value<String> derivativesJson,
  Value<String?> phoneticIpa,
  Value<String> sensesJson,
  Value<String?> exampleSentenceId,
  Value<int> rowid,
});

final class $$WordsTableReferences
    extends BaseReferences<_$AppDatabase, $WordsTable, Word> {
  $$WordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SentenceWordLinksTable, List<SentenceWordLink>>
  _sentenceWordLinksRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sentenceWordLinks,
        aliasName: 'words__id__sentence_word_links__word_id',
      );

  $$SentenceWordLinksTableProcessedTableManager get sentenceWordLinksRefs {
    final manager = $$SentenceWordLinksTableTableManager(
      $_db,
      $_db.sentenceWordLinks,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sentenceWordLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $StudyProgressRecordsTable,
    List<StudyProgressRecord>
  >
  _studyProgressRecordsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.studyProgressRecords,
        aliasName: 'words__id__study_progress_records__word_id',
      );

  $$StudyProgressRecordsTableProcessedTableManager
  get studyProgressRecordsRefs {
    final manager = $$StudyProgressRecordsTableTableManager(
      $_db,
      $_db.studyProgressRecords,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _studyProgressRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WordsTableFilterComposer extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headword => $composableBuilder(
    column: $table.headword,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantsJson => $composableBuilder(
    column: $table.variantsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get derivativesJson => $composableBuilder(
    column: $table.derivativesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneticIpa => $composableBuilder(
    column: $table.phoneticIpa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sensesJson => $composableBuilder(
    column: $table.sensesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleSentenceId => $composableBuilder(
    column: $table.exampleSentenceId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sentenceWordLinksRefs(
    Expression<bool> Function($$SentenceWordLinksTableFilterComposer f) f,
  ) {
    final $$SentenceWordLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sentenceWordLinks,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SentenceWordLinksTableFilterComposer(
            $db: $db,
            $table: $db.sentenceWordLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> studyProgressRecordsRefs(
    Expression<bool> Function($$StudyProgressRecordsTableFilterComposer f) f,
  ) {
    final $$StudyProgressRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studyProgressRecords,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudyProgressRecordsTableFilterComposer(
            $db: $db,
            $table: $db.studyProgressRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WordsTableOrderingComposer
    extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headword => $composableBuilder(
    column: $table.headword,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantsJson => $composableBuilder(
    column: $table.variantsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get derivativesJson => $composableBuilder(
    column: $table.derivativesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneticIpa => $composableBuilder(
    column: $table.phoneticIpa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sensesJson => $composableBuilder(
    column: $table.sensesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleSentenceId => $composableBuilder(
    column: $table.exampleSentenceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get headword =>
      $composableBuilder(column: $table.headword, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get variantsJson => $composableBuilder(
    column: $table.variantsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get derivativesJson => $composableBuilder(
    column: $table.derivativesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phoneticIpa => $composableBuilder(
    column: $table.phoneticIpa,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sensesJson => $composableBuilder(
    column: $table.sensesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exampleSentenceId => $composableBuilder(
    column: $table.exampleSentenceId,
    builder: (column) => column,
  );

  Expression<T> sentenceWordLinksRefs<T extends Object>(
    Expression<T> Function($$SentenceWordLinksTableAnnotationComposer a) f,
  ) {
    final $$SentenceWordLinksTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.sentenceWordLinks,
          getReferencedColumn: (t) => t.wordId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SentenceWordLinksTableAnnotationComposer(
                $db: $db,
                $table: $db.sentenceWordLinks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> studyProgressRecordsRefs<T extends Object>(
    Expression<T> Function($$StudyProgressRecordsTableAnnotationComposer a) f,
  ) {
    final $$StudyProgressRecordsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.studyProgressRecords,
          getReferencedColumn: (t) => t.wordId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StudyProgressRecordsTableAnnotationComposer(
                $db: $db,
                $table: $db.studyProgressRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$WordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordsTable,
          Word,
          $$WordsTableFilterComposer,
          $$WordsTableOrderingComposer,
          $$WordsTableAnnotationComposer,
          $$WordsTableCreateCompanionBuilder,
          $$WordsTableUpdateCompanionBuilder,
          (Word, $$WordsTableReferences),
          Word,
          PrefetchHooks Function({
            bool sentenceWordLinksRefs,
            bool studyProgressRecordsRefs,
          })
        > {
  $$WordsTableTableManager(_$AppDatabase db, $WordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> headword = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> variantsJson = const Value.absent(),
                Value<String> derivativesJson = const Value.absent(),
                Value<String?> phoneticIpa = const Value.absent(),
                Value<String> sensesJson = const Value.absent(),
                Value<String?> exampleSentenceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordsCompanion(
                id: id,
                headword: headword,
                level: level,
                variantsJson: variantsJson,
                derivativesJson: derivativesJson,
                phoneticIpa: phoneticIpa,
                sensesJson: sensesJson,
                exampleSentenceId: exampleSentenceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String headword,
                required String level,
                Value<String> variantsJson = const Value.absent(),
                Value<String> derivativesJson = const Value.absent(),
                Value<String?> phoneticIpa = const Value.absent(),
                Value<String> sensesJson = const Value.absent(),
                Value<String?> exampleSentenceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordsCompanion.insert(
                id: id,
                headword: headword,
                level: level,
                variantsJson: variantsJson,
                derivativesJson: derivativesJson,
                phoneticIpa: phoneticIpa,
                sensesJson: sensesJson,
                exampleSentenceId: exampleSentenceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordsTable, Word>(table),
                  $$WordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sentenceWordLinksRefs = false,
                studyProgressRecordsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sentenceWordLinksRefs) db.sentenceWordLinks,
                    if (studyProgressRecordsRefs) db.studyProgressRecords,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sentenceWordLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          Word,
                          $WordsTable,
                          SentenceWordLink,
                          $SentenceWordLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordsTableReferences
                              ._sentenceWordLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordsTableReferences(
                                db,
                                table,
                                p0,
                              ).sentenceWordLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'word_id',
                          typedResults: items,
                        ),
                      if (studyProgressRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          Word,
                          $WordsTable,
                          StudyProgressRecord,
                          $StudyProgressRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordsTableReferences
                              ._studyProgressRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordsTableReferences(
                                db,
                                table,
                                p0,
                              ).studyProgressRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'word_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordsTable,
      Word,
      $$WordsTableFilterComposer,
      $$WordsTableOrderingComposer,
      $$WordsTableAnnotationComposer,
      $$WordsTableCreateCompanionBuilder,
      $$WordsTableUpdateCompanionBuilder,
      (Word, $$WordsTableReferences),
      Word,
      PrefetchHooks Function({
        bool sentenceWordLinksRefs,
        bool studyProgressRecordsRefs,
      })
    >;
typedef $$GrammarSentencesTableCreateCompanionBuilder =
    GrammarSentencesCompanion Function({
      required String id,
      required String englishText,
      required String koreanTranslation,
      required String grammarCategory,
      required int curriculumFormId,
      required String curriculumFormName,
      required String recommendedSchoolLevel,
      Value<String> chunksJson,
      Value<String> scrambleTokensJson,
      Value<int> rowid,
    });
typedef $$GrammarSentencesTableUpdateCompanionBuilder =
    GrammarSentencesCompanion Function({
      Value<String> id,
      Value<String> englishText,
      Value<String> koreanTranslation,
      Value<String> grammarCategory,
      Value<int> curriculumFormId,
      Value<String> curriculumFormName,
      Value<String> recommendedSchoolLevel,
      Value<String> chunksJson,
      Value<String> scrambleTokensJson,
      Value<int> rowid,
    });

final class $$GrammarSentencesTableReferences
    extends
        BaseReferences<_$AppDatabase, $GrammarSentencesTable, GrammarSentence> {
  $$GrammarSentencesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$SentenceWordLinksTable, List<SentenceWordLink>>
  _sentenceWordLinksRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sentenceWordLinks,
        aliasName: 'grammar_sentences__id__sentence_word_links__sentence_id',
      );

  $$SentenceWordLinksTableProcessedTableManager get sentenceWordLinksRefs {
    final manager = $$SentenceWordLinksTableTableManager(
      $_db,
      $_db.sentenceWordLinks,
    ).filter((f) => f.sentenceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sentenceWordLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GrammarAttemptsTable, List<GrammarAttempt>>
  _grammarAttemptsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.grammarAttempts,
    aliasName: 'grammar_sentences__id__grammar_attempts__sentence_id',
  );

  $$GrammarAttemptsTableProcessedTableManager get grammarAttemptsRefs {
    final manager = $$GrammarAttemptsTableTableManager(
      $_db,
      $_db.grammarAttempts,
    ).filter((f) => f.sentenceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _grammarAttemptsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GrammarSentencesTableFilterComposer
    extends Composer<_$AppDatabase, $GrammarSentencesTable> {
  $$GrammarSentencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get englishText => $composableBuilder(
    column: $table.englishText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get koreanTranslation => $composableBuilder(
    column: $table.koreanTranslation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grammarCategory => $composableBuilder(
    column: $table.grammarCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get curriculumFormId => $composableBuilder(
    column: $table.curriculumFormId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get curriculumFormName => $composableBuilder(
    column: $table.curriculumFormName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recommendedSchoolLevel => $composableBuilder(
    column: $table.recommendedSchoolLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chunksJson => $composableBuilder(
    column: $table.chunksJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scrambleTokensJson => $composableBuilder(
    column: $table.scrambleTokensJson,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sentenceWordLinksRefs(
    Expression<bool> Function($$SentenceWordLinksTableFilterComposer f) f,
  ) {
    final $$SentenceWordLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sentenceWordLinks,
      getReferencedColumn: (t) => t.sentenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SentenceWordLinksTableFilterComposer(
            $db: $db,
            $table: $db.sentenceWordLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> grammarAttemptsRefs(
    Expression<bool> Function($$GrammarAttemptsTableFilterComposer f) f,
  ) {
    final $$GrammarAttemptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grammarAttempts,
      getReferencedColumn: (t) => t.sentenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrammarAttemptsTableFilterComposer(
            $db: $db,
            $table: $db.grammarAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GrammarSentencesTableOrderingComposer
    extends Composer<_$AppDatabase, $GrammarSentencesTable> {
  $$GrammarSentencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get englishText => $composableBuilder(
    column: $table.englishText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get koreanTranslation => $composableBuilder(
    column: $table.koreanTranslation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grammarCategory => $composableBuilder(
    column: $table.grammarCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get curriculumFormId => $composableBuilder(
    column: $table.curriculumFormId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get curriculumFormName => $composableBuilder(
    column: $table.curriculumFormName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recommendedSchoolLevel => $composableBuilder(
    column: $table.recommendedSchoolLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chunksJson => $composableBuilder(
    column: $table.chunksJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scrambleTokensJson => $composableBuilder(
    column: $table.scrambleTokensJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GrammarSentencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GrammarSentencesTable> {
  $$GrammarSentencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get englishText => $composableBuilder(
    column: $table.englishText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get koreanTranslation => $composableBuilder(
    column: $table.koreanTranslation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get grammarCategory => $composableBuilder(
    column: $table.grammarCategory,
    builder: (column) => column,
  );

  GeneratedColumn<int> get curriculumFormId => $composableBuilder(
    column: $table.curriculumFormId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get curriculumFormName => $composableBuilder(
    column: $table.curriculumFormName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recommendedSchoolLevel => $composableBuilder(
    column: $table.recommendedSchoolLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chunksJson => $composableBuilder(
    column: $table.chunksJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scrambleTokensJson => $composableBuilder(
    column: $table.scrambleTokensJson,
    builder: (column) => column,
  );

  Expression<T> sentenceWordLinksRefs<T extends Object>(
    Expression<T> Function($$SentenceWordLinksTableAnnotationComposer a) f,
  ) {
    final $$SentenceWordLinksTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.sentenceWordLinks,
          getReferencedColumn: (t) => t.sentenceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SentenceWordLinksTableAnnotationComposer(
                $db: $db,
                $table: $db.sentenceWordLinks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> grammarAttemptsRefs<T extends Object>(
    Expression<T> Function($$GrammarAttemptsTableAnnotationComposer a) f,
  ) {
    final $$GrammarAttemptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grammarAttempts,
      getReferencedColumn: (t) => t.sentenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrammarAttemptsTableAnnotationComposer(
            $db: $db,
            $table: $db.grammarAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GrammarSentencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GrammarSentencesTable,
          GrammarSentence,
          $$GrammarSentencesTableFilterComposer,
          $$GrammarSentencesTableOrderingComposer,
          $$GrammarSentencesTableAnnotationComposer,
          $$GrammarSentencesTableCreateCompanionBuilder,
          $$GrammarSentencesTableUpdateCompanionBuilder,
          (GrammarSentence, $$GrammarSentencesTableReferences),
          GrammarSentence,
          PrefetchHooks Function({
            bool sentenceWordLinksRefs,
            bool grammarAttemptsRefs,
          })
        > {
  $$GrammarSentencesTableTableManager(
    _$AppDatabase db,
    $GrammarSentencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GrammarSentencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GrammarSentencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GrammarSentencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> englishText = const Value.absent(),
                Value<String> koreanTranslation = const Value.absent(),
                Value<String> grammarCategory = const Value.absent(),
                Value<int> curriculumFormId = const Value.absent(),
                Value<String> curriculumFormName = const Value.absent(),
                Value<String> recommendedSchoolLevel = const Value.absent(),
                Value<String> chunksJson = const Value.absent(),
                Value<String> scrambleTokensJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GrammarSentencesCompanion(
                id: id,
                englishText: englishText,
                koreanTranslation: koreanTranslation,
                grammarCategory: grammarCategory,
                curriculumFormId: curriculumFormId,
                curriculumFormName: curriculumFormName,
                recommendedSchoolLevel: recommendedSchoolLevel,
                chunksJson: chunksJson,
                scrambleTokensJson: scrambleTokensJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String englishText,
                required String koreanTranslation,
                required String grammarCategory,
                required int curriculumFormId,
                required String curriculumFormName,
                required String recommendedSchoolLevel,
                Value<String> chunksJson = const Value.absent(),
                Value<String> scrambleTokensJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GrammarSentencesCompanion.insert(
                id: id,
                englishText: englishText,
                koreanTranslation: koreanTranslation,
                grammarCategory: grammarCategory,
                curriculumFormId: curriculumFormId,
                curriculumFormName: curriculumFormName,
                recommendedSchoolLevel: recommendedSchoolLevel,
                chunksJson: chunksJson,
                scrambleTokensJson: scrambleTokensJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GrammarSentencesTable, GrammarSentence>(table),
                  $$GrammarSentencesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({sentenceWordLinksRefs = false, grammarAttemptsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sentenceWordLinksRefs) db.sentenceWordLinks,
                    if (grammarAttemptsRefs) db.grammarAttempts,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sentenceWordLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          GrammarSentence,
                          $GrammarSentencesTable,
                          SentenceWordLink,
                          $SentenceWordLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$GrammarSentencesTableReferences
                              ._sentenceWordLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GrammarSentencesTableReferences(
                                db,
                                table,
                                p0,
                              ).sentenceWordLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'sentence_id',
                          typedResults: items,
                        ),
                      if (grammarAttemptsRefs)
                        await $_getPrefetchedDataByColumns<
                          GrammarSentence,
                          $GrammarSentencesTable,
                          GrammarAttempt,
                          $GrammarAttemptsTable
                        >(
                          currentTable: table,
                          referencedTable: $$GrammarSentencesTableReferences
                              ._grammarAttemptsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GrammarSentencesTableReferences(
                                db,
                                table,
                                p0,
                              ).grammarAttemptsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'sentence_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$GrammarSentencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GrammarSentencesTable,
      GrammarSentence,
      $$GrammarSentencesTableFilterComposer,
      $$GrammarSentencesTableOrderingComposer,
      $$GrammarSentencesTableAnnotationComposer,
      $$GrammarSentencesTableCreateCompanionBuilder,
      $$GrammarSentencesTableUpdateCompanionBuilder,
      (GrammarSentence, $$GrammarSentencesTableReferences),
      GrammarSentence,
      PrefetchHooks Function({
        bool sentenceWordLinksRefs,
        bool grammarAttemptsRefs,
      })
    >;
typedef $$SentenceWordLinksTableCreateCompanionBuilder =
    SentenceWordLinksCompanion Function({
      required String sentenceId,
      required String wordId,
      Value<int> rowid,
    });
typedef $$SentenceWordLinksTableUpdateCompanionBuilder =
    SentenceWordLinksCompanion Function({
      Value<String> sentenceId,
      Value<String> wordId,
      Value<int> rowid,
    });

final class $$SentenceWordLinksTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SentenceWordLinksTable,
          SentenceWordLink
        > {
  $$SentenceWordLinksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GrammarSentencesTable _sentenceIdTable(_$AppDatabase db) => db
      .grammarSentences
      .createAlias('sentence_word_links__sentence_id__grammar_sentences__id');

  $$GrammarSentencesTableProcessedTableManager get sentenceId {
    final $_column = $_itemColumn<String>('sentence_id')!;

    final manager = $$GrammarSentencesTableTableManager(
      $_db,
      $_db.grammarSentences,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sentenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('sentence_word_links__word_id__words__id');

  $$WordsTableProcessedTableManager get wordId {
    final $_column = $_itemColumn<String>('word_id')!;

    final manager = $$WordsTableTableManager(
      $_db,
      $_db.words,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SentenceWordLinksTableFilterComposer
    extends Composer<_$AppDatabase, $SentenceWordLinksTable> {
  $$SentenceWordLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$GrammarSentencesTableFilterComposer get sentenceId {
    final $$GrammarSentencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sentenceId,
      referencedTable: $db.grammarSentences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrammarSentencesTableFilterComposer(
            $db: $db,
            $table: $db.grammarSentences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WordsTableFilterComposer get wordId {
    final $$WordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableFilterComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SentenceWordLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $SentenceWordLinksTable> {
  $$SentenceWordLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$GrammarSentencesTableOrderingComposer get sentenceId {
    final $$GrammarSentencesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sentenceId,
      referencedTable: $db.grammarSentences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrammarSentencesTableOrderingComposer(
            $db: $db,
            $table: $db.grammarSentences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WordsTableOrderingComposer get wordId {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableOrderingComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SentenceWordLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $SentenceWordLinksTable> {
  $$SentenceWordLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$GrammarSentencesTableAnnotationComposer get sentenceId {
    final $$GrammarSentencesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sentenceId,
      referencedTable: $db.grammarSentences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrammarSentencesTableAnnotationComposer(
            $db: $db,
            $table: $db.grammarSentences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WordsTableAnnotationComposer get wordId {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableAnnotationComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SentenceWordLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SentenceWordLinksTable,
          SentenceWordLink,
          $$SentenceWordLinksTableFilterComposer,
          $$SentenceWordLinksTableOrderingComposer,
          $$SentenceWordLinksTableAnnotationComposer,
          $$SentenceWordLinksTableCreateCompanionBuilder,
          $$SentenceWordLinksTableUpdateCompanionBuilder,
          (SentenceWordLink, $$SentenceWordLinksTableReferences),
          SentenceWordLink,
          PrefetchHooks Function({bool sentenceId, bool wordId})
        > {
  $$SentenceWordLinksTableTableManager(
    _$AppDatabase db,
    $SentenceWordLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SentenceWordLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SentenceWordLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SentenceWordLinksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> sentenceId = const Value.absent(),
                Value<String> wordId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SentenceWordLinksCompanion(
                sentenceId: sentenceId,
                wordId: wordId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sentenceId,
                required String wordId,
                Value<int> rowid = const Value.absent(),
              }) => SentenceWordLinksCompanion.insert(
                sentenceId: sentenceId,
                wordId: wordId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SentenceWordLinksTable, SentenceWordLink>(table),
                  $$SentenceWordLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sentenceId = false, wordId = false}) {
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
                    if (sentenceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sentenceId,
                        referencedTable: $$SentenceWordLinksTableReferences
                            ._sentenceIdTable(db),
                        referencedColumn: $$SentenceWordLinksTableReferences
                            ._sentenceIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (wordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wordId,
                        referencedTable: $$SentenceWordLinksTableReferences
                            ._wordIdTable(db),
                        referencedColumn: $$SentenceWordLinksTableReferences
                            ._wordIdTable(db)
                            .id,
                      ) as T;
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

typedef $$SentenceWordLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SentenceWordLinksTable,
      SentenceWordLink,
      $$SentenceWordLinksTableFilterComposer,
      $$SentenceWordLinksTableOrderingComposer,
      $$SentenceWordLinksTableAnnotationComposer,
      $$SentenceWordLinksTableCreateCompanionBuilder,
      $$SentenceWordLinksTableUpdateCompanionBuilder,
      (SentenceWordLink, $$SentenceWordLinksTableReferences),
      SentenceWordLink,
      PrefetchHooks Function({bool sentenceId, bool wordId})
    >;
typedef $$StudyProgressRecordsTableCreateCompanionBuilder =
    StudyProgressRecordsCompanion Function({
      required String wordId,
      required double stability,
      required double difficulty,
      required int elapsedDays,
      required int scheduledDays,
      required int repetitions,
      required int lapses,
      required String state,
      required DateTime dueAt,
      Value<DateTime?> lastReviewedAt,
      required DateTime updatedAt,
      Value<bool> isDirty,
      Value<bool> isExcluded,
      Value<int> rowid,
    });
typedef $$StudyProgressRecordsTableUpdateCompanionBuilder =
    StudyProgressRecordsCompanion Function({
      Value<String> wordId,
      Value<double> stability,
      Value<double> difficulty,
      Value<int> elapsedDays,
      Value<int> scheduledDays,
      Value<int> repetitions,
      Value<int> lapses,
      Value<String> state,
      Value<DateTime> dueAt,
      Value<DateTime?> lastReviewedAt,
      Value<DateTime> updatedAt,
      Value<bool> isDirty,
      Value<bool> isExcluded,
      Value<int> rowid,
    });

final class $$StudyProgressRecordsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $StudyProgressRecordsTable,
          StudyProgressRecord
        > {
  $$StudyProgressRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('study_progress_records__word_id__words__id');

  $$WordsTableProcessedTableManager get wordId {
    final $_column = $_itemColumn<String>('word_id')!;

    final manager = $$WordsTableTableManager(
      $_db,
      $_db.words,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StudyProgressRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $StudyProgressRecordsTable> {
  $$StudyProgressRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedDays => $composableBuilder(
    column: $table.elapsedDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDirty => $composableBuilder(
    column: $table.isDirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isExcluded => $composableBuilder(
    column: $table.isExcluded,
    builder: (column) => ColumnFilters(column),
  );

  $$WordsTableFilterComposer get wordId {
    final $$WordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableFilterComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudyProgressRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudyProgressRecordsTable> {
  $$StudyProgressRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedDays => $composableBuilder(
    column: $table.elapsedDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDirty => $composableBuilder(
    column: $table.isDirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isExcluded => $composableBuilder(
    column: $table.isExcluded,
    builder: (column) => ColumnOrderings(column),
  );

  $$WordsTableOrderingComposer get wordId {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableOrderingComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudyProgressRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudyProgressRecordsTable> {
  $$StudyProgressRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get stability =>
      $composableBuilder(column: $table.stability, builder: (column) => column);

  GeneratedColumn<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get elapsedDays => $composableBuilder(
    column: $table.elapsedDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isDirty =>
      $composableBuilder(column: $table.isDirty, builder: (column) => column);

  GeneratedColumn<bool> get isExcluded => $composableBuilder(
    column: $table.isExcluded,
    builder: (column) => column,
  );

  $$WordsTableAnnotationComposer get wordId {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableAnnotationComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudyProgressRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudyProgressRecordsTable,
          StudyProgressRecord,
          $$StudyProgressRecordsTableFilterComposer,
          $$StudyProgressRecordsTableOrderingComposer,
          $$StudyProgressRecordsTableAnnotationComposer,
          $$StudyProgressRecordsTableCreateCompanionBuilder,
          $$StudyProgressRecordsTableUpdateCompanionBuilder,
          (StudyProgressRecord, $$StudyProgressRecordsTableReferences),
          StudyProgressRecord,
          PrefetchHooks Function({bool wordId})
        > {
  $$StudyProgressRecordsTableTableManager(
    _$AppDatabase db,
    $StudyProgressRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudyProgressRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudyProgressRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$StudyProgressRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> wordId = const Value.absent(),
                Value<double> stability = const Value.absent(),
                Value<double> difficulty = const Value.absent(),
                Value<int> elapsedDays = const Value.absent(),
                Value<int> scheduledDays = const Value.absent(),
                Value<int> repetitions = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<DateTime> dueAt = const Value.absent(),
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> isDirty = const Value.absent(),
                Value<bool> isExcluded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudyProgressRecordsCompanion(
                wordId: wordId,
                stability: stability,
                difficulty: difficulty,
                elapsedDays: elapsedDays,
                scheduledDays: scheduledDays,
                repetitions: repetitions,
                lapses: lapses,
                state: state,
                dueAt: dueAt,
                lastReviewedAt: lastReviewedAt,
                updatedAt: updatedAt,
                isDirty: isDirty,
                isExcluded: isExcluded,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String wordId,
                required double stability,
                required double difficulty,
                required int elapsedDays,
                required int scheduledDays,
                required int repetitions,
                required int lapses,
                required String state,
                required DateTime dueAt,
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                required DateTime updatedAt,
                Value<bool> isDirty = const Value.absent(),
                Value<bool> isExcluded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudyProgressRecordsCompanion.insert(
                wordId: wordId,
                stability: stability,
                difficulty: difficulty,
                elapsedDays: elapsedDays,
                scheduledDays: scheduledDays,
                repetitions: repetitions,
                lapses: lapses,
                state: state,
                dueAt: dueAt,
                lastReviewedAt: lastReviewedAt,
                updatedAt: updatedAt,
                isDirty: isDirty,
                isExcluded: isExcluded,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudyProgressRecordsTable, StudyProgressRecord>(
                    table,
                  ),
                  $$StudyProgressRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordId = false}) {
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
                    if (wordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wordId,
                        referencedTable: $$StudyProgressRecordsTableReferences
                            ._wordIdTable(db),
                        referencedColumn: $$StudyProgressRecordsTableReferences
                            ._wordIdTable(db)
                            .id,
                      ) as T;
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

typedef $$StudyProgressRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudyProgressRecordsTable,
      StudyProgressRecord,
      $$StudyProgressRecordsTableFilterComposer,
      $$StudyProgressRecordsTableOrderingComposer,
      $$StudyProgressRecordsTableAnnotationComposer,
      $$StudyProgressRecordsTableCreateCompanionBuilder,
      $$StudyProgressRecordsTableUpdateCompanionBuilder,
      (StudyProgressRecord, $$StudyProgressRecordsTableReferences),
      StudyProgressRecord,
      PrefetchHooks Function({bool wordId})
    >;
typedef $$GrammarAttemptsTableCreateCompanionBuilder =
    GrammarAttemptsCompanion Function({
      required String sentenceId,
      required bool isCorrect,
      Value<int> wrongCount,
      required DateTime lastAttemptedAt,
      required DateTime updatedAt,
      Value<bool> isDirty,
      Value<int> rowid,
    });
typedef $$GrammarAttemptsTableUpdateCompanionBuilder =
    GrammarAttemptsCompanion Function({
      Value<String> sentenceId,
      Value<bool> isCorrect,
      Value<int> wrongCount,
      Value<DateTime> lastAttemptedAt,
      Value<DateTime> updatedAt,
      Value<bool> isDirty,
      Value<int> rowid,
    });

final class $$GrammarAttemptsTableReferences
    extends
        BaseReferences<_$AppDatabase, $GrammarAttemptsTable, GrammarAttempt> {
  $$GrammarAttemptsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GrammarSentencesTable _sentenceIdTable(_$AppDatabase db) => db
      .grammarSentences
      .createAlias('grammar_attempts__sentence_id__grammar_sentences__id');

  $$GrammarSentencesTableProcessedTableManager get sentenceId {
    final $_column = $_itemColumn<String>('sentence_id')!;

    final manager = $$GrammarSentencesTableTableManager(
      $_db,
      $_db.grammarSentences,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sentenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GrammarAttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $GrammarAttemptsTable> {
  $$GrammarAttemptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAttemptedAt => $composableBuilder(
    column: $table.lastAttemptedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDirty => $composableBuilder(
    column: $table.isDirty,
    builder: (column) => ColumnFilters(column),
  );

  $$GrammarSentencesTableFilterComposer get sentenceId {
    final $$GrammarSentencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sentenceId,
      referencedTable: $db.grammarSentences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrammarSentencesTableFilterComposer(
            $db: $db,
            $table: $db.grammarSentences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrammarAttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $GrammarAttemptsTable> {
  $$GrammarAttemptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAttemptedAt => $composableBuilder(
    column: $table.lastAttemptedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDirty => $composableBuilder(
    column: $table.isDirty,
    builder: (column) => ColumnOrderings(column),
  );

  $$GrammarSentencesTableOrderingComposer get sentenceId {
    final $$GrammarSentencesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sentenceId,
      referencedTable: $db.grammarSentences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrammarSentencesTableOrderingComposer(
            $db: $db,
            $table: $db.grammarSentences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrammarAttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GrammarAttemptsTable> {
  $$GrammarAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  GeneratedColumn<int> get wrongCount => $composableBuilder(
    column: $table.wrongCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAttemptedAt => $composableBuilder(
    column: $table.lastAttemptedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isDirty =>
      $composableBuilder(column: $table.isDirty, builder: (column) => column);

  $$GrammarSentencesTableAnnotationComposer get sentenceId {
    final $$GrammarSentencesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sentenceId,
      referencedTable: $db.grammarSentences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrammarSentencesTableAnnotationComposer(
            $db: $db,
            $table: $db.grammarSentences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrammarAttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GrammarAttemptsTable,
          GrammarAttempt,
          $$GrammarAttemptsTableFilterComposer,
          $$GrammarAttemptsTableOrderingComposer,
          $$GrammarAttemptsTableAnnotationComposer,
          $$GrammarAttemptsTableCreateCompanionBuilder,
          $$GrammarAttemptsTableUpdateCompanionBuilder,
          (GrammarAttempt, $$GrammarAttemptsTableReferences),
          GrammarAttempt,
          PrefetchHooks Function({bool sentenceId})
        > {
  $$GrammarAttemptsTableTableManager(
    _$AppDatabase db,
    $GrammarAttemptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GrammarAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GrammarAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GrammarAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sentenceId = const Value.absent(),
                Value<bool> isCorrect = const Value.absent(),
                Value<int> wrongCount = const Value.absent(),
                Value<DateTime> lastAttemptedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> isDirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GrammarAttemptsCompanion(
                sentenceId: sentenceId,
                isCorrect: isCorrect,
                wrongCount: wrongCount,
                lastAttemptedAt: lastAttemptedAt,
                updatedAt: updatedAt,
                isDirty: isDirty,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sentenceId,
                required bool isCorrect,
                Value<int> wrongCount = const Value.absent(),
                required DateTime lastAttemptedAt,
                required DateTime updatedAt,
                Value<bool> isDirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GrammarAttemptsCompanion.insert(
                sentenceId: sentenceId,
                isCorrect: isCorrect,
                wrongCount: wrongCount,
                lastAttemptedAt: lastAttemptedAt,
                updatedAt: updatedAt,
                isDirty: isDirty,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GrammarAttemptsTable, GrammarAttempt>(table),
                  $$GrammarAttemptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sentenceId = false}) {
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
                    if (sentenceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sentenceId,
                        referencedTable: $$GrammarAttemptsTableReferences
                            ._sentenceIdTable(db),
                        referencedColumn: $$GrammarAttemptsTableReferences
                            ._sentenceIdTable(db)
                            .id,
                      ) as T;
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

typedef $$GrammarAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GrammarAttemptsTable,
      GrammarAttempt,
      $$GrammarAttemptsTableFilterComposer,
      $$GrammarAttemptsTableOrderingComposer,
      $$GrammarAttemptsTableAnnotationComposer,
      $$GrammarAttemptsTableCreateCompanionBuilder,
      $$GrammarAttemptsTableUpdateCompanionBuilder,
      (GrammarAttempt, $$GrammarAttemptsTableReferences),
      GrammarAttempt,
      PrefetchHooks Function({bool sentenceId})
    >;
typedef $$UserPreferencesRecordsTableCreateCompanionBuilder =
    UserPreferencesRecordsCompanion Function({
      required String id,
      required String selectedWordLevelsJson,
      Value<bool> hideMasteredWords,
      required String selectedGrammarCategoriesJson,
      required DateTime updatedAt,
      Value<bool> isDirty,
      Value<int> rowid,
    });
typedef $$UserPreferencesRecordsTableUpdateCompanionBuilder =
    UserPreferencesRecordsCompanion Function({
      Value<String> id,
      Value<String> selectedWordLevelsJson,
      Value<bool> hideMasteredWords,
      Value<String> selectedGrammarCategoriesJson,
      Value<DateTime> updatedAt,
      Value<bool> isDirty,
      Value<int> rowid,
    });

class $$UserPreferencesRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $UserPreferencesRecordsTable> {
  $$UserPreferencesRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedWordLevelsJson => $composableBuilder(
    column: $table.selectedWordLevelsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hideMasteredWords => $composableBuilder(
    column: $table.hideMasteredWords,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedGrammarCategoriesJson => $composableBuilder(
    column: $table.selectedGrammarCategoriesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDirty => $composableBuilder(
    column: $table.isDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserPreferencesRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserPreferencesRecordsTable> {
  $$UserPreferencesRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedWordLevelsJson => $composableBuilder(
    column: $table.selectedWordLevelsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hideMasteredWords => $composableBuilder(
    column: $table.hideMasteredWords,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedGrammarCategoriesJson =>
      $composableBuilder(
        column: $table.selectedGrammarCategoriesJson,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDirty => $composableBuilder(
    column: $table.isDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserPreferencesRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserPreferencesRecordsTable> {
  $$UserPreferencesRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get selectedWordLevelsJson => $composableBuilder(
    column: $table.selectedWordLevelsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hideMasteredWords => $composableBuilder(
    column: $table.hideMasteredWords,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selectedGrammarCategoriesJson =>
      $composableBuilder(
        column: $table.selectedGrammarCategoriesJson,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isDirty =>
      $composableBuilder(column: $table.isDirty, builder: (column) => column);
}

class $$UserPreferencesRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserPreferencesRecordsTable,
          UserPreferencesRecord,
          $$UserPreferencesRecordsTableFilterComposer,
          $$UserPreferencesRecordsTableOrderingComposer,
          $$UserPreferencesRecordsTableAnnotationComposer,
          $$UserPreferencesRecordsTableCreateCompanionBuilder,
          $$UserPreferencesRecordsTableUpdateCompanionBuilder,
          (
            UserPreferencesRecord,
            BaseReferences<
              _$AppDatabase,
              $UserPreferencesRecordsTable,
              UserPreferencesRecord
            >,
          ),
          UserPreferencesRecord,
          PrefetchHooks Function()
        > {
  $$UserPreferencesRecordsTableTableManager(
    _$AppDatabase db,
    $UserPreferencesRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserPreferencesRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$UserPreferencesRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$UserPreferencesRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> selectedWordLevelsJson = const Value.absent(),
                Value<bool> hideMasteredWords = const Value.absent(),
                Value<String> selectedGrammarCategoriesJson =
                    const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> isDirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserPreferencesRecordsCompanion(
                id: id,
                selectedWordLevelsJson: selectedWordLevelsJson,
                hideMasteredWords: hideMasteredWords,
                selectedGrammarCategoriesJson: selectedGrammarCategoriesJson,
                updatedAt: updatedAt,
                isDirty: isDirty,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String selectedWordLevelsJson,
                Value<bool> hideMasteredWords = const Value.absent(),
                required String selectedGrammarCategoriesJson,
                required DateTime updatedAt,
                Value<bool> isDirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserPreferencesRecordsCompanion.insert(
                id: id,
                selectedWordLevelsJson: selectedWordLevelsJson,
                hideMasteredWords: hideMasteredWords,
                selectedGrammarCategoriesJson: selectedGrammarCategoriesJson,
                updatedAt: updatedAt,
                isDirty: isDirty,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $UserPreferencesRecordsTable,
                    UserPreferencesRecord
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserPreferencesRecordsTable,
                    UserPreferencesRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserPreferencesRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserPreferencesRecordsTable,
      UserPreferencesRecord,
      $$UserPreferencesRecordsTableFilterComposer,
      $$UserPreferencesRecordsTableOrderingComposer,
      $$UserPreferencesRecordsTableAnnotationComposer,
      $$UserPreferencesRecordsTableCreateCompanionBuilder,
      $$UserPreferencesRecordsTableUpdateCompanionBuilder,
      (
        UserPreferencesRecord,
        BaseReferences<
          _$AppDatabase,
          $UserPreferencesRecordsTable,
          UserPreferencesRecord
        >,
      ),
      UserPreferencesRecord,
      PrefetchHooks Function()
    >;
typedef $$DailyStudyLogsTableCreateCompanionBuilder =
    DailyStudyLogsCompanion Function({
      required String dateKey,
      Value<int> vocabCount,
      Value<int> grammarCount,
      required DateTime updatedAt,
      Value<bool> isDirty,
      Value<int> rowid,
    });
typedef $$DailyStudyLogsTableUpdateCompanionBuilder =
    DailyStudyLogsCompanion Function({
      Value<String> dateKey,
      Value<int> vocabCount,
      Value<int> grammarCount,
      Value<DateTime> updatedAt,
      Value<bool> isDirty,
      Value<int> rowid,
    });

class $$DailyStudyLogsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyStudyLogsTable> {
  $$DailyStudyLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get vocabCount => $composableBuilder(
    column: $table.vocabCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get grammarCount => $composableBuilder(
    column: $table.grammarCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDirty => $composableBuilder(
    column: $table.isDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyStudyLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyStudyLogsTable> {
  $$DailyStudyLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get vocabCount => $composableBuilder(
    column: $table.vocabCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get grammarCount => $composableBuilder(
    column: $table.grammarCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDirty => $composableBuilder(
    column: $table.isDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyStudyLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyStudyLogsTable> {
  $$DailyStudyLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<int> get vocabCount => $composableBuilder(
    column: $table.vocabCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get grammarCount => $composableBuilder(
    column: $table.grammarCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isDirty =>
      $composableBuilder(column: $table.isDirty, builder: (column) => column);
}

class $$DailyStudyLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyStudyLogsTable,
          DailyStudyLogRow,
          $$DailyStudyLogsTableFilterComposer,
          $$DailyStudyLogsTableOrderingComposer,
          $$DailyStudyLogsTableAnnotationComposer,
          $$DailyStudyLogsTableCreateCompanionBuilder,
          $$DailyStudyLogsTableUpdateCompanionBuilder,
          (
            DailyStudyLogRow,
            BaseReferences<
              _$AppDatabase,
              $DailyStudyLogsTable,
              DailyStudyLogRow
            >,
          ),
          DailyStudyLogRow,
          PrefetchHooks Function()
        > {
  $$DailyStudyLogsTableTableManager(
    _$AppDatabase db,
    $DailyStudyLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyStudyLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyStudyLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyStudyLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> dateKey = const Value.absent(),
                Value<int> vocabCount = const Value.absent(),
                Value<int> grammarCount = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> isDirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyStudyLogsCompanion(
                dateKey: dateKey,
                vocabCount: vocabCount,
                grammarCount: grammarCount,
                updatedAt: updatedAt,
                isDirty: isDirty,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dateKey,
                Value<int> vocabCount = const Value.absent(),
                Value<int> grammarCount = const Value.absent(),
                required DateTime updatedAt,
                Value<bool> isDirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyStudyLogsCompanion.insert(
                dateKey: dateKey,
                vocabCount: vocabCount,
                grammarCount: grammarCount,
                updatedAt: updatedAt,
                isDirty: isDirty,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyStudyLogsTable, DailyStudyLogRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyStudyLogsTable,
                    DailyStudyLogRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyStudyLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyStudyLogsTable,
      DailyStudyLogRow,
      $$DailyStudyLogsTableFilterComposer,
      $$DailyStudyLogsTableOrderingComposer,
      $$DailyStudyLogsTableAnnotationComposer,
      $$DailyStudyLogsTableCreateCompanionBuilder,
      $$DailyStudyLogsTableUpdateCompanionBuilder,
      (
        DailyStudyLogRow,
        BaseReferences<_$AppDatabase, $DailyStudyLogsTable, DailyStudyLogRow>,
      ),
      DailyStudyLogRow,
      PrefetchHooks Function()
    >;
typedef $$UserBookmarksTableCreateCompanionBuilder =
    UserBookmarksCompanion Function({
      required String bookmarkId,
      required String itemType,
      required String itemId,
      Value<bool> isBookmarked,
      required DateTime updatedAt,
      Value<bool> isDirty,
      Value<int> rowid,
    });
typedef $$UserBookmarksTableUpdateCompanionBuilder =
    UserBookmarksCompanion Function({
      Value<String> bookmarkId,
      Value<String> itemType,
      Value<String> itemId,
      Value<bool> isBookmarked,
      Value<DateTime> updatedAt,
      Value<bool> isDirty,
      Value<int> rowid,
    });

class $$UserBookmarksTableFilterComposer
    extends Composer<_$AppDatabase, $UserBookmarksTable> {
  $$UserBookmarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookmarkId => $composableBuilder(
    column: $table.bookmarkId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBookmarked => $composableBuilder(
    column: $table.isBookmarked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDirty => $composableBuilder(
    column: $table.isDirty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserBookmarksTableOrderingComposer
    extends Composer<_$AppDatabase, $UserBookmarksTable> {
  $$UserBookmarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookmarkId => $composableBuilder(
    column: $table.bookmarkId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBookmarked => $composableBuilder(
    column: $table.isBookmarked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDirty => $composableBuilder(
    column: $table.isDirty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserBookmarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserBookmarksTable> {
  $$UserBookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookmarkId => $composableBuilder(
    column: $table.bookmarkId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get itemType =>
      $composableBuilder(column: $table.itemType, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<bool> get isBookmarked => $composableBuilder(
    column: $table.isBookmarked,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isDirty =>
      $composableBuilder(column: $table.isDirty, builder: (column) => column);
}

class $$UserBookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserBookmarksTable,
          UserBookmarkRow,
          $$UserBookmarksTableFilterComposer,
          $$UserBookmarksTableOrderingComposer,
          $$UserBookmarksTableAnnotationComposer,
          $$UserBookmarksTableCreateCompanionBuilder,
          $$UserBookmarksTableUpdateCompanionBuilder,
          (
            UserBookmarkRow,
            BaseReferences<_$AppDatabase, $UserBookmarksTable, UserBookmarkRow>,
          ),
          UserBookmarkRow,
          PrefetchHooks Function()
        > {
  $$UserBookmarksTableTableManager(_$AppDatabase db, $UserBookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserBookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserBookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserBookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookmarkId = const Value.absent(),
                Value<String> itemType = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<bool> isBookmarked = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> isDirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserBookmarksCompanion(
                bookmarkId: bookmarkId,
                itemType: itemType,
                itemId: itemId,
                isBookmarked: isBookmarked,
                updatedAt: updatedAt,
                isDirty: isDirty,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookmarkId,
                required String itemType,
                required String itemId,
                Value<bool> isBookmarked = const Value.absent(),
                required DateTime updatedAt,
                Value<bool> isDirty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserBookmarksCompanion.insert(
                bookmarkId: bookmarkId,
                itemType: itemType,
                itemId: itemId,
                isBookmarked: isBookmarked,
                updatedAt: updatedAt,
                isDirty: isDirty,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserBookmarksTable, UserBookmarkRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserBookmarksTable,
                    UserBookmarkRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserBookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserBookmarksTable,
      UserBookmarkRow,
      $$UserBookmarksTableFilterComposer,
      $$UserBookmarksTableOrderingComposer,
      $$UserBookmarksTableAnnotationComposer,
      $$UserBookmarksTableCreateCompanionBuilder,
      $$UserBookmarksTableUpdateCompanionBuilder,
      (
        UserBookmarkRow,
        BaseReferences<_$AppDatabase, $UserBookmarksTable, UserBookmarkRow>,
      ),
      UserBookmarkRow,
      PrefetchHooks Function()
    >;
typedef $$SyncCheckpointsTableCreateCompanionBuilder =
    SyncCheckpointsCompanion Function({
      required String userId,
      required DateTime lastSyncedAt,
      Value<int> rowid,
    });
typedef $$SyncCheckpointsTableUpdateCompanionBuilder =
    SyncCheckpointsCompanion Function({
      Value<String> userId,
      Value<DateTime> lastSyncedAt,
      Value<int> rowid,
    });

class $$SyncCheckpointsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncCheckpointsTable> {
  $$SyncCheckpointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncCheckpointsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncCheckpointsTable> {
  $$SyncCheckpointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncCheckpointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncCheckpointsTable> {
  $$SyncCheckpointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );
}

class $$SyncCheckpointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncCheckpointsTable,
          SyncCheckpointRow,
          $$SyncCheckpointsTableFilterComposer,
          $$SyncCheckpointsTableOrderingComposer,
          $$SyncCheckpointsTableAnnotationComposer,
          $$SyncCheckpointsTableCreateCompanionBuilder,
          $$SyncCheckpointsTableUpdateCompanionBuilder,
          (
            SyncCheckpointRow,
            BaseReferences<
              _$AppDatabase,
              $SyncCheckpointsTable,
              SyncCheckpointRow
            >,
          ),
          SyncCheckpointRow,
          PrefetchHooks Function()
        > {
  $$SyncCheckpointsTableTableManager(
    _$AppDatabase db,
    $SyncCheckpointsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncCheckpointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncCheckpointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncCheckpointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<DateTime> lastSyncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncCheckpointsCompanion(
                userId: userId,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required DateTime lastSyncedAt,
                Value<int> rowid = const Value.absent(),
              }) => SyncCheckpointsCompanion.insert(
                userId: userId,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncCheckpointsTable, SyncCheckpointRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncCheckpointsTable,
                    SyncCheckpointRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncCheckpointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncCheckpointsTable,
      SyncCheckpointRow,
      $$SyncCheckpointsTableFilterComposer,
      $$SyncCheckpointsTableOrderingComposer,
      $$SyncCheckpointsTableAnnotationComposer,
      $$SyncCheckpointsTableCreateCompanionBuilder,
      $$SyncCheckpointsTableUpdateCompanionBuilder,
      (
        SyncCheckpointRow,
        BaseReferences<_$AppDatabase, $SyncCheckpointsTable, SyncCheckpointRow>,
      ),
      SyncCheckpointRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ContentVersionsTableTableManager get contentVersions =>
      $$ContentVersionsTableTableManager(_db, _db.contentVersions);
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db, _db.words);
  $$GrammarSentencesTableTableManager get grammarSentences =>
      $$GrammarSentencesTableTableManager(_db, _db.grammarSentences);
  $$SentenceWordLinksTableTableManager get sentenceWordLinks =>
      $$SentenceWordLinksTableTableManager(_db, _db.sentenceWordLinks);
  $$StudyProgressRecordsTableTableManager get studyProgressRecords =>
      $$StudyProgressRecordsTableTableManager(_db, _db.studyProgressRecords);
  $$GrammarAttemptsTableTableManager get grammarAttempts =>
      $$GrammarAttemptsTableTableManager(_db, _db.grammarAttempts);
  $$UserPreferencesRecordsTableTableManager get userPreferencesRecords =>
      $$UserPreferencesRecordsTableTableManager(
        _db,
        _db.userPreferencesRecords,
      );
  $$DailyStudyLogsTableTableManager get dailyStudyLogs =>
      $$DailyStudyLogsTableTableManager(_db, _db.dailyStudyLogs);
  $$UserBookmarksTableTableManager get userBookmarks =>
      $$UserBookmarksTableTableManager(_db, _db.userBookmarks);
  $$SyncCheckpointsTableTableManager get syncCheckpoints =>
      $$SyncCheckpointsTableTableManager(_db, _db.syncCheckpoints);
}
