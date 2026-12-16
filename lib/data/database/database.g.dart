// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $LocalGalleriesTable extends LocalGalleries
    with TableInfo<$LocalGalleriesTable, LocalGallery> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalGalleriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _endpointMeta = const VerificationMeta(
    'endpoint',
  );
  @override
  late final GeneratedColumn<String> endpoint = GeneratedColumn<String>(
    'endpoint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _navigationMeta = const VerificationMeta(
    'navigation',
  );
  @override
  late final GeneratedColumn<String> navigation = GeneratedColumn<String>(
    'navigation',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subtitleMeta = const VerificationMeta(
    'subtitle',
  );
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>(
    'subtitle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverMeta = const VerificationMeta('cover');
  @override
  late final GeneratedColumn<String> cover = GeneratedColumn<String>(
    'cover',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readPageMeta = const VerificationMeta(
    'readPage',
  );
  @override
  late final GeneratedColumn<int> readPage = GeneratedColumn<int>(
    'read_page',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readTotalMeta = const VerificationMeta(
    'readTotal',
  );
  @override
  late final GeneratedColumn<int> readTotal = GeneratedColumn<int>(
    'read_total',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chapterIndexMeta = const VerificationMeta(
    'chapterIndex',
  );
  @override
  late final GeneratedColumn<int> chapterIndex = GeneratedColumn<int>(
    'chapter_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<String> chapterId = GeneratedColumn<String>(
    'chapter_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chapterNameMeta = const VerificationMeta(
    'chapterName',
  );
  @override
  late final GeneratedColumn<String> chapterName = GeneratedColumn<String>(
    'chapter_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visitedMeta = const VerificationMeta(
    'visited',
  );
  @override
  late final GeneratedColumn<int> visited = GeneratedColumn<int>(
    'visited',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _savedMeta = const VerificationMeta('saved');
  @override
  late final GeneratedColumn<int> saved = GeneratedColumn<int>(
    'saved',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    identity,
    siteUuid,
    siteName,
    endpoint,
    navigation,
    title,
    subtitle,
    cover,
    readPage,
    readTotal,
    chapterIndex,
    chapterId,
    chapterName,
    visited,
    saved,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_galleries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalGallery> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('identity')) {
      context.handle(
        _identityMeta,
        identity.isAcceptableOrUnknown(data['identity']!, _identityMeta),
      );
    } else if (isInserting) {
      context.missing(_identityMeta);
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
    if (data.containsKey('endpoint')) {
      context.handle(
        _endpointMeta,
        endpoint.isAcceptableOrUnknown(data['endpoint']!, _endpointMeta),
      );
    } else if (isInserting) {
      context.missing(_endpointMeta);
    }
    if (data.containsKey('navigation')) {
      context.handle(
        _navigationMeta,
        navigation.isAcceptableOrUnknown(data['navigation']!, _navigationMeta),
      );
    } else if (isInserting) {
      context.missing(_navigationMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('subtitle')) {
      context.handle(
        _subtitleMeta,
        subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta),
      );
    }
    if (data.containsKey('cover')) {
      context.handle(
        _coverMeta,
        cover.isAcceptableOrUnknown(data['cover']!, _coverMeta),
      );
    }
    if (data.containsKey('read_page')) {
      context.handle(
        _readPageMeta,
        readPage.isAcceptableOrUnknown(data['read_page']!, _readPageMeta),
      );
    }
    if (data.containsKey('read_total')) {
      context.handle(
        _readTotalMeta,
        readTotal.isAcceptableOrUnknown(data['read_total']!, _readTotalMeta),
      );
    }
    if (data.containsKey('chapter_index')) {
      context.handle(
        _chapterIndexMeta,
        chapterIndex.isAcceptableOrUnknown(
          data['chapter_index']!,
          _chapterIndexMeta,
        ),
      );
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    }
    if (data.containsKey('chapter_name')) {
      context.handle(
        _chapterNameMeta,
        chapterName.isAcceptableOrUnknown(
          data['chapter_name']!,
          _chapterNameMeta,
        ),
      );
    }
    if (data.containsKey('visited')) {
      context.handle(
        _visitedMeta,
        visited.isAcceptableOrUnknown(data['visited']!, _visitedMeta),
      );
    }
    if (data.containsKey('saved')) {
      context.handle(
        _savedMeta,
        saved.isAcceptableOrUnknown(data['saved']!, _savedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {identity};
  @override
  LocalGallery map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalGallery(
      identity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}identity'],
      )!,
      siteUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}site_uuid'],
      )!,
      siteName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}site_name'],
      )!,
      endpoint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}endpoint'],
      )!,
      navigation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}navigation'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      subtitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtitle'],
      ),
      cover: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover'],
      ),
      readPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}read_page'],
      ),
      readTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}read_total'],
      ),
      chapterIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_index'],
      ),
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      ),
      chapterName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_name'],
      ),
      visited: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}visited'],
      ),
      saved: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saved'],
      ),
    );
  }

  @override
  $LocalGalleriesTable createAlias(String alias) {
    return $LocalGalleriesTable(attachedDatabase, alias);
  }
}

class LocalGallery extends DataClass implements Insertable<LocalGallery> {
  final String identity;
  final String siteUuid;
  final String siteName;
  final String endpoint;
  final String navigation;
  final String? title;
  final String? subtitle;
  final String? cover;
  final int? readPage;
  final int? readTotal;
  final int? chapterIndex;
  final String? chapterId;
  final String? chapterName;
  final int? visited;
  final int? saved;
  const LocalGallery({
    required this.identity,
    required this.siteUuid,
    required this.siteName,
    required this.endpoint,
    required this.navigation,
    this.title,
    this.subtitle,
    this.cover,
    this.readPage,
    this.readTotal,
    this.chapterIndex,
    this.chapterId,
    this.chapterName,
    this.visited,
    this.saved,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['identity'] = Variable<String>(identity);
    map['site_uuid'] = Variable<String>(siteUuid);
    map['site_name'] = Variable<String>(siteName);
    map['endpoint'] = Variable<String>(endpoint);
    map['navigation'] = Variable<String>(navigation);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || subtitle != null) {
      map['subtitle'] = Variable<String>(subtitle);
    }
    if (!nullToAbsent || cover != null) {
      map['cover'] = Variable<String>(cover);
    }
    if (!nullToAbsent || readPage != null) {
      map['read_page'] = Variable<int>(readPage);
    }
    if (!nullToAbsent || readTotal != null) {
      map['read_total'] = Variable<int>(readTotal);
    }
    if (!nullToAbsent || chapterIndex != null) {
      map['chapter_index'] = Variable<int>(chapterIndex);
    }
    if (!nullToAbsent || chapterId != null) {
      map['chapter_id'] = Variable<String>(chapterId);
    }
    if (!nullToAbsent || chapterName != null) {
      map['chapter_name'] = Variable<String>(chapterName);
    }
    if (!nullToAbsent || visited != null) {
      map['visited'] = Variable<int>(visited);
    }
    if (!nullToAbsent || saved != null) {
      map['saved'] = Variable<int>(saved);
    }
    return map;
  }

  LocalGalleriesCompanion toCompanion(bool nullToAbsent) {
    return LocalGalleriesCompanion(
      identity: Value(identity),
      siteUuid: Value(siteUuid),
      siteName: Value(siteName),
      endpoint: Value(endpoint),
      navigation: Value(navigation),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      subtitle: subtitle == null && nullToAbsent
          ? const Value.absent()
          : Value(subtitle),
      cover: cover == null && nullToAbsent
          ? const Value.absent()
          : Value(cover),
      readPage: readPage == null && nullToAbsent
          ? const Value.absent()
          : Value(readPage),
      readTotal: readTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(readTotal),
      chapterIndex: chapterIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterIndex),
      chapterId: chapterId == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterId),
      chapterName: chapterName == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterName),
      visited: visited == null && nullToAbsent
          ? const Value.absent()
          : Value(visited),
      saved: saved == null && nullToAbsent
          ? const Value.absent()
          : Value(saved),
    );
  }

  factory LocalGallery.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalGallery(
      identity: serializer.fromJson<String>(json['identity']),
      siteUuid: serializer.fromJson<String>(json['siteUuid']),
      siteName: serializer.fromJson<String>(json['siteName']),
      endpoint: serializer.fromJson<String>(json['endpoint']),
      navigation: serializer.fromJson<String>(json['navigation']),
      title: serializer.fromJson<String?>(json['title']),
      subtitle: serializer.fromJson<String?>(json['subtitle']),
      cover: serializer.fromJson<String?>(json['cover']),
      readPage: serializer.fromJson<int?>(json['readPage']),
      readTotal: serializer.fromJson<int?>(json['readTotal']),
      chapterIndex: serializer.fromJson<int?>(json['chapterIndex']),
      chapterId: serializer.fromJson<String?>(json['chapterId']),
      chapterName: serializer.fromJson<String?>(json['chapterName']),
      visited: serializer.fromJson<int?>(json['visited']),
      saved: serializer.fromJson<int?>(json['saved']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'identity': serializer.toJson<String>(identity),
      'siteUuid': serializer.toJson<String>(siteUuid),
      'siteName': serializer.toJson<String>(siteName),
      'endpoint': serializer.toJson<String>(endpoint),
      'navigation': serializer.toJson<String>(navigation),
      'title': serializer.toJson<String?>(title),
      'subtitle': serializer.toJson<String?>(subtitle),
      'cover': serializer.toJson<String?>(cover),
      'readPage': serializer.toJson<int?>(readPage),
      'readTotal': serializer.toJson<int?>(readTotal),
      'chapterIndex': serializer.toJson<int?>(chapterIndex),
      'chapterId': serializer.toJson<String?>(chapterId),
      'chapterName': serializer.toJson<String?>(chapterName),
      'visited': serializer.toJson<int?>(visited),
      'saved': serializer.toJson<int?>(saved),
    };
  }

  LocalGallery copyWith({
    String? identity,
    String? siteUuid,
    String? siteName,
    String? endpoint,
    String? navigation,
    Value<String?> title = const Value.absent(),
    Value<String?> subtitle = const Value.absent(),
    Value<String?> cover = const Value.absent(),
    Value<int?> readPage = const Value.absent(),
    Value<int?> readTotal = const Value.absent(),
    Value<int?> chapterIndex = const Value.absent(),
    Value<String?> chapterId = const Value.absent(),
    Value<String?> chapterName = const Value.absent(),
    Value<int?> visited = const Value.absent(),
    Value<int?> saved = const Value.absent(),
  }) => LocalGallery(
    identity: identity ?? this.identity,
    siteUuid: siteUuid ?? this.siteUuid,
    siteName: siteName ?? this.siteName,
    endpoint: endpoint ?? this.endpoint,
    navigation: navigation ?? this.navigation,
    title: title.present ? title.value : this.title,
    subtitle: subtitle.present ? subtitle.value : this.subtitle,
    cover: cover.present ? cover.value : this.cover,
    readPage: readPage.present ? readPage.value : this.readPage,
    readTotal: readTotal.present ? readTotal.value : this.readTotal,
    chapterIndex: chapterIndex.present ? chapterIndex.value : this.chapterIndex,
    chapterId: chapterId.present ? chapterId.value : this.chapterId,
    chapterName: chapterName.present ? chapterName.value : this.chapterName,
    visited: visited.present ? visited.value : this.visited,
    saved: saved.present ? saved.value : this.saved,
  );
  LocalGallery copyWithCompanion(LocalGalleriesCompanion data) {
    return LocalGallery(
      identity: data.identity.present ? data.identity.value : this.identity,
      siteUuid: data.siteUuid.present ? data.siteUuid.value : this.siteUuid,
      siteName: data.siteName.present ? data.siteName.value : this.siteName,
      endpoint: data.endpoint.present ? data.endpoint.value : this.endpoint,
      navigation: data.navigation.present
          ? data.navigation.value
          : this.navigation,
      title: data.title.present ? data.title.value : this.title,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
      cover: data.cover.present ? data.cover.value : this.cover,
      readPage: data.readPage.present ? data.readPage.value : this.readPage,
      readTotal: data.readTotal.present ? data.readTotal.value : this.readTotal,
      chapterIndex: data.chapterIndex.present
          ? data.chapterIndex.value
          : this.chapterIndex,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      chapterName: data.chapterName.present
          ? data.chapterName.value
          : this.chapterName,
      visited: data.visited.present ? data.visited.value : this.visited,
      saved: data.saved.present ? data.saved.value : this.saved,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalGallery(')
          ..write('identity: $identity, ')
          ..write('siteUuid: $siteUuid, ')
          ..write('siteName: $siteName, ')
          ..write('endpoint: $endpoint, ')
          ..write('navigation: $navigation, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('cover: $cover, ')
          ..write('readPage: $readPage, ')
          ..write('readTotal: $readTotal, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('chapterId: $chapterId, ')
          ..write('chapterName: $chapterName, ')
          ..write('visited: $visited, ')
          ..write('saved: $saved')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    identity,
    siteUuid,
    siteName,
    endpoint,
    navigation,
    title,
    subtitle,
    cover,
    readPage,
    readTotal,
    chapterIndex,
    chapterId,
    chapterName,
    visited,
    saved,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalGallery &&
          other.identity == this.identity &&
          other.siteUuid == this.siteUuid &&
          other.siteName == this.siteName &&
          other.endpoint == this.endpoint &&
          other.navigation == this.navigation &&
          other.title == this.title &&
          other.subtitle == this.subtitle &&
          other.cover == this.cover &&
          other.readPage == this.readPage &&
          other.readTotal == this.readTotal &&
          other.chapterIndex == this.chapterIndex &&
          other.chapterId == this.chapterId &&
          other.chapterName == this.chapterName &&
          other.visited == this.visited &&
          other.saved == this.saved);
}

class LocalGalleriesCompanion extends UpdateCompanion<LocalGallery> {
  final Value<String> identity;
  final Value<String> siteUuid;
  final Value<String> siteName;
  final Value<String> endpoint;
  final Value<String> navigation;
  final Value<String?> title;
  final Value<String?> subtitle;
  final Value<String?> cover;
  final Value<int?> readPage;
  final Value<int?> readTotal;
  final Value<int?> chapterIndex;
  final Value<String?> chapterId;
  final Value<String?> chapterName;
  final Value<int?> visited;
  final Value<int?> saved;
  final Value<int> rowid;
  const LocalGalleriesCompanion({
    this.identity = const Value.absent(),
    this.siteUuid = const Value.absent(),
    this.siteName = const Value.absent(),
    this.endpoint = const Value.absent(),
    this.navigation = const Value.absent(),
    this.title = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.cover = const Value.absent(),
    this.readPage = const Value.absent(),
    this.readTotal = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.chapterName = const Value.absent(),
    this.visited = const Value.absent(),
    this.saved = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalGalleriesCompanion.insert({
    required String identity,
    required String siteUuid,
    required String siteName,
    required String endpoint,
    required String navigation,
    this.title = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.cover = const Value.absent(),
    this.readPage = const Value.absent(),
    this.readTotal = const Value.absent(),
    this.chapterIndex = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.chapterName = const Value.absent(),
    this.visited = const Value.absent(),
    this.saved = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : identity = Value(identity),
       siteUuid = Value(siteUuid),
       siteName = Value(siteName),
       endpoint = Value(endpoint),
       navigation = Value(navigation);
  static Insertable<LocalGallery> custom({
    Expression<String>? identity,
    Expression<String>? siteUuid,
    Expression<String>? siteName,
    Expression<String>? endpoint,
    Expression<String>? navigation,
    Expression<String>? title,
    Expression<String>? subtitle,
    Expression<String>? cover,
    Expression<int>? readPage,
    Expression<int>? readTotal,
    Expression<int>? chapterIndex,
    Expression<String>? chapterId,
    Expression<String>? chapterName,
    Expression<int>? visited,
    Expression<int>? saved,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (identity != null) 'identity': identity,
      if (siteUuid != null) 'site_uuid': siteUuid,
      if (siteName != null) 'site_name': siteName,
      if (endpoint != null) 'endpoint': endpoint,
      if (navigation != null) 'navigation': navigation,
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (cover != null) 'cover': cover,
      if (readPage != null) 'read_page': readPage,
      if (readTotal != null) 'read_total': readTotal,
      if (chapterIndex != null) 'chapter_index': chapterIndex,
      if (chapterId != null) 'chapter_id': chapterId,
      if (chapterName != null) 'chapter_name': chapterName,
      if (visited != null) 'visited': visited,
      if (saved != null) 'saved': saved,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalGalleriesCompanion copyWith({
    Value<String>? identity,
    Value<String>? siteUuid,
    Value<String>? siteName,
    Value<String>? endpoint,
    Value<String>? navigation,
    Value<String?>? title,
    Value<String?>? subtitle,
    Value<String?>? cover,
    Value<int?>? readPage,
    Value<int?>? readTotal,
    Value<int?>? chapterIndex,
    Value<String?>? chapterId,
    Value<String?>? chapterName,
    Value<int?>? visited,
    Value<int?>? saved,
    Value<int>? rowid,
  }) {
    return LocalGalleriesCompanion(
      identity: identity ?? this.identity,
      siteUuid: siteUuid ?? this.siteUuid,
      siteName: siteName ?? this.siteName,
      endpoint: endpoint ?? this.endpoint,
      navigation: navigation ?? this.navigation,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      cover: cover ?? this.cover,
      readPage: readPage ?? this.readPage,
      readTotal: readTotal ?? this.readTotal,
      chapterIndex: chapterIndex ?? this.chapterIndex,
      chapterId: chapterId ?? this.chapterId,
      chapterName: chapterName ?? this.chapterName,
      visited: visited ?? this.visited,
      saved: saved ?? this.saved,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (identity.present) {
      map['identity'] = Variable<String>(identity.value);
    }
    if (siteUuid.present) {
      map['site_uuid'] = Variable<String>(siteUuid.value);
    }
    if (siteName.present) {
      map['site_name'] = Variable<String>(siteName.value);
    }
    if (endpoint.present) {
      map['endpoint'] = Variable<String>(endpoint.value);
    }
    if (navigation.present) {
      map['navigation'] = Variable<String>(navigation.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (cover.present) {
      map['cover'] = Variable<String>(cover.value);
    }
    if (readPage.present) {
      map['read_page'] = Variable<int>(readPage.value);
    }
    if (readTotal.present) {
      map['read_total'] = Variable<int>(readTotal.value);
    }
    if (chapterIndex.present) {
      map['chapter_index'] = Variable<int>(chapterIndex.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (chapterName.present) {
      map['chapter_name'] = Variable<String>(chapterName.value);
    }
    if (visited.present) {
      map['visited'] = Variable<int>(visited.value);
    }
    if (saved.present) {
      map['saved'] = Variable<int>(saved.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalGalleriesCompanion(')
          ..write('identity: $identity, ')
          ..write('siteUuid: $siteUuid, ')
          ..write('siteName: $siteName, ')
          ..write('endpoint: $endpoint, ')
          ..write('navigation: $navigation, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('cover: $cover, ')
          ..write('readPage: $readPage, ')
          ..write('readTotal: $readTotal, ')
          ..write('chapterIndex: $chapterIndex, ')
          ..write('chapterId: $chapterId, ')
          ..write('chapterName: $chapterName, ')
          ..write('visited: $visited, ')
          ..write('saved: $saved, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalGalleryTagsTable extends LocalGalleryTags
    with TableInfo<$LocalGalleryTagsTable, LocalGalleryTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalGalleryTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _galleryMeta = const VerificationMeta(
    'gallery',
  );
  @override
  late final GeneratedColumn<String> gallery = GeneratedColumn<String>(
    'gallery',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [gallery, category, label];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_gallery_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalGalleryTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('gallery')) {
      context.handle(
        _galleryMeta,
        gallery.isAcceptableOrUnknown(data['gallery']!, _galleryMeta),
      );
    } else if (isInserting) {
      context.missing(_galleryMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {gallery, category, label};
  @override
  LocalGalleryTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalGalleryTag(
      gallery: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gallery'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
    );
  }

  @override
  $LocalGalleryTagsTable createAlias(String alias) {
    return $LocalGalleryTagsTable(attachedDatabase, alias);
  }
}

class LocalGalleryTag extends DataClass implements Insertable<LocalGalleryTag> {
  final String gallery;
  final String category;
  final String label;
  const LocalGalleryTag({
    required this.gallery,
    required this.category,
    required this.label,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['gallery'] = Variable<String>(gallery);
    map['category'] = Variable<String>(category);
    map['label'] = Variable<String>(label);
    return map;
  }

  LocalGalleryTagsCompanion toCompanion(bool nullToAbsent) {
    return LocalGalleryTagsCompanion(
      gallery: Value(gallery),
      category: Value(category),
      label: Value(label),
    );
  }

  factory LocalGalleryTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalGalleryTag(
      gallery: serializer.fromJson<String>(json['gallery']),
      category: serializer.fromJson<String>(json['category']),
      label: serializer.fromJson<String>(json['label']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gallery': serializer.toJson<String>(gallery),
      'category': serializer.toJson<String>(category),
      'label': serializer.toJson<String>(label),
    };
  }

  LocalGalleryTag copyWith({
    String? gallery,
    String? category,
    String? label,
  }) => LocalGalleryTag(
    gallery: gallery ?? this.gallery,
    category: category ?? this.category,
    label: label ?? this.label,
  );
  LocalGalleryTag copyWithCompanion(LocalGalleryTagsCompanion data) {
    return LocalGalleryTag(
      gallery: data.gallery.present ? data.gallery.value : this.gallery,
      category: data.category.present ? data.category.value : this.category,
      label: data.label.present ? data.label.value : this.label,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalGalleryTag(')
          ..write('gallery: $gallery, ')
          ..write('category: $category, ')
          ..write('label: $label')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(gallery, category, label);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalGalleryTag &&
          other.gallery == this.gallery &&
          other.category == this.category &&
          other.label == this.label);
}

class LocalGalleryTagsCompanion extends UpdateCompanion<LocalGalleryTag> {
  final Value<String> gallery;
  final Value<String> category;
  final Value<String> label;
  final Value<int> rowid;
  const LocalGalleryTagsCompanion({
    this.gallery = const Value.absent(),
    this.category = const Value.absent(),
    this.label = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalGalleryTagsCompanion.insert({
    required String gallery,
    required String category,
    required String label,
    this.rowid = const Value.absent(),
  }) : gallery = Value(gallery),
       category = Value(category),
       label = Value(label);
  static Insertable<LocalGalleryTag> custom({
    Expression<String>? gallery,
    Expression<String>? category,
    Expression<String>? label,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gallery != null) 'gallery': gallery,
      if (category != null) 'category': category,
      if (label != null) 'label': label,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalGalleryTagsCompanion copyWith({
    Value<String>? gallery,
    Value<String>? category,
    Value<String>? label,
    Value<int>? rowid,
  }) {
    return LocalGalleryTagsCompanion(
      gallery: gallery ?? this.gallery,
      category: category ?? this.category,
      label: label ?? this.label,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gallery.present) {
      map['gallery'] = Variable<String>(gallery.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalGalleryTagsCompanion(')
          ..write('gallery: $gallery, ')
          ..write('category: $category, ')
          ..write('label: $label, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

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
  late final $LocalGalleriesTable localGalleries = $LocalGalleriesTable(this);
  late final $LocalGalleryTagsTable localGalleryTags = $LocalGalleryTagsTable(
    this,
  );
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
    localGalleries,
    localGalleryTags,
    webTable,
    readerHistoryTable,
    cookieJarTable,
    offlineCacheTable,
    offlineCacheImageTable,
  ];
}

typedef $$LocalGalleriesTableCreateCompanionBuilder =
    LocalGalleriesCompanion Function({
      required String identity,
      required String siteUuid,
      required String siteName,
      required String endpoint,
      required String navigation,
      Value<String?> title,
      Value<String?> subtitle,
      Value<String?> cover,
      Value<int?> readPage,
      Value<int?> readTotal,
      Value<int?> chapterIndex,
      Value<String?> chapterId,
      Value<String?> chapterName,
      Value<int?> visited,
      Value<int?> saved,
      Value<int> rowid,
    });
typedef $$LocalGalleriesTableUpdateCompanionBuilder =
    LocalGalleriesCompanion Function({
      Value<String> identity,
      Value<String> siteUuid,
      Value<String> siteName,
      Value<String> endpoint,
      Value<String> navigation,
      Value<String?> title,
      Value<String?> subtitle,
      Value<String?> cover,
      Value<int?> readPage,
      Value<int?> readTotal,
      Value<int?> chapterIndex,
      Value<String?> chapterId,
      Value<String?> chapterName,
      Value<int?> visited,
      Value<int?> saved,
      Value<int> rowid,
    });

class $$LocalGalleriesTableFilterComposer
    extends Composer<_$AppDataBase, $LocalGalleriesTable> {
  $$LocalGalleriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get identity => $composableBuilder(
    column: $table.identity,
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

  ColumnFilters<String> get endpoint => $composableBuilder(
    column: $table.endpoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get navigation => $composableBuilder(
    column: $table.navigation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cover => $composableBuilder(
    column: $table.cover,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readPage => $composableBuilder(
    column: $table.readPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readTotal => $composableBuilder(
    column: $table.readTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterName => $composableBuilder(
    column: $table.chapterName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get visited => $composableBuilder(
    column: $table.visited,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saved => $composableBuilder(
    column: $table.saved,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalGalleriesTableOrderingComposer
    extends Composer<_$AppDataBase, $LocalGalleriesTable> {
  $$LocalGalleriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get identity => $composableBuilder(
    column: $table.identity,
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

  ColumnOrderings<String> get endpoint => $composableBuilder(
    column: $table.endpoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get navigation => $composableBuilder(
    column: $table.navigation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cover => $composableBuilder(
    column: $table.cover,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readPage => $composableBuilder(
    column: $table.readPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readTotal => $composableBuilder(
    column: $table.readTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterName => $composableBuilder(
    column: $table.chapterName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get visited => $composableBuilder(
    column: $table.visited,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saved => $composableBuilder(
    column: $table.saved,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalGalleriesTableAnnotationComposer
    extends Composer<_$AppDataBase, $LocalGalleriesTable> {
  $$LocalGalleriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get identity =>
      $composableBuilder(column: $table.identity, builder: (column) => column);

  GeneratedColumn<String> get siteUuid =>
      $composableBuilder(column: $table.siteUuid, builder: (column) => column);

  GeneratedColumn<String> get siteName =>
      $composableBuilder(column: $table.siteName, builder: (column) => column);

  GeneratedColumn<String> get endpoint =>
      $composableBuilder(column: $table.endpoint, builder: (column) => column);

  GeneratedColumn<String> get navigation => $composableBuilder(
    column: $table.navigation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subtitle =>
      $composableBuilder(column: $table.subtitle, builder: (column) => column);

  GeneratedColumn<String> get cover =>
      $composableBuilder(column: $table.cover, builder: (column) => column);

  GeneratedColumn<int> get readPage =>
      $composableBuilder(column: $table.readPage, builder: (column) => column);

  GeneratedColumn<int> get readTotal =>
      $composableBuilder(column: $table.readTotal, builder: (column) => column);

  GeneratedColumn<int> get chapterIndex => $composableBuilder(
    column: $table.chapterIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get chapterName => $composableBuilder(
    column: $table.chapterName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get visited =>
      $composableBuilder(column: $table.visited, builder: (column) => column);

  GeneratedColumn<int> get saved =>
      $composableBuilder(column: $table.saved, builder: (column) => column);
}

class $$LocalGalleriesTableTableManager
    extends
        RootTableManager<
          _$AppDataBase,
          $LocalGalleriesTable,
          LocalGallery,
          $$LocalGalleriesTableFilterComposer,
          $$LocalGalleriesTableOrderingComposer,
          $$LocalGalleriesTableAnnotationComposer,
          $$LocalGalleriesTableCreateCompanionBuilder,
          $$LocalGalleriesTableUpdateCompanionBuilder,
          (
            LocalGallery,
            BaseReferences<_$AppDataBase, $LocalGalleriesTable, LocalGallery>,
          ),
          LocalGallery,
          PrefetchHooks Function()
        > {
  $$LocalGalleriesTableTableManager(
    _$AppDataBase db,
    $LocalGalleriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalGalleriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalGalleriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalGalleriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> identity = const Value.absent(),
                Value<String> siteUuid = const Value.absent(),
                Value<String> siteName = const Value.absent(),
                Value<String> endpoint = const Value.absent(),
                Value<String> navigation = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> subtitle = const Value.absent(),
                Value<String?> cover = const Value.absent(),
                Value<int?> readPage = const Value.absent(),
                Value<int?> readTotal = const Value.absent(),
                Value<int?> chapterIndex = const Value.absent(),
                Value<String?> chapterId = const Value.absent(),
                Value<String?> chapterName = const Value.absent(),
                Value<int?> visited = const Value.absent(),
                Value<int?> saved = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalGalleriesCompanion(
                identity: identity,
                siteUuid: siteUuid,
                siteName: siteName,
                endpoint: endpoint,
                navigation: navigation,
                title: title,
                subtitle: subtitle,
                cover: cover,
                readPage: readPage,
                readTotal: readTotal,
                chapterIndex: chapterIndex,
                chapterId: chapterId,
                chapterName: chapterName,
                visited: visited,
                saved: saved,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String identity,
                required String siteUuid,
                required String siteName,
                required String endpoint,
                required String navigation,
                Value<String?> title = const Value.absent(),
                Value<String?> subtitle = const Value.absent(),
                Value<String?> cover = const Value.absent(),
                Value<int?> readPage = const Value.absent(),
                Value<int?> readTotal = const Value.absent(),
                Value<int?> chapterIndex = const Value.absent(),
                Value<String?> chapterId = const Value.absent(),
                Value<String?> chapterName = const Value.absent(),
                Value<int?> visited = const Value.absent(),
                Value<int?> saved = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalGalleriesCompanion.insert(
                identity: identity,
                siteUuid: siteUuid,
                siteName: siteName,
                endpoint: endpoint,
                navigation: navigation,
                title: title,
                subtitle: subtitle,
                cover: cover,
                readPage: readPage,
                readTotal: readTotal,
                chapterIndex: chapterIndex,
                chapterId: chapterId,
                chapterName: chapterName,
                visited: visited,
                saved: saved,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalGalleriesTable, LocalGallery>(table),
                  BaseReferences<
                    _$AppDataBase,
                    $LocalGalleriesTable,
                    LocalGallery
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalGalleriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDataBase,
      $LocalGalleriesTable,
      LocalGallery,
      $$LocalGalleriesTableFilterComposer,
      $$LocalGalleriesTableOrderingComposer,
      $$LocalGalleriesTableAnnotationComposer,
      $$LocalGalleriesTableCreateCompanionBuilder,
      $$LocalGalleriesTableUpdateCompanionBuilder,
      (
        LocalGallery,
        BaseReferences<_$AppDataBase, $LocalGalleriesTable, LocalGallery>,
      ),
      LocalGallery,
      PrefetchHooks Function()
    >;
typedef $$LocalGalleryTagsTableCreateCompanionBuilder =
    LocalGalleryTagsCompanion Function({
      required String gallery,
      required String category,
      required String label,
      Value<int> rowid,
    });
typedef $$LocalGalleryTagsTableUpdateCompanionBuilder =
    LocalGalleryTagsCompanion Function({
      Value<String> gallery,
      Value<String> category,
      Value<String> label,
      Value<int> rowid,
    });

class $$LocalGalleryTagsTableFilterComposer
    extends Composer<_$AppDataBase, $LocalGalleryTagsTable> {
  $$LocalGalleryTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gallery => $composableBuilder(
    column: $table.gallery,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalGalleryTagsTableOrderingComposer
    extends Composer<_$AppDataBase, $LocalGalleryTagsTable> {
  $$LocalGalleryTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gallery => $composableBuilder(
    column: $table.gallery,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalGalleryTagsTableAnnotationComposer
    extends Composer<_$AppDataBase, $LocalGalleryTagsTable> {
  $$LocalGalleryTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gallery =>
      $composableBuilder(column: $table.gallery, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);
}

class $$LocalGalleryTagsTableTableManager
    extends
        RootTableManager<
          _$AppDataBase,
          $LocalGalleryTagsTable,
          LocalGalleryTag,
          $$LocalGalleryTagsTableFilterComposer,
          $$LocalGalleryTagsTableOrderingComposer,
          $$LocalGalleryTagsTableAnnotationComposer,
          $$LocalGalleryTagsTableCreateCompanionBuilder,
          $$LocalGalleryTagsTableUpdateCompanionBuilder,
          (
            LocalGalleryTag,
            BaseReferences<
              _$AppDataBase,
              $LocalGalleryTagsTable,
              LocalGalleryTag
            >,
          ),
          LocalGalleryTag,
          PrefetchHooks Function()
        > {
  $$LocalGalleryTagsTableTableManager(
    _$AppDataBase db,
    $LocalGalleryTagsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalGalleryTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalGalleryTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalGalleryTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> gallery = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalGalleryTagsCompanion(
                gallery: gallery,
                category: category,
                label: label,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String gallery,
                required String category,
                required String label,
                Value<int> rowid = const Value.absent(),
              }) => LocalGalleryTagsCompanion.insert(
                gallery: gallery,
                category: category,
                label: label,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalGalleryTagsTable, LocalGalleryTag>(table),
                  BaseReferences<
                    _$AppDataBase,
                    $LocalGalleryTagsTable,
                    LocalGalleryTag
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalGalleryTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDataBase,
      $LocalGalleryTagsTable,
      LocalGalleryTag,
      $$LocalGalleryTagsTableFilterComposer,
      $$LocalGalleryTagsTableOrderingComposer,
      $$LocalGalleryTagsTableAnnotationComposer,
      $$LocalGalleryTagsTableCreateCompanionBuilder,
      $$LocalGalleryTagsTableUpdateCompanionBuilder,
      (
        LocalGalleryTag,
        BaseReferences<_$AppDataBase, $LocalGalleryTagsTable, LocalGalleryTag>,
      ),
      LocalGalleryTag,
      PrefetchHooks Function()
    >;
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
  $$LocalGalleriesTableTableManager get localGalleries =>
      $$LocalGalleriesTableTableManager(_db, _db.localGalleries);
  $$LocalGalleryTagsTableTableManager get localGalleryTags =>
      $$LocalGalleryTagsTableTableManager(_db, _db.localGalleryTags);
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
