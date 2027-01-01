import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../theme/dhikr_theme.dart';

/// شارة إمضاء أنيقة وصغيرة باسم المالك بجانب اسم التطبيق (بدون علامة مائية تغطي الشاشة).
class CreatorHeaderBadge extends StatelessWidget {
  const CreatorHeaderBadge({
    super.key,
    required this.strings,
    this.textColor = const Color(0xFFF0D794),
    this.backgroundColor = const Color(0x28D4AF63),
    this.borderColor = const Color(0x66D4AF63),
  });

  final AppStrings strings;
  final Color textColor;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 0.9),
      ),
      child: Text(
        strings.creatorName,
        style: DhikrTextStyles.heritage(
          size: 11,
          weight: FontWeight.w600,
          color: textColor,
          height: 1.1,
        ),
      ),
    );
  }
}

/// توقيع توثيق وحقوق ملكية أنيق أسفل الشاشات باسم عبدالرحمن عيد.
class CreatorSignatureFooter extends StatelessWidget {
  const CreatorSignatureFooter({
    super.key,
    required this.palette,
    this.strings = const AppStrings(AppLanguage.ar),
  });

  final DhikrPalette palette;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(width: 20, height: 1, color: palette.border),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              strings.copyright,
              textAlign: TextAlign.center,
              style: DhikrTextStyles.heritage(
                size: 11.5,
                weight: FontWeight.w600,
                color: palette.inkMuted.withValues(alpha: 0.9),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(width: 20, height: 1, color: palette.border),
        ],
      ),
    );
  }
}
