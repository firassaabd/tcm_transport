import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/router/app_router.dart';
import 'package:tcm_transport/features/client/bookings/application/booking_controller.dart';
import 'package:tcm_transport/features/client/bookings/data/create_booking_provider.dart';
import 'package:tcm_transport/features/client/bookings/data/payment_provider.dart';
import 'package:tcm_transport/features/client/bookings/data/logistics_options_provider.dart';
import 'package:tcm_transport/features/client/bookings/data/models/booking_model.dart';
import 'package:tcm_transport/features/client/profile/application/profile_controller.dart';
import 'package:tcm_transport/features/client/profile/application/recipient_controller.dart';
import 'package:tcm_transport/features/client/profile/data/models/profile_model.dart';
import 'package:tcm_transport/features/client/profile/data/models/recipient_models.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';

class BookShipmentPage extends ConsumerStatefulWidget {
  const BookShipmentPage({super.key});

  @override
  ConsumerState<BookShipmentPage> createState() => _BookShipmentPageState();
}

class _BookShipmentPageState extends ConsumerState<BookShipmentPage> {
  @override
  void initState() {
    super.initState();
    // Reset logistics options whenever this page is opened fresh
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(logisticsOptionsProvider.notifier).reset();
    });
  }

  // Called whenever the 3 pre-conditions are all met
  void _maybeCallOptionsApi(BookingFormState state) {
    if (!state.readyForOptionsApi) return;
    final trip = state.detail?.trip;
    if (trip == null) return;

    final recipients = ref.read(recipientsProvider).value ?? [];
    final recipient = recipients
        .where((r) => r.id == state.selectedReceiverId)
        .firstOrNull;
    if (recipient == null) return;

    final profile = ref.read(profileProvider).value;
    final clientId = profile?.user.id ?? '';

    ref.read(logisticsOptionsProvider.notifier).fetch(
      LogisticsOptionsRequest(
        clientId: clientId,
        tripId: trip.id,
        senderAddressId: state.selectedSenderAddressId!,
        recipientId: state.selectedReceiverId!,
        parcels: state.parcels,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(bookingControllerProvider);
    final ctrl = ref.read(bookingControllerProvider.notifier);
    final logisticsState = ref.watch(logisticsOptionsProvider);

    if (state.detail == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          _TripHeaderStrip(state: state, ctrl: ctrl),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePadding,
                vertical: 20.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Book Shipment',
                    style: AppTextStyles.displaySmall.copyWith(
                      color: AppColors.slate900,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // ── 1. Receiver ─────────────────────────
                  _ReceiverSection(state: state, ctrl: ctrl),

                  SizedBox(height: 20.h),

                  // ── 2. Sender address ───────────────────
                  _SenderAddressSection(
                    state: state,
                    onSelected: (id) {
                      ctrl.selectSenderAddress(id);
                      // Re-check after selection
                      final updated = state.copyWith(selectedSenderAddressId: id);
                      if (updated.readyForOptionsApi) {
                        _maybeCallOptionsApi(updated);
                      }
                    },
                  ),

                  SizedBox(height: 20.h),

                  // ── 3. Parcels ──────────────────────────
                  _ParcelsSection(
                    state: state,
                    ctrl: ctrl,
                    onConfirm: () {
                      ctrl.confirmParcels();
                      final updated = state.copyWith(parcelsConfirmed: true);
                      if (updated.readyForOptionsApi) {
                        _maybeCallOptionsApi(updated);
                      }
                    },
                  ),

                  // ── Dynamic options (shown only when ready) ──
                  if (state.readyForOptionsApi) ...[
                    SizedBox(height: 20.h),

                    if (logisticsState.isLoading)
                      const Center(child: CircularProgressIndicator()),

                    if (logisticsState.errorMessage != null &&
                        !logisticsState.isLoading)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        child: Text(
                          logisticsState.errorMessage!,
                          style: AppTextStyles.bodySM.copyWith(
                            color: AppColors.error,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),

                    if (logisticsState.hasLoaded) ...[
                      // ── Pickup options ──────────────────
                      _DynamicOptionsSection(
                        iconData: Icons.upload_rounded,
                        iconColor: AppColors.secondary,
                        iconBg: AppColors.secondary100,
                        title: 'Pickup Method',
                        subtitle: 'How we collect your parcel at departure',
                        options: logisticsState.pickupOptions
                            .map(
                              (o) => _DynamicOptionItem(
                                label: o.label,
                                subtitle: o.subtitle,
                                distanceKm: o.distanceKm,
                                price: o.price,
                                isFree: (o.price == null || o.price == 0),
                                icon: _pickupIcon(o.option),
                                isSelected:
                                    state.selectedPickupOption == o.label,
                                onTap: () => ctrl.selectPickupOption(
                                  o.label,
                                  price: o.price ?? 0,
                                ),
                              ),
                            )
                            .toList(),
                      ),

                      SizedBox(height: 20.h),

                      // ── Delivery options ────────────────
                      _DynamicOptionsSection(
                        iconData: Icons.download_rounded,
                        iconColor: AppColors.primary,
                        iconBg: AppColors.primary50,
                        title: 'Delivery Method',
                        subtitle: 'How the parcel reaches the receiver',
                        options: logisticsState.deliveryOptions
                            .map(
                              (o) => _DynamicOptionItem(
                                label: o.label,
                                subtitle: o.subtitle,
                                distanceKm: o.distanceKm,
                                price: o.price,
                                isFree: (o.price == null || o.price == 0),
                                icon: _deliveryIcon(o.option),
                                isSelected:
                                    state.selectedDeliveryOption == o.label,
                                onTap: () => ctrl.selectDeliveryOption(
                                  o.label,
                                  price: o.price ?? 0,
                                ),
                              ),
                            )
                            .toList(),
                      ),

                      SizedBox(height: 20.h),

                      // ── Insurance ───────────────────────
                      _SectionCard(
                        iconData: Icons.shield_outlined,
                        iconColor: AppColors.primary,
                        iconBg: AppColors.primary50,
                        title: 'Insurance',
                        subtitle: 'Optional coverage for your shipment',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Dynamic plans from API (includes free plan)
                            ...logisticsState.insurancePlans.map(
                              (plan) => Padding(
                                padding: EdgeInsets.only(bottom: 10.h),
                                child: _InsurancePlanItem(
                                  name: plan.name,
                                  description: plan.description,
                                  priceLabel:
                                      '€${plan.calculatePremium(state.subtotal).toStringAsFixed(2)}',
                                  coverageLabel:
                                      'Up to €${plan.maxCoverage.toInt()}',
                                  isSelected:
                                      state.selectedInsurancePlan?.id ==
                                      plan.id,
                                  onTap: () => ctrl.setInsurance(plan),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],

                  SizedBox(height: 100.h),
                ],
              ),
            ),
          ),

          _PriceSummaryBar(state: state, ctrl: ctrl),
        ],
      ),
    );
  }

  IconData _pickupIcon(String option) => switch (option) {
    'STANDARD_HOME_PICKUP' => Icons.local_shipping_outlined,
    'SELF_DROPOFF_AT_HUB' => Icons.warehouse_outlined,
    _ => Icons.location_on_outlined,
  };

  IconData _deliveryIcon(String option) => switch (option) {
    'HOME_DELIVERY' => Icons.home_outlined,
    'HUB_PICKUP' => Icons.warehouse_outlined,
    _ => Icons.location_on_outlined,
  };
}

// ─────────────────────────────────────────────────────────────────────────────
// Trip header strip — tappable city dropdowns + date
// ─────────────────────────────────────────────────────────────────────────────

class _TripHeaderStrip extends StatelessWidget {
  const _TripHeaderStrip({required this.state, required this.ctrl});
  final BookingFormState state;
  final BookingController ctrl;

  @override
  Widget build(BuildContext context) {
    final detail = state.detail!;

    return Container(
      color: AppColors.white,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back + trip row
            Padding(
              padding: EdgeInsets.fromLTRB(8.w, 4.h, 16.w, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    color: AppColors.slate800,
                  ),
                  SizedBox(width: 4.w),

                  // Pickup stop dropdown
                  _StopDropdown(
                    city: state.pickupStop,
                    stops: detail.pickupStops,
                    onChanged: ctrl.setPickupStop,
                  ),

                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16.sp,
                    color: AppColors.slate400,
                  ),

                  // Delivery stop dropdown
                  _StopDropdown(
                    city: state.deliveryStop,
                    stops: detail.deliveryStops,
                    onChanged: ctrl.setDeliveryStop,
                  ),

                  const Spacer(),

                  // Date chip
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 12.sp,
                        color: AppColors.slate500,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        DateFormat(
                          'MMM d, yyyy',
                        ).format(detail.trip.departureDate),
                        style: AppTextStyles.labelSM.copyWith(
                          color: AppColors.slate600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Hint text
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 10.h),
              child: Text(
                'Tap origin/destination to change pickup or delivery stop',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.slate400,
                ),
              ),
            ),

            Divider(height: 1, color: AppColors.slate100),
          ],
        ),
      ),
    );
  }
}

// Inline stop dropdown pill
class _StopDropdown extends StatelessWidget {
  const _StopDropdown({
    required this.city,
    required this.stops,
    required this.onChanged,
  });
  final String city;
  final List<String> stops;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    if (stops.length <= 1) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        child: Text(
          city,
          style: AppTextStyles.labelLG.copyWith(
            color: AppColors.slate800,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () => _showPicker(context),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              city,
              style: AppTextStyles.labelLG.copyWith(
                color: AppColors.slate800,
                fontWeight: FontWeight.w700,
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 14.sp,
              color: AppColors.slate500,
            ),
          ],
        ),
      ),
    );
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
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
          crossAxisAlignment: CrossAxisAlignment.start,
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
            SizedBox(height: 16.h),
            Text(
              'Select Stop',
              style: AppTextStyles.headingSM.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 16.h),
            ...stops.map(
              (stop) => GestureDetector(
                onTap: () {
                  onChanged(stop);
                  Navigator.pop(context);
                },
                child: Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(bottom: 10.h),
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                  decoration: BoxDecoration(
                    color: stop == city
                        ? AppColors.primary50
                        : AppColors.slate50,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(
                      color: stop == city
                          ? AppColors.primary
                          : AppColors.slate100,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 16.sp,
                        color: stop == city
                            ? AppColors.primary
                            : AppColors.slate400,
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        stop,
                        style: AppTextStyles.bodyMD.copyWith(
                          color: stop == city
                              ? AppColors.primary700
                              : AppColors.slate700,
                          fontWeight: stop == city
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                      const Spacer(),
                      if (stop == city)
                        Icon(
                          Icons.check_rounded,
                          size: 16.sp,
                          color: AppColors.primary,
                        ),
                    ],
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

// ─────────────────────────────────────────────────────────────────────────────
// Receiver section
// ─────────────────────────────────────────────────────────────────────────────

class _ReceiverSection extends ConsumerWidget {
  const _ReceiverSection({required this.state, required this.ctrl});
  final BookingFormState state;
  final BookingController ctrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipientsAsync = ref.watch(recipientsProvider);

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
          // Header row — tappable to collapse/expand
          GestureDetector(
            onTap: ctrl.toggleReceiverSection,
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  Container(
                    width: 34.w,
                    height: 34.w,
                    decoration: BoxDecoration(
                      color: AppColors.secondary100,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: 17.sp,
                      color: AppColors.secondary,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    'Receiver',
                    style: AppTextStyles.labelLG.copyWith(
                      color: AppColors.slate900,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    state.isReceiverExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.slate400,
                    size: 20.sp,
                  ),
                ],
              ),
            ),
          ),

          if (state.isReceiverExpanded) ...[
            Divider(height: 1, color: AppColors.slate100),
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select receiver',
                    style: AppTextStyles.bodySM.copyWith(
                      color: AppColors.slate500,
                    ),
                  ),
                  SizedBox(height: 10.h),

                  // Receiver tiles — real data from API
                  recipientsAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (e, _) => Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      child: Text(
                        'Could not load receivers.',
                        style: AppTextStyles.bodySM.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                    data: (recipients) => Column(
                      children: [
                        if (recipients.isEmpty)
                          Padding(
                            padding: EdgeInsets.only(bottom: 10.h),
                            child: Text(
                              'No receivers yet. Add one below.',
                              style: AppTextStyles.bodySM.copyWith(
                                color: AppColors.slate400,
                              ),
                            ),
                          ),
                        ...recipients.map(
                          (r) => Padding(
                            padding: EdgeInsets.only(bottom: 8.h),
                            child: _ReceiverTile(
                              recipient: r,
                              isSelected: state.selectedReceiverId == r.id,
                              onTap: () => ctrl.selectReceiver(r.id),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Add new receiver — opens AddReceiverPage as modal
                  GestureDetector(
                    onTap: () async {
                      await context.push(AppRoutes.addReceiver);
                      // recipientsProvider auto-updates via notifier.add()
                    },
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.slate200),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_rounded,
                            size: 16.sp,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            'Add New Receiver',
                            style: AppTextStyles.bodyMD.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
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
        ],
      ),
    );
  }
}

class _ReceiverTile extends StatelessWidget {
  const _ReceiverTile({
    required this.recipient,
    required this.isSelected,
    required this.onTap,
  });

  final Recipient recipient;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary50 : AppColors.slate50,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.slate100,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipient.fullName,
                    style: AppTextStyles.labelLG.copyWith(
                      color: AppColors.slate900,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    recipient.cityCountry,
                    style: AppTextStyles.bodySM.copyWith(
                      color: AppColors.slate500,
                    ),
                  ),
                  if (recipient.phone.isNotEmpty) ...[
                    SizedBox(height: 2.h),
                    Text(
                      recipient.phone,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.slate400,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle_rounded,
                size: 18.sp,
                color: AppColors.primary,
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Parcels section
// ─────────────────────────────────────────────────────────────────────────────

class _ParcelsSection extends ConsumerWidget {
  const _ParcelsSection({
    required this.state,
    required this.ctrl,
    required this.onConfirm,
  });
  final BookingFormState state;
  final BookingController ctrl;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final confirmed = state.parcelsConfirmed;
    final rules = state.detail?.trip.pricingRules ?? [];
    final maxTotalKg = rules.isNotEmpty ? rules.last.maxKg : 200.0;
    final atMax = state.totalWeightKg >= maxTotalKg;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with Edit button when confirmed
        Row(
          children: [
            Container(
              width: 34.w,
              height: 34.w,
              decoration: BoxDecoration(
                color: AppColors.secondary100,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Icons.inventory_2_outlined,
                size: 17.sp,
                color: AppColors.secondary,
              ),
            ),
            SizedBox(width: 10.w),
            Text(
              'Parcels',
              style: AppTextStyles.labelLG.copyWith(
                color: AppColors.slate900,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (confirmed) ...[
              const Spacer(),
              GestureDetector(
                onTap: ctrl.editParcels,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.slate200),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        size: 13.sp,
                        color: AppColors.slate600,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        'Edit',
                        style: AppTextStyles.labelMD.copyWith(
                          color: AppColors.slate600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),

        SizedBox(height: 12.h),

        // Parcel cards (read-only summary when confirmed)
        ...state.parcels.asMap().entries.map(
          (entry) => Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: confirmed
                ? _ParcelSummaryTile(
                    index: entry.key,
                    parcel: entry.value,
                  )
                : _ParcelFormCard(
                    index: entry.key,
                    parcel: entry.value,
                    canRemove: state.parcels.length > 1,
                    totalAtMax: atMax,
                    ctrl: ctrl,
                  ),
          ),
        ),

        if (!confirmed) ...[
          // Add another parcel
          GestureDetector(
            onTap: atMax ? null : ctrl.addParcel,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 13.h),
              decoration: BoxDecoration(
                border: Border.all(
                  color: atMax ? AppColors.slate100 : AppColors.slate200,
                ),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_rounded,
                    size: 16.sp,
                    color: atMax ? AppColors.slate300 : AppColors.primary,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    atMax ? 'Max weight reached' : 'Add Another Parcel',
                    style: AppTextStyles.bodyMD.copyWith(
                      color: atMax ? AppColors.slate300 : AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 12.h),

          // DONE button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                padding: EdgeInsets.symmetric(vertical: 13.h),
              ),
              onPressed: onConfirm,
              icon: Icon(Icons.check_rounded, size: 18.sp),
              label: Text(
                'Done — Confirm Parcels',
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// Compact read-only tile shown after confirming parcels
class _ParcelSummaryTile extends StatelessWidget {
  const _ParcelSummaryTile({required this.index, required this.parcel});
  final int index;
  final ParcelEntry parcel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.slate50,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate100),
      ),
      child: Row(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 16.sp,
            color: AppColors.slate400,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              'Parcel ${index + 1}',
              style: AppTextStyles.labelLG.copyWith(color: AppColors.slate700),
            ),
          ),
          Text(
            '${parcel.weightKg % 1 == 0 ? parcel.weightKg.toInt() : parcel.weightKg} kg',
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

// ─────────────────────────────────────────────────────────────────────────────
// Single parcel form card
// ─────────────────────────────────────────────────────────────────────────────

class _ParcelFormCard extends StatefulWidget {
  const _ParcelFormCard({
    required this.index,
    required this.parcel,
    required this.canRemove,
    required this.totalAtMax,
    required this.ctrl,
  });

  final int index;
  final ParcelEntry parcel;
  final bool canRemove;
  final bool totalAtMax;
  final BookingController ctrl;

  @override
  State<_ParcelFormCard> createState() => _ParcelFormCardState();
}

class _ParcelFormCardState extends State<_ParcelFormCard> {
  late final TextEditingController _lCtrl,
      _wCtrl,
      _hCtrl,
      _descCtrl,
      _t1Ctrl,
      _valueCtrl;

  @override
  void initState() {
    super.initState();
    final p = widget.parcel;
    _lCtrl = TextEditingController(text: p.lengthCm?.toString() ?? '');
    _wCtrl = TextEditingController(text: p.widthCm?.toString() ?? '');
    _hCtrl = TextEditingController(text: p.heightCm?.toString() ?? '');
    _descCtrl = TextEditingController(text: p.description);
    _t1Ctrl = TextEditingController(text: p.tag1.isEmpty ? '1' : p.tag1);
    _valueCtrl = TextEditingController(
      text: p.estimatedValue?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    for (final c in [
      _lCtrl,
      _wCtrl,
      _hCtrl,
      _descCtrl,
      _t1Ctrl,
      _valueCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.parcel;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate100),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label + remove
          Row(
            children: [
              Text(
                'Parcel ${widget.index + 1}',
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.slate700,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (widget.canRemove)
                GestureDetector(
                  onTap: () => widget.ctrl.removeParcel(p.id),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18.sp,
                    color: AppColors.slate400,
                  ),
                ),
            ],
          ),

          SizedBox(height: 14.h),

          // Weight stepper
          Text(
            'Weight (kg)',
            style: AppTextStyles.bodySM.copyWith(color: AppColors.slate600),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              _StepButton(
                icon: Icons.remove_rounded,
                onTap: p.weightKg <= 1 ? null : () => widget.ctrl.decrementWeight(p.id),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      p.weightKg.toInt().toString(),
                      style: AppTextStyles.headingLG.copyWith(
                        color: AppColors.slate900,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      'kg',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.slate400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              _StepButton(
                icon: Icons.add_rounded,
                onTap: widget.totalAtMax ? null : () => widget.ctrl.incrementWeight(p.id),
                outlined: true,
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // Dimensions
          Text(
            'Dimensions (cm)',
            style: AppTextStyles.bodySM.copyWith(color: AppColors.slate600),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: _DimField(
                  ctrl: _lCtrl,
                  hint: 'L',
                  onChanged: (v) => widget.ctrl.updateParcelDimensions(
                    p.id,
                    l: double.tryParse(v),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _DimField(
                  ctrl: _wCtrl,
                  hint: 'W',
                  onChanged: (v) => widget.ctrl.updateParcelDimensions(
                    p.id,
                    w: double.tryParse(v),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _DimField(
                  ctrl: _hCtrl,
                  hint: 'H',
                  onChanged: (v) => widget.ctrl.updateParcelDimensions(
                    p.id,
                    h: double.tryParse(v),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          // Description
          TextFormField(
            controller: _descCtrl,
            onChanged: (v) => widget.ctrl.updateParcelDescription(p.id, v),
            maxLines: 2,
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
            decoration: InputDecoration(
              hintText: 'Description (optional)',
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

          SizedBox(height: 8.h),

          // ── Quantity + Declared Value ─────────────
          Row(
            children: [
              // Quantity — inline stepper
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quantity',
                      style: AppTextStyles.bodySM.copyWith(
                        color: AppColors.slate600,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    _QuantityStepper(
                      value: int.tryParse(_t1Ctrl.text) ?? 1,
                      onChanged: (v) {
                        _t1Ctrl.text = v.toString();
                        widget.ctrl.updateParcelTag1(p.id, v.toString());
                      },
                    ),
                  ],
                ),
              ),

              SizedBox(width: 12.w),

              // Declared value — € prefix field
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Declared Value',
                      style: AppTextStyles.bodySM.copyWith(
                        color: AppColors.slate600,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    _DimField(
                      ctrl: _valueCtrl,
                      hint: '0.00',
                      prefix: '€',
                      onChanged: (v) => widget.ctrl.updateParcelEstimatedValue(
                        p.id,
                        double.tryParse(v),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.onTap,
    this.outlined = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38.w,
        height: 38.w,
        decoration: BoxDecoration(
          color: disabled
              ? AppColors.slate50
              : outlined
                  ? AppColors.white
                  : AppColors.slate100,
          shape: BoxShape.circle,
          border: outlined && !disabled
              ? Border.all(color: AppColors.primary, width: 1.5)
              : outlined
                  ? Border.all(color: AppColors.slate200, width: 1.5)
                  : null,
        ),
        child: Icon(
          icon,
          size: 18.sp,
          color: disabled
              ? AppColors.slate300
              : outlined
                  ? AppColors.primary
                  : AppColors.slate600,
        ),
      ),
    );
  }
}

class _DimField extends StatelessWidget {
  const _DimField({
    required this.ctrl,
    required this.hint,
    required this.onChanged,
    this.prefix,
  });

  final TextEditingController ctrl;
  final String hint;
  final ValueChanged<String> onChanged;
  final String? prefix;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      onChanged: onChanged,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
      textAlign: prefix != null ? TextAlign.left : TextAlign.center,
      style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
        prefixText: prefix,
        prefixStyle: AppTextStyles.bodyMD.copyWith(color: AppColors.slate600),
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
        contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
        isDense: true,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Quantity stepper — inline ▲▼ arrows inside the field
// ─────────────────────────────────────────────────────────────────────────────

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44.h,
      decoration: BoxDecoration(
        color: AppColors.slate50,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Row(
        children: [
          // Decrement
          GestureDetector(
            onTap: () {
              if (value > 1) onChanged(value - 1);
            },
            child: Container(
              width: 40.w,
              height: double.infinity,
              decoration: BoxDecoration(
                border: Border(right: BorderSide(color: AppColors.slate200)),
              ),
              child: Icon(
                Icons.remove_rounded,
                size: 16.sp,
                color: value > 1 ? AppColors.slate700 : AppColors.slate300,
              ),
            ),
          ),

          // Value display
          Expanded(
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: AppTextStyles.labelLG.copyWith(
                color: AppColors.slate900,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          // Increment
          GestureDetector(
            onTap: () => onChanged(value + 1),
            child: Container(
              width: 40.w,
              height: double.infinity,
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: AppColors.slate200)),
              ),
              child: Icon(
                Icons.add_rounded,
                size: 16.sp,
                color: AppColors.slate700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Generic section card wrapper
// ─────────────────────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.iconData,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.child,
    this.subtitle,
  });

  final IconData iconData;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String? subtitle;
  final Widget child;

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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.labelLG.copyWith(
                        color: AppColors.slate900,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: 2.h),
                      Text(
                        subtitle!,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.slate400,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          child,
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Insurance plan card
// ─────────────────────────────────────────────────────────────────────────────

class _InsurancePlanItem extends StatelessWidget {
  const _InsurancePlanItem({
    required this.name,
    required this.description,
    required this.priceLabel,
    required this.isSelected,
    required this.onTap,
    this.coverageLabel,
  });

  final String name;
  final String description;
  final String priceLabel;
  final String? coverageLabel;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary50 : AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.slate200,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.shield_outlined,
              size: 20.sp,
              color: isSelected ? AppColors.primary : AppColors.slate400,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTextStyles.labelLG.copyWith(
                      color: AppColors.slate900,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    description,
                    style: AppTextStyles.bodySM.copyWith(
                      color: AppColors.slate500,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 10.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  priceLabel,
                  style: AppTextStyles.labelLG.copyWith(
                    color: priceLabel == 'Free'
                        ? AppColors.success
                        : AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (coverageLabel != null) ...[
                  SizedBox(height: 2.h),
                  Text(
                    coverageLabel!,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.slate400,
                    ),
                  ),
                ],
              ],
            ),
            if (isSelected) ...[
              SizedBox(width: 10.w),
              Container(
                width: 22.w,
                height: 22.w,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 13.sp,
                  color: AppColors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sticky price summary bar
// ─────────────────────────────────────────────────────────────────────────────

class _PriceSummaryBar extends ConsumerWidget {
  const _PriceSummaryBar({required this.state, required this.ctrl});
  final BookingFormState state;
  final BookingController ctrl;

  Future<void> _onContinue(BuildContext context, WidgetRef ref) async {
    final logisticsState = ref.read(logisticsOptionsProvider);
    final recipients = ref.read(recipientsProvider).value ?? [];
    final recipient = recipients
        .where((r) => r.id == state.selectedReceiverId)
        .firstOrNull;

    if (recipient == null) return;

    final addresses = ref.read(userAddressesProvider);
    final senderAddress = addresses
        .where((a) => a.id == state.selectedSenderAddressId)
        .firstOrNull;

    final success = await ref
        .read(createBookingProvider.notifier)
        .submit(
          formState: state,
          logisticsState: logisticsState,
          recipient: recipient,
          senderAddress: senderAddress,
        );

    if (!context.mounted) return;

    if (success) {
      final bookingId =
          ref.read(createBookingProvider).bookingId ?? '';

      // Fetch payment summary before navigating — do NOT proceed if it fails
      final summary = await ref
          .read(paymentSummaryProvider.notifier)
          .fetch(bookingId);

      if (!context.mounted) return;

      if (summary == null) {
        final errorMsg =
            ref.read(paymentSummaryProvider).errorMessage ??
            'Failed to load payment summary.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: Colors.red.shade700,
          ),
        );
        return;
      }

      context.push(AppRoutes.reviewBooking);
    } else {
      final errorMsg = ref.read(createBookingProvider).errorMessage ??
          'Failed to create booking.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canContinue = state.isReadyToReview;
    final isSubmitting = ref.watch(
      createBookingProvider.select((s) => s.isLoading),
    );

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
          // Price lines
          _PriceLine(
            label: 'Subtotal (${state.totalWeightKg.toInt()}kg total)',
            amount: state.subtotal,
          ),
          SizedBox(height: 4.h),
          _PriceLine(label: 'Service fee', amount: state.serviceFee),
          if (state.insuranceFee > 0) ...[
            SizedBox(height: 4.h),
            _PriceLine(label: 'Insurance fee', amount: state.insuranceFee),
          ],
          if (state.selectedPickupFee > 0) ...[
            SizedBox(height: 4.h),
            _PriceLine(label: 'Pickup fee', amount: state.selectedPickupFee),
          ],
          if (state.selectedDeliveryFee > 0) ...[
            SizedBox(height: 4.h),
            _PriceLine(
              label: 'Delivery fee',
              amount: state.selectedDeliveryFee,
            ),
          ],

          SizedBox(height: 8.h),
          Divider(height: 1, color: AppColors.slate100),
          SizedBox(height: 8.h),

          // Total row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: AppTextStyles.headingSM.copyWith(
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

          SizedBox(height: 12.h),

          // CTA
          SizedBox(
            width: double.infinity,
            height: AppSizes.buttonHeightLG,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: canContinue && !isSubmitting
                    ? AppColors.primary
                    : AppColors.primary.withOpacity(0.4),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              onPressed: canContinue && !isSubmitting
                  ? () => _onContinue(context, ref)
                  : null,
              child: isSubmitting
                  ? SizedBox(
                      width: 20.w,
                      height: 20.h,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Continue to Payment',
                      style: AppTextStyles.buttonLG.copyWith(
                        color: AppColors.white,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  const _PriceLine({required this.label, required this.amount});
  final String label;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodySM.copyWith(color: AppColors.slate500),
        ),
        Text(
          '€${amount.toInt()}',
          style: AppTextStyles.bodySM.copyWith(color: AppColors.slate700),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sender Address Section
// ─────────────────────────────────────────────────────────────────────────────

class _SenderAddressSection extends ConsumerWidget {
  const _SenderAddressSection({
    required this.state,
    required this.onSelected,
  });
  final BookingFormState state;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addresses = ref.watch(userAddressesProvider);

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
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
                    Icons.my_location_rounded,
                    size: 17.sp,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(width: 10.w),
                Text(
                  'Sender Address',
                  style: AppTextStyles.labelLG.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1, color: AppColors.slate100),

          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select your pickup address',
                  style: AppTextStyles.bodySM.copyWith(
                    color: AppColors.slate500,
                  ),
                ),
                SizedBox(height: 10.h),

                if (addresses.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: Text(
                      'No addresses saved. Add one below.',
                      style: AppTextStyles.bodySM.copyWith(
                        color: AppColors.slate400,
                      ),
                    ),
                  ),

                ...addresses.map(
                  (addr) => Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: _AddressTile(
                      address: addr,
                      isSelected: state.selectedSenderAddressId == addr.id,
                      onTap: () => onSelected(addr.id),
                    ),
                  ),
                ),

                // Add new address → address book page
                GestureDetector(
                  onTap: () async {
                    await context.push(AppRoutes.addressBook);
                    // profileProvider auto-refreshes after add
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.slate200),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: 16.sp,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          'Add New Address',
                          style: AppTextStyles.bodyMD.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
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

class _AddressTile extends StatelessWidget {
  const _AddressTile({
    required this.address,
    required this.isSelected,
    required this.onTap,
  });
  final UserAddress address;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary50 : AppColors.slate50,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.slate100,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.location_on_rounded,
              size: 16.sp,
              color: isSelected ? AppColors.primary : AppColors.slate400,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        address.displayLabel,
                        style: AppTextStyles.labelLG.copyWith(
                          color: AppColors.slate900,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (address.isDefault) ...[
                        SizedBox(width: 6.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary50,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            'Default',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    address.fullAddress,
                    style: AppTextStyles.bodySM.copyWith(
                      color: AppColors.slate500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle_rounded,
                size: 18.sp,
                color: AppColors.primary,
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Dynamic options section (pickup / delivery from API)
// ─────────────────────────────────────────────────────────────────────────────

class _DynamicOptionsSection extends StatelessWidget {
  const _DynamicOptionsSection({
    required this.iconData,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.options,
  });

  final IconData iconData;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final List<_DynamicOptionItem> options;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      iconData: iconData,
      iconColor: iconColor,
      iconBg: iconBg,
      title: title,
      subtitle: subtitle,
      child: Column(
        children: options
            .map(
              (item) => Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: item,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _DynamicOptionItem extends StatelessWidget {
  const _DynamicOptionItem({
    required this.label,
    required this.subtitle,
    required this.isFree,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    this.distanceKm,
    this.price,
  });

  final String label;
  final String subtitle;
  final bool isFree;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final double? distanceKm;
  final double? price;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary50 : AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.slate200,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20.sp,
              color: isSelected ? AppColors.primary : AppColors.slate400,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: AppTextStyles.labelLG.copyWith(
                            color: AppColors.slate900,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      // Price badge — "Free" (green) or "€X.XX" (slate)
                      if (isFree || (price != null && price! > 0))
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: isFree
                                ? const Color(0xFFD1FAE5)
                                : AppColors.slate100,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            isFree
                                ? 'Free'
                                : '€${price!.toStringAsFixed(2)}',
                            style: AppTextStyles.caption.copyWith(
                              color: isFree
                                  ? AppColors.success
                                  : AppColors.slate600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      // Distance badge
                      if (distanceKm != null) ...[
                        SizedBox(width: 6.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.slate100,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            '${distanceKm!.toInt()} km',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.slate600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySM.copyWith(
                      color: AppColors.slate500,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected) ...[
              SizedBox(width: 8.w),
              Container(
                width: 22.w,
                height: 22.w,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 13.sp,
                  color: AppColors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
