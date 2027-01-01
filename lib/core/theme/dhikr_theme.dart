import 'package:material_ui/material_ui.dart';

/// أوضاع المظهر الثلاثة لتطبيق «ذِكر».
enum DhikrThemeMode {
  papyrus('ورقي دافئ'),
  light('فاتح ناعم'),
  night('ليل القاهرة');

  const DhikrThemeMode(this.label);
  final String label;
}

/// لوحة الألوان التراثية المصرية المملوكية.
@immutable
class DhikrPalette {
  const DhikrPalette({
    required this.mode,
    required this.bg,
    required this.bgAlt,
    required this.surface,
    required this.emerald,
    required this.emeraldSoft,
    required this.emeraldText,
    required this.emeraldInk,
    required this.lapis,
    required this.lapisDark,
    required this.lapisText,
    required this.lapisInk,
    required this.gold,
    required this.goldBright,
    required this.goldSoft,
    required this.ink,
    required this.inkMuted,
    required this.border,
    required this.borderStrong,
    required this.navBg,
    required this.watermarkColor,
  });

  final DhikrThemeMode mode;
  final Color bg;
  final Color bgAlt;
  final Color surface;
  final Color emerald;
  final Color emeraldSoft;
  final Color emeraldText;
  final Color emeraldInk;
  final Color lapis;
  final Color lapisDark;
  final Color lapisText;
  final Color lapisInk;
  final Color gold;
  final Color goldBright;
  final Color goldSoft;
  final Color ink;
  final Color inkMuted;
  final Color border;
  final Color borderStrong;
  final Color navBg;
  final Color watermarkColor;

  bool get isDark => mode == DhikrThemeMode.night;

  static const DhikrPalette papyrus = DhikrPalette(
    mode: DhikrThemeMode.papyrus,
    bg: Color(0xFFF6EFE0),
    bgAlt: Color(0xFFEFE4CC),
    surface: Color(0xFFFBF6EB),
    emerald: Color(0xFF0F3D34),
    emeraldSoft: Color(0xFF1A5448),
    emeraldText: Color(0xFF0F3D34),
    emeraldInk: Color(0xFFF8F2E4),
    lapis: Color(0xFF1E4D6B),
    lapisDark: Color(0xFF14364D),
    lapisText: Color(0xFF1E4D6B),
    lapisInk: Color(0xFFF2F5F7),
    gold: Color(0xFFB88B3A),
    goldBright: Color(0xFFD4AF63),
    goldSoft: Color(0x28B88B3A),
    ink: Color(0xFF1F241F),
    inkMuted: Color(0xFF5F5B4E),
    border: Color(0x55B88B3A),
    borderStrong: Color(0x400F3D34),
    navBg: Color(0xFFFBF5E8),
    watermarkColor: Color(0x110F3D34),
  );

  static const DhikrPalette light = DhikrPalette(
    mode: DhikrThemeMode.light,
    bg: Color(0xFFF8F8F4),
    bgAlt: Color(0xFFEFEFE7),
    surface: Color(0xFFFFFFFF),
    emerald: Color(0xFF0F3D34),
    emeraldSoft: Color(0xFF1D5D50),
    emeraldText: Color(0xFF0F3D34),
    emeraldInk: Color(0xFFFAFAF7),
    lapis: Color(0xFF1E4D6B),
    lapisDark: Color(0xFF14364D),
    lapisText: Color(0xFF1E4D6B),
    lapisInk: Color(0xFFFFFFFF),
    gold: Color(0xFFA97C2F),
    goldBright: Color(0xFFCFA756),
    goldSoft: Color(0x20A97C2F),
    ink: Color(0xFF16221E),
    inkMuted: Color(0xFF55645E),
    border: Color(0x260F3D34),
    borderStrong: Color(0x66A97C2F),
    navBg: Color(0xFFFFFFFF),
    watermarkColor: Color(0x0E0F3D34),
  );

  static const DhikrPalette night = DhikrPalette(
    mode: DhikrThemeMode.night,
    bg: Color(0xFF0F1A18),
    bgAlt: Color(0xFF14221F),
    surface: Color(0xFF172724),
    emerald: Color(0xFF174F44),
    emeraldSoft: Color(0xFF226658),
    emeraldText: Color(0xFF8AD4BF),
    emeraldInk: Color(0xFFF4ECDA),
    lapis: Color(0xFF245C80),
    lapisDark: Color(0xFF14364D),
    lapisText: Color(0xFF8EC3E6),
    lapisInk: Color(0xFFEDF4F8),
    gold: Color(0xFFCFA95A),
    goldBright: Color(0xFFE2C27A),
    goldSoft: Color(0x28CFA95A),
    ink: Color(0xFFEDE4D0),
    inkMuted: Color(0xFF9EB0A8),
    border: Color(0x47CFA95A),
    borderStrong: Color(0x7ACFA95A),
    navBg: Color(0xFF12201D),
    watermarkColor: Color(0x13E2C27A),
  );

  static DhikrPalette of(DhikrThemeMode mode) {
    switch (mode) {
      case DhikrThemeMode.papyrus:
        return papyrus;
      case DhikrThemeMode.light:
        return light;
      case DhikrThemeMode.night:
        return night;
    }
  }

  ThemeData toThemeData() {
    final brightness = isDark ? Brightness.dark : Brightness.light;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: emerald,
        onPrimary: emeraldInk,
        secondary: gold,
        onSecondary: const Color(0xFF1B160C),
        surface: surface,
        onSurface: ink,
        error: const Color(0xFFB33A2E),
        onError: Colors.white,
      ),
      fontFamily: 'sans-serif',
    );
  }
}

/// خطوط تراثية ومصحفية حقيقية مدمجة بالكامل داخل التطبيق (Offline).
abstract final class DhikrTextStyles {
  static const List<String> heritageFallback = [
    'Amiri',
    'Traditional Arabic',
    'Noto Naskh Arabic',
    'serif',
  ];

  static const List<String> quranFallback = [
    'AmiriQuran',
    'Amiri',
    'Traditional Arabic',
    'Noto Naskh Arabic',
    'serif',
  ];

  static TextStyle heritage({
    double size = 16,
    FontWeight weight = FontWeight.w700,
    Color? color,
    double? height,
  }) =>
      TextStyle(
        fontFamily: 'Amiri',
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        fontFamilyFallback: heritageFallback,
      );

  static TextStyle quran({
    double size = 21,
    Color? color,
    double height = 2.05,
  }) =>
      TextStyle(
        fontFamily: 'AmiriQuran',
        fontSize: size,
        fontWeight: FontWeight.w400,
        color: color,
        height: height,
        fontFamilyFallback: quranFallback,
      );
}
