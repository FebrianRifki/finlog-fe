import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color paper = Color(0xFFF4F8F7);
  static const Color paperRaised = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF112F32);
  static const Color inkMuted = Color(0xFF53696C);
  static const Color primary = Color(0xFF007568);
  static const Color primaryStrong = Color(0xFF073E3D);
  static const Color primaryWash = Color(0xFFDCF3EC);
  static const Color accent = Color(0xFFA95010);
  static const Color accentText = Color(0xFF91420B);
  static const Color accentBar = Color(0xFFE88336);
  static const Color accentWash = Color(0xFFFFF0DE);
  static const Color danger = Color(0xFFB23C34);
  static const Color dangerWash = Color(0xFFFDE9E5);
  static const Color rule = Color(0xFFDAE6E4);
  static const Color onPrimary = Color(0xFFFFFFFF);
}

class AppTheme {
  AppTheme._();

  static const String _sans = 'PublicSans';

  static const TextTheme _textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: _sans,
      fontSize: 64,
      height: 0.98,
      letterSpacing: -1.6,
      color: AppColors.ink,
      fontWeight: FontWeight.w500,
      fontVariations: <FontVariation>[FontVariation('wght', 500)],
    ),
    displayMedium: TextStyle(
      fontFamily: _sans,
      fontSize: 48,
      height: 1.02,
      letterSpacing: -1.0,
      color: AppColors.ink,
      fontWeight: FontWeight.w500,
      fontVariations: <FontVariation>[FontVariation('wght', 500)],
    ),
    displaySmall: TextStyle(
      fontFamily: _sans,
      fontSize: 36,
      height: 1.06,
      letterSpacing: -0.6,
      color: AppColors.ink,
      fontWeight: FontWeight.w500,
      fontVariations: <FontVariation>[FontVariation('wght', 500)],
    ),
    headlineLarge: TextStyle(
      fontFamily: _sans,
      fontSize: 32,
      height: 1.12,
      letterSpacing: -0.4,
      color: AppColors.ink,
      fontWeight: FontWeight.w700,
      fontVariations: <FontVariation>[FontVariation('wght', 700)],
    ),
    headlineMedium: TextStyle(
      fontFamily: _sans,
      fontSize: 26,
      height: 1.16,
      color: AppColors.ink,
      fontWeight: FontWeight.w700,
      fontVariations: <FontVariation>[FontVariation('wght', 700)],
    ),
    headlineSmall: TextStyle(
      fontFamily: _sans,
      fontSize: 22,
      height: 1.2,
      color: AppColors.ink,
      fontWeight: FontWeight.w700,
      fontVariations: <FontVariation>[FontVariation('wght', 700)],
    ),
    titleLarge: TextStyle(
      fontFamily: _sans,
      fontSize: 19,
      height: 1.25,
      color: AppColors.ink,
      fontWeight: FontWeight.w700,
      fontVariations: <FontVariation>[FontVariation('wght', 700)],
    ),
    titleMedium: TextStyle(
      fontFamily: _sans,
      fontSize: 16,
      height: 1.3,
      color: AppColors.ink,
      fontWeight: FontWeight.w700,
      fontVariations: <FontVariation>[FontVariation('wght', 700)],
    ),
    titleSmall: TextStyle(
      fontFamily: _sans,
      fontSize: 14,
      height: 1.35,
      color: AppColors.ink,
      fontWeight: FontWeight.w700,
      fontVariations: <FontVariation>[FontVariation('wght', 700)],
    ),
    bodyLarge: TextStyle(
      fontFamily: _sans,
      fontSize: 16,
      height: 1.55,
      color: AppColors.ink,
      fontWeight: FontWeight.w400,
      fontVariations: <FontVariation>[FontVariation('wght', 400)],
    ),
    bodyMedium: TextStyle(
      fontFamily: _sans,
      fontSize: 14,
      height: 1.5,
      color: AppColors.ink,
      fontWeight: FontWeight.w400,
      fontVariations: <FontVariation>[FontVariation('wght', 400)],
    ),
    bodySmall: TextStyle(
      fontFamily: _sans,
      fontSize: 12,
      height: 1.45,
      color: AppColors.inkMuted,
      fontWeight: FontWeight.w400,
      fontVariations: <FontVariation>[FontVariation('wght', 400)],
    ),
    labelLarge: TextStyle(
      fontFamily: _sans,
      fontSize: 14,
      height: 1.2,
      color: AppColors.ink,
      fontWeight: FontWeight.w700,
      fontVariations: <FontVariation>[FontVariation('wght', 700)],
    ),
    labelMedium: TextStyle(
      fontFamily: _sans,
      fontSize: 12,
      height: 1.2,
      color: AppColors.inkMuted,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.2,
      fontVariations: <FontVariation>[FontVariation('wght', 500)],
    ),
    labelSmall: TextStyle(
      fontFamily: _sans,
      fontSize: 11,
      height: 1.2,
      color: AppColors.inkMuted,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.2,
      fontVariations: <FontVariation>[FontVariation('wght', 500)],
    ),
  );

  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryWash,
      onPrimaryContainer: AppColors.primaryStrong,
      secondary: AppColors.accent,
      onSecondary: AppColors.onPrimary,
      secondaryContainer: AppColors.accentWash,
      onSecondaryContainer: AppColors.ink,
      surface: AppColors.paperRaised,
      onSurface: AppColors.ink,
      error: AppColors.danger,
      onError: AppColors.onPrimary,
      errorContainer: AppColors.dangerWash,
      onErrorContainer: AppColors.ink,
      outline: AppColors.rule,
      outlineVariant: AppColors.rule,
      surfaceTint: Colors.transparent,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.paper,
      fontFamily: _sans,
      textTheme: _textTheme,
      visualDensity: VisualDensity.standard,
      splashFactory: InkRipple.splashFactory,
      focusColor: AppColors.primary.withValues(alpha: 0.12),
      hoverColor: AppColors.primary.withValues(alpha: 0.06),
      highlightColor: AppColors.primary.withValues(alpha: 0.08),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: _textTheme.titleLarge,
        iconTheme: const IconThemeData(color: AppColors.ink, size: 22),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.rule,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.paperRaised,
        labelStyle: _textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
        floatingLabelStyle: _textTheme.bodySmall?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          fontVariations: const <FontVariation>[FontVariation('wght', 700)],
        ),
        hintStyle: _textTheme.bodyMedium?.copyWith(
          color: AppColors.inkMuted.withValues(alpha: 0.82),
        ),
        errorStyle: _textTheme.bodySmall?.copyWith(color: AppColors.danger),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.rule),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.rule),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.danger, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.rule.withValues(alpha: 0.6)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.45),
          disabledForegroundColor: AppColors.onPrimary.withValues(alpha: 0.8),
          textStyle: _textTheme.labelLarge?.copyWith(
            color: AppColors.onPrimary,
            fontVariations: const <FontVariation>[FontVariation('wght', 700)],
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          foregroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.rule),
          textStyle: _textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          foregroundColor: AppColors.primary,
          textStyle: _textTheme.labelLarge?.copyWith(color: AppColors.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStateProperty.all(const Size(48, 48)),
          foregroundColor: WidgetStateProperty.all(AppColors.ink),
          overlayColor: WidgetStateProperty.all(
            AppColors.primary.withValues(alpha: 0.1),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: _textTheme.bodyMedium?.copyWith(
          color: AppColors.onPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        insetPadding: const EdgeInsets.all(16),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.paperRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        titleTextStyle: _textTheme.titleLarge,
        contentTextStyle: _textTheme.bodyMedium,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        modalElevation: 0,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.rule,
        circularTrackColor: AppColors.rule,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: AppColors.primary.withValues(alpha: 0.2),
        selectionHandleColor: AppColors.primary,
      ),
      tooltipTheme: TooltipThemeData(
        textStyle: _textTheme.bodySmall?.copyWith(color: AppColors.onPrimary),
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(4),
        ),
        waitDuration: const Duration(milliseconds: 450),
      ),
    );
  }
}
