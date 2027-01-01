import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/utils/prayer_calculator.dart';

/// خدمة جدولة تنبيهات الأذان ومواقيت الصلاة محلياً على Android و iOS.
class PrayerNotificationService {
  PrayerNotificationService._();

  static final PrayerNotificationService instance = PrayerNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get _isSupportedMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> init() async {
    if (_initialized || !_isSupportedMobile) return;
    try {
      tz_data.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Africa/Cairo'));

      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwin = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        settings: const InitializationSettings(android: android, iOS: darwin),
      );
      _initialized = true;
    } catch (_) {
      // نتجنب تعطل التطبيق في بيئات الاختبار أو الأجهزة غير المدعومة.
    }
  }

  Future<void> requestPermissions() async {
    if (!_isSupportedMobile) return;
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (_) {}
  }

  Future<void> rescheduleDailyPrayers({
    required EgyptianCity city,
    required Map<String, bool> enabledPrayers,
  }) async {
    if (!_isSupportedMobile) return;
    await init();
    if (!_initialized) return;

    try {
      await _plugin.cancelAll();
      final now = DateTime.now();
      const prayers = [
        (101, 'fajr', 'صلاة الفجر'),
        (102, 'shuruq', 'وقت الشروق'),
        (103, 'dhuhr', 'صلاة الظهر'),
        (104, 'asr', 'صلاة العصر'),
        (105, 'maghrib', 'صلاة المغرب'),
        (106, 'isha', 'صلاة العشاء'),
      ];

      final today = EgyptianPrayerCalculator.compute(now, city);
      final tomorrow = EgyptianPrayerCalculator.compute(now.add(const Duration(days: 1)), city);
      final cairo = tz.getLocation('Africa/Cairo');

      for (final (id, key, label) in prayers) {
        if (!(enabledPrayers[key] ?? false)) continue;
        var target = today.byKey(key);
        if (!target.isAfter(now)) {
          target = tomorrow.byKey(key);
        }
        final scheduled = tz.TZDateTime.from(target, cairo);

        await _plugin.zonedSchedule(
          id: id,
          scheduledDate: scheduled,
          title: 'ذِكر — حان وقت $label',
          body: 'بتوقيت ${city.name} (الهيئة المصرية العامة للمساحة)',
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'dhikr_prayer_channel',
              'مواقيت الصلاة والأذان',
              channelDescription: 'تنبيهات دخول أوقات الصلاة وفق الهيئة المصرية العامة للمساحة',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
        );
      }
    } catch (_) {
      // حماية من أي استثناء في صلاحيات النظام.
    }
  }
}
