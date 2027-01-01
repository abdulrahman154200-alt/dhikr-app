import 'dart:io';

import 'package:dhikr_app/core/widgets/creator_watermark.dart';
import 'package:dhikr_app/data/dhikr_catalog.dart';
import 'package:dhikr_app/data/quran_repository.dart';
import 'package:dhikr_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('QuranRepository loads all 114 surahs, 604 pages, and supports search', () {
    final raw = File('assets/data/quran_uthmani.json').readAsStringSync();
    final repo = QuranRepository.instance;
    repo.loadFromJsonString(raw);

    expect(repo.isLoaded, isTrue);
    expect(repo.surahs.length, 114);
    expect(repo.ayahsOnPage(1).length, 7);
    expect(repo.ayahsOnPage(604).isNotEmpty, isTrue);

    final hits = repo.searchAyahs('كرسيه');
    expect(hits.isNotEmpty, isTrue);
    expect(repo.searchAyahs('الرحمن').isNotEmpty, isTrue);
  });

  test('Egyptian Radio reciters catalog contains verified stream URLs', () {
    expect(DhikrCatalog.reciterById('imran'), isNotNull);
    expect(DhikrCatalog.reciterById('shuaisha'), isNotNull);
    expect(DhikrCatalog.reciterById('ramadan'), isNotNull);
    expect(DhikrCatalog.reciterById('husary')!.hasDirectMoshaf, isTrue);
    expect(DhikrCatalog.reciterById('rifaat')!.moshafStreams.first.surahCount, 31);
    expect(DhikrCatalog.rareRecordings.isNotEmpty, isTrue);
    for (final rec in DhikrCatalog.rareRecordings) {
      expect(rec.audioUrl.startsWith('https://'), isTrue);
    }
  });

  testWidgets('DhikrApp renders Arabic UI, watermark, reciters, Mushaf, and tasbeeh', (tester) async {
    await tester.pumpWidget(const DhikrApp(skipSplash: true, enablePlatformPlugins: false));
    await tester.pump();

    expect(find.text('ذِكر'), findsWidgets);
    expect(find.byType(CreatorWatermarkOverlay), findsOneWidget);

    await tester.tap(find.text('الصوتيات'));
    await tester.pumpAndSettle();
    expect(find.text('دولة التلاوة المصرية'), findsOneWidget);
    expect(find.text('الشيخ محمد عمران'), findsOneWidget);
    expect(find.text('الشيخ أبو العينين شعيشع'), findsOneWidget);
    expect(find.text('الشيخ محمود محمد رمضان'), findsOneWidget);

    await tester.tap(find.text('الأذكار'));
    await tester.pumpAndSettle();
    expect(find.text('اضغط للتسبيح'), findsOneWidget);
    await tester.tap(find.text('اضغط للتسبيح'));
    await tester.pump();
    expect(find.text('١'), findsWidgets);

    await tester.tap(find.text('المصحف'));
    await tester.pumpAndSettle();
    expect(find.text('عبدالرحمن عيد'), findsOneWidget);

    await tester.tap(find.text('المواقيت'));
    await tester.pumpAndSettle();
    expect(find.text('الهيئة المصرية العامة للمساحة'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -550));
    await tester.pumpAndSettle();
    expect(find.textContaining('عبدالرحمن عيد'), findsWidgets);
  });
}
