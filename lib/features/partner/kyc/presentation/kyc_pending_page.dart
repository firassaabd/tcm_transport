import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../data/models/kyc_document_model.dart';
import 'widgets/submitted_docs_sheet.dart';

/// KYC Pending — shown after delivery partner uploads documents.
///
/// Passed via extra: the list of submitted [KycDocument] objects.
/// If no extra is provided, builds a demo list for display purposes.
class KycPendingPage extends StatelessWidget {
  const KycPendingPage({super.key, this.submittedDocs});

  final List<KycDocument>? submittedDocs;

  // Build a realistic demo list if nothing was passed
  List<KycDocument> get _docs {
    if (submittedDocs != null) return submittedDocs!;
    final demo = buildKycDocuments();
    demo[0] = demo[0].copyWith(pickedFileName: 'passport_scan.jpg');
    demo[1] = demo[1].copyWith(pickedFileName: 'driver_license.pdf');
    return demo;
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

              // ── Illustration ─────────────────────
              _KycIllustration(),

              SizedBox(height: 20.h),

              // ── Pending Review badge ──────────────
              _PendingBadge(),

              SizedBox(height: 24.h),

              // ── Title ─────────────────────────────
              Text(
                'Verification in\nProgress',
                style: AppTextStyles.displayMedium.copyWith(
                  color: AppColors.slate900,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 16.h),

              // ── Body text ─────────────────────────
              Text(
                'Your documents are being reviewed.\nYou will be notified once your\naccount is approved.',
                style: AppTextStyles.bodyMD.copyWith(
                  color: AppColors.slate500,
                  height: 1.65,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 36.h),

              // ── What happens next ─────────────────
              _WhatNextCard(),

              SizedBox(height: 32.h),

              // ── View Submitted Docs ───────────────
              _ViewDocsButton(
                onTap: () => SubmittedDocsBottomSheet.show(context, _docs),
              ),

              SizedBox(height: 24.h),

              // ── Contact Support ───────────────────
              _ContactSupport(),

              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Illustration — stacked rounded image with gradient overlay
// ─────────────────────────────────────────────────────────────────────────────

class _KycIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220.w,
      height: 180.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        gradient: const LinearGradient(
          colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background document icon
          Positioned(
            bottom: 16.h,
            right: 20.w,
            child: Icon(
              Icons.description_outlined,
              size: 64.sp,
              color: AppColors.primary.withOpacity(0.10),
            ),
          ),
          // Main icon
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72.w,
                height: 72.w,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.fact_check_outlined,
                  size: 36.sp,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: 14.h),
              // Animated scanning line
              _ScanLine(),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScanLine extends StatefulWidget {
  @override
  State<_ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<_ScanLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: Container(
        width: 80.w,
        height: 2.5.h,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(100),
          boxShadow: [
            BoxShadow(color: AppColors.primary.withOpacity(0.5), blurRadius: 6),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// "Pending Review" amber badge
// ─────────────────────────────────────────────────────────────────────────────

class _PendingBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.12),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.warning.withOpacity(0.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.access_time_rounded,
            size: 15.sp,
            color: AppColors.warning,
          ),
          SizedBox(width: 6.w),
          Text(
            'Pending Review',
            style: AppTextStyles.labelLG.copyWith(
              color: AppColors.warning,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// "What happens next?" info card
// ─────────────────────────────────────────────────────────────────────────────

class _WhatNextCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const steps = [
      'Our team will review your submitted documents',
      'This process typically takes 24-48 hours',
      "You'll receive an email and SMS notification",
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.slate50,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.description_outlined,
                size: 20.sp,
                color: AppColors.primary,
              ),
              SizedBox(width: 10.w),
              Text(
                'What happens next?',
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.slate900,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          ...steps.map(
            (step) => Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 6.h),
                    child: Container(
                      width: 7.w,
                      height: 7.w,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      step,
                      style: AppTextStyles.bodyMD.copyWith(
                        color: AppColors.slate600,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// View Submitted Documents button
// ─────────────────────────────────────────────────────────────────────────────

class _ViewDocsButton extends StatelessWidget {
  const _ViewDocsButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeightLG,
      child: OutlinedButton.icon(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.slate200, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          backgroundColor: AppColors.slate50,
        ),
        icon: Icon(
          Icons.folder_copy_outlined,
          size: 18.sp,
          color: AppColors.slate700,
        ),
        label: Text(
          'View Submitted Documents',
          style: AppTextStyles.buttonLG.copyWith(color: AppColors.slate700),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// "Need help? Contact Support" footer
// ─────────────────────────────────────────────────────────────────────────────

class _ContactSupport extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Need help? ',
          style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
        ),
        GestureDetector(
          onTap: () => context.push(
            AppRoutes.paymentWebView,
            extra: 'https://tamtrak.com/contact/',
          ),
          child: Text(
            'Contact Support',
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
