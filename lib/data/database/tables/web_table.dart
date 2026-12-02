import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

int currentTimestampMillis() => DateTime.now().millisecondsSinceEpoch;

class WebTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get uuid =>
      text().clientDefault(() => const Uuid().v4().toString())();

  TextColumn get blueprint => text()();

  TextColumn get env => text()();

  BlobColumn get favicon =>
      blob().clientDefault(() => Uint8List.fromList([]))();

  IntColumn get lastOpen => integer().clientDefault(currentTimestampMillis)();

  /// 站点级设置覆盖。JSON 缺字段表示跟随全局。
  TextColumn get settings => text().clientDefault(() => '{}')();

  TextColumn get loginCookies => text().clientDefault(() => '')();
}
