// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $WebTableTable extends WebTable
    with TableInfo<$WebTableTable, WebTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WebTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4().toString(),
  );
  static const VerificationMeta _blueprintMeta = const VerificationMeta(
    'blueprint',
  );
  @override
  late final GeneratedColumn<String> blueprint = GeneratedColumn<String>(
    'blueprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _envMeta = const VerificationMeta('env');
  @override
  late final GeneratedColumn<String> env = GeneratedColumn<String>(
    'env',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _faviconMeta = const VerificationMeta(
    'favicon',
  );
  @override
  late final GeneratedColumn<Uint8List> favicon = GeneratedColumn<Uint8List>(
    'favicon',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
    clientDefault: () => Uint8List.fromList([]),
  );
  static const VerificationMeta _lastOpenMeta = const VerificationMeta(
    'lastOpen',
  );
  @override
  late final GeneratedColumn<int> lastOpen = GeneratedColumn<int>(
    'last_open',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: currentTimestampMillis,
  );
  static const VerificationMeta _settingsMeta = const VerificationMeta(
    'settings',
  );
  @override
  late final GeneratedColumn<String> settings = GeneratedColumn<String>(
    'settings',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => '{}',
  );
  static const VerificationMeta _loginCookiesMeta = const VerificationMeta(
    'loginCookies',
  );
  @override
  late final GeneratedColumn<String> loginCookies = GeneratedColumn<String>(
    'login_cookies',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    blueprint,
    env,
    favicon,
    lastOpen,
    settings,
    loginCookies,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'web_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<WebTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('blueprint')) {
      context.handle(
        _blueprintMeta,
        blueprint.isAcceptableOrUnknown(data['blueprint']!, _blueprintMeta),
      );
    } else if (isInserting) {
      context.missing(_blueprintMeta);
    }
    if (data.containsKey('env')) {
      context.handle(
        _envMeta,
        env.isAcceptableOrUnknown(data['env']!, _envMeta),
      );
    } else if (isInserting) {
      context.missing(_envMeta);
    }
    if (data.containsKey('favicon')) {
      context.handle(
        _faviconMeta,
        favicon.isAcceptableOrUnknown(data['favicon']!, _faviconMeta),
      );
    }
    if (data.containsKey('last_open')) {
      context.handle(
        _lastOpenMeta,
        lastOpen.isAcceptableOrUnknown(data['last_open']!, _lastOpenMeta),
      );
    }
    if (data.containsKey('settings')) {
      context.handle(
        _settingsMeta,
        settings.isAcceptableOrUnknown(data['settings']!, _settingsMeta),
      );
    }
    if (data.containsKey('login_cookies')) {
      context.handle(
        _loginCookiesMeta,
        loginCookies.isAcceptableOrUnknown(
          data['login_cookies']!,
          _loginCookiesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WebTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WebTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      blueprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blueprint'],
      )!,
      env: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}env'],
      )!,
      favicon: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}favicon'],
      )!,
      lastOpen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_open'],
      )!,
      settings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings'],
      )!,
      loginCookies: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}login_cookies'],
      )!,
    );
  }

  @override
  $WebTableTable createAlias(String alias) {
    return $WebTableTable(attachedDatabase, alias);
  }
}

class WebTableData extends DataClass implements Insertable<WebTableData> {
  final int id;
  final String uuid;
  final String blueprint;
  final String env;
  final Uint8List favicon;
  final int lastOpen;

  /// 站点级设置覆盖。JSON 缺字段表示跟随全局。
  final String settings;
  final String loginCookies;
  const WebTableData({
    required this.id,
    required this.uuid,
    required this.blueprint,
    required this.env,
    required this.favicon,
    required this.lastOpen,
    required this.settings,
    required this.loginCookies,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['blueprint'] = Variable<String>(blueprint);
    map['env'] = Variable<String>(env);
    map['favicon'] = Variable<Uint8List>(favicon);
    map['last_open'] = Variable<int>(lastOpen);
    map['settings'] = Variable<String>(settings);
    map['login_cookies'] = Variable<String>(loginCookies);
    return map;
  }

  WebTableCompanion toCompanion(bool nullToAbsent) {
    return WebTableCompanion(
      id: Value(id),
      uuid: Value(uuid),
      blueprint: Value(blueprint),
      env: Value(env),
      favicon: Value(favicon),
      lastOpen: Value(lastOpen),
      settings: Value(settings),
      loginCookies: Value(loginCookies),
    );
  }

  factory WebTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WebTableData(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      blueprint: serializer.fromJson<String>(json['blueprint']),
      env: serializer.fromJson<String>(json['env']),
      favicon: serializer.fromJson<Uint8List>(json['favicon']),
      lastOpen: serializer.fromJson<int>(json['lastOpen']),
      settings: serializer.fromJson<String>(json['settings']),
      loginCookies: serializer.fromJson<String>(json['loginCookies']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'blueprint': serializer.toJson<String>(blueprint),
      'env': serializer.toJson<String>(env),
      'favicon': serializer.toJson<Uint8List>(favicon),
      'lastOpen': serializer.toJson<int>(lastOpen),
      'settings': serializer.toJson<String>(settings),
      'loginCookies': serializer.toJson<String>(loginCookies),
    };
  }

  WebTableData copyWith({
    int? id,
    String? uuid,
    String? blueprint,
    String? env,
    Uint8List? favicon,
    int? lastOpen,
    String? settings,
    String? loginCookies,
  }) => WebTableData(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    blueprint: blueprint ?? this.blueprint,
    env: env ?? this.env,
    favicon: favicon ?? this.favicon,
    lastOpen: lastOpen ?? this.lastOpen,
    settings: settings ?? this.settings,
    loginCookies: loginCookies ?? this.loginCookies,
  );
  WebTableData copyWithCompanion(WebTableCompanion data) {
    return WebTableData(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      blueprint: data.blueprint.present ? data.blueprint.value : this.blueprint,
      env: data.env.present ? data.env.value : this.env,
      favicon: data.favicon.present ? data.favicon.value : this.favicon,
      lastOpen: data.lastOpen.present ? data.lastOpen.value : this.lastOpen,
      settings: data.settings.present ? data.settings.value : this.settings,
      loginCookies: data.loginCookies.present
          ? data.loginCookies.value
          : this.loginCookies,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WebTableData(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('blueprint: $blueprint, ')
          ..write('env: $env, ')
          ..write('favicon: $favicon, ')
          ..write('lastOpen: $lastOpen, ')
          ..write('settings: $settings, ')
          ..write('loginCookies: $loginCookies')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    blueprint,
    env,
    $driftBlobEquality.hash(favicon),
    lastOpen,
    settings,
    loginCookies,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WebTableData &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.blueprint == this.blueprint &&
          other.env == this.env &&
          $driftBlobEquality.equals(other.favicon, this.favicon) &&
          other.lastOpen == this.lastOpen &&
          other.settings == this.settings &&
          other.loginCookies == this.loginCookies);
}

class WebTableCompanion extends UpdateCompanion<WebTableData> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> blueprint;
  final Value<String> env;
  final Value<Uint8List> favicon;
  final Value<int> lastOpen;
  final Value<String> settings;
  final Value<String> loginCookies;
  const WebTableCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.blueprint = const Value.absent(),
    this.env = const Value.absent(),
    this.favicon = const Value.absent(),
    this.lastOpen = const Value.absent(),
    this.settings = const Value.absent(),
    this.loginCookies = const Value.absent(),
  });
  WebTableCompanion.insert({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    required String blueprint,
    required String env,
    this.favicon = const Value.absent(),
    this.lastOpen = const Value.absent(),
    this.settings = const Value.absent(),
    this.loginCookies = const Value.absent(),
  }) : blueprint = Value(blueprint),
       env = Value(env);
  static Insertable<WebTableData> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? blueprint,
    Expression<String>? env,
    Expression<Uint8List>? favicon,
    Expression<int>? lastOpen,
    Expression<String>? settings,
    Expression<String>? loginCookies,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (blueprint != null) 'blueprint': blueprint,
      if (env != null) 'env': env,
      if (favicon != null) 'favicon': favicon,
      if (lastOpen != null) 'last_open': lastOpen,
      if (settings != null) 'settings': settings,
      if (loginCookies != null) 'login_cookies': loginCookies,
    });
  }

  WebTableCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? blueprint,
    Value<String>? env,
    Value<Uint8List>? favicon,
    Value<int>? lastOpen,
    Value<String>? settings,
    Value<String>? loginCookies,
  }) {
    return WebTableCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      blueprint: blueprint ?? this.blueprint,
      env: env ?? this.env,
      favicon: favicon ?? this.favicon,
      lastOpen: lastOpen ?? this.lastOpen,
      settings: settings ?? this.settings,
      loginCookies: loginCookies ?? this.loginCookies,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (blueprint.present) {
      map['blueprint'] = Variable<String>(blueprint.value);
    }
    if (env.present) {
      map['env'] = Variable<String>(env.value);
    }
    if (favicon.present) {
      map['favicon'] = Variable<Uint8List>(favicon.value);
    }
    if (lastOpen.present) {
      map['last_open'] = Variable<int>(lastOpen.value);
    }
    if (settings.present) {
      map['settings'] = Variable<String>(settings.value);
    }
    if (loginCookies.present) {
      map['login_cookies'] = Variable<String>(loginCookies.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WebTableCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('blueprint: $blueprint, ')
          ..write('env: $env, ')
          ..write('favicon: $favicon, ')
          ..write('lastOpen: $lastOpen, ')
          ..write('settings: $settings, ')
          ..write('loginCookies: $loginCookies')
          ..write(')'))
        .toString();
  }
}

class $ReaderHistoryTableTable extends ReaderHistoryTable
    with TableInfo<$ReaderHistoryTableTable, ReaderHistoryTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReaderHistoryTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idCodeMeta = const VerificationMeta('idCode');
  @override
  late final GeneratedColumn<String> idCode = GeneratedColumn<String>(
    'id_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageIndexMeta = const VerificationMeta(
    'pageIndex',
  );
  @override
  late final GeneratedColumn<int> pageIndex = GeneratedColumn<int>(
    'page_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, uuid, idCode, pageIndex];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reader_history_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReaderHistoryTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('id_code')) {
      context.handle(
        _idCodeMeta,
        idCode.isAcceptableOrUnknown(data['id_code']!, _idCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_idCodeMeta);
    }
    if (data.containsKey('page_index')) {
      context.handle(
        _pageIndexMeta,
        pageIndex.isAcceptableOrUnknown(data['page_index']!, _pageIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_pageIndexMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReaderHistoryTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReaderHistoryTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      idCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_code'],
      )!,
      pageIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_index'],
      )!,
    );
  }

  @override
  $ReaderHistoryTableTable createAlias(String alias) {
    return $ReaderHistoryTableTable(attachedDatabase, alias);
  }
}

class ReaderHistoryTableData extends DataClass
    implements Insertable<ReaderHistoryTableData> {
  final int id;
  final String uuid;
  final String idCode;
  final int pageIndex;
  const ReaderHistoryTableData({
    required this.id,
    required this.uuid,
    required this.idCode,
    required this.pageIndex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['id_code'] = Variable<String>(idCode);
    map['page_index'] = Variable<int>(pageIndex);
    return map;
  }

  ReaderHistoryTableCompanion toCompanion(bool nullToAbsent) {
    return ReaderHistoryTableCompanion(
      id: Value(id),
      uuid: Value(uuid),
      idCode: Value(idCode),
      pageIndex: Value(pageIndex),
    );
  }

  factory ReaderHistoryTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReaderHistoryTableData(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      idCode: serializer.fromJson<String>(json['idCode']),
      pageIndex: serializer.fromJson<int>(json['pageIndex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'idCode': serializer.toJson<String>(idCode),
      'pageIndex': serializer.toJson<int>(pageIndex),
    };
  }

  ReaderHistoryTableData copyWith({
    int? id,
    String? uuid,
    String? idCode,
    int? pageIndex,
  }) => ReaderHistoryTableData(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    idCode: idCode ?? this.idCode,
    pageIndex: pageIndex ?? this.pageIndex,
  );
  ReaderHistoryTableData copyWithCompanion(ReaderHistoryTableCompanion data) {
    return ReaderHistoryTableData(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      idCode: data.idCode.present ? data.idCode.value : this.idCode,
      pageIndex: data.pageIndex.present ? data.pageIndex.value : this.pageIndex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReaderHistoryTableData(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('idCode: $idCode, ')
          ..write('pageIndex: $pageIndex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, uuid, idCode, pageIndex);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReaderHistoryTableData &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.idCode == this.idCode &&
          other.pageIndex == this.pageIndex);
}

class ReaderHistoryTableCompanion
    extends UpdateCompanion<ReaderHistoryTableData> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> idCode;
  final Value<int> pageIndex;
  const ReaderHistoryTableCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.idCode = const Value.absent(),
    this.pageIndex = const Value.absent(),
  });
  ReaderHistoryTableCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String idCode,
    required int pageIndex,
  }) : uuid = Value(uuid),
       idCode = Value(idCode),
       pageIndex = Value(pageIndex);
  static Insertable<ReaderHistoryTableData> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? idCode,
    Expression<int>? pageIndex,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (idCode != null) 'id_code': idCode,
      if (pageIndex != null) 'page_index': pageIndex,
    });
  }

  ReaderHistoryTableCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? idCode,
    Value<int>? pageIndex,
  }) {
    return ReaderHistoryTableCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      idCode: idCode ?? this.idCode,
      pageIndex: pageIndex ?? this.pageIndex,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (idCode.present) {
      map['id_code'] = Variable<String>(idCode.value);
    }
    if (pageIndex.present) {
      map['page_index'] = Variable<int>(pageIndex.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReaderHistoryTableCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('idCode: $idCode, ')
          ..write('pageIndex: $pageIndex')
          ..write(')'))
        .toString();
  }
}

class $CookieJarTableTable extends CookieJarTable
    with TableInfo<$CookieJarTableTable, CookieJarTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CookieJarTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _webUuidMeta = const VerificationMeta(
    'webUuid',
  );
  @override
  late final GeneratedColumn<String> webUuid = GeneratedColumn<String>(
    'web_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [webUuid, key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cookie_jar_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<CookieJarTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('web_uuid')) {
      context.handle(
        _webUuidMeta,
        webUuid.isAcceptableOrUnknown(data['web_uuid']!, _webUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_webUuidMeta);
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {webUuid, key};
  @override
  CookieJarTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CookieJarTableData(
      webUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}web_uuid'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $CookieJarTableTable createAlias(String alias) {
    return $CookieJarTableTable(attachedDatabase, alias);
  }
}

class CookieJarTableData extends DataClass
    implements Insertable<CookieJarTableData> {
  final String webUuid;
  final String key;
  final String value;
  const CookieJarTableData({
    required this.webUuid,
    required this.key,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['web_uuid'] = Variable<String>(webUuid);
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  CookieJarTableCompanion toCompanion(bool nullToAbsent) {
    return CookieJarTableCompanion(
      webUuid: Value(webUuid),
      key: Value(key),
      value: Value(value),
    );
  }

  factory CookieJarTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CookieJarTableData(
      webUuid: serializer.fromJson<String>(json['webUuid']),
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'webUuid': serializer.toJson<String>(webUuid),
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  CookieJarTableData copyWith({String? webUuid, String? key, String? value}) =>
      CookieJarTableData(
        webUuid: webUuid ?? this.webUuid,
        key: key ?? this.key,
        value: value ?? this.value,
      );
  CookieJarTableData copyWithCompanion(CookieJarTableCompanion data) {
    return CookieJarTableData(
      webUuid: data.webUuid.present ? data.webUuid.value : this.webUuid,
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CookieJarTableData(')
          ..write('webUuid: $webUuid, ')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(webUuid, key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CookieJarTableData &&
          other.webUuid == this.webUuid &&
          other.key == this.key &&
          other.value == this.value);
}

class CookieJarTableCompanion extends UpdateCompanion<CookieJarTableData> {
  final Value<String> webUuid;
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const CookieJarTableCompanion({
    this.webUuid = const Value.absent(),
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CookieJarTableCompanion.insert({
    required String webUuid,
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : webUuid = Value(webUuid),
       key = Value(key),
       value = Value(value);
  static Insertable<CookieJarTableData> custom({
    Expression<String>? webUuid,
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (webUuid != null) 'web_uuid': webUuid,
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CookieJarTableCompanion copyWith({
    Value<String>? webUuid,
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return CookieJarTableCompanion(
      webUuid: webUuid ?? this.webUuid,
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (webUuid.present) {
      map['web_uuid'] = Variable<String>(webUuid.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CookieJarTableCompanion(')
          ..write('webUuid: $webUuid, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OfflineCacheTableTable extends OfflineCacheTable
    with TableInfo<$OfflineCacheTableTable, OfflineTask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineCacheTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _siteUuidMeta = const VerificationMeta(
    'siteUuid',
  );
  @override
  late final GeneratedColumn<String> siteUuid = GeneratedColumn<String>(
    'site_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _siteNameMeta = const VerificationMeta(
    'siteName',
  );
  @override
  late final GeneratedColumn<String> siteName = GeneratedColumn<String>(
    'site_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _identityMeta = const VerificationMeta(
    'identity',
  );
  @override
  late final GeneratedColumn<String> identity = GeneratedColumn<String>(
    'identity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qualityMeta = const VerificationMeta(
    'quality',
  );
  @override
  late final GeneratedColumn<String> quality = GeneratedColumn<String>(
    'quality',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayModeMeta = const VerificationMeta(
    'displayMode',
  );
  @override
  late final GeneratedColumn<String> displayMode = GeneratedColumn<String>(
    'display_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OfflineStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OfflineStatus>($OfflineCacheTableTable.$converterstatus);
  static const VerificationMeta _createdMeta = const VerificationMeta(
    'created',
  );
  @override
  late final GeneratedColumn<int> created = GeneratedColumn<int>(
    'created',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<int> completed = GeneratedColumn<int>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<int> bytes = GeneratedColumn<int>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverMeta = const VerificationMeta('cover');
  @override
  late final GeneratedColumn<int> cover = GeneratedColumn<int>(
    'cover',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    siteUuid,
    siteName,
    title,
    identity,
    quality,
    direction,
    displayMode,
    source,
    status,
    created,
    total,
    completed,
    bytes,
    message,
    cover,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_cache_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<OfflineTask> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('site_uuid')) {
      context.handle(
        _siteUuidMeta,
        siteUuid.isAcceptableOrUnknown(data['site_uuid']!, _siteUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_siteUuidMeta);
    }
    if (data.containsKey('site_name')) {
      context.handle(
        _siteNameMeta,
        siteName.isAcceptableOrUnknown(data['site_name']!, _siteNameMeta),
      );
    } else if (isInserting) {
      context.missing(_siteNameMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('identity')) {
      context.handle(
        _identityMeta,
        identity.isAcceptableOrUnknown(data['identity']!, _identityMeta),
      );
    } else if (isInserting) {
      context.missing(_identityMeta);
    }
    if (data.containsKey('quality')) {
      context.handle(
        _qualityMeta,
        quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta),
      );
    } else if (isInserting) {
      context.missing(_qualityMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('display_mode')) {
      context.handle(
        _displayModeMeta,
        displayMode.isAcceptableOrUnknown(
          data['display_mode']!,
          _displayModeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayModeMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('created')) {
      context.handle(
        _createdMeta,
        created.isAcceptableOrUnknown(data['created']!, _createdMeta),
      );
    } else if (isInserting) {
      context.missing(_createdMeta);
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    }
    if (data.containsKey('cover')) {
      context.handle(
        _coverMeta,
        cover.isAcceptableOrUnknown(data['cover']!, _coverMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OfflineTask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OfflineTask(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      siteUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}site_uuid'],
      )!,
      siteName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}site_name'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      identity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}identity'],
      )!,
      quality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quality'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      displayMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_mode'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
      status: $OfflineCacheTableTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      created: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      ),
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      ),
      cover: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cover'],
      ),
    );
  }

  @override
  $OfflineCacheTableTable createAlias(String alias) {
    return $OfflineCacheTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OfflineStatus, String, String> $converterstatus =
      const EnumNameConverter<OfflineStatus>(OfflineStatus.values);
}

class OfflineTask extends DataClass implements Insertable<OfflineTask> {
  final String id;
  final String siteUuid;
  final String siteName;
  final String title;
  final String identity;
  final String quality;
  final String direction;
  final String displayMode;
  final String? source;
  final OfflineStatus status;
  final int created;
  final int? total;
  final int completed;
  final int bytes;
  final String? message;
  final int? cover;
  const OfflineTask({
    required this.id,
    required this.siteUuid,
    required this.siteName,
    required this.title,
    required this.identity,
    required this.quality,
    required this.direction,
    required this.displayMode,
    this.source,
    required this.status,
    required this.created,
    this.total,
    required this.completed,
    required this.bytes,
    this.message,
    this.cover,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['site_uuid'] = Variable<String>(siteUuid);
    map['site_name'] = Variable<String>(siteName);
    map['title'] = Variable<String>(title);
    map['identity'] = Variable<String>(identity);
    map['quality'] = Variable<String>(quality);
    map['direction'] = Variable<String>(direction);
    map['display_mode'] = Variable<String>(displayMode);
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    {
      map['status'] = Variable<String>(
        $OfflineCacheTableTable.$converterstatus.toSql(status),
      );
    }
    map['created'] = Variable<int>(created);
    if (!nullToAbsent || total != null) {
      map['total'] = Variable<int>(total);
    }
    map['completed'] = Variable<int>(completed);
    map['bytes'] = Variable<int>(bytes);
    if (!nullToAbsent || message != null) {
      map['message'] = Variable<String>(message);
    }
    if (!nullToAbsent || cover != null) {
      map['cover'] = Variable<int>(cover);
    }
    return map;
  }

  OfflineCacheTableCompanion toCompanion(bool nullToAbsent) {
    return OfflineCacheTableCompanion(
      id: Value(id),
      siteUuid: Value(siteUuid),
      siteName: Value(siteName),
      title: Value(title),
      identity: Value(identity),
      quality: Value(quality),
      direction: Value(direction),
      displayMode: Value(displayMode),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
      status: Value(status),
      created: Value(created),
      total: total == null && nullToAbsent
          ? const Value.absent()
          : Value(total),
      completed: Value(completed),
      bytes: Value(bytes),
      message: message == null && nullToAbsent
          ? const Value.absent()
          : Value(message),
      cover: cover == null && nullToAbsent
          ? const Value.absent()
          : Value(cover),
    );
  }

  factory OfflineTask.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OfflineTask(
      id: serializer.fromJson<String>(json['id']),
      siteUuid: serializer.fromJson<String>(json['siteUuid']),
      siteName: serializer.fromJson<String>(json['siteName']),
      title: serializer.fromJson<String>(json['title']),
      identity: serializer.fromJson<String>(json['identity']),
      quality: serializer.fromJson<String>(json['quality']),
      direction: serializer.fromJson<String>(json['direction']),
      displayMode: serializer.fromJson<String>(json['displayMode']),
      source: serializer.fromJson<String?>(json['source']),
      status: $OfflineCacheTableTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      created: serializer.fromJson<int>(json['created']),
      total: serializer.fromJson<int?>(json['total']),
      completed: serializer.fromJson<int>(json['completed']),
      bytes: serializer.fromJson<int>(json['bytes']),
      message: serializer.fromJson<String?>(json['message']),
      cover: serializer.fromJson<int?>(json['cover']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'siteUuid': serializer.toJson<String>(siteUuid),
      'siteName': serializer.toJson<String>(siteName),
      'title': serializer.toJson<String>(title),
      'identity': serializer.toJson<String>(identity),
      'quality': serializer.toJson<String>(quality),
      'direction': serializer.toJson<String>(direction),
      'displayMode': serializer.toJson<String>(displayMode),
      'source': serializer.toJson<String?>(source),
      'status': serializer.toJson<String>(
        $OfflineCacheTableTable.$converterstatus.toJson(status),
      ),
      'created': serializer.toJson<int>(created),
      'total': serializer.toJson<int?>(total),
      'completed': serializer.toJson<int>(completed),
      'bytes': serializer.toJson<int>(bytes),
      'message': serializer.toJson<String?>(message),
      'cover': serializer.toJson<int?>(cover),
    };
  }

  OfflineTask copyWith({
    String? id,
    String? siteUuid,
    String? siteName,
    String? title,
    String? identity,
    String? quality,
    String? direction,
    String? displayMode,
    Value<String?> source = const Value.absent(),
    OfflineStatus? status,
    int? created,
    Value<int?> total = const Value.absent(),
    int? completed,
    int? bytes,
    Value<String?> message = const Value.absent(),
    Value<int?> cover = const Value.absent(),
  }) => OfflineTask(
    id: id ?? this.id,
    siteUuid: siteUuid ?? this.siteUuid,
    siteName: siteName ?? this.siteName,
    title: title ?? this.title,
    identity: identity ?? this.identity,
    quality: quality ?? this.quality,
    direction: direction ?? this.direction,
    displayMode: displayMode ?? this.displayMode,
    source: source.present ? source.value : this.source,
    status: status ?? this.status,
    created: created ?? this.created,
    total: total.present ? total.value : this.total,
    completed: completed ?? this.completed,
    bytes: bytes ?? this.bytes,
    message: message.present ? message.value : this.message,
    cover: cover.present ? cover.value : this.cover,
  );
  OfflineTask copyWithCompanion(OfflineCacheTableCompanion data) {
    return OfflineTask(
      id: data.id.present ? data.id.value : this.id,
      siteUuid: data.siteUuid.present ? data.siteUuid.value : this.siteUuid,
      siteName: data.siteName.present ? data.siteName.value : this.siteName,
      title: data.title.present ? data.title.value : this.title,
      identity: data.identity.present ? data.identity.value : this.identity,
      quality: data.quality.present ? data.quality.value : this.quality,
      direction: data.direction.present ? data.direction.value : this.direction,
      displayMode: data.displayMode.present
          ? data.displayMode.value
          : this.displayMode,
      source: data.source.present ? data.source.value : this.source,
      status: data.status.present ? data.status.value : this.status,
      created: data.created.present ? data.created.value : this.created,
      total: data.total.present ? data.total.value : this.total,
      completed: data.completed.present ? data.completed.value : this.completed,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      message: data.message.present ? data.message.value : this.message,
      cover: data.cover.present ? data.cover.value : this.cover,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OfflineTask(')
          ..write('id: $id, ')
          ..write('siteUuid: $siteUuid, ')
          ..write('siteName: $siteName, ')
          ..write('title: $title, ')
          ..write('identity: $identity, ')
          ..write('quality: $quality, ')
          ..write('direction: $direction, ')
          ..write('displayMode: $displayMode, ')
          ..write('source: $source, ')
          ..write('status: $status, ')
          ..write('created: $created, ')
          ..write('total: $total, ')
          ..write('completed: $completed, ')
          ..write('bytes: $bytes, ')
          ..write('message: $message, ')
          ..write('cover: $cover')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    siteUuid,
    siteName,
    title,
    identity,
    quality,
    direction,
    displayMode,
    source,
    status,
    created,
    total,
    completed,
    bytes,
    message,
    cover,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OfflineTask &&
          other.id == this.id &&
          other.siteUuid == this.siteUuid &&
          other.siteName == this.siteName &&
          other.title == this.title &&
          other.identity == this.identity &&
          other.quality == this.quality &&
          other.direction == this.direction &&
          other.displayMode == this.displayMode &&
          other.source == this.source &&
          other.status == this.status &&
          other.created == this.created &&
          other.total == this.total &&
          other.completed == this.completed &&
          other.bytes == this.bytes &&
          other.message == this.message &&
          other.cover == this.cover);
}

class OfflineCacheTableCompanion extends UpdateCompanion<OfflineTask> {
  final Value<String> id;
  final Value<String> siteUuid;
  final Value<String> siteName;
  final Value<String> title;
  final Value<String> identity;
  final Value<String> quality;
  final Value<String> direction;
  final Value<String> displayMode;
  final Value<String?> source;
  final Value<OfflineStatus> status;
  final Value<int> created;
  final Value<int?> total;
  final Value<int> completed;
  final Value<int> bytes;
  final Value<String?> message;
  final Value<int?> cover;
  final Value<int> rowid;
  const OfflineCacheTableCompanion({
    this.id = const Value.absent(),
    this.siteUuid = const Value.absent(),
    this.siteName = const Value.absent(),
    this.title = const Value.absent(),
    this.identity = const Value.absent(),
    this.quality = const Value.absent(),
    this.direction = const Value.absent(),
    this.displayMode = const Value.absent(),
    this.source = const Value.absent(),
    this.status = const Value.absent(),
    this.created = const Value.absent(),
    this.total = const Value.absent(),
    this.completed = const Value.absent(),
    this.bytes = const Value.absent(),
    this.message = const Value.absent(),
    this.cover = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OfflineCacheTableCompanion.insert({
    required String id,
    required String siteUuid,
    required String siteName,
    required String title,
    required String identity,
    required String quality,
    required String direction,
    required String displayMode,
    this.source = const Value.absent(),
    required OfflineStatus status,
    required int created,
    this.total = const Value.absent(),
    this.completed = const Value.absent(),
    this.bytes = const Value.absent(),
    this.message = const Value.absent(),
    this.cover = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       siteUuid = Value(siteUuid),
       siteName = Value(siteName),
       title = Value(title),
       identity = Value(identity),
       quality = Value(quality),
       direction = Value(direction),
       displayMode = Value(displayMode),
       status = Value(status),
       created = Value(created);
  static Insertable<OfflineTask> custom({
    Expression<String>? id,
    Expression<String>? siteUuid,
    Expression<String>? siteName,
    Expression<String>? title,
    Expression<String>? identity,
    Expression<String>? quality,
    Expression<String>? direction,
    Expression<String>? displayMode,
    Expression<String>? source,
    Expression<String>? status,
    Expression<int>? created,
    Expression<int>? total,
    Expression<int>? completed,
    Expression<int>? bytes,
    Expression<String>? message,
    Expression<int>? cover,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (siteUuid != null) 'site_uuid': siteUuid,
      if (siteName != null) 'site_name': siteName,
      if (title != null) 'title': title,
      if (identity != null) 'identity': identity,
      if (quality != null) 'quality': quality,
      if (direction != null) 'direction': direction,
      if (displayMode != null) 'display_mode': displayMode,
      if (source != null) 'source': source,
      if (status != null) 'status': status,
      if (created != null) 'created': created,
      if (total != null) 'total': total,
      if (completed != null) 'completed': completed,
      if (bytes != null) 'bytes': bytes,
      if (message != null) 'message': message,
      if (cover != null) 'cover': cover,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OfflineCacheTableCompanion copyWith({
    Value<String>? id,
    Value<String>? siteUuid,
    Value<String>? siteName,
    Value<String>? title,
    Value<String>? identity,
    Value<String>? quality,
    Value<String>? direction,
    Value<String>? displayMode,
    Value<String?>? source,
    Value<OfflineStatus>? status,
    Value<int>? created,
    Value<int?>? total,
    Value<int>? completed,
    Value<int>? bytes,
    Value<String?>? message,
    Value<int?>? cover,
    Value<int>? rowid,
  }) {
    return OfflineCacheTableCompanion(
      id: id ?? this.id,
      siteUuid: siteUuid ?? this.siteUuid,
      siteName: siteName ?? this.siteName,
      title: title ?? this.title,
      identity: identity ?? this.identity,
      quality: quality ?? this.quality,
      direction: direction ?? this.direction,
      displayMode: displayMode ?? this.displayMode,
      source: source ?? this.source,
      status: status ?? this.status,
      created: created ?? this.created,
      total: total ?? this.total,
      completed: completed ?? this.completed,
      bytes: bytes ?? this.bytes,
      message: message ?? this.message,
      cover: cover ?? this.cover,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (siteUuid.present) {
      map['site_uuid'] = Variable<String>(siteUuid.value);
    }
    if (siteName.present) {
      map['site_name'] = Variable<String>(siteName.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (identity.present) {
      map['identity'] = Variable<String>(identity.value);
    }
    if (quality.present) {
      map['quality'] = Variable<String>(quality.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (displayMode.present) {
      map['display_mode'] = Variable<String>(displayMode.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $OfflineCacheTableTable.$converterstatus.toSql(status.value),
      );
    }
    if (created.present) {
      map['created'] = Variable<int>(created.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (completed.present) {
      map['completed'] = Variable<int>(completed.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<int>(bytes.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (cover.present) {
      map['cover'] = Variable<int>(cover.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflineCacheTableCompanion(')
          ..write('id: $id, ')
          ..write('siteUuid: $siteUuid, ')
          ..write('siteName: $siteName, ')
          ..write('title: $title, ')
          ..write('identity: $identity, ')
          ..write('quality: $quality, ')
          ..write('direction: $direction, ')
          ..write('displayMode: $displayMode, ')
          ..write('source: $source, ')
          ..write('status: $status, ')
          ..write('created: $created, ')
          ..write('total: $total, ')
          ..write('completed: $completed, ')
          ..write('bytes: $bytes, ')
          ..write('message: $message, ')
          ..write('cover: $cover, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OfflineCacheImageTableTable extends OfflineCacheImageTable
    with TableInfo<$OfflineCacheImageTableTable, OfflinePage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineCacheImageTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qualityMeta = const VerificationMeta(
    'quality',
  );
  @override
  late final GeneratedColumn<String> quality = GeneratedColumn<String>(
    'quality',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _geometryMeta = const VerificationMeta(
    'geometry',
  );
  @override
  late final GeneratedColumn<String> geometry = GeneratedColumn<String>(
    'geometry',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptorMeta = const VerificationMeta(
    'descriptor',
  );
  @override
  late final GeneratedColumn<String> descriptor = GeneratedColumn<String>(
    'descriptor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    taskId,
    position,
    path,
    quality,
    geometry,
    descriptor,
    target,
    size,
    error,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_cache_image_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<OfflinePage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('quality')) {
      context.handle(
        _qualityMeta,
        quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta),
      );
    } else if (isInserting) {
      context.missing(_qualityMeta);
    }
    if (data.containsKey('geometry')) {
      context.handle(
        _geometryMeta,
        geometry.isAcceptableOrUnknown(data['geometry']!, _geometryMeta),
      );
    } else if (isInserting) {
      context.missing(_geometryMeta);
    }
    if (data.containsKey('descriptor')) {
      context.handle(
        _descriptorMeta,
        descriptor.isAcceptableOrUnknown(data['descriptor']!, _descriptorMeta),
      );
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {taskId, position};
  @override
  OfflinePage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OfflinePage(
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      quality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quality'],
      )!,
      geometry: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}geometry'],
      )!,
      descriptor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descriptor'],
      ),
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      ),
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      ),
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
    );
  }

  @override
  $OfflineCacheImageTableTable createAlias(String alias) {
    return $OfflineCacheImageTableTable(attachedDatabase, alias);
  }
}

class OfflinePage extends DataClass implements Insertable<OfflinePage> {
  final String taskId;
  final int position;
  final String path;
  final String quality;
  final String geometry;
  final String? descriptor;
  final String? target;
  final int? size;
  final String? error;
  const OfflinePage({
    required this.taskId,
    required this.position,
    required this.path,
    required this.quality,
    required this.geometry,
    this.descriptor,
    this.target,
    this.size,
    this.error,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['task_id'] = Variable<String>(taskId);
    map['position'] = Variable<int>(position);
    map['path'] = Variable<String>(path);
    map['quality'] = Variable<String>(quality);
    map['geometry'] = Variable<String>(geometry);
    if (!nullToAbsent || descriptor != null) {
      map['descriptor'] = Variable<String>(descriptor);
    }
    if (!nullToAbsent || target != null) {
      map['target'] = Variable<String>(target);
    }
    if (!nullToAbsent || size != null) {
      map['size'] = Variable<int>(size);
    }
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    return map;
  }

  OfflineCacheImageTableCompanion toCompanion(bool nullToAbsent) {
    return OfflineCacheImageTableCompanion(
      taskId: Value(taskId),
      position: Value(position),
      path: Value(path),
      quality: Value(quality),
      geometry: Value(geometry),
      descriptor: descriptor == null && nullToAbsent
          ? const Value.absent()
          : Value(descriptor),
      target: target == null && nullToAbsent
          ? const Value.absent()
          : Value(target),
      size: size == null && nullToAbsent ? const Value.absent() : Value(size),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
    );
  }

  factory OfflinePage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OfflinePage(
      taskId: serializer.fromJson<String>(json['taskId']),
      position: serializer.fromJson<int>(json['position']),
      path: serializer.fromJson<String>(json['path']),
      quality: serializer.fromJson<String>(json['quality']),
      geometry: serializer.fromJson<String>(json['geometry']),
      descriptor: serializer.fromJson<String?>(json['descriptor']),
      target: serializer.fromJson<String?>(json['target']),
      size: serializer.fromJson<int?>(json['size']),
      error: serializer.fromJson<String?>(json['error']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'taskId': serializer.toJson<String>(taskId),
      'position': serializer.toJson<int>(position),
      'path': serializer.toJson<String>(path),
      'quality': serializer.toJson<String>(quality),
      'geometry': serializer.toJson<String>(geometry),
      'descriptor': serializer.toJson<String?>(descriptor),
      'target': serializer.toJson<String?>(target),
      'size': serializer.toJson<int?>(size),
      'error': serializer.toJson<String?>(error),
    };
  }

  OfflinePage copyWith({
    String? taskId,
    int? position,
    String? path,
    String? quality,
    String? geometry,
    Value<String?> descriptor = const Value.absent(),
    Value<String?> target = const Value.absent(),
    Value<int?> size = const Value.absent(),
    Value<String?> error = const Value.absent(),
  }) => OfflinePage(
    taskId: taskId ?? this.taskId,
    position: position ?? this.position,
    path: path ?? this.path,
    quality: quality ?? this.quality,
    geometry: geometry ?? this.geometry,
    descriptor: descriptor.present ? descriptor.value : this.descriptor,
    target: target.present ? target.value : this.target,
    size: size.present ? size.value : this.size,
    error: error.present ? error.value : this.error,
  );
  OfflinePage copyWithCompanion(OfflineCacheImageTableCompanion data) {
    return OfflinePage(
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      position: data.position.present ? data.position.value : this.position,
      path: data.path.present ? data.path.value : this.path,
      quality: data.quality.present ? data.quality.value : this.quality,
      geometry: data.geometry.present ? data.geometry.value : this.geometry,
      descriptor: data.descriptor.present
          ? data.descriptor.value
          : this.descriptor,
      target: data.target.present ? data.target.value : this.target,
      size: data.size.present ? data.size.value : this.size,
      error: data.error.present ? data.error.value : this.error,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OfflinePage(')
          ..write('taskId: $taskId, ')
          ..write('position: $position, ')
          ..write('path: $path, ')
          ..write('quality: $quality, ')
          ..write('geometry: $geometry, ')
          ..write('descriptor: $descriptor, ')
          ..write('target: $target, ')
          ..write('size: $size, ')
          ..write('error: $error')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    taskId,
    position,
    path,
    quality,
    geometry,
    descriptor,
    target,
    size,
    error,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OfflinePage &&
          other.taskId == this.taskId &&
          other.position == this.position &&
          other.path == this.path &&
          other.quality == this.quality &&
          other.geometry == this.geometry &&
          other.descriptor == this.descriptor &&
          other.target == this.target &&
          other.size == this.size &&
          other.error == this.error);
}

class OfflineCacheImageTableCompanion extends UpdateCompanion<OfflinePage> {
  final Value<String> taskId;
  final Value<int> position;
  final Value<String> path;
  final Value<String> quality;
  final Value<String> geometry;
  final Value<String?> descriptor;
  final Value<String?> target;
  final Value<int?> size;
  final Value<String?> error;
  final Value<int> rowid;
  const OfflineCacheImageTableCompanion({
    this.taskId = const Value.absent(),
    this.position = const Value.absent(),
    this.path = const Value.absent(),
    this.quality = const Value.absent(),
    this.geometry = const Value.absent(),
    this.descriptor = const Value.absent(),
    this.target = const Value.absent(),
    this.size = const Value.absent(),
    this.error = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OfflineCacheImageTableCompanion.insert({
    required String taskId,
    required int position,
    required String path,
    required String quality,
    required String geometry,
    this.descriptor = const Value.absent(),
    this.target = const Value.absent(),
    this.size = const Value.absent(),
    this.error = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : taskId = Value(taskId),
       position = Value(position),
       path = Value(path),
       quality = Value(quality),
       geometry = Value(geometry);
  static Insertable<OfflinePage> custom({
    Expression<String>? taskId,
    Expression<int>? position,
    Expression<String>? path,
    Expression<String>? quality,
    Expression<String>? geometry,
    Expression<String>? descriptor,
    Expression<String>? target,
    Expression<int>? size,
    Expression<String>? error,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (taskId != null) 'task_id': taskId,
      if (position != null) 'position': position,
      if (path != null) 'path': path,
      if (quality != null) 'quality': quality,
      if (geometry != null) 'geometry': geometry,
      if (descriptor != null) 'descriptor': descriptor,
      if (target != null) 'target': target,
      if (size != null) 'size': size,
      if (error != null) 'error': error,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OfflineCacheImageTableCompanion copyWith({
    Value<String>? taskId,
    Value<int>? position,
    Value<String>? path,
    Value<String>? quality,
    Value<String>? geometry,
    Value<String?>? descriptor,
    Value<String?>? target,
    Value<int?>? size,
    Value<String?>? error,
    Value<int>? rowid,
  }) {
    return OfflineCacheImageTableCompanion(
      taskId: taskId ?? this.taskId,
      position: position ?? this.position,
      path: path ?? this.path,
      quality: quality ?? this.quality,
      geometry: geometry ?? this.geometry,
      descriptor: descriptor ?? this.descriptor,
      target: target ?? this.target,
      size: size ?? this.size,
      error: error ?? this.error,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (quality.present) {
      map['quality'] = Variable<String>(quality.value);
    }
    if (geometry.present) {
      map['geometry'] = Variable<String>(geometry.value);
    }
    if (descriptor.present) {
      map['descriptor'] = Variable<String>(descriptor.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflineCacheImageTableCompanion(')
          ..write('taskId: $taskId, ')
          ..write('position: $position, ')
          ..write('path: $path, ')
          ..write('quality: $quality, ')
          ..write('geometry: $geometry, ')
          ..write('descriptor: $descriptor, ')
          ..write('target: $target, ')
          ..write('size: $size, ')
          ..write('error: $error, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDataBase extends GeneratedDatabase {
  _$AppDataBase(QueryExecutor e) : super(e);
  $AppDataBaseManager get managers => $AppDataBaseManager(this);
  late final $WebTableTable webTable = $WebTableTable(this);
  late final $ReaderHistoryTableTable readerHistoryTable =
      $ReaderHistoryTableTable(this);
  late final $CookieJarTableTable cookieJarTable = $CookieJarTableTable(this);
  late final $OfflineCacheTableTable offlineCacheTable =
      $OfflineCacheTableTable(this);
  late final $OfflineCacheImageTableTable offlineCacheImageTable =
      $OfflineCacheImageTableTable(this);
  late final WebDao webDao = WebDao(this as AppDataBase);
  late final ReaderHistoryDao readerHistoryDao = ReaderHistoryDao(
    this as AppDataBase,
  );
  late final CookieJarDao cookieJarDao = CookieJarDao(this as AppDataBase);
  late final OfflineCacheDao offlineCacheDao = OfflineCacheDao(
    this as AppDataBase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    webTable,
    readerHistoryTable,
    cookieJarTable,
    offlineCacheTable,
    offlineCacheImageTable,
  ];
}

typedef $$WebTableTableCreateCompanionBuilder = WebTableCompanion Function({
  Value<int> id,
  Value<String> uuid,
  required String blueprint,
  required String env,
  Value<Uint8List> favicon,
  Value<int> lastOpen,
  Value<String> settings,
  Value<String> loginCookies,
});
typedef $$WebTableTableUpdateCompanionBuilder = WebTableCompanion Function({
  Value<int> id,
  Value<String> uuid,
  Value<String> blueprint,
  Value<String> env,
  Value<Uint8List> favicon,
  Value<int> lastOpen,
  Value<String> settings,
  Value<String> loginCookies,
});

class $$WebTableTableFilterComposer
    extends Composer<_$AppDataBase, $WebTableTable> {
  $$WebTableTableFilterComposer({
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

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blueprint => $composableBuilder(
    column: $table.blueprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get env => $composableBuilder(
    column: $table.env,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get favicon => $composableBuilder(
    column: $table.favicon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastOpen => $composableBuilder(
    column: $table.lastOpen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settings => $composableBuilder(
    column: $table.settings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loginCookies => $composableBuilder(
    column: $table.loginCookies,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WebTableTableOrderingComposer
    extends Composer<_$AppDataBase, $WebTableTable> {
  $$WebTableTableOrderingComposer({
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

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blueprint => $composableBuilder(
    column: $table.blueprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get env => $composableBuilder(
    column: $table.env,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get favicon => $composableBuilder(
    column: $table.favicon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastOpen => $composableBuilder(
    column: $table.lastOpen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settings => $composableBuilder(
    column: $table.settings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loginCookies => $composableBuilder(
    column: $table.loginCookies,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WebTableTableAnnotationComposer
    extends Composer<_$AppDataBase, $WebTableTable> {
  $$WebTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get blueprint =>
      $composableBuilder(column: $table.blueprint, builder: (column) => column);

  GeneratedColumn<String> get env =>
      $composableBuilder(column: $table.env, builder: (column) => column);

  GeneratedColumn<Uint8List> get favicon =>
      $composableBuilder(column: $table.favicon, builder: (column) => column);

  GeneratedColumn<int> get lastOpen =>
      $composableBuilder(column: $table.lastOpen, builder: (column) => column);

  GeneratedColumn<String> get settings =>
      $composableBuilder(column: $table.settings, builder: (column) => column);

  GeneratedColumn<String> get loginCookies => $composableBuilder(
    column: $table.loginCookies,
    builder: (column) => column,
  );
}

class $$WebTableTableTableManager
    extends
        RootTableManager<
          _$AppDataBase,
          $WebTableTable,
          WebTableData,
          $$WebTableTableFilterComposer,
          $$WebTableTableOrderingComposer,
          $$WebTableTableAnnotationComposer,
          $$WebTableTableCreateCompanionBuilder,
          $$WebTableTableUpdateCompanionBuilder,
          (
            WebTableData,
            BaseReferences<_$AppDataBase, $WebTableTable, WebTableData>,
          ),
          WebTableData,
          PrefetchHooks Function()
        > {
  $$WebTableTableTableManager(_$AppDataBase db, $WebTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WebTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WebTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WebTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> blueprint = const Value.absent(),
                Value<String> env = const Value.absent(),
                Value<Uint8List> favicon = const Value.absent(),
                Value<int> lastOpen = const Value.absent(),
                Value<String> settings = const Value.absent(),
                Value<String> loginCookies = const Value.absent(),
              }) => WebTableCompanion(
                id: id,
                uuid: uuid,
                blueprint: blueprint,
                env: env,
                favicon: favicon,
                lastOpen: lastOpen,
                settings: settings,
                loginCookies: loginCookies,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                required String blueprint,
                required String env,
                Value<Uint8List> favicon = const Value.absent(),
                Value<int> lastOpen = const Value.absent(),
                Value<String> settings = const Value.absent(),
                Value<String> loginCookies = const Value.absent(),
              }) => WebTableCompanion.insert(
                id: id,
                uuid: uuid,
                blueprint: blueprint,
                env: env,
                favicon: favicon,
                lastOpen: lastOpen,
                settings: settings,
                loginCookies: loginCookies,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WebTableTable, WebTableData>(table),
                  BaseReferences<_$AppDataBase, $WebTableTable, WebTableData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WebTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDataBase,
      $WebTableTable,
      WebTableData,
      $$WebTableTableFilterComposer,
      $$WebTableTableOrderingComposer,
      $$WebTableTableAnnotationComposer,
      $$WebTableTableCreateCompanionBuilder,
      $$WebTableTableUpdateCompanionBuilder,
      (
        WebTableData,
        BaseReferences<_$AppDataBase, $WebTableTable, WebTableData>,
      ),
      WebTableData,
      PrefetchHooks Function()
    >;
typedef $$ReaderHistoryTableTableCreateCompanionBuilder =
    ReaderHistoryTableCompanion Function({
      Value<int> id,
      required String uuid,
      required String idCode,
      required int pageIndex,
    });
typedef $$ReaderHistoryTableTableUpdateCompanionBuilder =
    ReaderHistoryTableCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<String> idCode,
      Value<int> pageIndex,
    });

class $$ReaderHistoryTableTableFilterComposer
    extends Composer<_$AppDataBase, $ReaderHistoryTableTable> {
  $$ReaderHistoryTableTableFilterComposer({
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

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idCode => $composableBuilder(
    column: $table.idCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageIndex => $composableBuilder(
    column: $table.pageIndex,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReaderHistoryTableTableOrderingComposer
    extends Composer<_$AppDataBase, $ReaderHistoryTableTable> {
  $$ReaderHistoryTableTableOrderingComposer({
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

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idCode => $composableBuilder(
    column: $table.idCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageIndex => $composableBuilder(
    column: $table.pageIndex,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReaderHistoryTableTableAnnotationComposer
    extends Composer<_$AppDataBase, $ReaderHistoryTableTable> {
  $$ReaderHistoryTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get idCode =>
      $composableBuilder(column: $table.idCode, builder: (column) => column);

  GeneratedColumn<int> get pageIndex =>
      $composableBuilder(column: $table.pageIndex, builder: (column) => column);
}

class $$ReaderHistoryTableTableTableManager
    extends
        RootTableManager<
          _$AppDataBase,
          $ReaderHistoryTableTable,
          ReaderHistoryTableData,
          $$ReaderHistoryTableTableFilterComposer,
          $$ReaderHistoryTableTableOrderingComposer,
          $$ReaderHistoryTableTableAnnotationComposer,
          $$ReaderHistoryTableTableCreateCompanionBuilder,
          $$ReaderHistoryTableTableUpdateCompanionBuilder,
          (
            ReaderHistoryTableData,
            BaseReferences<
              _$AppDataBase,
              $ReaderHistoryTableTable,
              ReaderHistoryTableData
            >,
          ),
          ReaderHistoryTableData,
          PrefetchHooks Function()
        > {
  $$ReaderHistoryTableTableTableManager(
    _$AppDataBase db,
    $ReaderHistoryTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReaderHistoryTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReaderHistoryTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReaderHistoryTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> idCode = const Value.absent(),
                Value<int> pageIndex = const Value.absent(),
              }) => ReaderHistoryTableCompanion(
                id: id,
                uuid: uuid,
                idCode: idCode,
                pageIndex: pageIndex,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String idCode,
                required int pageIndex,
              }) => ReaderHistoryTableCompanion.insert(
                id: id,
                uuid: uuid,
                idCode: idCode,
                pageIndex: pageIndex,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReaderHistoryTableTable, ReaderHistoryTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDataBase,
                    $ReaderHistoryTableTable,
                    ReaderHistoryTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReaderHistoryTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDataBase,
      $ReaderHistoryTableTable,
      ReaderHistoryTableData,
      $$ReaderHistoryTableTableFilterComposer,
      $$ReaderHistoryTableTableOrderingComposer,
      $$ReaderHistoryTableTableAnnotationComposer,
      $$ReaderHistoryTableTableCreateCompanionBuilder,
      $$ReaderHistoryTableTableUpdateCompanionBuilder,
      (
        ReaderHistoryTableData,
        BaseReferences<
          _$AppDataBase,
          $ReaderHistoryTableTable,
          ReaderHistoryTableData
        >,
      ),
      ReaderHistoryTableData,
      PrefetchHooks Function()
    >;
typedef $$CookieJarTableTableCreateCompanionBuilder =
    CookieJarTableCompanion Function({
      required String webUuid,
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$CookieJarTableTableUpdateCompanionBuilder =
    CookieJarTableCompanion Function({
      Value<String> webUuid,
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$CookieJarTableTableFilterComposer
    extends Composer<_$AppDataBase, $CookieJarTableTable> {
  $$CookieJarTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get webUuid => $composableBuilder(
    column: $table.webUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CookieJarTableTableOrderingComposer
    extends Composer<_$AppDataBase, $CookieJarTableTable> {
  $$CookieJarTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get webUuid => $composableBuilder(
    column: $table.webUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CookieJarTableTableAnnotationComposer
    extends Composer<_$AppDataBase, $CookieJarTableTable> {
  $$CookieJarTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get webUuid =>
      $composableBuilder(column: $table.webUuid, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$CookieJarTableTableTableManager
    extends
        RootTableManager<
          _$AppDataBase,
          $CookieJarTableTable,
          CookieJarTableData,
          $$CookieJarTableTableFilterComposer,
          $$CookieJarTableTableOrderingComposer,
          $$CookieJarTableTableAnnotationComposer,
          $$CookieJarTableTableCreateCompanionBuilder,
          $$CookieJarTableTableUpdateCompanionBuilder,
          (
            CookieJarTableData,
            BaseReferences<
              _$AppDataBase,
              $CookieJarTableTable,
              CookieJarTableData
            >,
          ),
          CookieJarTableData,
          PrefetchHooks Function()
        > {
  $$CookieJarTableTableTableManager(
    _$AppDataBase db,
    $CookieJarTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CookieJarTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CookieJarTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CookieJarTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> webUuid = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CookieJarTableCompanion(
                webUuid: webUuid,
                key: key,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String webUuid,
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => CookieJarTableCompanion.insert(
                webUuid: webUuid,
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CookieJarTableTable, CookieJarTableData>(table),
                  BaseReferences<
                    _$AppDataBase,
                    $CookieJarTableTable,
                    CookieJarTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CookieJarTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDataBase,
      $CookieJarTableTable,
      CookieJarTableData,
      $$CookieJarTableTableFilterComposer,
      $$CookieJarTableTableOrderingComposer,
      $$CookieJarTableTableAnnotationComposer,
      $$CookieJarTableTableCreateCompanionBuilder,
      $$CookieJarTableTableUpdateCompanionBuilder,
      (
        CookieJarTableData,
        BaseReferences<_$AppDataBase, $CookieJarTableTable, CookieJarTableData>,
      ),
      CookieJarTableData,
      PrefetchHooks Function()
    >;
typedef $$OfflineCacheTableTableCreateCompanionBuilder =
    OfflineCacheTableCompanion Function({
      required String id,
      required String siteUuid,
      required String siteName,
      required String title,
      required String identity,
      required String quality,
      required String direction,
      required String displayMode,
      Value<String?> source,
      required OfflineStatus status,
      required int created,
      Value<int?> total,
      Value<int> completed,
      Value<int> bytes,
      Value<String?> message,
      Value<int?> cover,
      Value<int> rowid,
    });
typedef $$OfflineCacheTableTableUpdateCompanionBuilder =
    OfflineCacheTableCompanion Function({
      Value<String> id,
      Value<String> siteUuid,
      Value<String> siteName,
      Value<String> title,
      Value<String> identity,
      Value<String> quality,
      Value<String> direction,
      Value<String> displayMode,
      Value<String?> source,
      Value<OfflineStatus> status,
      Value<int> created,
      Value<int?> total,
      Value<int> completed,
      Value<int> bytes,
      Value<String?> message,
      Value<int?> cover,
      Value<int> rowid,
    });

class $$OfflineCacheTableTableFilterComposer
    extends Composer<_$AppDataBase, $OfflineCacheTableTable> {
  $$OfflineCacheTableTableFilterComposer({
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

  ColumnFilters<String> get siteUuid => $composableBuilder(
    column: $table.siteUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get siteName => $composableBuilder(
    column: $table.siteName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get identity => $composableBuilder(
    column: $table.identity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayMode => $composableBuilder(
    column: $table.displayMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OfflineStatus, OfflineStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cover => $composableBuilder(
    column: $table.cover,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OfflineCacheTableTableOrderingComposer
    extends Composer<_$AppDataBase, $OfflineCacheTableTable> {
  $$OfflineCacheTableTableOrderingComposer({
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

  ColumnOrderings<String> get siteUuid => $composableBuilder(
    column: $table.siteUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get siteName => $composableBuilder(
    column: $table.siteName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get identity => $composableBuilder(
    column: $table.identity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayMode => $composableBuilder(
    column: $table.displayMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cover => $composableBuilder(
    column: $table.cover,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OfflineCacheTableTableAnnotationComposer
    extends Composer<_$AppDataBase, $OfflineCacheTableTable> {
  $$OfflineCacheTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get siteUuid =>
      $composableBuilder(column: $table.siteUuid, builder: (column) => column);

  GeneratedColumn<String> get siteName =>
      $composableBuilder(column: $table.siteName, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get identity =>
      $composableBuilder(column: $table.identity, builder: (column) => column);

  GeneratedColumn<String> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get displayMode => $composableBuilder(
    column: $table.displayMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OfflineStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get created =>
      $composableBuilder(column: $table.created, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<int> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<int> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<int> get cover =>
      $composableBuilder(column: $table.cover, builder: (column) => column);
}

class $$OfflineCacheTableTableTableManager
    extends
        RootTableManager<
          _$AppDataBase,
          $OfflineCacheTableTable,
          OfflineTask,
          $$OfflineCacheTableTableFilterComposer,
          $$OfflineCacheTableTableOrderingComposer,
          $$OfflineCacheTableTableAnnotationComposer,
          $$OfflineCacheTableTableCreateCompanionBuilder,
          $$OfflineCacheTableTableUpdateCompanionBuilder,
          (
            OfflineTask,
            BaseReferences<_$AppDataBase, $OfflineCacheTableTable, OfflineTask>,
          ),
          OfflineTask,
          PrefetchHooks Function()
        > {
  $$OfflineCacheTableTableTableManager(
    _$AppDataBase db,
    $OfflineCacheTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflineCacheTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OfflineCacheTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OfflineCacheTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> siteUuid = const Value.absent(),
                Value<String> siteName = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> identity = const Value.absent(),
                Value<String> quality = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String> displayMode = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<OfflineStatus> status = const Value.absent(),
                Value<int> created = const Value.absent(),
                Value<int?> total = const Value.absent(),
                Value<int> completed = const Value.absent(),
                Value<int> bytes = const Value.absent(),
                Value<String?> message = const Value.absent(),
                Value<int?> cover = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineCacheTableCompanion(
                id: id,
                siteUuid: siteUuid,
                siteName: siteName,
                title: title,
                identity: identity,
                quality: quality,
                direction: direction,
                displayMode: displayMode,
                source: source,
                status: status,
                created: created,
                total: total,
                completed: completed,
                bytes: bytes,
                message: message,
                cover: cover,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String siteUuid,
                required String siteName,
                required String title,
                required String identity,
                required String quality,
                required String direction,
                required String displayMode,
                Value<String?> source = const Value.absent(),
                required OfflineStatus status,
                required int created,
                Value<int?> total = const Value.absent(),
                Value<int> completed = const Value.absent(),
                Value<int> bytes = const Value.absent(),
                Value<String?> message = const Value.absent(),
                Value<int?> cover = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineCacheTableCompanion.insert(
                id: id,
                siteUuid: siteUuid,
                siteName: siteName,
                title: title,
                identity: identity,
                quality: quality,
                direction: direction,
                displayMode: displayMode,
                source: source,
                status: status,
                created: created,
                total: total,
                completed: completed,
                bytes: bytes,
                message: message,
                cover: cover,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OfflineCacheTableTable, OfflineTask>(table),
                  BaseReferences<
                    _$AppDataBase,
                    $OfflineCacheTableTable,
                    OfflineTask
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OfflineCacheTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDataBase,
      $OfflineCacheTableTable,
      OfflineTask,
      $$OfflineCacheTableTableFilterComposer,
      $$OfflineCacheTableTableOrderingComposer,
      $$OfflineCacheTableTableAnnotationComposer,
      $$OfflineCacheTableTableCreateCompanionBuilder,
      $$OfflineCacheTableTableUpdateCompanionBuilder,
      (
        OfflineTask,
        BaseReferences<_$AppDataBase, $OfflineCacheTableTable, OfflineTask>,
      ),
      OfflineTask,
      PrefetchHooks Function()
    >;
typedef $$OfflineCacheImageTableTableCreateCompanionBuilder =
    OfflineCacheImageTableCompanion Function({
      required String taskId,
      required int position,
      required String path,
      required String quality,
      required String geometry,
      Value<String?> descriptor,
      Value<String?> target,
      Value<int?> size,
      Value<String?> error,
      Value<int> rowid,
    });
typedef $$OfflineCacheImageTableTableUpdateCompanionBuilder =
    OfflineCacheImageTableCompanion Function({
      Value<String> taskId,
      Value<int> position,
      Value<String> path,
      Value<String> quality,
      Value<String> geometry,
      Value<String?> descriptor,
      Value<String?> target,
      Value<int?> size,
      Value<String?> error,
      Value<int> rowid,
    });

class $$OfflineCacheImageTableTableFilterComposer
    extends Composer<_$AppDataBase, $OfflineCacheImageTableTable> {
  $$OfflineCacheImageTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get geometry => $composableBuilder(
    column: $table.geometry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descriptor => $composableBuilder(
    column: $table.descriptor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OfflineCacheImageTableTableOrderingComposer
    extends Composer<_$AppDataBase, $OfflineCacheImageTableTable> {
  $$OfflineCacheImageTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get geometry => $composableBuilder(
    column: $table.geometry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descriptor => $composableBuilder(
    column: $table.descriptor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OfflineCacheImageTableTableAnnotationComposer
    extends Composer<_$AppDataBase, $OfflineCacheImageTableTable> {
  $$OfflineCacheImageTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<String> get geometry =>
      $composableBuilder(column: $table.geometry, builder: (column) => column);

  GeneratedColumn<String> get descriptor => $composableBuilder(
    column: $table.descriptor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);
}

class $$OfflineCacheImageTableTableTableManager
    extends
        RootTableManager<
          _$AppDataBase,
          $OfflineCacheImageTableTable,
          OfflinePage,
          $$OfflineCacheImageTableTableFilterComposer,
          $$OfflineCacheImageTableTableOrderingComposer,
          $$OfflineCacheImageTableTableAnnotationComposer,
          $$OfflineCacheImageTableTableCreateCompanionBuilder,
          $$OfflineCacheImageTableTableUpdateCompanionBuilder,
          (
            OfflinePage,
            BaseReferences<
              _$AppDataBase,
              $OfflineCacheImageTableTable,
              OfflinePage
            >,
          ),
          OfflinePage,
          PrefetchHooks Function()
        > {
  $$OfflineCacheImageTableTableTableManager(
    _$AppDataBase db,
    $OfflineCacheImageTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflineCacheImageTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$OfflineCacheImageTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$OfflineCacheImageTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> taskId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> quality = const Value.absent(),
                Value<String> geometry = const Value.absent(),
                Value<String?> descriptor = const Value.absent(),
                Value<String?> target = const Value.absent(),
                Value<int?> size = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineCacheImageTableCompanion(
                taskId: taskId,
                position: position,
                path: path,
                quality: quality,
                geometry: geometry,
                descriptor: descriptor,
                target: target,
                size: size,
                error: error,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String taskId,
                required int position,
                required String path,
                required String quality,
                required String geometry,
                Value<String?> descriptor = const Value.absent(),
                Value<String?> target = const Value.absent(),
                Value<int?> size = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineCacheImageTableCompanion.insert(
                taskId: taskId,
                position: position,
                path: path,
                quality: quality,
                geometry: geometry,
                descriptor: descriptor,
                target: target,
                size: size,
                error: error,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OfflineCacheImageTableTable, OfflinePage>(table),
                  BaseReferences<
                    _$AppDataBase,
                    $OfflineCacheImageTableTable,
                    OfflinePage
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OfflineCacheImageTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDataBase,
      $OfflineCacheImageTableTable,
      OfflinePage,
      $$OfflineCacheImageTableTableFilterComposer,
      $$OfflineCacheImageTableTableOrderingComposer,
      $$OfflineCacheImageTableTableAnnotationComposer,
      $$OfflineCacheImageTableTableCreateCompanionBuilder,
      $$OfflineCacheImageTableTableUpdateCompanionBuilder,
      (
        OfflinePage,
        BaseReferences<
          _$AppDataBase,
          $OfflineCacheImageTableTable,
          OfflinePage
        >,
      ),
      OfflinePage,
      PrefetchHooks Function()
    >;

class $AppDataBaseManager {
  final _$AppDataBase _db;
  $AppDataBaseManager(this._db);
  $$WebTableTableTableManager get webTable =>
      $$WebTableTableTableManager(_db, _db.webTable);
  $$ReaderHistoryTableTableTableManager get readerHistoryTable =>
      $$ReaderHistoryTableTableTableManager(_db, _db.readerHistoryTable);
  $$CookieJarTableTableTableManager get cookieJarTable =>
      $$CookieJarTableTableTableManager(_db, _db.cookieJarTable);
  $$OfflineCacheTableTableTableManager get offlineCacheTable =>
      $$OfflineCacheTableTableTableManager(_db, _db.offlineCacheTable);
  $$OfflineCacheImageTableTableTableManager get offlineCacheImageTable =>
      $$OfflineCacheImageTableTableTableManager(
        _db,
        _db.offlineCacheImageTable,
      );
}
