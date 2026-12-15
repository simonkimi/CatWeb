import 'package:drift/drift.dart';

enum OfflineStatus { queued, scanning, downloading, paused, failed, complete }

@DataClassName('OfflineTask')
class OfflineCacheTable extends Table {
  TextColumn get id => text()();
  // No FK to WebTable. Local books outlive the site.
  TextColumn get siteUuid => text()();
  TextColumn get siteName => text()();
  TextColumn get title => text()();
  TextColumn get identity => text()();
  TextColumn get quality => text()();
  TextColumn get direction => text()();
  TextColumn get displayMode => text()();
  TextColumn get source => text().nullable()();
  TextColumn get status => textEnum<OfflineStatus>()();
  IntColumn get created => integer()();
  IntColumn get total => integer().nullable()();
  IntColumn get completed => integer().withDefault(const Constant(0))();
  IntColumn get bytes => integer().withDefault(const Constant(0))();
  TextColumn get message => text().nullable()();
  IntColumn get cover => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('OfflinePage')
class OfflineCacheImageTable extends Table {
  TextColumn get taskId => text()();
  IntColumn get position => integer()();
  TextColumn get path => text()();
  TextColumn get quality => text()();
  // Display metadata is retained after the network descriptor is discarded.
  TextColumn get geometry => text()();
  TextColumn get descriptor => text().nullable()();
  TextColumn get target => text().nullable()();
  IntColumn get size => integer().nullable()();
  TextColumn get error => text().nullable()();
  @override
  Set<Column> get primaryKey => {taskId, position};
}
