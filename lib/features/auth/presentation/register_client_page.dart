import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/theme/app_button_styles.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_text_styles.dart';
import '../../../shared/widgets/auth_form_widgets.dart';
import '../application/auth_controller.dart';
import '../data/models/auth_response.dart';

// ── Country list + ISO map ────────────────────────────────────────────────────

const _kCountries = [
  'Algeria',
  'Morocco',
  'Tunisia',
  'Libya',
  'Egypt',
  'France',
  'Spain',
  'Italy',
  'Germany',
  'Belgium',
  'Netherlands',
  'United Kingdom',
  'Sweden',
  'Other',
];

// ── Language auto-detection ───────────────────────────────────────────────────

/// Detects the device language and maps it to one of our 6 supported codes.
/// Falls back to 'en' if not in the supported set.
String _detectLanguage() {
  try {
    final locale = Platform.localeName; // e.g. 'fr_FR', 'de_DE'
    final lang = locale.split('_').first.toLowerCase();
    const supported = {'fr', 'en', 'de', 'es', 'it', 'se', 'sv'};
    if (!supported.contains(lang)) return 'en';
    // API uses 'se' for Swedish, but device may report 'sv'
    return lang == 'sv' ? 'se' : lang;
  } catch (_) {
    return 'en';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Page
// ─────────────────────────────────────────────────────────────────────────────

class RegisterClientPage extends ConsumerStatefulWidget {
  const RegisterClientPage({super.key});

  @override
  ConsumerState<RegisterClientPage> createState() => _RegisterClientPageState();
}

class _RegisterClientPageState extends ConsumerState<RegisterClientPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  String? _selectedCountry;
  bool _agreedToTerms = false;
  bool _obscurePass = true;

  PasswordStrength get _strength => PasswordStrength.check(_passwordCtrl.text);

  @override
  void initState() {
    super.initState();
    _passwordCtrl.addListener(() => setState(() {}));
  }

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
    if (!_agreedToTerms) return;

    final ctrl = ref.read(registerControllerProvider.notifier);
    ctrl.setEmail(_emailCtrl.text.trim().toLowerCase());
    ctrl.setPassword(_passwordCtrl.text);

    final req = RegisterRequest(
      email: _emailCtrl.text.trim().toLowerCase(),
      password: _passwordCtrl.text,
      role: AppConstants.apiRoleClient,
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      mobile: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
      country: kCountryCodeMap[_selectedCountry],
      language: _detectLanguage(),
    );

    final ok = await ctrl.register(req);
    if (!mounted) return;

    if (ok) {
      context.push(
        '${AppRoutes.verifyEmailCode}?email=${Uri.encodeComponent(_emailCtrl.text.trim())}',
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

                const AuthLogoBadge(svgAsset: 'assets/icons/app_logo.svg'),

                SizedBox(height: 24.h),

                Text(
                  context.l10n.createYourAccount,
                  style: AppTextStyles.displayMedium.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 8.h),

                Text(
                  context.l10n.joinCommunity,
                  style: AppTextStyles.bodyMD.copyWith(
                    color: AppColors.slate500,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 32.h),

                // ── First + Last Name ──────────────────────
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
                                v == null || v.trim().isEmpty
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
                                v == null || v.trim().isEmpty
                                ? context.l10n.required
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20.h),

                // ── Email ──────────────────────────────────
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

                // ── Country ────────────────────────────────
                AuthFieldLabel(label: context.l10n.countryLabel),
                SizedBox(height: 6.h),
                _CountryDropdown(
                  value: _selectedCountry,
                  onChanged: (v) => setState(() => _selectedCountry = v),
                ),

                SizedBox(height: 20.h),

                // ── Phone (optional) ───────────────────────
                AuthFieldLabel(label: context.l10n.phoneOptional),
                SizedBox(height: 6.h),
                AuthTextField(
                  controller: _phoneCtrl,
                  hint: '+33 6 12 34 56 78',
                  keyboardType: TextInputType.phone,
                ),
                Padding(
                  padding: EdgeInsets.only(top: 4.h, left: 4.w),
                  child: Text(
                    context.l10n.includeCountryCode,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.slate400,
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                // ── Password ───────────────────────────────
                AuthFieldLabel(label: context.l10n.passwordLabel),
                SizedBox(height: 6.h),
                _PasswordField(
                  controller: _passwordCtrl,
                  obscure: _obscurePass,
                  onToggle: () => setState(() => _obscurePass = !_obscurePass),
                  validator: (v) {
                    if (v == null || v.isEmpty) return context.l10n.passwordRequired;
                    if (!_strength.isValid) return _strength.errorMessage;
                    return null;
                  },
                ),
                if (_passwordCtrl.text.isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  _StrengthChecklist(strength: _strength),
                ],

                SizedBox(height: 24.h),

                // ── API error ──────────────────────────────
                if (state.errorMessage != null) ...[
                  _ErrorBanner(message: state.errorMessage!),
                  SizedBox(height: 12.h),
                ],

                // ── Terms ──────────────────────────────────
                _TermsRow(
                  value: _agreedToTerms,
                  onChanged: (v) => setState(() => _agreedToTerms = v ?? false),
                ),

                SizedBox(height: 28.h),

                // ── Submit ─────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: AppSizes.buttonHeightLG,
                  child: ElevatedButton(
                    style: (_agreedToTerms && !state.isLoading)
                        ? AppButtonStyles.primary
                        : AppButtonStyles.disabled,
                    onPressed: (_agreedToTerms && !state.isLoading)
                        ? _onSubmit
                        : null,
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
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.controller,
    required this.obscure,
    required this.onToggle,
    required this.validator,
  });
  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggle;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      textInputAction: TextInputAction.done,
      style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
      decoration: InputDecoration(
        hintText: context.l10n.createStrongPassword,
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
        contentPadding: EdgeInsets.symmetric(
          horizontal: 18.w,
          vertical: 16.h,
        ),
        suffixIcon: GestureDetector(
          onTap: onToggle,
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
      validator: validator,
    );
  }
}

class _CountryDropdown extends StatelessWidget {
  const _CountryDropdown({required this.value, required this.onChanged});
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      isExpanded: true,
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        color: AppColors.slate400,
        size: 22.sp,
      ),
      style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
      hint: Text(
        context.l10n.pleaseSelectCountry,
        style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
      ),
      decoration: InputDecoration(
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
      borderRadius: BorderRadius.circular(AppRadius.xl),
      dropdownColor: AppColors.white,
      validator: (v) => v == null ? context.l10n.pleaseSelectCountry : null,
      items: _kCountries.map((c) {
        return DropdownMenuItem(
          value: c,
          child: Text(
            c,
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
          ),
        );
      }).toList(),
    );
  }
}

class _TermsRow extends StatelessWidget {
  const _TermsRow({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 22.w,
          height: 22.w,
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5.r),
            ),
            side: BorderSide(color: AppColors.slate300, width: 1.5),
          ),
        ),
        SizedBox(width: 10.w),
        Flexible(
          child: Text.rich(
            TextSpan(
              style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate600),
              children: [
                TextSpan(text: context.l10n.iAgreeTo),
                TextSpan(
                  text: context.l10n.termsAndConditions,
                  style: AppTextStyles.bodyMD.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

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
          Icon(Icons.error_outline_rounded, size: 16.sp, color: AppColors.error),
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
          _Row(context.l10n.atLeast12Chars, strength.hasMinLength),
          _Row(context.l10n.oneUppercase, strength.hasUppercase),
          _Row(context.l10n.oneLowercase, strength.hasLowercase),
          _Row(context.l10n.oneNumber, strength.hasDigit),
          _Row(context.l10n.oneSpecialChar, strength.hasSpecial),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.ok);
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
            size: 13.sp,
            color: ok ? AppColors.success : AppColors.slate300,
          ),
          SizedBox(width: 7.w),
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
