import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/app_spacing.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Badge variant enum
// ─────────────────────────────────────────────────────────────────────────────

/// All status badge variants matching the design system.
enum BadgeVariant {
  /// Grey — neutral default
  defaultVariant,

  /// Amber — secondary / highlighted
  secondary,

  /// Outline — transparent bg, bordered
  outline,

  /// Emerald — success / delivered
  success,

  /// Amber — warning / action needed
  warning,

  /// Red — error / cancelled
  error,

  /// Blue — in transit / pending confirmation
  pending,

  /// Emerald — identity or rating verified
  verified,

  /// Slate — completed / archived
  completed,
}

// ─────────────────────────────────────────────────────────────────────────────
// StatusBadge widget
// ─────────────────────────────────────────────────────────────────────────────

/// Pill-shaped status badge used throughout the app for shipment states,
/// verification flags, and activity indicators.
///
/// Example:
/// ```dart
/// StatusBadge(label: 'Verified', variant: BadgeVariant.verified)
/// StatusBadge(label: 'In Transit', variant: BadgeVariant.pending)
/// StatusBadge(label: 'Delivered', variant: BadgeVariant.success)
/// ```
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.variant = BadgeVariant.defaultVariant,
    this.icon,
    this.size = BadgeSize.medium,
  });

  final String label;
  final BadgeVariant variant;

  /// Optional leading icon (e.g. Icons.check_circle_outline)
  final IconData? icon;

  final BadgeSize size;

  @override
  Widget build(BuildContext context) {
    final colors = _BadgeColors.fromVariant(variant);
    final isOutline = variant == BadgeVariant.outline;
    final textStyle = size == BadgeSize.small
        ? AppTextStyles.labelSM
        : AppTextStyles.labelMD;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size == BadgeSize.small ? 8.w : 10.w,
        vertical: size == BadgeSize.small ? 3.h : 5.h,
      ),
      decoration: BoxDecoration(
        color: isOutline ? Colors.transparent : colors.background,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: isOutline
            ? Border.all(color: colors.foreground, width: 1)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12.sp, color: colors.foreground),
            SizedBox(width: 4.w),
          ],
          Text(
            label,
            style: textStyle.copyWith(
              color: isOutline ? colors.foreground : colors.foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Badge size
// ─────────────────────────────────────────────────────────────────────────────

enum BadgeSize { small, medium }

// ─────────────────────────────────────────────────────────────────────────────
// Color resolver
// ─────────────────────────────────────────────────────────────────────────────

class _BadgeColors {
  const _BadgeColors({required this.background, required this.foreground});

  final Color background;
  final Color foreground;

  factory _BadgeColors.fromVariant(BadgeVariant variant) => switch (variant) {
    BadgeVariant.defaultVariant => const _BadgeColors(
      background: AppColors.badgeDefaultBg,
      foreground: AppColors.badgeDefaultFg,
    ),
    BadgeVariant.secondary => const _BadgeColors(
      background: AppColors.badgeSecondaryBg,
      foreground: AppColors.badgeSecondaryFg,
    ),
    BadgeVariant.outline => const _BadgeColors(
      background: Colors.transparent,
      foreground: AppColors.slate600,
    ),
    BadgeVariant.success => const _BadgeColors(
      background: AppColors.badgeSuccessBg,
      foreground: AppColors.badgeSuccessFg,
    ),
    BadgeVariant.warning => const _BadgeColors(
      background: AppColors.badgeWarningBg,
      foreground: AppColors.badgeWarningFg,
    ),
    BadgeVariant.error => const _BadgeColors(
      background: AppColors.badgeErrorBg,
      foreground: AppColors.badgeErrorFg,
    ),
    BadgeVariant.pending => const _BadgeColors(
      background: AppColors.badgeInfoBg,
      foreground: AppColors.badgeInfoFg,
    ),
    BadgeVariant.verified => const _BadgeColors(
      background: AppColors.badgeVerifiedBg,
      foreground: AppColors.badgeVerifiedFg,
    ),
    BadgeVariant.completed => const _BadgeColors(
      background: AppColors.badgeCompletedBg,
      foreground: AppColors.badgeCompletedFg,
    ),
  };
}

// ─────────────────────────────────────────────────────────────────────────────
// Convenience factory constructors
// ─────────────────────────────────────────────────────────────────────────────

/// Maps a raw shipment status string to the correct [BadgeVariant].
BadgeVariant badgeVariantFromStatus(String status) =>
    switch (status.toLowerCase()) {
      'pending' => BadgeVariant.pending,
      'confirmed' => BadgeVariant.success,
      'in_transit' || 'in transit' => BadgeVariant.pending,
      'delivered' => BadgeVariant.success,
      'cancelled' || 'canceled' => BadgeVariant.error,
      'verified' => BadgeVariant.verified,
      'completed' => BadgeVariant.completed,
      _ => BadgeVariant.defaultVariant,
    };
