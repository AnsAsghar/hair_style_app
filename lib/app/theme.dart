import 'package:flutter/material.dart';

class DarkTokens extends ThemeExtension<DarkTokens> {
  const DarkTokens({
    required this.bgBase,
    required this.surface,
    required this.surfaceElevated,
    required this.textHigh,
    required this.textMed,
    required this.textLow,
    required this.primary,
    required this.primaryHover,
    required this.stroke,
    required this.focus,
    required this.warning,
    required this.error,
  });

  final Color bgBase;
  final Color surface;
  final Color surfaceElevated;
  final Color textHigh;
  final Color textMed;
  final Color textLow;
  final Color primary;
  final Color primaryHover;
  final Color stroke;
  final Color focus;
  final Color warning;
  final Color error;

  @override
  ThemeExtension<DarkTokens> copyWith({
    Color? bgBase,
    Color? surface,
    Color? surfaceElevated,
    Color? textHigh,
    Color? textMed,
    Color? textLow,
    Color? primary,
    Color? primaryHover,
    Color? stroke,
    Color? focus,
    Color? warning,
    Color? error,
  }) {
    return DarkTokens(
      bgBase: bgBase ?? this.bgBase,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      textHigh: textHigh ?? this.textHigh,
      textMed: textMed ?? this.textMed,
      textLow: textLow ?? this.textLow,
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      stroke: stroke ?? this.stroke,
      focus: focus ?? this.focus,
      warning: warning ?? this.warning,
      error: error ?? this.error,
    );
  }

  @override
  ThemeExtension<DarkTokens> lerp(ThemeExtension<DarkTokens>? other, double t) {
    if (other is! DarkTokens) return this;
    return DarkTokens(
      bgBase: Color.lerp(bgBase, other.bgBase, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      textHigh: Color.lerp(textHigh, other.textHigh, t)!,
      textMed: Color.lerp(textMed, other.textMed, t)!,
      textLow: Color.lerp(textLow, other.textLow, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      stroke: Color.lerp(stroke, other.stroke, t)!,
      focus: Color.lerp(focus, other.focus, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
    );
  }
}

ThemeData buildDarkTheme() {
  const tokens = DarkTokens(
    bgBase: Color(0xFF0B0F13),
    surface: Color(0xFF11161B),
    surfaceElevated: Color(0xFF161C22),
    textHigh: Color(0xFFF5F7FA),
    textMed: Color(0xFFB7C1CC),
    textLow: Color(0xFF7B8894),
    primary: Color(0xFF2ECC71),
    primaryHover: Color(0xFF29B866),
    stroke: Color(0xFF27303A),
    focus: Color(0xFF3A8CF5),
    warning: Color(0xFFFFC857),
    error: Color(0xFFFF5A5F),
  );

  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      primary: tokens.primary,
      surface: tokens.surface,
      secondary: tokens.primary,
      error: tokens.error,
      onPrimary: tokens.bgBase,
      onSurface: tokens.textHigh,
    ),
    scaffoldBackgroundColor: tokens.bgBase,
    textTheme: base.textTheme.apply(
      bodyColor: tokens.textHigh,
      displayColor: tokens.textHigh,
    ),
    extensions: const <ThemeExtension<dynamic>>[tokens],
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: tokens.surfaceElevated,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: tokens.stroke),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: tokens.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    cardTheme: CardThemeData(
      color: tokens.surfaceElevated,
      margin: const EdgeInsets.all(0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    dividerColor: tokens.stroke,
  );
}
