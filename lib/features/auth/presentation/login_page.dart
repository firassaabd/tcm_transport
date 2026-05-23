import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/theme/app_button_styles.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/logout_service.dart';
import '../../partner/kyc/data/kyc_repository.dart';
import '../application/auth_controller.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ── Submit ─────────────────────────────────────────

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final role = await ref.read(loginControllerProvider.notifier).login();

    if (!mounted) return;

    if (role == 'unverified') {
      // 403 "account not verified" — silently redirect to verify page.
      final email = ref.read(loginControllerProvider).email;
      context.push(
        '${AppRoutes.verifyEmailCode}'
        '?email=${Uri.encodeComponent(email)}'
        '&role=login',
      );
    } else if (role == AppConstants.roleDelivery) {
      // Check KYC status before entering the delivery app.
      try {
        final status = await ref.read(kycRepositoryProvider).getStatus();
        if (!mounted) return;
        switch (status) {
          case KycStatus.approved:
            context.go(AppRoutes.deliveryDashboard);
          case KycStatus.rejected:
            // Force logout — account was rejected.
            await LogoutService.silentLogout(ref);
            if (!mounted) return;
            context.go(AppRoutes.login);
          case KycStatus.pending:
            context.go(AppRoutes.kycPending);
          case KycStatus.notStarted:
            context.go(AppRoutes.kycUpload);
        }
      } catch (_) {
        // Network error — allow entry; dashboard handles retry.
        if (mounted) context.go(AppRoutes.deliveryDashboard);
      }
    } else if (role != null) {
      context.go(homeRouteForRole(role));
    }
  }

  // ── Build ──────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(loginControllerProvider);

    // Sync external field changes → controller text (first render only)
    // We drive state via controller listeners below.

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 56.h),

                // ── Logo ────────────────────────────
                _AppLogo(),

                SizedBox(height: 28.h),

                // ── Headline ────────────────────────
                Text(
                  context.l10n.welcomeBack,
                  style: AppTextStyles.displayMedium.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 8.h),

                Text(
                  context.l10n.signInSubtitle,
                  style: AppTextStyles.bodyMD.copyWith(
                    color: AppColors.slate500,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 40.h),

                // ── Email / Phone field ─────────────
                FieldLabel(label: context.l10n.emailOrPhone),
                SizedBox(height: 6.h),
                _IdentifierField(
                  controller: _identifierController,
                  onChanged: ref
                      .read(loginControllerProvider.notifier)
                      .setIdentifier,
                ),

                SizedBox(height: 20.h),

                // ── Password field ──────────────────
                FieldLabel(label: context.l10n.passwordLabel),
                SizedBox(height: 6.h),
                _PasswordField(
                  controller: _passwordController,
                  obscure: formState.obscurePassword,
                  onChanged: ref
                      .read(loginControllerProvider.notifier)
                      .setPassword,
                  onToggleVisibility: ref
                      .read(loginControllerProvider.notifier)
                      .togglePasswordVisibility,
                ),

                // ── Forgot password ─────────────────
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.push(AppRoutes.forgotPassword),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 0,
                        vertical: 8.h,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      context.l10n.forgotPasswordLink,
                      style: AppTextStyles.bodyMD.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                // ── API error message ───────────────
                if (formState.errorMessage != null) ...[
                  SizedBox(height: 8.h),
                  _ErrorBanner(message: formState.errorMessage!),
                ],

                SizedBox(height: 28.h),

                // ── Sign In button ──────────────────
                SizedBox(
                  width: double.infinity,
                  height: AppSizes.buttonHeightLG,
                  child: ElevatedButton(
                    style: AppButtonStyles.primary,
                    onPressed: formState.isLoading ? null : _submit,
                    child: formState.isLoading
                        ? SizedBox(
                            width: 22.w,
                            height: 22.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.white,
                            ),
                          )
                        : Text(
                            context.l10n.signIn,
                            style: AppTextStyles.buttonLG.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                  ),
                ),

                SizedBox(height: 24.h),

                // ── OR divider ──────────────────────
                _OrDivider(),

                SizedBox(height: 24.h),

                // ── Create Account button ───────────
                SizedBox(
                  width: double.infinity,
                  height: AppSizes.buttonHeightLG,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.slate100,
                      foregroundColor: AppColors.slate900,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                      ),
                    ),
                    onPressed: () => context.push(AppRoutes.selectRole),
                    child: Text(
                      context.l10n.createAccount,
                      style: AppTextStyles.buttonLG.copyWith(
                        color: AppColors.slate800,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 32.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

/// Blue rounded-square logo with white 3D box icon.
class _AppLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90.w,
      height: 90.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.20),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: const Color(0xFF10B981).withOpacity(0.12),
            blurRadius: 36,
            spreadRadius: -4,
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset('assets/images/logo_icon.png', fit: BoxFit.cover),
      ),
    );
  }
}

/// Small above-field label, matching Figma typography.
class FieldLabel extends StatelessWidget {
  const FieldLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        label,
        style: AppTextStyles.labelLG.copyWith(color: AppColors.slate700),
      ),
    );
  }
}

class _IdentifierField extends StatelessWidget {
  const _IdentifierField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autocorrect: false,
      style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
      decoration: InputDecoration(
        hintText: context.l10n.emailOrPhoneHint,
        hintStyle: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
        filled: true,
        fillColor: AppColors.slate100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) {
          return context.l10n.emailOrPhoneRequired;
        }
        return null;
      },
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.controller,
    required this.obscure,
    required this.onChanged,
    required this.onToggleVisibility,
  });

  final TextEditingController controller;
  final bool obscure;
  final ValueChanged<String> onChanged;
  final VoidCallback onToggleVisibility;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      obscureText: obscure,
      textInputAction: TextInputAction.done,
      style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
      decoration: InputDecoration(
        hintText: context.l10n.passwordHint,
        hintStyle: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
        filled: true,
        fillColor: AppColors.slate100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        suffixIcon: GestureDetector(
          onTap: onToggleVisibility,
          child: Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: Icon(
              obscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: AppColors.slate400,
              size: 20.sp,
            ),
          ),
        ),
        suffixIconConstraints: const BoxConstraints(),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return context.l10n.passwordRequired;
        if (v.length < 6 && v != "test") return context.l10n.passwordRequired;
        return null;
      },
    );
  }
}

/// Inline error banner shown below the password row.
class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.error50,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.error100),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 16.sp,
            color: AppColors.error,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySM.copyWith(color: AppColors.error600),
            ),
          ),
        ],
      ),
    );
  }
}

/// "─── or ───" row divider.
class _OrDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.slate200)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Text(
            context.l10n.or,
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.slate200)),
      ],
    );
  }
}
