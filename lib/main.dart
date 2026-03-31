import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'pages/welcome_page.dart';

void main() {
  runApp(const MyApp());
}

/// Retro arcade / RPG-inspired palette (gold + cyan on deep purple).
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static ColorScheme arcadeScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFFFD93D),
      onPrimary: Color(0xFF1A0F2E),
      primaryContainer: Color(0xFF5C4A00),
      onPrimaryContainer: Color(0xFFFFF8E1),
      secondary: Color(0xFF00E5FF),
      onSecondary: Color(0xFF003238),
      secondaryContainer: Color(0xFF004D56),
      onSecondaryContainer: Color(0xFFE0FFFF),
      tertiary: Color(0xFFFF6B9D),
      onTertiary: Color(0xFF3D0018),
      tertiaryContainer: Color(0xFF8B2255),
      onTertiaryContainer: Color(0xFFFFDDE8),
      error: Color(0xFFFF6B6B),
      onError: Color(0xFF2E0000),
      errorContainer: Color(0xFF8B2020),
      onErrorContainer: Color(0xFFFFDAD8),
      surface: Color(0xFF1B1030),
      onSurface: Color(0xFFF5EEFF),
      surfaceContainerLow: Color(0xFF251838),
      surfaceContainerHighest: Color(0xFF36244D),
      onSurfaceVariant: Color(0xFFC9B8E0),
      outline: Color(0xFF6B5A85),
      outlineVariant: Color(0xFF3D2F55),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFFE8E0F5),
      onInverseSurface: Color(0xFF1B1030),
      inversePrimary: Color(0xFF9A7A00),
      surfaceTint: Color(0xFFFFD93D),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = arcadeScheme();
    final baseDark = ThemeData(brightness: Brightness.dark).textTheme;
    final textTheme = GoogleFonts.orbitronTextTheme(baseDark).copyWith(
      bodyLarge: GoogleFonts.exo2TextTheme(baseDark).bodyLarge?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      bodyMedium: GoogleFonts.exo2TextTheme(baseDark).bodyMedium?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      bodySmall: GoogleFonts.exo2TextTheme(baseDark).bodySmall?.copyWith(
        color: colorScheme.outline,
      ),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Login OTP',
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: colorScheme.surface,
        textTheme: textTheme.apply(
          bodyColor: colorScheme.onSurface,
          displayColor: colorScheme.onSurface,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: colorScheme.onSurface,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: GoogleFonts.orbitron(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: colorScheme.primary,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.92,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          isDense: false,
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          alignLabelWithHint: false,
          labelStyle: GoogleFonts.exo2(
            color: colorScheme.secondary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          floatingLabelStyle: GoogleFonts.exo2(
            color: colorScheme.primary,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
          hintStyle: GoogleFonts.exo2(
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.65),
            fontSize: 14,
          ),
          errorStyle: GoogleFonts.exo2(
            color: colorScheme.error,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: BorderSide(
              color: colorScheme.primary.withValues(alpha: 0.65),
              width: 2,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: BorderSide(
              color: colorScheme.outline.withValues(alpha: 0.9),
              width: 2,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: BorderSide(
              color: colorScheme.secondary,
              width: 2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: BorderSide(
              color: colorScheme.error,
              width: 2,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: BorderSide(
              color: colorScheme.error,
              width: 2,
            ),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
              side: BorderSide(
                color: colorScheme.onPrimary.withValues(alpha: 0.35),
                width: 2,
              ),
            ),
          ),
        ),
      ),
      home: const WelcomePage(),
    );
  }
}
