import 'package:material_ui/material_ui.dart';

import 'core/constants/app_brand.dart';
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
        return MaterialApp(
          title: '${AppBrand.appName} — ${AppBrand.creatorName}',
          debugShowCheckedModeBanner: false,
          theme: _controller.palette.toThemeData(),
          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            child: _showSplash
                ? SplashScreen(
                    key: const ValueKey('splash'),
                    onFinished: () {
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
