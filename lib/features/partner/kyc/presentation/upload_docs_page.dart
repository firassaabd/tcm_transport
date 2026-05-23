import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/theme/app_button_styles.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../shared/widgets/auth_form_widgets.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../data/kyc_repository.dart';
import '../data/models/kyc_document_model.dart';

class UploadDocumentsPage extends ConsumerStatefulWidget {
  const UploadDocumentsPage({super.key});

  @override
  ConsumerState<UploadDocumentsPage> createState() =>
      _UploadDocumentsPageState();
}

class _UploadDocumentsPageState extends ConsumerState<UploadDocumentsPage> {
  final _picker = ImagePicker();
  late List<KycDocument> _docs;
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _docs = buildKycDocuments();
  }

  // ── Computed ───────────────────────────────────────

  int get _requiredTotal => _docs.where((d) => d.isRequired).length;

  int get _requiredUploaded =>
      _docs.where((d) => d.isRequired && d.isUploaded).length;

  bool get _canSubmit => _requiredUploaded == _requiredTotal;

  // ── Pick file ──────────────────────────────────────

  Future<void> _pickFile(int index) async {
    // Show source dialog for images; in production add file_picker for PDFs
    final source = await _showSourceDialog();
    if (source == null) return;

    final XFile? file = await _picker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (file == null) return;

    setState(() {
      _docs[index] = _docs[index].copyWith(
        pickedFileName: file.name,
        pickedFilePath: file.path,
      );
    });
  }

  Future<ImageSource?> _showSourceDialog() async {
    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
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
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.slate200,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              context.l10n.selectSource,
              style: AppTextStyles.headingSM.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 20.h),
            _SourceTile(
              icon: Icons.camera_alt_outlined,
              label: context.l10n.takePhoto,
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            SizedBox(height: 12.h),
            _SourceTile(
              icon: Icons.photo_library_outlined,
              label: context.l10n.chooseFromGallery,
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  // ── Submit ─────────────────────────────────────────

  Future<void> _onSubmit() async {
    if (!_canSubmit || _isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      final files = {
        for (final doc in _docs)
          if (doc.pickedFilePath != null) doc.id: doc.pickedFilePath!,
      };
      await ref.read(kycRepositoryProvider).submitDocuments(files);
      if (!mounted) return;
      context.pushReplacement(
        AppRoutes.kycPending,
        extra: _docs.where((d) => d.isUploaded).toList(),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitError = context.l10n.uploadFailed);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // ── Build ──────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final required = _docs.where((d) => d.isRequired).toList();
    final optional = _docs.where((d) => !d.isRequired).toList();

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 32.h),

                    // ── Logo + Title ─────────────────
                    Center(
                      child: Column(
                        children: [
                          const AuthLogoBadge(
                            svgAsset: 'assets/icons/app_logo.svg',
                          ),
                          SizedBox(height: 20.h),
                          Text(
                            context.l10n.uploadDocumentsTitle,
                            style: AppTextStyles.displayMedium.copyWith(
                              color: AppColors.slate900,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            context.l10n.uploadDocsSubtitle,
                            style: AppTextStyles.bodyMD.copyWith(
                              color: AppColors.slate500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // ── Info banner ──────────────────
                    _InfoBanner(),

                    SizedBox(height: 24.h),

                    // ── Progress bar ─────────────────
                    _ProgressBar(
                      uploaded: _requiredUploaded,
                      total: _requiredTotal,
                    ),

                    SizedBox(height: 24.h),

                    // ── Required section ─────────────
                    _SectionLabel(label: context.l10n.requiredDocuments),
                    SizedBox(height: 12.h),
                    ...required.map((doc) {
                      final idx = _docs.indexOf(doc);
                      return Padding(
                        padding: EdgeInsets.only(bottom: 16.h),
                        child: _DocumentCard(
                          doc: doc,
                          onUpload: () => _pickFile(idx),
                        ),
                      );
                    }),

                    SizedBox(height: 8.h),

                    // ── Optional section ─────────────
                    _SectionLabel(label: context.l10n.optionalDocuments),
                    SizedBox(height: 12.h),
                    ...optional.map((doc) {
                      final idx = _docs.indexOf(doc);
                      return Padding(
                        padding: EdgeInsets.only(bottom: 16.h),
                        child: _DocumentCard(
                          doc: doc,
                          onUpload: () => _pickFile(idx),
                        ),
                      );
                    }),

                    SizedBox(height: 16.h),
                  ],
                ),
              ),
            ),

            // ── Sticky bottom bar ─────────────────────
            _BottomBar(
              canSubmit: _canSubmit && !_isSubmitting,
              isLoading: _isSubmitting,
              errorMessage: _submitError,
              onSubmit: _onSubmit,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Info banner
// ─────────────────────────────────────────────────────────────────────────────

class _InfoBanner extends StatelessWidget {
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.importantInformation,
                  style: AppTextStyles.labelLG.copyWith(
                    color: AppColors.primary700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                ...[
                  context.l10n.docsClearReadable,
                  context.l10n.docsWellLit,
                  context.l10n.docsVerifTime,
                ].map(
                  (t) => Padding(
                    padding: EdgeInsets.only(bottom: 4.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: 6.h),
                          child: Container(
                            width: 5.w,
                            height: 5.w,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            t,
                            style: AppTextStyles.bodySM.copyWith(
                              color: AppColors.primary700,
                            ),
                          ),
                        ),
                      ],
                    ),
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
// Progress bar
// ─────────────────────────────────────────────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.uploaded, required this.total});
  final int uploaded;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : uploaded / total;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.l10n.uploadProgress,
              style: AppTextStyles.labelLG.copyWith(
                color: AppColors.slate700,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$uploaded / $total',
              style: AppTextStyles.labelLG.copyWith(color: AppColors.slate500),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 5.h,
            backgroundColor: AppColors.slate100,
            valueColor: AlwaysStoppedAnimation<Color>(
              uploaded == total && total > 0
                  ? AppColors.success
                  : AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section label
// ─────────────────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTextStyles.labelLG.copyWith(
        color: AppColors.slate700,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Individual document card
// ─────────────────────────────────────────────────────────────────────────────

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({required this.doc, required this.onUpload});
  final KycDocument doc;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Doc header ─────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    color: AppColors.primary50,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    doc.iconData,
                    size: 18.sp,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(width: 12.w),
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
                      SizedBox(height: 2.h),
                      Text(
                        doc.subtitle,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.slate500,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                if (doc.isUploaded)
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
                          size: 11.sp,
                          color: AppColors.success,
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          'Done',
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

            SizedBox(height: 14.h),

            // ── Upload area ────────────────────────
            doc.isUploaded
                ? _UploadedPreview(fileName: doc.pickedFileName!)
                : _UploadDropZone(onTap: onUpload),

            SizedBox(height: 12.h),

            // ── Upload button ──────────────────────
            SizedBox(
              width: double.infinity,
              height: 46.h,
              child: ElevatedButton.icon(
                style: doc.isUploaded
                    ? ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success.withOpacity(0.10),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                        ),
                      )
                    : AppButtonStyles.primary,
                onPressed: onUpload,
                icon: Icon(
                  doc.isUploaded ? Icons.refresh_rounded : Icons.upload_rounded,
                  size: 18.sp,
                  color: doc.isUploaded ? AppColors.success : AppColors.white,
                ),
                label: Text(
                  doc.isUploaded ? context.l10n.replaceFile : doc.uploadButtonLabel,
                  style: AppTextStyles.buttonMD.copyWith(
                    color: doc.isUploaded ? AppColors.success : AppColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Dashed drop zone ──────────────────────────────────────────────────────────

class _UploadDropZone extends StatelessWidget {
  const _UploadDropZone({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 100.h,
        decoration: BoxDecoration(
          color: AppColors.slate50,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: AppColors.slate200,
            style: BorderStyle.solid,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Icons.upload_rounded,
                color: AppColors.primary,
                size: 20.sp,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              context.l10n.uploadDocumentLabel,
              style: AppTextStyles.labelLG.copyWith(
                color: AppColors.slate700,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              context.l10n.imageSizeLimit,
              style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Uploaded file preview row ─────────────────────────────────────────────────

class _UploadedPreview extends StatelessWidget {
  const _UploadedPreview({required this.fileName});
  final String fileName;

  @override
  Widget build(BuildContext context) {
    final ext = fileName.split('.').last.toUpperCase();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.06),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.success.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(
              Icons.insert_drive_file_outlined,
              color: AppColors.success,
              size: 18.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  style: AppTextStyles.labelLG.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                SizedBox(height: 2.h),
                Text(
                  ext,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.slate400,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.check_circle_rounded,
            color: AppColors.success,
            size: 20.sp,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sticky bottom bar
// ─────────────────────────────────────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.canSubmit,
    required this.isLoading,
    required this.onSubmit,
    this.errorMessage,
  });
  final bool canSubmit;
  final bool isLoading;
  final VoidCallback onSubmit;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        12.h,
        AppSpacing.pagePadding,
        16.h + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.slate100)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowMd,
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (errorMessage != null) ...[
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: AppColors.error50,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.error100),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline_rounded,
                      size: 16.sp, color: AppColors.error),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      errorMessage!,
                      style: AppTextStyles.bodySM
                          .copyWith(color: AppColors.error600),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.h),
          ],
          SizedBox(
            width: double.infinity,
            height: AppSizes.buttonHeightLG,
            child: ElevatedButton(
              style: canSubmit
                  ? AppButtonStyles.primary
                  : ElevatedButton.styleFrom(
                      backgroundColor: AppColors.slate200,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                    ),
              onPressed: canSubmit ? onSubmit : null,
              child: isLoading
                  ? SizedBox(
                      width: 22.w,
                      height: 22.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.white,
                      ),
                    )
                  : Text(
                      context.l10n.submitDocuments,
                      style: AppTextStyles.buttonLG.copyWith(
                        color: canSubmit ? AppColors.white : AppColors.slate400,
                      ),
                    ),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            context.l10n.confirmInfoAccurate,
            style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Source picker tile
// ─────────────────────────────────────────────────────────────────────────────

class _SourceTile extends StatelessWidget {
  const _SourceTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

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
