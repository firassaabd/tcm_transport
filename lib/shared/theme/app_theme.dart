import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/app_spacing.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

abstract class AppTheme {
  AppTheme._();

  // ────────────────────────────────────────────────
  // LIGHT THEME
  // ────────────────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      brightness: Brightness.light,

      // ── Color Scheme ──────────────────────────────
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.primary,
        onPrimary: AppColors.white,
        primaryContainer: AppColors.primary100,
        onPrimaryContainer: AppColors.primary700,
        secondary: AppColors.secondary,
        onSecondary: AppColors.white,
        secondaryContainer: AppColors.secondary100,
        onSecondaryContainer: AppColors.secondary600,
        error: AppColors.error,
        onError: AppColors.white,
        errorContainer: AppColors.error100,
        onErrorContainer: AppColors.error600,
        surface: AppColors.surface,
        onSurface: AppColors.slate900,
        surfaceContainerHighest: AppColors.slate100,
        onSurfaceVariant: AppColors.slate600,
        outline: AppColors.slate200,
        outlineVariant: AppColors.slate100,
        shadow: AppColors.shadowSm,
        scrim: Color(0x800F172A),
      ),

      scaffoldBackgroundColor: AppColors.background,

      // ── AppBar ────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.slate900,
        elevation: 0,
        scrolledUnderElevation: 3,
        centerTitle: false,
        titleTextStyle: AppTextStyles.headingSM.copyWith(
          color: AppColors.slate900,
        ),
        iconTheme: const IconThemeData(color: AppColors.slate700, size: 24),
        actionsIconTheme: const IconThemeData(color: AppColors.slate700),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        shadowColor: const Color(0x1A0F172A),
        surfaceTintColor: Colors.transparent,
      ),

      // ── Card ──────────────────────────────────────
      // Design spec: rounded-2xl (24px), soft shadow
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: const BorderSide(color: AppColors.slate200, width: 1),
        ),
        margin: EdgeInsets.zero,
        shadowColor: AppColors.shadowMd,
        surfaceTintColor: Colors.transparent,
      ),

      // ── ElevatedButton (Primary) ──────────────────
      // min 48px touch target, rounded-2xl
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.slate200,
          disabledForegroundColor: AppColors.slate400,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          textStyle: AppTextStyles.buttonMD,
          minimumSize: Size(double.infinity, AppSizes.buttonHeight),
        ),
      ),

      // ── OutlinedButton ────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          textStyle: AppTextStyles.buttonMD,
          minimumSize: Size(double.infinity, AppSizes.buttonHeight),
        ),
      ),

      // ── TextButton (Ghost) ────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: AppTextStyles.buttonMD,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 0),
          minimumSize: Size(0, AppSizes.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
        ),
      ),

      // ── InputDecoration ───────────────────────────
      // rounded-2xl (24px), 48px tall, white fill with slate border
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        constraints: BoxConstraints(minHeight: AppSizes.inputHeight),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: const BorderSide(color: AppColors.slate200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: const BorderSide(color: AppColors.slate200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        hintStyle: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
        labelStyle: AppTextStyles.labelMD.copyWith(color: AppColors.slate600),
        floatingLabelStyle: AppTextStyles.labelMD.copyWith(
          color: AppColors.primary,
        ),
        errorStyle: AppTextStyles.caption.copyWith(color: AppColors.error),
        prefixIconColor: AppColors.slate500,
        suffixIconColor: AppColors.slate500,
      ),

      // ── NavigationBar (Material 3) ─────────────────
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.primary100,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: AppColors.shadowMd,
        height: AppSizes.bottomNavHeight,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppTextStyles.labelSM.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            );
          }
          return AppTextStyles.labelSM.copyWith(color: AppColors.slate400);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.primary, size: 22);
          }
          return const IconThemeData(color: AppColors.slate400, size: 22);
        }),
      ),

      // ── BottomNavigationBar (legacy fallback) ──────
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.slate400,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: AppTextStyles.labelSM.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTextStyles.labelSM,
      ),

      // ── Chip ──────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.slate100,
        selectedColor: AppColors.primary100,
        labelStyle: AppTextStyles.labelMD,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        side: const BorderSide(color: AppColors.slate200),
      ),

      // ── Switch ────────────────────────────────────
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.white;
          return AppColors.slate400;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return AppColors.slate200;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),

      // ── Checkbox ──────────────────────────────────
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(AppColors.white),
        side: const BorderSide(color: AppColors.slate300, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xs),
        ),
      ),

      // ── Radio ─────────────────────────────────────
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return AppColors.slate300;
        }),
      ),

      // ── ListTile ──────────────────────────────────
      listTileTheme: ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        minVerticalPadding: 12.h,
        iconColor: AppColors.slate500,
        textColor: AppColors.slate800,
        titleTextStyle: AppTextStyles.bodyMD.copyWith(
          color: AppColors.slate800,
          fontWeight: FontWeight.w500,
        ),
        subtitleTextStyle: AppTextStyles.bodySM,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),

      // ── Dialog ────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        titleTextStyle: AppTextStyles.headingMD,
        contentTextStyle: AppTextStyles.bodyMD,
        shadowColor: AppColors.shadowLg,
      ),

      // ── BottomSheet ───────────────────────────────
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
        modalElevation: 0,
        shadowColor: AppColors.shadowLg,
        surfaceTintColor: Colors.transparent,
      ),

      // ── SnackBar ──────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.slate900,
        contentTextStyle: AppTextStyles.bodyMD.copyWith(color: AppColors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),

      // ── Divider ───────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: AppColors.slate200,
        thickness: 1,
        space: 1,
      ),

      // ── Progress Indicator ────────────────────────
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.primary100,
        circularTrackColor: AppColors.primary100,
      ),

      // ── Text ──────────────────────────────────────
      textTheme: TextTheme(
        displayLarge: AppTextStyles.displayLarge,
        displayMedium: AppTextStyles.displayMedium,
        headlineLarge: AppTextStyles.headingXL,
        headlineMedium: AppTextStyles.headingLG,
        headlineSmall: AppTextStyles.headingMD,
        titleLarge: AppTextStyles.headingSM,
        titleMedium: AppTextStyles.labelLG,
        titleSmall: AppTextStyles.labelMD,
        bodyLarge: AppTextStyles.bodyLG,
        bodyMedium: AppTextStyles.bodyMD,
        bodySmall: AppTextStyles.bodySM,
        labelLarge: AppTextStyles.buttonMD,
        labelMedium: AppTextStyles.labelMD,
        labelSmall: AppTextStyles.caption,
      ),
    );
  }

  // ────────────────────────────────────────────────
  // DARK THEME
  // ────────────────────────────────────────────────
  static ThemeData get darkTheme {
    return lightTheme.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBackground,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: AppColors.primary500,
        onPrimary: AppColors.white,
        primaryContainer: Color(0xFF1D3A6E),
        onPrimaryContainer: AppColors.primary100,
        secondary: AppColors.secondary,
        onSecondary: AppColors.slate900,
        secondaryContainer: Color(0xFF4A3000),
        onSecondaryContainer: AppColors.secondary100,
        error: AppColors.error,
        onError: AppColors.white,
        errorContainer: Color(0xFF5C0A0A),
        onErrorContainer: AppColors.error100,
        surface: AppColors.darkSurface,
        onSurface: AppColors.white,
        surfaceContainerHighest: AppColors.darkSurfaceVariant,
        onSurfaceVariant: AppColors.slate400,
        outline: Color(0xFF334155),
        outlineVariant: Color(0xFF1E293B),
        shadow: AppColors.shadowSm,
        scrim: Color(0x800B1120),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: AppTextStyles.headingSM.copyWith(
          color: AppColors.white,
        ),
        systemOverlayStyle: SystemUiOverlayStyle.light,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: const BorderSide(color: Color(0xFF334155), width: 1),
        ),
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurfaceVariant,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        constraints: BoxConstraints(minHeight: AppSizes.inputHeight),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: const BorderSide(color: AppColors.primary500, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        hintStyle: AppTextStyles.bodyMD.copyWith(color: AppColors.slate600),
        errorStyle: AppTextStyles.caption.copyWith(color: AppColors.error),
      ),
    );
  }

  // ────────────────────────────────────────────────
  // CARD SHADOWS (use in BoxDecoration manually)
  // ────────────────────────────────────────────────

  /// Subtle card shadow — for surface cards on white bg
  static List<BoxShadow> get cardShadow => [
    const BoxShadow(
      color: AppColors.shadowSm,
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
    const BoxShadow(
      color: AppColors.shadowSm,
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];

  /// Medium shadow — for modals, bottom sheets
  static List<BoxShadow> get elevatedShadow => [
    const BoxShadow(
      color: AppColors.shadowMd,
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
    const BoxShadow(
      color: AppColors.shadowSm,
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];
}
