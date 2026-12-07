import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../backup/backup_controller.dart';
import '../data/dataset_controller.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../util/dates.dart';

/// 备份与恢复。现在是演示版：按钮都走得通，但不真正写文件 / 恢复数据
/// （见 BackupController）。
class BackupPage extends StatefulWidget {
  const BackupPage({super.key});

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  bool _busy = false;

  /// 新提示顶掉旧的，不排队等。
  void _demo(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _backupNow() async {
    setState(() => _busy = true);
    final file = await context
        .read<BackupController>()
        .createBackup(context.read<DatasetController>().mine); // 只备份我的数据，不含示例
    if (!mounted) return;
    setState(() => _busy = false);
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => _BackupDoneSheet(
          file: file,
          onAction: () {
            Navigator.pop(ctx); // 先关面板，提示才不会被挡住
            _demo(ctx.l10n.backupDemo);
          }),
    );
  }

  Future<void> _restore() async {
    final t = context.l10n;
    final backup = context.read<BackupController>();
    final repo = context.read<DatasetController>().mine;
    final file = await backup.pickBackupFile();
    if (file == null || !mounted) return;
    final people = (await repo.getAllPersons()).length;
    final events = (await repo.getAllEvents()).length;
    if (!mounted) return;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.backupRestoreTitle),
        content: Text(t.backupRestoreBody(
          _dateLabel(file.createdAt),
          t.backupContents(file.people, file.events, file.photos),
          people,
          events,
        )),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(t.actionCancel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, 'backup'),
              child: Text(t.backupNow)),
          FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error),
              onPressed: () => Navigator.pop(ctx, 'replace'),
              child: Text(t.backupRestoreConfirm)),
        ],
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case 'backup':
        await _backupNow(); // 先把当前数据存一份，再让人决定要不要恢复
      case 'replace':
        await backup.restore(file);
        _demo(t.backupRestoreDemo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final backup = context.watch<BackupController>();
    final scheme = Theme.of(context).colorScheme;
    final last = backup.lastBackupAt;

    return Scaffold(
      appBar: AppBar(title: Text(t.settingBackup)),
      body: ListView(
        padding: const EdgeInsets.all(Dim.pad),
        children: [
          // 状态：上次备份时间；太久没备份就标红提醒。
          Card(
            color: backup.overdue ? scheme.errorContainer : null,
            child: Padding(
              padding: const EdgeInsets.all(Dim.pad),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                      backup.overdue
                          ? Icons.warning_amber_rounded
                          : Icons.cloud_done_outlined,
                      color: backup.overdue
                          ? scheme.onErrorContainer
                          : scheme.primary),
                  const SizedBox(width: Dim.gap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            last == null
                                ? t.backupNever
                                : t.backupLast(lastBackupLabel(context, last)),
                            style: Theme.of(context).textTheme.titleMedium),
                        if (backup.overdue) ...[
                          const SizedBox(height: 4),
                          Text(t.backupOverdue,
                              style: TextStyle(
                                  fontSize: 13,
                                  color: scheme.onErrorContainer)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Dim.pad),
          FilledButton.icon(
            onPressed: _busy ? null : _backupNow,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.backup_outlined),
            label: Text(t.backupNow),
          ),
          const SizedBox(height: Dim.gap),
          OutlinedButton.icon(
            onPressed: _busy ? null : _restore,
            icon: const Icon(Icons.settings_backup_restore),
            label: Text(t.backupRestore),
          ),
          const SizedBox(height: Dim.pad),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.backupAuto),
            subtitle: Text(t.backupAutoHint),
            value: backup.autoBackup,
            onChanged: backup.setAutoBackup,
          ),
          if (backup.autoBackup) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t.backupFrequency),
              trailing: SegmentedButton<AutoBackupFrequency>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                      value: AutoBackupFrequency.daily,
                      label: Text(t.backupDaily)),
                  ButtonSegment(
                      value: AutoBackupFrequency.weekly,
                      label: Text(t.backupWeekly)),
                ],
                selected: {backup.frequency},
                onSelectionChanged: (s) => backup.setFrequency(s.first),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t.backupFolder),
              subtitle: Text(backup.folder ?? t.backupFolderNone),
              trailing: const Icon(Icons.folder_open_outlined),
              // 演示：不弹系统文件夹选择器，直接填一个示例位置。
              onTap: () => backup.chooseFolder(t.backupFakeFolder),
            ),
          ],
          const SizedBox(height: Dim.gap),
          Text(t.backupNote,
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

/// "1个月前 · 2026-10-28"；今天备份的显示"今天 · …"。
String lastBackupLabel(BuildContext context, DateTime at) {
  final rel = relativePast(at, DateTime.now(), context.l10n);
  return '$rel · ${_dateLabel(at)}';
}

String _dateLabel(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

class _BackupDoneSheet extends StatelessWidget {
  const _BackupDoneSheet({required this.file, required this.onAction});
  final BackupFile file;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Dim.pad),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Icon(Icons.check_circle, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(t.backupDone, style: theme.textTheme.titleMedium),
            ]),
            const SizedBox(height: Dim.gap),
            Text(file.name, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 4),
            Text(
                '${t.backupContents(file.people, file.events, file.photos)}'
                ' · ${formatBytes(file.sizeBytes)}',
                style: theme.textTheme.bodySmall),
            const SizedBox(height: Dim.pad),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.save_alt),
                  label: Text(t.backupSaveTo),
                ),
              ),
              const SizedBox(width: Dim.gap),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.share_outlined),
                  label: Text(t.backupShare),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
