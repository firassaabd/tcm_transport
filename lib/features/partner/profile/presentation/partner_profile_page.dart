import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tcm_transport/core/router/app_router.dart';
import 'package:tcm_transport/core/utils/logout_service.dart';
import 'package:tcm_transport/features/client/profile/application/profile_controller.dart';
import 'package:tcm_transport/features/partner/profile/application/partner_status_provider.dart';
import 'package:tcm_transport/shared/widgets/profile_widgets.dart';
import 'package:tcm_transport/shared/widgets/uploadable_avatar.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../core/l10n/l10n_extension.dart';

class DeliveryProfilePage extends ConsumerWidget {
  const DeliveryProfilePage({super.key});

  static const _bankName = 'Deutsche Bank';
  static const _language = 'Français (French)';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 24.h),

              Text(
                context.l10n.profileTitle,
                style: AppTextStyles.displaySmall.copyWith(
                  color: AppColors.slate900,
                  fontWeight: FontWeight.w700,
                ),
              ),

              SizedBox(height: 20.h),

              _ProfileHeroCard(),

              // ── KYC review banner (when docs pending) ─
              Consumer(
                builder: (_, ref, __) {
                  final status = ref.watch(partnerStatusProvider);
                  if (status == KycStatus.approved) return SizedBox.shrink();
                  return Column(
                    children: [
                      SizedBox(height: 16.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: status == KycStatus.rejected
                              ? AppColors.error.withOpacity(0.08)
                              : AppColors.warning.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                          border: Border.all(
                            color: status == KycStatus.rejected
                                ? AppColors.error.withOpacity(0.25)
                                : AppColors.warning.withOpacity(0.25),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              status == KycStatus.rejected
                                  ? Icons.cancel_outlined
                                  : Icons.pending_outlined,
                              size: 18.sp,
                              color: status == KycStatus.rejected
                                  ? AppColors.error
                                  : AppColors.warning,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    status == KycStatus.rejected
                                        ? context.l10n.documentsRejected
                                        : 'Documents Under Review',
                                    style: AppTextStyles.labelLG.copyWith(
                                      color: status == KycStatus.rejected
                                          ? AppColors.error
                                          : AppColors.warning,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 3.h),
                                  Text(
                                    'Route management and payouts are disabled. '
                                    'Go to KYC Documents for details.',
                                    style: AppTextStyles.caption.copyWith(
                                      color: status == KycStatus.rejected
                                          ? AppColors.error
                                          : AppColors.warning,
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),

              SizedBox(height: 24.h),

              ProfileSectionLabel(label: context.l10n.accountSection),
              ProfileMenuGroup(
                items: [
                  ProfileMenuItem(
                    icon: Icons.person_outline_rounded,
                    label: context.l10n.personalInformation,
                    onTap: () => context.push(AppRoutes.partnerPersonalInfo),
                  ),
                  ProfileMenuItem(
                    icon: Icons.location_on_outlined,
                    label: 'Address Book',
                    onTap: () => context.push(AppRoutes.partnerAddressBook),
                  ),
                  ProfileMenuItem(
                    icon: Icons.account_balance_outlined,
                    label: context.l10n.bankAccount,
                    subtitle: _bankName,
                    onTap: () => context.push(AppRoutes.partnerBankAccount),
                  ),
                  ProfileMenuItem(
                    icon: Icons.shield_outlined,
                    label: context.l10n.kycDocuments,
                    onTap: () => context.push(AppRoutes.partnerKycDocs),
                  ),
                  ProfileMenuItem(
                    icon: Icons.language_rounded,
                    label: context.l10n.languageLabel,
                    subtitle: _language,
                    onTap: () => context.push(AppRoutes.partnerLanguage),
                  ),
                ],
              ),

              SizedBox(height: 28.h),

              ProfileLogoutButton(
                onTap: () => LogoutService.confirm(context, ref),
              ),
              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Profile hero card
// ─────────────────────────────────────────────────────────────────────────────

class _ProfileHeroCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final name = profile?.fullName ?? '—';
    final initials =
        profile != null
            ? '${profile.firstName.isNotEmpty ? profile.firstName[0] : ''}'
                  '${profile.lastName.isNotEmpty ? profile.lastName[0] : ''}'
                  .toUpperCase()
            : '?';

    return Container(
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
          UploadableAvatar(
            initials: initials,
            avatarUrl: profile?.avatarUrl,
          ),

          SizedBox(height: 14.h),

          Text(
            name,
            style: AppTextStyles.headingMD.copyWith(
              color: AppColors.slate900,
              fontWeight: FontWeight.w700,
            ),
          ),

          SizedBox(height: 4.h),

          Text(
            'Delivery Partner',
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
          ),

          SizedBox(height: 12.h),

          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.10),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: AppColors.success.withOpacity(0.25)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 14.sp,
                  color: AppColors.success,
                ),
                SizedBox(width: 6.w),
                Text(
                  'Approved',
                  style: AppTextStyles.labelLG.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
