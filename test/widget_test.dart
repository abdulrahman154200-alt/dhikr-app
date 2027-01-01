import 'dart:io';

import 'package:dhikr_app/core/utils/arabic_format.dart';
import 'package:dhikr_app/core/widgets/creator_watermark.dart';
import 'package:dhikr_app/data/dhikr_catalog.dart';
import 'package:dhikr_app/data/quran_repository.dart';
import 'package:dhikr_app/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  test('QuranRepository loads all 114 surahs, 604 pages, and supports search', () {
    final raw = File('assets/data/quran_uthmani.json').readAsStringSync();
    final repo = QuranRepository.instance;
    repo.loadFromJsonString(raw);

    expect(repo.isLoaded, isTrue);
    expect(repo.surahs.length, 114);
    expect(repo.ayahsOnPage(1).length, 7);
    expect(repo.ayahsOnPage(604).isNotEmpty, isTrue);
    expect(repo.searchAyahs('كرسيه').isNotEmpty, isTrue);
    expect(repo.searchAyahs('الرحمن').isNotEmpty, isTrue);
  });

  test('Offline Adhan MP3 files exist for every configured muezzin', () {
    expect(DhikrCatalog.muezzins.length, 4);
    for (final m in DhikrCatalog.muezzins) {
      final f = File('android/app/src/main/res/raw/${m.rawResourceName}.mp3');
      expect(f.existsSync(), isTrue, reason: 'Missing raw audio ${m.rawResourceName}.mp3');
      expect(f.lengthSync(), greaterThan(100000));
    }
    final opening = File('assets/audio/opening_minshawi_51_55.mp3');
    expect(opening.existsSync(), isTrue);
    expect(opening.lengthSync(), greaterThan(50000));
  });

  testWidgets('DhikrApp v1.2.0: per-prayer muezzin picker, fast UI, Mushaf, and AR/EN settings',
      (tester) async {
    await tester.pumpWidget(const DhikrApp(skipSplash: true, enablePlatformPlugins: false));
    await _settle(tester);

    expect(find.text('ذِكر'), findsWidgets);
    expect(find.byType(CreatorHeaderBadge), findsOneWidget);

    // الانتقال إلى المواقيت والضغط على صلاة الفجر لفتح صفحة اختيار المؤذن واختبار الأذان
    await tester.tap(find.text('المواقيت'));
    await _settle(tester);
    expect(find.text('الهيئة المصرية العامة للمساحة'), findsOneWidget);
    await tester.tap(find.text('الفجر'));
    await _settle(tester);
    expect(find.text('أذان الفجر'), findsOneWidget);
    expect(find.text('اختبار صوت الأذان الآن'), findsOneWidget);
    expect(find.text('الشيخ محمد عمران'), findsWidgets);
    expect(find.text('الشيخ نصر الدين طوبار'), findsOneWidget);
    expect(find.text('تطبيق على جميع الصلوات'), findsOneWidget);
    await tester.pageBack();
    await _settle(tester);

    // التحقق من شاشة المصحف الواقعي وتوقيع عبدالرحمن عيد
    expect(ArabicFormat.juzName(1), 'الجزء الأول');
    expect(ArabicFormat.juzName(15), 'الجزء الخامس عشر');
    expect(ArabicFormat.juzName(30), 'الجزء الثلاثون');
    await tester.tap(find.text('المصحف'));
    await _settle(tester);
    expect(find.text('عبدالرحمن عيد'), findsOneWidget);
    expect(find.text('الجزء الأول'), findsOneWidget);
    expect(find.text('خط +'), findsOneWidget);
    expect(find.text('خط -'), findsOneWidget);

    // التحقق من الإعدادات: تسجيل الدخول + اللغة الإنجليزية (وبدون قائمة المؤذنين داخل الضبط)
    await tester.tap(find.text('الإعدادات'));
    await _settle(tester);
    expect(find.text('الحساب وتسجيل الدخول'), findsOneWidget);
    await tester.tap(find.textContaining('English'));
    await _settle(tester);
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Account & Sign In'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Adhan & Muezzin Settings'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Adhan & Muezzin Settings'), findsOneWidget);

    // التحقق من شاشة الأذكار والسبحة
    await tester.tap(find.text('Adhkar'));
    await _settle(tester);
    await tester.tap(find.text('Tap to count'));
    await _settle(tester);
    expect(find.text('1'), findsWidgets);
  });
}
