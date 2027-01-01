import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_brand.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/dhikr_theme.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/widgets/creator_watermark.dart';
import '../../core/widgets/liquid_glass.dart';
import '../../core/widgets/mamluk_ornaments.dart';
import '../../state/dhikr_controller.dart';

/// شاشة الإعدادات الخفيفة والسريعة:
/// تسجيل الدخول المحلي، اللغة (عربي/إنجليزي)، المظهر، إعدادات القراءة، وحول التطبيق.
/// (تم نقل إعدادات الأذان والمؤذنين إلى شاشة المواقيت كما طلب المستخدم).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final DhikrController controller;

  void _openSignInSheet(BuildContext context) {
    final c = controller;
    final p = c.palette;
    final s = c.strings;
    final nameCtrl = TextEditingController(text: c.userName);
    final emailCtrl = TextEditingController(text: c.userEmail);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 14,
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: p.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  s.signInTitle,
                  style: DhikrTextStyles.heritage(size: 21, color: p.emeraldText),
                ),
                const SizedBox(height: 4),
                Text(
                  s.localAccountNote,
                  style: TextStyle(fontSize: 12, color: p.inkMuted),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: s.fullNameHint,
                    prefixIcon: Icon(Icons.person_outline_rounded, color: p.gold),
                    filled: true,
                    fillColor: p.bgAlt,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: p.border),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: s.emailHint,
                    prefixIcon: Icon(Icons.email_outlined, color: p.gold),
                    filled: true,
                    fillColor: p.bgAlt,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: p.border),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                LiquidPressScale(
                  onTap: () {
                    final name = nameCtrl.text.trim();
                    final email = emailCtrl.text.trim();
                    if (name.isEmpty) return;
                    c.signIn(name: name, email: email.isEmpty ? 'user@dhikr.local' : email);
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [p.emerald, p.emeraldSoft]),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: p.goldBright),
                    ),
                    child: Text(
                      s.signInBtn,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: p.emeraldInk,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = c.palette;
    final s = c.strings;
    final ar = s.isAr;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [p.emerald, p.lapisDark],
            ),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
            border: Border(bottom: BorderSide(color: p.gold, width: 1.4)),
          ),
          child: MamlukPatternOverlay(
            color: const Color(0x18D4AF63),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                child: Row(
                  children: [
                    DhikrEmblemBadge(palette: p, size: 46),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                s.settingsTitle,
                                style: DhikrTextStyles.heritage(size: 22, color: p.goldBright),
                              ),
                              const SizedBox(width: 8),
                              CreatorHeaderBadge(strings: s),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            ar
                                ? 'الحساب، اللغة، المظهر، وإعدادات القراءة'
                                : 'Account, language, appearance & reading',
                            style: TextStyle(
                              fontSize: 12,
                              color: p.emeraldInk.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    MamlukStar(size: 20, color: p.goldBright),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 1. الحساب وتسجيل الدخول
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: LiquidGlassCard(
            palette: p,
            borderColor: p.gold.withValues(alpha: 0.35),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle(icon: Icons.person_rounded, title: s.accountSection, palette: p),
                const SizedBox(height: 12),
                if (c.isSignedIn) ...[
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: [p.emerald, p.emeraldSoft]),
                          border: Border.all(color: p.gold, width: 1.5),
                        ),
                        child: Text(
                          c.userName.isNotEmpty ? c.userName.characters.first : 'ذ',
                          style: DhikrTextStyles.heritage(size: 20, color: p.goldBright),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${s.signedInAs}، ${c.userName}',
                              style: DhikrTextStyles.heritage(size: 16, color: p.ink),
                            ),
                            Text(
                              c.userEmail,
                              style: TextStyle(fontSize: 12, color: p.inkMuted),
                            ),
                          ],
                        ),
                      ),
                      LiquidPressScale(
                        onTap: c.signOut,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: p.bgAlt,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: p.border),
                          ),
                          child: Text(
                            s.signOutBtn,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: p.inkMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Text(
                    s.signInSubtitle,
                    style: TextStyle(fontSize: 12, color: p.inkMuted, height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  LiquidPressScale(
                    onTap: () => _openSignInSheet(context),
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
                          Icon(Icons.login_rounded, size: 18, color: p.goldBright),
                          const SizedBox(width: 8),
                          Text(
                            s.signInBtn,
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
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 2. اللغة
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: LiquidGlassCard(
            palette: p,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle(icon: Icons.translate_rounded, title: s.languageSection, palette: p),
                const SizedBox(height: 10),
                Row(
                  children: AppLanguage.values.map((lang) {
                    final active = c.language == lang;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: lang == AppLanguage.en && s.isAr ? 0 : (s.isAr ? 8 : 0),
                          right: lang == AppLanguage.ar && !s.isAr ? 8 : 0,
                        ),
                        child: LiquidPressScale(
                          onTap: () => c.setLanguage(lang),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active ? p.emerald : p.bgAlt,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: active ? p.gold : p.border,
                                width: active ? 1.4 : 1.0,
                              ),
                            ),
                            child: Text(
                              '${lang.label} (${lang.shortCode})',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                                color: active ? p.emeraldInk : p.ink,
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

        // 3. المظهر
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: LiquidGlassCard(
            palette: p,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle(icon: Icons.palette_outlined, title: s.appearanceSection, palette: p),
                const SizedBox(height: 10),
                Row(
                  children: DhikrThemeMode.values.map((mode) {
                    final active = c.themeMode == mode;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: mode == DhikrThemeMode.night ? 0 : 7),
                        child: LiquidPressScale(
                          onTap: () => c.setThemeMode(mode),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active ? p.emerald : p.bgAlt,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: active ? p.gold : p.border),
                            ),
                            child: Text(
                              s.themeLabel(mode.name, mode.label),
                              style: TextStyle(
                                fontSize: 11.5,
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

        // 4. إعدادات قراءة المصحف
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: LiquidGlassCard(
            palette: p,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle(icon: Icons.menu_book_rounded, title: s.readingSettings, palette: p),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(s.quranFontSize, style: TextStyle(fontSize: 13, color: p.ink)),
                    const Spacer(),
                    Text(
                      ArabicFormat.digits(c.mushafFontSize.round(), arabic: ar),
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.gold),
                    ),
                  ],
                ),
                Slider(
                  value: c.mushafFontSize,
                  min: 16,
                  max: 30,
                  divisions: 14,
                  activeColor: p.gold,
                  onChanged: c.setMushafFontSize,
                ),
                Material(
                  type: MaterialType.transparency,
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(s.keepScreenAwake, style: TextStyle(fontSize: 13, color: p.ink)),
                        activeThumbColor: p.gold,
                        value: c.keepScreenAwake,
                        onChanged: (_) => c.toggleKeepScreenAwake(),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          ar
                              ? 'تلاوة آية «وذكّر» عند فتح التطبيق'
                              : 'Recite opening ayah on launch',
                          style: TextStyle(fontSize: 13, color: p.ink),
                        ),
                        subtitle: Text(
                          ar
                              ? 'تستمر شاشة البداية حتى انتهاء الآية (٦ ثوانٍ) بصوت الشيخ المنشاوي'
                              : 'Splash stays until the 6s ayah by Al-Minshawi finishes',
                          style: TextStyle(fontSize: 11, color: p.inkMuted),
                        ),
                        activeThumbColor: p.gold,
                        value: c.openingAyahEnabled,
                        onChanged: (_) => c.toggleOpeningAyah(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 5. اختصار سريع لقسم المواقيت والأذان
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: LiquidPressScale(
            onTap: () => c.setActiveTab(4),
            child: LiquidGlassCard(
              palette: p,
              child: Row(
                children: [
                  Icon(Icons.notifications_active_rounded, color: p.gold),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ar ? 'إعدادات الأذان والمؤذنين' : 'Adhan & Muezzin Settings',
                          style: DhikrTextStyles.heritage(size: 15.5, color: p.ink),
                        ),
                        Text(
                          ar
                              ? 'انتقل إلى خانة المواقيت واضغط على أي صلاة لاختيار المؤذن'
                              : 'Go to Prayers and tap any prayer to pick its muezzin',
                          style: TextStyle(fontSize: 11.5, color: p.inkMuted),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    ar ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                    color: p.gold,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 6. حول التطبيق وحقوق الملكية باسم عبدالرحمن عيد
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: LiquidGlassCard(
            palette: p,
            borderColor: p.gold.withValues(alpha: 0.55),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                DhikrEmblemBadge(palette: p, size: 58),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.appName,
                        style: DhikrTextStyles.heritage(size: 19, color: p.emeraldText),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.designedBy,
                        style: DhikrTextStyles.heritage(size: 14, color: p.gold),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${s.copyright} • ${s.version}',
                        style: TextStyle(fontSize: 11, color: p.inkMuted),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppBrand.privacyPolicyUrl,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10.5, color: p.lapisText),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.palette,
  });

  final IconData icon;
  final String title;
  final DhikrPalette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: palette.gold),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: DhikrTextStyles.heritage(size: 16.5, color: palette.ink),
          ),
        ),
      ],
    );
  }
}
