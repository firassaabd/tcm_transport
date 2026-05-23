import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/network/dio_client.dart';
import 'package:tcm_transport/core/router/app_router.dart';
import 'package:tcm_transport/features/client/bookings/data/booking_detail_provider.dart';
import 'package:tcm_transport/features/client/bookings/data/models/booking_list_model.dart';
import 'package:tcm_transport/features/client/bookings/data/payment_provider.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';
import '../../../../core/l10n/l10n_extension.dart';

class BookingDetailPage extends ConsumerWidget {
  const BookingDetailPage({super.key, required this.booking});

  /// Legacy [BookingDetail] passed via router `extra` — provides the static
  /// data (parcels, route, ref) that is already available from the list page
  /// while the live API data loads in the background.
  final BookingDetail booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(bookingDetailProvider(booking.id));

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
          context.l10n.bookingDetails,
          style: AppTextStyles.headingSM.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => _FullErrorView(
          message: err.toString(),
          onRetry: () =>
              ref.invalidate(bookingDetailProvider(booking.id)),
        ),
        data: (detail) => SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePadding,
            vertical: 16.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Route + ref + status ─────────────────
              _RouteHeader(booking: booking),

              SizedBox(height: 20.h),

              // ── QR code card ─────────────────────────
              _QrCard(bookingId: booking.id),

              SizedBox(height: 24.h),

              // ── Shipment status timeline (dynamic) ───
              _ShipmentTimeline(
                events: detail.timeline.toStatusEvents(),
              ),

              SizedBox(height: 24.h),

              // ── Parcel summary (from router extra) ───
              _ParcelSummary(booking: booking),

              SizedBox(height: 24.h),

              // ── Payment details (dynamic) ─────────────
              _PaymentDetails(
                bookingId: booking.id,
                summary: detail.summary,
              ),

              SizedBox(height: 24.h),

              // ── Contact support ──────────────────────
              _ContactSupport(),

              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Full-page error (replaces entire body)
// ─────────────────────────────────────────────────────────────────────────────

class _FullErrorView extends StatelessWidget {
  const _FullErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded, size: 52.sp, color: AppColors.slate300),
            SizedBox(height: 14.h),
            Text(
              'Could not load booking details',
              style: AppTextStyles.headingSM.copyWith(color: AppColors.slate700),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.l10n.retryAction),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Route header
// ─────────────────────────────────────────────────────────────────────────────

class _RouteHeader extends StatelessWidget {
  const _RouteHeader({required this.booking});
  final BookingDetail booking;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              booking.origin,
              style: AppTextStyles.headingMD.copyWith(
                color: AppColors.slate900,
                fontWeight: FontWeight.w700,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 18.sp,
                color: AppColors.slate400,
              ),
            ),
            Text(
              booking.destination,
              style: AppTextStyles.headingMD.copyWith(
                color: AppColors.slate900,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        Row(
          children: [
            Text(
              'Ref: ',
              style: AppTextStyles.bodySM.copyWith(color: AppColors.slate400),
            ),
            Text(
              booking.ref,
              style: AppTextStyles.bodySM.copyWith(
                color: AppColors.slate700,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 12.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: booking.status.bgColor,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                booking.status.label,
                style: AppTextStyles.labelSM.copyWith(
                  color: booking.status.color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// QR code card — with live PDF download
// ─────────────────────────────────────────────────────────────────────────────

class _QrCard extends ConsumerStatefulWidget {
  const _QrCard({required this.bookingId});
  final String bookingId;

  @override
  ConsumerState<_QrCard> createState() => _QrCardState();
}

class _QrCardState extends ConsumerState<_QrCard> {
  bool _isDownloading = false;

  Future<void> _downloadPdf() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      final dio = ref.read(dioClientProvider);

      // ── 1. Fetch binary PDF ──────────────────────────────────────────────
      final response = await dio.get<List<int>>(
        '/bookings/${widget.bookingId}/pdf',
        queryParameters: {'lang': 'en'},
        options: Options(
          responseType: ResponseType.bytes,
          // Override the default Accept header so the server returns PDF
          headers: {'Accept': 'application/pdf'},
        ),
      );

      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw Exception('Empty PDF response from server.');
      }

      // ── 2. Save to local documents directory ────────────────────────────
      final dir = await getApplicationDocumentsDirectory();
      final filePath = '${dir.path}/booking_${widget.bookingId}.pdf';
      final file = File(filePath);
      await file.writeAsBytes(bytes, flush: true);

      // ── 3. Open file with system viewer ─────────────────────────────────
      final result = await OpenFilex.open(filePath);

      if (!mounted) return;

      if (result.type != ResultType.done) {
        // File was saved but the viewer failed — show the path so the user
        // can locate the file manually.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'PDF saved but could not open viewer: ${result.message}',
            ),
            backgroundColor: AppColors.warning,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.pdfDownloaded),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } on DioException catch (e) {
      if (!mounted) return;
      final msg = (e.response?.data is Map
              ? e.response!.data['message'] as String?
              : null) ??
          e.message ??
          'Failed to download PDF.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppColors.error),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.slate100),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Pickup QR Code',
            style: AppTextStyles.labelLG.copyWith(
              color: AppColors.slate900,
              fontWeight: FontWeight.w700,
            ),
          ),

          SizedBox(height: 16.h),

          QrImageView(
            data: widget.bookingId,
            version: QrVersions.auto,
            errorCorrectionLevel: QrErrorCorrectLevel.H,
            size: 180.w,
            backgroundColor: AppColors.white,
            eyeStyle: const QrEyeStyle(
              eyeShape: QrEyeShape.square,
              color: Colors.black,
            ),
            dataModuleStyle: const QrDataModuleStyle(
              dataModuleShape: QrDataModuleShape.square,
              color: Colors.black,
            ),
          ),

          SizedBox(height: 12.h),

          Text(
            'Show this QR code during pickup',
            style: AppTextStyles.bodySM.copyWith(color: AppColors.slate400),
          ),

          SizedBox(height: 16.h),

          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: _isDownloading
                      ? AppColors.slate200
                      : AppColors.slate200,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
              ),
              onPressed: _isDownloading ? null : _downloadPdf,
              icon: _isDownloading
                  ? SizedBox(
                      width: 16.sp,
                      height: 16.sp,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.5,
                        color: AppColors.slate400,
                      ),
                    )
                  : Icon(
                      Icons.download_rounded,
                      size: 16.sp,
                      color: AppColors.slate600,
                    ),
              label: Text(
                _isDownloading ? 'Downloading...' : 'Download PDF',
                style: AppTextStyles.buttonMD.copyWith(
                  color: _isDownloading ? AppColors.slate400 : AppColors.slate700,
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
// Shipment status timeline — now driven by BookingTimelineResponse
// ─────────────────────────────────────────────────────────────────────────────

class _ShipmentTimeline extends StatelessWidget {
  const _ShipmentTimeline({required this.events});
  final List<StatusEvent> events;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shipment Status',
          style: AppTextStyles.headingSM.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),

        SizedBox(height: 16.h),

        Container(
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
            children: events.asMap().entries.map((e) {
              final isLast = e.key == events.length - 1;
              return _TimelineItem(event: e.value, isLast: isLast);
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({required this.event, required this.isLast});
  final StatusEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Icon + vertical line ─────────────────
          SizedBox(
            width: 28.w,
            child: Column(
              children: [
                Container(
                  width: 24.w,
                  height: 24.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: event.isDone ? AppColors.success : AppColors.white,
                    border: Border.all(
                      color:
                          event.isDone ? AppColors.success : AppColors.slate300,
                      width: 2,
                    ),
                  ),
                  child: event.isDone
                      ? Icon(Icons.check_rounded, size: 12.sp, color: AppColors.white)
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: event.isDone
                          ? AppColors.success.withOpacity(0.4)
                          : AppColors.slate200,
                    ),
                  ),
              ],
            ),
          ),

          SizedBox(width: 14.w),

          // ── Label + timestamp ────────────────────
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.label,
                    style: AppTextStyles.labelLG.copyWith(
                      color:
                          event.isDone ? AppColors.slate900 : AppColors.slate400,
                      fontWeight:
                          event.isDone ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  if (event.timestamp != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      event.timestamp!,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.slate400,
                      ),
                    ),
                  ],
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
// Parcel summary
// ─────────────────────────────────────────────────────────────────────────────

class _ParcelSummary extends StatelessWidget {
  const _ParcelSummary({required this.booking});
  final BookingDetail booking;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Parcel Summary',
          style: AppTextStyles.headingSM.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),

        SizedBox(height: 14.h),

        Container(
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
              ...booking.parcels.map((p) => _ParcelRow(parcel: p)),

              Container(
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(AppRadius.xl),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Weight',
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.slate400),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            '${booking.totalWeight.toInt()}kg',
                            style: AppTextStyles.labelLG.copyWith(
                              color: AppColors.slate900,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Total Value',
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.slate400),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            '€${booking.totalValue.toInt()}',
                            style: AppTextStyles.labelLG.copyWith(
                              color: AppColors.slate900,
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
        ),
      ],
    );
  }
}

class _ParcelRow extends StatelessWidget {
  const _ParcelRow({required this.parcel});
  final BookedParcel parcel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.slate100)),
      ),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: AppColors.primary50,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              size: 17.sp,
              color: AppColors.primary,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      parcel.label,
                      style: AppTextStyles.labelLG.copyWith(
                        color: AppColors.slate900,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '€${parcel.cost.toInt()}',
                      style: AppTextStyles.labelLG.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  parcel.category,
                  style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Icon(
                      Icons.luggage_outlined,
                      size: 12.sp,
                      color: AppColors.slate400,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      '${parcel.weightKg.toInt()}kg',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.slate600,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Icon(
                      Icons.attach_money_rounded,
                      size: 12.sp,
                      color: AppColors.slate400,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'Value: €${parcel.declaredValue.toInt()}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.slate600,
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

// ─────────────────────────────────────────────────────────────────────────────
// Payment details — fully dynamic
// ─────────────────────────────────────────────────────────────────────────────

class _PaymentDetails extends ConsumerStatefulWidget {
  const _PaymentDetails({
    required this.bookingId,
    required this.summary,
  });

  final String bookingId;
  final PaymentSummary summary;

  @override
  ConsumerState<_PaymentDetails> createState() => _PaymentDetailsState();
}

class _PaymentDetailsState extends ConsumerState<_PaymentDetails> {
  bool _isCheckoutLoading = false;

  Future<void> _pay(PaymentOption option) async {
    setState(() => _isCheckoutLoading = true);
    final checkout = await ref
        .read(paymentProvider.notifier)
        .fetchCheckout(bookingId: widget.bookingId, option: option);
    if (!mounted) return;
    setState(() => _isCheckoutLoading = false);

    if (checkout != null) {
      context.push(AppRoutes.paymentWebView, extra: <String, dynamic>{
        'url': checkout.checkoutUrl,
        'bookingId': widget.bookingId,
      });
    } else {
      final err = ref.read(paymentProvider).errorMessage ?? 'Payment failed.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Details',
          style: AppTextStyles.headingSM.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),

        SizedBox(height: 14.h),

        Container(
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
              // ── Amount summary row ───────────────────
              _AmountRow(summary: summary),

              SizedBox(height: 16.h),
              Divider(height: 1, color: AppColors.slate100),
              SizedBox(height: 16.h),

              // ── Payment action section ───────────────
              if (summary.isPaidInFull)
                _PaidInFullBadge(totalPrice: summary.totalPrice)
              else
                _PaymentActions(
                  summary: summary,
                  isLoading: _isCheckoutLoading,
                  onPayTotal: () => _pay(PaymentOption.total),
                  onPayMinimum: () => _pay(PaymentOption.minimum),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Amount summary (shows differently per payment status) ────────────────────

class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.summary});
  final PaymentSummary summary;

  @override
  Widget build(BuildContext context) {
    if (summary.isPaidInFull) {
      return _SummaryTile(
        bgColor: AppColors.success.withOpacity(0.06),
        borderColor: AppColors.success.withOpacity(0.20),
        label: context.l10n.totalPaid,
        amount: summary.totalPrice,
        amountColor: AppColors.success,
      );
    }

    if (summary.isPartiallyPaid) {
      return Column(
        children: [
          _SummaryTile(
            bgColor: AppColors.primary.withOpacity(0.06),
            borderColor: AppColors.primary.withOpacity(0.20),
            label: context.l10n.paidSoFar,
            amount: summary.netPaid,
            amountColor: AppColors.primary,
          ),
          SizedBox(height: 8.h),
          _SummaryTile(
            bgColor: AppColors.warning.withOpacity(0.06),
            borderColor: AppColors.warning.withOpacity(0.20),
            label: context.l10n.remaining,
            amount: summary.bookingRemainingAmount,
            amountColor: AppColors.warning,
          ),
        ],
      );
    }

    // UNPAID
    return _SummaryTile(
      bgColor: AppColors.slate50,
      borderColor: AppColors.slate200,
      label: context.l10n.totalAmount,
      amount: summary.totalPrice,
      amountColor: AppColors.slate700,
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.bgColor,
    required this.borderColor,
    required this.label,
    required this.amount,
    required this.amountColor,
  });

  final Color bgColor;
  final Color borderColor;
  final String label;
  final double amount;
  final Color amountColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.labelLG.copyWith(
              color: AppColors.slate700,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '€${amount.toStringAsFixed(2)}',
            style: AppTextStyles.headingSM.copyWith(
              color: amountColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Paid in full badge ────────────────────────────────────────────────────────

class _PaidInFullBadge extends StatelessWidget {
  const _PaidInFullBadge({required this.totalPrice});
  final double totalPrice;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36.w,
          height: 36.w,
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10.r),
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
                'Payment Complete',
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                'Full amount of €${totalPrice.toStringAsFixed(2)} has been paid',
                style: AppTextStyles.caption.copyWith(color: AppColors.slate500),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Payment action buttons (UNPAID / PARTIALLY_PAID) ─────────────────────────

class _PaymentActions extends StatelessWidget {
  const _PaymentActions({
    required this.summary,
    required this.isLoading,
    required this.onPayTotal,
    required this.onPayMinimum,
  });

  final PaymentSummary summary;
  final bool isLoading;
  final VoidCallback onPayTotal;
  final VoidCallback onPayMinimum;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (summary.isPartiallyPaid) ...[
          Text(
            'Continue Payment',
            style: AppTextStyles.labelMD.copyWith(
              color: AppColors.slate600,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 10.h),
        ],

        if (isLoading)
          const Center(child: CircularProgressIndicator())
        else
          Column(
            children: [
              // Pay Total button
              if (summary.canPayTotal)
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: ElevatedButton(
                    onPressed: onPayTotal,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Pay Total — €${summary.totalPrice.toStringAsFixed(2)}',
                      style: AppTextStyles.buttonMD.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

              if (summary.canPayTotal && summary.canPayMinimum)
                SizedBox(height: 10.h),

              // Pay Minimum button
              if (summary.canPayMinimum)
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: OutlinedButton(
                    onPressed: onPayMinimum,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                      ),
                    ),
                    child: Text(
                      'Pay Minimum — €${summary.minimumDue.toStringAsFixed(2)}',
                      style: AppTextStyles.buttonMD.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Contact support footer
// ─────────────────────────────────────────────────────────────────────────────

class _ContactSupport extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Text(
            'Need help with your booking?',
            style: AppTextStyles.bodySM.copyWith(color: AppColors.slate400),
          ),
          SizedBox(height: 6.h),
          GestureDetector(
            onTap: () {/* TODO */},
            child: Text(
              'Contact Support',
              style: AppTextStyles.labelLG.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
