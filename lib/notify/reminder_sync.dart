import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../data/dataset_controller.dart';
import '../l10n/l10n.dart';
import '../settings_controller.dart';
import 'reminder_plan.dart';

/// 放在界面最外层，不显示东西：我的数据、提醒设置、界面语言一变，就把系统通知重排一遍。
/// 回到前台时也重排（可能已经过了一天），顺便刷新通知权限的状态。
///
/// 只排"我的数据"，看示例时不会收到示例里的人的提醒。
class ReminderSync extends StatefulWidget {
  const ReminderSync({super.key, required this.child});
  final Widget child;

  @override
  State<ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends State<ReminderSync>
    with WidgetsBindingObserver {
  late final DatasetController _data = context.read<DatasetController>();
  late final SettingsController _settings = context.read<SettingsController>();
  bool _queued = false;
  Future<void> _running = Future.value();

  @override
  void initState() {
    super.initState();
    _data.mine.changes.addListener(_schedule);
    _settings.addListener(_schedule);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.l10n; // 依赖界面语言：换语言后通知文字跟着换
    _schedule();
  }

  @override
  void dispose() {
    _data.mine.changes.removeListener(_schedule);
    _settings.removeListener(_schedule);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _settings.refreshNotificationPermission();
      _schedule();
    }
  }

  /// 同一轮里连着改好几处只排一次；上一次还没排完就接着它后面排。
  void _schedule() {
    if (_queued || !_settings.notifier.supported) return;
    _queued = true;
    scheduleMicrotask(() {
      _queued = false;
      if (!mounted) return;
      final t = context.l10n;
      _running = _running.then((_) => _run(t)).catchError(
          (Object e) => debugPrint('排提醒通知失败：$e'));
    });
  }

  Future<void> _run(AppLocalizations t) async {
    final people = await _data.mine.getAllPersons();
    final notices = planNotices(
      people: people,
      leadDays: _settings.leadDays,
      at: _settings.notifyTime,
      now: DateTime.now(),
      t: t,
    );
    await _settings.notifier.replaceAll(notices,
        channelName: t.notifChannelName,
        channelDescription: t.notifChannelDescription);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
