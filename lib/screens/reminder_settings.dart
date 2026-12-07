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
/// **演示版**：设置都能改、首页范围立即生效；通知权限点一下就算允许，
/// 不真正发通知。接 flutter_local_notifications 时按这里的设置排期。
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

    final notifying = s.leadDays.isNotEmpty;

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
                        onPressed: s.requestNotifications,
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
          Padding(
            padding: const EdgeInsets.fromLTRB(Dim.pad, Dim.pad, Dim.pad, 0),
            child: Text(t.remindersDemoNote,
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}
