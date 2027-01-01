import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../constants/app_brand.dart';
import '../theme/dhikr_theme.dart';

/// علامة مائية مائلة وخفيفة باسم «عبدالرحمن عيد» لحماية التطبيق بصرياً
/// مرسومة بـ CustomPainter لتجنب أي overflow وبأداء فائق على كل الشاشات.
class CreatorWatermarkOverlay extends StatelessWidget {
  const CreatorWatermarkOverlay({
    super.key,
    required this.palette,
    this.opacityScale = 1.0,
  });

  final DhikrPalette palette;
  final double opacityScale;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacityScale.clamp(0.0, 1.0),
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _WatermarkPainter(
              text: AppBrand.watermarkText,
              color: palette.watermarkColor,
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _WatermarkPainter extends CustomPainter {
  _WatermarkPainter({
    required this.text,
    required this.color,
  });

  final String text;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DhikrTextStyles.heritage(
          size: 13.5,
          weight: FontWeight.w600,
          color: color,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();

    final diagonal = math.sqrt(size.width * size.width + size.height * size.height);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-math.pi / 9);

    const stepY = 128.0;
    final stepX = painter.width + 78.0;

    var rowIndex = 0;
    for (double y = -diagonal / 2 - stepY; y <= diagonal / 2 + stepY; y += stepY) {
      final offsetX = rowIndex.isOdd ? stepX * 0.5 : 0.0;
      for (double x = -diagonal / 2 - stepX; x <= diagonal / 2 + stepX; x += stepX) {
        painter.paint(canvas, Offset(x + offsetX, y));
      }
      rowIndex++;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WatermarkPainter oldDelegate) =>
      oldDelegate.text != text || oldDelegate.color != color;
}

/// توقيع توثيق أنيق أسفل الشاشات باسم المالك.
class CreatorSignatureFooter extends StatelessWidget {
  const CreatorSignatureFooter({
    super.key,
    required this.palette,
  });

  final DhikrPalette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(width: 24, height: 1, color: palette.border),
          const SizedBox(width: 8),
          Text(
            'تصميم وتطوير: ${AppBrand.creatorName}',
            style: DhikrTextStyles.heritage(
              size: 12,
              weight: FontWeight.w600,
              color: palette.inkMuted.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(width: 8),
          Container(width: 24, height: 1, color: palette.border),
        ],
      ),
    );
  }
}
