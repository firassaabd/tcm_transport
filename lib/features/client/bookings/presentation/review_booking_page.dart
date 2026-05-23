import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/features/client/bookings/application/booking_controller.dart';
import 'package:tcm_transport/features/client/bookings/data/create_booking_provider.dart';
import 'package:tcm_transport/features/client/bookings/data/payment_provider.dart';
import 'package:tcm_transport/features/client/bookings/data/models/booking_model.dart';
import 'package:tcm_transport/features/client/bookings/presentation/widgets/payment_bottom_sheet.dart';
import 'package:tcm_transport/features/client/profile/application/recipient_controller.dart';
import 'package:tcm_transport/features/client/profile/data/models/recipient_models.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';
import '../../../../core/l10n/l10n_extension.dart';

class ReviewBookingPage extends ConsumerStatefulWidget {
  const ReviewBookingPage({super.key});

  @override
  ConsumerState<ReviewBookingPage> createState() => _ReviewBookingPageState();
}

class _ReviewBookingPageState extends ConsumerState<ReviewBookingPage> {
  final _promoCtrl = TextEditingController();
  bool _parcelsExpanded = false;
  bool _promoApplied = false;

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(bookingControllerProvider);
    final ctrl = ref.read(bookingControllerProvider.notifier);

    if (state.detail == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final detail = state.detail!;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
          color: AppColors.slate800,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePadding,
                vertical: 4.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Title ──────────────────────────────
                  Text(
                    'Review & Confirm',
                    style: AppTextStyles.displaySmall.copyWith(
                      color: AppColors.slate900,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Please review your booking details before proceeding',
                    style: AppTextStyles.bodyMD.copyWith(
                      color: AppColors.slate500,
                      height: 1.4,
                    ),
                  ),

                  SizedBox(height: 24.h),

                  // ── Trip Details card ─────────────────
                  _ReviewCard(
                    iconData: Icons.location_on_outlined,
                    iconColor: AppColors.primary,
                    iconBg: AppColors.primary50,
                    title: context.l10n.tripDetails,
                    child: _TripDetailsContent(state: state),
                  ),

                  SizedBox(height: 14.h),

                  // ── Receiver card ─────────────────────
                  _ReviewCard(
                    iconData: Icons.person_outline_rounded,
                    iconColor: AppColors.secondary,
                    iconBg: AppColors.secondary100,
                    title: 'Receiver',
                    child: _ReceiverContent(
                    receiver: ref
                        .watch(recipientsProvider)
                        .value
                        ?.where((r) => r.id == state.selectedReceiverId)
                        .firstOrNull,
                  ),
                  ),

                  SizedBox(height: 14.h),

                  // ── Parcels card (collapsible) ─────────
                  _ParcelsCard(
                    state: state,
                    expanded: _parcelsExpanded,
                    onToggle: () =>
                        setState(() => _parcelsExpanded = !_parcelsExpanded),
                  ),

                  SizedBox(height: 14.h),

                  // ── Price Summary card ────────────────
                  _PriceSummaryCard(
                    state: state,
                    promoCtrl: _promoCtrl,
                    promoApplied: _promoApplied,
                    onApplyPromo: () {
                      if (_promoCtrl.text.trim().isNotEmpty) {
                        ctrl.setPromoCode(_promoCtrl.text.trim());
                        setState(() => _promoApplied = true);
                      }
                    },
                  ),

                  SizedBox(height: 100.h),
                ],
              ),
            ),
          ),

          // ── Sticky pay bar ───────────────────────────
          _PayBar(state: state),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Generic review card shell
// ─────────────────────────────────────────────────────────────────────────────

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.iconData,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.child,
  });

  final IconData iconData;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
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
          Row(
            children: [
              Container(
                width: 34.w,
                height: 34.w,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(iconData, size: 17.sp, color: iconColor),
              ),
              SizedBox(width: 10.w),
              Text(
                title,
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.slate900,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          child,
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Trip details content
// ─────────────────────────────────────────────────────────────────────────────

class _TripDetailsContent extends StatelessWidget {
  const _TripDetailsContent({required this.state});
  final BookingFormState state;

  @override
  Widget build(BuildContext context) {
    final detail = state.detail!;
    final trip = detail.trip;

    return Column(
      children: [
        // Route — uses the user-selected stops (city intercept)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              state.pickupStop,
              style: AppTextStyles.headingMD.copyWith(
                color: AppColors.slate900,
                fontWeight: FontWeight.w700,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 20.sp,
                color: AppColors.slate400,
              ),
            ),
            Text(
              state.deliveryStop,
              style: AppTextStyles.headingMD.copyWith(
                color: AppColors.slate900,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),

        SizedBox(height: 16.h),
        Divider(height: 1, color: AppColors.slate100),
        SizedBox(height: 12.h),

        _DetailRow(
          icon: Icons.calendar_today_outlined,
          label: context.l10n.departure,
          value: DateFormat('MMM d, yyyy').format(trip.departureDate),
        ),
        SizedBox(height: 10.h),
        _DetailRow(
          icon: Icons.access_time_rounded,
          label: context.l10n.estArrival,
          value: DateFormat('MMM d, yyyy').format(detail.estimatedArrival),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14.sp, color: AppColors.slate400),
        SizedBox(width: 8.w),
        Text(
          label,
          style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
        ),
        const Spacer(),
        Text(
          value,
          style: AppTextStyles.labelLG.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Receiver content
// ─────────────────────────────────────────────────────────────────────────────

class _ReceiverContent extends StatelessWidget {
  const _ReceiverContent({required this.receiver});
  final Recipient? receiver;

  @override
  Widget build(BuildContext context) {
    if (receiver == null) {
      return Text(
        'No receiver selected',
        style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Name',
          style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
        ),
        SizedBox(height: 4.h),
        Text(
          receiver!.fullName,
          style: AppTextStyles.headingSM.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),

        if (receiver!.phone.isNotEmpty) ...[
          SizedBox(height: 10.h),
          Row(
            children: [
              Icon(Icons.phone_outlined, size: 14.sp, color: AppColors.slate400),
              SizedBox(width: 6.w),
              Text(
                receiver!.phone,
                style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate700),
              ),
            ],
          ),
        ],

        if (receiver!.address.isNotEmpty) ...[
          SizedBox(height: 12.h),
          Divider(height: 1, color: AppColors.slate100),
          SizedBox(height: 10.h),
          Text(
            'Delivery Address',
            style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
          ),
          SizedBox(height: 4.h),
          Text(
            receiver!.address,
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate700),
          ),
          Text(
            receiver!.cityCountry,
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate700),
          ),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Parcels collapsible card
// ─────────────────────────────────────────────────────────────────────────────

class _ParcelsCard extends StatelessWidget {
  const _ParcelsCard({
    required this.state,
    required this.expanded,
    required this.onToggle,
  });

  final BookingFormState state;
  final bool expanded;
  final VoidCallback onToggle;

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
      child: Column(
        children: [
          // Header — tappable
          GestureDetector(
            onTap: onToggle,
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  Container(
                    width: 34.w,
                    height: 34.w,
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
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.parcelsSection,
                          style: AppTextStyles.labelLG.copyWith(
                            color: AppColors.slate900,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${state.parcels.length} parcel${state.parcels.length != 1 ? 's' : ''} · ${state.totalWeightKg.toInt()}kg total',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.slate400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.slate400,
                    size: 20.sp,
                  ),
                ],
              ),
            ),
          ),

          if (expanded) ...[
            Divider(height: 1, color: AppColors.slate100),
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                children: state.parcels.asMap().entries.map((e) {
                  final p = e.value;
                  return Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: Row(
                      children: [
                        Container(
                          width: 28.w,
                          height: 28.w,
                          decoration: BoxDecoration(
                            color: AppColors.slate100,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Center(
                            child: Text(
                              '${e.key + 1}',
                              style: AppTextStyles.labelSM.copyWith(
                                color: AppColors.slate600,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${p.weightKg % 1 == 0 ? p.weightKg.toInt() : p.weightKg} kg',
                                style: AppTextStyles.labelLG.copyWith(
                                  color: AppColors.slate800,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (p.description.isNotEmpty)
                                Text(
                                  p.description,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.slate400,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Price summary card with promo code
// ─────────────────────────────────────────────────────────────────────────────

class _PriceSummaryCard extends StatelessWidget {
  const _PriceSummaryCard({
    required this.state,
    required this.promoCtrl,
    required this.promoApplied,
    required this.onApplyPromo,
  });

  final BookingFormState state;
  final TextEditingController promoCtrl;
  final bool promoApplied;
  final VoidCallback onApplyPromo;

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
            'Price Summary',
            style: AppTextStyles.headingSM.copyWith(
              color: AppColors.slate900,
              fontWeight: FontWeight.w700,
            ),
          ),

          SizedBox(height: 14.h),

          _SummaryLine(
            label:
                'Subtotal (${state.parcels.length} parcel${state.parcels.length != 1 ? 's' : ''})',
            amount: '€${state.subtotal.toInt()}',
          ),


          SizedBox(height: 8.h),
          _SummaryLine(
            label: context.l10n.serviceFee,
            amount: '€${state.serviceFee.toInt()}',
          ),

          if (state.insuranceFee > 0) ...[
            SizedBox(height: 8.h),
            _SummaryLine(
              label: context.l10n.insuranceFee,
              amount: '€${state.insuranceFee.toInt()}',
            ),
          ],

          SizedBox(height: 16.h),

          // Promo code row
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: promoCtrl,
                  style: AppTextStyles.bodyMD.copyWith(
                    color: AppColors.slate900,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter promo code',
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
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: promoApplied
                      ? AppColors.success
                      : AppColors.primary,
                  elevation: 0,
                  minimumSize: Size(70.w, 46.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
                onPressed: promoApplied ? null : onApplyPromo,
                child: Text(
                  promoApplied ? '✓' : context.l10n.applyPromo,
                  style: AppTextStyles.buttonMD.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),
          Divider(height: 1, color: AppColors.slate100),
          SizedBox(height: 14.h),

          // Total amount
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColors.slate50,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.totalAmount,
                  style: AppTextStyles.labelLG.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '€${state.total.toInt()}',
                  style: AppTextStyles.headingSM.copyWith(
                    color: AppColors.primary,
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

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, required this.amount});
  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
        ),
        Text(
          amount,
          style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate800),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sticky pay bar — Pay Now + Pay Minimum
// ─────────────────────────────────────────────────────────────────────────────

class _PayBar extends ConsumerWidget {
  const _PayBar({required this.state});
  final BookingFormState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingId =
        ref.watch(createBookingProvider.select((s) => s.bookingId)) ?? '';
    final summaryState = ref.watch(paymentSummaryProvider);
    final summary = summaryState.summary;

    // Use API values; fall back to nothing while loading
    final totalPrice = summary?.totalPrice ?? 0.0;
    final minimumDue = summary?.minimumDue ?? 0.0;
    final currency = summary?.currency ?? 'EUR';
    final canPayTotal = summary?.canPayTotal ?? false;
    final canPayMinimum = summary?.canPayMinimum ?? false;

    final currencySymbol = currency == 'EUR' ? '€' : currency;

    if (summaryState.isLoading) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.slate100)),
        ),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          20.h,
          AppSpacing.pagePadding,
          20.h + MediaQuery.of(context).padding.bottom,
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return Container(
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
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        12.h,
        AppSpacing.pagePadding,
        12.h + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Pay Total button
          SizedBox(
            width: double.infinity,
            height: AppSizes.buttonHeightLG,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: canPayTotal
                    ? AppColors.primary
                    : AppColors.primary.withOpacity(0.4),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              onPressed: (bookingId.isEmpty || !canPayTotal)
                  ? null
                  : () => showPaymentBottomSheet(
                        context: context,
                        bookingId: bookingId,
                        totalAmount: totalPrice,
                        minimumAmount: minimumDue,
                      ),
              child: Text(
                'Pay Total — $currencySymbol${totalPrice.toStringAsFixed(2)}',
                style: AppTextStyles.buttonLG.copyWith(color: AppColors.white),
              ),
            ),
          ),

          SizedBox(height: 10.h),

          // Pay Minimum
          GestureDetector(
            onTap: (bookingId.isEmpty || !canPayMinimum)
                ? null
                : () => showPaymentBottomSheet(
                      context: context,
                      bookingId: bookingId,
                      totalAmount: totalPrice,
                      minimumAmount: minimumDue,
                    ),
            child: Text(
              'Pay Minimum — $currencySymbol${minimumDue.toStringAsFixed(2)}',
              style: AppTextStyles.bodyMD.copyWith(
                color: (bookingId.isEmpty || !canPayMinimum)
                    ? AppColors.slate400
                    : AppColors.slate700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          SizedBox(height: 4.h),

          Text(
            'Pay app fees now, shipping cost to delivery partner later',
            style: AppTextStyles.caption.copyWith(color: AppColors.slate400),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
