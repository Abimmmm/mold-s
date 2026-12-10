import 'package:flutter/material.dart';

/// Warm field-sheet palette.
/// Pine = action, clay = finding. Nothing else carries meaning.
class C {
  static const bg = Color(0xFFF2EEE4);
  static const card = Color(0xFFFBF8F0);
  static const ink = Color(0xFF1F2721);
  static const muted = Color(0xFF6F7168);
  static const line = Color(0xFFD4CCBC);
  static const lineSoft = Color(0xFFE7E0D2);
  static const pine = Color(0xFF2C5545);
  static const pineDark = Color(0xFF1F3D32);
  static const onPine = Color(0xFFF7F3E9);
  static const clay = Color(0xFFB4472F);
  static const claySoft = Color(0xFFF3E4DE);
  static const sand = Color(0xFFE6DDCD);
  static const dark = Color(0xFF18211C);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(
      seedColor: C.pine,
      brightness: Brightness.light,
    ).copyWith(primary: C.pine, surface: C.bg, onSurface: C.ink),
  );
  return base.copyWith(
    scaffoldBackgroundColor: C.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: C.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    dividerColor: C.line,
    splashColor: C.pine.withValues(alpha: 0.06),
    highlightColor: C.pine.withValues(alpha: 0.04),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: C.ink,
      contentTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        color: C.onPine,
      ),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

TextStyle sans(
  double size, {
  FontWeight w = FontWeight.w400,
  Color color = C.ink,
  double? height,
  double ls = 0,
}) {
  return TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: w,
    color: color,
    height: height,
    letterSpacing: ls,
    fontVariations: [FontVariation('wght', w.value.toDouble())],
  );
}

TextStyle mono(
  double size, {
  FontWeight w = FontWeight.w400,
  Color color = C.muted,
  double ls = 0.3,
  double? height,
}) {
  return TextStyle(
    fontFamily: 'PlexMono',
    fontSize: size,
    fontWeight: w,
    color: color,
    letterSpacing: ls,
    height: height,
  );
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1].toUpperCase()} ${d.year}';

String formatDateShort(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} · '
    '${d.hour.toString().padLeft(2, '0')}.${d.minute.toString().padLeft(2, '0')}';

String pct(double value, [int digits = 1]) =>
    (value * 100).toStringAsFixed(digits).replaceAll('.', ',');
