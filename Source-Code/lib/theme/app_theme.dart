import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  // Core Black, Blue & White palette
  static const Color obsidian = Color(0xFF0A0E17);
  static const Color charcoal = Color(0xFF121826);
  static const Color slateBorderDark = Color(0xFF232F46);
  static const Color royalBlue = Color(0xFF2563EB);
  static const Color electricBlue = Color(0xFF3B82F6);
  static const Color deepBlue = Color(0xFF1D4ED8);
  static const Color iceBlue = Color(0xFFEFF6FF);
  static const Color midnightBlue = Color(0xFF172554);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color coolWhite = Color(0xFFF5F8FC);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color mutedSlate = Color(0xFF475569);

  // Semantic accents harmonized with the black/blue/white UI
  static const Color success = Color(0xFF0284C7);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);
  static const Color info = royalBlue;

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: royalBlue,
      brightness: Brightness.light,
      primary: royalBlue,
      onPrimary: pureWhite,
      primaryContainer: iceBlue,
      onPrimaryContainer: deepBlue,
      secondary: obsidian,
      onSecondary: pureWhite,
      secondaryContainer: const Color(0xFFE8EEF7),
      onSecondaryContainer: obsidian,
      surface: pureWhite,
      onSurface: obsidian,
      onSurfaceVariant: mutedSlate,
      outline: const Color(0xFFCBD5E1),
      outlineVariant: lightBorder,
      surfaceContainerHighest: const Color(0xFFEBF1F8),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: coolWhite,
      appBarTheme: AppBarTheme(
        backgroundColor: coolWhite,
        foregroundColor: obsidian,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          color: obsidian,
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        ),
        iconTheme: const IconThemeData(color: obsidian),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        color: pureWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(22)),
          side: BorderSide(color: lightBorder, width: 1.1),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: royalBlue,
          foregroundColor: pureWhite,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: obsidian,
          side: const BorderSide(color: lightBorder, width: 1.3),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: pureWhite,
        hintStyle: const TextStyle(color: Color(0xFF64748B)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: lightBorder, width: 1.1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: royalBlue, width: 1.9),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: pureWhite,
        selectedColor: obsidian,
        secondarySelectedColor: obsidian,
        checkmarkColor: pureWhite,
        labelStyle: const TextStyle(
          color: obsidian,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        secondaryLabelStyle: const TextStyle(
          color: pureWhite,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: const BorderSide(color: lightBorder),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: royalBlue,
        unselectedLabelColor: mutedSlate,
        indicatorColor: royalBlue,
        dividerColor: lightBorder,
        labelStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: royalBlue,
        linearTrackColor: Color(0xFFDBEAFE),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return royalBlue;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(pureWhite),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: const BorderSide(color: Color(0xFF94A3B8), width: 1.6),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return obsidian;
            }
            return pureWhite;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return pureWhite;
            }
            return obsidian;
          }),
          side: WidgetStateProperty.all(const BorderSide(color: lightBorder)),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: pureWhite,
        indicatorColor: iceBlue,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? royalBlue : const Color(0xFF64748B),
            size: 24,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? royalBlue : const Color(0xFF64748B),
          );
        }),
      ),
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: electricBlue,
      brightness: Brightness.dark,
      primary: electricBlue,
      onPrimary: pureWhite,
      primaryContainer: midnightBlue,
      onPrimaryContainer: const Color(0xFFBFDBFE),
      secondary: pureWhite,
      onSecondary: obsidian,
      secondaryContainer: const Color(0xFF1E293B),
      onSecondaryContainer: pureWhite,
      surface: charcoal,
      onSurface: pureWhite,
      onSurfaceVariant: const Color(0xFF94A3B8),
      outline: const Color(0xFF334155),
      outlineVariant: slateBorderDark,
      surfaceContainerHighest: const Color(0xFF1B2436),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: obsidian,
      appBarTheme: const AppBarTheme(
        backgroundColor: obsidian,
        foregroundColor: pureWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: pureWhite,
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: pureWhite),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        color: charcoal,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(22)),
          side: BorderSide(color: slateBorderDark, width: 1.1),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: electricBlue,
          foregroundColor: pureWhite,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: pureWhite,
          side: const BorderSide(color: slateBorderDark, width: 1.3),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: charcoal,
        hintStyle: const TextStyle(color: Color(0xFF64748B)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: slateBorderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: slateBorderDark, width: 1.1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: electricBlue, width: 1.9),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: charcoal,
        selectedColor: electricBlue,
        secondarySelectedColor: electricBlue,
        checkmarkColor: pureWhite,
        labelStyle: const TextStyle(
          color: pureWhite,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        secondaryLabelStyle: const TextStyle(
          color: pureWhite,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: const BorderSide(color: slateBorderDark),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: electricBlue,
        unselectedLabelColor: Color(0xFF94A3B8),
        indicatorColor: electricBlue,
        dividerColor: slateBorderDark,
        labelStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: electricBlue,
        linearTrackColor: Color(0xFF1E293B),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return electricBlue;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(pureWhite),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: const BorderSide(color: Color(0xFF475569), width: 1.6),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return electricBlue;
            }
            return charcoal;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return pureWhite;
            }
            return const Color(0xFFCBD5E1);
          }),
          side: WidgetStateProperty.all(const BorderSide(color: slateBorderDark)),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: charcoal,
        indicatorColor: midnightBlue,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? electricBlue : const Color(0xFF94A3B8),
            size: 24,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? pureWhite : const Color(0xFF94A3B8),
          );
        }),
      ),
    );
  }
}
