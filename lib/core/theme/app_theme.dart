import 'package:flutter/material.dart';

class AppTheme {
  // ألوان الهوية الأساسية (أحمر قرمزي، أسود، ذهبي ملكي)
  static const Color crimsonRed = Color(0xFFE11D48);
  static const Color deepCrimson = Color(0xFFB91C1C);
  static const Color imperialGold = Color(0xFFD4AF37);
  static const Color brightGold = Color(0xFFEAB308);
  static const Color burnishedGold = Color(0xFFB45309);
  static const Color obsidianBlack = Color(0xFF0A0A0C);

  // ألوان مناطق التوزيع (الذهبي لمنطقة الثقة/القبول، والأحمر لمنطقة الرفض)
  static const Color acceptRegionColor = imperialGold;
  static const Color rejectTailColor = crimsonRed;

  /// لون نص وحواف القبول متباين مع الخلفية في الدارك واللايت
  static Color statusAcceptColor(Brightness brightness) =>
      brightness == Brightness.dark ? brightGold : burnishedGold;

  static ThemeData get lightTheme {
    final base =
        ColorScheme.fromSeed(
          seedColor: deepCrimson,
          brightness: Brightness.light,
        ).copyWith(
          primary: deepCrimson,
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFFFFE4E6),
          onPrimaryContainer: const Color(0xFF881337),
          secondary: burnishedGold,
          onSecondary: Colors.white,
          secondaryContainer: const Color(0xFFFEF3C7),
          onSecondaryContainer: const Color(0xFF78350F),
          tertiary: imperialGold,
          surface: const Color(0xFFFAFAFB),
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: const Color(0xFFF4F4F6),
          surfaceContainer: const Color(0xFFEEEEF1),
          surfaceContainerHigh: const Color(0xFFE6E6EA),
          surfaceContainerHighest: const Color(0xFFDDDDE3),
          outline: const Color(0xFF9CA3AF),
          outlineVariant: const Color(0xFFE2D9C5), // لمسة ذهبية خفيفة للحواف
        );

    return _buildTheme(base);
  }

  static ThemeData get darkTheme {
    final base =
        ColorScheme.fromSeed(
          seedColor: crimsonRed,
          brightness: Brightness.dark,
        ).copyWith(
          primary: crimsonRed,
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFF4C0519),
          onPrimaryContainer: const Color(0xFFFFE4E6),
          secondary: imperialGold,
          onSecondary: obsidianBlack,
          secondaryContainer: const Color(0xFF3A2D0B),
          onSecondaryContainer: const Color(0xFFFEF08A),
          tertiary: brightGold,
          surface: obsidianBlack,
          surfaceContainerLowest: const Color(0xFF060608),
          surfaceContainerLow: const Color(0xFF121216),
          surfaceContainer: const Color(0xFF18181D),
          surfaceContainerHigh: const Color(0xFF202027),
          surfaceContainerHighest: const Color(0xFF2A2A33),
          outline: const Color(0xFF6B7280),
          outlineVariant: const Color(0xFF332B18), // إطار ذهبي داكن للكروت
        );

    return _buildTheme(base);
  }

  static ThemeData _buildTheme(ColorScheme base) {
    final isDark = base.brightness == Brightness.dark;
    final goldAccent = isDark ? imperialGold : burnishedGold;

    return ThemeData(
      useMaterial3: true,
      colorScheme: base,
      scaffoldBackgroundColor: base.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: base.surface,
        foregroundColor: base.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: base.onSurface,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.3,
        ),
        shape: Border(
          bottom: BorderSide(color: goldAccent.withAlpha(70), width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: base.surfaceContainerLow,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: base.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: base.surfaceContainer,
        selectedColor: base.primary,
        secondarySelectedColor: base.primary,
        labelStyle: TextStyle(color: base.onSurface, fontSize: 12.5),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12.5,
        ),
        side: BorderSide(color: goldAccent.withAlpha(90)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return base.primary;
            return base.surfaceContainer;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return Colors.white;
            return base.onSurface;
          }),
          side: WidgetStateProperty.all(
            BorderSide(color: goldAccent.withAlpha(95)),
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: base.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: goldAccent.withAlpha(140), width: 1),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: goldAccent,
          side: BorderSide(color: goldAccent.withAlpha(150)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: base.surfaceContainer,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: base.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: goldAccent, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: base.surfaceContainerLow,
        elevation: 0,
        height: 68,
        indicatorColor: base.primary,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: goldAccent, width: 1.2),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Colors.white, size: 22);
          }
          return IconThemeData(color: base.onSurfaceVariant, size: 21);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              color: goldAccent,
              fontWeight: FontWeight.bold,
              fontSize: 11.5,
            );
          }
          return TextStyle(
            color: base.onSurfaceVariant,
            fontWeight: FontWeight.w500,
            fontSize: 11,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: base.surfaceContainerLow,
        indicatorColor: base.primary,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: goldAccent, width: 1.2),
        ),
        selectedIconTheme: const IconThemeData(color: Colors.white),
        unselectedIconTheme: IconThemeData(color: base.onSurfaceVariant),
        selectedLabelTextStyle: TextStyle(
          color: goldAccent,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: base.onSurfaceVariant,
          fontSize: 11.5,
        ),
      ),
    );
  }
}
