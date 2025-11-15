import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../features/auth/application/auth_controller.dart';

class ClientTheme {
  const ClientTheme({
    required this.id,
    required this.primary,
    required this.secondary,
    required this.brightness,
  });

  final String id;
  final Color primary;
  final Color secondary;
  final Brightness brightness;

  ThemeData toThemeData({Brightness? overrideBrightness}) {
    final brightnessToUse = overrideBrightness ?? brightness;
    final baseScheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightnessToUse,
    );

    final isDark = brightnessToUse == Brightness.dark;

    final colorScheme = baseScheme.copyWith(
      primary: primary,
      onPrimary: isDark ? Colors.white : Colors.white,
      secondary: secondary,
      surface: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      onSurface: isDark ? Colors.white : Colors.black,
    );

    final baseTextTheme = GoogleFonts.poppinsTextTheme().apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );

    return ThemeData(
      brightness: brightnessToUse,
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        titleTextStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 20,
          color: colorScheme.onPrimary,
          fontFamily: GoogleFonts.poppins().fontFamily,
        ),
      ),
      scaffoldBackgroundColor: colorScheme.surface,
      canvasColor: colorScheme.surface,
      useMaterial3: true,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: colorScheme.surface,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.secondary.withValues(alpha: 0.1),
        selectedColor: colorScheme.secondary,
        labelStyle: TextStyle(color: colorScheme.onSecondary),
      ),
      textTheme: _buildTextTheme(colorScheme, baseTextTheme),
    );
  }

  TextTheme _buildTextTheme(ColorScheme colorScheme, TextTheme base) {
    return base.copyWith(
      headlineLarge: base.headlineLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface.withValues(alpha: 0.9),
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontWeight: FontWeight.w400,
        color: colorScheme.onSurface,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontWeight: FontWeight.w400,
        color: colorScheme.onSurface.withValues(alpha: 0.85),
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontWeight: FontWeight.w400,
        color: colorScheme.onSurface.withValues(alpha: 0.7),
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontWeight: FontWeight.w500,
        color: colorScheme.onPrimary,
      ),
    );
  }

  static ClientTheme resolve(String? clientId) {
    if (clientId != null && themes.containsKey(clientId)) {
      return themes[clientId]!;
    }
    return themes['brazil-store']!;
  }

  static const Map<String, ClientTheme> themes = {
    'brazil-store': ClientTheme(
      id: 'brazil-store',
      primary: Color(0xFF0F9D58),
      secondary: Color(0xFFA5D6A7),
      brightness: Brightness.light,
    ),
    'europe-store': ClientTheme(
      id: 'europe-store',
      primary: Color(0xFF7C3AED),
      secondary: Color(0xFF5B21B6),
      brightness: Brightness.light,
    ),
  };
}

final appThemeProvider = Provider<ThemeData>((ref) {
  final currentClientId = ref.watch(currentClientIdProvider);
  final theme = ClientTheme.resolve(currentClientId);
  return theme.toThemeData();
});

final appDarkThemeProvider = Provider<ThemeData>((ref) {
  final currentClientId = ref.watch(currentClientIdProvider);
  final theme = ClientTheme.resolve(currentClientId);
  return theme.toThemeData(overrideBrightness: Brightness.dark);
});

const Map<String, String> _clientLogoAssets = {
  'brazil-store': 'client1.png',
  'europe-store': 'client2.png',
};

final clientLogoProvider = Provider<String?>((ref) {
  final clientId = ref.watch(currentClientIdProvider);
  return _clientLogoAssets[clientId];
});
