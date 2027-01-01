import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_brand.dart';
import '../../core/theme/dhikr_theme.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/utils/prayer_calculator.dart';
import '../../core/widgets/creator_watermark.dart';
import '../../core/widgets/mamluk_ornaments.dart';
import '../../data/quran_repository.dart';
import '../../state/dhikr_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});

  final DhikrController controller;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final prayers = controller.todayPrayers;
    final next = prayers.nextPrayer(controller.now);
    final remaining = next.time.difference(controller.now);

    final quickTimes = [
      ('fajr', 'الفجر', prayers.fajr),
      ('dhuhr', 'الظهر', prayers.dhuhr),
      ('asr', 'العصر', prayers.asr),
      ('maghrib', 'المغرب', prayers.maghrib),
      ('isha', 'العشاء', prayers.isha),
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        // الترويسة الزمردية المقوسة
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [p.emerald, p.emeraldSoft],
            ),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
            border: Border(bottom: BorderSide(color: p.gold, width: 1.5)),
          ),
          child: MamlukPatternOverlay(
            color: const Color(0x18D4AF63),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      DhikrEmblemBadge(palette: p, size: 42),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  AppBrand.appName,
                                  style: DhikrTextStyles.heritage(
                                    size: 24,
                                    color: p.goldBright,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                MamlukStar(size: 13, color: p.goldBright),
                              ],
                            ),
                            Text(
                              HijriDateHelper.formatHijri(controller.now),
                              style: TextStyle(
                                fontSize: 12,
                                color: p.emeraldInk.withValues(alpha: 0.86),
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () => controller.setActiveTab(4),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: p.goldBright.withValues(alpha: 0.45)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                controller.currentCity.name,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: p.emeraldInk,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text('•', style: TextStyle(color: p.goldBright)),
                              const SizedBox(width: 4),
                              Text(
                                'المساحة',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: p.emeraldInk.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // بطاقة الصلاة القادمة
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0x52091E1A),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: p.goldBright.withValues(alpha: 0.42)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(width: 18, height: 1, color: p.goldBright),
                            const SizedBox(width: 8),
                            Text(
                              'الصلاة القادمة',
                              style: TextStyle(
                                fontSize: 12,
                                color: p.emeraldInk.withValues(alpha: 0.88),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(width: 18, height: 1, color: p.goldBright),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              next.name,
                              style: DhikrTextStyles.heritage(
                                size: 28,
                                color: p.goldBright,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              ArabicFormat.time12h(next.time),
                              style: TextStyle(
                                fontSize: 14,
                                color: p.emeraldInk.withValues(alpha: 0.92),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          ArabicFormat.countdown(remaining),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                            color: p.emeraldInk,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.only(top: 10),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: p.goldBright.withValues(alpha: 0.24)),
                            ),
                          ),
                          child: Row(
                            children: quickTimes.map((entry) {
                              final isActive = entry.$1 == next.key;
                              return Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  decoration: isActive
                                      ? BoxDecoration(
                                          color: p.goldBright.withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: p.goldBright.withValues(alpha: 0.5),
                                          ),
                                        )
                                      : null,
                                  child: Column(
                                    children: [
                                      Text(
                                        entry.$2,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                                          color: p.emeraldInk.withValues(alpha: isActive ? 1 : 0.8),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        ArabicFormat.time12h(entry.$3).split(' ').first,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                                          color: p.emeraldInk.withValues(alpha: isActive ? 1 : 0.8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // بطاقتا استكمال المصحف وآخر تلاوة
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Expanded(
                child: _QuickCard(
                  palette: p,
                  icon: Icons.menu_book_rounded,
                  accentBg: p.goldSoft,
                  accentColor: p.gold,
                  badge: 'صفحة ${ArabicFormat.digits(controller.mushafPage)}',
                  title: 'استكمال المصحف',
                  subtitle: QuranRepository.instance.isLoaded
                      ? '${QuranRepository.instance.surahNameForPage(controller.mushafPage)} • ج ${ArabicFormat.digits(QuranRepository.instance.juzForPage(controller.mushafPage))}'
                      : 'صفحة ${ArabicFormat.digits(controller.mushafPage)}',
                  onTap: () => controller.setActiveTab(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickCard(
                  palette: p,
                  icon: Icons.headphones_rounded,
                  accentBg: p.lapis.withValues(alpha: 0.14),
                  accentColor: p.lapisText,
                  badge: 'قراء الإذاعة',
                  title: 'آخر تلاوة',
                  subtitle: controller.currentReciterName,
                  onTap: () => controller.setActiveTab(2),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // وِرد الذكر اليومي
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      'وِرد الذكر اليومي',
                      style: DhikrTextStyles.heritage(size: 16, color: p.ink),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => controller.setActiveTab(3),
                      child: Text(
                        'عرض الكل',
                        style: TextStyle(
                          fontSize: 12,
                          color: p.gold,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _DhikrShortcut(
                        palette: p,
                        title: 'الصباح',
                        subtitle: 'أذكار',
                        accent: p.emeraldText,
                        bg: p.bgAlt,
                        border: p.border,
                        onTap: () => controller.openDhikrCategory('sabah'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _DhikrShortcut(
                        palette: p,
                        title: 'المساء',
                        subtitle: 'أذكار',
                        accent: p.lapisText,
                        bg: p.bgAlt,
                        border: p.border,
                        onTap: () => controller.openDhikrCategory('masa'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _DhikrShortcut(
                        palette: p,
                        title: 'السبحة',
                        subtitle: ArabicFormat.digits(controller.tasbeehTotalToday),
                        accent: p.gold,
                        bg: p.goldSoft,
                        border: p.borderStrong,
                        onTap: controller.openTasbeeh,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // بطاقة ذكر اليوم
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.gold, width: 1.1),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    MamlukStar(size: 13, color: p.gold),
                    const SizedBox(width: 8),
                    Text(
                      'ذكر اليوم',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.gold),
                    ),
                    const SizedBox(width: 8),
                    MamlukStar(size: 13, color: p.gold),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '«سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ»',
                  textAlign: TextAlign.center,
                  style: DhikrTextStyles.heritage(size: 17, color: p.ink, height: 1.7),
                ),
                const SizedBox(height: 4),
                Text(
                  'متفق عليه — كلمتان خفيفتان على اللسان ثقيلتان في الميزان',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11.5, color: p.inkMuted),
                ),
              ],
            ),
          ),
        ),
        CreatorSignatureFooter(palette: p),
      ],
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.palette,
    required this.icon,
    required this.accentBg,
    required this.accentColor,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final DhikrPalette palette;
  final IconData icon;
  final Color accentBg;
  final Color accentColor;
  final String badge;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: accentBg,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 17, color: accentColor),
                ),
                const Spacer(),
                Flexible(
                  child: Text(
                    badge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: accentColor, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DhikrTextStyles.heritage(size: 16, color: palette.ink),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, color: palette.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _DhikrShortcut extends StatelessWidget {
  const _DhikrShortcut({
    required this.palette,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.bg,
    required this.border,
    required this.onTap,
  });

  final DhikrPalette palette;
  final String title;
  final String subtitle;
  final Color accent;
  final Color bg;
  final Color border;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: border),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: palette.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
