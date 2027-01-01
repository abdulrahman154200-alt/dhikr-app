import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_brand.dart';
import '../../core/theme/dhikr_theme.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/utils/prayer_calculator.dart';
import '../../core/widgets/mamluk_ornaments.dart';
import '../../data/dhikr_catalog.dart';
import '../../state/dhikr_controller.dart';

/// شاشة مواقيت الصلاة (الهيئة المصرية العامة للمساحة) + المظهر + حول التطبيق.
class PrayersScreen extends StatelessWidget {
  const PrayersScreen({super.key, required this.controller});

  final DhikrController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = c.palette;
    final prayers = c.todayPrayers;
    final next = prayers.nextPrayer(c.now);

    const rows = [
      ('fajr', 'الفجر'),
      ('shuruq', 'الشروق'),
      ('dhuhr', 'الظهر'),
      ('asr', 'العصر'),
      ('maghrib', 'المغرب'),
      ('isha', 'العشاء'),
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        // الترويسة
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [p.emerald, p.emeraldSoft],
            ),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(26)),
            border: Border(bottom: BorderSide(color: p.gold, width: 1.5)),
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
                                'مواقيت الصلاة',
                                style: DhikrTextStyles.heritage(size: 22, color: p.goldBright),
                              ),
                              Text(
                                'الهيئة المصرية العامة للمساحة',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: p.emeraldInk.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // اختيار المحافظة المصرية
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
                                      child: Text(city.name),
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

        // جدول المواقيت
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(
            children: rows.map((entry) {
              final key = entry.$1;
              final name = entry.$2;
              final dt = prayers.byKey(key);
              final isNext = key == next.key;
              final enabled = c.isAdhanEnabled(key);
              return Container(
                margin: const EdgeInsets.only(bottom: 7),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: isNext ? p.goldSoft : p.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isNext ? p.gold : p.border),
                ),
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
                      name,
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
                          'القادمة',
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
                      ArabicFormat.time12h(dt),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () => c.toggleAdhan(key),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: enabled ? p.emerald : p.bgAlt,
                        ),
                        child: Icon(
                          enabled ? Icons.notifications_active_rounded : Icons.notifications_off_outlined,
                          size: 17,
                          color: enabled ? p.goldBright : p.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),

        // مظهر التطبيق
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مظهر القراءة والتطبيق',
                  style: DhikrTextStyles.heritage(size: 16, color: p.ink),
                ),
                const SizedBox(height: 10),
                Row(
                  children: DhikrThemeMode.values.map((mode) {
                    final active = c.themeMode == mode;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: mode == DhikrThemeMode.night ? 0 : 7),
                        child: InkWell(
                          onTap: () => c.setThemeMode(mode),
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
                              mode.label,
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
        ),
        const SizedBox(height: 12),

        // بطاقة الملكية الفكرية وحول التطبيق باسم عبدالرحمن عيد
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: p.gold, width: 1.2),
            ),
            child: Row(
              children: [
                DhikrEmblemBadge(palette: p, size: 58),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'تطبيق ${AppBrand.appName}',
                        style: DhikrTextStyles.heritage(size: 18, color: p.emeraldText),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'تصميم وتطوير: ${AppBrand.creatorName}',
                        style: DhikrTextStyles.heritage(
                          size: 14.5,
                          color: p.gold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${AppBrand.copyrightNotice} • ${AppBrand.versionLabel}',
                        style: TextStyle(fontSize: 11, color: p.inkMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
