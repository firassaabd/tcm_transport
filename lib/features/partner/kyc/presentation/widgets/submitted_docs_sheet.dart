import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_spacing.dart';
import '../../../../../shared/theme/app_colors.dart';
import '../../../../../shared/theme/app_text_styles.dart';
import '../../data/models/kyc_document_model.dart';

/// Shows a draggable bottom sheet listing all submitted KYC documents.
/// Documents are read-only — user can view names/types but not re-upload.
///
/// Call via: SubmittedDocsBottomSheet.show(context, docs)
class SubmittedDocsBottomSheet {
  static void show(BuildContext context, List<KycDocument> docs) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SubmittedDocsSheet(docs: docs),
    );
  }
}

class _SubmittedDocsSheet extends StatelessWidget {
  const _SubmittedDocsSheet({required this.docs});
  final List<KycDocument> docs;

  @override
  Widget build(BuildContext context) {
    final uploaded = docs.where((d) => d.isUploaded).toList();
    final required = uploaded.where((d) => d.isRequired).length;
    final total = docs.where((d) => d.isRequired).length;

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollCtrl) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowLg,
                blurRadius: 32,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            children: [
              // ── Drag handle ─────────────────────
              _DragHandle(),

              // ── Header ──────────────────────────
              _SheetHeader(requiredCount: required, totalRequired: total),

              // ── Document list ────────────────────
              Expanded(
                child: uploaded.isEmpty
                    ? _EmptyState()
                    : ListView.separated(
                        controller: scrollCtrl,
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.pagePadding,
                          vertical: 8.h,
                        ),
                        itemCount: uploaded.length,
                        separatorBuilder: (_, __) => SizedBox(height: 12.h),
                        itemBuilder: (_, i) =>
                            _DocCard(doc: uploaded[i], index: i),
                      ),
              ),

              // ── Bottom close ─────────────────────
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.pagePadding,
                  8.h,
                  AppSpacing.pagePadding,
                  24.h + MediaQuery.of(context).padding.bottom,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: AppSizes.buttonHeightLG,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.slate200),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                      ),
                    ),
                    child: Text(
                      'Close',
                      style: AppTextStyles.buttonLG.copyWith(
                        color: AppColors.slate700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Drag handle pill
// ─────────────────────────────────────────────────────────────────────────────

class _DragHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 12.h, bottom: 4.h),
      child: Container(
        width: 40.w,
        height: 4.h,
        decoration: BoxDecoration(
          color: AppColors.slate300,
          borderRadius: BorderRadius.circular(100),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sheet header — title + progress chip
// ─────────────────────────────────────────────────────────────────────────────

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({
    required this.requiredCount,
    required this.totalRequired,
  });

  final int requiredCount;
  final int totalRequired;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        12.h,
        AppSpacing.pagePadding,
        16.h,
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: AppColors.primary50,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.folder_copy_outlined,
              color: AppColors.primary,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 12.w),

          // Title + subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Submitted Documents',
                  style: AppTextStyles.headingSM.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Read-only — under review by our team',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.slate400,
                  ),
                ),
              ],
            ),
          ),

          // Progress chip
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: requiredCount == totalRequired
                  ? AppColors.success.withOpacity(0.10)
                  : AppColors.warning.withOpacity(0.12),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              '$requiredCount/$totalRequired',
              style: AppTextStyles.labelSM.copyWith(
                color: requiredCount == totalRequired
                    ? AppColors.success
                    : AppColors.warning,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Individual document card
// ─────────────────────────────────────────────────────────────────────────────

class _DocCard extends StatelessWidget {
  const _DocCard({required this.doc, required this.index});
  final KycDocument doc;
  final int index;

  // Map doc id → gradient pair
  static const _gradients = {
    'id_card': [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    'driver_license': [Color(0xFF2563EB), Color(0xFF06B6D4)],
    'vehicle_reg': [Color(0xFF10B981), Color(0xFF059669)],
    'insurance': [Color(0xFFF59E0B), Color(0xFFEF4444)],
  };

  @override
  Widget build(BuildContext context) {
    final colors =
        _gradients[doc.id] ?? [AppColors.primary, AppColors.primary700];

    // Derive extension from file name
    final ext = doc.pickedFileName?.split('.').last.toUpperCase() ?? 'DOC';

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate100),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // ── Gradient icon ──────────────────────
          Container(
            width: 52.w,
            height: 52.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(doc.iconData, color: Colors.white, size: 24.sp),
          ),

          SizedBox(width: 14.w),

          // ── Info ───────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doc.title,
                  style: AppTextStyles.labelLG.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    // File name (truncated)
                    Expanded(
                      child: Text(
                        doc.pickedFileName ?? 'document',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.slate500,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    // File type badge
                    _FileBadge(label: ext),
                    SizedBox(width: 8.w),
                    // Required / Optional badge
                    _FileBadge(
                      label: doc.isRequired ? 'Required' : 'Optional',
                      color: doc.isRequired
                          ? AppColors.primary
                          : AppColors.slate400,
                      bgColor: doc.isRequired
                          ? AppColors.primary50
                          : AppColors.slate100,
                    ),
                    const Spacer(),
                    // Submitted checkmark
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 12.sp,
                            color: AppColors.success,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'Submitted',
                            style: AppTextStyles.labelSM.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FileBadge extends StatelessWidget {
  const _FileBadge({
    required this.label,
    this.color = AppColors.slate500,
    this.bgColor = AppColors.slate100,
  });

  final String label;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSM.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty state
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.folder_open_outlined,
            size: 48.sp,
            color: AppColors.slate300,
          ),
          SizedBox(height: 12.h),
          Text(
            'No documents submitted yet',
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
          ),
        ],
      ),
    );
  }
}
