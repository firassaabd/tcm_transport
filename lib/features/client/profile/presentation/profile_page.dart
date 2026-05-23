import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tcm_transport/core/utils/logout_service.dart';
import 'package:tcm_transport/features/client/profile/application/profile_controller.dart';
import 'package:tcm_transport/shared/widgets/profile_widgets.dart';
import 'package:tcm_transport/shared/widgets/uploadable_avatar.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';

class ClientProfilePage extends ConsumerWidget {
  const ClientProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final name = profile?.fullName ?? '—';
    final email = profile?.email ?? '—';
    final phone = profile?.phone ?? '';
    final initials = profile != null
        ? '${profile.firstName.isNotEmpty ? profile.firstName[0] : ''}${profile.lastName.isNotEmpty ? profile.lastName[0] : ''}'
              .toUpperCase()
        : '?';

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

              SizedBox(height: 28.h),

              Center(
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
                      email,
                      style: AppTextStyles.bodyMD.copyWith(
                        color: AppColors.slate500,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      phone,
                      style: AppTextStyles.bodyMD.copyWith(
                        color: AppColors.slate500,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 32.h),
              Divider(color: AppColors.slate100, height: 1),
              SizedBox(height: 28.h),

              // ── ACCOUNT ────────────────────────────
              ProfileSectionLabel(label: context.l10n.accountSection),
              ProfileMenuGroup(
                items: [
                  ProfileMenuItem(
                    icon: Icons.person_outline_rounded,
                    label: context.l10n.personalInformation,
                    onTap: () => context.push(AppRoutes.personalInfo),
                  ),
                  ProfileMenuItem(
                    icon: Icons.group_outlined,
                    label: context.l10n.savedReceivers,
                    onTap: () => context.push(AppRoutes.savedReceivers),
                  ),
                  ProfileMenuItem(
                    icon: Icons.location_on_outlined,
                    label: context.l10n.addressBook,
                    onTap: () => context.push(AppRoutes.addressBook),
                  ),
                ],
              ),

              SizedBox(height: 24.h),

              // ── APP SETTINGS ───────────────────────
              ProfileSectionLabel(label: context.l10n.appSettingsSection),
              ProfileMenuGroup(
                items: [
                  ProfileMenuItem(
                    icon: Icons.language_rounded,
                    label: context.l10n.languageLabel,
                    onTap: () => context.push(AppRoutes.language),
                  ),
                  ProfileMenuItem(
                    icon: Icons.notifications_outlined,
                    label: context.l10n.notifications,
                    onTap: () {}, // TODO Phase 2
                  ),
                ],
              ),

              SizedBox(height: 24.h),

              // ── SUPPORT ────────────────────────────
              ProfileSectionLabel(label: context.l10n.supportSection),
              ProfileMenuGroup(
                items: [
                  ProfileMenuItem(
                    icon: Icons.description_outlined,
                    label: context.l10n.termsMenu,
                    onTap: () => launchUrl(
                      Uri.parse('https://tamtrak.com/terms-and-conditions/'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                  ProfileMenuItem(
                    icon: Icons.privacy_tip_outlined,
                    label: context.l10n.privacyPolicy,
                    onTap: () => launchUrl(
                      Uri.parse('https://tamtrak.com/privacy-policy/'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 28.h),

              Center(
                child: Text(
                  context.l10n.version,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.slate400,
                  ),
                ),
              ),

              SizedBox(height: 20.h),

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

