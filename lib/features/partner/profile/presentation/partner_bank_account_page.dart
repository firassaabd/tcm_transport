import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/l10n/l10n_extension.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Local field widgets
// ─────────────────────────────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTextStyles.labelLG.copyWith(
      color: AppColors.slate700,
      fontWeight: FontWeight.w500,
    ),
  );
}

class _IconField extends StatelessWidget {
  const _IconField({
    super.key,
    required this.controller,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.obscure = false,
  });
  final TextEditingController controller;
  final IconData icon;
  final TextInputType keyboardType;
  final bool obscure;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.slate100),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(width: 14.w),
          Container(
            width: 32.w,
            height: 32.w,
            decoration: BoxDecoration(
              color: AppColors.primary50,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16.sp, color: AppColors.primary),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              obscureText: obscure,
              style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 14.h),
              ),
            ),
          ),
          SizedBox(width: 14.w),
        ],
      ),
    );
  }
}

class PartnerBankAccountPage extends StatefulWidget {
  const PartnerBankAccountPage({super.key});

  @override
  State<PartnerBankAccountPage> createState() => _PartnerBankAccountPageState();
}

class _PartnerBankAccountPageState extends State<PartnerBankAccountPage> {
  final _bankNameCtrl = TextEditingController();
  final _holderCtrl = TextEditingController();
  final _ibanCtrl = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _bankNameCtrl.dispose();
    _holderCtrl.dispose();
    _ibanCtrl.dispose();
    super.dispose();
  }

  Future<void> _onUpdate() async {
    if (_bankNameCtrl.text.isEmpty ||
        _holderCtrl.text.isEmpty ||
        _ibanCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.fillRequiredFields)),
      );
      return;
    }
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.bankDetailsSubmitted)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 3,
        shadowColor: const Color(0x1A0F172A),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.slate800),
        ),
        title: Text(
          context.l10n.bankAccountDetails,
          style: AppTextStyles.headingSM.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePadding,
                vertical: 20.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Current bank ─────────────────────────
                  Text(
                    context.l10n.currentBankAccount,
                    style: AppTextStyles.labelLG.copyWith(
                      color: AppColors.slate700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  _CurrentBankCard(),

                  SizedBox(height: 24.h),

                  // ── Update form ───────────────────────────
                  Text(
                    context.l10n.updateBankInfo,
                    style: AppTextStyles.labelLG.copyWith(
                      color: AppColors.slate700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 16.h),

                  _FieldLabel(context.l10n.bankName),
                  SizedBox(height: 8.h),
                  _IconField(
                    controller: _bankNameCtrl,
                    icon: Icons.account_balance_outlined,
                  ),
                  SizedBox(height: 16.h),

                  _FieldLabel(context.l10n.accountHolderName),
                  SizedBox(height: 8.h),
                  _IconField(
                    controller: _holderCtrl,
                    icon: Icons.person_outline_rounded,
                  ),
                  SizedBox(height: 16.h),

                  _FieldLabel(context.l10n.ibanAccountNumber),
                  SizedBox(height: 8.h),
                  _IconField(
                    controller: _ibanCtrl,
                    icon: Icons.credit_card_rounded,
                    keyboardType: TextInputType.visiblePassword,
                  ),

                  SizedBox(height: 16.h),

                  // Important note
                  Container(
                    padding: EdgeInsets.all(14.w),
                    decoration: BoxDecoration(
                      color: AppColors.slate50,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.slate100),
                    ),
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: context.l10n.importantLabel,
                            style: AppTextStyles.bodySM.copyWith(
                              color: AppColors.slate800,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(
                            text: context.l10n.bankAccountVerificationNote,
                            style: AppTextStyles.bodySM.copyWith(
                              color: AppColors.slate600,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 80.h),
                ],
              ),
            ),
          ),

          // ── Sticky CTA ────────────────────────────────
          _UpdateBar(isLoading: _isSubmitting, onUpdate: _onUpdate),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Current bank card
// ─────────────────────────────────────────────────────────────────────────────

class _CurrentBankCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.slate100),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Encryption notice
          Padding(
            padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 10.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 14.sp,
                  color: AppColors.slate400,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    context.l10n.bankSecurityNote,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.slate500,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1, color: AppColors.slate100),

          // Bank name row
          _BankRow(
            icon: Icons.account_balance_outlined,
            label: context.l10n.bankNameLabel,
            value: 'Deutsche Bank AG',
          ),

          Divider(height: 1, color: AppColors.slate100, indent: 14.w),

          // Account holder row
          _BankRow(
            icon: Icons.person_outline_rounded,
            label: context.l10n.accountHolderLabel,
            value: 'Jean-Pierre Dubois',
          ),

          Divider(height: 1, color: AppColors.slate100, indent: 14.w),

          // Account number row
          _BankRow(
            icon: Icons.credit_card_rounded,
            label: context.l10n.accountNumberLabel,
            value: 'DE**  ****  ****  ****  **4589',
            mono: true,
          ),

          Divider(height: 1, color: AppColors.slate100),

          // Verification status
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.verificationStatus,
                  style: AppTextStyles.bodySM.copyWith(
                    color: AppColors.slate500,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: AppColors.success.withOpacity(0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 12.sp,
                        color: AppColors.success,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        context.l10n.verifiedStatus,
                        style: AppTextStyles.labelSM.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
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

class _BankRow extends StatelessWidget {
  const _BankRow({
    required this.icon,
    required this.label,
    required this.value,
    this.mono = false,
  });
  final IconData icon;
  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: AppColors.primary50,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17.sp, color: AppColors.primary),
          ),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.slate400,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: mono
                    ? AppTextStyles.labelLG.copyWith(
                        color: AppColors.slate900,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'monospace',
                        letterSpacing: 1,
                      )
                    : AppTextStyles.labelLG.copyWith(
                        color: AppColors.slate900,
                        fontWeight: FontWeight.w700,
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UpdateBar extends StatelessWidget {
  const _UpdateBar({required this.isLoading, required this.onUpdate});
  final bool isLoading;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        12.h,
        AppSpacing.pagePadding,
        12.h + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.slate100)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: AppSizes.buttonHeightLG,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          onPressed: isLoading ? null : onUpdate,
          child: isLoading
              ? const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.white,
                )
              : Text(
                  context.l10n.updateBankDetails,
                  style: AppTextStyles.buttonLG.copyWith(
                    color: AppColors.white,
                  ),
                ),
        ),
      ),
    );
  }
}
