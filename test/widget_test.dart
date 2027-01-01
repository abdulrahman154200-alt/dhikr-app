import 'dart:io';

import 'package:dhikr_app/core/widgets/creator_watermark.dart';
import 'package:dhikr_app/data/dhikr_catalog.dart';
import 'package:dhikr_app/data/quran_repository.dart';
import 'package:dhikr_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _settleFrame(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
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

  test('Catalog contains verified Egyptian reciters and Adhan muezzins', () {
    expect(DhikrCatalog.reciterById('imran'), isNotNull);
    expect(DhikrCatalog.reciterById('shuaisha'), isNotNull);
    expect(DhikrCatalog.reciterById('ramadan'), isNotNull);
    expect(DhikrCatalog.reciterById('husary')!.hasDirectMoshaf, isTrue);
    expect(DhikrCatalog.muezzins.length, greaterThanOrEqualTo(5));
    for (final m in DhikrCatalog.muezzins) {
      expect(m.audioUrl.startsWith('https://'), isTrue);
    }
  });

  testWidgets('DhikrApp renders Liquid Glass UI, signature badge, AR/EN switch, and settings',
      (tester) async {
    await tester.pumpWidget(const DhikrApp(skipSplash: true, enablePlatformPlugins: false));
    await _settleFrame(tester);

    // التحقق من الشارة الجانبية الأنيقة باسم عبدالرحمن عيد
    expect(find.text('ذِكر'), findsWidgets);
    expect(find.byType(CreatorHeaderBadge), findsOneWidget);

    // التنقل إلى الصوتيات
    await tester.tap(find.text('الصوتيات'));
    await _settleFrame(tester);
    expect(find.text('دولة التلاوة المصرية'), findsOneWidget);
    expect(find.text('الشيخ محمد عمران'), findsOneWidget);

    // التنقل إلى الأذكار والسبحة واختبار العدّاد
    await tester.tap(find.text('الأذكار'));
    await _settleFrame(tester);
    await tester.tap(find.text('اضغط للتسبيح'));
    await _settleFrame(tester);
    expect(find.text('١'), findsWidgets);

    // التنقل إلى المصحف
    await tester.tap(find.text('المصحف'));
    await _settleFrame(tester);
    expect(find.text('عبدالرحمن عيد'), findsOneWidget);

    // التنقل إلى الإعدادات والتحقق من تسجيل الدخول والمؤذنين وتبديل اللغة للإنجليزية
    await tester.tap(find.text('الإعدادات'));
    await _settleFrame(tester);
    expect(find.text('الحساب وتسجيل الدخول'), findsOneWidget);
    expect(find.textContaining('English'), findsOneWidget);

    await tester.tap(find.textContaining('English'));
    await _settleFrame(tester);
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Account & Sign In'), findsOneWidget);

    // التحقق من وجود المؤذنين في الإعدادات بعد التمرير
    await tester.drag(find.byType(ListView), const Offset(0, -420));
    await _settleFrame(tester);
    expect(find.text('Sheikh Muhammad Imran'), findsOneWidget);
    expect(find.text('Sheikh Nasr El-Din Tobar'), findsOneWidget);
  });
}
