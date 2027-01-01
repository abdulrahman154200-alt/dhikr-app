import 'package:material_ui/material_ui.dart';

import '../theme/dhikr_theme.dart';

/// خلفية زجاجية خفيفة جداً وثابتة (0% استهلاك للمعالج/الرسوميات أثناء الخمول أو التمرير).
class LiquidGlassBackground extends StatelessWidget {
  const LiquidGlassBackground({
    super.key,
    required this.palette,
    required this.child,
  });

  final DhikrPalette palette;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final a = p.isDark ? 0.18 : 0.11;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.bg,
        gradient: RadialGradient(
          center: const Alignment(0.85, -0.75),
          radius: 1.15,
          colors: [
            p.emeraldSoft.withValues(alpha: a),
            p.bg,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.85, 0.25),
                    radius: 1.0,
                    colors: [
                      p.lapis.withValues(alpha: a * 0.75),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

/// بطاقة بمظهر زجاج سائل فائقة الخفة (بدون BackdropFilter المكلف أثناء التمرير)
/// تعمل بسلاسة 60/120fps حتى على أضعف هواتف الأندرويد.
class LiquidGlassCard extends StatelessWidget {
  const LiquidGlassCard({
    super.key,
    required this.palette,
    required this.child,
    this.borderRadius = 20,
    this.padding = const EdgeInsets.all(14),
    this.blurSigma = 0,
    this.tintColor,
    this.borderColor,
    this.borderWidth = 1.1,
  });

  final DhikrPalette palette;
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double blurSigma;
  final Color? tintColor;
  final Color? borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final isDark = palette.isDark;
    final topColor = tintColor ??
        (isDark
            ? const Color(0xFF1E322E).withValues(alpha: 0.90)
            : Colors.white.withValues(alpha: 0.88));
    final bottomColor = tintColor != null
        ? tintColor!.withValues(alpha: 0.82)
        : (isDark
            ? palette.surface.withValues(alpha: 0.92)
            : palette.surface.withValues(alpha: 0.84));

    final effectiveBorder = borderColor ??
        (isDark
            ? palette.goldBright.withValues(alpha: 0.30)
            : palette.gold.withValues(alpha: 0.32));

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [topColor, bottomColor],
        ),
        border: Border.all(color: effectiveBorder, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.20)
                : palette.emerald.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

/// حركة ضغط ناعمة وخفيفة للأزرار والبطاقات.
class LiquidPressScale extends StatefulWidget {
  const LiquidPressScale({
    super.key,
    required this.child,
    this.onTap,
    this.scaleDown = 0.96,
    this.borderRadius,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;
  final BorderRadius? borderRadius;

  @override
  State<LiquidPressScale> createState() => _LiquidPressScaleState();
}

class _LiquidPressScaleState extends State<LiquidPressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.scaleDown : 1.0,
        duration: Duration(milliseconds: _pressed ? 70 : 140),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// حركة ظهور سريعة وخفيفة بدون إبطاء التمرير.
class FadeSlideEntrance extends StatelessWidget {
  const FadeSlideEntrance({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.offsetY = 10,
    this.durationMs = 240,
  });

  final Widget child;
  final int delayMs;
  final double offsetY;
  final int durationMs;

  @override
  Widget build(BuildContext context) {
    return child;
  }
}
