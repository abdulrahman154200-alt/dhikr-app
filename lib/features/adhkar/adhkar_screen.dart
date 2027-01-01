import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/dhikr_theme.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/widgets/creator_watermark.dart';
import '../../core/widgets/mamluk_ornaments.dart';
import '../../data/dhikr_catalog.dart';
import '../../state/dhikr_controller.dart';

/// شاشة الأذكار اليومية والسبحة الإلكترونية بتصميم هندسي مملوكي.
class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key, required this.controller});

  final DhikrController controller;

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  double _tapScale = 1.0;

  void _handleTasbeehTap() {
    widget.controller.tapTasbeeh();
    setState(() => _tapScale = 0.94);
    Future.delayed(const Duration(milliseconds: 110), () {
      if (mounted) setState(() => _tapScale = 1.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = c.palette;
    final s = c.strings;
    final ar = s.isAr;
    final target = c.tasbeehTarget;
    final progress = target > 0 ? (c.tasbeehCount / target).clamp(0.0, 1.0) : ((c.tasbeehCount % 100) / 100.0);

    final activeCategory = DhikrCatalog.adhkarCategories.firstWhere(
      (cat) => cat.id == c.activeDhikrCategoryId,
      orElse: () => DhikrCatalog.adhkarCategories.first,
    );

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      s.adhkarTitle,
                      style: DhikrTextStyles.heritage(size: 23, color: p.ink),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: p.goldSoft,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: p.border),
                      ),
                      child: Text(
                        '${s.todayTotal}: ${ArabicFormat.digits(c.tasbeehTotalToday, arabic: ar)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: p.gold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: p.bgAlt,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    children: [
                      _ToggleTab(
                        label: s.electronicTasbeeh,
                        active: c.adhkarSubTab == 0,
                        palette: p,
                        onTap: () => c.setAdhkarSubTab(0),
                      ),
                      _ToggleTab(
                        label: s.dailyAdhkar,
                        active: c.adhkarSubTab == 1,
                        palette: p,
                        onTap: () => c.setAdhkarSubTab(1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: c.adhkarSubTab == 0
                ? ListView(
                    padding: const EdgeInsets.fromLTRB(14, 2, 14, 148),
                    children: [
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: DhikrCatalog.tasbeehPhrases.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 7),
                          itemBuilder: (_, i) {
                            final active = c.selectedPhraseIndex == i;
                            return InkWell(
                              onTap: () => c.selectTasbeehPhrase(i),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: active ? p.goldSoft : p.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: active ? p.gold : p.border),
                                ),
                                child: Text(
                                  DhikrCatalog.tasbeehPhrases[i],
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                                    color: active ? p.gold : p.inkMuted,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 14),

                      // بطاقة السبحة التفاعلية
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: p.border),
                        ),
                        child: Column(
                          children: [
                            Text(
                              DhikrCatalog.tasbeehPhrases[c.selectedPhraseIndex],
                              style: DhikrTextStyles.heritage(size: 21, color: p.emeraldText),
                            ),
                            const SizedBox(height: 14),
                            GestureDetector(
                              onTap: _handleTasbeehTap,
                              child: AnimatedScale(
                                scale: _tapScale,
                                duration: const Duration(milliseconds: 110),
                                child: SizedBox(
                                  width: 224,
                                  height: 224,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      CustomPaint(
                                        size: const Size.square(224),
                                        painter: _TasbeehRingPainter(
                                          progress: progress,
                                          trackColor: p.bgAlt,
                                          beadColor: p.border,
                                          progressColor: p.gold,
                                        ),
                                      ),
                                      Container(
                                        width: 162,
                                        height: 162,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: LinearGradient(
                                            begin: Alignment.topRight,
                                            end: Alignment.bottomLeft,
                                            colors: [p.emerald, p.emeraldSoft],
                                          ),
                                          border: Border.all(color: p.gold, width: 2.2),
                                        ),
                                        child: ClipOval(
                                          child: MamlukPatternOverlay(
                                            color: const Color(0x1BD4AF63),
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  ArabicFormat.digits(c.tasbeehCount, arabic: ar),
                                                  style: TextStyle(
                                                    fontSize: 44,
                                                    fontWeight: FontWeight.w700,
                                                    height: 1.05,
                                                    color: p.goldBright,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  target > 0
                                                      ? '${s.ofLabel} ${ArabicFormat.digits(target, arabic: ar)}'
                                                      : s.openCountLabel,
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    color: p.emeraldInk.withValues(alpha: 0.88),
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  s.tapToCount,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: p.emeraldInk.withValues(alpha: 0.72),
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
                            if (c.roundJustCompleted) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                                decoration: BoxDecoration(
                                  color: p.goldSoft,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  s.roundDone,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: p.gold,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.only(top: 12),
                              decoration: BoxDecoration(
                                border: Border(top: BorderSide(color: p.border)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [33, 100, 0].map((t) {
                                      final active = c.tasbeehTarget == t;
                                      return Padding(
                                        padding: const EdgeInsets.only(left: 4),
                                        child: InkWell(
                                          onTap: () => c.setTasbeehTarget(t),
                                          borderRadius: BorderRadius.circular(8),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 9,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: active ? p.goldSoft : Colors.transparent,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              t == 0
                                                  ? s.openCount
                                                  : ArabicFormat.digits(t, arabic: ar),
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                                                color: active ? p.gold : p.inkMuted,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                  Text(
                                    '${s.roundLabel} ${ArabicFormat.digits(c.tasbeehRound, arabic: ar)}',
                                    style: TextStyle(fontSize: 12, color: p.inkMuted),
                                  ),
                                  InkWell(
                                    onTap: c.resetTasbeeh,
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: p.bgAlt,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        s.resetBtn,
                                        style: TextStyle(fontSize: 12, color: p.inkMuted),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      CreatorSignatureFooter(palette: p, strings: s),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(14, 2, 14, 148),
                    children: [
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: DhikrCatalog.adhkarCategories.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 7),
                          itemBuilder: (_, i) {
                            final cat = DhikrCatalog.adhkarCategories[i];
                            final active = cat.id == activeCategory.id;
                            return InkWell(
                              onTap: () => c.openDhikrCategory(cat.id),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 13),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: active ? p.goldSoft : p.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: active ? p.gold : p.border),
                                ),
                                child: Text(
                                  cat.title,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                                    color: active ? p.gold : p.inkMuted,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            activeCategory.subtitle,
                            style: TextStyle(fontSize: 12, color: p.inkMuted),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () => c.resetDhikrCategory(activeCategory),
                            child: Text(
                              'إعادة العد',
                              style: TextStyle(fontSize: 12, color: p.gold),
                            ),
                          ),
                        ],
                      ),
                      ...List.generate(activeCategory.items.length, (i) {
                        final item = activeCategory.items[i];
                        final remaining = c.remainingForDhikr(activeCategory.id, i, item.targetCount);
                        final done = remaining == 0;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: done ? p.emerald : p.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                item.text,
                                style: DhikrTextStyles.heritage(
                                  size: 16,
                                  weight: FontWeight.w600,
                                  color: done ? p.inkMuted : p.ink,
                                  height: 1.85,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.only(top: 8),
                                decoration: BoxDecoration(
                                  border: Border(top: BorderSide(color: p.border)),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      'رواه ${item.reference}',
                                      style: TextStyle(fontSize: 11.5, color: p.inkMuted),
                                    ),
                                    const Spacer(),
                                    InkWell(
                                      onTap: done
                                          ? null
                                          : () => c.tapDhikrItem(
                                                activeCategory.id,
                                                i,
                                                item.targetCount,
                                              ),
                                      borderRadius: BorderRadius.circular(20),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: done ? p.emerald : p.goldSoft,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          done
                                              ? '✓ تم'
                                              : 'المتبقي ${ArabicFormat.digits(remaining)}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: done ? p.emeraldInk : p.gold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      CreatorSignatureFooter(palette: p),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _ToggleTab extends StatelessWidget {
  const _ToggleTab({
    required this.label,
    required this.active,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool active;
  final DhikrPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? palette.emerald : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? palette.emeraldInk : palette.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _TasbeehRingPainter extends CustomPainter {
  _TasbeehRingPainter({
    required this.progress,
    required this.trackColor,
    required this.beadColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color beadColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;

    canvas.drawCircle(center, radius, trackPaint);

    // خرز سبحة زخرفي موزع بانتظام
    final beadPaint = Paint()..color = beadColor;
    const beadCount = 33;
    for (var i = 0; i < beadCount; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / beadCount);
      final dx = center.dx + math.cos(angle) * radius;
      final dy = center.dy + math.sin(angle) * radius;
      canvas.drawCircle(Offset(dx, dy), 2.1, beadPaint);
    }

    final progPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TasbeehRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.progressColor != progressColor;
}
