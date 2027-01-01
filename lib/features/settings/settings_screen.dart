import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_brand.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/dhikr_theme.dart';
import '../../core/widgets/creator_watermark.dart';
import '../../core/widgets/liquid_glass.dart';
import '../../core/widgets/mamluk_ornaments.dart';
import '../../data/dhikr_catalog.dart';
import '../../state/dhikr_controller.dart';
import '../audio/full_player_sheet.dart';

/// شاشة الإعدادات بنظام الزجاج السائل:
/// تسجيل الدخول المحلي، اللغة (عربي/إنجليزي)، اختيار مؤذن الإذاعة للأذان، المظهر، وحقوق الملكية.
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
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: LiquidGlassCard(
            palette: p,
            borderRadius: 26,
            blurSigma: 24,
            borderColor: p.gold.withValues(alpha: 0.5),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
                      fillColor: p.bgAlt.withValues(alpha: 0.65),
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
                      fillColor: p.bgAlt.withValues(alpha: 0.65),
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

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // الترويسة الزجاجية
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
                            s.settingsSubtitle,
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
          child: FadeSlideEntrance(
            delayMs: 30,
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
        ),
        const SizedBox(height: 12),

        // 2. اللغة (العربية / الإنجليزية)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: FadeSlideEntrance(
            delayMs: 80,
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
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active ? p.emerald : p.bgAlt.withValues(alpha: 0.7),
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
        ),
        const SizedBox(height: 12),

        // 3. صوت الأذان — مؤذنو إذاعة القرآن الكريم المصرية
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: FadeSlideEntrance(
            delayMs: 130,
            child: LiquidGlassCard(
              palette: p,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionTitle(
                    icon: Icons.record_voice_over_rounded,
                    title: s.adhanMuezzinSection,
                    palette: p,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.adhanMuezzinHint,
                    style: TextStyle(fontSize: 11.5, color: p.inkMuted, height: 1.45),
                  ),
                  const SizedBox(height: 10),
                  ...DhikrCatalog.muezzins.map((m) {
                    final selected = c.selectedMuezzinId == m.id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: LiquidPressScale(
                        onTap: () => c.selectMuezzin(m),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: selected ? p.goldSoft : p.bgAlt.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: selected ? p.gold : p.border,
                              width: selected ? 1.4 : 1.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: p.gold, width: 1.2),
                                  gradient: const RadialGradient(
                                    colors: [Color(0xFFE7D4AE), Color(0xFFB79458), Color(0xFF6E5226)],
                                  ),
                                ),
                                child: Text(
                                  m.initials,
                                  style: DhikrTextStyles.heritage(
                                    size: 12.5,
                                    color: const Color(0xFF241908),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            s.isAr ? m.nameAr : m.nameEn,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: DhikrTextStyles.heritage(
                                              size: 14.5,
                                              color: p.ink,
                                            ),
                                          ),
                                        ),
                                        if (selected) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 1.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: p.emerald,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              s.selectedBadge,
                                              style: TextStyle(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w700,
                                                color: p.emeraldInk,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    Text(
                                      s.isAr ? m.titleAr : m.titleEn,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 11, color: p.inkMuted),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              LiquidPressScale(
                                onTap: () {
                                  c.previewMuezzin(m);
                                  showFullAudioPlayerSheet(context, c);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: p.lapis,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: p.goldBright.withValues(alpha: 0.6)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.play_arrow_rounded, size: 15, color: p.goldBright),
                                      const SizedBox(width: 2),
                                      Text(
                                        s.previewBtn,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  Text(
                    s.adhanNote,
                    style: TextStyle(fontSize: 10.5, color: p.inkMuted, height: 1.45),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 4. المظهر (الزجاج السائل)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: FadeSlideEntrance(
            delayMs: 180,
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
                          padding: EdgeInsets.only(
                            left: mode == DhikrThemeMode.night ? 0 : 7,
                          ),
                          child: LiquidPressScale(
                            onTap: () => c.setThemeMode(mode),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active ? p.emerald : p.bgAlt.withValues(alpha: 0.7),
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
        ),
        const SizedBox(height: 12),

        // 5. حول التطبيق وحقوق الملكية باسم عبدالرحمن عيد
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: FadeSlideEntrance(
            delayMs: 220,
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
