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
  static const neonGreen = Color(0xFF00FF7F);

  /// Map the legacy light palette to readable dark surfaces. Accent fills stay
  /// dark enough for white text; foreground accents use [foreground].
  static Color adapt(BuildContext context, Color color) {
    if (Theme.of(context).brightness != Brightness.dark) return color;
    return switch (color) {
      AppColors.bg => const Color(0xFF171D19),
      AppColors.surface => const Color(0xFF252D27),
      AppColors.greenTint => const Color(0xFF283D30),
      AppColors.roseTint => const Color(0xFF432D28),
      AppColors.ink => const Color(0xFFF1E9DF),
      AppColors.muted => const Color(0xFFBFB4A7),
      AppColors.line => const Color(0xFF526057),
      AppColors.neonGreen => const Color(0xFF00CC6A),
      _ => color,
    };
  }
  static Color foreground(BuildContext context, Color color) {
    if (Theme.of(context).brightness == Brightness.dark) {
      if (color == green) return const Color(0xFFA3D5AD);
      if (color == terracotta) return const Color(0xFFFFAA91);
    }
    return adapt(context, color);
  }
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

  static ThemeData dark() {
    // height 1.35 so the tildes on ĩ / ũ never clip.
    final base = ThemeData.dark().textTheme.apply(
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
      scaffoldBackgroundColor: const Color(0xFF171D19),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.terracotta,
        brightness: Brightness.dark,
        primary: const Color(0xFFFFAA91),
        secondary: const Color(0xFFA3D5AD),
        surface: const Color(0xFF171D19),
      ),
      textTheme: text,
      dividerColor: const Color(0xFF526057),
    );
  }
}