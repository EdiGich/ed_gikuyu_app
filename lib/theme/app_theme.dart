import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFFFAF6F0);
  static const surface = Color(0xFFF2EAE0);
  static const terracotta = Color(0xFFC05638);
  static const green = Color(0xFF2D5A43);
  static const greenTint = Color(0xFFE3EBDD);
  static const roseTint = Color(0xFFF8E6DF);
  static const ink = Color(0xFF2A1F19);
  static const muted = Color(0xFF7A6B60);
  static const line = Color(0xFFE6DCCF);
  static const gold = Color(0xFFE2A21F);
}

/// Font fallbacks for IPA and special characters
const _ipaFallbacks = [
  'Noto Sans',
  'Noto Sans Symbols 2',
  'Charis SIL',
];

class AppTheme {
  static ThemeData light() {
    // height 1.35 so the tildes on ĩ / ũ never clip.
    final base = ThemeData.light().textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    );
    final text = base.copyWith(
      headlineMedium: base.headlineMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.35, fontFamilyFallback: _ipaFallbacks),
      headlineSmall: base.headlineSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.35, fontFamilyFallback: _ipaFallbacks),
      titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w700, height: 1.35, fontFamilyFallback: _ipaFallbacks),
      titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600, height: 1.35, fontFamilyFallback: _ipaFallbacks),
      bodyMedium: base.bodyMedium?.copyWith(height: 1.4, fontFamilyFallback: _ipaFallbacks),
      bodyLarge: base.bodyLarge?.copyWith(height: 1.4, fontFamilyFallback: _ipaFallbacks),
      labelLarge: base.labelLarge?.copyWith(fontFamilyFallback: _ipaFallbacks),
    );
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.terracotta,
        primary: AppColors.terracotta,
        secondary: AppColors.green,
        surface: AppColors.bg,
      ),
      textTheme: text,
      dividerColor: AppColors.line,
    );
  }
}
