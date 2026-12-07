import 'package:drift/drift.dart';

part 'folks_db.g.dart';

/// 「我的数据」的 SQLite 库。表结构在 folks.drift（说明见 docs/schema.md）。
@DriftDatabase(include: {'folks.drift'})
class FolksDb extends _$FolksDb {
  FolksDb(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        beforeOpen: (details) async {
          // SQLite 默认不检查外键，每次连接都要打开（删人级联清关系、回忆绑定靠它）。
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
