import 'package:material_ui/material_ui.dart';

import 'features/shell/main_shell.dart';
import 'features/splash/splash_screen.dart';
import 'state/dhikr_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DhikrApp());
}

/// التطبيق الرئيسي «ذِكر» — تصميم وتطوير: عبدالرحمن عيد.
class DhikrApp extends StatefulWidget {
  const DhikrApp({
    super.key,
    this.skipSplash = false,
    this.enablePlatformPlugins = true,
  });

  final bool skipSplash;
  final bool enablePlatformPlugins;

  @override
  State<DhikrApp> createState() => _DhikrAppState();
}

class _DhikrAppState extends State<DhikrApp> {
  late final DhikrController _controller;
  late bool _showSplash;

  @override
  void initState() {
    super.initState();
    _controller = DhikrController(enablePlatformPlugins: widget.enablePlatformPlugins);
    _showSplash = !widget.skipSplash;
    _controller.bootstrap();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final s = _controller.strings;
        return MaterialApp(
          title: '${s.appName} — ${s.creatorName}',
          debugShowCheckedModeBanner: false,
          theme: _controller.palette.toThemeData(),
          builder: (context, child) {
            return Directionality(
              textDirection: _controller.isAr ? TextDirection.rtl : TextDirection.ltr,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 520),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 1.03, end: 1.0).animate(animation),
                child: child,
              ),
            ),
            child: _showSplash
                ? SplashScreen(
                    key: const ValueKey('splash'),
                    strings: s,
                    openingAyahFinished: _controller.openingAyahFinished,
                    waitForAyah: _controller.openingAyahEnabled,
                    onFinished: () {
                      _controller.skipOpeningAyah();
                      if (mounted) setState(() => _showSplash = false);
                    },
                  )
                : MainShell(
                    key: const ValueKey('shell'),
                    controller: _controller,
                  ),
          ),
        );
      },
    );
  }
}
