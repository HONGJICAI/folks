import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../settings_controller.dart';
import '../theme/app_theme.dart';

/// "提前几天"的文案：当天 / 提前 3 天。
String leadDayLabel(BuildContext context, int d) =>
    d == 0 ? context.l10n.leadDay0 : context.l10n.leadDayN(d);

/// 「我」页提醒入口的一句话概况：首页显示 30 天内 · 当天、提前 3 天 9:00。
String remindersSummary(BuildContext context, SettingsController s) {
  final t = context.l10n;
  final zh = Localizations.localeOf(context).languageCode == 'zh';
  final leads = s.leadDays.toList()..sort();
  final notify = leads.isEmpty
      ? t.remindersNoNotify
      : '${leads.map((d) => leadDayLabel(context, d)).join(zh ? '、' : ', ')} '
          '${s.notifyTime.format(context)}';
  return t.remindersSummary(s.homeWindowDays, notify);
}

/// 提醒设置：通知权限、几点提醒、提前几天、首页显示范围、新人默认提醒农历生日。
///
/// 通知按这里的设置排期（见 notify/reminder_sync.dart）；web 版不发通知。
class ReminderSettingsPage extends StatelessWidget {
  const ReminderSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final s = context.watch<SettingsController>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget section(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(Dim.pad, Dim.pad, Dim.pad, 4),
          child: Text(text,
              style: theme.textTheme.titleSmall
                  ?.copyWith(color: scheme.primary)),
        );

    Future<void> pickTime() async {
      final picked =
          await showTimePicker(context: context, initialTime: s.notifyTime);
      if (picked != null) s.setNotifyTime(picked);
    }

    final notifying = s.leadDays.isNotEmpty && s.notificationsSupported;

    Future<void> turnOn() async {
      final ok = await s.requestNotifications();
      if (!ok && context.mounted) {
        // 拒绝过两次后系统不再弹框：给个按钮直接去系统设置。
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(t.remindersPermissionDenied),
          action: SnackBarAction(
              label: t.remindersOpenSettings,
              onPressed: s.openNotificationSettings),
        ));
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.settingReminders)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Dim.pad * 2),
        children: [
          section(t.remindersNotifySection),
          // 要发通知但系统没允许：醒目提示，一键去开。
          if (notifying && !s.notificationsAllowed)
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: Dim.pad, vertical: 4),
              child: Card(
                color: scheme.errorContainer,
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(Dim.pad, 8, 8, 8),
                  child: Row(
                    children: [
                      Icon(Icons.notifications_off_outlined,
                          color: scheme.onErrorContainer),
                      const SizedBox(width: Dim.gap),
                      Expanded(
                        child: Text(t.remindersPermissionOff,
                            style: TextStyle(color: scheme.onErrorContainer)),
                      ),
                      TextButton(
                        onPressed: turnOn,
                        child: Text(t.remindersPermissionTurnOn),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (notifying)
            ListTile(
              leading: Icon(Icons.notifications_active_outlined,
                  color: scheme.primary),
              title: Text(t.remindersPermissionOn),
            ),
          if (!s.notificationsSupported)
            ListTile(
              leading: Icon(Icons.notifications_off_outlined,
                  color: scheme.outline),
              title: Text(t.remindersWebNote),
            ),
          ListTile(
            leading: const Icon(Icons.event_note_outlined),
            title: Text(t.remindersLeadDays),
            subtitle: Text(t.remindersLeadHint),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Dim.pad + 40, 0, Dim.pad, 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final d in leadDayChoices)
                  FilterChip(
                    label: Text(leadDayLabel(context, d)),
                    selected: s.leadDays.contains(d),
                    onSelected: (_) => s.toggleLeadDay(d),
                  ),
              ],
            ),
          ),
          ListTile(
            enabled: notifying,
            leading: const Icon(Icons.schedule),
            title: Text(t.remindersTime),
            trailing: Text(s.notifyTime.format(context),
                style: theme.textTheme.titleMedium?.copyWith(
                    color: notifying ? scheme.primary : scheme.outline)),
            onTap: pickTime,
          ),
          const Divider(height: Dim.pad * 2),
          section(t.remindersHomeSection),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: Text(t.remindersHomeWindow),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Dim.pad + 40, 0, Dim.pad, 0),
            child: SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (final d in homeWindowChoices)
                  ButtonSegment(value: d, label: Text(t.remindersDays(d))),
              ],
              selected: {s.homeWindowDays},
              onSelectionChanged: (v) => s.setHomeWindowDays(v.first),
            ),
          ),
          const Divider(height: Dim.pad * 2),
          section(t.remindersLunarSection),
          SwitchListTile(
            secondary: const Icon(Icons.nightlight_outlined),
            title: Text(t.remindersLunarDefault),
            subtitle: Text(t.remindersLunarDefaultHint),
            value: s.lunarByDefault,
            onChanged: s.setLunarByDefault,
          ),
        ],
      ),
    );
  }
}
