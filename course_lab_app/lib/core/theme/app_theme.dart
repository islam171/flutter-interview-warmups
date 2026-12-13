import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static const Color _konohaOrange = Color(0xFFF46A1F);
  static const Color _kuramaEmber = Color(0xFFFF8338);
  static const Color _shinobiNavy = Color(0xFF1E2738);
  static const Color _chakraBlue = Color(0xFF1D8FE1);
  static const Color _rasenganCyan = Color(0xFF4DB8FF);
  static const Color _scrollParchment = Color(0xFFFBF7F0);
  static const Color _scrollCard = Color(0xFFFFFCF7);
  static const Color _anbuNight = Color(0xFF11141C);
  static const Color _anbuSurface = Color(0xFF1A202C);
  static const Color _crimsonSeal = Color(0xFFD93829);

  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: _konohaOrange,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFFFDCC7),
      onPrimaryContainer: Color(0xFF3A1300),
      secondary: _shinobiNavy,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFD8E2F3),
      onSecondaryContainer: Color(0xFF111827),
      tertiary: _chakraBlue,
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFD2ECFF),
      onTertiaryContainer: Color(0xFF001E36),
      error: _crimsonSeal,
      onError: Colors.white,
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF410002),
      surface: _scrollParchment,
      onSurface: Color(0xFF1E1B16),
      surfaceContainerHighest: Color(0xFFEDE4D5),
      onSurfaceVariant: Color(0xFF51453A),
      outline: Color(0xFF847466),
      outlineVariant: Color(0xFFD6C4B4),
    );

    return _buildTheme(scheme, cardBackground: _scrollCard);
  }

  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: _kuramaEmber,
      onPrimary: Color(0xFF381200),
      primaryContainer: Color(0xFF7A2D00),
      onPrimaryContainer: Color(0xFFFFDCC7),
      secondary: Color(0xFFE5B94C), // Sage Mode gold
      onSecondary: Color(0xFF2B2000),
      secondaryContainer: Color(0xFF473700),
      onSecondaryContainer: Color(0xFFFFE08D),
      tertiary: _rasenganCyan,
      onTertiary: Color(0xFF003252),
      tertiaryContainer: Color(0xFF004974),
      onTertiaryContainer: Color(0xFFD2ECFF),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: _anbuNight,
      onSurface: Color(0xFFECE6DF),
      surfaceContainerHighest: Color(0xFF262E3D),
      onSurfaceVariant: Color(0xFFD3C4B4),
      outline: Color(0xFF9B8E80),
      outlineVariant: Color(0xFF4F4539),
    );

    return _buildTheme(scheme, cardBackground: _anbuSurface);
  }

  static ThemeData _buildTheme(
      ColorScheme scheme, {
        required Color cardBackground,
      }) {
    final isDark = scheme.brightness == Brightness.dark;
    final borderRadius = BorderRadius.circular(14);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? _anbuSurface : _shinobiNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.65),
            width: 1.2,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.primaryContainer,
        labelStyle: TextStyle(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary, width: 1.4),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardBackground,
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardBackground,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
