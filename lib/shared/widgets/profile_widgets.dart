import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Section label — "ACCOUNT", "APP SETTINGS", "SUPPORT" etc.
// ─────────────────────────────────────────────────────────────────────────────

class ProfileSectionLabel extends StatelessWidget {
  const ProfileSectionLabel({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 10.h),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.labelSM.copyWith(
          color: AppColors.slate400,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Menu group — white card wrapping a list of [ProfileMenuItem]s
// Dividers are drawn between items, not around the group.
// ─────────────────────────────────────────────────────────────────────────────

class ProfileMenuGroup extends StatelessWidget {
  const ProfileMenuGroup({super.key, required this.items});
  final List<ProfileMenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.slate100),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < items.length; i++) ...[
              _ProfileMenuRow(item: items[i]),
              if (i < items.length - 1)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 62.w,
                  endIndent: 0,
                  color: AppColors.slate100,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Single menu row data model
// ─────────────────────────────────────────────────────────────────────────────

class ProfileMenuItem {
  const ProfileMenuItem({
    required this.icon,
    required this.label,
    this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? subtitle; // shown below label in smaller text
  final VoidCallback? onTap;
}

// ─────────────────────────────────────────────────────────────────────────────
// Row internal widget
// ─────────────────────────────────────────────────────────────────────────────

class _ProfileMenuRow extends StatelessWidget {
  const _ProfileMenuRow({required this.item});
  final ProfileMenuItem item;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            children: [
              // Icon badge
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(item.icon, size: 18.sp, color: AppColors.primary),
              ),

              SizedBox(width: 14.w),

              // Label + optional subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.label,
                      style: AppTextStyles.bodyMD.copyWith(
                        color: AppColors.slate900,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (item.subtitle != null) ...[
                      SizedBox(height: 2.h),
                      Text(
                        item.subtitle!,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.slate400,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14.sp,
                color: AppColors.slate300,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Logout button — red text, outlined style, shared by both profiles
// ─────────────────────────────────────────────────────────────────────────────

class ProfileLogoutButton extends StatelessWidget {
  const ProfileLogoutButton({
    super.key,
    required this.onTap,
    this.isLoading = false,
  });

  final VoidCallback onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeightLG,
      child: OutlinedButton(
        onPressed: isLoading ? null : onTap,
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: AppColors.error.withOpacity(0.30),
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          backgroundColor: AppColors.white,
        ),
        child: isLoading
            ? SizedBox(
                width: 20.w,
                height: 20.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.error,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.logout_rounded,
                    size: 18.sp,
                    color: AppColors.error,
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    'Log Out',
                    style: AppTextStyles.buttonLG.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
