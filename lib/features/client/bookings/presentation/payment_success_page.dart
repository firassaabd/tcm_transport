import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/router/app_router.dart';
import 'package:tcm_transport/features/client/bookings/application/booking_controller.dart';
import 'package:tcm_transport/features/client/bookings/data/my_bookings_provider.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';
import '../../../../core/l10n/l10n_extension.dart';

class PaymentSuccessPage extends ConsumerStatefulWidget {
  const PaymentSuccessPage({
    super.key,
    required this.bookingId,
    this.paymentOption = 'total',
  });

  final String bookingId;
  final String paymentOption;

  @override
  ConsumerState<PaymentSuccessPage> createState() => _PaymentSuccessPageState();
}

class _PaymentSuccessPageState extends ConsumerState<PaymentSuccessPage>
    with TickerProviderStateMixin {
  late final AnimationController _rippleCtrl;
  late final AnimationController _checkCtrl;
  late final Animation<double> _checkScale;
  late final Animation<double> _checkFade;

  @override
  void initState() {
    super.initState();

    // Ripple animation — infinite pulse
    _rippleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    // Checkmark bounce-in
    _checkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _checkScale = CurvedAnimation(parent: _checkCtrl, curve: Curves.elasticOut);
    _checkFade = CurvedAnimation(parent: _checkCtrl, curve: Curves.easeOut);
    _checkCtrl.forward();
  }

  @override
  void dispose() {
    _rippleCtrl.dispose();
    _checkCtrl.dispose();
    // Reset booking state when leaving
    ref.read(bookingControllerProvider.notifier).reset();
    super.dispose();
  }

  /// Short booking reference: first segment of the UUID (before the first '-').
  String get _shortRef {
    if (widget.bookingId.isEmpty) return '—';
    return widget.bookingId.split('-').first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bookingAsync = ref.watch(singleBookingProvider(widget.bookingId));

    return PopScope(
      canPop: false, // prevent back — user must use the CTAs
      child: Scaffold(
        backgroundColor: const Color(0xFFF0FDF4),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
            child: Column(
              children: [
                SizedBox(height: 60.h),

                // ── Animated checkmark ─────────────────
                _AnimatedCheckmark(
                  rippleCtrl: _rippleCtrl,
                  checkScale: _checkScale,
                  checkFade: _checkFade,
                ),

                SizedBox(height: 32.h),

                // ── Title ──────────────────────────────
                Text(
                  'Payment Successful',
                  style: AppTextStyles.displaySmall.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 10.h),

                Text(
                  'Your shipment has been booked\nsuccessfully.',
                  style: AppTextStyles.bodyMD.copyWith(
                    color: AppColors.slate500,
                    height: 1.55,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 32.h),

                // ── Booking reference card ─────────────
                bookingAsync.when(
                  loading: () => _BookingReferenceCard(
                    bookingRef: _shortRef,
                    origin: '…',
                    destination: '…',
                    totalAmount: 0,
                    isLoading: true,
                  ),
                  error: (err, st) => _BookingReferenceCard(
                    bookingRef: _shortRef,
                    origin: '—',
                    destination: '—',
                    totalAmount: 0,
                    isLoading: false,
                  ),
                  data: (booking) => _BookingReferenceCard(
                    bookingRef: _shortRef,
                    origin: booking.trip.departureCity,
                    destination: booking.trip.arrivalCity,
                    totalAmount: widget.paymentOption == 'total'
                        ? booking.totalPrice
                        : booking.prepaidAmount,
                    isLoading: false,
                  ),
                ),

                SizedBox(height: 36.h),

                // ── View Booking button ────────────────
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
                    onPressed: bookingAsync.asData == null
                        ? null
                        : () {
                            final booking =
                                bookingAsync.asData!.value.toBookingDetail();
                            context.push(
                              '${AppRoutes.bookingDetail}/${booking.id}',
                              extra: booking,
                            );
                          },
                    child: Text(
                      context.l10n.viewBooking,
                      style: AppTextStyles.buttonLG.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 12.h),

                // ── Back to Home button ────────────────
                SizedBox(
                  width: double.infinity,
                  height: AppSizes.buttonHeightLG,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        side: const BorderSide(color: AppColors.slate200),
                      ),
                    ),
                    onPressed: () => context.go(AppRoutes.clientHome),
                    child: Text(
                      context.l10n.backToHome,
                      style: AppTextStyles.buttonLG.copyWith(
                        color: AppColors.slate700,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 28.h),

                // ── Email confirmation note ────────────
                Text(
                  'A confirmation email has been sent to your\nregistered email address.',
                  style: AppTextStyles.bodySM.copyWith(
                    color: AppColors.slate400,
                    height: 1.55,
                  ),
                  textAlign: TextAlign.center,
                ),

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
// Animated checkmark with 3 ripple rings
// ─────────────────────────────────────────────────────────────────────────────

class _AnimatedCheckmark extends StatelessWidget {
  const _AnimatedCheckmark({
    required this.rippleCtrl,
    required this.checkScale,
    required this.checkFade,
  });

  final AnimationController rippleCtrl;
  final Animation<double> checkScale;
  final Animation<double> checkFade;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: rippleCtrl,
      builder: (_, child) {
        return SizedBox(
          width: 160.w,
          height: 160.w,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _Ring(
                progress: (rippleCtrl.value + 0.3) % 1.0,
                maxRadius: 80.w,
                color: AppColors.success,
              ),
              _Ring(
                progress: (rippleCtrl.value + 0.15) % 1.0,
                maxRadius: 70.w,
                color: AppColors.success,
              ),
              _Ring(
                progress: rippleCtrl.value,
                maxRadius: 60.w,
                color: AppColors.success,
              ),
              child!,
            ],
          ),
        );
      },
      child: ScaleTransition(
        scale: checkScale,
        child: FadeTransition(
          opacity: checkFade,
          child: Container(
            width: 72.w,
            height: 72.w,
            decoration: BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.success.withOpacity(0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              Icons.check_rounded,
              size: 36.sp,
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({
    required this.progress,
    required this.maxRadius,
    required this.color,
  });

  final double progress;
  final double maxRadius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final radius = maxRadius * progress;
    final opacity = (1.0 - progress).clamp(0.0, 1.0) * 0.25;

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(opacity),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Booking reference card
// ─────────────────────────────────────────────────────────────────────────────

class _BookingReferenceCard extends StatelessWidget {
  const _BookingReferenceCard({
    required this.bookingRef,
    required this.origin,
    required this.destination,
    required this.totalAmount,
    required this.isLoading,
  });

  final String bookingRef;
  final String origin;
  final String destination;
  final double totalAmount;
  final bool isLoading;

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
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Booking reference
          Text(
            context.l10n.bookingReference,
            style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
          ),
          SizedBox(height: 6.h),
          Text(
            bookingRef,
            style: AppTextStyles.headingMD.copyWith(
              color: AppColors.slate900,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),

          SizedBox(height: 20.h),
          Divider(height: 1, color: AppColors.slate100),
          SizedBox(height: 20.h),

          // Route
          isLoading
              ? SizedBox(
                  height: 20.h,
                  width: 160.w,
                  child: LinearProgressIndicator(
                    backgroundColor: AppColors.slate100,
                    color: AppColors.primary.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(100),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      origin,
                      style: AppTextStyles.headingSM.copyWith(
                        color: AppColors.slate900,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 18.sp,
                        color: AppColors.slate400,
                      ),
                    ),
                    Text(
                      destination,
                      style: AppTextStyles.headingSM.copyWith(
                        color: AppColors.slate900,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),

          SizedBox(height: 16.h),

          // Amount Paid chip
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.06),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.success.withOpacity(0.20)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Amount Paid',
                  style: AppTextStyles.labelLG.copyWith(
                    color: AppColors.slate700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                isLoading
                    ? SizedBox(
                        width: 60.w,
                        height: 16.h,
                        child: LinearProgressIndicator(
                          backgroundColor: AppColors.slate100,
                          color: AppColors.success.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(100),
                        ),
                      )
                    : Text(
                        '€${totalAmount.toStringAsFixed(2)}',
                        style: AppTextStyles.headingSM.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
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
