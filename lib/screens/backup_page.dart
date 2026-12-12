import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../backup/backup_controller.dart';
import '../backup/backup_format.dart';
import '../data/dataset_controller.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../util/dates.dart';

/// 备份与恢复（只针对我的数据，不含示例）。
class BackupPage extends StatefulWidget {
  const BackupPage({super.key});

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  bool _busy = false;

  /// 新提示顶掉旧的，不排队等。
  void _toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  /// 跑一段要转圈的活；出错了提示一下（[rethrowFormat]：文件格式不对的交给调用方）。
  Future<T?> _run<T>(
    Future<T> Function() job, {
    bool rethrowFormat = false,
  }) async {
    setState(() => _busy = true);
    try {
      return await job();
    } on BackupFormatException {
      if (rethrowFormat) rethrow;
      if (mounted) _toast(context.l10n.backupBadFile);
      return null;
    } catch (e, st) {
      debugPrint('备份出错：$e $st');
      if (mounted) _toast(context.l10n.backupFailed('$e'));
      return null;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _backupNow() async {
    final backup = context.read<BackupController>();
    final repo = context.read<DatasetController>().mine; // 只备份我的数据，不含示例
    final chinese = Localizations.localeOf(context).languageCode == 'zh';
    final file = await _run(() => backup.createBackup(repo, chinese: chinese));
    if (file == null || !mounted) return;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => _BackupDoneSheet(
        file: file,
        canShare: backup.storage.canShare,
        onSave: () async {
          if (await backup.saveAs(file) && ctx.mounted) {
            Navigator.pop(ctx, true);
          }
        },
        onShare: () async {
          if (await backup.share(file) && ctx.mounted) {
            Navigator.pop(ctx, true);
          }
        },
      ),
    );
    if (saved == true && mounted) _toast(context.l10n.backupSaved);
  }

  Future<void> _restore() async {
    final t = context.l10n;
    final backup = context.read<BackupController>();
    final repo = context.read<DatasetController>().mine;
    final PendingRestore? pending;
    try {
      pending = await _run<PendingRestore?>(
        backup.pickRestore,
        rethrowFormat: true,
      );
    } on BackupFormatException catch (e) {
      if (mounted) await _showBadFile(e);
      return;
    }
    if (pending == null || !mounted) return;
    final people = (await repo.getAllPersons()).length;
    final events = (await repo.getAllEvents()).length;
    if (!mounted) {
      await pending.close();
      return;
    }
    final contents = t.backupContents(
      pending.people,
      pending.events,
      pending.photos,
    );
    final at = pending.data.exportedAt;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.backupRestoreTitle),
        content: Text(
          t.backupRestoreBody(
            at == null ? t.backupWhenUnknown : _dateLabel(at),
            contents,
            people,
            events,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'backup'),
            child: Text(t.backupNow),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, 'replace'),
            child: Text(t.backupRestoreConfirm),
          ),
        ],
      ),
    );
    if (choice != 'replace') {
      await pending.close();
      // 先把当前数据存一份，再让人决定要不要恢复（重新选文件）。
      if (choice == 'backup' && mounted) await _backupNow();
      return;
    }
    if (!mounted) {
      await pending.close();
      return;
    }
    final done = await _run(() async {
      await backup.restore(repo, pending!);
      return true;
    });
    if (done == true && mounted) _toast(t.backupRestored(contents));
  }

  Future<void> _showBadFile(BackupFormatException e) {
    final t = context.l10n;
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.backupBadFile),
        content: e.tooNew
            ? Text(t.backupTooNew)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.backupBadFileHint),
                  const SizedBox(height: Dim.gap),
                  SelectableText(
                    e.message,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
          ),
        ],
      ),
    );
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
          if (context.watch<DatasetController>().inSample) ...[
            Text(
              t.backupMineOnly,
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: Dim.gap),
          ],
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
                        : scheme.primary,
                  ),
                  const SizedBox(width: Dim.gap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          last == null
                              ? t.backupNever
                              : t.backupLast(lastBackupLabel(context, last)),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (backup.overdue) ...[
                          const SizedBox(height: 4),
                          Text(
                            t.backupOverdue,
                            style: TextStyle(
                              fontSize: 13,
                              color: scheme.onErrorContainer,
                            ),
                          ),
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
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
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
          Text(
            t.backupNote,
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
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

class _BackupDoneSheet extends StatefulWidget {
  const _BackupDoneSheet({
    required this.file,
    required this.canShare,
    required this.onSave,
    required this.onShare,
  });
  final BackupFile file;
  final bool canShare;
  final Future<void> Function() onSave;
  final Future<void> Function() onShare;

  @override
  State<_BackupDoneSheet> createState() => _BackupDoneSheetState();
}

class _BackupDoneSheetState extends State<_BackupDoneSheet> {
  bool _busy = false;

  Future<void> _do(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final theme = Theme.of(context);
    final file = widget.file;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Dim.pad),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(t.backupDone, style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: Dim.gap),
            Text(file.name, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 4),
            Text(
              '${t.backupContents(file.people, file.events, file.photos)}'
              ' · ${formatBytes(file.sizeBytes)}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: Dim.gap),
            Text(t.backupSaveHint, style: theme.textTheme.bodySmall),
            const SizedBox(height: Dim.pad),
            Row(
              children: [
                Expanded(
                  child:
                      (widget.canShare
                      ? OutlinedButton.icon
                      : FilledButton.icon)(
                        onPressed: _busy ? null : () => _do(widget.onSave),
                        icon: const Icon(Icons.save_alt),
                        label: Text(
                          widget.canShare ? t.backupSaveTo : t.backupDownload,
                        ),
                      ),
                ),
                if (widget.canShare) ...[
                  const SizedBox(width: Dim.gap),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _busy ? null : () => _do(widget.onShare),
                      icon: const Icon(Icons.share_outlined),
                      label: Text(t.backupShare),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
