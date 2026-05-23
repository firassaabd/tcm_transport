import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/theme/app_button_styles.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/widgets/auth_form_widgets.dart';
import '../application/auth_controller.dart';

/// This page handles two flows based on [otpContext]:
///
/// ── 'reset' (Forgot Password) ──────────────────────────────────────────────
///   User receives an email with a reset link containing a UUID token.
///   We ask them to paste that token into a text field.
///   Submits → POST /auth/reset-password + new password.
///   On success → navigate to login.
///
/// ── 'register' (Email Verification) ────────────────────────────────────────
///   User receives an email with a verify link containing a UUID token.
///   We ask them to paste that token into a text field.
///   Submits → GET /auth/verify-email?token=...
///   On success → navigate to login (they can now sign in).
///   NOTE: If user skips verification, they can still access the app once
///   the server allows it (graceful degradation).
class VerifyOtpPage extends ConsumerStatefulWidget {
  const VerifyOtpPage({
    super.key,
    required this.email,
    required this.otpContext,
  });

  final String email;

  /// 'reset' | 'register'
  final String otpContext;

  @override
  ConsumerState<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends ConsumerState<VerifyOtpPage> {
  final _tokenCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  bool get _isReset => widget.otpContext == 'reset';
  bool get _isRegister => widget.otpContext == 'register';

  @override
  void dispose() {
    _tokenCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  String get _maskedEmail {
    final email = widget.email;
    if (email.contains('@')) {
      final parts = email.split('@');
      final name = parts[0];
      final domain = parts[1];
      if (name.length <= 3) return email;
      return '${name.substring(0, 3)}***@$domain';
    }
    return email;
  }

  // ── Reset password submit ──────────────────────────

  Future<void> _onResetSubmit() async {
    final token = _tokenCtrl.text.trim();
    final pass = _newPassCtrl.text;
    final conf = _confirmPassCtrl.text;

    if (token.isEmpty) {
      _showError(context.l10n.pleaseEnterResetToken);
      return;
    }
    final strength = PasswordStrength.check(pass);
    if (!strength.isValid) {
      _showError(strength.errorMessage ?? context.l10n.invalidPassword);
      return;
    }
    if (pass != conf) {
      _showError(context.l10n.passwordsDoNotMatch);
      return;
    }

    final ctrl = ref.read(resetPasswordControllerProvider.notifier);
    ctrl.setToken(token);
    ctrl.setPassword(pass);
    ctrl.setConfirmPassword(conf);

    final ok = await ctrl.submit();
    if (!mounted) return;
    if (ok) {
      _showSuccess(
        context.l10n.resetPasswordSuccess,
        onDismiss: () => context.go(AppRoutes.login),
      );
    } else {
      final err = ref.read(resetPasswordControllerProvider).errorMessage;
      _showError(err ?? context.l10n.failedResetPassword);
    }
  }

  // ── Email verify submit ────────────────────────────

  Future<void> _onVerifySubmit() async {
    final token = _tokenCtrl.text.trim();
    if (token.isEmpty) {
      _showError(context.l10n.pleaseEnterVerifyToken);
      return;
    }

    final ctrl = ref.read(verifyEmailControllerProvider.notifier);
    ctrl.setToken(token);

    final ok = await ctrl.verify();
    if (!mounted) return;
    if (ok) {
      _showSuccess(
        context.l10n.emailVerifiedSignIn,
        onDismiss: () => context.go(AppRoutes.login),
      );
    } else {
      final err = ref.read(verifyEmailControllerProvider).errorMessage;
      if (err != null) {
        _showError(err);
      }
      // Graceful degradation: even if verification fails,
      // user can navigate to login and try signing in
    }
  }

  // ── Skip verification (register context only) ─────

  void _onSkip() {
    context.go(AppRoutes.login);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccess(String msg, {required VoidCallback onDismiss}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: AppColors.success,
              size: 24.sp,
            ),
            SizedBox(width: 10.w),
            Text(
              context.l10n.successTitle,
              style: AppTextStyles.headingSM.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          msg,
          style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate600),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              onDismiss();
            },
            child: Text(
              context.l10n.goToSignIn,
              style: AppTextStyles.buttonMD.copyWith(color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  bool get _isLoading {
    if (_isReset) return ref.watch(resetPasswordControllerProvider).isLoading;
    if (_isRegister) return ref.watch(verifyEmailControllerProvider).isLoading;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 48.h),

              const AuthLogoBadge(svgAsset: 'assets/icons/app_logo.svg'),

              SizedBox(height: 28.h),

              // ── Title ────────────────────────────────
              Text(
                _isReset ? context.l10n.resetPasswordTitle : context.l10n.verifyYourEmail,
                style: AppTextStyles.displayMedium.copyWith(
                  color: AppColors.slate900,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 12.h),

              Text(
                _isReset
                    ? 'Check your email at $_maskedEmail for a reset link and copy the token.'
                    : 'We sent a verification link to $_maskedEmail.\nCopy the token from the link.',
                style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 28.h),

              // ── How to find token hint ────────────────
              _TokenHintBanner(isReset: _isReset),

              SizedBox(height: 24.h),

              // ── Token field ───────────────────────────
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _isReset ? context.l10n.resetTokenLabel : context.l10n.verifyTokenLabel,
                  style: AppTextStyles.labelLG.copyWith(
                    color: AppColors.slate700,
                  ),
                ),
              ),
              SizedBox(height: 6.h),
              TextField(
                controller: _tokenCtrl,
                style: AppTextStyles.bodyMD.copyWith(
                  color: AppColors.slate900,
                  fontFamily: 'monospace',
                  fontSize: 13.sp,
                ),
                decoration: InputDecoration(
                  hintText: context.l10n.tokenPastePlaceholder,
                  hintStyle: AppTextStyles.bodySM.copyWith(
                    color: AppColors.slate400,
                  ),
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
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 18.w,
                    vertical: 14.h,
                  ),
                  suffixIcon: IconButton(
                    onPressed: () async {
                      final data = await Clipboard.getData('text/plain');
                      if (data?.text != null) {
                        _tokenCtrl.text = data!.text!.trim();
                      }
                    },
                    icon: Icon(
                      Icons.content_paste_rounded,
                      size: 18.sp,
                      color: AppColors.slate400,
                    ),
                    tooltip: context.l10n.pasteFromClipboard,
                  ),
                ),
              ),

              // ── New password fields (reset context) ───
              if (_isReset) ...[
                SizedBox(height: 20.h),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    context.l10n.newPasswordLabel,
                    style: AppTextStyles.labelLG.copyWith(
                      color: AppColors.slate700,
                    ),
                  ),
                ),
                SizedBox(height: 6.h),
                // Password + strength
                _PasswordWithStrength(
                  controller: _newPassCtrl,
                  obscure: _obscurePass,
                  onToggle: () => setState(() => _obscurePass = !_obscurePass),
                ),

                SizedBox(height: 16.h),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    context.l10n.confirmNewPasswordLabel,
                    style: AppTextStyles.labelLG.copyWith(
                      color: AppColors.slate700,
                    ),
                  ),
                ),
                SizedBox(height: 6.h),
                TextField(
                  controller: _confirmPassCtrl,
                  obscureText: _obscureConfirm,
                  style: AppTextStyles.bodyMD.copyWith(
                    color: AppColors.slate900,
                  ),
                  decoration: _fieldDecoration(
                    hint: context.l10n.confirmNewPasswordHint,
                    suffix: IconButton(
                      onPressed: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                      icon: Icon(
                        _obscureConfirm
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20.sp,
                        color: AppColors.slate400,
                      ),
                    ),
                  ),
                ),
              ],

              SizedBox(height: 28.h),

              // ── Submit button ─────────────────────────
              SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeightLG,
                child: ElevatedButton.icon(
                  style: AppButtonStyles.primary,
                  onPressed: _isLoading
                      ? null
                      : (_isReset ? _onResetSubmit : _onVerifySubmit),
                  icon: _isLoading
                      ? SizedBox(
                          width: 20.w,
                          height: 20.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.white,
                          ),
                        )
                      : Icon(
                          Icons.check_circle_outline_rounded,
                          size: 20.sp,
                          color: AppColors.white,
                        ),
                  label: Text(
                    _isReset ? context.l10n.resetPasswordTitle : context.l10n.verifyEmailButton,
                    style: AppTextStyles.buttonLG.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 20.h),

              // ── Skip (register context) ───────────────
              if (_isRegister)
                GestureDetector(
                  onTap: _onSkip,
                  child: Text(
                    context.l10n.skipVerifyLater,
                    style: AppTextStyles.bodyMD.copyWith(
                      color: AppColors.slate400,
                    ),
                  ),
                ),

              // ── Back (reset context) ──────────────────
              if (_isReset)
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.arrow_back_rounded,
                        size: 15.sp,
                        color: AppColors.slate400,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        context.l10n.useDifferentEmail,
                        style: AppTextStyles.bodyMD.copyWith(
                          color: AppColors.slate500,
                        ),
                      ),
                    ],
                  ),
                ),

              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({required String hint, Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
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
      contentPadding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
      suffixIcon: suffix,
      suffixIconConstraints: const BoxConstraints(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Token hint banner — explains where to find the token
// ─────────────────────────────────────────────────────────────────────────────

class _TokenHintBanner extends StatelessWidget {
  const _TokenHintBanner({required this.isReset});
  final bool isReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.primary100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16.sp,
            color: AppColors.primary,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.howToFindToken,
                  style: AppTextStyles.labelMD.copyWith(
                    color: AppColors.primary700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  isReset
                      ? 'Open the reset link from your email. The token is the long code '
                            'in the URL after "?token=". Copy and paste it above.'
                      : 'Open the verification link from your email. The token is the long '
                            'code in the URL after "?token=". Copy and paste it above.',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary700,
                    height: 1.5,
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

// ─────────────────────────────────────────────────────────────────────────────
// Password field with real-time strength indicator
// ─────────────────────────────────────────────────────────────────────────────

class _PasswordWithStrength extends StatefulWidget {
  const _PasswordWithStrength({
    required this.controller,
    required this.obscure,
    required this.onToggle,
  });

  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggle;

  @override
  State<_PasswordWithStrength> createState() => _PasswordWithStrengthState();
}

class _PasswordWithStrengthState extends State<_PasswordWithStrength> {
  PasswordStrength _strength = PasswordStrength.check('');

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  void _onChanged() {
    setState(() {
      _strength = PasswordStrength.check(widget.controller.text);
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: widget.controller,
          obscureText: widget.obscure,
          style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
          decoration: InputDecoration(
            hintText: 'Create a strong password',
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
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 18.w,
              vertical: 16.h,
            ),
            suffixIcon: GestureDetector(
              onTap: widget.onToggle,
              child: Padding(
                padding: EdgeInsets.only(right: 16.w),
                child: Icon(
                  widget.obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.slate400,
                  size: 20.sp,
                ),
              ),
            ),
            suffixIconConstraints: const BoxConstraints(),
          ),
        ),

        // Strength checklist (only show once user starts typing)
        if (widget.controller.text.isNotEmpty) ...[
          SizedBox(height: 10.h),
          _StrengthChecklist(strength: _strength),
        ],
      ],
    );
  }
}

class _StrengthChecklist extends StatelessWidget {
  const _StrengthChecklist({required this.strength});
  final PasswordStrength strength;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColors.slate50,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        children: [
          _CheckRow('At least 12 characters', strength.hasMinLength),
          _CheckRow('One uppercase letter (A–Z)', strength.hasUppercase),
          _CheckRow('One lowercase letter (a–z)', strength.hasLowercase),
          _CheckRow('One number (0–9)', strength.hasDigit),
          _CheckRow('One special character (!@#\$...)', strength.hasSpecial),
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow(this.label, this.ok);
  final String label;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        children: [
          Icon(
            ok
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 14.sp,
            color: ok ? AppColors.success : AppColors.slate300,
          ),
          SizedBox(width: 8.w),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: ok ? AppColors.success : AppColors.slate500,
            ),
          ),
        ],
      ),
    );
  }
}
