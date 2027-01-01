import 'dart:convert';

import 'package:flutter/services.dart';

/// آية قرآنية كما وردت في النص العثماني الموثق (quran-uthmani).
class QuranAyah {
  const QuranAyah({
    required this.surahNumber,
    required this.surahName,
    required this.numberInSurah,
    required this.text,
    required this.page,
    required this.juz,
    required this.hizbQuarter,
    required this.isFirstAyahOfSurah,
    required this.revelationType,
    required this.surahVersesCount,
  });

  final int surahNumber;
  final String surahName;
  final int numberInSurah;
  final String text;
  final int page;
  final int juz;
  final int hizbQuarter;
  final bool isFirstAyahOfSurah;
  final String revelationType;
  final int surahVersesCount;

  /// إزالة البسملة من بداية الآية الأولى في السور (عدا الفاتحة والتوبة)
  /// لعرضها في سطر مستقل تحت ترويسة السورة مثل المصحف الورقي.
  String get displayText {
    if (!isFirstAyahOfSurah || surahNumber == 1 || surahNumber == 9) {
      return text;
    }
    const bismillahPrefix = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ ';
    if (text.startsWith(bismillahPrefix)) {
      return text.substring(bismillahPrefix.length).trim();
    }
    return text;
  }
}

/// بيانات السورة للفهرس الكامل (١١٤ سورة).
class QuranSurahMeta {
  const QuranSurahMeta({
    required this.number,
    required this.name,
    required this.revelationType,
    required this.versesCount,
    required this.startPage,
    required this.juzNumber,
  });

  final int number;
  final String name;
  final String revelationType;
  final int versesCount;
  final int startPage;
  final int juzNumber;

  String get shortName => name.replaceFirst('سُورَةُ ', '').trim();
}

/// مستودع المصحف الكامل (٦٠٤ صفحة، ١١٤ سورة، ٦٢٣٦ آية) — يعمل ١٠٠٪ بدون إنترنت.
class QuranRepository {
  QuranRepository._();

  static final QuranRepository instance = QuranRepository._();

  bool _loaded = false;
  final List<QuranSurahMeta> _surahs = [];
  final Map<int, List<QuranAyah>> _pages = {};
  final List<QuranAyah> _allAyahs = [];
  final Map<int, int> _pageToJuz = {};
  final Map<int, String> _pageToSurah = {};

  bool get isLoaded => _loaded;
  List<QuranSurahMeta> get surahs => List.unmodifiable(_surahs);

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    final raw = await rootBundle.loadString('assets/data/quran_uthmani.json');
    loadFromJsonString(raw);
  }

  /// يُستخدم للتحميل الفوري أو داخل اختبارات الوحدات.
  void loadFromJsonString(String rawJson) {
    if (_loaded) return;
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final surahList = decoded['surahs'] as List<dynamic>;

    _surahs.clear();
    _pages.clear();
    _allAyahs.clear();
    _pageToJuz.clear();
    _pageToSurah.clear();

    for (final sRaw in surahList) {
      final s = sRaw as Map<String, dynamic>;
      final sNum = s['n'] as int;
      final sName = s['name'] as String;
      final sType = s['type'] as String;
      final sCount = s['count'] as int;
      final sStartPage = s['p'] as int;
      final sJuz = s['j'] as int;

      _surahs.add(
        QuranSurahMeta(
          number: sNum,
          name: sName,
          revelationType: sType,
          versesCount: sCount,
          startPage: sStartPage,
          juzNumber: sJuz,
        ),
      );

      final ayahsRaw = s['ayahs'] as List<dynamic>;
      for (final aRaw in ayahsRaw) {
        final a = aRaw as Map<String, dynamic>;
        final page = a['p'] as int;
        final juz = a['j'] as int;
        final nInSurah = a['n'] as int;
        final ayah = QuranAyah(
          surahNumber: sNum,
          surahName: sName,
          numberInSurah: nInSurah,
          text: a['t'] as String,
          page: page,
          juz: juz,
          hizbQuarter: a['h'] as int,
          isFirstAyahOfSurah: nInSurah == 1,
          revelationType: sType,
          surahVersesCount: sCount,
        );
        _pages.putIfAbsent(page, () => []).add(ayah);
        _allAyahs.add(ayah);
        _pageToJuz.putIfAbsent(page, () => juz);
        _pageToSurah.putIfAbsent(page, () => sName);
      }
    }
    _loaded = true;
  }

  List<QuranAyah> ayahsOnPage(int page) => _pages[page] ?? const [];

  String surahNameForPage(int page) => _pageToSurah[page] ?? 'سُورَةُ ٱلْفَاتِحَةِ';

  int juzForPage(int page) => _pageToJuz[page] ?? 1;

  int firstPageForJuz(int juz) {
    for (var p = 1; p <= 604; p++) {
      if (_pageToJuz[p] == juz) return p;
    }
    return 1;
  }

  /// إزالة التشكيل لتسهيل البحث السريع في الآيات والسور.
  static String normalizeArabic(String input) {
    return input
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]'), '')
        .replaceAll('ٱ', 'ا')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .trim();
  }

  List<QuranAyah> searchAyahs(String query, {int limit = 40}) {
    final norm = normalizeArabic(query);
    if (norm.length < 2) return const [];
    final results = <QuranAyah>[];
    for (final ayah in _allAyahs) {
      if (normalizeArabic(ayah.text).contains(norm)) {
        results.add(ayah);
        if (results.length >= limit) break;
      }
    }
    return results;
  }
}
