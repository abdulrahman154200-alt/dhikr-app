import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../constants/app_brand.dart';
import '../theme/dhikr_theme.dart';

/// زخرفة نجمة مملوكية ثمانية هندسية نظيفة.
class MamlukStar extends StatelessWidget {
  const MamlukStar({
    super.key,
    this.size = 18,
    required this.color,
    this.strokeWidth = 1.4,
  });

  final double size;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _MamlukStarPainter(color: color, strokeWidth: strokeWidth),
    );
  }
}

class _MamlukStarPainter extends CustomPainter {
  _MamlukStarPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final side = size.width * 0.56;
    final rect = Rect.fromCenter(center: center, width: side, height: side);

    canvas.drawRect(rect, stroke);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(math.pi / 4);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawRect(rect, stroke);
    canvas.restore();

    canvas.drawCircle(center, size.width * 0.085, fill);
  }

  @override
  bool shouldRepaint(covariant _MamlukStarPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

/// خلفية زخرفية مملوكية خفيفة للرؤوس والبطاقات البارزة.
class MamlukPatternOverlay extends StatelessWidget {
  const MamlukPatternOverlay({
    super.key,
    required this.child,
    this.color = const Color(0x1CD4AF63),
  });

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MamlukPatternPainter(color: color),
      child: child,
    );
  }
}

class _MamlukPatternPainter extends CustomPainter {
  _MamlukPatternPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    const step = 34.0;
    for (var y = -step; y < size.height + step; y += step) {
      for (var x = -step; x < size.width + step; x += step) {
        final cx = x + step / 2;
        final cy = y + step / 2;
        final path = Path()
          ..moveTo(cx, cy - step * 0.34)
          ..lineTo(cx + step * 0.34, cy)
          ..lineTo(cx, cy + step * 0.34)
          ..lineTo(cx - step * 0.34, cy)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MamlukPatternPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// أيقونة شاشة رئيسية أو ترويسة دائرية بألوان التطبيق.
class DhikrEmblemBadge extends StatelessWidget {
  const DhikrEmblemBadge({
    super.key,
    required this.palette,
    this.size = 44,
  });

  final DhikrPalette palette;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.26),
        border: Border.all(color: palette.goldBright, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.23),
        child: ColoredBox(
          color: const Color(0xFF0C342C),
          child: Image.asset(
            AppBrand.appIconAsset,
            fit: BoxFit.cover,
            frameBuilder: (ctx, child, frame, syncLoaded) {
              if (syncLoaded || frame != null) return child;
              return Center(
                child: MamlukStar(size: size * 0.56, color: palette.goldBright, strokeWidth: 1.8),
              );
            },
            errorBuilder: (_, _, _) => Center(
              child: MamlukStar(size: size * 0.56, color: palette.goldBright, strokeWidth: 1.8),
            ),
          ),
        ),
      ),
    );
  }
}
