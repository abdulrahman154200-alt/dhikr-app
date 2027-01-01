import 'package:material_ui/material_ui.dart';

import '../../core/theme/dhikr_theme.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/utils/prayer_calculator.dart';
import '../../core/widgets/creator_watermark.dart';
import '../../core/widgets/liquid_glass.dart';
import '../../core/widgets/mamluk_ornaments.dart';
import '../../data/dhikr_catalog.dart';
import '../../state/dhikr_controller.dart';
import '../audio/full_player_sheet.dart';

/// شاشة مواقيت الصلاة بالزجاج السائل مع اختيار المؤذن والمحافظة وتنبيهات الأذان.
class PrayersScreen extends StatelessWidget {
  const PrayersScreen({super.key, required this.controller});

  final DhikrController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = c.palette;
    final s = c.strings;
    final ar = s.isAr;
    final prayers = c.todayPrayers;
    final next = prayers.nextPrayer(c.now);
    final muezzin = c.selectedMuezzin;

    const keys = ['fajr', 'shuruq', 'dhuhr', 'asr', 'maghrib', 'isha'];

    return ListView(
      padding: const EdgeInsets.only(bottom: 148),
      children: [
        // الترويسة الزمردية
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [p.emerald, p.emeraldSoft],
            ),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(26)),
            border: Border(bottom: BorderSide(color: p.gold, width: 1.4)),
          ),
          child: MamlukPatternOverlay(
            color: const Color(0x18D4AF63),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.prayersTitle,
                                style: DhikrTextStyles.heritage(size: 22, color: p.goldBright),
                              ),
                              Text(
                                s.authorityFull,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: p.emeraldInk.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0x61091E1A),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: p.goldBright.withValues(alpha: 0.5)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: c.cityId,
                              dropdownColor: p.emerald,
                              iconEnabledColor: p.goldBright,
                              style: const TextStyle(fontSize: 12.5, color: Color(0xFFF8F2E4)),
                              items: DhikrCatalog.cities
                                  .map(
                                    (city) => DropdownMenuItem(
                                      value: city.id,
                                      child: Text(s.cityName(city.id, city.name)),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) c.setCity(v);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        color: const Color(0x47091E1A),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.goldBright.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            HijriDateHelper.formatHijri(c.now),
                            style: TextStyle(fontSize: 12, color: p.emeraldInk),
                          ),
                          Text(
                            HijriDateHelper.formatGregorian(c.now),
                            style: TextStyle(
                              fontSize: 12,
                              color: p.emeraldInk.withValues(alpha: 0.85),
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
        const SizedBox(height: 12),

        // بطاقة المؤذن المختار للأذان
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: FadeSlideEntrance(
            delayMs: 30,
            child: LiquidGlassCard(
              palette: p,
              borderColor: p.gold.withValues(alpha: 0.48),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p.goldSoft,
                      border: Border.all(color: p.gold),
                    ),
                    child: Icon(Icons.volume_up_rounded, color: p.gold, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.adhanMuezzinSection,
                          style: TextStyle(fontSize: 11, color: p.inkMuted),
                        ),
                        Text(
                          ar ? muezzin.nameAr : muezzin.nameEn,
                          style: DhikrTextStyles.heritage(size: 15, color: p.emeraldText),
                        ),
                      ],
                    ),
                  ),
                  LiquidPressScale(
                    onTap: () {
                      c.previewMuezzin(muezzin);
                      showFullAudioPlayerSheet(context, c);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                      decoration: BoxDecoration(
                        color: p.lapis,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.goldBright.withValues(alpha: 0.6)),
                      ),
                      child: Text(
                        s.previewBtn,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // جدول المواقيت الزجاجية
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(
            children: List.generate(keys.length, (i) {
              final key = keys[i];
              final dt = prayers.byKey(key);
              final isNext = key == next.key;
              final enabled = c.isAdhanEnabled(key);
              return FadeSlideEntrance(
                delayMs: 50 + (i * 35),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: LiquidGlassCard(
                    palette: p,
                    borderRadius: 16,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    tintColor: isNext ? p.goldSoft : null,
                    borderColor: isNext ? p.gold : null,
                    child: Row(
                      children: [
                        Transform.rotate(
                          angle: 0.785,
                          child: Container(
                            width: 7,
                            height: 7,
                            color: isNext ? p.gold : p.emerald,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          s.prayerName(key),
                          style: DhikrTextStyles.heritage(size: 16.5, color: p.ink),
                        ),
                        if (isNext) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: p.emerald,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              s.upcomingBadge,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: p.emeraldInk,
                              ),
                            ),
                          ),
                        ],
                        const Spacer(),
                        Text(
                          ArabicFormat.time12h(dt, arabic: ar),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: p.ink,
                          ),
                        ),
                        const SizedBox(width: 10),
                        LiquidPressScale(
                          onTap: () => c.toggleAdhan(key),
                          scaleDown: 0.86,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: enabled ? p.emerald : p.bgAlt,
                            ),
                            child: Icon(
                              enabled
                                  ? Icons.notifications_active_rounded
                                  : Icons.notifications_off_outlined,
                              size: 17,
                              color: enabled ? p.goldBright : p.inkMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        CreatorSignatureFooter(palette: p, strings: s),
      ],
    );
  }
}
