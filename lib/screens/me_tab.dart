import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../backup/backup_controller.dart';
import '../data/dataset_controller.dart';
import '../l10n/l10n.dart';
import '../locale_controller.dart';
import '../lock/lock_controller.dart';
import '../models/person.dart';
import '../kinship/kinship.dart';
import '../settings_controller.dart';
import '../util/repo_watcher.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar.dart';
import 'about_page.dart';
import 'backup_page.dart';
import 'lock_settings.dart';
import 'reminder_settings.dart';
import 'welcome_page.dart';
import 'person_detail.dart';

/// 「我」Tab：自我资料卡 + 设置。（近期提醒已移到首页）
class MeTab extends StatefulWidget {
  const MeTab({super.key});

  @override
  State<MeTab> createState() => _MeTabState();
}

class _MeTabState extends State<MeTab> with RepoWatcherState {
  late Future<List<Person>> _all;

  @override
  void initState() {
    super.initState();
    initRepoWatcher();
    _all = repo.getAllPersons();
  }

  @override
  void reload() {
    if (!mounted) return;
    setState(() {
      _all = repo.getAllPersons();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final inSample =
        context.select<DatasetController, bool>((d) => d.inSample);
    return Scaffold(
      appBar: AppBar(title: Text(t.tabMe)),
      body: ListView(
        children: [
          FutureBuilder<List<Person>>(
            future: _all,
            builder: (context, snap) {
              final people = snap.data ?? const <Person>[];
              Person? self;
              for (final p in people) {
                if (p.isSelf) self = p;
              }
              return _SelfCard(person: self);
            },
          ),
          const SizedBox(height: 8),
          _SectionLabel(t.settingsSection),
          const _LanguageSetting(),
          const _DarkModeSetting(),
          // 外公外婆 / 姥爷姥姥只是中文的说法差异，英文界面用不上。
          if (Localizations.localeOf(context).languageCode == 'zh')
            const _KinDialectSetting(),
          const Divider(height: 24),
          const _RemindersTile(),
          const _LockTile(),
          const _BackupTile(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(t.settingAbout),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const AboutPage())),
          ),
          ListTile(
            leading: const Icon(Icons.auto_stories_outlined),
            title: Text(t.sampleBrowse),
            subtitle: Text(t.sampleNote),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showSamplePicker(context),
          ),
          // 看示例时不给清空（清的是示例，反而让人以为清了自己的数据）。
          if (!inSample) ...[
            const Divider(height: 24),
            ListTile(
              leading: Icon(Icons.delete_forever_outlined,
                  color: Theme.of(context).colorScheme.error),
              title: Text(t.clearData,
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.error)),
              onTap: _clearData,
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _clearData() async {
    final t = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.clearData),
        content: Text(t.clearDataConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t.actionCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(t.actionClear)),
        ],
      ),
    );
    if (ok != true) return;
    await repo.clearAll(selfName: t.tabMe);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.clearDataDone)),
      );
    }
  }
}

class _SelfCard extends StatelessWidget {
  const _SelfCard({this.person});
  final Person? person;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final theme = Theme.of(context);
    if (person == null) {
      return Padding(
        padding: const EdgeInsets.all(Dim.pad),
        child: Text(t.meNoSelf,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      );
    }
    final p = person!;
    final age = p.ageAt(DateTime.now());
    final meta = [
      if (p.customAppellation != null) p.customAppellation!,
      if (age != null) t.ageYears(age),
    ].join(' · ');
    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: Dim.pad, vertical: 8),
      leading: Avatar(name: p.name, photoPath: p.photoPath, radius: 28),
      title: Text(p.displayName, style: theme.textTheme.titleLarge),
      subtitle: meta.isEmpty ? null : Text(meta),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => PersonDetailPage(personId: p.id)),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Dim.pad, 8, Dim.pad, 4),
      child: Text(text,
          style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
              fontSize: 13)),
    );
  }
}

class _LanguageSetting extends StatelessWidget {
  const _LanguageSetting();

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final ctrl = context.watch<LocaleController>();
    final l = ctrl.locale;
    final code = l == null
        ? 'system'
        : (l.scriptCode == 'Hant' ? 'zh_Hant' : l.languageCode);
    // 语言名用各自的文字写，切错了也认得出来。
    final options = {
      'system': t.optionSystem,
      'zh': '简体中文',
      'zh_Hant': '繁體中文',
      'en': 'English',
    };
    return ListTile(
      leading: const Icon(Icons.language),
      title: Text(t.settingLanguage),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(options[code]!,
            style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const Icon(Icons.chevron_right),
      ]),
      onTap: () async {
        final picked = await showDialog<String>(
          context: context,
          builder: (ctx) => SimpleDialog(
            title: Text(t.settingLanguage),
            children: [
              for (final MapEntry(:key, :value) in options.entries)
                ListTile(
                  title: Text(value),
                  trailing: key == code
                      ? Icon(Icons.check,
                          color: Theme.of(ctx).colorScheme.primary)
                      : null,
                  onTap: () => Navigator.pop(ctx, key),
                ),
            ],
          ),
        );
        if (picked == null || !context.mounted) return;
        context.read<LocaleController>().setLocale(switch (picked) {
          'system' => null,
          'zh_Hant' => localeHant,
          final v => Locale(v),
        });
      },
    );
  }
}

class _DarkModeSetting extends StatelessWidget {
  const _DarkModeSetting();

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final settings = context.watch<SettingsController>();
    return ListTile(
      leading: const Icon(Icons.dark_mode_outlined),
      title: Text(t.settingAppearance),
      trailing: SegmentedButton<ThemeMode>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: ThemeMode.system, label: Text(t.optionSystem)),
          ButtonSegment(value: ThemeMode.light, label: Text(t.optionLight)),
          ButtonSegment(value: ThemeMode.dark, label: Text(t.optionDark)),
        ],
        selected: {settings.themeMode},
        onSelectionChanged: (s) =>
            context.read<SettingsController>().setThemeMode(s.first),
      ),
    );
  }
}

/// 称呼习惯：外公外婆 / 姥爷姥姥。称呼本身只有中文，选项不随界面语言翻译。
class _KinDialectSetting extends StatelessWidget {
  const _KinDialectSetting();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    return ListTile(
      leading: const Icon(Icons.record_voice_over_outlined),
      title: Text(context.l10n.settingKinDialect),
      trailing: SegmentedButton<KinDialect>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: KinDialect.standard, label: Text('外公·外婆')),
          ButtonSegment(value: KinDialect.northern, label: Text('姥爷·姥姥')),
        ],
        selected: {settings.kinDialect},
        onSelectionChanged: (s) =>
            context.read<SettingsController>().setKinDialect(s.first),
      ),
    );
  }
}

/// 提醒设置入口：副标题一句话概况；要发通知但系统没允许时标红。
class _RemindersTile extends StatelessWidget {
  const _RemindersTile();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsController>();
    final scheme = Theme.of(context).colorScheme;
    final blocked = s.leadDays.isNotEmpty && !s.notificationsAllowed;
    return ListTile(
      leading: Icon(
          blocked
              ? Icons.notifications_off_outlined
              : Icons.notifications_outlined,
          color: blocked ? scheme.error : null),
      title: Text(context.l10n.settingReminders),
      subtitle: Text(
          blocked
              ? context.l10n.remindersPermissionOff
              : remindersSummary(context, s),
          style: blocked ? TextStyle(color: scheme.error) : null),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ReminderSettingsPage())),
    );
  }
}

class _LockTile extends StatelessWidget {
  const _LockTile();

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final on = context.select<LockController, bool>((c) => c.enabled);
    return ListTile(
      leading: const Icon(Icons.lock_outline),
      title: Text(t.settingAppLock),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(on ? t.statusOn : t.statusOff,
            style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const Icon(Icons.chevron_right),
      ]),
      onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const LockSettingsPage())),
    );
  }
}

/// 备份入口：副标题是上次备份时间；太久没备份就标红。
class _BackupTile extends StatelessWidget {
  const _BackupTile();

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final backup = context.watch<BackupController>();
    final scheme = Theme.of(context).colorScheme;
    final last = backup.lastBackupAt;
    return ListTile(
      leading: Icon(
          backup.overdue ? Icons.warning_amber_rounded : Icons.backup_outlined,
          color: backup.overdue ? scheme.error : null),
      title: Text(t.settingBackup),
      subtitle: Text(
          last == null
              ? t.backupNever
              : t.backupLast(lastBackupLabel(context, last)),
          style: backup.overdue ? TextStyle(color: scheme.error) : null),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const BackupPage())),
    );
  }
}
