// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TimetableRecordsTable extends TimetableRecords
    with TableInfo<$TimetableRecordsTable, TimetableRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimetableRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _countryCodeMeta = const VerificationMeta(
    'countryCode',
  );
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
    'country_code',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 2,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _zoneKeyMeta = const VerificationMeta(
    'zoneKey',
  );
  @override
  late final GeneratedColumn<String> zoneKey = GeneratedColumn<String>(
    'zone_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerMeta = const VerificationMeta(
    'provider',
  );
  @override
  late final GeneratedColumn<String> provider = GeneratedColumn<String>(
    'provider',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorityMeta = const VerificationMeta(
    'authority',
  );
  @override
  late final GeneratedColumn<String> authority = GeneratedColumn<String>(
    'authority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completeMeta = const VerificationMeta(
    'complete',
  );
  @override
  late final GeneratedColumn<bool> complete = GeneratedColumn<bool>(
    'complete',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("complete" IN (0, 1))',
    ),
  );
  static const VerificationMeta _staleMeta = const VerificationMeta('stale');
  @override
  late final GeneratedColumn<bool> stale = GeneratedColumn<bool>(
    'stale',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("stale" IN (0, 1))',
    ),
  );
  static const VerificationMeta _downloadedAtMeta = const VerificationMeta(
    'downloadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> downloadedAt = GeneratedColumn<DateTime>(
    'downloaded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    countryCode,
    zoneKey,
    year,
    timezone,
    provider,
    authority,
    sourceUrl,
    fetchedAt,
    complete,
    stale,
    downloadedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'timetable_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimetableRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('country_code')) {
      context.handle(
        _countryCodeMeta,
        countryCode.isAcceptableOrUnknown(
          data['country_code']!,
          _countryCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_countryCodeMeta);
    }
    if (data.containsKey('zone_key')) {
      context.handle(
        _zoneKeyMeta,
        zoneKey.isAcceptableOrUnknown(data['zone_key']!, _zoneKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_zoneKeyMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('provider')) {
      context.handle(
        _providerMeta,
        provider.isAcceptableOrUnknown(data['provider']!, _providerMeta),
      );
    } else if (isInserting) {
      context.missing(_providerMeta);
    }
    if (data.containsKey('authority')) {
      context.handle(
        _authorityMeta,
        authority.isAcceptableOrUnknown(data['authority']!, _authorityMeta),
      );
    } else if (isInserting) {
      context.missing(_authorityMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceUrlMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    if (data.containsKey('complete')) {
      context.handle(
        _completeMeta,
        complete.isAcceptableOrUnknown(data['complete']!, _completeMeta),
      );
    } else if (isInserting) {
      context.missing(_completeMeta);
    }
    if (data.containsKey('stale')) {
      context.handle(
        _staleMeta,
        stale.isAcceptableOrUnknown(data['stale']!, _staleMeta),
      );
    } else if (isInserting) {
      context.missing(_staleMeta);
    }
    if (data.containsKey('downloaded_at')) {
      context.handle(
        _downloadedAtMeta,
        downloadedAt.isAcceptableOrUnknown(
          data['downloaded_at']!,
          _downloadedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downloadedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {countryCode, zoneKey, year},
  ];
  @override
  TimetableRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimetableRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      countryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_code'],
      )!,
      zoneKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zone_key'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      provider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider'],
      )!,
      authority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}authority'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
      complete: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}complete'],
      )!,
      stale: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stale'],
      )!,
      downloadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}downloaded_at'],
      )!,
    );
  }

  @override
  $TimetableRecordsTable createAlias(String alias) {
    return $TimetableRecordsTable(attachedDatabase, alias);
  }
}

class TimetableRecord extends DataClass implements Insertable<TimetableRecord> {
  final int id;
  final String countryCode;
  final String zoneKey;
  final int year;
  final String timezone;
  final String provider;
  final String authority;
  final String sourceUrl;
  final DateTime fetchedAt;
  final bool complete;
  final bool stale;
  final DateTime downloadedAt;
  const TimetableRecord({
    required this.id,
    required this.countryCode,
    required this.zoneKey,
    required this.year,
    required this.timezone,
    required this.provider,
    required this.authority,
    required this.sourceUrl,
    required this.fetchedAt,
    required this.complete,
    required this.stale,
    required this.downloadedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['country_code'] = Variable<String>(countryCode);
    map['zone_key'] = Variable<String>(zoneKey);
    map['year'] = Variable<int>(year);
    map['timezone'] = Variable<String>(timezone);
    map['provider'] = Variable<String>(provider);
    map['authority'] = Variable<String>(authority);
    map['source_url'] = Variable<String>(sourceUrl);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    map['complete'] = Variable<bool>(complete);
    map['stale'] = Variable<bool>(stale);
    map['downloaded_at'] = Variable<DateTime>(downloadedAt);
    return map;
  }

  TimetableRecordsCompanion toCompanion(bool nullToAbsent) {
    return TimetableRecordsCompanion(
      id: Value(id),
      countryCode: Value(countryCode),
      zoneKey: Value(zoneKey),
      year: Value(year),
      timezone: Value(timezone),
      provider: Value(provider),
      authority: Value(authority),
      sourceUrl: Value(sourceUrl),
      fetchedAt: Value(fetchedAt),
      complete: Value(complete),
      stale: Value(stale),
      downloadedAt: Value(downloadedAt),
    );
  }

  factory TimetableRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimetableRecord(
      id: serializer.fromJson<int>(json['id']),
      countryCode: serializer.fromJson<String>(json['countryCode']),
      zoneKey: serializer.fromJson<String>(json['zoneKey']),
      year: serializer.fromJson<int>(json['year']),
      timezone: serializer.fromJson<String>(json['timezone']),
      provider: serializer.fromJson<String>(json['provider']),
      authority: serializer.fromJson<String>(json['authority']),
      sourceUrl: serializer.fromJson<String>(json['sourceUrl']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
      complete: serializer.fromJson<bool>(json['complete']),
      stale: serializer.fromJson<bool>(json['stale']),
      downloadedAt: serializer.fromJson<DateTime>(json['downloadedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'countryCode': serializer.toJson<String>(countryCode),
      'zoneKey': serializer.toJson<String>(zoneKey),
      'year': serializer.toJson<int>(year),
      'timezone': serializer.toJson<String>(timezone),
      'provider': serializer.toJson<String>(provider),
      'authority': serializer.toJson<String>(authority),
      'sourceUrl': serializer.toJson<String>(sourceUrl),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
      'complete': serializer.toJson<bool>(complete),
      'stale': serializer.toJson<bool>(stale),
      'downloadedAt': serializer.toJson<DateTime>(downloadedAt),
    };
  }

  TimetableRecord copyWith({
    int? id,
    String? countryCode,
    String? zoneKey,
    int? year,
    String? timezone,
    String? provider,
    String? authority,
    String? sourceUrl,
    DateTime? fetchedAt,
    bool? complete,
    bool? stale,
    DateTime? downloadedAt,
  }) => TimetableRecord(
    id: id ?? this.id,
    countryCode: countryCode ?? this.countryCode,
    zoneKey: zoneKey ?? this.zoneKey,
    year: year ?? this.year,
    timezone: timezone ?? this.timezone,
    provider: provider ?? this.provider,
    authority: authority ?? this.authority,
    sourceUrl: sourceUrl ?? this.sourceUrl,
    fetchedAt: fetchedAt ?? this.fetchedAt,
    complete: complete ?? this.complete,
    stale: stale ?? this.stale,
    downloadedAt: downloadedAt ?? this.downloadedAt,
  );
  TimetableRecord copyWithCompanion(TimetableRecordsCompanion data) {
    return TimetableRecord(
      id: data.id.present ? data.id.value : this.id,
      countryCode: data.countryCode.present
          ? data.countryCode.value
          : this.countryCode,
      zoneKey: data.zoneKey.present ? data.zoneKey.value : this.zoneKey,
      year: data.year.present ? data.year.value : this.year,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      provider: data.provider.present ? data.provider.value : this.provider,
      authority: data.authority.present ? data.authority.value : this.authority,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      complete: data.complete.present ? data.complete.value : this.complete,
      stale: data.stale.present ? data.stale.value : this.stale,
      downloadedAt: data.downloadedAt.present
          ? data.downloadedAt.value
          : this.downloadedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimetableRecord(')
          ..write('id: $id, ')
          ..write('countryCode: $countryCode, ')
          ..write('zoneKey: $zoneKey, ')
          ..write('year: $year, ')
          ..write('timezone: $timezone, ')
          ..write('provider: $provider, ')
          ..write('authority: $authority, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('complete: $complete, ')
          ..write('stale: $stale, ')
          ..write('downloadedAt: $downloadedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    countryCode,
    zoneKey,
    year,
    timezone,
    provider,
    authority,
    sourceUrl,
    fetchedAt,
    complete,
    stale,
    downloadedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimetableRecord &&
          other.id == this.id &&
          other.countryCode == this.countryCode &&
          other.zoneKey == this.zoneKey &&
          other.year == this.year &&
          other.timezone == this.timezone &&
          other.provider == this.provider &&
          other.authority == this.authority &&
          other.sourceUrl == this.sourceUrl &&
          other.fetchedAt == this.fetchedAt &&
          other.complete == this.complete &&
          other.stale == this.stale &&
          other.downloadedAt == this.downloadedAt);
}

class TimetableRecordsCompanion extends UpdateCompanion<TimetableRecord> {
  final Value<int> id;
  final Value<String> countryCode;
  final Value<String> zoneKey;
  final Value<int> year;
  final Value<String> timezone;
  final Value<String> provider;
  final Value<String> authority;
  final Value<String> sourceUrl;
  final Value<DateTime> fetchedAt;
  final Value<bool> complete;
  final Value<bool> stale;
  final Value<DateTime> downloadedAt;
  const TimetableRecordsCompanion({
    this.id = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.zoneKey = const Value.absent(),
    this.year = const Value.absent(),
    this.timezone = const Value.absent(),
    this.provider = const Value.absent(),
    this.authority = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.complete = const Value.absent(),
    this.stale = const Value.absent(),
    this.downloadedAt = const Value.absent(),
  });
  TimetableRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String countryCode,
    required String zoneKey,
    required int year,
    required String timezone,
    required String provider,
    required String authority,
    required String sourceUrl,
    required DateTime fetchedAt,
    required bool complete,
    required bool stale,
    required DateTime downloadedAt,
  }) : countryCode = Value(countryCode),
       zoneKey = Value(zoneKey),
       year = Value(year),
       timezone = Value(timezone),
       provider = Value(provider),
       authority = Value(authority),
       sourceUrl = Value(sourceUrl),
       fetchedAt = Value(fetchedAt),
       complete = Value(complete),
       stale = Value(stale),
       downloadedAt = Value(downloadedAt);
  static Insertable<TimetableRecord> custom({
    Expression<int>? id,
    Expression<String>? countryCode,
    Expression<String>? zoneKey,
    Expression<int>? year,
    Expression<String>? timezone,
    Expression<String>? provider,
    Expression<String>? authority,
    Expression<String>? sourceUrl,
    Expression<DateTime>? fetchedAt,
    Expression<bool>? complete,
    Expression<bool>? stale,
    Expression<DateTime>? downloadedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (countryCode != null) 'country_code': countryCode,
      if (zoneKey != null) 'zone_key': zoneKey,
      if (year != null) 'year': year,
      if (timezone != null) 'timezone': timezone,
      if (provider != null) 'provider': provider,
      if (authority != null) 'authority': authority,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (complete != null) 'complete': complete,
      if (stale != null) 'stale': stale,
      if (downloadedAt != null) 'downloaded_at': downloadedAt,
    });
  }

  TimetableRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? countryCode,
    Value<String>? zoneKey,
    Value<int>? year,
    Value<String>? timezone,
    Value<String>? provider,
    Value<String>? authority,
    Value<String>? sourceUrl,
    Value<DateTime>? fetchedAt,
    Value<bool>? complete,
    Value<bool>? stale,
    Value<DateTime>? downloadedAt,
  }) {
    return TimetableRecordsCompanion(
      id: id ?? this.id,
      countryCode: countryCode ?? this.countryCode,
      zoneKey: zoneKey ?? this.zoneKey,
      year: year ?? this.year,
      timezone: timezone ?? this.timezone,
      provider: provider ?? this.provider,
      authority: authority ?? this.authority,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      complete: complete ?? this.complete,
      stale: stale ?? this.stale,
      downloadedAt: downloadedAt ?? this.downloadedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (zoneKey.present) {
      map['zone_key'] = Variable<String>(zoneKey.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (authority.present) {
      map['authority'] = Variable<String>(authority.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (complete.present) {
      map['complete'] = Variable<bool>(complete.value);
    }
    if (stale.present) {
      map['stale'] = Variable<bool>(stale.value);
    }
    if (downloadedAt.present) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimetableRecordsCompanion(')
          ..write('id: $id, ')
          ..write('countryCode: $countryCode, ')
          ..write('zoneKey: $zoneKey, ')
          ..write('year: $year, ')
          ..write('timezone: $timezone, ')
          ..write('provider: $provider, ')
          ..write('authority: $authority, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('complete: $complete, ')
          ..write('stale: $stale, ')
          ..write('downloadedAt: $downloadedAt')
          ..write(')'))
        .toString();
  }
}

class $TimetableDaysTable extends TimetableDays
    with TableInfo<$TimetableDaysTable, TimetableDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimetableDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _timetableIdMeta = const VerificationMeta(
    'timetableId',
  );
  @override
  late final GeneratedColumn<int> timetableId = GeneratedColumn<int>(
    'timetable_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES timetable_records (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fajrMeta = const VerificationMeta('fajr');
  @override
  late final GeneratedColumn<int> fajr = GeneratedColumn<int>(
    'fajr',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sunriseMeta = const VerificationMeta(
    'sunrise',
  );
  @override
  late final GeneratedColumn<int> sunrise = GeneratedColumn<int>(
    'sunrise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dhuhrMeta = const VerificationMeta('dhuhr');
  @override
  late final GeneratedColumn<int> dhuhr = GeneratedColumn<int>(
    'dhuhr',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _asrMeta = const VerificationMeta('asr');
  @override
  late final GeneratedColumn<int> asr = GeneratedColumn<int>(
    'asr',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maghribMeta = const VerificationMeta(
    'maghrib',
  );
  @override
  late final GeneratedColumn<int> maghrib = GeneratedColumn<int>(
    'maghrib',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ishaMeta = const VerificationMeta('isha');
  @override
  late final GeneratedColumn<int> isha = GeneratedColumn<int>(
    'isha',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imsakMeta = const VerificationMeta('imsak');
  @override
  late final GeneratedColumn<int> imsak = GeneratedColumn<int>(
    'imsak',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dhuhaMeta = const VerificationMeta('dhuha');
  @override
  late final GeneratedColumn<int> dhuha = GeneratedColumn<int>(
    'dhuha',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hijriDateMeta = const VerificationMeta(
    'hijriDate',
  );
  @override
  late final GeneratedColumn<String> hijriDate = GeneratedColumn<String>(
    'hijri_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    timetableId,
    date,
    fajr,
    sunrise,
    dhuhr,
    asr,
    maghrib,
    isha,
    imsak,
    dhuha,
    hijriDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'timetable_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimetableDay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('timetable_id')) {
      context.handle(
        _timetableIdMeta,
        timetableId.isAcceptableOrUnknown(
          data['timetable_id']!,
          _timetableIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timetableIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('fajr')) {
      context.handle(
        _fajrMeta,
        fajr.isAcceptableOrUnknown(data['fajr']!, _fajrMeta),
      );
    } else if (isInserting) {
      context.missing(_fajrMeta);
    }
    if (data.containsKey('sunrise')) {
      context.handle(
        _sunriseMeta,
        sunrise.isAcceptableOrUnknown(data['sunrise']!, _sunriseMeta),
      );
    }
    if (data.containsKey('dhuhr')) {
      context.handle(
        _dhuhrMeta,
        dhuhr.isAcceptableOrUnknown(data['dhuhr']!, _dhuhrMeta),
      );
    } else if (isInserting) {
      context.missing(_dhuhrMeta);
    }
    if (data.containsKey('asr')) {
      context.handle(
        _asrMeta,
        asr.isAcceptableOrUnknown(data['asr']!, _asrMeta),
      );
    } else if (isInserting) {
      context.missing(_asrMeta);
    }
    if (data.containsKey('maghrib')) {
      context.handle(
        _maghribMeta,
        maghrib.isAcceptableOrUnknown(data['maghrib']!, _maghribMeta),
      );
    } else if (isInserting) {
      context.missing(_maghribMeta);
    }
    if (data.containsKey('isha')) {
      context.handle(
        _ishaMeta,
        isha.isAcceptableOrUnknown(data['isha']!, _ishaMeta),
      );
    } else if (isInserting) {
      context.missing(_ishaMeta);
    }
    if (data.containsKey('imsak')) {
      context.handle(
        _imsakMeta,
        imsak.isAcceptableOrUnknown(data['imsak']!, _imsakMeta),
      );
    }
    if (data.containsKey('dhuha')) {
      context.handle(
        _dhuhaMeta,
        dhuha.isAcceptableOrUnknown(data['dhuha']!, _dhuhaMeta),
      );
    }
    if (data.containsKey('hijri_date')) {
      context.handle(
        _hijriDateMeta,
        hijriDate.isAcceptableOrUnknown(data['hijri_date']!, _hijriDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {timetableId, date};
  @override
  TimetableDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimetableDay(
      timetableId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timetable_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      fajr: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fajr'],
      )!,
      sunrise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sunrise'],
      ),
      dhuhr: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dhuhr'],
      )!,
      asr: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asr'],
      )!,
      maghrib: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}maghrib'],
      )!,
      isha: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}isha'],
      )!,
      imsak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}imsak'],
      ),
      dhuha: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dhuha'],
      ),
      hijriDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hijri_date'],
      ),
    );
  }

  @override
  $TimetableDaysTable createAlias(String alias) {
    return $TimetableDaysTable(attachedDatabase, alias);
  }
}

class TimetableDay extends DataClass implements Insertable<TimetableDay> {
  final int timetableId;
  final String date;
  final int fajr;
  final int? sunrise;
  final int dhuhr;
  final int asr;
  final int maghrib;
  final int isha;
  final int? imsak;
  final int? dhuha;
  final String? hijriDate;
  const TimetableDay({
    required this.timetableId,
    required this.date,
    required this.fajr,
    this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    this.imsak,
    this.dhuha,
    this.hijriDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['timetable_id'] = Variable<int>(timetableId);
    map['date'] = Variable<String>(date);
    map['fajr'] = Variable<int>(fajr);
    if (!nullToAbsent || sunrise != null) {
      map['sunrise'] = Variable<int>(sunrise);
    }
    map['dhuhr'] = Variable<int>(dhuhr);
    map['asr'] = Variable<int>(asr);
    map['maghrib'] = Variable<int>(maghrib);
    map['isha'] = Variable<int>(isha);
    if (!nullToAbsent || imsak != null) {
      map['imsak'] = Variable<int>(imsak);
    }
    if (!nullToAbsent || dhuha != null) {
      map['dhuha'] = Variable<int>(dhuha);
    }
    if (!nullToAbsent || hijriDate != null) {
      map['hijri_date'] = Variable<String>(hijriDate);
    }
    return map;
  }

  TimetableDaysCompanion toCompanion(bool nullToAbsent) {
    return TimetableDaysCompanion(
      timetableId: Value(timetableId),
      date: Value(date),
      fajr: Value(fajr),
      sunrise: sunrise == null && nullToAbsent
          ? const Value.absent()
          : Value(sunrise),
      dhuhr: Value(dhuhr),
      asr: Value(asr),
      maghrib: Value(maghrib),
      isha: Value(isha),
      imsak: imsak == null && nullToAbsent
          ? const Value.absent()
          : Value(imsak),
      dhuha: dhuha == null && nullToAbsent
          ? const Value.absent()
          : Value(dhuha),
      hijriDate: hijriDate == null && nullToAbsent
          ? const Value.absent()
          : Value(hijriDate),
    );
  }

  factory TimetableDay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimetableDay(
      timetableId: serializer.fromJson<int>(json['timetableId']),
      date: serializer.fromJson<String>(json['date']),
      fajr: serializer.fromJson<int>(json['fajr']),
      sunrise: serializer.fromJson<int?>(json['sunrise']),
      dhuhr: serializer.fromJson<int>(json['dhuhr']),
      asr: serializer.fromJson<int>(json['asr']),
      maghrib: serializer.fromJson<int>(json['maghrib']),
      isha: serializer.fromJson<int>(json['isha']),
      imsak: serializer.fromJson<int?>(json['imsak']),
      dhuha: serializer.fromJson<int?>(json['dhuha']),
      hijriDate: serializer.fromJson<String?>(json['hijriDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'timetableId': serializer.toJson<int>(timetableId),
      'date': serializer.toJson<String>(date),
      'fajr': serializer.toJson<int>(fajr),
      'sunrise': serializer.toJson<int?>(sunrise),
      'dhuhr': serializer.toJson<int>(dhuhr),
      'asr': serializer.toJson<int>(asr),
      'maghrib': serializer.toJson<int>(maghrib),
      'isha': serializer.toJson<int>(isha),
      'imsak': serializer.toJson<int?>(imsak),
      'dhuha': serializer.toJson<int?>(dhuha),
      'hijriDate': serializer.toJson<String?>(hijriDate),
    };
  }

  TimetableDay copyWith({
    int? timetableId,
    String? date,
    int? fajr,
    Value<int?> sunrise = const Value.absent(),
    int? dhuhr,
    int? asr,
    int? maghrib,
    int? isha,
    Value<int?> imsak = const Value.absent(),
    Value<int?> dhuha = const Value.absent(),
    Value<String?> hijriDate = const Value.absent(),
  }) => TimetableDay(
    timetableId: timetableId ?? this.timetableId,
    date: date ?? this.date,
    fajr: fajr ?? this.fajr,
    sunrise: sunrise.present ? sunrise.value : this.sunrise,
    dhuhr: dhuhr ?? this.dhuhr,
    asr: asr ?? this.asr,
    maghrib: maghrib ?? this.maghrib,
    isha: isha ?? this.isha,
    imsak: imsak.present ? imsak.value : this.imsak,
    dhuha: dhuha.present ? dhuha.value : this.dhuha,
    hijriDate: hijriDate.present ? hijriDate.value : this.hijriDate,
  );
  TimetableDay copyWithCompanion(TimetableDaysCompanion data) {
    return TimetableDay(
      timetableId: data.timetableId.present
          ? data.timetableId.value
          : this.timetableId,
      date: data.date.present ? data.date.value : this.date,
      fajr: data.fajr.present ? data.fajr.value : this.fajr,
      sunrise: data.sunrise.present ? data.sunrise.value : this.sunrise,
      dhuhr: data.dhuhr.present ? data.dhuhr.value : this.dhuhr,
      asr: data.asr.present ? data.asr.value : this.asr,
      maghrib: data.maghrib.present ? data.maghrib.value : this.maghrib,
      isha: data.isha.present ? data.isha.value : this.isha,
      imsak: data.imsak.present ? data.imsak.value : this.imsak,
      dhuha: data.dhuha.present ? data.dhuha.value : this.dhuha,
      hijriDate: data.hijriDate.present ? data.hijriDate.value : this.hijriDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimetableDay(')
          ..write('timetableId: $timetableId, ')
          ..write('date: $date, ')
          ..write('fajr: $fajr, ')
          ..write('sunrise: $sunrise, ')
          ..write('dhuhr: $dhuhr, ')
          ..write('asr: $asr, ')
          ..write('maghrib: $maghrib, ')
          ..write('isha: $isha, ')
          ..write('imsak: $imsak, ')
          ..write('dhuha: $dhuha, ')
          ..write('hijriDate: $hijriDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    timetableId,
    date,
    fajr,
    sunrise,
    dhuhr,
    asr,
    maghrib,
    isha,
    imsak,
    dhuha,
    hijriDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimetableDay &&
          other.timetableId == this.timetableId &&
          other.date == this.date &&
          other.fajr == this.fajr &&
          other.sunrise == this.sunrise &&
          other.dhuhr == this.dhuhr &&
          other.asr == this.asr &&
          other.maghrib == this.maghrib &&
          other.isha == this.isha &&
          other.imsak == this.imsak &&
          other.dhuha == this.dhuha &&
          other.hijriDate == this.hijriDate);
}

class TimetableDaysCompanion extends UpdateCompanion<TimetableDay> {
  final Value<int> timetableId;
  final Value<String> date;
  final Value<int> fajr;
  final Value<int?> sunrise;
  final Value<int> dhuhr;
  final Value<int> asr;
  final Value<int> maghrib;
  final Value<int> isha;
  final Value<int?> imsak;
  final Value<int?> dhuha;
  final Value<String?> hijriDate;
  final Value<int> rowid;
  const TimetableDaysCompanion({
    this.timetableId = const Value.absent(),
    this.date = const Value.absent(),
    this.fajr = const Value.absent(),
    this.sunrise = const Value.absent(),
    this.dhuhr = const Value.absent(),
    this.asr = const Value.absent(),
    this.maghrib = const Value.absent(),
    this.isha = const Value.absent(),
    this.imsak = const Value.absent(),
    this.dhuha = const Value.absent(),
    this.hijriDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TimetableDaysCompanion.insert({
    required int timetableId,
    required String date,
    required int fajr,
    this.sunrise = const Value.absent(),
    required int dhuhr,
    required int asr,
    required int maghrib,
    required int isha,
    this.imsak = const Value.absent(),
    this.dhuha = const Value.absent(),
    this.hijriDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : timetableId = Value(timetableId),
       date = Value(date),
       fajr = Value(fajr),
       dhuhr = Value(dhuhr),
       asr = Value(asr),
       maghrib = Value(maghrib),
       isha = Value(isha);
  static Insertable<TimetableDay> custom({
    Expression<int>? timetableId,
    Expression<String>? date,
    Expression<int>? fajr,
    Expression<int>? sunrise,
    Expression<int>? dhuhr,
    Expression<int>? asr,
    Expression<int>? maghrib,
    Expression<int>? isha,
    Expression<int>? imsak,
    Expression<int>? dhuha,
    Expression<String>? hijriDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (timetableId != null) 'timetable_id': timetableId,
      if (date != null) 'date': date,
      if (fajr != null) 'fajr': fajr,
      if (sunrise != null) 'sunrise': sunrise,
      if (dhuhr != null) 'dhuhr': dhuhr,
      if (asr != null) 'asr': asr,
      if (maghrib != null) 'maghrib': maghrib,
      if (isha != null) 'isha': isha,
      if (imsak != null) 'imsak': imsak,
      if (dhuha != null) 'dhuha': dhuha,
      if (hijriDate != null) 'hijri_date': hijriDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TimetableDaysCompanion copyWith({
    Value<int>? timetableId,
    Value<String>? date,
    Value<int>? fajr,
    Value<int?>? sunrise,
    Value<int>? dhuhr,
    Value<int>? asr,
    Value<int>? maghrib,
    Value<int>? isha,
    Value<int?>? imsak,
    Value<int?>? dhuha,
    Value<String?>? hijriDate,
    Value<int>? rowid,
  }) {
    return TimetableDaysCompanion(
      timetableId: timetableId ?? this.timetableId,
      date: date ?? this.date,
      fajr: fajr ?? this.fajr,
      sunrise: sunrise ?? this.sunrise,
      dhuhr: dhuhr ?? this.dhuhr,
      asr: asr ?? this.asr,
      maghrib: maghrib ?? this.maghrib,
      isha: isha ?? this.isha,
      imsak: imsak ?? this.imsak,
      dhuha: dhuha ?? this.dhuha,
      hijriDate: hijriDate ?? this.hijriDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (timetableId.present) {
      map['timetable_id'] = Variable<int>(timetableId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (fajr.present) {
      map['fajr'] = Variable<int>(fajr.value);
    }
    if (sunrise.present) {
      map['sunrise'] = Variable<int>(sunrise.value);
    }
    if (dhuhr.present) {
      map['dhuhr'] = Variable<int>(dhuhr.value);
    }
    if (asr.present) {
      map['asr'] = Variable<int>(asr.value);
    }
    if (maghrib.present) {
      map['maghrib'] = Variable<int>(maghrib.value);
    }
    if (isha.present) {
      map['isha'] = Variable<int>(isha.value);
    }
    if (imsak.present) {
      map['imsak'] = Variable<int>(imsak.value);
    }
    if (dhuha.present) {
      map['dhuha'] = Variable<int>(dhuha.value);
    }
    if (hijriDate.present) {
      map['hijri_date'] = Variable<String>(hijriDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimetableDaysCompanion(')
          ..write('timetableId: $timetableId, ')
          ..write('date: $date, ')
          ..write('fajr: $fajr, ')
          ..write('sunrise: $sunrise, ')
          ..write('dhuhr: $dhuhr, ')
          ..write('asr: $asr, ')
          ..write('maghrib: $maghrib, ')
          ..write('isha: $isha, ')
          ..write('imsak: $imsak, ')
          ..write('dhuha: $dhuha, ')
          ..write('hijriDate: $hijriDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrayerCompletionRecordsTable extends PrayerCompletionRecords
    with TableInfo<$PrayerCompletionRecordsTable, PrayerCompletionRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrayerCompletionRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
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
  static const VerificationMeta _prayerMeta = const VerificationMeta('prayer');
  @override
  late final GeneratedColumn<String> prayer = GeneratedColumn<String>(
    'prayer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dateKey,
    prayer,
    completedAt,
    timezone,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prayer_completion_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrayerCompletionRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('prayer')) {
      context.handle(
        _prayerMeta,
        prayer.isAcceptableOrUnknown(data['prayer']!, _prayerMeta),
      );
    } else if (isInserting) {
      context.missing(_prayerMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {dateKey, prayer},
  ];
  @override
  PrayerCompletionRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrayerCompletionRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      prayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prayer'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PrayerCompletionRecordsTable createAlias(String alias) {
    return $PrayerCompletionRecordsTable(attachedDatabase, alias);
  }
}

class PrayerCompletionRecord extends DataClass
    implements Insertable<PrayerCompletionRecord> {
  final int id;
  final String dateKey;
  final String prayer;
  final DateTime completedAt;
  final String timezone;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PrayerCompletionRecord({
    required this.id,
    required this.dateKey,
    required this.prayer,
    required this.completedAt,
    required this.timezone,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date_key'] = Variable<String>(dateKey);
    map['prayer'] = Variable<String>(prayer);
    map['completed_at'] = Variable<DateTime>(completedAt);
    map['timezone'] = Variable<String>(timezone);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PrayerCompletionRecordsCompanion toCompanion(bool nullToAbsent) {
    return PrayerCompletionRecordsCompanion(
      id: Value(id),
      dateKey: Value(dateKey),
      prayer: Value(prayer),
      completedAt: Value(completedAt),
      timezone: Value(timezone),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PrayerCompletionRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrayerCompletionRecord(
      id: serializer.fromJson<int>(json['id']),
      dateKey: serializer.fromJson<String>(json['dateKey']),
      prayer: serializer.fromJson<String>(json['prayer']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
      timezone: serializer.fromJson<String>(json['timezone']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dateKey': serializer.toJson<String>(dateKey),
      'prayer': serializer.toJson<String>(prayer),
      'completedAt': serializer.toJson<DateTime>(completedAt),
      'timezone': serializer.toJson<String>(timezone),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PrayerCompletionRecord copyWith({
    int? id,
    String? dateKey,
    String? prayer,
    DateTime? completedAt,
    String? timezone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PrayerCompletionRecord(
    id: id ?? this.id,
    dateKey: dateKey ?? this.dateKey,
    prayer: prayer ?? this.prayer,
    completedAt: completedAt ?? this.completedAt,
    timezone: timezone ?? this.timezone,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PrayerCompletionRecord copyWithCompanion(
    PrayerCompletionRecordsCompanion data,
  ) {
    return PrayerCompletionRecord(
      id: data.id.present ? data.id.value : this.id,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      prayer: data.prayer.present ? data.prayer.value : this.prayer,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrayerCompletionRecord(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('prayer: $prayer, ')
          ..write('completedAt: $completedAt, ')
          ..write('timezone: $timezone, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dateKey,
    prayer,
    completedAt,
    timezone,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrayerCompletionRecord &&
          other.id == this.id &&
          other.dateKey == this.dateKey &&
          other.prayer == this.prayer &&
          other.completedAt == this.completedAt &&
          other.timezone == this.timezone &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PrayerCompletionRecordsCompanion
    extends UpdateCompanion<PrayerCompletionRecord> {
  final Value<int> id;
  final Value<String> dateKey;
  final Value<String> prayer;
  final Value<DateTime> completedAt;
  final Value<String> timezone;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const PrayerCompletionRecordsCompanion({
    this.id = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.prayer = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.timezone = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PrayerCompletionRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String dateKey,
    required String prayer,
    required DateTime completedAt,
    required String timezone,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : dateKey = Value(dateKey),
       prayer = Value(prayer),
       completedAt = Value(completedAt),
       timezone = Value(timezone),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PrayerCompletionRecord> custom({
    Expression<int>? id,
    Expression<String>? dateKey,
    Expression<String>? prayer,
    Expression<DateTime>? completedAt,
    Expression<String>? timezone,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dateKey != null) 'date_key': dateKey,
      if (prayer != null) 'prayer': prayer,
      if (completedAt != null) 'completed_at': completedAt,
      if (timezone != null) 'timezone': timezone,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PrayerCompletionRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? dateKey,
    Value<String>? prayer,
    Value<DateTime>? completedAt,
    Value<String>? timezone,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return PrayerCompletionRecordsCompanion(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      prayer: prayer ?? this.prayer,
      completedAt: completedAt ?? this.completedAt,
      timezone: timezone ?? this.timezone,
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
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (prayer.present) {
      map['prayer'] = Variable<String>(prayer.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrayerCompletionRecordsCompanion(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('prayer: $prayer, ')
          ..write('completedAt: $completedAt, ')
          ..write('timezone: $timezone, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $QadaPrayerTransactionsTable extends QadaPrayerTransactions
    with TableInfo<$QadaPrayerTransactionsTable, QadaPrayerTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QadaPrayerTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _prayerMeta = const VerificationMeta('prayer');
  @override
  late final GeneratedColumn<String> prayer = GeneratedColumn<String>(
    'prayer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    check: () => ComparableExpr(quantity).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _missedDateMeta = const VerificationMeta(
    'missedDate',
  );
  @override
  late final GeneratedColumn<String> missedDate = GeneratedColumn<String>(
    'missed_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reversalOfIdMeta = const VerificationMeta(
    'reversalOfId',
  );
  @override
  late final GeneratedColumn<int> reversalOfId = GeneratedColumn<int>(
    'reversal_of_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES qada_prayer_transactions (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    prayer,
    kind,
    quantity,
    recordedAt,
    timezone,
    missedDate,
    reversalOfId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'qada_prayer_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<QadaPrayerTransaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('prayer')) {
      context.handle(
        _prayerMeta,
        prayer.isAcceptableOrUnknown(data['prayer']!, _prayerMeta),
      );
    } else if (isInserting) {
      context.missing(_prayerMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('missed_date')) {
      context.handle(
        _missedDateMeta,
        missedDate.isAcceptableOrUnknown(data['missed_date']!, _missedDateMeta),
      );
    }
    if (data.containsKey('reversal_of_id')) {
      context.handle(
        _reversalOfIdMeta,
        reversalOfId.isAcceptableOrUnknown(
          data['reversal_of_id']!,
          _reversalOfIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QadaPrayerTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QadaPrayerTransaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      prayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prayer'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      missedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}missed_date'],
      ),
      reversalOfId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reversal_of_id'],
      ),
    );
  }

  @override
  $QadaPrayerTransactionsTable createAlias(String alias) {
    return $QadaPrayerTransactionsTable(attachedDatabase, alias);
  }
}

class QadaPrayerTransaction extends DataClass
    implements Insertable<QadaPrayerTransaction> {
  final int id;
  final String prayer;
  final String kind;
  final int quantity;
  final DateTime recordedAt;
  final String timezone;
  final String? missedDate;
  final int? reversalOfId;
  const QadaPrayerTransaction({
    required this.id,
    required this.prayer,
    required this.kind,
    required this.quantity,
    required this.recordedAt,
    required this.timezone,
    this.missedDate,
    this.reversalOfId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['prayer'] = Variable<String>(prayer);
    map['kind'] = Variable<String>(kind);
    map['quantity'] = Variable<int>(quantity);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['timezone'] = Variable<String>(timezone);
    if (!nullToAbsent || missedDate != null) {
      map['missed_date'] = Variable<String>(missedDate);
    }
    if (!nullToAbsent || reversalOfId != null) {
      map['reversal_of_id'] = Variable<int>(reversalOfId);
    }
    return map;
  }

  QadaPrayerTransactionsCompanion toCompanion(bool nullToAbsent) {
    return QadaPrayerTransactionsCompanion(
      id: Value(id),
      prayer: Value(prayer),
      kind: Value(kind),
      quantity: Value(quantity),
      recordedAt: Value(recordedAt),
      timezone: Value(timezone),
      missedDate: missedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(missedDate),
      reversalOfId: reversalOfId == null && nullToAbsent
          ? const Value.absent()
          : Value(reversalOfId),
    );
  }

  factory QadaPrayerTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QadaPrayerTransaction(
      id: serializer.fromJson<int>(json['id']),
      prayer: serializer.fromJson<String>(json['prayer']),
      kind: serializer.fromJson<String>(json['kind']),
      quantity: serializer.fromJson<int>(json['quantity']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      timezone: serializer.fromJson<String>(json['timezone']),
      missedDate: serializer.fromJson<String?>(json['missedDate']),
      reversalOfId: serializer.fromJson<int?>(json['reversalOfId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'prayer': serializer.toJson<String>(prayer),
      'kind': serializer.toJson<String>(kind),
      'quantity': serializer.toJson<int>(quantity),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'timezone': serializer.toJson<String>(timezone),
      'missedDate': serializer.toJson<String?>(missedDate),
      'reversalOfId': serializer.toJson<int?>(reversalOfId),
    };
  }

  QadaPrayerTransaction copyWith({
    int? id,
    String? prayer,
    String? kind,
    int? quantity,
    DateTime? recordedAt,
    String? timezone,
    Value<String?> missedDate = const Value.absent(),
    Value<int?> reversalOfId = const Value.absent(),
  }) => QadaPrayerTransaction(
    id: id ?? this.id,
    prayer: prayer ?? this.prayer,
    kind: kind ?? this.kind,
    quantity: quantity ?? this.quantity,
    recordedAt: recordedAt ?? this.recordedAt,
    timezone: timezone ?? this.timezone,
    missedDate: missedDate.present ? missedDate.value : this.missedDate,
    reversalOfId: reversalOfId.present ? reversalOfId.value : this.reversalOfId,
  );
  QadaPrayerTransaction copyWithCompanion(
    QadaPrayerTransactionsCompanion data,
  ) {
    return QadaPrayerTransaction(
      id: data.id.present ? data.id.value : this.id,
      prayer: data.prayer.present ? data.prayer.value : this.prayer,
      kind: data.kind.present ? data.kind.value : this.kind,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      missedDate: data.missedDate.present
          ? data.missedDate.value
          : this.missedDate,
      reversalOfId: data.reversalOfId.present
          ? data.reversalOfId.value
          : this.reversalOfId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QadaPrayerTransaction(')
          ..write('id: $id, ')
          ..write('prayer: $prayer, ')
          ..write('kind: $kind, ')
          ..write('quantity: $quantity, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('timezone: $timezone, ')
          ..write('missedDate: $missedDate, ')
          ..write('reversalOfId: $reversalOfId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    prayer,
    kind,
    quantity,
    recordedAt,
    timezone,
    missedDate,
    reversalOfId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QadaPrayerTransaction &&
          other.id == this.id &&
          other.prayer == this.prayer &&
          other.kind == this.kind &&
          other.quantity == this.quantity &&
          other.recordedAt == this.recordedAt &&
          other.timezone == this.timezone &&
          other.missedDate == this.missedDate &&
          other.reversalOfId == this.reversalOfId);
}

class QadaPrayerTransactionsCompanion
    extends UpdateCompanion<QadaPrayerTransaction> {
  final Value<int> id;
  final Value<String> prayer;
  final Value<String> kind;
  final Value<int> quantity;
  final Value<DateTime> recordedAt;
  final Value<String> timezone;
  final Value<String?> missedDate;
  final Value<int?> reversalOfId;
  const QadaPrayerTransactionsCompanion({
    this.id = const Value.absent(),
    this.prayer = const Value.absent(),
    this.kind = const Value.absent(),
    this.quantity = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.timezone = const Value.absent(),
    this.missedDate = const Value.absent(),
    this.reversalOfId = const Value.absent(),
  });
  QadaPrayerTransactionsCompanion.insert({
    this.id = const Value.absent(),
    required String prayer,
    required String kind,
    required int quantity,
    required DateTime recordedAt,
    required String timezone,
    this.missedDate = const Value.absent(),
    this.reversalOfId = const Value.absent(),
  }) : prayer = Value(prayer),
       kind = Value(kind),
       quantity = Value(quantity),
       recordedAt = Value(recordedAt),
       timezone = Value(timezone);
  static Insertable<QadaPrayerTransaction> custom({
    Expression<int>? id,
    Expression<String>? prayer,
    Expression<String>? kind,
    Expression<int>? quantity,
    Expression<DateTime>? recordedAt,
    Expression<String>? timezone,
    Expression<String>? missedDate,
    Expression<int>? reversalOfId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (prayer != null) 'prayer': prayer,
      if (kind != null) 'kind': kind,
      if (quantity != null) 'quantity': quantity,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (timezone != null) 'timezone': timezone,
      if (missedDate != null) 'missed_date': missedDate,
      if (reversalOfId != null) 'reversal_of_id': reversalOfId,
    });
  }

  QadaPrayerTransactionsCompanion copyWith({
    Value<int>? id,
    Value<String>? prayer,
    Value<String>? kind,
    Value<int>? quantity,
    Value<DateTime>? recordedAt,
    Value<String>? timezone,
    Value<String?>? missedDate,
    Value<int?>? reversalOfId,
  }) {
    return QadaPrayerTransactionsCompanion(
      id: id ?? this.id,
      prayer: prayer ?? this.prayer,
      kind: kind ?? this.kind,
      quantity: quantity ?? this.quantity,
      recordedAt: recordedAt ?? this.recordedAt,
      timezone: timezone ?? this.timezone,
      missedDate: missedDate ?? this.missedDate,
      reversalOfId: reversalOfId ?? this.reversalOfId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (prayer.present) {
      map['prayer'] = Variable<String>(prayer.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (missedDate.present) {
      map['missed_date'] = Variable<String>(missedDate.value);
    }
    if (reversalOfId.present) {
      map['reversal_of_id'] = Variable<int>(reversalOfId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QadaPrayerTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('prayer: $prayer, ')
          ..write('kind: $kind, ')
          ..write('quantity: $quantity, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('timezone: $timezone, ')
          ..write('missedDate: $missedDate, ')
          ..write('reversalOfId: $reversalOfId')
          ..write(')'))
        .toString();
  }
}

class $FastingRecordsTable extends FastingRecords
    with TableInfo<$FastingRecordsTable, FastingRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FastingRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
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
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hijriYearMeta = const VerificationMeta(
    'hijriYear',
  );
  @override
  late final GeneratedColumn<int> hijriYear = GeneratedColumn<int>(
    'hijri_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hijriMonthMeta = const VerificationMeta(
    'hijriMonth',
  );
  @override
  late final GeneratedColumn<int> hijriMonth = GeneratedColumn<int>(
    'hijri_month',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hijriDayMeta = const VerificationMeta(
    'hijriDay',
  );
  @override
  late final GeneratedColumn<int> hijriDay = GeneratedColumn<int>(
    'hijri_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calendarSourceMeta = const VerificationMeta(
    'calendarSource',
  );
  @override
  late final GeneratedColumn<String> calendarSource = GeneratedColumn<String>(
    'calendar_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dateKey,
    status,
    hijriYear,
    hijriMonth,
    hijriDay,
    calendarSource,
    timezone,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fasting_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<FastingRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('hijri_year')) {
      context.handle(
        _hijriYearMeta,
        hijriYear.isAcceptableOrUnknown(data['hijri_year']!, _hijriYearMeta),
      );
    }
    if (data.containsKey('hijri_month')) {
      context.handle(
        _hijriMonthMeta,
        hijriMonth.isAcceptableOrUnknown(data['hijri_month']!, _hijriMonthMeta),
      );
    }
    if (data.containsKey('hijri_day')) {
      context.handle(
        _hijriDayMeta,
        hijriDay.isAcceptableOrUnknown(data['hijri_day']!, _hijriDayMeta),
      );
    }
    if (data.containsKey('calendar_source')) {
      context.handle(
        _calendarSourceMeta,
        calendarSource.isAcceptableOrUnknown(
          data['calendar_source']!,
          _calendarSourceMeta,
        ),
      );
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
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
  FastingRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FastingRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      hijriYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hijri_year'],
      ),
      hijriMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hijri_month'],
      ),
      hijriDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hijri_day'],
      ),
      calendarSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calendar_source'],
      ),
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $FastingRecordsTable createAlias(String alias) {
    return $FastingRecordsTable(attachedDatabase, alias);
  }
}

class FastingRecord extends DataClass implements Insertable<FastingRecord> {
  final int id;
  final String dateKey;
  final String status;
  final int? hijriYear;
  final int? hijriMonth;
  final int? hijriDay;
  final String? calendarSource;
  final String timezone;
  final DateTime createdAt;
  final DateTime updatedAt;
  const FastingRecord({
    required this.id,
    required this.dateKey,
    required this.status,
    this.hijriYear,
    this.hijriMonth,
    this.hijriDay,
    this.calendarSource,
    required this.timezone,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date_key'] = Variable<String>(dateKey);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || hijriYear != null) {
      map['hijri_year'] = Variable<int>(hijriYear);
    }
    if (!nullToAbsent || hijriMonth != null) {
      map['hijri_month'] = Variable<int>(hijriMonth);
    }
    if (!nullToAbsent || hijriDay != null) {
      map['hijri_day'] = Variable<int>(hijriDay);
    }
    if (!nullToAbsent || calendarSource != null) {
      map['calendar_source'] = Variable<String>(calendarSource);
    }
    map['timezone'] = Variable<String>(timezone);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  FastingRecordsCompanion toCompanion(bool nullToAbsent) {
    return FastingRecordsCompanion(
      id: Value(id),
      dateKey: Value(dateKey),
      status: Value(status),
      hijriYear: hijriYear == null && nullToAbsent
          ? const Value.absent()
          : Value(hijriYear),
      hijriMonth: hijriMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(hijriMonth),
      hijriDay: hijriDay == null && nullToAbsent
          ? const Value.absent()
          : Value(hijriDay),
      calendarSource: calendarSource == null && nullToAbsent
          ? const Value.absent()
          : Value(calendarSource),
      timezone: Value(timezone),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory FastingRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FastingRecord(
      id: serializer.fromJson<int>(json['id']),
      dateKey: serializer.fromJson<String>(json['dateKey']),
      status: serializer.fromJson<String>(json['status']),
      hijriYear: serializer.fromJson<int?>(json['hijriYear']),
      hijriMonth: serializer.fromJson<int?>(json['hijriMonth']),
      hijriDay: serializer.fromJson<int?>(json['hijriDay']),
      calendarSource: serializer.fromJson<String?>(json['calendarSource']),
      timezone: serializer.fromJson<String>(json['timezone']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dateKey': serializer.toJson<String>(dateKey),
      'status': serializer.toJson<String>(status),
      'hijriYear': serializer.toJson<int?>(hijriYear),
      'hijriMonth': serializer.toJson<int?>(hijriMonth),
      'hijriDay': serializer.toJson<int?>(hijriDay),
      'calendarSource': serializer.toJson<String?>(calendarSource),
      'timezone': serializer.toJson<String>(timezone),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  FastingRecord copyWith({
    int? id,
    String? dateKey,
    String? status,
    Value<int?> hijriYear = const Value.absent(),
    Value<int?> hijriMonth = const Value.absent(),
    Value<int?> hijriDay = const Value.absent(),
    Value<String?> calendarSource = const Value.absent(),
    String? timezone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => FastingRecord(
    id: id ?? this.id,
    dateKey: dateKey ?? this.dateKey,
    status: status ?? this.status,
    hijriYear: hijriYear.present ? hijriYear.value : this.hijriYear,
    hijriMonth: hijriMonth.present ? hijriMonth.value : this.hijriMonth,
    hijriDay: hijriDay.present ? hijriDay.value : this.hijriDay,
    calendarSource: calendarSource.present
        ? calendarSource.value
        : this.calendarSource,
    timezone: timezone ?? this.timezone,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  FastingRecord copyWithCompanion(FastingRecordsCompanion data) {
    return FastingRecord(
      id: data.id.present ? data.id.value : this.id,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      status: data.status.present ? data.status.value : this.status,
      hijriYear: data.hijriYear.present ? data.hijriYear.value : this.hijriYear,
      hijriMonth: data.hijriMonth.present
          ? data.hijriMonth.value
          : this.hijriMonth,
      hijriDay: data.hijriDay.present ? data.hijriDay.value : this.hijriDay,
      calendarSource: data.calendarSource.present
          ? data.calendarSource.value
          : this.calendarSource,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FastingRecord(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('status: $status, ')
          ..write('hijriYear: $hijriYear, ')
          ..write('hijriMonth: $hijriMonth, ')
          ..write('hijriDay: $hijriDay, ')
          ..write('calendarSource: $calendarSource, ')
          ..write('timezone: $timezone, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dateKey,
    status,
    hijriYear,
    hijriMonth,
    hijriDay,
    calendarSource,
    timezone,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FastingRecord &&
          other.id == this.id &&
          other.dateKey == this.dateKey &&
          other.status == this.status &&
          other.hijriYear == this.hijriYear &&
          other.hijriMonth == this.hijriMonth &&
          other.hijriDay == this.hijriDay &&
          other.calendarSource == this.calendarSource &&
          other.timezone == this.timezone &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class FastingRecordsCompanion extends UpdateCompanion<FastingRecord> {
  final Value<int> id;
  final Value<String> dateKey;
  final Value<String> status;
  final Value<int?> hijriYear;
  final Value<int?> hijriMonth;
  final Value<int?> hijriDay;
  final Value<String?> calendarSource;
  final Value<String> timezone;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const FastingRecordsCompanion({
    this.id = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.status = const Value.absent(),
    this.hijriYear = const Value.absent(),
    this.hijriMonth = const Value.absent(),
    this.hijriDay = const Value.absent(),
    this.calendarSource = const Value.absent(),
    this.timezone = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  FastingRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String dateKey,
    required String status,
    this.hijriYear = const Value.absent(),
    this.hijriMonth = const Value.absent(),
    this.hijriDay = const Value.absent(),
    this.calendarSource = const Value.absent(),
    required String timezone,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : dateKey = Value(dateKey),
       status = Value(status),
       timezone = Value(timezone),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<FastingRecord> custom({
    Expression<int>? id,
    Expression<String>? dateKey,
    Expression<String>? status,
    Expression<int>? hijriYear,
    Expression<int>? hijriMonth,
    Expression<int>? hijriDay,
    Expression<String>? calendarSource,
    Expression<String>? timezone,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dateKey != null) 'date_key': dateKey,
      if (status != null) 'status': status,
      if (hijriYear != null) 'hijri_year': hijriYear,
      if (hijriMonth != null) 'hijri_month': hijriMonth,
      if (hijriDay != null) 'hijri_day': hijriDay,
      if (calendarSource != null) 'calendar_source': calendarSource,
      if (timezone != null) 'timezone': timezone,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  FastingRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? dateKey,
    Value<String>? status,
    Value<int?>? hijriYear,
    Value<int?>? hijriMonth,
    Value<int?>? hijriDay,
    Value<String?>? calendarSource,
    Value<String>? timezone,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return FastingRecordsCompanion(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      status: status ?? this.status,
      hijriYear: hijriYear ?? this.hijriYear,
      hijriMonth: hijriMonth ?? this.hijriMonth,
      hijriDay: hijriDay ?? this.hijriDay,
      calendarSource: calendarSource ?? this.calendarSource,
      timezone: timezone ?? this.timezone,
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
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (hijriYear.present) {
      map['hijri_year'] = Variable<int>(hijriYear.value);
    }
    if (hijriMonth.present) {
      map['hijri_month'] = Variable<int>(hijriMonth.value);
    }
    if (hijriDay.present) {
      map['hijri_day'] = Variable<int>(hijriDay.value);
    }
    if (calendarSource.present) {
      map['calendar_source'] = Variable<String>(calendarSource.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FastingRecordsCompanion(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('status: $status, ')
          ..write('hijriYear: $hijriYear, ')
          ..write('hijriMonth: $hijriMonth, ')
          ..write('hijriDay: $hijriDay, ')
          ..write('calendarSource: $calendarSource, ')
          ..write('timezone: $timezone, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TimetableRecordsTable timetableRecords = $TimetableRecordsTable(
    this,
  );
  late final $TimetableDaysTable timetableDays = $TimetableDaysTable(this);
  late final $PrayerCompletionRecordsTable prayerCompletionRecords =
      $PrayerCompletionRecordsTable(this);
  late final $QadaPrayerTransactionsTable qadaPrayerTransactions =
      $QadaPrayerTransactionsTable(this);
  late final $FastingRecordsTable fastingRecords = $FastingRecordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    timetableRecords,
    timetableDays,
    prayerCompletionRecords,
    qadaPrayerTransactions,
    fastingRecords,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'timetable_records',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('timetable_days', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$TimetableRecordsTableCreateCompanionBuilder =
    TimetableRecordsCompanion Function({
      Value<int> id,
      required String countryCode,
      required String zoneKey,
      required int year,
      required String timezone,
      required String provider,
      required String authority,
      required String sourceUrl,
      required DateTime fetchedAt,
      required bool complete,
      required bool stale,
      required DateTime downloadedAt,
    });
typedef $$TimetableRecordsTableUpdateCompanionBuilder =
    TimetableRecordsCompanion Function({
      Value<int> id,
      Value<String> countryCode,
      Value<String> zoneKey,
      Value<int> year,
      Value<String> timezone,
      Value<String> provider,
      Value<String> authority,
      Value<String> sourceUrl,
      Value<DateTime> fetchedAt,
      Value<bool> complete,
      Value<bool> stale,
      Value<DateTime> downloadedAt,
    });

final class $$TimetableRecordsTableReferences
    extends
        BaseReferences<_$AppDatabase, $TimetableRecordsTable, TimetableRecord> {
  $$TimetableRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$TimetableDaysTable, List<TimetableDay>>
  _timetableDaysRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.timetableDays,
    aliasName: 'timetable_records__id__timetable_days__timetable_id',
  );

  $$TimetableDaysTableProcessedTableManager get timetableDaysRefs {
    final manager = $$TimetableDaysTableTableManager(
      $_db,
      $_db.timetableDays,
    ).filter((f) => f.timetableId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_timetableDaysRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TimetableRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $TimetableRecordsTable> {
  $$TimetableRecordsTableFilterComposer({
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

  ColumnFilters<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zoneKey => $composableBuilder(
    column: $table.zoneKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authority => $composableBuilder(
    column: $table.authority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get complete => $composableBuilder(
    column: $table.complete,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get stale => $composableBuilder(
    column: $table.stale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> timetableDaysRefs(
    Expression<bool> Function($$TimetableDaysTableFilterComposer f) f,
  ) {
    final $$TimetableDaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timetableDays,
      getReferencedColumn: (t) => t.timetableId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimetableDaysTableFilterComposer(
            $db: $db,
            $table: $db.timetableDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TimetableRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $TimetableRecordsTable> {
  $$TimetableRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zoneKey => $composableBuilder(
    column: $table.zoneKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authority => $composableBuilder(
    column: $table.authority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get complete => $composableBuilder(
    column: $table.complete,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get stale => $composableBuilder(
    column: $table.stale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TimetableRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TimetableRecordsTable> {
  $$TimetableRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get zoneKey =>
      $composableBuilder(column: $table.zoneKey, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<String> get authority =>
      $composableBuilder(column: $table.authority, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumn<bool> get complete =>
      $composableBuilder(column: $table.complete, builder: (column) => column);

  GeneratedColumn<bool> get stale =>
      $composableBuilder(column: $table.stale, builder: (column) => column);

  GeneratedColumn<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => column,
  );

  Expression<T> timetableDaysRefs<T extends Object>(
    Expression<T> Function($$TimetableDaysTableAnnotationComposer a) f,
  ) {
    final $$TimetableDaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timetableDays,
      getReferencedColumn: (t) => t.timetableId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimetableDaysTableAnnotationComposer(
            $db: $db,
            $table: $db.timetableDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TimetableRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TimetableRecordsTable,
          TimetableRecord,
          $$TimetableRecordsTableFilterComposer,
          $$TimetableRecordsTableOrderingComposer,
          $$TimetableRecordsTableAnnotationComposer,
          $$TimetableRecordsTableCreateCompanionBuilder,
          $$TimetableRecordsTableUpdateCompanionBuilder,
          (TimetableRecord, $$TimetableRecordsTableReferences),
          TimetableRecord,
          PrefetchHooks Function({bool timetableDaysRefs})
        > {
  $$TimetableRecordsTableTableManager(
    _$AppDatabase db,
    $TimetableRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimetableRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimetableRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TimetableRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> countryCode = const Value.absent(),
                Value<String> zoneKey = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<String> provider = const Value.absent(),
                Value<String> authority = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<bool> complete = const Value.absent(),
                Value<bool> stale = const Value.absent(),
                Value<DateTime> downloadedAt = const Value.absent(),
              }) => TimetableRecordsCompanion(
                id: id,
                countryCode: countryCode,
                zoneKey: zoneKey,
                year: year,
                timezone: timezone,
                provider: provider,
                authority: authority,
                sourceUrl: sourceUrl,
                fetchedAt: fetchedAt,
                complete: complete,
                stale: stale,
                downloadedAt: downloadedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String countryCode,
                required String zoneKey,
                required int year,
                required String timezone,
                required String provider,
                required String authority,
                required String sourceUrl,
                required DateTime fetchedAt,
                required bool complete,
                required bool stale,
                required DateTime downloadedAt,
              }) => TimetableRecordsCompanion.insert(
                id: id,
                countryCode: countryCode,
                zoneKey: zoneKey,
                year: year,
                timezone: timezone,
                provider: provider,
                authority: authority,
                sourceUrl: sourceUrl,
                fetchedAt: fetchedAt,
                complete: complete,
                stale: stale,
                downloadedAt: downloadedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TimetableRecordsTable, TimetableRecord>(table),
                  $$TimetableRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({timetableDaysRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (timetableDaysRefs) db.timetableDays,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (timetableDaysRefs)
                    await $_getPrefetchedDataByColumns<
                      TimetableRecord,
                      $TimetableRecordsTable,
                      TimetableDay,
                      $TimetableDaysTable
                    >(
                      currentTable: table,
                      referencedTable: $$TimetableRecordsTableReferences
                          ._timetableDaysRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TimetableRecordsTableReferences(
                            db,
                            table,
                            p0,
                          ).timetableDaysRefs,
                      currentColumn: 'id',
                      referencedColumn: 'timetable_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TimetableRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TimetableRecordsTable,
      TimetableRecord,
      $$TimetableRecordsTableFilterComposer,
      $$TimetableRecordsTableOrderingComposer,
      $$TimetableRecordsTableAnnotationComposer,
      $$TimetableRecordsTableCreateCompanionBuilder,
      $$TimetableRecordsTableUpdateCompanionBuilder,
      (TimetableRecord, $$TimetableRecordsTableReferences),
      TimetableRecord,
      PrefetchHooks Function({bool timetableDaysRefs})
    >;
typedef $$TimetableDaysTableCreateCompanionBuilder =
    TimetableDaysCompanion Function({
      required int timetableId,
      required String date,
      required int fajr,
      Value<int?> sunrise,
      required int dhuhr,
      required int asr,
      required int maghrib,
      required int isha,
      Value<int?> imsak,
      Value<int?> dhuha,
      Value<String?> hijriDate,
      Value<int> rowid,
    });
typedef $$TimetableDaysTableUpdateCompanionBuilder =
    TimetableDaysCompanion Function({
      Value<int> timetableId,
      Value<String> date,
      Value<int> fajr,
      Value<int?> sunrise,
      Value<int> dhuhr,
      Value<int> asr,
      Value<int> maghrib,
      Value<int> isha,
      Value<int?> imsak,
      Value<int?> dhuha,
      Value<String?> hijriDate,
      Value<int> rowid,
    });

final class $$TimetableDaysTableReferences
    extends BaseReferences<_$AppDatabase, $TimetableDaysTable, TimetableDay> {
  $$TimetableDaysTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TimetableRecordsTable _timetableIdTable(_$AppDatabase db) => db
      .timetableRecords
      .createAlias('timetable_days__timetable_id__timetable_records__id');

  $$TimetableRecordsTableProcessedTableManager get timetableId {
    final $_column = $_itemColumn<int>('timetable_id')!;

    final manager = $$TimetableRecordsTableTableManager(
      $_db,
      $_db.timetableRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_timetableIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TimetableDaysTableFilterComposer
    extends Composer<_$AppDatabase, $TimetableDaysTable> {
  $$TimetableDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fajr => $composableBuilder(
    column: $table.fajr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sunrise => $composableBuilder(
    column: $table.sunrise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dhuhr => $composableBuilder(
    column: $table.dhuhr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get asr => $composableBuilder(
    column: $table.asr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maghrib => $composableBuilder(
    column: $table.maghrib,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isha => $composableBuilder(
    column: $table.isha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get imsak => $composableBuilder(
    column: $table.imsak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dhuha => $composableBuilder(
    column: $table.dhuha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hijriDate => $composableBuilder(
    column: $table.hijriDate,
    builder: (column) => ColumnFilters(column),
  );

  $$TimetableRecordsTableFilterComposer get timetableId {
    final $$TimetableRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.timetableId,
      referencedTable: $db.timetableRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimetableRecordsTableFilterComposer(
            $db: $db,
            $table: $db.timetableRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimetableDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $TimetableDaysTable> {
  $$TimetableDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fajr => $composableBuilder(
    column: $table.fajr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sunrise => $composableBuilder(
    column: $table.sunrise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dhuhr => $composableBuilder(
    column: $table.dhuhr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get asr => $composableBuilder(
    column: $table.asr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maghrib => $composableBuilder(
    column: $table.maghrib,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isha => $composableBuilder(
    column: $table.isha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get imsak => $composableBuilder(
    column: $table.imsak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dhuha => $composableBuilder(
    column: $table.dhuha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hijriDate => $composableBuilder(
    column: $table.hijriDate,
    builder: (column) => ColumnOrderings(column),
  );

  $$TimetableRecordsTableOrderingComposer get timetableId {
    final $$TimetableRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.timetableId,
      referencedTable: $db.timetableRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimetableRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.timetableRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimetableDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $TimetableDaysTable> {
  $$TimetableDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get fajr =>
      $composableBuilder(column: $table.fajr, builder: (column) => column);

  GeneratedColumn<int> get sunrise =>
      $composableBuilder(column: $table.sunrise, builder: (column) => column);

  GeneratedColumn<int> get dhuhr =>
      $composableBuilder(column: $table.dhuhr, builder: (column) => column);

  GeneratedColumn<int> get asr =>
      $composableBuilder(column: $table.asr, builder: (column) => column);

  GeneratedColumn<int> get maghrib =>
      $composableBuilder(column: $table.maghrib, builder: (column) => column);

  GeneratedColumn<int> get isha =>
      $composableBuilder(column: $table.isha, builder: (column) => column);

  GeneratedColumn<int> get imsak =>
      $composableBuilder(column: $table.imsak, builder: (column) => column);

  GeneratedColumn<int> get dhuha =>
      $composableBuilder(column: $table.dhuha, builder: (column) => column);

  GeneratedColumn<String> get hijriDate =>
      $composableBuilder(column: $table.hijriDate, builder: (column) => column);

  $$TimetableRecordsTableAnnotationComposer get timetableId {
    final $$TimetableRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.timetableId,
      referencedTable: $db.timetableRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimetableRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.timetableRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimetableDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TimetableDaysTable,
          TimetableDay,
          $$TimetableDaysTableFilterComposer,
          $$TimetableDaysTableOrderingComposer,
          $$TimetableDaysTableAnnotationComposer,
          $$TimetableDaysTableCreateCompanionBuilder,
          $$TimetableDaysTableUpdateCompanionBuilder,
          (TimetableDay, $$TimetableDaysTableReferences),
          TimetableDay,
          PrefetchHooks Function({bool timetableId})
        > {
  $$TimetableDaysTableTableManager(_$AppDatabase db, $TimetableDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimetableDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimetableDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TimetableDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> timetableId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int> fajr = const Value.absent(),
                Value<int?> sunrise = const Value.absent(),
                Value<int> dhuhr = const Value.absent(),
                Value<int> asr = const Value.absent(),
                Value<int> maghrib = const Value.absent(),
                Value<int> isha = const Value.absent(),
                Value<int?> imsak = const Value.absent(),
                Value<int?> dhuha = const Value.absent(),
                Value<String?> hijriDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TimetableDaysCompanion(
                timetableId: timetableId,
                date: date,
                fajr: fajr,
                sunrise: sunrise,
                dhuhr: dhuhr,
                asr: asr,
                maghrib: maghrib,
                isha: isha,
                imsak: imsak,
                dhuha: dhuha,
                hijriDate: hijriDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int timetableId,
                required String date,
                required int fajr,
                Value<int?> sunrise = const Value.absent(),
                required int dhuhr,
                required int asr,
                required int maghrib,
                required int isha,
                Value<int?> imsak = const Value.absent(),
                Value<int?> dhuha = const Value.absent(),
                Value<String?> hijriDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TimetableDaysCompanion.insert(
                timetableId: timetableId,
                date: date,
                fajr: fajr,
                sunrise: sunrise,
                dhuhr: dhuhr,
                asr: asr,
                maghrib: maghrib,
                isha: isha,
                imsak: imsak,
                dhuha: dhuha,
                hijriDate: hijriDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TimetableDaysTable, TimetableDay>(table),
                  $$TimetableDaysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({timetableId = false}) {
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
                    if (timetableId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.timetableId,
                        referencedTable: $$TimetableDaysTableReferences
                            ._timetableIdTable(db),
                        referencedColumn: $$TimetableDaysTableReferences
                            ._timetableIdTable(db)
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

typedef $$TimetableDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TimetableDaysTable,
      TimetableDay,
      $$TimetableDaysTableFilterComposer,
      $$TimetableDaysTableOrderingComposer,
      $$TimetableDaysTableAnnotationComposer,
      $$TimetableDaysTableCreateCompanionBuilder,
      $$TimetableDaysTableUpdateCompanionBuilder,
      (TimetableDay, $$TimetableDaysTableReferences),
      TimetableDay,
      PrefetchHooks Function({bool timetableId})
    >;
typedef $$PrayerCompletionRecordsTableCreateCompanionBuilder =
    PrayerCompletionRecordsCompanion Function({
      Value<int> id,
      required String dateKey,
      required String prayer,
      required DateTime completedAt,
      required String timezone,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$PrayerCompletionRecordsTableUpdateCompanionBuilder =
    PrayerCompletionRecordsCompanion Function({
      Value<int> id,
      Value<String> dateKey,
      Value<String> prayer,
      Value<DateTime> completedAt,
      Value<String> timezone,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$PrayerCompletionRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $PrayerCompletionRecordsTable> {
  $$PrayerCompletionRecordsTableFilterComposer({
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

  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PrayerCompletionRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $PrayerCompletionRecordsTable> {
  $$PrayerCompletionRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PrayerCompletionRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrayerCompletionRecordsTable> {
  $$PrayerCompletionRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<String> get prayer =>
      $composableBuilder(column: $table.prayer, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PrayerCompletionRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrayerCompletionRecordsTable,
          PrayerCompletionRecord,
          $$PrayerCompletionRecordsTableFilterComposer,
          $$PrayerCompletionRecordsTableOrderingComposer,
          $$PrayerCompletionRecordsTableAnnotationComposer,
          $$PrayerCompletionRecordsTableCreateCompanionBuilder,
          $$PrayerCompletionRecordsTableUpdateCompanionBuilder,
          (
            PrayerCompletionRecord,
            BaseReferences<
              _$AppDatabase,
              $PrayerCompletionRecordsTable,
              PrayerCompletionRecord
            >,
          ),
          PrayerCompletionRecord,
          PrefetchHooks Function()
        > {
  $$PrayerCompletionRecordsTableTableManager(
    _$AppDatabase db,
    $PrayerCompletionRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrayerCompletionRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PrayerCompletionRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PrayerCompletionRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> dateKey = const Value.absent(),
                Value<String> prayer = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PrayerCompletionRecordsCompanion(
                id: id,
                dateKey: dateKey,
                prayer: prayer,
                completedAt: completedAt,
                timezone: timezone,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String dateKey,
                required String prayer,
                required DateTime completedAt,
                required String timezone,
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => PrayerCompletionRecordsCompanion.insert(
                id: id,
                dateKey: dateKey,
                prayer: prayer,
                completedAt: completedAt,
                timezone: timezone,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PrayerCompletionRecordsTable,
                    PrayerCompletionRecord
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PrayerCompletionRecordsTable,
                    PrayerCompletionRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PrayerCompletionRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrayerCompletionRecordsTable,
      PrayerCompletionRecord,
      $$PrayerCompletionRecordsTableFilterComposer,
      $$PrayerCompletionRecordsTableOrderingComposer,
      $$PrayerCompletionRecordsTableAnnotationComposer,
      $$PrayerCompletionRecordsTableCreateCompanionBuilder,
      $$PrayerCompletionRecordsTableUpdateCompanionBuilder,
      (
        PrayerCompletionRecord,
        BaseReferences<
          _$AppDatabase,
          $PrayerCompletionRecordsTable,
          PrayerCompletionRecord
        >,
      ),
      PrayerCompletionRecord,
      PrefetchHooks Function()
    >;
typedef $$QadaPrayerTransactionsTableCreateCompanionBuilder =
    QadaPrayerTransactionsCompanion Function({
      Value<int> id,
      required String prayer,
      required String kind,
      required int quantity,
      required DateTime recordedAt,
      required String timezone,
      Value<String?> missedDate,
      Value<int?> reversalOfId,
    });
typedef $$QadaPrayerTransactionsTableUpdateCompanionBuilder =
    QadaPrayerTransactionsCompanion Function({
      Value<int> id,
      Value<String> prayer,
      Value<String> kind,
      Value<int> quantity,
      Value<DateTime> recordedAt,
      Value<String> timezone,
      Value<String?> missedDate,
      Value<int?> reversalOfId,
    });

final class $$QadaPrayerTransactionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $QadaPrayerTransactionsTable,
          QadaPrayerTransaction
        > {
  $$QadaPrayerTransactionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $QadaPrayerTransactionsTable _reversalOfIdTable(
    _$AppDatabase db,
  ) => db.qadaPrayerTransactions.createAlias(
    'qada_prayer_transactions__reversal_of_id__qada_prayer_transactions__id',
  );

  $$QadaPrayerTransactionsTableProcessedTableManager? get reversalOfId {
    final $_column = $_itemColumn<int>('reversal_of_id');
    if ($_column == null) return null;
    final manager = $$QadaPrayerTransactionsTableTableManager(
      $_db,
      $_db.qadaPrayerTransactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reversalOfIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$QadaPrayerTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $QadaPrayerTransactionsTable> {
  $$QadaPrayerTransactionsTableFilterComposer({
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

  ColumnFilters<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get missedDate => $composableBuilder(
    column: $table.missedDate,
    builder: (column) => ColumnFilters(column),
  );

  $$QadaPrayerTransactionsTableFilterComposer get reversalOfId {
    final $$QadaPrayerTransactionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.reversalOfId,
          referencedTable: $db.qadaPrayerTransactions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$QadaPrayerTransactionsTableFilterComposer(
                $db: $db,
                $table: $db.qadaPrayerTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$QadaPrayerTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $QadaPrayerTransactionsTable> {
  $$QadaPrayerTransactionsTableOrderingComposer({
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

  ColumnOrderings<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get missedDate => $composableBuilder(
    column: $table.missedDate,
    builder: (column) => ColumnOrderings(column),
  );

  $$QadaPrayerTransactionsTableOrderingComposer get reversalOfId {
    final $$QadaPrayerTransactionsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.reversalOfId,
          referencedTable: $db.qadaPrayerTransactions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$QadaPrayerTransactionsTableOrderingComposer(
                $db: $db,
                $table: $db.qadaPrayerTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$QadaPrayerTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QadaPrayerTransactionsTable> {
  $$QadaPrayerTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get prayer =>
      $composableBuilder(column: $table.prayer, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get missedDate => $composableBuilder(
    column: $table.missedDate,
    builder: (column) => column,
  );

  $$QadaPrayerTransactionsTableAnnotationComposer get reversalOfId {
    final $$QadaPrayerTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.reversalOfId,
          referencedTable: $db.qadaPrayerTransactions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$QadaPrayerTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.qadaPrayerTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$QadaPrayerTransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QadaPrayerTransactionsTable,
          QadaPrayerTransaction,
          $$QadaPrayerTransactionsTableFilterComposer,
          $$QadaPrayerTransactionsTableOrderingComposer,
          $$QadaPrayerTransactionsTableAnnotationComposer,
          $$QadaPrayerTransactionsTableCreateCompanionBuilder,
          $$QadaPrayerTransactionsTableUpdateCompanionBuilder,
          (QadaPrayerTransaction, $$QadaPrayerTransactionsTableReferences),
          QadaPrayerTransaction,
          PrefetchHooks Function({bool reversalOfId})
        > {
  $$QadaPrayerTransactionsTableTableManager(
    _$AppDatabase db,
    $QadaPrayerTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QadaPrayerTransactionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$QadaPrayerTransactionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$QadaPrayerTransactionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> prayer = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<String?> missedDate = const Value.absent(),
                Value<int?> reversalOfId = const Value.absent(),
              }) => QadaPrayerTransactionsCompanion(
                id: id,
                prayer: prayer,
                kind: kind,
                quantity: quantity,
                recordedAt: recordedAt,
                timezone: timezone,
                missedDate: missedDate,
                reversalOfId: reversalOfId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String prayer,
                required String kind,
                required int quantity,
                required DateTime recordedAt,
                required String timezone,
                Value<String?> missedDate = const Value.absent(),
                Value<int?> reversalOfId = const Value.absent(),
              }) => QadaPrayerTransactionsCompanion.insert(
                id: id,
                prayer: prayer,
                kind: kind,
                quantity: quantity,
                recordedAt: recordedAt,
                timezone: timezone,
                missedDate: missedDate,
                reversalOfId: reversalOfId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $QadaPrayerTransactionsTable,
                    QadaPrayerTransaction
                  >(table),
                  $$QadaPrayerTransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({reversalOfId = false}) {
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
                    if (reversalOfId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.reversalOfId,
                        referencedTable: $$QadaPrayerTransactionsTableReferences
                            ._reversalOfIdTable(db),
                        referencedColumn:
                            $$QadaPrayerTransactionsTableReferences
                                ._reversalOfIdTable(db)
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

typedef $$QadaPrayerTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QadaPrayerTransactionsTable,
      QadaPrayerTransaction,
      $$QadaPrayerTransactionsTableFilterComposer,
      $$QadaPrayerTransactionsTableOrderingComposer,
      $$QadaPrayerTransactionsTableAnnotationComposer,
      $$QadaPrayerTransactionsTableCreateCompanionBuilder,
      $$QadaPrayerTransactionsTableUpdateCompanionBuilder,
      (QadaPrayerTransaction, $$QadaPrayerTransactionsTableReferences),
      QadaPrayerTransaction,
      PrefetchHooks Function({bool reversalOfId})
    >;
typedef $$FastingRecordsTableCreateCompanionBuilder =
    FastingRecordsCompanion Function({
      Value<int> id,
      required String dateKey,
      required String status,
      Value<int?> hijriYear,
      Value<int?> hijriMonth,
      Value<int?> hijriDay,
      Value<String?> calendarSource,
      required String timezone,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$FastingRecordsTableUpdateCompanionBuilder =
    FastingRecordsCompanion Function({
      Value<int> id,
      Value<String> dateKey,
      Value<String> status,
      Value<int?> hijriYear,
      Value<int?> hijriMonth,
      Value<int?> hijriDay,
      Value<String?> calendarSource,
      Value<String> timezone,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$FastingRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $FastingRecordsTable> {
  $$FastingRecordsTableFilterComposer({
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

  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hijriYear => $composableBuilder(
    column: $table.hijriYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hijriMonth => $composableBuilder(
    column: $table.hijriMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hijriDay => $composableBuilder(
    column: $table.hijriDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get calendarSource => $composableBuilder(
    column: $table.calendarSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FastingRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $FastingRecordsTable> {
  $$FastingRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hijriYear => $composableBuilder(
    column: $table.hijriYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hijriMonth => $composableBuilder(
    column: $table.hijriMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hijriDay => $composableBuilder(
    column: $table.hijriDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calendarSource => $composableBuilder(
    column: $table.calendarSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FastingRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FastingRecordsTable> {
  $$FastingRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get hijriYear =>
      $composableBuilder(column: $table.hijriYear, builder: (column) => column);

  GeneratedColumn<int> get hijriMonth => $composableBuilder(
    column: $table.hijriMonth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hijriDay =>
      $composableBuilder(column: $table.hijriDay, builder: (column) => column);

  GeneratedColumn<String> get calendarSource => $composableBuilder(
    column: $table.calendarSource,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$FastingRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FastingRecordsTable,
          FastingRecord,
          $$FastingRecordsTableFilterComposer,
          $$FastingRecordsTableOrderingComposer,
          $$FastingRecordsTableAnnotationComposer,
          $$FastingRecordsTableCreateCompanionBuilder,
          $$FastingRecordsTableUpdateCompanionBuilder,
          (
            FastingRecord,
            BaseReferences<_$AppDatabase, $FastingRecordsTable, FastingRecord>,
          ),
          FastingRecord,
          PrefetchHooks Function()
        > {
  $$FastingRecordsTableTableManager(
    _$AppDatabase db,
    $FastingRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FastingRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FastingRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FastingRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> dateKey = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> hijriYear = const Value.absent(),
                Value<int?> hijriMonth = const Value.absent(),
                Value<int?> hijriDay = const Value.absent(),
                Value<String?> calendarSource = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => FastingRecordsCompanion(
                id: id,
                dateKey: dateKey,
                status: status,
                hijriYear: hijriYear,
                hijriMonth: hijriMonth,
                hijriDay: hijriDay,
                calendarSource: calendarSource,
                timezone: timezone,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String dateKey,
                required String status,
                Value<int?> hijriYear = const Value.absent(),
                Value<int?> hijriMonth = const Value.absent(),
                Value<int?> hijriDay = const Value.absent(),
                Value<String?> calendarSource = const Value.absent(),
                required String timezone,
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => FastingRecordsCompanion.insert(
                id: id,
                dateKey: dateKey,
                status: status,
                hijriYear: hijriYear,
                hijriMonth: hijriMonth,
                hijriDay: hijriDay,
                calendarSource: calendarSource,
                timezone: timezone,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FastingRecordsTable, FastingRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FastingRecordsTable,
                    FastingRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FastingRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FastingRecordsTable,
      FastingRecord,
      $$FastingRecordsTableFilterComposer,
      $$FastingRecordsTableOrderingComposer,
      $$FastingRecordsTableAnnotationComposer,
      $$FastingRecordsTableCreateCompanionBuilder,
      $$FastingRecordsTableUpdateCompanionBuilder,
      (
        FastingRecord,
        BaseReferences<_$AppDatabase, $FastingRecordsTable, FastingRecord>,
      ),
      FastingRecord,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TimetableRecordsTableTableManager get timetableRecords =>
      $$TimetableRecordsTableTableManager(_db, _db.timetableRecords);
  $$TimetableDaysTableTableManager get timetableDays =>
      $$TimetableDaysTableTableManager(_db, _db.timetableDays);
  $$PrayerCompletionRecordsTableTableManager get prayerCompletionRecords =>
      $$PrayerCompletionRecordsTableTableManager(
        _db,
        _db.prayerCompletionRecords,
      );
  $$QadaPrayerTransactionsTableTableManager get qadaPrayerTransactions =>
      $$QadaPrayerTransactionsTableTableManager(
        _db,
        _db.qadaPrayerTransactions,
      );
  $$FastingRecordsTableTableManager get fastingRecords =>
      $$FastingRecordsTableTableManager(_db, _db.fastingRecords);
}
