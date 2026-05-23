import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/features/partner/profile/application/partner_status_provider.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';
import '../../../../core/l10n/l10n_extension.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Document model
// ─────────────────────────────────────────────────────────────────────────────

class _KycDoc {
  _KycDoc({
    required this.id,
    required this.label,
    required this.hint,
    required this.icon,
    this.localPath, // null = not yet replaced; non-null = new file chosen
  });

  final String id;
  final String label;
  final String hint;
  final IconData icon;
  String? localPath;

  // All docs are already submitted in this mock (verified state)
  bool get isSubmitted => true;
}

// ─────────────────────────────────────────────────────────────────────────────
// Page
// ─────────────────────────────────────────────────────────────────────────────

class PartnerKycDocumentsPage extends ConsumerStatefulWidget {
  const PartnerKycDocumentsPage({super.key});

  @override
  ConsumerState<PartnerKycDocumentsPage> createState() =>
      _PartnerKycDocumentsPageState();
}

class _PartnerKycDocumentsPageState
    extends ConsumerState<PartnerKycDocumentsPage> {
  final _picker = ImagePicker();

  late final List<_KycDoc> _docs = [
    _KycDoc(
      id: 'id_passport',
      label: 'ID Card or Passport',
      hint: 'Required',
      icon: Icons.badge_outlined,
    ),
    _KycDoc(
      id: 'driver_license_or_kbis',
      label: 'Driver License or KBIS',
      hint: 'Required • Driver license or company registration',
      icon: Icons.drive_eta_outlined,
    ),
    _KycDoc(
      id: 'vehicle_registration',
      label: 'Vehicle Registration',
      hint: 'Required',
      icon: Icons.directions_car_outlined,
    ),
    _KycDoc(
      id: 'rc_pro',
      label: 'RC Pro / Assurance Équivalente',
      hint: 'Required • Professional liability insurance',
      icon: Icons.shield_outlined,
    ),
  ];

  Future<void> _replace(_KycDoc doc) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _SourceSheet(),
    );
    if (source == null || !mounted) return;
    final file = await _picker.pickImage(source: source, imageQuality: 85);
    if (file == null || !mounted) return;
    setState(() => doc.localPath = file.path);

    // Update partner KYC status → triggers blocking across app
    ref.read(partnerStatusProvider.notifier).onDocumentReplaced();

    // Inform the partner of what will be blocked
    if (mounted) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          title: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: AppColors.warning,
                size: 22.sp,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  'Document Under Review',
                  style: AppTextStyles.headingSM.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your document has been submitted and is now under admin review.',
                style: AppTextStyles.bodyMD.copyWith(
                  color: AppColors.slate700,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                'While under review:',
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.slate900,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8.h),
              _ReviewBullet(
                icon: Icons.block_rounded,
                color: AppColors.error,
                text: 'Creating or managing routes is disabled',
              ),
              _ReviewBullet(
                icon: Icons.block_rounded,
                color: AppColors.error,
                text: 'Payout requests are disabled',
              ),
              _ReviewBullet(
                icon: Icons.check_circle_outline_rounded,
                color: AppColors.success,
                text: 'Active deliveries can still be completed',
              ),
              SizedBox(height: 8.h),
              Text(
                'Access will be restored once admin approves your documents '
                '(typically within 1–2 business days).',
                style: AppTextStyles.bodySM.copyWith(
                  color: AppColors.slate400,
                  height: 1.5,
                ),
              ),
            ],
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
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Understood',
                style: AppTextStyles.buttonMD.copyWith(color: AppColors.white),
              ),
            ),
          ],
        ),
      );
    }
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
          'Verification & Documents',
          style: AppTextStyles.headingSM.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.pagePadding,
          vertical: 16.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── KYC status banner ─────────────────────
            Consumer(
              builder: (_, ref, __) {
                final status = ref.watch(partnerStatusProvider);
                if (status == KycStatus.approved) {
                  return _ApprovalBanner();
                }
                return _ReviewBanner(isRejected: status == KycStatus.rejected);
              },
            ),

            SizedBox(height: 24.h),

            // ── Section label ─────────────────────────
            Text(
              context.l10n.requiredDocuments,
              style: AppTextStyles.bodySM.copyWith(
                color: AppColors.slate500,
                fontWeight: FontWeight.w600,
              ),
            ),

            SizedBox(height: 12.h),

            // ── Document cards ────────────────────────
            ..._docs.map(
              (doc) => Padding(
                padding: EdgeInsets.only(bottom: 14.h),
                child: _DocCard(doc: doc, onReplace: () => _replace(doc)),
              ),
            ),

            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Review / Rejected banner
// ─────────────────────────────────────────────────────────────────────────────

class _ReviewBanner extends StatelessWidget {
  const _ReviewBanner({required this.isRejected});
  final bool isRejected;

  @override
  Widget build(BuildContext context) {
    final color = isRejected ? AppColors.error : AppColors.warning;
    final bgColor = isRejected
        ? AppColors.error.withOpacity(0.08)
        : AppColors.warning.withOpacity(0.08);
    final borderColor = isRejected
        ? AppColors.error.withOpacity(0.25)
        : AppColors.warning.withOpacity(0.25);
    final icon = isRejected ? Icons.cancel_outlined : Icons.pending_outlined;
    final title = isRejected ? context.l10n.documentsRejected : 'Under Review';
    final body = isRejected
        ? 'Your documents were rejected. Please re-upload valid documents to restore access.'
        : 'Your new documents are being reviewed by our team. Route management and payouts are temporarily disabled.';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20.sp, color: color),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.labelLG.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  body,
                  style: AppTextStyles.bodySM.copyWith(
                    color: color,
                    height: 1.45,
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

class _ReviewBullet extends StatelessWidget {
  const _ReviewBullet({
    required this.icon,
    required this.color,
    required this.text,
  });
  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15.sp, color: color),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodySM.copyWith(
                color: AppColors.slate600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Approval banner
// ─────────────────────────────────────────────────────────────────────────────

class _ApprovalBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.success.withOpacity(0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle_outline_rounded,
              size: 18.sp,
              color: AppColors.success,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verification Approved',
                  style: AppTextStyles.labelLG.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Your account has been verified and approved. '
                  'You can now accept deliveries.',
                  style: AppTextStyles.bodySM.copyWith(
                    color: AppColors.success,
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
// Document card
// ─────────────────────────────────────────────────────────────────────────────

class _DocCard extends StatelessWidget {
  const _DocCard({required this.doc, required this.onReplace});
  final _KycDoc doc;
  final VoidCallback onReplace;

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
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ─────────────────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 10.h),
            child: Row(
              children: [
                Container(
                  width: 34.w,
                  height: 34.w,
                  decoration: BoxDecoration(
                    color: AppColors.primary50,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(doc.icon, size: 16.sp, color: AppColors.primary),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc.label,
                        style: AppTextStyles.labelLG.copyWith(
                          color: AppColors.slate900,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        doc.hint,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.slate400,
                        ),
                      ),
                    ],
                  ),
                ),
                // Submitted badge
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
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
                        size: 11.sp,
                        color: AppColors.success,
                      ),
                      SizedBox(width: 3.w),
                      Text(
                        'Submitted',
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

          // ── Document image preview ─────────────────
          _DocImagePreview(localPath: doc.localPath, docId: doc.id),

          // ── Replace button ─────────────────────────
          Padding(
            padding: EdgeInsets.all(14.w),
            child: SizedBox(
              width: double.infinity,
              height: 44.h,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.slate200),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                ),
                onPressed: onReplace,
                icon: Icon(
                  Icons.upload_rounded,
                  size: 16.sp,
                  color: AppColors.slate600,
                ),
                label: Text(
                  'Replace Document',
                  style: AppTextStyles.buttonMD.copyWith(
                    color: AppColors.slate700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Document image preview — gradient placeholder per doc type
// Phase 2: replace with CachedNetworkImage from API
// ─────────────────────────────────────────────────────────────────────────────

class _DocImagePreview extends StatelessWidget {
  const _DocImagePreview({required this.localPath, required this.docId});
  final String? localPath;
  final String docId;

  // Each doc has a distinct gradient so they look different
  List<Color> get _gradientColors => switch (docId) {
    'id_passport' => [const Color(0xFF667EEA), const Color(0xFF764BA2)],
    'driver_license_or_kbis' => [
      const Color(0xFF2D6A4F),
      const Color(0xFF40916C),
    ],
    'vehicle_registration' => [
      const Color(0xFF1E3A5F),
      const Color(0xFF2563EB),
    ],
    'rc_pro' => [const Color(0xFF7B2D8B), const Color(0xFFB15EBB)],
    _ => [const Color(0xFF374151), const Color(0xFF6B7280)],
  };

  IconData get _overlayIcon => switch (docId) {
    'id_passport' => Icons.badge_outlined,
    'driver_license_or_kbis' => Icons.drive_eta_outlined,
    'vehicle_registration' => Icons.directions_car_outlined,
    'rc_pro' => Icons.shield_outlined,
    _ => Icons.description_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 160.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Decorative pattern
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              _overlayIcon,
              size: 130.sp,
              color: Colors.white.withOpacity(0.08),
            ),
          ),
          // Center doc icon
          Icon(
            _overlayIcon,
            size: 42.sp,
            color: Colors.white.withOpacity(0.50),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Photo source sheet
// ─────────────────────────────────────────────────────────────────────────────

class _SourceSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      padding: EdgeInsets.fromLTRB(
        24.w,
        20.h,
        24.w,
        24.h + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.slate200,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
          SizedBox(height: 20.h),
          Text(
            context.l10n.selectSource,
            style: AppTextStyles.headingSM.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 16.h),
          _Tile(
            icon: Icons.camera_alt_outlined,
            label: context.l10n.takePhoto,
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          SizedBox(height: 10.h),
          _Tile(
            icon: Icons.photo_library_outlined,
            label: context.l10n.chooseFromGallery,
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.slate50,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.slate100),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 22.sp),
            SizedBox(width: 14.w),
            Text(
              label,
              style: AppTextStyles.bodyMD.copyWith(
                color: AppColors.slate800,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14.sp,
              color: AppColors.slate400,
            ),
          ],
        ),
      ),
    );
  }
}
