import 'package:material_ui/material_ui.dart';

/// Centralized Material 3 Light and Dark theme definitions.
///
/// All UI widgets across features should read colors and typography via
/// `Theme.of(context)` instead of hardcoding values.
class AppTheme {
  AppTheme._();

  /// Primary brand blue matching the Echomeet squad poll UI.
  static const Color brandBlue = Color(0xFF0E84FF);
  static const Color _lightBorder = Color(0xFFE5E7EB);
  static const Color _lightMuted = Color(0xFF6B7280);
  static const Color _lightDisabledBg = Color(0xFFD6D8DC);

  /// Default Light Material 3 theme.
  static ThemeData get lightTheme => _buildTheme(Brightness.light);

  /// Default Dark Material 3 theme.
  static ThemeData get darkTheme => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final baseScheme = ColorScheme.fromSeed(
      seedColor: brandBlue,
      brightness: brightness,
    );

    final colorScheme = isLight
        ? baseScheme.copyWith(
            primary: brandBlue,
            onPrimary: Colors.white,
            surface: Colors.white,
            surfaceContainerLowest: Colors.white,
            surfaceContainerLow: const Color(0xFFF9FAFB),
            surfaceContainer: const Color(0xFFF3F4F6),
            surfaceContainerHigh: const Color(0xFFE5E7EB),
            onSurface: const Color(0xFF111827),
            onSurfaceVariant: _lightMuted,
            outline: const Color(0xFFD1D5DB),
            outlineVariant: _lightBorder,
          )
        : baseScheme.copyWith(
            primary: const Color(0xFF3898FF),
            onPrimary: Colors.white,
          );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        hintStyle: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 15),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: isLight
              ? _lightDisabledBg
              : colorScheme.surfaceContainerHigh,
          disabledForegroundColor: isLight
              ? const Color(0xFF8FA7BD)
              : colorScheme.onSurfaceVariant,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
      ),
    );
  }
}
