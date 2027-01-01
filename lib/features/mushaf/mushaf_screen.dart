import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_brand.dart';
import '../../core/theme/dhikr_theme.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/widgets/mamluk_ornaments.dart';
import '../../data/dhikr_catalog.dart';
import '../../data/quran_repository.dart';
import '../../state/dhikr_controller.dart';

/// شاشة المصحف الواقعي (٦٠٤ صفحة — ١١٤ سورة — ٦٢٣٦ آية) بخط AmiriQuran المدمج محلياً.
/// تحاكي صفحات المصحف الورقي الحقيقي مع ظل كعب الكتاب، إطار مملوكي مذهّب، ووضع القراءة الكاملة.
class MushafScreen extends StatefulWidget {
  const MushafScreen({super.key, required this.controller});

  final DhikrController controller;

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  late final PageController _pageController;
  bool _showChrome = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.controller.mushafPage - 1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _jumpToPage(int page) {
    final target = page.clamp(1, 604);
    widget.controller.setMushafPage(target);
    if (_pageController.hasClients) {
      _pageController.jumpToPage(target - 1);
    }
  }

  void _openIndexSheet(BuildContext context) {
    final p = widget.controller.palette;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return _MushafIndexSheet(
          controller: widget.controller,
          onSelectPage: (page) {
            Navigator.pop(ctx);
            _jumpToPage(page);
          },
        );
      },
    );
  }

  Future<void> _copyCurrentPage(BuildContext context, int page) async {
    final ayahs = QuranRepository.instance.ayahsOnPage(page);
    if (ayahs.isEmpty) return;
    final text = ayahs.map((a) => '${a.text} ﴿${ArabicFormat.digits(a.numberInSurah)}﴾').join(' ');
    await Clipboard.setData(
      ClipboardData(text: '$text\n— تطبيق ذِكر (صفحة ${ArabicFormat.digits(page)})'),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم نسخ آيات صفحة ${ArabicFormat.digits(page)}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _playCurrentPageSurah(int page) async {
    final c = widget.controller;
    final ayahs = QuranRepository.instance.ayahsOnPage(page);
    final surahNumber = ayahs.isNotEmpty ? ayahs.first.surahNumber : 1;
    final reciter = DhikrCatalog.reciterById(c.activeReciterId);
    final playable = (reciter != null && reciter.hasDirectMoshaf)
        ? reciter
        : DhikrCatalog.reciterById('husary')!;
    final moshafIdx =
        c.activeMoshafIndex < playable.moshafStreams.length ? c.activeMoshafIndex : 0;
    final moshaf = playable.moshafStreams[moshafIdx];
    final targetSurah = moshaf.supportsSurah(surahNumber) ? surahNumber : moshaf.sortedSurahs.first;
    await c.playSurahStream(
      reciter: playable,
      moshafIndex: moshafIdx,
      surahNumber: targetSurah,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = c.palette;
    final s = c.strings;
    final ar = s.isAr;
    final currentPage = c.mushafPage;
    final bookmarked = c.isPageBookmarked(currentPage);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          _showChrome ? 8 : 4,
          _showChrome ? 6 : 4,
          _showChrome ? 8 : 4,
          _showChrome ? 6 : 4,
        ),
        child: Column(
          children: [
            // شريط الأدوات (يختفي/يظهر بلمسة على صفحة المصحف لتجربة قراءة واقعية كاملة)
            if (_showChrome) ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _ActionPill(
                      palette: p,
                      icon: Icons.format_list_bulleted_rounded,
                      label: s.indexAndSearch,
                      onTap: () => _openIndexSheet(context),
                    ),
                    const SizedBox(width: 6),
                    _ActionPill(
                      palette: p,
                      icon: Icons.copy_rounded,
                      label: s.copyBtn,
                      onTap: () => _copyCurrentPage(context, currentPage),
                    ),
                    const SizedBox(width: 6),
                    _ActionPill(
                      palette: p,
                      icon: Icons.headphones_rounded,
                      label: s.listenBtn,
                      color: p.lapisText,
                      bg: p.lapis.withValues(alpha: 0.14),
                      onTap: () => _playCurrentPageSurah(currentPage),
                    ),
                    const SizedBox(width: 6),
                    _ActionPill(
                      palette: p,
                      icon: bookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                      label: bookmarked ? s.savedBtn : s.bookmarkBtn,
                      color: bookmarked ? p.gold : p.inkMuted,
                      bg: bookmarked ? p.goldSoft : p.surface,
                      borderColor: bookmarked ? p.gold : p.border,
                      onTap: () => c.toggleBookmark(currentPage),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
            ],

            // صفحات المصحف الورقية الحقيقية ٦٠٤ صفحة
            Expanded(
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: 604,
                  onPageChanged: (idx) => c.setMushafPage(idx + 1),
                  itemBuilder: (_, idx) {
                    final pageNum = idx + 1;
                    return GestureDetector(
                      onTap: () => setState(() => _showChrome = !_showChrome),
                      child: RepaintBoundary(
                        child: _PhysicalMushafPage(
                          palette: p,
                          pageNumber: pageNum,
                          fontSize: c.mushafFontSize,
                          isBookmarked: c.isPageBookmarked(pageNum),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            if (_showChrome) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _ActionPill(
                    palette: p,
                    icon: Icons.chevron_right_rounded,
                    label: s.prevBtn,
                    onTap: currentPage > 1 ? () => _jumpToPage(currentPage - 1) : null,
                  ),
                  InkWell(
                    onTap: () => _openIndexSheet(context),
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      child: Text(
                        '${s.pageLabel} ${ArabicFormat.digits(currentPage, arabic: ar)} ${s.ofLabel} ${ArabicFormat.digits(604, arabic: ar)}',
                        style: TextStyle(fontSize: 12, color: p.inkMuted, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  _ActionPill(
                    palette: p,
                    icon: Icons.chevron_left_rounded,
                    label: s.nextBtn,
                    onTap: currentPage < 604 ? () => _jumpToPage(currentPage + 1) : null,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// صفحة مصحف ورقية واقعية مع ظل الكعب (العمود الفقري للكتاب) وإطار مملوكي مذهّب مرسوم بـ CustomPainter.
class _PhysicalMushafPage extends StatelessWidget {
  const _PhysicalMushafPage({
    required this.palette,
    required this.pageNumber,
    required this.fontSize,
    required this.isBookmarked,
  });

  final DhikrPalette palette;
  final int pageNumber;
  final double fontSize;
  final bool isBookmarked;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final isDark = p.isDark;
    final isOddPage = pageNumber.isOdd; // صفحة يمنى في المصحف العربي (الكعب على اليسار)
    final isOpeningSpread = pageNumber == 1 || pageNumber == 2;

    final paperColor = isDark
        ? const Color(0xFF131B18)
        : (p.mode == DhikrThemeMode.papyrus ? const Color(0xFFFCF4DF) : const Color(0xFFFAF7F0));

    final repo = QuranRepository.instance;
    final ayahs = repo.isLoaded ? repo.ayahsOnPage(pageNumber) : const <QuranAyah>[];
    final surahHeader = repo.isLoaded ? repo.surahNameForPage(pageNumber) : 'سُورَةُ ٱلْفَاتِحَةِ';
    final juz = repo.isLoaded ? repo.juzForPage(pageNumber) : 1;

    final spineShadowColor = isDark
        ? Colors.black.withValues(alpha: 0.45)
        : const Color(0xFF7B6232).withValues(alpha: 0.17);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
      decoration: BoxDecoration(
        color: paperColor,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(isOddPage ? 10 : 4),
          bottomRight: Radius.circular(isOddPage ? 10 : 4),
          topLeft: Radius.circular(isOddPage ? 4 : 10),
          bottomLeft: Radius.circular(isOddPage ? 4 : 10),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.14),
            blurRadius: 8,
            offset: Offset(isOddPage ? 2 : -2, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          // ظل كعب المصحف (الجهة الداخلية للكتاب)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    begin: isOddPage ? Alignment.centerLeft : Alignment.centerRight,
                    end: isOddPage ? Alignment.centerRight : Alignment.centerLeft,
                    stops: const [0.0, 0.06, 0.14, 1.0],
                    colors: [
                      spineShadowColor,
                      spineShadowColor.withValues(alpha: isDark ? 0.18 : 0.06),
                      Colors.transparent,
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // الإطار المخطوطاتي المذهّب المزدوج بالزوايا الهندسية
          Positioned.fill(
            child: CustomPaint(
              painter: _MushafFramePainter(
                goldColor: p.gold,
                emeraldColor: p.emerald,
                isOpening: isOpeningSpread,
              ),
            ),
          ),

          // شريط العلامة المرجعية القرمزية أعلى الصفحة مثل المصحف الورقي
          if (isBookmarked)
            Positioned(
              top: 4,
              left: isOddPage ? null : 24,
              right: isOddPage ? 24 : null,
              child: const Icon(
                Icons.bookmark_rounded,
                color: Color(0xFFB33A2E),
                size: 24,
              ),
            ),

          // محتوى الصفحة
          Padding(
            padding: EdgeInsets.fromLTRB(
              isOpeningSpread ? 22 : 17,
              isOpeningSpread ? 20 : 12,
              isOpeningSpread ? 22 : 17,
              isOpeningSpread ? 18 : 10,
            ),
            child: Column(
              children: [
                // الترويسة العلوية المتبادلة مثل المصحف المطبوع
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isOddPage ? 'الجزء ${ArabicFormat.digits(juz)}' : surahHeader,
                        style: DhikrTextStyles.heritage(
                          size: 13.5,
                          color: p.emeraldText,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        isOddPage ? surahHeader : 'الجزء ${ArabicFormat.digits(juz)}',
                        style: DhikrTextStyles.heritage(
                          size: 13.5,
                          color: p.emeraldText,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),

                // الآيات الكريمة بخط AmiriQuran الحقيقي
                Expanded(
                  child: ayahs.isEmpty
                      ? Center(
                          child: MamlukStar(size: 30, color: p.gold),
                        )
                      : isOpeningSpread
                          ? Center(
                              child: SingleChildScrollView(
                                physics: const BouncingScrollPhysics(),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: _buildPageBlocks(ayahs, p, fontSize + 1, centered: true),
                                ),
                              ),
                            )
                          : SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: _buildPageBlocks(ayahs, p, fontSize, centered: false),
                              ),
                            ),
                ),

                // ميدالية رقم الصفحة في الهامش السفلي مع توقيع خفيف
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppBrand.appName,
                        style: DhikrTextStyles.heritage(
                          size: 10,
                          color: p.inkMuted.withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: paperColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.gold, width: 1.1),
                      ),
                      child: Text(
                        ArabicFormat.digits(pageNumber),
                        style: DhikrTextStyles.heritage(
                          size: 13,
                          color: p.gold,
                          height: 1.1,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        AppBrand.creatorName,
                        textAlign: TextAlign.end,
                        style: DhikrTextStyles.heritage(
                          size: 10,
                          color: p.inkMuted.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPageBlocks(
    List<QuranAyah> ayahs,
    DhikrPalette p,
    double size, {
    required bool centered,
  }) {
    final blocks = <Widget>[];
    final currentSpanBuffer = <InlineSpan>[];
    int? prevHizbQuarter;

    void flushBuffer() {
      if (currentSpanBuffer.isEmpty) return;
      blocks.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text.rich(
            TextSpan(children: List<InlineSpan>.from(currentSpanBuffer)),
            textAlign: centered ? TextAlign.center : TextAlign.justify,
            textDirection: TextDirection.rtl,
          ),
        ),
      );
      currentSpanBuffer.clear();
    }

    for (final a in ayahs) {
      if (a.isFirstAyahOfSurah) {
        flushBuffer();
        blocks.add(
          _SurahOrnamentalBanner(
            surahName: a.surahName,
            revelation: a.revelationType,
            versesCount: a.surahVersesCount,
            palette: p,
          ),
        );

        if (a.surahNumber != 1 && a.surahNumber != 9) {
          blocks.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                textAlign: TextAlign.center,
                style: DhikrTextStyles.quran(size: size, color: p.ink, height: 1.75),
              ),
            ),
          );
        }
      }

      // علامة ربع الحزب ۞
      if (prevHizbQuarter != null && a.hizbQuarter != prevHizbQuarter) {
        currentSpanBuffer.add(
          TextSpan(
            text: '۞ ',
            style: TextStyle(
              fontSize: size * 0.9,
              color: p.emeraldText,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      }
      prevHizbQuarter = a.hizbQuarter;

      currentSpanBuffer.add(
        TextSpan(
          text: '${a.displayText} ',
          style: DhikrTextStyles.quran(size: size, color: p.ink, height: 2.02),
        ),
      );
      currentSpanBuffer.add(
        TextSpan(
          text: '﴿${ArabicFormat.digits(a.numberInSurah)}﴾ ',
          style: DhikrTextStyles.quran(
            size: size * 0.80,
            color: p.gold,
            height: 2.02,
          ),
        ),
      );
    }

    flushBuffer();
    return blocks;
  }
}

/// إطار الصفحة المذهّب المزدوج بزوايا نجمة مملوكية مصغرة (سريع جداً مع CustomPainter).
class _MushafFramePainter extends CustomPainter {
  _MushafFramePainter({
    required this.goldColor,
    required this.emeraldColor,
    required this.isOpening,
  });

  final Color goldColor;
  final Color emeraldColor;
  final bool isOpening;

  @override
  void paint(Canvas canvas, Size size) {
    final outerPaint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = isOpening ? 2.4 : 1.7;

    final innerPaint = Paint()
      ..color = emeraldColor.withValues(alpha: isOpening ? 0.85 : 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isOpening ? 1.4 : 0.95;

    final outerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(5, 5, size.width - 10, size.height - 10),
      const Radius.circular(8),
    );
    final innerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(9.5, 9.5, size.width - 19, size.height - 19),
      const Radius.circular(6),
    );

    canvas.drawRRect(outerRect, outerPaint);
    canvas.drawRRect(innerRect, innerPaint);

    if (isOpening) {
      final thirdPaint = Paint()
        ..color = goldColor.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(14, 14, size.width - 28, size.height - 28),
          const Radius.circular(5),
        ),
        thirdPaint,
      );
    }

    // زخرفة الزوايا الأربع
    final rosettePaint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.fill;
    final corners = [
      const Offset(9.5, 9.5),
      Offset(size.width - 9.5, 9.5),
      Offset(9.5, size.height - 9.5),
      Offset(size.width - 9.5, size.height - 9.5),
    ];
    for (final c in corners) {
      canvas.drawCircle(c, isOpening ? 3.8 : 2.6, rosettePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MushafFramePainter oldDelegate) =>
      oldDelegate.goldColor != goldColor ||
      oldDelegate.emeraldColor != emeraldColor ||
      oldDelegate.isOpening != isOpening;
}

/// ترويسة السورة المخطوطاتية المزخرفة مثل المصاحف المصرية المطبوعة.
class _SurahOrnamentalBanner extends StatelessWidget {
  const _SurahOrnamentalBanner({
    required this.surahName,
    required this.revelation,
    required this.versesCount,
    required this.palette,
  });

  final String surahName;
  final String revelation;
  final int versesCount;
  final DhikrPalette palette;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            p.emerald.withValues(alpha: 0.14),
            p.goldSoft,
            p.emerald.withValues(alpha: 0.14),
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.gold, width: 1.35),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              MamlukStar(size: 16, color: p.gold),
              const SizedBox(width: 4),
              Text(
                revelation,
                style: TextStyle(fontSize: 9.5, color: p.inkMuted, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          Text(
            surahName,
            style: DhikrTextStyles.heritage(size: 19, color: p.emeraldText, height: 1.15),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${ArabicFormat.digits(versesCount)} آية',
                style: TextStyle(fontSize: 9.5, color: p.inkMuted, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 4),
              MamlukStar(size: 16, color: p.gold),
            ],
          ),
        ],
      ),
    );
  }
}

class _MushafIndexSheet extends StatefulWidget {
  const _MushafIndexSheet({
    required this.controller,
    required this.onSelectPage,
  });

  final DhikrController controller;
  final ValueChanged<int> onSelectPage;

  @override
  State<_MushafIndexSheet> createState() => _MushafIndexSheetState();
}

class _MushafIndexSheetState extends State<_MushafIndexSheet> {
  int _tab = 0;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    final s = widget.controller.strings;
    final ar = s.isAr;
    final repo = QuranRepository.instance;
    final bookmarks = widget.controller.sortedBookmarks;
    final filteredSurahs = _query.trim().isEmpty
        ? repo.surahs
        : repo.surahs
            .where(
              (su) => QuranRepository.normalizeArabic(su.name)
                  .contains(QuranRepository.normalizeArabic(_query)),
            )
            .toList();
    final ayahHits = _tab == 3 ? repo.searchAyahs(_query) : const <QuranAyah>[];

    return FractionallySizedBox(
      heightFactor: 0.82,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: p.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: p.bgAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  children: [
                    _miniTab(s.surahsTab, 0, p),
                    _miniTab(s.juzsTab, 1, p),
                    _miniTab(s.bookmarksTab, 2, p),
                    _miniTab(s.searchTab, 3, p),
                  ],
                ),
              ),
              if (_tab == 0 || _tab == 3) ...[
                const SizedBox(height: 10),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: _tab == 0 ? s.searchSurahHint : s.searchAyahHint,
                    prefixIcon: Icon(Icons.search_rounded, color: p.gold),
                    filled: true,
                    fillColor: p.bgAlt,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: p.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: p.border),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Expanded(
                child: _tab == 0
                    ? ListView.separated(
                        itemCount: filteredSurahs.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 6),
                        itemBuilder: (_, i) {
                          final su = filteredSurahs[i];
                          return InkWell(
                            onTap: () => widget.onSelectPage(su.startPage),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: p.bgAlt,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: p.border),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: p.emerald,
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: Text(
                                      ArabicFormat.digits(su.number, arabic: ar),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: p.emeraldInk,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          su.name,
                                          style: DhikrTextStyles.heritage(size: 16, color: p.ink),
                                        ),
                                        Text(
                                          '${su.revelationType} • ${ArabicFormat.digits(su.versesCount, arabic: ar)} آية • ${s.juzLabel} ${ArabicFormat.digits(su.juzNumber, arabic: ar)}',
                                          style: TextStyle(fontSize: 11, color: p.inkMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${s.pageLabel} ${ArabicFormat.digits(su.startPage, arabic: ar)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: p.gold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      )
                    : _tab == 1
                        ? GridView.builder(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              childAspectRatio: 1.8,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                            ),
                            itemCount: 30,
                            itemBuilder: (_, i) {
                              final juz = i + 1;
                              final page = repo.firstPageForJuz(juz);
                              return InkWell(
                                onTap: () => widget.onSelectPage(page),
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: p.bgAlt,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: p.border),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${s.juzLabel} ${ArabicFormat.digits(juz, arabic: ar)}',
                                        style: DhikrTextStyles.heritage(size: 14, color: p.ink),
                                      ),
                                      Text(
                                        '${s.pageLabel} ${ArabicFormat.digits(page, arabic: ar)}',
                                        style: TextStyle(fontSize: 11, color: p.gold),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          )
                        : _tab == 2
                            ? bookmarks.isEmpty
                                ? Center(
                                    child: Text(s.noBookmarks, style: TextStyle(color: p.inkMuted)),
                                  )
                                : ListView.separated(
                                    itemCount: bookmarks.length,
                                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                                    itemBuilder: (_, i) {
                                      final pg = bookmarks[i];
                                      return ListTile(
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(14),
                                          side: BorderSide(color: p.border),
                                        ),
                                        tileColor: p.bgAlt,
                                        leading: Icon(Icons.bookmark_rounded, color: p.gold),
                                        title: Text(
                                          '${s.pageLabel} ${ArabicFormat.digits(pg, arabic: ar)} — ${repo.surahNameForPage(pg)}',
                                          style: DhikrTextStyles.heritage(size: 15, color: p.ink),
                                        ),
                                        trailing: IconButton(
                                          icon: Icon(Icons.delete_outline, color: p.inkMuted),
                                          onPressed: () {
                                            widget.controller.toggleBookmark(pg);
                                            setState(() {});
                                          },
                                        ),
                                        onTap: () => widget.onSelectPage(pg),
                                      );
                                    },
                                  )
                            : ayahHits.isEmpty
                                ? Center(
                                    child: Text(
                                      _query.trim().length < 2 ? s.searchMinChars : s.noResults,
                                      style: TextStyle(color: p.inkMuted),
                                    ),
                                  )
                                : ListView.separated(
                                    itemCount: ayahHits.length,
                                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                                    itemBuilder: (_, i) {
                                      final hit = ayahHits[i];
                                      return InkWell(
                                        onTap: () => widget.onSelectPage(hit.page),
                                        borderRadius: BorderRadius.circular(14),
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: p.bgAlt,
                                            borderRadius: BorderRadius.circular(14),
                                            border: Border.all(color: p.border),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.stretch,
                                            children: [
                                              Text(
                                                hit.text,
                                                maxLines: 3,
                                                overflow: TextOverflow.ellipsis,
                                                textDirection: TextDirection.rtl,
                                                style: DhikrTextStyles.quran(
                                                  size: 16,
                                                  color: p.ink,
                                                  height: 1.75,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${hit.surahName} • آية ${ArabicFormat.digits(hit.numberInSurah)} • ${s.pageLabel} ${ArabicFormat.digits(hit.page, arabic: ar)}',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: p.gold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniTab(String label, int index, DhikrPalette p) {
    final active = _tab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tab = index),
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? p.emerald : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? p.emeraldInk : p.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.palette,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.bg,
    this.borderColor,
  });

  final DhikrPalette palette;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final Color? bg;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return Opacity(
      opacity: disabled ? 0.45 : 1.0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: bg ?? palette.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor ?? palette.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: color ?? palette.ink),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: color ?? palette.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
