import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/logout_service.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../shared/widgets/profile_widgets.dart';
import '../../data/hub_session_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Hub Profile tab — embedded in HubDashboardPage IndexedStack (no Scaffold)
// ─────────────────────────────────────────────────────────────────────────────

class HubProfileTab extends ConsumerWidget {
  const HubProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(hubSessionProvider);
    final hub = sessionAsync.value?.first;

    final hubName = hub?.name ?? '—';
    final statusLabel = hub != null
        ? (hub.isActive ? 'Active' : hub.status.capitalize())
        : '—';
    final isActive = hub?.isActive ?? false;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 24.h),

            Text(
              'Profile',
              style: AppTextStyles.displaySmall.copyWith(
                color: AppColors.slate900,
                fontWeight: FontWeight.w700,
              ),
            ),

            SizedBox(height: 24.h),

            // ── Hub hero card ──────────────────────────────
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 28.h, horizontal: 20.w),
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
              child: Column(
                children: [
                  // Hub warehouse icon
                  Container(
                    width: 80.w,
                    height: 80.w,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.warehouse_rounded,
                      size: 40.sp,
                      color: AppColors.white,
                    ),
                  ),

                  SizedBox(height: 16.h),

                  Text(
                    hubName,
                    style: AppTextStyles.headingMD.copyWith(
                      color: AppColors.slate900,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: 4.h),

                  Text(
                    'Hub / Depot',
                    style: AppTextStyles.bodyMD.copyWith(
                      color: AppColors.slate500,
                    ),
                  ),

                  SizedBox(height: 12.h),

                  // Status badge
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: (isActive ? AppColors.success : AppColors.warning)
                          .withOpacity(0.10),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color:
                            (isActive ? AppColors.success : AppColors.warning)
                                .withOpacity(0.25),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 14.sp,
                          color: isActive
                              ? AppColors.success
                              : AppColors.warning,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          statusLabel,
                          style: AppTextStyles.labelLG.copyWith(
                            color: isActive
                                ? AppColors.success
                                : AppColors.warning,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 28.h),

            // ── Account section ────────────────────────────
            ProfileSectionLabel(label: 'Account'),
            ProfileMenuGroup(
              items: [
                ProfileMenuItem(
                  icon: Icons.warehouse_outlined,
                  label: 'Hub Information',
                  onTap: () => context.push(AppRoutes.hubInformation),
                ),
                ProfileMenuItem(
                  icon: Icons.shield_outlined,
                  label: 'KYC Documents',
                  onTap: () {}, // Placeholder – no flow yet
                ),
                ProfileMenuItem(
                  icon: Icons.language_rounded,
                  label: 'Language',
                  onTap: () => context.push(AppRoutes.hubLanguage),
                ),
              ],
            ),

            SizedBox(height: 32.h),

            ProfileLogoutButton(
              onTap: () => LogoutService.confirm(context, ref),
            ),

            SizedBox(height: 32.h),
          ],
        ),
      ),
    );
  }
}

extension on String {
  String capitalize() =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
}
