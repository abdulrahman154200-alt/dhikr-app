import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/dhikr_theme.dart';

/// خلفية زجاج سائل حية بكرات ضوئية هادئة تمنح البطاقات الزجاجية انعكاساً وعمقاً حقيقياً.
class LiquidGlassBackground extends StatefulWidget {
  const LiquidGlassBackground({
    super.key,
    required this.palette,
    required this.child,
  });

  final DhikrPalette palette;
  final Widget child;

  @override
  State<LiquidGlassBackground> createState() => _LiquidGlassBackgroundState();
}

class _LiquidGlassBackgroundState extends State<LiquidGlassBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final orbAlpha = p.isDark ? 0.24 : 0.16;

    return ColoredBox(
      color: p.bg,
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: _anim,
            builder: (_, _) {
              final t = _anim.value;
              final dx1 = math.sin(t * math.pi) * 28;
              final dy1 = math.cos(t * math.pi) * 22;
              final dx2 = -math.sin(t * math.pi) * 24;
              final dy2 = math.sin(t * math.pi) * 30;
              return IgnorePointer(
                child: Stack(
                  children: [
                    Positioned(
                      top: -70 + dy1,
                      right: -60 + dx1,
                      child: _GlowOrb(
                        size: 250,
                        color: p.emeraldSoft.withValues(alpha: orbAlpha),
                      ),
                    ),
                    Positioned(
                      top: 210 + dy2,
                      left: -90 + dx2,
                      child: _GlowOrb(
                        size: 260,
                        color: p.lapis.withValues(alpha: orbAlpha * 0.9),
                      ),
                    ),
                    Positioned(
                      bottom: 40 - dy1,
                      right: 10 + dx2,
                      child: _GlowOrb(
                        size: 220,
                        color: p.goldBright.withValues(alpha: orbAlpha * 0.85),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Positioned.fill(child: widget.child),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0.0)],
        ),
      ),
    );
  }
}

/// بطاقة زجاج سائل (Liquid Glass) بتمويه ضبابي ولمعان حواف عاكس.
class LiquidGlassCard extends StatelessWidget {
  const LiquidGlassCard({
    super.key,
    required this.palette,
    required this.child,
    this.borderRadius = 20,
    this.padding = const EdgeInsets.all(14),
    this.blurSigma = 16,
    this.tintColor,
    this.borderColor,
    this.borderWidth = 1.15,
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
            ? Colors.white.withValues(alpha: 0.10)
            : Colors.white.withValues(alpha: 0.72));
    final bottomColor = tintColor != null
        ? tintColor!.withValues(alpha: 0.72)
        : (isDark
            ? palette.surface.withValues(alpha: 0.56)
            : palette.surface.withValues(alpha: 0.46));

    final effectiveBorder = borderColor ??
        (isDark
            ? palette.goldBright.withValues(alpha: 0.34)
            : Colors.white.withValues(alpha: 0.85));

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.28)
                : palette.emerald.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [topColor, bottomColor],
              ),
              border: Border.all(color: effectiveBorder, width: borderWidth),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// حركة ضغط زجاجية ناعمة (Tactile Press Scale) للأزرار والبطاقات.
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
        duration: Duration(milliseconds: _pressed ? 90 : 180),
        curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// حركة دخول متدرجة سلسة (Fade + Slide) لعناصر القوائم والبطاقات.
class FadeSlideEntrance extends StatelessWidget {
  const FadeSlideEntrance({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.offsetY = 18,
    this.durationMs = 420,
  });

  final Widget child;
  final int delayMs;
  final double offsetY;
  final int durationMs;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: durationMs + delayMs),
      curve: Curves.easeOutCubic,
      builder: (_, value, child) {
        final start = delayMs / (durationMs + delayMs);
        final progress = value <= start ? 0.0 : ((value - start) / (1.0 - start)).clamp(0.0, 1.0);
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, offsetY * (1.0 - progress)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
