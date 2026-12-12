import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

import '../data/repository.dart';
import '../storage/prefs.dart';
import 'backup_format.dart';
import 'backup_service.dart';
import 'backup_storage.dart';

/// 打好、还没存走的一份备份（给人看概况，再选「保存到…」或「分享…」）。
class BackupFile {
  BackupFile({required this.archive, required this.data});

  final BackupArchive archive;
  final BackupData data;

  String get name => archive.name;
  int get sizeBytes => archive.sizeBytes;
  int get people => data.people.length;
  int get events => data.events.length;
  int get photos => data.photoCount;
}

/// 选好、校验过、还没恢复的一份备份。用完要 [close]。
class PendingRestore {
  PendingRestore(this._picked, this.data);

  final PickedBackup _picked;
  final BackupData data;

  int get people => data.people.length;
  int get events => data.events.length;
  int get photos => data.photoCount;

  Future<void> close() => _picked.close();
}

/// 备份 / 恢复，以及「多久没备份了」。
///
/// 备份 = 打一个 zip（folks.json + README.md + photos/，见 backup_format.dart），
/// 用户自己存到哪（系统「另存为」/ 分享给网盘）；存走了才算备份过。
/// 恢复 = 选 zip 或单独的 folks.json → 严格校验 → 整份替换。
/// 只备份 / 恢复我的数据，不碰示例。
class BackupController extends ChangeNotifier {
  BackupController({Prefs? prefs, BackupStorage? storage})
    : _prefs = prefs ?? MemoryPrefs(),
      storage = storage ?? MemoryBackupStorage() {
    _lastBackupAt = _read(_lastKey);
    // 从什么时候开始算"该备份了"：第一次打开 App。刚装好不催。
    final since = _read(_sinceKey);
    _since = since ?? clock.now();
    if (since == null) _prefs.set(_sinceKey, _since.toIso8601String());
  }

  static const _lastKey = 'backup.last';
  static const _sinceKey = 'backup.since';

  /// 多久没备份算"该备份了"。
  static const overdueAfter = Duration(days: 30);

  final Prefs _prefs;
  final BackupStorage storage;
  DateTime? _lastBackupAt;
  late final DateTime _since;

  DateTime? get lastBackupAt => _lastBackupAt;

  bool get overdue =>
      clock.now().difference(_lastBackupAt ?? _since) > overdueAfter;

  /// 打一个备份包（还没存走）。
  Future<BackupFile> createBackup(
    FolksRepository repo, {
    required bool chinese,
  }) async {
    final (archive, data) = await buildBackup(
      repo,
      storage,
      now: clock.now(),
      chinese: chinese,
    );
    return BackupFile(archive: archive, data: data);
  }

  /// 存到用户选的位置。存好了返回 true，并记下备份时间。
  Future<bool> saveAs(BackupFile file) async =>
      _done(await storage.saveAs(file.archive));

  /// 分享出去（网盘、聊天…）。
  Future<bool> share(BackupFile file) async =>
      _done(await storage.share(file.archive));

  bool _done(bool ok) {
    if (ok) {
      _lastBackupAt = clock.now();
      _prefs.set(_lastKey, _lastBackupAt!.toIso8601String());
      notifyListeners();
    }
    return ok;
  }

  /// 选一份备份并校验。取消返回 null；不对抛 [BackupFormatException]。
  Future<PendingRestore?> pickRestore() async {
    final picked = await storage.pick();
    if (picked == null) return null;
    try {
      return PendingRestore(picked, readBackup(picked));
    } catch (_) {
      await picked.close();
      rethrow;
    }
  }

  /// 用选好的备份整份替换我的数据。
  Future<void> restore(FolksRepository repo, PendingRestore pending) async {
    try {
      await restoreBackup(repo, storage, pending._picked, pending.data);
    } finally {
      await pending.close();
    }
  }

  DateTime? _read(String key) {
    final v = _prefs.get(key);
    return v == null ? null : DateTime.tryParse(v);
  }
}

/// 文件大小给人看：1.4 MB / 820 KB。
String formatBytes(int bytes) {
  if (bytes >= 1024 * 1024) {
    return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  }
  return '${(bytes / 1024).ceil()} KB';
}
