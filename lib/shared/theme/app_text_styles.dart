import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_colors.dart';

/// Typography system for Transport Colis Maghreb.
/// Uses Poppins with a consistent type scale.
abstract class AppTextStyles {
  AppTextStyles._();

  // ── Display ───────────────────────────────────────
  static TextStyle displayLarge = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 32.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.grey900,
    height: 1.2,
    letterSpacing: -0.5,
  );

  static TextStyle displayMedium = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 28.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.grey900,
    height: 1.25,
    letterSpacing: -0.3,
  );

  /// Between displayMedium (28) and headingXL (24).
  /// Used for page section titles, price numbers, home greeting.
  static TextStyle displaySmall = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 22.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.grey900,
    height: 1.3,
    letterSpacing: -0.2,
  );

  // ── Headings ──────────────────────────────────────
  static TextStyle headingXL = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 24.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.grey900,
    height: 1.3,
  );

  static TextStyle headingLG = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 20.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.grey900,
    height: 1.35,
  );

  static TextStyle headingMD = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.grey900,
    height: 1.4,
  );

  static TextStyle headingSM = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 16.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.grey900,
    height: 1.4,
  );

  // ── Body ──────────────────────────────────────────
  static TextStyle bodyLG = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 16.sp,
    fontWeight: FontWeight.w400,
    color: AppColors.grey700,
    height: 1.5,
  );

  static TextStyle bodyMD = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
    color: AppColors.grey700,
    height: 1.5,
  );

  static TextStyle bodySM = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 12.sp,
    fontWeight: FontWeight.w400,
    color: AppColors.grey500,
    height: 1.5,
  );

  // ── Label / Caps ──────────────────────────────────
  static TextStyle labelLG = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.grey900,
    height: 1.4,
  );

  static TextStyle labelMD = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 12.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.grey700,
    height: 1.4,
  );

  static TextStyle labelSM = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 11.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.grey500,
    height: 1.4,
    letterSpacing: 0.3,
  );

  // ── Button ────────────────────────────────────────
  static TextStyle buttonLG = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 16.sp,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.2,
  );

  static TextStyle buttonMD = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 14.sp,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.2,
  );

  static TextStyle buttonSM = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 12.sp,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.2,
  );

  // ── Caption ───────────────────────────────────────
  static TextStyle caption = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 11.sp,
    fontWeight: FontWeight.w400,
    color: AppColors.grey500,
    height: 1.4,
  );
}
