import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_brand.dart';
import '../../core/theme/dhikr_theme.dart';
import '../../core/widgets/mamluk_ornaments.dart';

/// شاشة البداية التراثية بأيقونة تطبيق «ذِكر» وتوقيع المالك.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _opacity = 0.0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) setState(() => _opacity = 1.0);
    });
    _timer = Timer(const Duration(milliseconds: 1700), () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = DhikrPalette.papyrus;
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A2B24), Color(0xFF0F3D34), Color(0xFF0B2E27)],
          ),
        ),
        child: MamlukPatternOverlay(
          color: const Color(0x18D4AF63),
          child: SafeArea(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 700),
              opacity: _opacity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  DhikrEmblemBadge(palette: palette, size: 132),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      MamlukStar(size: 16, color: palette.goldBright),
                      const SizedBox(width: 12),
                      Text(
                        AppBrand.appName,
                        style: DhikrTextStyles.heritage(
                          size: 40,
                          color: palette.goldBright,
                        ),
                      ),
                      const SizedBox(width: 12),
                      MamlukStar(size: 16, color: palette.goldBright),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppBrand.appTagline,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFFD8D0BE),
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 28),
                    child: Column(
                      children: [
                        Container(
                          width: 48,
                          height: 1.2,
                          color: palette.goldBright.withValues(alpha: 0.45),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'تصميم وتطوير: ${AppBrand.creatorName}',
                          style: DhikrTextStyles.heritage(
                            size: 14,
                            weight: FontWeight.w600,
                            color: palette.goldBright,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          AppBrand.copyrightNotice,
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFFB7C2BC),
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
    );
  }
}
