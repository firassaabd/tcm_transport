import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/theme/app_button_styles.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/widgets/auth_form_widgets.dart';

/// Forgot password — step 1.
///
/// User enters their email, taps "Send Verification Code"
/// → navigates to /verify-otp?email=...&context=reset
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  void _onSend() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // TODO Phase 2: call ForgotPasswordController.submit()
    // For now navigate directly to OTP screen
    final email = Uri.encodeComponent(_emailCtrl.text.trim());
    context.push('${AppRoutes.verifyOtp}?email=$email&context=reset');
  }

  @override
  Widget build(BuildContext context) {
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
                SizedBox(height: 64.h),
                // ── Logo ──────────────────────────────
                const AuthLogoBadge(svgAsset: 'assets/icons/app_logo.svg'),

                SizedBox(height: 32.h),

                // ── Title ─────────────────────────────
                Text(
                  context.l10n.forgotPasswordTitle,
                  style: AppTextStyles.displayMedium.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 12.h),

                // ── Subtitle ──────────────────────────
                Text(
                  context.l10n.forgotPasswordDesc,
                  style: AppTextStyles.bodyMD.copyWith(
                    color: AppColors.slate500,
                    height: 1.55,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 40.h),

                // ── Email field ───────────────────────
                AuthFieldLabel(label: context.l10n.emailAddress),
                SizedBox(height: 6.h),
                AuthTextField(
                  controller: _emailCtrl,
                  hint: context.l10n.emailOrPhoneHint,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return context.l10n.emailRequired;
                    }
                    if (!v.contains('@') || !v.contains('.')) {
                      return context.l10n.enterValidEmail;
                    }
                    return null;
                  },
                ),

                SizedBox(height: 32.h),

                // ── Send button ───────────────────────
                SizedBox(
                  width: double.infinity,
                  height: AppSizes.buttonHeightLG,
                  child: ElevatedButton(
                    style: AppButtonStyles.primary,
                    onPressed: _isLoading ? null : _onSend,
                    child: _isLoading
                        ? SizedBox(
                            width: 22.w,
                            height: 22.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.white,
                            ),
                          )
                        : Text(
                            context.l10n.sendVerificationCode,
                            style: AppTextStyles.buttonLG.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                  ),
                ),

                SizedBox(height: 28.h),

                // ── Back to Sign In ───────────────────
                _BackToSignIn(onTap: () => context.pop()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// "← Back to Sign In" link
// ─────────────────────────────────────────────────────────────────────────────

class _BackToSignIn extends StatelessWidget {
  const _BackToSignIn({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.arrow_back_rounded, size: 16.sp, color: AppColors.primary),
          SizedBox(width: 6.w),
          Text(
            context.l10n.backToSignIn,
            style: AppTextStyles.bodyMD.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
