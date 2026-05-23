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

/// Email verification page — used in three flows:
///
/// [role] = 'client'
///   Arrived after client registration.
///   On success: auto-login (credentials from registerController) → clientHome.
///
/// [role] = 'delivery'
///   Arrived after partner registration.
///   On success: auto-login (credentials from registerController) → kycUpload.
///
/// [role] = 'login'
///   Arrived because login returned 403 "account not verified".
///   On success: redirect to login with "Email verified!" snackbar.
///   (User re-enters password — we don't store it between sessions.)
class VerifyEmailCodePage extends ConsumerStatefulWidget {
  const VerifyEmailCodePage({
    super.key,
    required this.email,
    this.role = 'client',
  });

  final String email;
  final String role;

  @override
  ConsumerState<VerifyEmailCodePage> createState() =>
      _VerifyEmailCodePageState();
}

class _VerifyEmailCodePageState extends ConsumerState<VerifyEmailCodePage> {
  // 6 boxes for 6-digit token
  final List<TextEditingController> _ctrls =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _nodes = List.generate(6, (_) => FocusNode());

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    for (final c in _ctrls) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get _code => _ctrls.map((c) => c.text).join();

  void _onDigitChanged(int index, String value) {
    // Paste: distribute 6 digits from box 0
    if (value.length == 6 && index == 0) {
      for (var i = 0; i < 6; i++) {
        _ctrls[i].text = value[i];
      }
      _nodes[5].requestFocus();
      setState(() => _error = null);
      return;
    }
    if (value.length == 1 && index < 6) {
      _nodes[index + 1].requestFocus();
    }
    setState(() => _error = null);
  }

  void _onKeyBack(int index, RawKeyEvent event) {
    if (event is RawKeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _ctrls[index].text.isEmpty &&
        index > 0) {
      _nodes[index - 1].requestFocus();
    }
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

  Future<void> _onVerify() async {
    final code = _code;
    if (code.length < 6) {
      setState(() => _error = context.l10n.enter7DigitCode);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    // Call real verify-email API
    final verifyCtrl = ref.read(verifyEmailControllerProvider.notifier);
    verifyCtrl.setToken(code);
    final ok = await verifyCtrl.verify();

    if (!mounted) return;

    if (!ok) {
      final msg = ref.read(verifyEmailControllerProvider).errorMessage;
      setState(() {
        _loading = false;
        _error = msg ?? 'Invalid code. Please try again.';
      });
      return;
    }

    // ── Email verified — now handle navigation by role ──────────────────────

    if (widget.role == 'login') {
      // User came from 403 on login page.
      // Send them back to login with success message.
      setState(() => _loading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.emailVerifiedSignIn),
          backgroundColor: AppColors.success,
        ),
      );
      context.go(AppRoutes.login);
      return;
    }

    // For registration flows (client / delivery):
    // auto-login in background using credentials stored in registerController.
    final regState = ref.read(registerControllerProvider);
    final loginCtrl = ref.read(loginControllerProvider.notifier);
    loginCtrl.setEmail(regState.email);
    loginCtrl.setPassword(regState.password);
    final loginedRole = await loginCtrl.login();

    if (!mounted) return;
    setState(() => _loading = false);

    if (loginedRole == null) {
      // Auto-login failed for some reason — send to login to retry manually
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.emailVerifiedContinue),
          backgroundColor: AppColors.success,
        ),
      );
      context.go(AppRoutes.login);
      return;
    }

    // Route based on original registration role (not loginedRole,
    // in case server returns a different role string than expected)
    if (widget.role == 'delivery') {
      context.go(AppRoutes.kycUpload);
    } else if (widget.role == 'hub') {
      context.go(AppRoutes.hubDetails);
    } else {
      context.go(AppRoutes.clientHome);
    }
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

              // ── Icon ─────────────────────────────────
              Container(
                width: 72.w,
                height: 72.w,
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.mark_email_read_outlined,
                  size: 34.sp,
                  color: AppColors.primary,
                ),
              ),

              SizedBox(height: 24.h),

              Text(
                context.l10n.verifyYourEmail,
                style: AppTextStyles.displayMedium.copyWith(
                  color: AppColors.slate900,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 10.h),

              Text(
                context.l10n.weSent7DigitCode(_maskedEmail),
                style: AppTextStyles.bodyMD.copyWith(
                  color: AppColors.slate500,
                  height: 1.55,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 32.h),

              // ── 6 digit boxes ─────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (i) {
                  return SizedBox(
                    width: 46.w,
                    height: 52.h,
                    child: RawKeyboardListener(
                      focusNode: FocusNode(),
                      onKey: (e) => _onKeyBack(i, e),
                      child: TextFormField(
                        controller: _ctrls[i],
                        focusNode: _nodes[i],
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(i == 0 ? 6 : 1),
                        ],
                        style: AppTextStyles.labelLG.copyWith(
                          color: AppColors.slate900,
                          fontWeight: FontWeight.w700,
                        ),
                        onChanged: (v) => _onDigitChanged(i, v),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: _error != null
                              ? AppColors.error50
                              : AppColors.slate100,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            borderSide: _error != null
                                ? const BorderSide(color: AppColors.error)
                                : BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 2,
                            ),
                          ),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  );
                }),
              ),

              if (_error != null) ...[
                SizedBox(height: 12.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 14.sp,
                      color: AppColors.error,
                    ),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        _error!,
                        style: AppTextStyles.bodySM.copyWith(
                          color: AppColors.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ],

              SizedBox(height: 32.h),

              // ── Verify button ─────────────────────────
              SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeightLG,
                child: ElevatedButton(
                  style: AppButtonStyles.primary,
                  onPressed: _loading ? null : _onVerify,
                  child: _loading
                      ? SizedBox(
                          width: 22.w,
                          height: 22.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.white,
                          ),
                        )
                      : Text(
                          context.l10n.verifyAndContinue,
                          style: AppTextStyles.buttonLG.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                ),
              ),

              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }
}
