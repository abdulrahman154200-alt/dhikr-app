import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_strings.dart';
import '../../core/theme/dhikr_theme.dart';
import '../../core/widgets/liquid_glass.dart';
import '../../core/widgets/mamluk_ornaments.dart';

/// شاشة البداية التراثية بأنيميشن فتح سينمائي وهالة ذهبية وتلاوة آية الافتتاح «وذكّر».
/// تبقى ظاهرة حتى تنتهي الآية تلقائيًا ثم تنتقل للرئيسية (مع إمكانية التخطي بلمسة).
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinished,
    this.strings = const AppStrings(AppLanguage.ar),
    this.openingAyahFinished,
    this.waitForAyah = true,
  });

  final VoidCallback onFinished;
  final AppStrings strings;
  final ValueListenable<bool>? openingAyahFinished;
  final bool waitForAyah;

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
  Timer? _minTimer;
  Timer? _maxTimer;
  bool _minPassed = false;
  bool _exited = false;

  void _finishNow() {
    if (_exited || !mounted) return;
    _exited = true;
    _minTimer?.cancel();
    _maxTimer?.cancel();
    widget.onFinished();
  }

  void _tryAutoFinish() {
    if (!_minPassed) return;
    if (!widget.waitForAyah || widget.openingAyahFinished?.value == true) {
      _finishNow();
    }
  }

  void _onAyahStateChanged() {
    _tryAutoFinish();
  }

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

    widget.openingAyahFinished?.addListener(_onAyahStateChanged);

    // حد أدنى لظهور أنيميشن البداية حتى لو تعذر تشغيل الصوت على المتصفح
    _minTimer = Timer(const Duration(milliseconds: 1800), () {
      _minPassed = true;
      _tryAutoFinish();
    });

    // حد أقصى آمن لضمان الدخول تلقائيًا بعد انتهاء الآية (٦.٤ ثانية + هامش بسيط)
    _maxTimer = Timer(
      Duration(milliseconds: widget.waitForAyah ? 8200 : 2100),
      _finishNow,
    );
  }

  @override
  void dispose() {
    widget.openingAyahFinished?.removeListener(_onAyahStateChanged);
    _minTimer?.cancel();
    _maxTimer?.cancel();
    _entryCtrl.dispose();
    _haloCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = DhikrPalette.papyrus;
    final s = widget.strings;
    final ar = s.isAr;

    return GestureDetector(
      onTap: _finishNow,
      child: Scaffold(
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
                              width: 184,
                              height: 184,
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
                        child: DhikrEmblemBadge(palette: palette, size: 126),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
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
                          const SizedBox(height: 14),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 22),
                            child: Column(
                              children: [
                                Text(
                                  '﴿ وَذَكِّرْ فَإِنَّ ٱلذِّكْرَىٰ تَنفَعُ ٱلْمُؤْمِنِينَ ﴾',
                                  textAlign: TextAlign.center,
                                  textDirection: TextDirection.rtl,
                                  style: DhikrTextStyles.quran(
                                    size: 20,
                                    color: const Color(0xFFFBF3E0),
                                    height: 1.85,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  ar
                                      ? 'سورة الذاريات: ٥٥ • بصوت الشيخ محمد صديق المنشاوي'
                                      : 'Adh-Dhariyat 51:55 • Sheikh Muhammad Siddiq Al-Minshawi',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: palette.goldBright.withValues(alpha: 0.85),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                if (widget.waitForAyah) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    ar ? 'اضغط في أي مكان للتخطي' : 'Tap anywhere to skip',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: const Color(0xFFC5D0CA).withValues(alpha: 0.65),
                                    ),
                                  ),
                                ],
                              ],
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
                      padding: const EdgeInsets.only(bottom: 28, left: 24, right: 24),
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
      ),
    );
  }
}
