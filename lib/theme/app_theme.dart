import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Warna merek diambil dari logo Campus Event: biru dan oranye.
class AppColors {
  AppColors._();

  static const Color blue = Color(0xFF0B5DAA);
  static const Color blueDeep = Color(0xFF06315F);
  static const Color orange = Color(0xFFF59A1F);

  // Mode terang
  static const Color lightBg = Color(0xFFF3F6FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightField = Color(0xFFF3F6FB);
  static const Color lightText = Color(0xFF0F1B2D);
  static const Color lightTextMuted = Color(0xFF5B6B82);
  static const Color lightOutline = Color(0xFFB9C6D9);
  static const Color lightOutlineSoft = Color(0xFFE0E7F1);
  static const Color successLight = Color(0xFF0F7345);
  static const Color successSoftLight = Color(0xFFDDF4E8);

  // Mode gelap
  static const Color darkBg = Color(0xFF0A1220);
  static const Color darkSurface = Color(0xFF121C2E);
  static const Color darkField = Color(0xFF0E1829);
  static const Color darkText = Color(0xFFE6EDF8);
  static const Color darkTextMuted = Color(0xFF9DABC2);
  static const Color darkOutline = Color(0xFF3A4B68);
  static const Color darkOutlineSoft = Color(0xFF25344D);
  static const Color successDark = Color(0xFF4ADE9A);
  static const Color successSoftDark = Color(0xFF123D2C);
}

class AppTheme {
  AppTheme._();

  static const String fontFamily = 'Poppins';

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final bg = dark ? AppColors.darkBg : AppColors.lightBg;

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: brightness,
    ).copyWith(
      primary: dark ? const Color(0xFF5DA9F2) : AppColors.blue,
      onPrimary: dark ? const Color(0xFF06284D) : Colors.white,
      primaryContainer:
          dark ? const Color(0xFF12365F) : const Color(0xFFDCEBFA),
      onPrimaryContainer:
          dark ? const Color(0xFFCFE4FB) : const Color(0xFF0A3A6B),
      secondary: dark ? const Color(0xFFFFB347) : AppColors.orange,
      onSecondary: const Color(0xFF2B1A00),
      secondaryContainer:
          dark ? const Color(0xFF4A3109) : const Color(0xFFFFE9C7),
      onSecondaryContainer:
          dark ? const Color(0xFFFFE3B8) : const Color(0xFF5A3600),
      error: dark ? const Color(0xFFFF8A80) : const Color(0xFFC9382F),
      onError: dark ? const Color(0xFF3B0A06) : Colors.white,
      surface: dark ? AppColors.darkSurface : AppColors.lightSurface,
      onSurface: dark ? AppColors.darkText : AppColors.lightText,
      onSurfaceVariant:
          dark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
      outline: dark ? AppColors.darkOutline : AppColors.lightOutline,
      outlineVariant:
          dark ? AppColors.darkOutlineSoft : AppColors.lightOutlineSoft,
      surfaceTint: Colors.transparent,
      surfaceContainerLowest:
          dark ? const Color(0xFF0E1727) : const Color(0xFFFFFFFF),
      surfaceContainerLow:
          dark ? const Color(0xFF101B2D) : const Color(0xFFF7F9FC),
      surfaceContainer:
          dark ? const Color(0xFF16223A) : const Color(0xFFEEF3F9),
      surfaceContainerHigh:
          dark ? const Color(0xFF1B2840) : const Color(0xFFFFFFFF),
      surfaceContainerHighest:
          dark ? const Color(0xFF223150) : const Color(0xFFE3EAF4),
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: bg,
    );

    final t = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    final text = t.copyWith(
      headlineMedium: t.headlineMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
      ),
      headlineSmall: t.headlineSmall?.copyWith(
        fontSize: 23,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.3,
      ),
      titleLarge: t.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: t.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      titleSmall: t.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      bodyMedium: t.bodyMedium?.copyWith(fontSize: 14, height: 1.4),
      bodySmall: t.bodySmall?.copyWith(
        fontSize: 12.5,
        height: 1.4,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: t.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      labelMedium: t.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: scheme.onSurfaceVariant,
      ),
      labelSmall: t.labelSmall?.copyWith(
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
      ),
    );

    final fieldRadius = BorderRadius.circular(14);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: color, width: width),
        );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return base.copyWith(
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.titleLarge?.copyWith(fontSize: 22),
        iconTheme: IconThemeData(color: scheme.onSurface),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
          statusBarBrightness: dark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: scheme.surface,
          systemNavigationBarIconBrightness:
              dark ? Brightness.light : Brightness.dark,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? AppColors.darkField : AppColors.lightField,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: border(scheme.outlineVariant),
        enabledBorder: border(scheme.outlineVariant),
        focusedBorder: border(scheme.primary, 1.8),
        errorBorder: border(scheme.error),
        focusedErrorBorder: border(scheme.error, 1.8),
        labelStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        hintStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        errorStyle: text.bodySmall?.copyWith(color: scheme.error),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: buttonShape,
          elevation: 0,
          textStyle: text.labelLarge?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: buttonShape,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: buttonShape,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.secondary,
        foregroundColor: scheme.onSecondary,
        elevation: 2,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        extendedTextStyle: text.labelLarge?.copyWith(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        elevation: 0,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            dark ? const Color(0xFF2A3A58) : const Color(0xFF10233F),
        contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
        actionTextColor: AppColors.orange,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        textStyle: text.bodyMedium,
      ),
    );
  }
}

/// Jalan pintas untuk mengambil tema dan warna semantik dari `BuildContext`.
extension AppThemeX on BuildContext {
  ColorScheme get cs => Theme.of(this).colorScheme;
  TextTheme get tt => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get success => isDark ? AppColors.successDark : AppColors.successLight;
  Color get successSoft =>
      isDark ? AppColors.successSoftDark : AppColors.successSoftLight;

  /// Gradasi biru merek untuk header dan halaman login.
  LinearGradient get heroGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF14447A), Color(0xFF0A1830)]
            : const [Color(0xFF0F6BC0), Color(0xFF06315F)],
      );
}
