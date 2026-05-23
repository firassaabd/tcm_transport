import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/theme/app_button_styles.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../shared/widgets/auth_form_widgets.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../auth/data/models/auth_response.dart';

class HubSignupPage extends ConsumerStatefulWidget {
  const HubSignupPage({super.key});

  @override
  ConsumerState<HubSignupPage> createState() => _HubSignupPageState();
}

class _HubSignupPageState extends ConsumerState<HubSignupPage> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final ctrl = ref.read(registerControllerProvider.notifier);
    ctrl.setEmail(_emailCtrl.text.trim().toLowerCase());
    ctrl.setPassword(_passwordCtrl.text);

    final req = RegisterRequest(
      email: _emailCtrl.text.trim().toLowerCase(),
      password: _passwordCtrl.text,
      role: AppConstants.apiRoleHub,
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      mobile: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
    );

    final ok = await ctrl.register(req);
    if (!mounted) return;

    if (ok) {
      context.push(
        '${AppRoutes.verifyEmailCode}'
        '?email=${Uri.encodeComponent(_emailCtrl.text.trim())}'
        '&role=${AppConstants.roleHub}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(registerControllerProvider);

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
                SizedBox(height: 40.h),

                // ── Logo badge ─────────────────────────────────
                const AuthLogoBadge(svgAsset: 'assets/icons/app_logo.svg'),

                SizedBox(height: 24.h),

                // ── Title ──────────────────────────────────────
                Text(
                  context.l10n.hubSignupTitle,
                  style: AppTextStyles.displayMedium.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 8.h),

                // ── Subtitle ───────────────────────────────────
                Text(
                  context.l10n.hubSignupSubtitle,
                  style: AppTextStyles.bodyMD.copyWith(
                    color: AppColors.slate500,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 32.h),

                // ── First + Last Name ──────────────────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AuthFieldLabel(label: context.l10n.firstName),
                          SizedBox(height: 6.h),
                          AuthTextField(
                            controller: _firstNameCtrl,
                            hint: context.l10n.firstName,
                            textCapitalization: TextCapitalization.words,
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? context.l10n.required
                                    : null,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AuthFieldLabel(label: context.l10n.lastName),
                          SizedBox(height: 6.h),
                          AuthTextField(
                            controller: _lastNameCtrl,
                            hint: context.l10n.lastName,
                            textCapitalization: TextCapitalization.words,
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? context.l10n.required
                                    : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20.h),

                // ── Email ──────────────────────────────────────
                AuthFieldLabel(label: context.l10n.emailAddress),
                SizedBox(height: 6.h),
                AuthTextField(
                  controller: _emailCtrl,
                  hint: context.l10n.emailAddress,
                  keyboardType: TextInputType.emailAddress,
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

                SizedBox(height: 20.h),

                // ── Phone ──────────────────────────────────────
                AuthFieldLabel(label: context.l10n.phoneNumberLabel),
                SizedBox(height: 6.h),
                AuthTextField(
                  controller: _phoneCtrl,
                  hint: '+213 6XX XXX XXX',
                  keyboardType: TextInputType.phone,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty)
                          ? context.l10n.required
                          : null,
                ),

                SizedBox(height: 20.h),

                // ── Password ───────────────────────────────────
                AuthFieldLabel(label: context.l10n.passwordLabel),
                SizedBox(height: 6.h),
                AuthPasswordField(
                  controller: _passwordCtrl,
                  hint: context.l10n.passwordHint,
                  textInputAction: TextInputAction.done,
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return context.l10n.passwordRequired;
                    }
                    if (v.length < 8) return context.l10n.passwordRequired;
                    return null;
                  },
                ),
                Padding(
                  padding: EdgeInsets.only(top: 6.h, left: 4.w),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'At least 8 characters',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.slate400,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 24.h),

                // ── API error banner ───────────────────────────
                if (state.errorMessage != null) ...[
                  _ErrorBanner(message: state.errorMessage!),
                  SizedBox(height: 12.h),
                ],

                // ── Submit button ──────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: AppSizes.buttonHeightLG,
                  child: ElevatedButton(
                    style: state.isLoading
                        ? AppButtonStyles.disabled
                        : AppButtonStyles.primary,
                    onPressed: state.isLoading ? null : _onSubmit,
                    child: state.isLoading
                        ? SizedBox(
                            width: 22.w,
                            height: 22.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.white,
                            ),
                          )
                        : Text(
                            context.l10n.createAccount,
                            style: AppTextStyles.buttonLG.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                  ),
                ),

                SizedBox(height: 24.h),

                // ── Sign in footer ─────────────────────────────
                AuthSignInFooter(onSignIn: () => context.go(AppRoutes.login)),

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
// Error banner
// ─────────────────────────────────────────────────────────────────────────────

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
