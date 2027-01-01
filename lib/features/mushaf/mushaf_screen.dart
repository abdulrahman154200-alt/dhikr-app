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
    final style = _MushafStyle.of(p.mode);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          _showChrome ? 8 : 3,
          _showChrome ? 6 : 3,
          _showChrome ? 8 : 3,
          _showChrome ? 4 : 3,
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
                      icon: Icons.format_size_rounded,
                      label: ar ? 'خط -' : 'A-',
                      onTap: c.mushafFontSize > 16
                          ? () => c.setMushafFontSize(c.mushafFontSize - 1)
                          : null,
                    ),
                    const SizedBox(width: 5),
                    _ActionPill(
                      palette: p,
                      icon: Icons.format_size_rounded,
                      label: ar ? 'خط +' : 'A+',
                      onTap: c.mushafFontSize < 30
                          ? () => c.setMushafFontSize(c.mushafFontSize + 1)
                          : null,
                    ),
                    const SizedBox(width: 6),
                    _ActionPill(
                      palette: p,
                      icon: Icons.headphones_rounded,
                      label: s.listenBtn,
                      color: style.cartoucheText,
                      bg: style.cartoucheBg,
                      borderColor: style.frameAccent,
                      onTap: () => _playCurrentPageSurah(currentPage),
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
                      icon: bookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                      label: bookmarked ? s.savedBtn : s.bookmarkBtn,
                      color: bookmarked ? style.ayahBadgeText : p.inkMuted,
                      bg: bookmarked ? style.framePrimary : p.surface,
                      borderColor: bookmarked ? style.framePrimary : p.border,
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
              const SizedBox(height: 5),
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

/// ألوان وتفاصيل صفحة المصحف المطبوع (العنّابي الملكي والكريمي الدافئ) المعايرة لكل ثيم
/// لضمان راحة العين ووضوح الخط القرآني بأعلى تباين في الوضع الورقي والفاتح والليلي.
@immutable
class _MushafStyle {
  const _MushafStyle({
    required this.isDark,
    required this.paper,
    required this.paperEdge,
    required this.ink,
    required this.framePrimary,
    required this.frameAccent,
    required this.frameLight,
    required this.frameOutline,
    required this.cartoucheBg,
    required this.cartoucheText,
    required this.bannerBg,
    required this.bannerInner,
    required this.bannerSubText,
    required this.ayahBadgeBg,
    required this.ayahBadgeRing,
    required this.ayahBadgeText,
    required this.hizbColor,
    required this.spineShadow,
    required this.footerInk,
  });

  final bool isDark;
  final Color paper;
  final Color paperEdge;
  final Color ink;
  final Color framePrimary;
  final Color frameAccent;
  final Color frameLight;
  final Color frameOutline;
  final Color cartoucheBg;
  final Color cartoucheText;
  final Color bannerBg;
  final Color bannerInner;
  final Color bannerSubText;
  final Color ayahBadgeBg;
  final Color ayahBadgeRing;
  final Color ayahBadgeText;
  final Color hizbColor;
  final Color spineShadow;
  final Color footerInk;

  static const _MushafStyle papyrus = _MushafStyle(
    isDark: false,
    paper: Color(0xFFFAF3E8),
    paperEdge: Color(0xFFEDE0CC),
    ink: Color(0xFF171214),
    framePrimary: Color(0xFF6E1F3C),
    frameAccent: Color(0xFFC98BA0),
    frameLight: Color(0xFFF8E6EC),
    frameOutline: Color(0xFF3E1022),
    cartoucheBg: Color(0xFFFBF1F4),
    cartoucheText: Color(0xFF5A1630),
    bannerBg: Color(0xFFEACDD7),
    bannerInner: Color(0xFFF9ECF0),
    bannerSubText: Color(0xFF5F263C),
    ayahBadgeBg: Color(0xFF6A223D),
    ayahBadgeRing: Color(0xFFC78CA0),
    ayahBadgeText: Color(0xFFFFFAF7),
    hizbColor: Color(0xFF6E1F3C),
    spineShadow: Color(0x2F5E4326),
    footerInk: Color(0xFF6F5E57),
  );

  static const _MushafStyle light = _MushafStyle(
    isDark: false,
    paper: Color(0xFFFCFBF9),
    paperEdge: Color(0xFFEEE8E2),
    ink: Color(0xFF111518),
    framePrimary: Color(0xFF782645),
    frameAccent: Color(0xFFD197AC),
    frameLight: Color(0xFFF9EAF0),
    frameOutline: Color(0xFF471427),
    cartoucheBg: Color(0xFFFDF4F7),
    cartoucheText: Color(0xFF5D1833),
    bannerBg: Color(0xFFEDD4DE),
    bannerInner: Color(0xFFFCF2F5),
    bannerSubText: Color(0xFF62283F),
    ayahBadgeBg: Color(0xFF742442),
    ayahBadgeRing: Color(0xFFD097AC),
    ayahBadgeText: Color(0xFFFFFFFF),
    hizbColor: Color(0xFF742442),
    spineShadow: Color(0x224A3440),
    footerInk: Color(0xFF67585D),
  );

  static const _MushafStyle night = _MushafStyle(
    isDark: true,
    paper: Color(0xFF171317),
    paperEdge: Color(0xFF100C10),
    ink: Color(0xFFF7F0E6),
    framePrimary: Color(0xFF833754),
    frameAccent: Color(0xFFC88EA3),
    frameLight: Color(0xFF331E27),
    frameOutline: Color(0xFFBC7F96),
    cartoucheBg: Color(0xFF2B1A22),
    cartoucheText: Color(0xFFF6E7EE),
    bannerBg: Color(0xFF37202B),
    bannerInner: Color(0xFF24151D),
    bannerSubText: Color(0xFFDFB8C6),
    ayahBadgeBg: Color(0xFF8D3E5C),
    ayahBadgeRing: Color(0xFFD9A6B8),
    ayahBadgeText: Color(0xFFFFF8FB),
    hizbColor: Color(0xFFE7B5C7),
    spineShadow: Color(0x66000000),
    footerInk: Color(0xFFD5C4CA),
  );

  static _MushafStyle of(DhikrThemeMode mode) {
    switch (mode) {
      case DhikrThemeMode.papyrus:
        return papyrus;
      case DhikrThemeMode.light:
        return light;
      case DhikrThemeMode.night:
        return night;
    }
  }
}

/// صفحة مصحف مطبوع واقعية تحاكي المصاحف الورقية الكلاسيكية ذات الإطار العنّابي المزخرف،
/// الترويسات المؤطرة (الجزء / اسم السورة)، شارات الآيات الدائرية، وميدالية رقم الصفحة السفلية.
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
    final st = _MushafStyle.of(palette.mode);
    final isOddPage = pageNumber.isOdd; // صفحة يمنى في المصحف العربي (الكعب على اليسار)
    final isOpeningSpread = pageNumber == 1 || pageNumber == 2;

    final repo = QuranRepository.instance;
    final ayahs = repo.isLoaded ? repo.ayahsOnPage(pageNumber) : const <QuranAyah>[];
    final surahHeader = repo.isLoaded ? repo.surahNameForPage(pageNumber) : 'سُورَةُ ٱلْفَاتِحَةِ';
    final juz = repo.isLoaded ? repo.juzForPage(pageNumber) : 1;
    final juzText = ArabicFormat.juzName(juz);

    final borderInset = isOpeningSpread ? 19.0 : 16.0;

    return Column(
      children: [
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
            decoration: BoxDecoration(
              color: st.paper,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(isOddPage ? 9 : 3),
                bottomRight: Radius.circular(isOddPage ? 9 : 3),
                topLeft: Radius.circular(isOddPage ? 3 : 9),
                bottomLeft: Radius.circular(isOddPage ? 3 : 9),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: st.isDark ? 0.42 : 0.14),
                  blurRadius: 9,
                  offset: Offset(isOddPage ? 2 : -2, 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(isOddPage ? 9 : 3),
                bottomRight: Radius.circular(isOddPage ? 9 : 3),
                topLeft: Radius.circular(isOddPage ? 3 : 9),
                bottomLeft: Radius.circular(isOddPage ? 3 : 9),
              ),
              child: Stack(
                children: [
                  // تدرّج خفيف جداً لثنية الورقة عند الكعب + حافة الصفحات المتراصة على الطرف المقابل
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: isOddPage ? Alignment.centerLeft : Alignment.centerRight,
                            end: isOddPage ? Alignment.centerRight : Alignment.centerLeft,
                            stops: const [0.0, 0.055, 0.14, 0.96, 1.0],
                            colors: [
                              st.spineShadow,
                              st.spineShadow.withValues(alpha: st.isDark ? 0.22 : 0.06),
                              Colors.transparent,
                              Colors.transparent,
                              st.paperEdge.withValues(alpha: st.isDark ? 0.55 : 0.85),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // الإطار العنّابي المزخرف الكلاسيكي (شريط مخرّم متكرر + ورود الزوايا + خطوط دقيقة)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _PrintedMushafFramePainter(
                        style: st,
                        isOpening: isOpeningSpread,
                        isOddPage: isOddPage,
                      ),
                    ),
                  ),

                  // شريط العلامة المرجعية (شريط قماشي قرمزي خفيف أعلى الصفحة)
                  if (isBookmarked)
                    Positioned(
                      top: 2,
                      left: isOddPage ? null : 24,
                      right: isOddPage ? 24 : null,
                      child: const Icon(
                        Icons.bookmark_rounded,
                        color: Color(0xFFB33245),
                        size: 24,
                      ),
                    ),

                  // المحتوى الداخلي للمصحف (الترويسة المؤطرة + الآيات الكريمة)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      borderInset + 6,
                      borderInset + 6,
                      borderInset + 6,
                      borderInset + 10,
                    ),
                    child: Column(
                      children: [
                        // لوحتا الجزء واسم السورة المؤطرتان مثل المصحف الورقي
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _TopCartouche(
                                label: isOddPage ? juzText : surahHeader,
                                style: st,
                              ),
                              _TopCartouche(
                                label: isOddPage ? surahHeader : juzText,
                                style: st,
                              ),
                            ],
                          ),
                        ),
                        // خط فاصل رقيق تحت الترويسة
                        Container(
                          height: 0.9,
                          margin: const EdgeInsets.only(bottom: 6),
                          color: st.frameAccent.withValues(alpha: st.isDark ? 0.45 : 0.65),
                        ),

                        // نص الآيات الكريمة بخط AmiriQuran عالي الوضوح
                        Expanded(
                          child: ayahs.isEmpty
                              ? Center(
                                  child: MamlukStar(size: 30, color: st.frameAccent),
                                )
                              : isOpeningSpread
                                  ? Center(
                                      child: SingleChildScrollView(
                                        physics: const BouncingScrollPhysics(),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: _buildPageBlocks(
                                            ayahs,
                                            st,
                                            fontSize + 1.0,
                                            centered: true,
                                          ),
                                        ),
                                      ),
                                    )
                                  : SingleChildScrollView(
                                      physics: const BouncingScrollPhysics(),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: _buildPageBlocks(
                                          ayahs,
                                          st,
                                          fontSize,
                                          centered: false,
                                        ),
                                      ),
                                    ),
                        ),
                      ],
                    ),
                  ),

                  // ميدالية رقم الصفحة المدمجة في منتصف الإطار السفلي مثل ٢٩٣ / ٢٩٤
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 2.5,
                    child: Center(
                      child: _PageNumberMedallion(
                        pageNumber: pageNumber,
                        style: st,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // شريط هامش سفلي رفيع جداً للتوقيع بعيداً عن زخرفة المصحف
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 2, 12, 0),
          child: Row(
            children: [
              Text(
                AppBrand.appName,
                style: DhikrTextStyles.heritage(
                  size: 10.5,
                  color: st.footerInk.withValues(alpha: 0.72),
                  height: 1.1,
                ),
              ),
              const Spacer(),
              Text(
                AppBrand.creatorName,
                style: DhikrTextStyles.heritage(
                  size: 10.5,
                  color: st.footerInk.withValues(alpha: 0.80),
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildPageBlocks(
    List<QuranAyah> ayahs,
    _MushafStyle st,
    double size, {
    required bool centered,
  }) {
    final blocks = <Widget>[];
    final currentSpanBuffer = <InlineSpan>[];
    int? prevHizbQuarter;
    final lineHeight = size <= 18 ? 2.12 : (size >= 24 ? 1.98 : 2.06);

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
            style: st,
          ),
        );

        if (a.surahNumber != 1 && a.surahNumber != 9) {
          blocks.add(
            Padding(
              padding: const EdgeInsets.only(top: 1, bottom: 5),
              child: Text(
                'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: DhikrTextStyles.quran(
                  size: size * 0.98,
                  color: st.ink,
                  height: 1.85,
                ),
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
              fontSize: size * 0.88,
              color: st.hizbColor,
              fontWeight: FontWeight.w700,
              height: lineHeight,
            ),
          ),
        );
      }
      prevHizbQuarter = a.hizbQuarter;

      currentSpanBuffer.add(
        TextSpan(
          text: '${a.displayText} ',
          style: DhikrTextStyles.quran(
            size: size,
            color: st.ink,
            height: lineHeight,
          ),
        ),
      );
      currentSpanBuffer.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: _AyahEndBadge(
            number: a.numberInSurah,
            fontSize: size,
            style: st,
          ),
        ),
      );
      currentSpanBuffer.add(const TextSpan(text: ' '));
    }

    flushBuffer();
    return blocks;
  }
}

/// شارة نهاية الآية الدائرية الممتلئة (مطابقة للدوائر العنّابية ذات الرقم الأبيض في الصورة).
class _AyahEndBadge extends StatelessWidget {
  const _AyahEndBadge({
    required this.number,
    required this.fontSize,
    required this.style,
  });

  final int number;
  final double fontSize;
  final _MushafStyle style;

  @override
  Widget build(BuildContext context) {
    final digits = ArabicFormat.digits(number);
    final isWide = digits.length >= 3;
    final badgeH = (fontSize * 1.04).clamp(18.0, 26.0);
    final badgeW = isWide ? badgeH * 1.44 : badgeH;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1.5),
      child: Container(
        width: badgeW,
        height: badgeH,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: style.ayahBadgeBg,
          borderRadius: BorderRadius.circular(badgeH / 2),
          border: Border.all(color: style.ayahBadgeRing, width: 0.9),
        ),
        child: Text(
          digits,
          textHeightBehavior: const TextHeightBehavior(
            applyHeightToFirstAscent: false,
            applyHeightToLastDescent: false,
          ),
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: (fontSize * (isWide ? 0.48 : 0.56)).clamp(9.5, 14.5),
            fontWeight: FontWeight.w700,
            color: style.ayahBadgeText,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}

/// لوحة الترويسة الصغيرة المؤطرة (الجزء / اسم السورة) أعلى الصفحة.
class _TopCartouche extends StatelessWidget {
  const _TopCartouche({required this.label, required this.style});

  final String label;
  final _MushafStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3.5),
      decoration: BoxDecoration(
        color: style.cartoucheBg,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: style.framePrimary.withValues(alpha: 0.85), width: 1.05),
      ),
      child: Text(
        label,
        style: DhikrTextStyles.heritage(
          size: 12.5,
          color: style.cartoucheText,
          height: 1.38,
        ),
      ),
    );
  }
}

/// ميدالية رقم الصفحة المدمجة وسط الإطار السفلي.
class _PageNumberMedallion extends StatelessWidget {
  const _PageNumberMedallion({required this.pageNumber, required this.style});

  final int pageNumber;
  final _MushafStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 1.5),
      decoration: BoxDecoration(
        color: style.cartoucheBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: style.framePrimary, width: 1.4),
      ),
      child: Text(
        ArabicFormat.digits(pageNumber),
        style: DhikrTextStyles.heritage(
          size: 13.5,
          color: style.cartoucheText,
          height: 1.15,
        ),
      ),
    );
  }
}

/// إطار المصحف العنّابي المزخرف بنمط الدانتيل والمعينات المتكررة (CustomPainter ثابت وسريع جداً).
class _PrintedMushafFramePainter extends CustomPainter {
  _PrintedMushafFramePainter({
    required this.style,
    required this.isOpening,
    required this.isOddPage,
  });

  final _MushafStyle style;
  final bool isOpening;
  final bool isOddPage;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = 4.0;
    final band = isOpening ? 11.5 : 9.2;
    final left = outer;
    final top = outer;
    final right = size.width - outer;
    final bottom = size.height - outer;
    final w = right - left;
    final h = bottom - top;
    if (w <= 40 || h <= 40) return;

    // 1. خط خارجي رفيع أنيق
    final outlinePaint = Paint()
      ..color = style.frameOutline.withValues(alpha: style.isDark ? 0.65 : 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;
    canvas.drawRect(Rect.fromLTRB(left - 1.5, top - 1.5, right + 1.5, bottom + 1.5), outlinePaint);

    // 2. الشريط العنّابي العريض حول الأضلاع الأربعة (بدون ملء الوسط)
    final bandPaint = Paint()
      ..color = style.framePrimary
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(left, top, w, band), bandPaint); // أعلى
    canvas.drawRect(Rect.fromLTWH(left, bottom - band, w, band), bandPaint); // أسفل
    canvas.drawRect(Rect.fromLTWH(left, top + band, band, h - band * 2), bandPaint); // يسار
    canvas.drawRect(Rect.fromLTWH(right - band, top + band, band, h - band * 2), bandPaint); // يمين

    // 3. الزخرفة المخرّمة المتكررة داخل الشريط العنّابي (معينات كريمية ونقاط وردية دقيقة)
    final lacePaint = Paint()
      ..color = style.frameLight.withValues(alpha: style.isDark ? 0.85 : 0.94)
      ..style = PaintingStyle.fill;
    final dotPaint = Paint()
      ..color = style.frameAccent.withValues(alpha: 0.92)
      ..style = PaintingStyle.fill;
    final centerPaint = Paint()
      ..color = style.framePrimary
      ..style = PaintingStyle.fill;

    void drawMotif(double cx, double cy, double r) {
      final path = Path()
        ..moveTo(cx, cy - r)
        ..lineTo(cx + r, cy)
        ..lineTo(cx, cy + r)
        ..lineTo(cx - r, cy)
        ..close();
      canvas.drawPath(path, lacePaint);
      canvas.drawCircle(Offset(cx, cy), r * 0.34, centerPaint);
    }

    const step = 11.5;
    final r = band * 0.34;

    // أعلى وأسفل
    final spanX = w - band * 2;
    final countX = (spanX / step).floor().clamp(1, 200);
    final actualStepX = spanX / countX;
    for (int i = 0; i < countX; i++) {
      final cx = left + band + actualStepX * (i + 0.5);
      drawMotif(cx, top + band / 2, r);
      drawMotif(cx, bottom - band / 2, r);
      if (i > 0) {
        final px = left + band + actualStepX * i;
        canvas.drawCircle(Offset(px, top + band * 0.24), 1.0, dotPaint);
        canvas.drawCircle(Offset(px, top + band * 0.76), 1.0, dotPaint);
        canvas.drawCircle(Offset(px, bottom - band * 0.24), 1.0, dotPaint);
        canvas.drawCircle(Offset(px, bottom - band * 0.76), 1.0, dotPaint);
      }
    }

    // يمين ويسار
    final spanY = h - band * 2;
    final countY = (spanY / step).floor().clamp(1, 200);
    final actualStepY = spanY / countY;
    for (int i = 0; i < countY; i++) {
      final cy = top + band + actualStepY * (i + 0.5);
      drawMotif(left + band / 2, cy, r);
      drawMotif(right - band / 2, cy, r);
      if (i > 0) {
        final py = top + band + actualStepY * i;
        canvas.drawCircle(Offset(left + band * 0.24, py), 1.0, dotPaint);
        canvas.drawCircle(Offset(left + band * 0.76, py), 1.0, dotPaint);
        canvas.drawCircle(Offset(right - band * 0.24, py), 1.0, dotPaint);
        canvas.drawCircle(Offset(right - band * 0.76, py), 1.0, dotPaint);
      }
    }

    // 4. وردات الزوايا الأربع
    final corners = [
      Offset(left + band / 2, top + band / 2),
      Offset(right - band / 2, top + band / 2),
      Offset(left + band / 2, bottom - band / 2),
      Offset(right - band / 2, bottom - band / 2),
    ];
    for (final c in corners) {
      canvas.drawCircle(c, band * 0.42, lacePaint);
      canvas.drawCircle(c, band * 0.24, Paint()..color = style.frameAccent);
      canvas.drawCircle(c, band * 0.11, centerPaint);
    }

    // 5. الإطار الداخلي الرفيع المزدوج لإراحة العين وفصل النص عن الزخرفة
    final innerLeft = left + band + 2.0;
    final innerTop = top + band + 2.0;
    final innerRight = right - band - 2.0;
    final innerBottom = bottom - band - 2.0;

    canvas.drawRect(
      Rect.fromLTRB(innerLeft, innerTop, innerRight, innerBottom),
      outlinePaint,
    );

    if (isOpening) {
      final accentLine = Paint()
        ..color = style.frameAccent.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85;
      canvas.drawRect(
        Rect.fromLTRB(innerLeft + 2.6, innerTop + 2.6, innerRight - 2.6, innerBottom - 2.6),
        accentLine,
      );
    }

    // 6. إيحاء حواف الصفحات المتراصة على الطرف الخارجي للكتاب
    final edgePaint = Paint()
      ..color = style.frameOutline.withValues(alpha: style.isDark ? 0.18 : 0.10)
      ..strokeWidth = 0.7;
    final edgeX = isOddPage ? size.width - 1.2 : 1.2;
    canvas.drawLine(Offset(edgeX, 12), Offset(edgeX, size.height - 12), edgePaint);
  }

  @override
  bool shouldRepaint(covariant _PrintedMushafFramePainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.isOpening != isOpening ||
      oldDelegate.isOddPage != isOddPage;
}

/// ترويسة السورة المزخرفة باللون الوردي الهادئ والإطار العنّابي مثل الصورة تماماً.
class _SurahOrnamentalBanner extends StatelessWidget {
  const _SurahOrnamentalBanner({
    required this.surahName,
    required this.revelation,
    required this.versesCount,
    required this.style,
  });

  final String surahName;
  final String revelation;
  final int versesCount;
  final _MushafStyle style;

  @override
  Widget build(BuildContext context) {
    final st = style;
    return Container(
      margin: const EdgeInsets.only(top: 5, bottom: 5),
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: st.bannerBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: st.framePrimary, width: 1.4),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: st.bannerInner,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: st.frameAccent, width: 0.9),
        ),
        child: Row(
          children: [
            _BannerSideChip(label: revelation, style: st),
            Expanded(
              child: Text(
                surahName,
                textAlign: TextAlign.center,
                style: DhikrTextStyles.heritage(
                  size: 19,
                  color: st.cartoucheText,
                  height: 1.15,
                ),
              ),
            ),
            _BannerSideChip(
              label: '${ArabicFormat.digits(versesCount)} آية',
              style: st,
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerSideChip extends StatelessWidget {
  const _BannerSideChip({required this.label, required this.style});

  final String label;
  final _MushafStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: style.framePrimary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 9.8,
            color: style.bannerSubText,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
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
