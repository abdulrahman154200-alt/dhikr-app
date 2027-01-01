import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_brand.dart';
import '../../core/theme/dhikr_theme.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/widgets/mamluk_ornaments.dart';
import '../../data/dhikr_catalog.dart';
import '../../data/quran_repository.dart';
import '../../state/dhikr_controller.dart';

/// شاشة مصحف القراءة الكامل (٦٠٤ صفحة — ١١٤ سورة — ٦٢٣٦ آية) يعمل ١٠٠٪ بدون إنترنت.
class MushafScreen extends StatefulWidget {
  const MushafScreen({super.key, required this.controller});

  final DhikrController controller;

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  late final PageController _pageController;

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

  void _openDisplaySettings(BuildContext context) {
    final c = widget.controller;
    final p = c.palette;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return ListenableBuilder(
          listenable: c,
          builder: (_, _) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: p.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'إعدادات القراءة',
                      style: DhikrTextStyles.heritage(size: 19, color: p.ink),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text('حجم خط المصحف', style: TextStyle(fontSize: 13.5, color: p.ink)),
                        const Spacer(),
                        Text(
                          ArabicFormat.digits(c.mushafFontSize.round()),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: p.gold,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: c.mushafFontSize,
                      min: 15,
                      max: 30,
                      divisions: 15,
                      activeColor: p.gold,
                      onChanged: c.setMushafFontSize,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'منع انطفاء الشاشة أثناء القراءة',
                        style: TextStyle(fontSize: 13.5, color: p.ink),
                      ),
                      activeThumbColor: p.gold,
                      value: c.keepScreenAwake,
                      onChanged: (_) => c.toggleKeepScreenAwake(),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: DhikrThemeMode.values.map((m) {
                        final active = c.themeMode == m;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(left: m == DhikrThemeMode.night ? 0 : 8),
                            child: InkWell(
                              onTap: () => c.setThemeMode(m),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 9),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: active ? p.emerald : p.bgAlt,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: active ? p.gold : p.border),
                                ),
                                child: Text(
                                  m.label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                                    color: active ? p.emeraldInk : p.inkMuted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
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
    final currentPage = c.mushafPage;
    final bookmarked = c.isPageBookmarked(currentPage);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 142),
        child: Column(
          children: [
            // شريط الأدوات العلوي
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _ActionPill(
                    palette: p,
                    icon: Icons.format_list_bulleted_rounded,
                    label: 'الفهرس والبحث',
                    onTap: () => _openIndexSheet(context),
                  ),
                  const SizedBox(width: 6),
                  _ActionPill(
                    palette: p,
                    icon: Icons.text_fields_rounded,
                    label: 'الخط',
                    onTap: () => _openDisplaySettings(context),
                  ),
                  const SizedBox(width: 6),
                  _ActionPill(
                    palette: p,
                    icon: Icons.copy_rounded,
                    label: 'نسخ',
                    onTap: () => _copyCurrentPage(context, currentPage),
                  ),
                  const SizedBox(width: 6),
                  _ActionPill(
                    palette: p,
                    icon: Icons.headphones_rounded,
                    label: 'استماع',
                    color: p.lapisText,
                    bg: p.lapis.withValues(alpha: 0.14),
                    onTap: () => _playCurrentPageSurah(currentPage),
                  ),
                  const SizedBox(width: 6),
                  _ActionPill(
                    palette: p,
                    icon: bookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                    label: bookmarked ? 'محفوظة' : 'علامة',
                    color: bookmarked ? p.gold : p.inkMuted,
                    bg: bookmarked ? p.goldSoft : p.surface,
                    borderColor: bookmarked ? p.gold : p.border,
                    onTap: () => c.toggleBookmark(currentPage),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // عارض الصفحات الكاملة ٦٠٤ صفحة
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: 604,
                onPageChanged: (idx) => c.setMushafPage(idx + 1),
                itemBuilder: (_, idx) {
                  return _MushafPageFrame(
                    palette: p,
                    pageNumber: idx + 1,
                    fontSize: c.mushafFontSize,
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // شريط التنقل بين الصفحات
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ActionPill(
                  palette: p,
                  icon: Icons.chevron_right_rounded,
                  label: 'السابقة',
                  onTap: currentPage > 1 ? () => _jumpToPage(currentPage - 1) : null,
                ),
                InkWell(
                  onTap: () => _openIndexSheet(context),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    child: Text(
                      'صفحة ${ArabicFormat.digits(currentPage)} من ٦٠٤',
                      style: TextStyle(fontSize: 12, color: p.inkMuted, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                _ActionPill(
                  palette: p,
                  icon: Icons.chevron_left_rounded,
                  label: 'التالية',
                  onTap: currentPage < 604 ? () => _jumpToPage(currentPage + 1) : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MushafPageFrame extends StatelessWidget {
  const _MushafPageFrame({
    required this.palette,
    required this.pageNumber,
    required this.fontSize,
  });

  final DhikrPalette palette;
  final int pageNumber;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final repo = QuranRepository.instance;
    final ayahs = repo.isLoaded ? repo.ayahsOnPage(pageNumber) : const <QuranAyah>[];
    final surahHeader = repo.isLoaded ? repo.surahNameForPage(pageNumber) : 'سُورَةُ ٱلْفَاتِحَةِ';
    final juz = repo.isLoaded ? repo.juzForPage(pageNumber) : 1;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.gold, width: 2),
      ),
      child: Container(
        margin: const EdgeInsets.all(5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: p.emerald, width: 1.2),
        ),
        child: Column(
          children: [
            // شريط السورة والجزء
            Container(
              padding: const EdgeInsets.only(bottom: 7),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: p.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    surahHeader,
                    style: DhikrTextStyles.heritage(size: 15, color: p.emeraldText),
                  ),
                  Text(
                    'الجزء ${ArabicFormat.digits(juz)}',
                    style: DhikrTextStyles.heritage(size: 14, color: p.emeraldText),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // محتوى الصفحة العثماني الفعلي
            Expanded(
              child: ayahs.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          MamlukStar(size: 28, color: p.gold),
                          const SizedBox(height: 10),
                          Text(
                            'جاري تجهيز صفحة ${ArabicFormat.digits(pageNumber)}...',
                            style: DhikrTextStyles.heritage(size: 16, color: p.inkMuted),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _buildPageBlocks(ayahs, p, fontSize),
                      ),
                    ),
            ),
            const SizedBox(height: 6),

            // رقم الصفحة وتوقيع عبدالرحمن عيد بعيداً عن نص الآيات
            Container(
              padding: const EdgeInsets.only(top: 7),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: p.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      AppBrand.appName,
                      style: DhikrTextStyles.heritage(
                        size: 10.5,
                        color: p.inkMuted.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 22, height: 1, color: p.gold),
                      const SizedBox(width: 8),
                      Text(
                        ArabicFormat.digits(pageNumber),
                        style: DhikrTextStyles.heritage(size: 14, color: p.gold),
                      ),
                      const SizedBox(width: 8),
                      Container(width: 22, height: 1, color: p.gold),
                    ],
                  ),
                  Expanded(
                    child: Text(
                      AppBrand.creatorName,
                      textAlign: TextAlign.end,
                      style: DhikrTextStyles.heritage(
                        size: 10.5,
                        color: p.inkMuted.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPageBlocks(List<QuranAyah> ayahs, DhikrPalette p, double size) {
    final blocks = <Widget>[];
    final currentSpanBuffer = <InlineSpan>[];

    void flushBuffer() {
      if (currentSpanBuffer.isEmpty) return;
      blocks.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text.rich(
            TextSpan(children: List<InlineSpan>.from(currentSpanBuffer)),
            textAlign: pageNumber <= 2 ? TextAlign.center : TextAlign.justify,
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
          Container(
            margin: const EdgeInsets.only(top: 6, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  p.emerald.withValues(alpha: 0.12),
                  p.goldSoft,
                  p.emerald.withValues(alpha: 0.12),
                ],
              ),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: p.gold, width: 1.3),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                MamlukStar(size: 15, color: p.gold),
                Column(
                  children: [
                    Text(
                      a.surahName,
                      style: DhikrTextStyles.heritage(size: 18, color: p.emeraldText),
                    ),
                    Text(
                      '${a.revelationType} • آياتها ${ArabicFormat.digits(a.surahVersesCount)}',
                      style: TextStyle(fontSize: 10.5, color: p.inkMuted),
                    ),
                  ],
                ),
                MamlukStar(size: 15, color: p.gold),
              ],
            ),
          ),
        );

        // البسملة في سطر مستقل لجميع السور عدا الفاتحة (هي الآية ١) والتوبة
        if (a.surahNumber != 1 && a.surahNumber != 9) {
          blocks.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                textAlign: TextAlign.center,
                style: DhikrTextStyles.quran(size: size, color: p.ink, height: 1.7),
              ),
            ),
          );
        }
      }

      currentSpanBuffer.add(
        TextSpan(
          text: '${a.displayText} ',
          style: DhikrTextStyles.quran(size: size, color: p.ink, height: 1.98),
        ),
      );
      currentSpanBuffer.add(
        TextSpan(
          text: '﴿${ArabicFormat.digits(a.numberInSurah)}﴾ ',
          style: DhikrTextStyles.quran(
            size: size * 0.84,
            color: p.gold,
            height: 1.98,
          ),
        ),
      );
    }

    flushBuffer();
    return blocks;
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
  int _tab = 0; // 0: السور، 1: الأجزاء، 2: العلامات، 3: بحث
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    final repo = QuranRepository.instance;
    final bookmarks = widget.controller.sortedBookmarks;
    final filteredSurahs = _query.trim().isEmpty
        ? repo.surahs
        : repo.surahs
            .where(
              (s) => QuranRepository.normalizeArabic(s.name)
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
                    _miniTab('السور', 0, p),
                    _miniTab('الأجزاء', 1, p),
                    _miniTab('العلامات', 2, p),
                    _miniTab('بحث', 3, p),
                  ],
                ),
              ),
              if (_tab == 0 || _tab == 3) ...[
                const SizedBox(height: 10),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: _tab == 0 ? 'ابحث باسم السورة...' : 'ابحث بكلمة داخل القرآن الكريم...',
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
                          final s = filteredSurahs[i];
                          return InkWell(
                            onTap: () => widget.onSelectPage(s.startPage),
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
                                      ArabicFormat.digits(s.number),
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
                                          s.name,
                                          style: DhikrTextStyles.heritage(size: 16, color: p.ink),
                                        ),
                                        Text(
                                          '${s.revelationType} • ${ArabicFormat.digits(s.versesCount)} آية • الجزء ${ArabicFormat.digits(s.juzNumber)}',
                                          style: TextStyle(fontSize: 11, color: p.inkMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    'ص ${ArabicFormat.digits(s.startPage)}',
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
                                        'الجزء ${ArabicFormat.digits(juz)}',
                                        style: DhikrTextStyles.heritage(size: 14, color: p.ink),
                                      ),
                                      Text(
                                        'ص ${ArabicFormat.digits(page)}',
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
                                    child: Text(
                                      'لا توجد علامات مرجعية محفوظة بعد',
                                      style: TextStyle(color: p.inkMuted),
                                    ),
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
                                          'صفحة ${ArabicFormat.digits(pg)} — ${repo.surahNameForPage(pg)}',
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
                                      _query.trim().length < 2
                                          ? 'اكتب حرفين على الأقل للبحث في الآيات'
                                          : 'لا توجد نتائج مطابقة',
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
                                                style: DhikrTextStyles.quran(
                                                  size: 16,
                                                  color: p.ink,
                                                  height: 1.75,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${hit.surahName} • آية ${ArabicFormat.digits(hit.numberInSurah)} • ص ${ArabicFormat.digits(hit.page)}',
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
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
