import 'dart:math' as math;

import 'arabic_format.dart';

/// تعريف مدينة/محافظة مصرية.
class EgyptianCity {
  const EgyptianCity({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    this.utcOffsetHours = 2.0,
  });

  final String id;
  final String name;
  final double lat;
  final double lng;
  final double utcOffsetHours;
}

/// نتيجة حساب مواقيت الصلاة ليوم واحد.
class DailyPrayerTimes {
  const DailyPrayerTimes({
    required this.fajr,
    required this.shuruq,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  final DateTime fajr;
  final DateTime shuruq;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  DateTime byKey(String key) {
    switch (key) {
      case 'fajr':
        return fajr;
      case 'shuruq':
        return shuruq;
      case 'dhuhr':
        return dhuhr;
      case 'asr':
        return asr;
      case 'maghrib':
        return maghrib;
      default:
        return isha;
    }
  }

  /// يعيد الصلاة القادمة والمدة المتبقية لها.
  ({String key, String name, DateTime time}) nextPrayer(DateTime now) {
    const entries = [
      ('fajr', 'الفجر'),
      ('dhuhr', 'الظهر'),
      ('asr', 'العصر'),
      ('maghrib', 'المغرب'),
      ('isha', 'العشاء'),
    ];
    for (final (k, label) in entries) {
      final t = byKey(k);
      if (t.isAfter(now)) {
        return (key: k, name: label, time: t);
      }
    }
    return (key: 'fajr', name: 'الفجر', time: fajr.add(const Duration(days: 1)));
  }
}

/// حساب فلكي محلي لمواقيت الصلاة وفق الهيئة المصرية العامة للمساحة:
/// زاوية الفجر 19.5° — زاوية العشاء 17.5° — المذهب الشافعي للعصر.
abstract final class EgyptianPrayerCalculator {
  static const double _fajrAngle = 19.5;
  static const double _ishaAngle = 17.5;

  static double _degToRad(double d) => d * math.pi / 180.0;
  static double _radToDeg(double r) => r * 180.0 / math.pi;
  static double _fixAngle(double a) => (a - 360.0 * (a / 360.0).floor());
  static double _fixHour(double h) => (h - 24.0 * (h / 24.0).floor());

  static double _julianDate(int year, int month, int day) {
    var y = year;
    var m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524.5;
  }

  static ({double decl, double eqTime}) _sunPosition(double jd) {
    final d = jd - 2451545.0;
    final g = _fixAngle(357.529 + 0.98560028 * d);
    final q = _fixAngle(280.459 + 0.98564736 * d);
    final l = _fixAngle(
      q + 1.915 * math.sin(_degToRad(g)) + 0.020 * math.sin(_degToRad(2 * g)),
    );
    final e = 23.439 - 0.00000036 * d;
    final ra =
        _radToDeg(math.atan2(math.cos(_degToRad(e)) * math.sin(_degToRad(l)), math.cos(_degToRad(l)))) /
            15.0;
    final eqTime = q / 15.0 - _fixHour(ra);
    final decl = _radToDeg(math.asin(math.sin(_degToRad(e)) * math.sin(_degToRad(l))));
    return (decl: decl, eqTime: eqTime);
  }

  static double _midDay(double jd, double t) {
    final eq = _sunPosition(jd + t).eqTime;
    return _fixHour(12.0 - eq);
  }

  static double _sunAngleTime(double jd, double lat, double angle, double t, {bool ccw = false}) {
    final decl = _sunPosition(jd + t).decl;
    final noon = _midDay(jd, t);
    final num = -math.sin(_degToRad(angle)) - math.sin(_degToRad(decl)) * math.sin(_degToRad(lat));
    final den = math.cos(_degToRad(decl)) * math.cos(_degToRad(lat));
    final cosVal = (num / den).clamp(-1.0, 1.0);
    final v = _radToDeg(math.acos(cosVal)) / 15.0;
    return noon + (ccw ? -v : v);
  }

  static double _asrTime(double jd, double lat, double t) {
    final decl = _sunPosition(jd + t).decl;
    final angle = -_radToDeg(math.atan(1.0 / (1.0 + math.tan(_degToRad((lat - decl).abs())))));
    return _sunAngleTime(jd, lat, angle, t);
  }

  static DateTime _toDateTime(DateTime base, double hours) {
    final h = _fixHour(hours);
    final totalMinutes = (h * 60).round();
    return DateTime(base.year, base.month, base.day, totalMinutes ~/ 60, totalMinutes % 60);
  }

  static DailyPrayerTimes compute(DateTime date, EgyptianCity city) {
    final jd = _julianDate(date.year, date.month, date.day) - city.lng / (15.0 * 24.0);
    final shift = city.utcOffsetHours - city.lng / 15.0;

    final fajr = _sunAngleTime(jd, city.lat, _fajrAngle, 5 / 24, ccw: true) + shift;
    final shuruq = _sunAngleTime(jd, city.lat, 0.833, 6 / 24, ccw: true) + shift;
    final dhuhr = _midDay(jd, 12 / 24) + shift + (1.0 / 60.0);
    final asr = _asrTime(jd, city.lat, 13 / 24) + shift;
    final maghrib = _sunAngleTime(jd, city.lat, 0.833, 18 / 24) + shift;
    final isha = _sunAngleTime(jd, city.lat, _ishaAngle, 18 / 24) + shift;

    return DailyPrayerTimes(
      fajr: _toDateTime(date, fajr),
      shuruq: _toDateTime(date, shuruq),
      dhuhr: _toDateTime(date, dhuhr),
      asr: _toDateTime(date, asr),
      maghrib: _toDateTime(date, maghrib),
      isha: _toDateTime(date, isha),
    );
  }
}

/// تحويل تقريبي فلكي للتاريخ الهجري للعرض الفوري بدون إنترنت.
abstract final class HijriDateHelper {
  static const List<String> _months = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static const List<String> _gregMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static String formatHijri(DateTime date) {
    final jd = EgyptianPrayerCalculator._julianDate(date.year, date.month, date.day).floor();
    var l = jd - 1948440 + 10632;
    final n = ((l - 1) / 10631).floor();
    l = l - 10631 * n + 354;
    final j = (((10985 - l) / 5316).floor()) * (((50 * l) / 17719).floor()) +
        ((l / 5670).floor()) * (((43 * l) / 15238).floor());
    l = l -
        (((30 - j) / 15).floor()) * (((17719 * j) / 50).floor()) -
        ((j / 16).floor()) * (((15238 * j) / 43).floor()) +
        29;
    final month = ((24 * l) / 709).floor();
    final day = l - ((709 * month) / 24).floor();
    final year = 30 * n + j - 30;
    final mName = _months[(month - 1).clamp(0, 11)];
    return '${ArabicFormat.digits(day)} $mName ${ArabicFormat.digits(year)} هـ';
  }

  static String formatGregorian(DateTime date) {
    final mName = _gregMonths[(date.month - 1).clamp(0, 11)];
    return '${ArabicFormat.digits(date.day)} $mName ${ArabicFormat.digits(date.year)} م';
  }
}
