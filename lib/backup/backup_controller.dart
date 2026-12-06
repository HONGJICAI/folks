import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

import '../data/repository.dart';

/// 用 package:clock 取时间：测试里跟着假时间走。
DateTime _now() => clock.now();

/// 自动备份的频率。
enum AutoBackupFrequency { daily, weekly }

/// 一份备份文件的概况（生成后给人看、恢复前确认用）。
class BackupFile {
  const BackupFile({
    required this.name,
    required this.createdAt,
    required this.people,
    required this.events,
    required this.photos,
    required this.sizeBytes,
  });

  final String name; // rel_backup_20261207_0930.json
  final DateTime createdAt;
  final int people;
  final int events;
  final int photos;
  final int sizeBytes;
}

/// 备份 / 恢复 / 自动备份的状态。
///
/// **现在是演示版**：只算出"会备份些什么"，不真正写文件、不弹系统面板、恢复也不动数据。
/// 接存储时：导出 = 全量 JSON（含照片副本）→ share_plus 分享或系统"另存为"；
/// 恢复 = 系统文件选择器挑文件 → 校验 → 整库替换；自动备份 = 用户选一次文件夹
/// （Android SAF 持久授权，不需要存储权限），按频率写入、只保留最近 5 份。
/// 备份格式等 SQLite 表结构定下来再定。
class BackupController extends ChangeNotifier {
  BackupController({DateTime Function()? clock})
      : _clock = clock ?? _now {
    // 演示：假装 40 天前备份过一次，好看到"很久没备份"的提醒。
    _lastBackupAt = _clock().subtract(const Duration(days: 40));
  }

  /// 多久没备份算"该备份了"。
  static const overdueAfter = Duration(days: 30);

  final DateTime Function() _clock;
  DateTime? _lastBackupAt;
  BackupFile? _latest;
  bool _autoBackup = false;
  AutoBackupFrequency _frequency = AutoBackupFrequency.weekly;
  String? _folder;

  DateTime? get lastBackupAt => _lastBackupAt;
  bool get overdue {
    final last = _lastBackupAt;
    return last == null || _clock().difference(last) > overdueAfter;
  }

  bool get autoBackup => _autoBackup;
  AutoBackupFrequency get frequency => _frequency;

  /// 自动备份写到哪个文件夹（给人看的名字）；null = 还没选。
  String? get folder => _folder;

  /// 立即备份。演示版：统计内容、估个大小，记下备份时间。
  Future<BackupFile> createBackup(FolksRepository repo) async {
    final people = await repo.getAllPersons();
    final events = await repo.getAllEvents();
    final photos = events.fold<int>(0, (n, e) => n + e.photoPaths.length) +
        people.where((p) => p.photoPath != null).length;
    await Future<void>.delayed(const Duration(milliseconds: 400)); // 演示：给进度圈一点时间
    final now = _clock();
    final file = BackupFile(
      name: 'rel_backup_${_stamp(now)}.json',
      createdAt: now,
      people: people.length,
      events: events.length,
      photos: photos,
      // 粗估：文字很小，照片副本（压缩后约 250 KB/张）占大头。
      sizeBytes: people.length * 400 + events.length * 600 + photos * 250000,
    );
    _latest = file;
    _lastBackupAt = now;
    notifyListeners();
    return file;
  }

  /// 挑一份备份文件。演示版：不弹文件选择器，直接给最近生成的那份，
  /// 没有就给一份假装是 40 天前的。取消返回 null。
  Future<BackupFile?> pickBackupFile() async {
    if (_latest != null) return _latest;
    final at = _lastBackupAt ?? _clock();
    return BackupFile(
      name: 'rel_backup_${_stamp(at)}.json',
      createdAt: at,
      people: 18,
      events: 9,
      photos: 6,
      sizeBytes: 18 * 400 + 9 * 600 + 6 * 250000,
    );
  }

  /// 用备份整库替换。演示版：什么都不做。
  Future<void> restore(BackupFile file) async {}

  void setAutoBackup(bool on) {
    _autoBackup = on;
    notifyListeners();
  }

  void setFrequency(AutoBackupFrequency f) {
    _frequency = f;
    notifyListeners();
  }

  /// 选自动备份的文件夹。演示版：直接用给定的名字。
  void chooseFolder(String label) {
    _folder = label;
    notifyListeners();
  }

  static String _stamp(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}${two(d.month)}${two(d.day)}_${two(d.hour)}${two(d.minute)}';
  }
}

/// 文件大小给人看：1.4 MB / 820 KB。
String formatBytes(int bytes) {
  if (bytes >= 1024 * 1024) {
    return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  }
  return '${(bytes / 1024).ceil()} KB';
}
