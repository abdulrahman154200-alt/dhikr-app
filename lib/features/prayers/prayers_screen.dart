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

/// شاشة مواقيت الصلاة والأذان — اضغط على أي صلاة للدخول واختيار صوت المؤذن واختباره فوراً!
class PrayersScreen extends StatelessWidget {
  const PrayersScreen({super.key, required this.controller});

  final DhikrController controller;

  void _openPrayerMuezzinSheet(BuildContext context, String prayerKey) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PrayerMuezzinPage(
          controller: controller,
          prayerKey: prayerKey,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = c.palette;
    final s = c.strings;
    final ar = s.isAr;
    final prayers = c.todayPrayers;
    final next = prayers.nextPrayer(c.now);

    const keys = ['fajr', 'shuruq', 'dhuhr', 'asr', 'maghrib', 'isha'];

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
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

        // تلميح سريع أن كل صلاة قابلة للفتح لاختيار المؤذن
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(Icons.touch_app_rounded, size: 15, color: p.gold),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  ar
                      ? 'اضغط على أي صلاة للدخول واختيار صوت المؤذن واختبار الأذان'
                      : 'Tap any prayer to choose its muezzin voice and test Adhan',
                  style: TextStyle(fontSize: 11.5, color: p.inkMuted),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // جدول المواقيت — كل صف يفتح صفحة اختيار المؤذن لتلك الصلاة
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(
            children: keys.map((key) {
              final dt = prayers.byKey(key);
              final isNext = key == next.key;
              final enabled = c.isAdhanEnabled(key);
              final muezzin = c.muezzinForPrayer(key);

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: LiquidPressScale(
                  onTap: () => _openPrayerMuezzinSheet(context, key),
                  child: LiquidGlassCard(
                    palette: p,
                    borderRadius: 16,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    s.prayerName(key),
                                    style: DhikrTextStyles.heritage(size: 17, color: p.ink),
                                  ),
                                  if (isNext) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: p.emerald,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        s.upcomingBadge,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: p.emeraldInk,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                enabled
                                    ? (ar ? muezzin.nameAr : muezzin.nameEn)
                                    : (ar ? 'الأذان متوقف — اضغط للتعديل' : 'Muted — tap to edit'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 11, color: p.inkMuted),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          ArabicFormat.time12h(dt, arabic: ar),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: p.ink,
                          ),
                        ),
                        const SizedBox(width: 8),
                        LiquidPressScale(
                          onTap: () => c.toggleAdhan(key),
                          scaleDown: 0.85,
                          child: Container(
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
                        const SizedBox(width: 2),
                        Icon(
                          ar ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                          color: p.gold,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        CreatorSignatureFooter(palette: p, strings: s),
      ],
    );
  }
}

/// صفحة اختيار صوت المؤذن لصلاة محددة (أو لجميع الصلوات) مع زر اختبار الأذان الفوري بدون إنترنت.
class PrayerMuezzinPage extends StatelessWidget {
  const PrayerMuezzinPage({
    super.key,
    required this.controller,
    required this.prayerKey,
  });

  final DhikrController controller;
  final String prayerKey;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (_, _) {
        final c = controller;
        final p = c.palette;
        final s = c.strings;
        final ar = s.isAr;
        final prayerLabel = s.prayerName(prayerKey);
        final prayerTime = c.todayPrayers.byKey(prayerKey);
        final selected = c.muezzinForPrayer(prayerKey);
        final enabled = c.isAdhanEnabled(prayerKey);

        return Directionality(
          textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            backgroundColor: p.bg,
            appBar: AppBar(
              backgroundColor: p.emerald,
              foregroundColor: p.goldBright,
              elevation: 0,
              title: Text(
                ar ? 'أذان $prayerLabel' : '$prayerLabel Adhan',
                style: DhikrTextStyles.heritage(size: 20, color: p.goldBright),
              ),
            ),
            body: LiquidGlassBackground(
              palette: p,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
                children: [
                  // بطاقة حالة الصلاة وزر التفعيل
                  LiquidGlassCard(
                    palette: p,
                    borderColor: p.gold,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$prayerLabel — ${ArabicFormat.time12h(prayerTime, arabic: ar)}',
                                    style: DhikrTextStyles.heritage(size: 19, color: p.emeraldText),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    ar
                                        ? 'المؤذن الحالي: ${selected.nameAr}'
                                        : 'Selected: ${selected.nameEn}',
                                    style: TextStyle(fontSize: 12, color: p.inkMuted),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: enabled,
                              activeThumbColor: p.gold,
                              onChanged: (_) => c.toggleAdhan(prayerKey),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // زر اختبار صوت الأذان الآن كإشعار أندرويد حقيقي!
                        LiquidPressScale(
                          onTap: () async {
                            await c.sendTestAdhanNotification(prayerKey);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ar
                                      ? 'تم إرسال إشعار اختبار الأذان بصوت ${selected.nameAr}'
                                      : 'Test Adhan notification sent (${selected.nameEn})',
                                ),
                              ),
                            );
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [p.emerald, p.emeraldSoft]),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: p.goldBright),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.notifications_active_rounded,
                                    size: 18, color: p.goldBright),
                                const SizedBox(width: 8),
                                Text(
                                  ar ? 'اختبار صوت الأذان الآن' : 'Test Adhan Alarm Now',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: p.emeraldInk,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  Text(
                    s.adhanMuezzinSection,
                    style: DhikrTextStyles.heritage(size: 17, color: p.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ar
                        ? 'جميع أصوات المؤذنين مدمجة داخل التطبيق لتعمل وقت الأذان بدون إنترنت.'
                        : 'All muezzin voices are bundled offline inside the app.',
                    style: TextStyle(fontSize: 11.5, color: p.inkMuted),
                  ),
                  const SizedBox(height: 10),

                  ...DhikrCatalog.muezzins.map((m) {
                    final isSelected = selected.id == m.id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: LiquidPressScale(
                        onTap: () => c.setMuezzinForPrayer(
                          prayerKey: prayerKey,
                          muezzin: m,
                          applyToAll: false,
                        ),
                        child: LiquidGlassCard(
                          palette: p,
                          tintColor: isSelected ? p.goldSoft : null,
                          borderColor: isSelected ? p.gold : null,
                          borderWidth: isSelected ? 1.5 : 1.0,
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: p.gold, width: 1.4),
                                      gradient: const RadialGradient(
                                        colors: [
                                          Color(0xFFE7D4AE),
                                          Color(0xFFB79458),
                                          Color(0xFF6E5226),
                                        ],
                                      ),
                                    ),
                                    child: Text(
                                      m.initials,
                                      style: DhikrTextStyles.heritage(
                                        size: 13.5,
                                        color: const Color(0xFF241908),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                ar ? m.nameAr : m.nameEn,
                                                style: DhikrTextStyles.heritage(
                                                  size: 16,
                                                  color: p.ink,
                                                ),
                                              ),
                                            ),
                                            if (isSelected) ...[
                                              const SizedBox(width: 6),
                                              Icon(Icons.check_circle_rounded,
                                                  size: 17, color: p.emeraldText),
                                            ],
                                          ],
                                        ),
                                        Text(
                                          ar ? m.titleAr : m.titleEn,
                                          style: TextStyle(fontSize: 11, color: p.inkMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  LiquidPressScale(
                                    onTap: () {
                                      c.previewMuezzin(m);
                                      showFullAudioPlayerSheet(context, c);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: p.lapis,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.play_arrow_rounded,
                                              size: 16, color: p.goldBright),
                                          const SizedBox(width: 3),
                                          Text(
                                            s.previewBtn,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (isSelected) ...[
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(color: p.gold),
                                      foregroundColor: p.emeraldText,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () {
                                      c.setMuezzinForPrayer(
                                        prayerKey: prayerKey,
                                        muezzin: m,
                                        applyToAll: true,
                                      );
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            ar
                                                ? 'تم تعيين ${m.nameAr} لجميع الصلوات'
                                                : '${m.nameEn} applied to all prayers',
                                          ),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      ar ? 'تطبيق على جميع الصلوات' : 'Apply to all prayers',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  CreatorSignatureFooter(palette: p, strings: s),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
