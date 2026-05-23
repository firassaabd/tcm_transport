import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';

/// Role selection screen shown after tapping "Create Account" on login.
///
/// Pure UI — stores the selected role in local [StatefulWidget] state only.
/// On Continue → navigates to the corresponding register route,
/// passing the role as a query parameter.
class SelectRolePage extends StatefulWidget {
  const SelectRolePage({super.key});

  @override
  State<SelectRolePage> createState() => _SelectRolePageState();
}

class _SelectRolePageState extends State<SelectRolePage> {
  /// null = nothing selected yet
  String? _selectedRole;

  bool get _canContinue => _selectedRole != null;

  void _selectRole(String role) {
    setState(() => _selectedRole = role);
  }

  void _onContinue() {
    if (!_canContinue) return;
    // Navigate to register and pass role as query param
    // e.g. /register?role=client  or  /register?role=delivery
    context.push('${AppRoutes.register}?role=$_selectedRole');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 42.h),

              // ── Title ──────────────────────────────
              Text(
                context.l10n.howToUseApp,
                textAlign: TextAlign.center,
                style: AppTextStyles.displayMedium.copyWith(
                  color: AppColors.slate900,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),

              SizedBox(height: 32.h),

              // ── Client card (full width) ───────────
              _RoleCard(
                svgAsset: 'assets/icons/role_client.svg',
                title: context.l10n.sendShipment,
                subtitle: context.l10n.sendShipmentDesc,
                isSelected: _selectedRole == AppConstants.roleClient,
                onTap: () => _selectRole(AppConstants.roleClient),
                compact: false,
              ),

              SizedBox(height: 16.h),

              // ── Delivery + Hub side by side ────────
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _RoleCard(
                        svgAsset: 'assets/icons/role_delivery.svg',
                        title: context.l10n.becomePartner,
                        subtitle: context.l10n.becomePartnerDesc,
                        isSelected: _selectedRole == AppConstants.roleDelivery,
                        onTap: () => _selectRole(AppConstants.roleDelivery),
                        compact: true,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: _RoleCard(
                        svgAsset: 'assets/icons/role_hub.svg',
                        title: context.l10n.becomeHub,
                        subtitle: context.l10n.becomeHubDesc,
                        isSelected: _selectedRole == AppConstants.roleHub,
                        onTap: () => _selectRole(AppConstants.roleHub),
                        compact: true,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // ── Continue button ────────────────────
              _ContinueButton(enabled: _canContinue, onTap: _onContinue),

              SizedBox(height: 36.h),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Role card widget
// ─────────────────────────────────────────────────────────────────────────────

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.svgAsset,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
    this.compact = false,
  });

  final String svgAsset;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  /// When true, uses smaller icon and tighter padding (for side-by-side layout).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final iconSize = svgAsset == 'assets/icons/role_delivery.svg'
        ? 125.w
        : compact
        ? 100.w
        : 150.w;
    final hPad = compact ? 10.w : 24.w;
    final vPadTop = svgAsset == 'assets/icons/role_delivery.svg'
        ? 4.h
        : compact
        ? 14.h
        : 0.h;
    final vPadBottom = compact ? 16.h : 24.h;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      width: double.infinity,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary50 : AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.slate200,
          width: isSelected ? 2 : 1.5,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: AppColors.shadowSm,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          splashColor: AppColors.primary.withOpacity(0.06),
          highlightColor: AppColors.primary.withOpacity(0.04),
          child: Padding(
            padding: EdgeInsets.only(
              left: hPad,
              right: hPad,
              bottom: vPadBottom,
              top: vPadTop,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ── Illustration ───────────────────
                ClipRect(
                  child: Align(
                    heightFactor: 0.8,
                    alignment: Alignment.topCenter,
                    child: SvgPicture.asset(
                      svgAsset,
                      width: iconSize,
                      height: iconSize,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                SizedBox(
                  height: svgAsset == 'assets/icons/role_delivery.svg'
                      ? 0.h
                      : compact
                      ? 11.h
                      : 0.h,
                ),
                // ── Title ──────────────────────────
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style:
                      (compact
                              ? AppTextStyles.labelLG
                              : AppTextStyles.headingSM)
                          .copyWith(
                            color: AppColors.slate900,
                            fontWeight: FontWeight.w700,
                          ),
                ),

                SizedBox(height: compact ? 8.h : 4.h),

                // ── Subtitle ───────────────────────
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySM.copyWith(
                    color: AppColors.slate500,
                    height: 1.4,
                    fontSize: compact ? 11.sp : 13.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Continue button — animated between disabled and active states
// ─────────────────────────────────────────────────────────────────────────────

class _ContinueButton extends StatelessWidget {
  const _ContinueButton({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: double.infinity,
      height: AppSizes.buttonHeightLG,
      decoration: BoxDecoration(
        color: enabled ? AppColors.primary : AppColors.primary.withOpacity(0.4),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: Center(
            child: Text(
              context.l10n.continueAction,
              style: AppTextStyles.buttonLG.copyWith(color: AppColors.white),
            ),
          ),
        ),
      ),
    );
  }
}
