import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_strings.dart';
import '../../core/theme/dhikr_theme.dart';
import '../../core/widgets/liquid_glass.dart';
import '../../core/widgets/mamluk_ornaments.dart';

/// شاشة البداية التراثية بأنيميشن فتح سينمائي وهالة ذهبية وزجاج سائل.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinished,
    this.strings = const AppStrings(AppLanguage.ar),
  });

  final VoidCallback onFinished;
  final AppStrings strings;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entryCtrl;
  late final AnimationController _haloCtrl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();

    _haloCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _scaleAnim = CurvedAnimation(
      parent: _entryCtrl,
      curve: const Interval(0.0, 0.72, curve: Curves.easeOutBack),
    );
    _fadeAnim = CurvedAnimation(
      parent: _entryCtrl,
      curve: const Interval(0.15, 0.9, curve: Curves.easeOutCubic),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entryCtrl,
        curve: const Interval(0.28, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _timer = Timer(const Duration(milliseconds: 2100), () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _entryCtrl.dispose();
    _haloCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = DhikrPalette.papyrus;
    final s = widget.strings;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF07211C), Color(0xFF0F3D34), Color(0xFF102F40)],
          ),
        ),
        child: MamlukPatternOverlay(
          color: const Color(0x18D4AF63),
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(),
                // هالة دوّارة ذهبية ناعمة حول أيقونة التطبيق
                Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _haloCtrl,
                      builder: (_, _) {
                        return Transform.rotate(
                          angle: _haloCtrl.value * 2 * math.pi,
                          child: Container(
                            width: 190,
                            height: 190,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: palette.goldBright.withValues(alpha: 0.28),
                                width: 1.2,
                              ),
                              gradient: RadialGradient(
                                colors: [
                                  palette.goldBright.withValues(alpha: 0.16),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    ScaleTransition(
                      scale: _scaleAnim,
                      child: DhikrEmblemBadge(palette: palette, size: 132),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            MamlukStar(size: 16, color: palette.goldBright),
                            const SizedBox(width: 12),
                            Text(
                              s.appName,
                              style: DhikrTextStyles.heritage(
                                size: 42,
                                color: palette.goldBright,
                              ),
                            ),
                            const SizedBox(width: 12),
                            MamlukStar(size: 16, color: palette.goldBright),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            s.tagline,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFFD8D0BE),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                FadeTransition(
                  opacity: _fadeAnim,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 30, left: 24, right: 24),
                    child: LiquidGlassCard(
                      palette: DhikrPalette.night,
                      borderRadius: 20,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      tintColor: const Color(0x280F3D34),
                      borderColor: palette.goldBright.withValues(alpha: 0.45),
                      child: Column(
                        children: [
                          Text(
                            s.designedBy,
                            style: DhikrTextStyles.heritage(
                              size: 14,
                              weight: FontWeight.w600,
                              color: palette.goldBright,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.copyright,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFFC5D0CA),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
