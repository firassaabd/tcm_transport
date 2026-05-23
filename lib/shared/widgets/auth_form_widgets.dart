import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constants/app_spacing.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Logo badge — TAMTRAK icon on dark background
// Used on: login, register (client + delivery), forgot password
// ─────────────────────────────────────────────────────────────────────────────

class AuthLogoBadge extends StatelessWidget {
  const AuthLogoBadge({super.key, required this.svgAsset});
  // svgAsset kept for API compat but ignored — always shows real brand icon
  final String svgAsset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90.w,
      height: 90.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.12),
            blurRadius: 25,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: const Color(0xFF10B981).withOpacity(0.12),
            blurRadius: 30,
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

// ─────────────────────────────────────────────────────────────────────────────
// Field label
// ─────────────────────────────────────────────────────────────────────────────

class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel({super.key, required this.label});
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

// ─────────────────────────────────────────────────────────────────────────────
// Shared InputDecoration factory
// ─────────────────────────────────────────────────────────────────────────────

InputDecoration authInputDecoration({
  required String hint,
  Widget? suffixIcon,
}) {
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
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      borderSide: const BorderSide(color: AppColors.error),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      borderSide: const BorderSide(color: AppColors.error, width: 1.5),
    ),
    contentPadding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
    suffixIcon: suffixIcon,
    suffixIconConstraints: suffixIcon != null ? const BoxConstraints() : null,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Standard text field (name, email, phone, etc.)
// ─────────────────────────────────────────────────────────────────────────────

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.validator,
    this.autocorrect = false,
    this.textCapitalization = TextCapitalization.none, // ✅ NEW
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final FormFieldValidator<String>? validator;
  final bool autocorrect;
  final TextCapitalization textCapitalization; // ✅ NEW

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autocorrect: autocorrect,
      textCapitalization: textCapitalization, // ✅ APPLY
      style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
      decoration: authInputDecoration(hint: hint),
      validator: validator,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Password field with visibility toggle
// ─────────────────────────────────────────────────────────────────────────────

class AuthPasswordField extends StatefulWidget {
  const AuthPasswordField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
    this.textInputAction = TextInputAction.next,
    this.validator,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;
  final FormFieldValidator<String>? validator;

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      onChanged: widget.onChanged,
      obscureText: _obscure,
      textInputAction: widget.textInputAction,
      style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
      decoration: authInputDecoration(
        hint: widget.hint,
        suffixIcon: GestureDetector(
          onTap: () => setState(() => _obscure = !_obscure),
          child: Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: Icon(
              _obscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: AppColors.slate400,
              size: 20.sp,
            ),
          ),
        ),
      ),
      validator: widget.validator,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hint text shown below a field (e.g. "At least 6 characters")
// ─────────────────────────────────────────────────────────────────────────────

class AuthFieldHint extends StatelessWidget {
  const AuthFieldHint({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(top: 4.h, left: 4.w),
        child: Text(
          text,
          style: AppTextStyles.caption.copyWith(color: AppColors.slate500),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Inline error banner (API errors)
// ─────────────────────────────────────────────────────────────────────────────

class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.message});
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

// ─────────────────────────────────────────────────────────────────────────────
// "─── or ───" divider
// ─────────────────────────────────────────────────────────────────────────────

class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.slate200)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Text(
            'or',
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.slate200)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// "Already have an account? Sign in" footer
// ─────────────────────────────────────────────────────────────────────────────

class AuthSignInFooter extends StatelessWidget {
  const AuthSignInFooter({super.key, required this.onSignIn});
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
        ),
        GestureDetector(
          onTap: onSignIn,
          child: Text(
            'Sign in',
            style: AppTextStyles.bodyMD.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Info banner (e.g. delivery partner review notice)
// ─────────────────────────────────────────────────────────────────────────────

class AuthInfoBanner extends StatelessWidget {
  const AuthInfoBanner({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.primary100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18.sp,
            color: AppColors.primary,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySM.copyWith(
                color: AppColors.primary700,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
