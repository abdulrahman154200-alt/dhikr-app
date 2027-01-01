import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/utils/prayer_calculator.dart';
import '../data/dhikr_catalog.dart';

/// خدمة جدولة تنبيهات الأذان الفعلية بأصوات مؤذني إذاعة القرآن الكريم المدمجة محلياً (Offline).
class PrayerNotificationService {
  PrayerNotificationService._();

  static final PrayerNotificationService instance = PrayerNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get _isSupportedMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  String _channelIdFor(AdhanMuezzin m) => 'dhikr_adhan_v3_${m.rawResourceName}';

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

      // إنشاء قناة صوتية مخصصة لكل مؤذن حتى يضمن أندرويد تشغيل صوت المؤذن المختار فعلياً.
      final androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        for (final m in DhikrCatalog.muezzins) {
          await androidPlugin.createNotificationChannel(
            AndroidNotificationChannel(
              _channelIdFor(m),
              'أذان — ${m.nameAr}',
              description: 'تنبيهات دخول أوقات الصلاة بصوت ${m.nameAr}',
              importance: Importance.max,
              playSound: true,
              enableVibration: true,
              audioAttributesUsage: AudioAttributesUsage.alarm,
              sound: RawResourceAndroidNotificationSound(m.rawResourceName),
            ),
          );
        }
      }
      _initialized = true;
    } catch (_) {
      // نتجنب تعطل التطبيق في بيئات الاختبار أو الأجهزة غير المدعومة.
    }
  }

  Future<void> requestPermissions() async {
    if (!_isSupportedMobile) return;
    await init();
    try {
      final androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
      await androidPlugin?.requestExactAlarmsPermission();

      await _plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (_) {}
  }

  NotificationDetails _detailsFor(AdhanMuezzin muezzin) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelIdFor(muezzin),
        'أذان — ${muezzin.nameAr}',
        channelDescription: 'تنبيهات دخول أوقات الصلاة بصوت ${muezzin.nameAr}',
        importance: Importance.max,
        priority: Priority.max,
        playSound: true,
        enableVibration: true,
        category: AndroidNotificationCategory.alarm,
        visibility: NotificationVisibility.public,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        sound: RawResourceAndroidNotificationSound(muezzin.rawResourceName),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
      ),
    );
  }

  /// إرسال إشعار اختبار فوري لتجربة صوت الأذان الحقيقي المختار على الهاتف.
  Future<void> sendTestAdhan({
    required AdhanMuezzin muezzin,
    required String prayerLabel,
    required String cityName,
  }) async {
    if (!_isSupportedMobile) return;
    await init();
    await requestPermissions();
    try {
      await _plugin.show(
        id: 999,
        title: 'ذِكر — اختبار أذان $prayerLabel',
        body: 'بصوت ${muezzin.nameAr} • بتوقيت $cityName',
        notificationDetails: _detailsFor(muezzin),
      );
    } catch (_) {}
  }

  /// جدولة مواقيت الصلاة للـ 3 أيام القادمة بدقة عالية وبصوت المؤذن المحدد لكل صلاة.
  Future<void> rescheduleDailyPrayers({
    required EgyptianCity city,
    required Map<String, bool> enabledPrayers,
    required String Function(String prayerKey) muezzinIdForPrayer,
  }) async {
    if (!_isSupportedMobile) return;
    await init();
    if (!_initialized) return;

    try {
      await _plugin.cancelAll();
      final now = DateTime.now();
      const prayers = [
        (1, 'fajr', 'صلاة الفجر'),
        (2, 'shuruq', 'وقت الشروق'),
        (3, 'dhuhr', 'صلاة الظهر'),
        (4, 'asr', 'صلاة العصر'),
        (5, 'maghrib', 'صلاة المغرب'),
        (6, 'isha', 'صلاة العشاء'),
      ];

      final cairo = tz.getLocation('Africa/Cairo');

      for (var dayOffset = 0; dayOffset < 3; dayOffset++) {
        final dayDate = now.add(Duration(days: dayOffset));
        final times = EgyptianPrayerCalculator.compute(dayDate, city);

        for (final (slot, key, label) in prayers) {
          if (!(enabledPrayers[key] ?? false)) continue;
          final target = times.byKey(key);
          if (!target.isAfter(now)) continue;

          final muezzin = DhikrCatalog.muezzinById(muezzinIdForPrayer(key));
          final scheduled = tz.TZDateTime.from(target, cairo);
          final id = (dayOffset + 1) * 100 + slot;

          try {
            await _plugin.zonedSchedule(
              id: id,
              scheduledDate: scheduled,
              title: 'ذِكر — حان وقت $label',
              body: 'بصوت ${muezzin.nameAr} • بتوقيت ${city.name}',
              androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
              notificationDetails: _detailsFor(muezzin),
            );
          } catch (_) {
            // fallback إذا رفض النظام المنبّه الدقيق
            await _plugin.zonedSchedule(
              id: id,
              scheduledDate: scheduled,
              title: 'ذِكر — حان وقت $label',
              body: 'بصوت ${muezzin.nameAr} • بتوقيت ${city.name}',
              androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
              notificationDetails: _detailsFor(muezzin),
            );
          }
        }
      }
    } catch (_) {
      // حماية من أي استثناء في صلاحيات النظام.
    }
  }
}
