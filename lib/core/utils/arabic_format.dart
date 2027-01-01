/// أدوات تحويل الأرقام وتنسيق الوقت بالعربية والإنجليزية.
abstract final class ArabicFormat {
  static const List<String> _digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  static String digits(Object input, {bool arabic = true}) {
    final s = input.toString();
    if (!arabic) return s;
    final buffer = StringBuffer();
    for (final code in s.codeUnits) {
      if (code >= 48 && code <= 57) {
        buffer.write(_digits[code - 48]);
      } else {
        buffer.writeCharCode(code);
      }
    }
    return buffer.toString();
  }

  static String countdown(Duration d, {bool arabic = true}) {
    final safe = d.isNegative ? Duration.zero : d;
    final h = safe.inHours.toString().padLeft(2, '0');
    final m = (safe.inMinutes % 60).toString().padLeft(2, '0');
    final s = (safe.inSeconds % 60).toString().padLeft(2, '0');
    return digits('$h:$m:$s', arabic: arabic);
  }

  static String time12h(DateTime dt, {bool arabic = true}) {
    final isPm = dt.hour >= 12;
    var hour = dt.hour % 12;
    if (hour == 0) hour = 12;
    final hStr = hour.toString().padLeft(2, '0');
    final mStr = dt.minute.toString().padLeft(2, '0');
    final period = arabic ? (isPm ? 'م' : 'ص') : (isPm ? 'PM' : 'AM');
    return '${digits('$hStr:$mStr', arabic: arabic)} $period';
  }
}
