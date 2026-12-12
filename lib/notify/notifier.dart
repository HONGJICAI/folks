/// 系统通知：权限 + 排期。正式用 [DeviceNotifier]（flutter_local_notifications），
/// 测试和 web 用 [MemoryNotifier]。
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// 一条要发的通知：某天几点、标题、正文。[id] 同一天唯一（用"第几天"）。
@immutable
class PlannedNotice {
  const PlannedNotice(
      {required this.id,
      required this.at,
      required this.title,
      required this.body});
  final int id;
  final DateTime at; // 本地时间
  final String title;
  final String body;

  @override
  String toString() => '$at $title | $body';
}

abstract class Notifier {
  /// 这个平台能不能发系统通知（web 不能：关了网页就收不到）。
  bool get supported;

  /// 系统现在允不允许本 App 发通知。
  Future<bool> allowed();

  /// 弹系统的权限框（Android 13+）。返回最终是否允许。
  Future<bool> request();

  /// 打开系统里本 App 的通知设置页（拒绝过两次后系统不再弹框，只能去这里开）。
  Future<void> openSettings();

  /// 把排好的通知整个换成 [notices]（先清掉旧的待发通知，已经弹出来的不动）。
  Future<void> replaceAll(List<PlannedNotice> notices,
      {required String channelName, required String channelDescription});
}

/// 测试 / web：只记在内存里。
class MemoryNotifier implements Notifier {
  MemoryNotifier(
      {this.supported = true, this.granted = false, this.denies = false});

  @override
  final bool supported;
  bool granted;

  /// 模拟用户在权限框里点"不允许"（或拒绝过两次、系统不再弹）。
  final bool denies;
  int requests = 0;
  List<PlannedNotice> scheduled = const [];

  @override
  Future<bool> allowed() async => supported && granted;

  @override
  Future<bool> request() async {
    requests++;
    return granted = supported && !denies;
  }

  int settingsOpened = 0;

  @override
  Future<void> openSettings() async => settingsOpened++;

  @override
  Future<void> replaceAll(List<PlannedNotice> notices,
      {required String channelName,
      required String channelDescription}) async {
    scheduled = List.unmodifiable(notices);
  }
}

class DeviceNotifier implements Notifier {
  DeviceNotifier._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _channelId = 'reminders';

  /// 启动时调一次：初始化插件、设好本地时区（定时通知按时区算"早上 9 点"）。
  static Future<DeviceNotifier> init() async {
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (e) {
      // 拿不到时区名就挑一个当前 UTC 偏移相同的地区（夏令时切换时可能差一小时），
      // 总比按 UTC 算强。
      debugPrint('读取时区失败：$e');
      final offset = DateTime.now().timeZoneOffset;
      final same = tz.timeZoneDatabase.locations.values
          .where((l) => l.currentTimeZone.offset == offset);
      if (same.isNotEmpty) tz.setLocalLocation(same.first);
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification')),
    );
    return DeviceNotifier._();
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  @override
  bool get supported => true;

  @override
  Future<bool> allowed() async =>
      await _android?.areNotificationsEnabled() ?? false;

  @override
  Future<bool> request() async =>
      await _android?.requestNotificationsPermission() ?? false;

  static const _system = MethodChannel('folks/system');

  @override
  Future<void> openSettings() =>
      _system.invokeMethod<void>('openNotificationSettings');

  @override
  Future<void> replaceAll(List<PlannedNotice> notices,
      {required String channelName,
      required String channelDescription}) async {
    await _plugin.cancelAllPendingNotifications();
    for (final n in notices) {
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.defaultImportance,
          // 锁屏上只显示"有通知"，不露出是谁的生日（系统设置了隐藏敏感内容时）。
          visibility: NotificationVisibility.private,
          // 一天有好几条时正文多行，展开能看全。
          styleInformation: BigTextStyleInformation(n.body),
        ),
      );
      await _plugin.zonedSchedule(
        id: n.id,
        scheduledDate: tz.TZDateTime.from(n.at, tz.local),
        notificationDetails: details,
        // 不精确的定时：不用申请"闹钟"权限，Google Play 也不会多问；差几分钟无所谓。
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: n.title,
        body: n.body,
      );
    }
  }
}
