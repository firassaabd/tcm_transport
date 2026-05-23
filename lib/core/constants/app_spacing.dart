import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Spacing scale — 4pt grid system.
abstract class AppSpacing {
  AppSpacing._();

  static double get xs => 4.h;
  static double get sm => 8.h;
  static double get md => 12.h;
  static double get base => 16.h;
  static double get lg => 20.h;
  static double get xl => 24.h;
  static double get xxl => 32.h;
  static double get xxxl => 40.h;
  static double get huge => 48.h;

  /// Standard horizontal page padding
  static double get pagePadding => 20.w;
}

/// Border radius scale aligned to the design system.
///
/// The design spec uses `rounded-2xl` (24px) as the dominant shape token
/// for buttons, cards, and inputs → that maps to [AppRadius.xl].
abstract class AppRadius {
  AppRadius._();

  static double get xs => 4.r;
  static double get sm => 8.r;
  static double get md => 12.r;
  static double get lg => 16.r;

  /// rounded-2xl — primary design system token for buttons, cards, inputs
  static double get xl => 24.r;

  static double get xxl => 32.r;

  /// Full pill shape
  static double get full => 999.r;
}

/// Touch target minimums from the design system.
/// All interactive elements must be at least [minTouchTarget] tall.
abstract class AppSizes {
  AppSizes._();

  /// 48px — minimum touch target height (WCAG & design spec)
  static double get minTouchTarget => 48.h;

  /// 52px — standard button height
  static double get buttonHeight => 52.h;

  /// 56px — large / hero button height (e.g. onboarding CTA)
  static double get buttonHeightLG => 56.h;

  /// 48px — input field height
  static double get inputHeight => 48.h;

  /// 64px — app bar height
  static double get appBarHeight => 64.h;

  /// 72px — bottom nav bar height
  static double get bottomNavHeight => 72.h;
}
