import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/calc.dart';
import '../core/constants.dart';
import '../data/local/app_database.dart';
import '../data/models/pantry_item.dart';

/// Notifikasi lokal H-2/H-1 (PRD bagian 11).
class NotificationService {
  NotificationService(this._db);

  final AppDatabase _db;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _launchedFromNotification = false;
  void Function(String? payload)? _onTap;

  Future<void> init({void Function(String? payload)? onTap}) async {
    if (_initialized) {
      if (onTap != null) _onTap = onTap;
      return;
    }
    _onTap = onTap;
    try {
      tz_data.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
      }

      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      await _plugin.initialize(
        settings: const InitializationSettings(android: android),
        onDidReceiveNotificationResponse: (response) {
          _onTap?.call(response.payload);
        },
      );

      final launch = await _plugin.getNotificationAppLaunchDetails();
      _launchedFromNotification =
          launch?.didNotificationLaunchApp ?? false;
      _initialized = true;
    } catch (error) {
      debugPrint('NotificationService.init gagal: $error');
    }
  }

  bool consumeLaunchTap() {
    final value = _launchedFromNotification;
    _launchedFromNotification = false;
    return value;
  }

  Future<bool> requestPermission() async {
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? true;
    } catch (error) {
      debugPrint('requestPermission gagal: $error');
      return false;
    }
  }

  Future<bool> areNotificationsEnabled() async {
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android == null) return true;
      return await android.areNotificationsEnabled() ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> openNotificationSettings() async {
    try {
      await _plugin.openAppNotificationSettings();
    } catch (error) {
      debugPrint('openAppNotificationSettings gagal: $error');
    }
  }

  Future<bool> _notificationsAllowed() async {
    final value = await _db.getMeta(AppConstants.metaNotifEnabled);
    return value == null || value == '1';
  }

  Future<void> scheduleFor(PantryItem item, DateTime now) async {
    final id = item.id;
    if (id == null) return;
    if (!await _notificationsAllowed()) {
      await cancelFor(id);
      return;
    }
    await cancelFor(id);
    try {
      for (final slot in reminderSlots(id, item.expiresAt, now)) {
        final body = slot.notificationId % 10 == 1
            ? 'Tinggal 2 hari lagi. Yuk dimasak hari ini.'
            : 'Besok kedaluwarsa. Ketuk untuk lihat bahan tersimpan.';
        await _plugin.zonedSchedule(
          id: slot.notificationId,
          title: '${item.name} hampir kedaluwarsa',
          body: body,
          scheduledDate: tz.TZDateTime.from(slot.at, tz.local),
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              AppConstants.notificationChannelId,
              AppConstants.notificationChannelName,
              channelDescription: AppConstants.notificationChannelDescription,
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: 'pantry_item:$id',
        );
      }
    } catch (error) {
      debugPrint('scheduleFor gagal: $error');
    }
  }

  Future<void> cancelFor(int itemId) async {
    try {
      await _plugin.cancel(id: itemId * 10 + 1);
      await _plugin.cancel(id: itemId * 10 + 2);
    } catch (error) {
      debugPrint('cancelFor gagal: $error');
    }
  }

  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (error) {
      debugPrint('cancelAll gagal: $error');
    }
  }

  Future<void> rescheduleAll(List<PantryItem> items) async {
    await cancelAll();
    if (!await _notificationsAllowed()) return;
    final now = DateTime.now();
    for (final item in items) {
      if (item.isActive) await scheduleFor(item, now);
    }
  }

  Future<void> showTest(PantryItem? item) async {
    final now = DateTime.now();
    try {
      await _plugin.show(
        id: 999999,
        title: item == null
            ? 'Tes notifikasi Habisin'
            : '${item.name} hampir kedaluwarsa',
        body: item == null
            ? 'Catat bahan pertamamu agar pengingat bisa dijadwalkan.'
            : 'Tinggal ${daysLeftLabel(daysLeft(item.expiresAt, now)).toLowerCase()}. '
                'Yuk dimasak hari ini.',
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            AppConstants.notificationChannelId,
            AppConstants.notificationChannelName,
            channelDescription: AppConstants.notificationChannelDescription,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        payload: item?.id == null ? null : 'pantry_item:${item!.id}',
      );
    } catch (error) {
      debugPrint('showTest gagal: $error');
    }
  }
}
