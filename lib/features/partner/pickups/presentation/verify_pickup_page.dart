import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tcm_transport/core/constants/app_constants.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/network/dio_client.dart';
import 'package:tcm_transport/features/partner/pickups/data/models/pickup_model.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../core/l10n/l10n_extension.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Per-parcel editable field group
// ─────────────────────────────────────────────────────────────────────────────

class _ParcelControllers {
  _ParcelControllers({
    required double weightKg,
    double? lengthCm,
    double? widthCm,
    double? heightCm,
    double? estimatedValue,
    required int qty,
  })  : weight = TextEditingController(
          text: weightKg > 0 ? weightKg.toString() : '',
        ),
        length = TextEditingController(
          text: lengthCm != null ? lengthCm.toString() : '',
        ),
        width = TextEditingController(
          text: widthCm != null ? widthCm.toString() : '',
        ),
        height = TextEditingController(
          text: heightCm != null ? heightCm.toString() : '',
        ),
        declaredValue = TextEditingController(
          text: estimatedValue != null ? estimatedValue.toString() : '',
        ),
        quantity = TextEditingController(text: qty.toString());

  final TextEditingController weight;
  final TextEditingController length;
  final TextEditingController width;
  final TextEditingController height;
  final TextEditingController declaredValue;
  final TextEditingController quantity;

  void dispose() {
    weight.dispose();
    length.dispose();
    width.dispose();
    height.dispose();
    declaredValue.dispose();
    quantity.dispose();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Page
// ─────────────────────────────────────────────────────────────────────────────

class VerifyPickupPage extends ConsumerStatefulWidget {
  const VerifyPickupPage({super.key, required this.pickup});
  final PickupApiResponse pickup;

  @override
  ConsumerState<VerifyPickupPage> createState() => _VerifyPickupPageState();
}

class _VerifyPickupPageState extends ConsumerState<VerifyPickupPage> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  final _notesCtrl = TextEditingController();

  late final List<PhotoSlot> _photos;
  late final List<_ParcelControllers> _parcelCtrls;

  /// Per-parcel state: true = verified successfully
  late final List<bool> _parcelVerified;
  /// Per-parcel loading state during verify API call
  late final List<bool> _parcelVerifying;
  /// Per-parcel error message
  late final List<String?> _parcelError;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _photos = PhotoSlot.build();

    // Pre-mark any slots that already have an artifact on the backend.
    for (final artifact in widget.pickup.artifacts) {
      final type = artifact.type.toUpperCase();
      for (final slot in _photos) {
        if (slot.artifactType == type) {
          slot.isUploadSuccess = true;
          slot.isPreloaded = true;
          break;
        }
      }
    }

    final parcels = widget.pickup.booking.parcels;
    _parcelCtrls = parcels.map((p) {
      return _ParcelControllers(
        weightKg: p.weightKg,
        lengthCm: p.lengthCm,
        widthCm: p.widthCm,
        heightCm: p.heightCm,
        estimatedValue: p.estimatedValue,
        qty: p.quantity,
      );
    }).toList();
    _parcelVerified = List.filled(parcels.length, false);
    _parcelVerifying = List.filled(parcels.length, false);
    _parcelError = List.filled(parcels.length, null);
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    for (final c in _parcelCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _allPhotosUploaded => _photos.every((p) => p.isUploaded);
  bool get _allParcelsVerified =>
      _parcelVerified.every((v) => v);
  bool get _canConfirm =>
      _allPhotosUploaded && _allParcelsVerified && !_isSubmitting;

  // ── Artifact upload ────────────────────────────────────────────────────────

  Future<void> _pickPhoto(PhotoSlot slot) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _PhotoSourceSheet(),
    );
    if (source == null) return;

    final file = await _picker.pickImage(source: source, imageQuality: 85);
    if (file == null) return;

    // Store path and clear previous state, then trigger upload immediately
    setState(() {
      slot.pickedPath = file.path;
      slot.isUploading = true;
      slot.isUploadSuccess = false;
      slot.uploadError = null;
    });

    try {
      final dio = ref.read(dioClientProvider);
      final formData = FormData.fromMap({
        'type': slot.artifactType,
        'file': await MultipartFile.fromFile(file.path),
      });
      await dio.post(
        '/transporteur/pickups/${widget.pickup.id}/artifacts',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      if (!mounted) return;
      setState(() {
        slot.isUploading = false;
        slot.isUploadSuccess = true;
        slot.uploadError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        slot.isUploading = false;
        slot.isUploadSuccess = false;
        slot.uploadError = 'Upload failed — tap to retry';
      });
    }
  }

  // ── Per-parcel verification ────────────────────────────────────────────────

  Future<void> _verifyParcel(int index) async {
    if (_parcelVerifying[index]) return;

    final parcel = widget.pickup.booking.parcels[index];
    final ctrls = _parcelCtrls[index];

    setState(() {
      _parcelVerifying[index] = true;
      _parcelError[index] = null;
    });

    try {
      final dio = ref.read(dioClientProvider);
      await dio.post(
        '/transporteur/pickups/${widget.pickup.id}/parcels',
        data: {
          'parcels': [
            {
              'parcelId': parcel.id,
              'status': 'VERIFIED',
              'weightKg': double.tryParse(ctrls.weight.text) ?? parcel.weightKg,
              'lengthCm':
                  double.tryParse(ctrls.length.text) ?? parcel.lengthCm ?? 0,
              'widthCm':
                  double.tryParse(ctrls.width.text) ?? parcel.widthCm ?? 0,
              'heightCm':
                  double.tryParse(ctrls.height.text) ?? parcel.heightCm ?? 0,
              'failureReason': 'Parcel in the right measurements',
            },
          ],
        },
      );
      if (!mounted) return;
      setState(() {
        _parcelVerifying[index] = false;
        _parcelVerified[index] = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _parcelVerifying[index] = false;
        _parcelError[index] = 'Verification failed — try again';
      });
    }
  }

  // ── Final confirm ──────────────────────────────────────────────────────────

  Future<void> _onConfirm() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_allPhotosUploaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.uploadRequiredPhotos)),
      );
      return;
    }
    if (!_allParcelsVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.verifyAllParcels)),
      );
      return;
    }

    final amount = widget.pickup.booking.remainingAmount;
    final hasCashDue = amount > 0;

    if (hasCashDue) {
      // Show cash collection confirmation sheet only when there is cash to collect
      final confirmed = await showModalBottomSheet<bool>(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (_) => _CashConfirmSheet(amount: amount),
      );
      if (confirmed != true || !mounted) return;
    }

    setState(() => _isSubmitting = true);

    try {
      final dio = ref.read(dioClientProvider);
      final bookingId = widget.pickup.bookingId;
      final pickupId = widget.pickup.id;

      if (hasCashDue) {
        // ── Step 1: Record cash payment (only when amount > 0) ──
        final prefs = await SharedPreferences.getInstance();
        final transporteurId =
            prefs.getString(AppConstants.prefAccessToken) ?? '';
        await dio.post(
          '/payments/cash/$bookingId',
          data: {
            'collectedById': transporteurId,
            'transporteurId': transporteurId,
            'amount': amount,
          },
        );
      }

      // ── Step 2: Complete pickup ──────────────────────
      await dio.post(
        '/transporteur/pickups/$pickupId/complete',
        data: {'cashCollected': hasCashDue ? amount : 0},
      );

      if (!mounted) return;
      context.go('/delivery/pickups');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.pickupVerified)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is DioException
                ? (e.response?.data?['message'] as String? ??
                    'An error occurred. Please try again.')
                : 'An error occurred. Please try again.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.pickup.booking;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 3,
        shadowColor: const Color(0x1A0F172A),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
          color: AppColors.slate800,
        ),
        title: Text(
          context.l10n.verifyPickup,
          style: AppTextStyles.headingSM.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: _VerificationBadge(
                allDone: _allPhotosUploaded && _allParcelsVerified),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding,
                  vertical: 16.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Shipment Details ───────────────────────────
                    _SectionLabel(label: context.l10n.shipmentDetails),
                    SizedBox(height: 10.h),
                    _ShipmentDetailsCard(pickup: widget.pickup),

                    SizedBox(height: 24.h),

                    // ── Identity Verification ──────────────────────
                    _SectionLabel(label: context.l10n.identityVerification),
                    SizedBox(height: 10.h),
                    ..._photos.map(
                      (slot) => Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: _PhotoUploadCard(
                          slot: slot,
                          onUpload: () => _pickPhoto(slot),
                        ),
                      ),
                    ),

                    SizedBox(height: 12.h),

                    // ── Physical Confirmation — per parcel ─────────
                    _SectionLabel(label: context.l10n.physicalConfirmation),
                    SizedBox(height: 10.h),

                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: booking.parcels.length,
                      itemBuilder: (context, i) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 16.h),
                          child: _ParcelConfirmationCard(
                            index: i,
                            totalParcels: booking.parcels.length,
                            ctrls: _parcelCtrls[i],
                            isVerified: _parcelVerified[i],
                            isVerifying: _parcelVerifying[i],
                            errorMessage: _parcelError[i],
                            onVerify: () => _verifyParcel(i),
                          ),
                        );
                      },
                    ),

                    // ── Notes ──────────────────────────────────────
                    _NotesCard(notesCtrl: _notesCtrl),

                    SizedBox(height: 80.h),
                  ],
                ),
              ),
            ),

            // ── Sticky confirm bar ──────────────────────────────────
            _ConfirmBar(
              canConfirm: _canConfirm,
              isSubmitting: _isSubmitting,
              onConfirm: _onConfirm,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Verification status badge
// ─────────────────────────────────────────────────────────────────────────────

class _VerificationBadge extends StatelessWidget {
  const _VerificationBadge({required this.allDone});
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: allDone
            ? AppColors.success.withOpacity(0.12)
            : AppColors.warning.withOpacity(0.12),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: allDone
              ? AppColors.success.withOpacity(0.30)
              : AppColors.warning.withOpacity(0.30),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            allDone
                ? Icons.check_circle_outline_rounded
                : Icons.warning_amber_rounded,
            size: 13.sp,
            color: allDone ? AppColors.success : AppColors.warning,
          ),
          SizedBox(width: 5.w),
          Text(
            allDone ? context.l10n.verifiedStatus : context.l10n.unverifiedStatus,
            style: AppTextStyles.labelSM.copyWith(
              color: allDone ? AppColors.success : AppColors.warning,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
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
      style: AppTextStyles.bodySM.copyWith(
        color: AppColors.slate500,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shipment details card — dynamic from PickupApiResponse
// ─────────────────────────────────────────────────────────────────────────────

class _ShipmentDetailsCard extends StatelessWidget {
  const _ShipmentDetailsCard({required this.pickup});
  final PickupApiResponse pickup;

  @override
  Widget build(BuildContext context) {
    final booking = pickup.booking;
    final parcelCount = booking.parcels.length;
    final totalWeight = booking.totalWeightKg ??
        booking.parcels.fold<double>(0, (sum, p) => sum + p.weightKg);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sender + Receiver
          Row(
            children: [
              Expanded(
                child: _DetailCell(
                  label: context.l10n.senderLabel,
                  value: booking.senderName,
                ),
              ),
              Expanded(
                child: _DetailCell(
                  label: context.l10n.receiverLabel,
                  value: booking.receiverName,
                ),
              ),
            ],
          ),

          SizedBox(height: 14.h),
          Divider(height: 1, color: AppColors.slate100),
          SizedBox(height: 14.h),

          // Parcels + Weight
          Row(
            children: [
              Expanded(
                child: _DetailCell(
                  label: context.l10n.parcels,
                  value: '$parcelCount item${parcelCount == 1 ? '' : 's'}',
                ),
              ),
              Expanded(
                child: _DetailCell(
                  label: context.l10n.declaredWeight,
                  value: '${totalWeight.toStringAsFixed(1)} kg',
                ),
              ),
            ],
          ),

          SizedBox(height: 14.h),
          Divider(height: 1, color: AppColors.slate100),
          SizedBox(height: 14.h),

          // Route
          _DetailCell(label: context.l10n.routeLabel, value: booking.route),

          SizedBox(height: 10.h),

          // Booking reference
          Text(
            context.l10n.bookingReference,
            style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
          ),
          SizedBox(height: 3.h),
          Text(
            pickup.shortRef,
            style: AppTextStyles.labelLG.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailCell extends StatelessWidget {
  const _DetailCell({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
        ),
        SizedBox(height: 3.h),
        Text(
          value,
          style: AppTextStyles.labelLG.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Per-parcel confirmation card — editable fields
// ─────────────────────────────────────────────────────────────────────────────

class _ParcelConfirmationCard extends StatelessWidget {
  const _ParcelConfirmationCard({
    required this.index,
    required this.totalParcels,
    required this.ctrls,
    required this.isVerified,
    required this.isVerifying,
    required this.onVerify,
    this.errorMessage,
  });

  final int index;
  final int totalParcels;
  final _ParcelControllers ctrls;
  final bool isVerified;
  final bool isVerifying;
  final VoidCallback onVerify;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: isVerified
              ? AppColors.success.withOpacity(0.35)
              : AppColors.slate100,
          width: isVerified ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Parcel header ──────────────────────────────
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: isVerified
                      ? AppColors.success.withOpacity(0.10)
                      : AppColors.primary50,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  'Parcel ${index + 1}${totalParcels > 1 ? ' of $totalParcels' : ''}',
                  style: AppTextStyles.labelSM.copyWith(
                    color: isVerified ? AppColors.success : AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              if (isVerified)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 14.sp,
                      color: AppColors.success,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Verified',
                      style: AppTextStyles.labelSM.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
            ],
          ),

          SizedBox(height: 16.h),

          // ── Fields (disabled once verified) ───────────
          AbsorbPointer(
            absorbing: isVerified,
            child: Opacity(
              opacity: isVerified ? 0.55 : 1.0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Weight
                  _FieldLabel(text: context.l10n.actualWeight, required: true),
                  SizedBox(height: 8.h),
                  _NumericField(
                    controller: ctrls.weight,
                    suffix: 'kg',
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),

                  SizedBox(height: 16.h),

                  // Dimensions
                  _FieldLabel(text: context.l10n.dimensionsCm, required: true),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Expanded(
                          child: _DimField(
                              controller: ctrls.length, label: context.l10n.lengthLabel)),
                      SizedBox(width: 10.w),
                      Expanded(
                          child: _DimField(
                              controller: ctrls.width, label: context.l10n.widthLabel)),
                      SizedBox(width: 10.w),
                      Expanded(
                          child: _DimField(
                              controller: ctrls.height, label: context.l10n.heightLabel)),
                    ],
                  ),

                  SizedBox(height: 16.h),

                  // Declared Value + Quantity
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FieldLabel(
                                text: context.l10n.declaredValueLabel, required: false),
                            SizedBox(height: 8.h),
                            _NumericField(
                                controller: ctrls.declaredValue, suffix: '€'),
                          ],
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FieldLabel(text: context.l10n.quantityLabel, required: false),
                            SizedBox(height: 8.h),
                            _NumericField(controller: ctrls.quantity),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── Error message ──────────────────────────────
          if (errorMessage != null) ...[
            SizedBox(height: 12.h),
            Container(
              width: double.infinity,
              padding:
                  EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: AppColors.error50,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.error100),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline_rounded,
                      size: 14.sp, color: AppColors.error),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      errorMessage!,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.error600),
                    ),
                  ),
                ],
              ),
            ),
          ],

          SizedBox(height: 14.h),

          // ── Verify button ──────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: isVerified
                    ? AppColors.success.withOpacity(0.10)
                    : AppColors.primary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  side: isVerified
                      ? BorderSide(
                          color: AppColors.success.withOpacity(0.35))
                      : BorderSide.none,
                ),
              ),
              onPressed: (isVerified || isVerifying) ? null : onVerify,
              icon: isVerifying
                  ? SizedBox(
                      width: 16.w,
                      height: 16.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : Icon(
                      isVerified
                          ? Icons.check_circle_rounded
                          : Icons.verified_outlined,
                      size: 17.sp,
                      color: isVerified
                          ? AppColors.success
                          : AppColors.white,
                    ),
              label: Text(
                isVerifying
                    ? context.l10n.verifyingLabel
                    : isVerified
                        ? context.l10n.parcelVerified
                        : context.l10n.verifyParcel,
                style: AppTextStyles.buttonMD.copyWith(
                  color: isVerified ? AppColors.success : AppColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text, required this.required});
  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$text ',
            style: AppTextStyles.labelLG.copyWith(
              color: AppColors.slate800,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (required)
            TextSpan(
              text: '*',
              style: AppTextStyles.labelLG.copyWith(color: AppColors.error),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared notes card
// ─────────────────────────────────────────────────────────────────────────────

class _NotesCard extends StatelessWidget {
  const _NotesCard({required this.notesCtrl});
  final TextEditingController notesCtrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.notesOptional,
            style: AppTextStyles.labelLG.copyWith(
              color: AppColors.slate800,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8.h),
          TextFormField(
            controller: notesCtrl,
            maxLines: 4,
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
            decoration: InputDecoration(
              hintText: context.l10n.notesHint,
              hintStyle: AppTextStyles.bodyMD.copyWith(
                color: AppColors.slate400,
              ),
              filled: true,
              fillColor: AppColors.slate50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                borderSide: const BorderSide(color: AppColors.slate200),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                borderSide: const BorderSide(color: AppColors.slate200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 12.h,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared form field widgets
// ─────────────────────────────────────────────────────────────────────────────

class _NumericField extends StatelessWidget {
  const _NumericField({required this.controller, this.suffix, this.validator});
  final TextEditingController controller;
  final String? suffix;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
      style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
      validator: validator,
      decoration: InputDecoration(
        suffixText: suffix,
        suffixStyle: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
        filled: true,
        fillColor: AppColors.slate50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.slate200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.slate200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      ),
    );
  }
}

class _DimField extends StatelessWidget {
  const _DimField({required this.controller, required this.label});
  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _NumericField(controller: controller),
        SizedBox(height: 4.h),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Photo upload card
// ─────────────────────────────────────────────────────────────────────────────

class _PhotoUploadCard extends StatelessWidget {
  const _PhotoUploadCard({required this.slot, required this.onUpload});
  final PhotoSlot slot;
  final VoidCallback onUpload;

  IconData get _icon =>
      slot.icon == 'badge' ? Icons.badge_outlined : Icons.camera_alt_outlined;

  void _showGuidance(BuildContext context) {
    if (slot.guidance == null) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Row(
          children: [
            Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                color: AppColors.primary50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.info_outline_rounded,
                size: 16.sp,
                color: AppColors.primary,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                slot.label,
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.slate900,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          slot.guidance!,
          style: AppTextStyles.bodyMD.copyWith(
            color: AppColors.slate600,
            height: 1.6,
          ),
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
              context.l10n.gotItAction,
              style: AppTextStyles.buttonMD.copyWith(color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasError = slot.uploadError != null;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: slot.isUploaded
              ? AppColors.success.withOpacity(0.30)
              : hasError
                  ? AppColors.error.withOpacity(0.30)
                  : AppColors.slate100,
          width: (slot.isUploaded || hasError) ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: slot.isUploaded
                      ? AppColors.success.withOpacity(0.10)
                      : hasError
                          ? AppColors.error.withOpacity(0.08)
                          : AppColors.primary50,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: slot.isUploading
                    ? Padding(
                        padding: EdgeInsets.all(9.w),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : Icon(
                        slot.isUploaded
                            ? Icons.check_circle_outlined
                            : hasError
                                ? Icons.error_outline_rounded
                                : _icon,
                        size: 18.sp,
                        color: slot.isUploaded
                            ? AppColors.success
                            : hasError
                                ? AppColors.error
                                : AppColors.primary,
                      ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slot.label,
                      style: AppTextStyles.labelLG.copyWith(
                        color: AppColors.slate900,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      hasError ? slot.uploadError! : slot.hint,
                      style: AppTextStyles.caption.copyWith(
                        color: hasError
                            ? AppColors.error
                            : AppColors.slate400,
                      ),
                    ),
                  ],
                ),
              ),
              if (slot.guidance != null)
                GestureDetector(
                  onTap: () => _showGuidance(context),
                  child: Container(
                    width: 30.w,
                    height: 30.w,
                    decoration: BoxDecoration(
                      color: AppColors.primary50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 15.sp,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),

          SizedBox(height: 12.h),

          SizedBox(
            width: double.infinity,
            height: 42.h,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: slot.isUploaded
                      ? AppColors.success.withOpacity(0.40)
                      : hasError
                          ? AppColors.error.withOpacity(0.40)
                          : AppColors.slate200,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
                backgroundColor: slot.isUploaded
                    ? AppColors.success.withOpacity(0.06)
                    : hasError
                        ? AppColors.error.withOpacity(0.04)
                        : Colors.transparent,
              ),
              onPressed:
                  (slot.isUploading || slot.isPreloaded) ? null : onUpload,
              icon: slot.isUploading
                  ? SizedBox(
                      width: 14.w,
                      height: 14.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.slate400,
                      ),
                    )
                  : Icon(
                      slot.isUploaded
                          ? Icons.check_circle_outline_rounded
                          : hasError
                              ? Icons.refresh_rounded
                              : Icons.upload_rounded,
                      size: 16.sp,
                      color: slot.isUploaded
                          ? AppColors.success
                          : hasError
                              ? AppColors.error
                              : AppColors.slate600,
                    ),
              label: Text(
                slot.isUploading
                    ? context.l10n.loading
                    : slot.isPreloaded
                        ? context.l10n.alreadyUploaded
                        : slot.isUploaded
                            ? context.l10n.replaceFile
                            : hasError
                                ? context.l10n.retryAction
                                : context.l10n.uploadPhotoAction,
                style: AppTextStyles.buttonMD.copyWith(
                  color: slot.isUploaded
                      ? AppColors.success
                      : hasError
                          ? AppColors.error
                          : AppColors.slate700,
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
// Sticky confirm bar
// ─────────────────────────────────────────────────────────────────────────────

class _ConfirmBar extends StatelessWidget {
  const _ConfirmBar({
    required this.canConfirm,
    required this.isSubmitting,
    required this.onConfirm,
  });
  final bool canConfirm;
  final bool isSubmitting;
  final VoidCallback onConfirm;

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
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowMd,
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: AppSizes.buttonHeightLG,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor:
                canConfirm ? AppColors.primary : AppColors.slate200,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          onPressed: canConfirm ? onConfirm : null,
          child: isSubmitting
              ? SizedBox(
                  width: 22.w,
                  height: 22.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.white,
                  ),
                )
              : Text(
                  context.l10n.confirmPickup,
                  style: AppTextStyles.buttonLG.copyWith(
                    color: canConfirm ? AppColors.white : AppColors.slate400,
                  ),
                ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Cash collection confirmation sheet
// ─────────────────────────────────────────────────────────────────────────────

class _CashConfirmSheet extends StatelessWidget {
  const _CashConfirmSheet({required this.amount});
  final double amount;

  @override
  Widget build(BuildContext context) {
    final formattedAmount =
        '${amount % 1 == 0 ? amount.toInt() : amount.toStringAsFixed(2)} EUR';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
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
          // Handle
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

          SizedBox(height: 24.h),

          // Icon
          Container(
            width: 64.w,
            height: 64.w,
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.payments_outlined,
              size: 30.sp,
              color: const Color(0xFFF59E0B),
            ),
          ),

          SizedBox(height: 16.h),

          Text(
            context.l10n.collectCashTitle,
            style: AppTextStyles.headingSM.copyWith(
              color: AppColors.slate900,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: 10.h),

          Text(
            context.l10n.collectCashDesc,
            style: AppTextStyles.bodyMD.copyWith(
              color: AppColors.slate500,
              height: 1.55,
            ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: 20.h),

          // Amount pill
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: AppColors.slate50,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: AppColors.slate200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.cashAmount,
                  style: AppTextStyles.bodyMD.copyWith(
                    color: AppColors.slate500,
                  ),
                ),
                Text(
                  formattedAmount,
                  style: AppTextStyles.headingSM.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 24.h),

          // Confirm button
          SizedBox(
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
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                context.l10n.cashCollectedConfirm,
                style: AppTextStyles.buttonLG.copyWith(color: AppColors.white),
              ),
            ),
          ),

          SizedBox(height: 12.h),

          // Cancel
          SizedBox(
            width: double.infinity,
            height: AppSizes.buttonHeightLG,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.slate200),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                context.l10n.cancelAction,
                style: AppTextStyles.buttonLG.copyWith(
                  color: AppColors.slate700,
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
// Photo source picker sheet
// ─────────────────────────────────────────────────────────────────────────────

class _PhotoSourceSheet extends StatelessWidget {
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
          _SourceTile(
            icon: Icons.camera_alt_outlined,
            label: context.l10n.takePhoto,
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          SizedBox(height: 10.h),
          _SourceTile(
            icon: Icons.photo_library_outlined,
            label: context.l10n.chooseFromGallery,
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ],
      ),
    );
  }
}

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
