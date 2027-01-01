import 'package:material_ui/material_ui.dart';

import '../../core/theme/dhikr_theme.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/utils/prayer_calculator.dart';
import '../../core/widgets/creator_watermark.dart';
import '../../core/widgets/liquid_glass.dart';
import '../../core/widgets/mamluk_ornaments.dart';
import '../../data/quran_repository.dart';
import '../../state/dhikr_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});

  final DhikrController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = c.palette;
    final s = c.strings;
    final ar = s.isAr;
    final prayers = c.todayPrayers;
    final next = prayers.nextPrayer(c.now);

    final quickTimes = [
      ('fajr', prayers.fajr),
      ('dhuhr', prayers.dhuhr),
      ('asr', prayers.asr),
      ('maghrib', prayers.maghrib),
      ('isha', prayers.isha),
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // الترويسة الزمردية المملوكية مع شارة إمضاء عبدالرحمن عيد بجانب اسم التطبيق
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [p.emerald, p.emeraldSoft],
            ),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
            border: Border(bottom: BorderSide(color: p.gold, width: 1.4)),
          ),
          child: MamlukPatternOverlay(
            color: const Color(0x18D4AF63),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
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
                                    s.appName,
                                    style: DhikrTextStyles.heritage(
                                      size: 24,
                                      color: p.goldBright,
                                      height: 1.1,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  MamlukStar(size: 12, color: p.goldBright),
                                  const SizedBox(width: 6),
                                  Flexible(child: CreatorHeaderBadge(strings: s)),
                                ],
                              ),
                              Text(
                                ar
                                    ? HijriDateHelper.formatHijri(c.now)
                                    : HijriDateHelper.formatGregorian(c.now),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: p.emeraldInk.withValues(alpha: 0.86),
                                ),
                              ),
                            ],
                          ),
                        ),
                        LiquidPressScale(
                          onTap: () => c.setActiveTab(4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: p.goldBright.withValues(alpha: 0.45)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  s.cityName(c.currentCity.id, c.currentCity.name),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: p.emeraldInk,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text('•', style: TextStyle(color: p.goldBright)),
                                const SizedBox(width: 4),
                                Text(
                                  s.authorityShort,
                                  style: TextStyle(
                                    fontSize: 10.5,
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
                    // بطاقة الصلاة القادمة الزجاجية
                    LiquidGlassCard(
                      palette: DhikrPalette.night,
                      borderRadius: 22,
                      blurSigma: 12,
                      tintColor: const Color(0x4D091E1A),
                      borderColor: p.goldBright.withValues(alpha: 0.45),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(width: 18, height: 1, color: p.goldBright),
                              const SizedBox(width: 8),
                              Text(
                                s.nextPrayer,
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
                                s.prayerName(next.key),
                                style: DhikrTextStyles.heritage(size: 28, color: p.goldBright),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                ArabicFormat.time12h(next.time, arabic: ar),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: p.emeraldInk.withValues(alpha: 0.92),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          ValueListenableBuilder<DateTime>(
                            valueListenable: c.clockNotifier,
                            builder: (_, nowTick, _) {
                              final tickNext = c.todayPrayers.nextPrayer(nowTick);
                              final tickRem = tickNext.time.difference(nowTick);
                              return Text(
                                ArabicFormat.countdown(tickRem, arabic: ar),
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                  color: p.emeraldInk,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              );
                            },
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
                                            color: p.goldBright.withValues(alpha: 0.22),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(
                                              color: p.goldBright.withValues(alpha: 0.55),
                                            ),
                                          )
                                        : null,
                                    child: Column(
                                      children: [
                                        Text(
                                          s.prayerName(entry.$1),
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                                            color: p.emeraldInk.withValues(alpha: isActive ? 1 : 0.8),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          ArabicFormat.time12h(entry.$2, arabic: ar)
                                              .split(' ')
                                              .first,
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
        ),
        const SizedBox(height: 14),

        // بطاقتا استكمال المصحف وآخر تلاوة
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: FadeSlideEntrance(
            delayMs: 60,
            child: Row(
              children: [
                Expanded(
                  child: _QuickCard(
                    palette: p,
                    icon: Icons.menu_book_rounded,
                    accentBg: p.goldSoft,
                    accentColor: p.gold,
                    badge: '${s.pageLabel} ${ArabicFormat.digits(c.mushafPage, arabic: ar)}',
                    title: s.continueQuran,
                    subtitle: QuranRepository.instance.isLoaded
                        ? '${QuranRepository.instance.surahNameForPage(c.mushafPage)} • ${s.juzShort} ${ArabicFormat.digits(QuranRepository.instance.juzForPage(c.mushafPage), arabic: ar)}'
                        : '${s.pageLabel} ${ArabicFormat.digits(c.mushafPage, arabic: ar)}',
                    onTap: () => c.setActiveTab(1),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickCard(
                    palette: p,
                    icon: Icons.headphones_rounded,
                    accentBg: p.lapis.withValues(alpha: 0.14),
                    accentColor: p.lapisText,
                    badge: s.radioReciters,
                    title: s.lastRecitation,
                    subtitle: c.currentReciterName,
                    onTap: () => c.setActiveTab(2),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // وِرد الذكر اليومي
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: FadeSlideEntrance(
            delayMs: 120,
            child: LiquidGlassCard(
              palette: p,
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        s.dailyDhikrSection,
                        style: DhikrTextStyles.heritage(size: 16, color: p.ink),
                      ),
                      const Spacer(),
                      LiquidPressScale(
                        onTap: () => c.setActiveTab(3),
                        child: Text(
                          s.viewAll,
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
                          title: s.morning,
                          subtitle: s.adhkarWord,
                          accent: p.emeraldText,
                          bg: p.bgAlt.withValues(alpha: 0.65),
                          border: p.border,
                          onTap: () => c.openDhikrCategory('sabah'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _DhikrShortcut(
                          palette: p,
                          title: s.evening,
                          subtitle: s.adhkarWord,
                          accent: p.lapisText,
                          bg: p.bgAlt.withValues(alpha: 0.65),
                          border: p.border,
                          onTap: () => c.openDhikrCategory('masa'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _DhikrShortcut(
                          palette: p,
                          title: s.tasbeehWord,
                          subtitle: ArabicFormat.digits(c.tasbeehTotalToday, arabic: ar),
                          accent: p.gold,
                          bg: p.goldSoft,
                          border: p.borderStrong,
                          onTap: c.openTasbeeh,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // بطاقة ذكر اليوم الزجاجية
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: FadeSlideEntrance(
            delayMs: 180,
            child: LiquidGlassCard(
              palette: p,
              borderColor: p.gold.withValues(alpha: 0.6),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      MamlukStar(size: 13, color: p.gold),
                      const SizedBox(width: 8),
                      Text(
                        s.dhikrOfDay,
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
                    textDirection: TextDirection.rtl,
                    style: DhikrTextStyles.heritage(size: 17, color: p.ink, height: 1.7),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.dhikrOfDaySub,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.5, color: p.inkMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
        CreatorSignatureFooter(palette: p, strings: s),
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
    return LiquidPressScale(
      onTap: onTap,
      child: LiquidGlassCard(
        palette: palette,
        padding: const EdgeInsets.all(13),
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
    return LiquidPressScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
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
