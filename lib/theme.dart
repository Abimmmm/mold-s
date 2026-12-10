import 'package:flutter/material.dart';

/// Monochrome editorial palette. One accent only: the photographs.
class C {
  static const bg = Color(0xFFF4F1E9);
  static const ink = Color(0xFF0E0E0D);
  static const muted = Color(0xFF77746B);
  static const line = Color(0xFFDCD6C8);
  static const card = Color(0xFFFFFFFF);
  static const soft = Color(0xFFEAE6DC);
  static const dark = Color(0xFF0B0B0A);
  static const onDark = Color(0xFFF4F1E9);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(
      seedColor: C.ink,
      brightness: Brightness.light,
    ).copyWith(primary: C.ink, surface: C.bg, onSurface: C.ink),
  );
  return base.copyWith(
    scaffoldBackgroundColor: C.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: C.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    dividerColor: C.line,
    splashColor: Colors.black.withValues(alpha: 0.04),
    highlightColor: Colors.black.withValues(alpha: 0.03),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: C.ink,
      contentTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        color: C.onDark,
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

TextStyle serif(
  double size, {
  Color color = C.ink,
  double height = 1.0,
}) {
  return TextStyle(
    fontFamily: 'InstrumentSerif',
    fontStyle: FontStyle.italic,
    fontSize: size,
    color: color,
    height: height,
    letterSpacing: -0.2,
  );
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1].toUpperCase()} ${d.year}';

String formatDateShort(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]}, '
    '${d.hour.toString().padLeft(2, '0')}.${d.minute.toString().padLeft(2, '0')}';

String pct(double value, [int digits = 1]) =>
    (value * 100).toStringAsFixed(digits).replaceAll('.', ',');
