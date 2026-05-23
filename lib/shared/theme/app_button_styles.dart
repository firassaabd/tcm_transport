import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/app_spacing.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

/// All button variant [ButtonStyle]s for Transport Colis Maghreb.
///
/// Usage:
/// ```dart
/// ElevatedButton(
///   style: AppButtonStyles.primary,
///   onPressed: () {},
///   child: const Text('Book Shipment'),
/// )
///
/// ElevatedButton(
///   style: AppButtonStyles.secondary,
///   onPressed: () {},
///   child: const Text('Secondary Action'),
/// )
/// ```
abstract class AppButtonStyles {
  AppButtonStyles._();

  // ── Primary (Mediterranean Blue) ───────────────────
  static ButtonStyle get primary =>
      ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        disabledBackgroundColor: AppColors.slate200,
        disabledForegroundColor: AppColors.slate400,
        elevation: 0,
        shadowColor: Colors.transparent,
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        minimumSize: Size(double.infinity, AppSizes.buttonHeight),
        textStyle: AppTextStyles.buttonMD,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ).copyWith(
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return AppColors.primary700.withOpacity(0.12);
          }
          return null;
        }),
      );

  // ── Secondary (North African Amber) ────────────────
  static ButtonStyle get secondary =>
      ElevatedButton.styleFrom(
        backgroundColor: AppColors.secondary,
        foregroundColor: AppColors.slate900,
        disabledBackgroundColor: AppColors.slate200,
        disabledForegroundColor: AppColors.slate400,
        elevation: 0,
        shadowColor: Colors.transparent,
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        minimumSize: Size(double.infinity, AppSizes.buttonHeight),
        textStyle: AppTextStyles.buttonMD,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ).copyWith(
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return AppColors.secondary600.withOpacity(0.12);
          }
          return null;
        }),
      );

  // ── Outline (border only, transparent fill) ────────
  static ButtonStyle get outline => OutlinedButton.styleFrom(
    foregroundColor: AppColors.primary,
    backgroundColor: Colors.transparent,
    side: const BorderSide(color: AppColors.primary, width: 1.5),
    padding: EdgeInsets.symmetric(horizontal: 24.w),
    minimumSize: Size(double.infinity, AppSizes.buttonHeight),
    textStyle: AppTextStyles.buttonMD,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.xl),
    ),
  );

  // ── Ghost (no border, no bg, text only) ────────────
  static ButtonStyle get ghost => TextButton.styleFrom(
    foregroundColor: AppColors.primary,
    backgroundColor: Colors.transparent,
    padding: EdgeInsets.symmetric(horizontal: 16.w),
    minimumSize: Size(0, AppSizes.minTouchTarget),
    textStyle: AppTextStyles.buttonMD,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.xl),
    ),
  );

  // ── Destructive (error red) ────────────────────────
  static ButtonStyle get destructive =>
      ElevatedButton.styleFrom(
        backgroundColor: AppColors.error,
        foregroundColor: AppColors.white,
        disabledBackgroundColor: AppColors.slate200,
        disabledForegroundColor: AppColors.slate400,
        elevation: 0,
        shadowColor: Colors.transparent,
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        minimumSize: Size(double.infinity, AppSizes.buttonHeight),
        textStyle: AppTextStyles.buttonMD,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ).copyWith(
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return AppColors.error600.withOpacity(0.12);
          }
          return null;
        }),
      );

  // ── Disabled (explicit disabled visual, read-only) ─
  /// Use this style when you need to show a disabled-looking button
  /// without actually disabling the widget (e.g. for display purposes).
  static ButtonStyle get disabled => ElevatedButton.styleFrom(
    backgroundColor: AppColors.slate200,
    foregroundColor: AppColors.slate400,
    elevation: 0,
    shadowColor: Colors.transparent,
    padding: EdgeInsets.symmetric(horizontal: 24.w),
    minimumSize: Size(double.infinity, AppSizes.buttonHeight),
    textStyle: AppTextStyles.buttonMD,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.xl),
    ),
  );

  // ── Small variants (icon buttons, chips) ───────────

  static ButtonStyle get primarySM => primary.copyWith(
    minimumSize: WidgetStateProperty.all(Size(0, AppSizes.minTouchTarget)),
    padding: WidgetStateProperty.all(EdgeInsets.symmetric(horizontal: 16.w)),
    textStyle: WidgetStateProperty.all(AppTextStyles.buttonSM),
  );

  static ButtonStyle get secondarySM => secondary.copyWith(
    minimumSize: WidgetStateProperty.all(Size(0, AppSizes.minTouchTarget)),
    padding: WidgetStateProperty.all(EdgeInsets.symmetric(horizontal: 16.w)),
    textStyle: WidgetStateProperty.all(AppTextStyles.buttonSM),
  );
}
