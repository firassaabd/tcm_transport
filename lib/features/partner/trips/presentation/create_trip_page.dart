import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/network/dio_client.dart';
import 'package:tcm_transport/features/partner/trips/application/trips_controller.dart';
import 'package:tcm_transport/features/partner/trips/data/models/partner_trip_model.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../core/l10n/l10n_extension.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Allowed countries — code, flag emoji, display name
// ─────────────────────────────────────────────────────────────────────────────

class _Country {
  const _Country(this.code, this.flag, this.name);
  final String code;
  final String flag;
  final String name;
}

const _kAllowedCountries = [
  _Country('FR', '🇫🇷', 'France'),
  _Country('SE', '🇸🇪', 'Sweden'),
  _Country('MA', '🇲🇦', 'Morocco'),
  _Country('BE', '🇧🇪', 'Belgium'),
  _Country('NL', '🇳🇱', 'Netherlands'),
  _Country('ES', '🇪🇸', 'Spain'),
  _Country('IT', '🇮🇹', 'Italy'),
  _Country('DE', '🇩🇪', 'Germany'),
  _Country('SZ', '🇸🇿', 'Switzerland'),
  _Country('DK', '🇩🇰', 'Denmark'),
  _Country('TN', '🇹🇳', 'Tunisia'),
  _Country('DZ', '🇩🇿', 'Algeria'),
];

// ─────────────────────────────────────────────────────────────────────────────
// City suggest provider — calls geo API, keyed by (countryCode, query)
// ─────────────────────────────────────────────────────────────────────────────

typedef _CityQuery = ({String countryCode, String query});

final citySuggestProvider = FutureProvider.autoDispose
    .family<List<String>, _CityQuery>((ref, params) async {
  if (params.query.isEmpty) return [];
  final dio = ref.read(dioClientProvider);
  final res = await dio.get<List<dynamic>>(
    '/internal-geo/cities/suggest',
    queryParameters: {
      'countryCode': params.countryCode,
      'query': params.query,
    },
  );
  return (res.data ?? [])
      .map((e) => (e as Map<String, dynamic>)['name'] as String)
      .toList();
});

/// CreateTripPage — used for both CREATE (trip == null) and MANAGE (trip != null).
class CreateTripPage extends ConsumerStatefulWidget {
  const CreateTripPage({super.key, this.trip});

  /// Non-null when editing an existing trip (Manage mode)
  final PartnerTrip? trip;

  @override
  ConsumerState<CreateTripPage> createState() => _CreateTripPageState();
}

class _CreateTripPageState extends ConsumerState<CreateTripPage> {
  final _formKey = GlobalKey<FormState>();

  // ── Route ─────────────────────────────────────────
  String? _departureCountry;
  String? _departureCity;
  String? _arrivalCountry;
  String? _arrivalCity;
  DateTime? _departureDate;
  DateTime? _arrivalDate;

  /// Whether the partner wants to add detailed trip stops (Step 2).
  bool _addTripStops = false;

  // ── Capacity ──────────────────────────────────────
  final _weightCtrl = TextEditingController(text: '0.0');
  final _volumeCtrl = TextEditingController(text: '0.0');

  // ── Pricing ───────────────────────────────────────
  late List<PriceRange> _priceRanges;
  final _minKgCtrl = TextEditingController(text: '0.0');
  final _maxKgCtrl = TextEditingController(text: '0.0');
  final _pickupFeeCtrl = TextEditingController(text: '0.00');
  final _deliveryFeeCtrl = TextEditingController(text: '0.00');

  bool get _isEditing => widget.trip != null;

  @override
  void initState() {
    super.initState();
    final t = widget.trip;
    if (t != null) {
      // Pre-fill for Manage mode
      _departureCountry = t.departureCountry;
      _departureCity = t.origin;
      _arrivalCountry = t.arrivalCountry;
      _arrivalCity = t.destination;
      _departureDate = t.departureDate;
      _arrivalDate = t.arrivalDate;
      _addTripStops = t.stops.isNotEmpty;
      _weightCtrl.text = t.totalCapacityKg.toString();
      _volumeCtrl.text = t.totalCapacityM3.toString();
      _minKgCtrl.text = t.minKgPerBooking.toString();
      _maxKgCtrl.text = t.maxKgPerBooking.toString();
      _pickupFeeCtrl.text = t.pickupExtraFee.toStringAsFixed(2);
      _deliveryFeeCtrl.text = t.homeDeliveryExtraFee.toStringAsFixed(2);
      _priceRanges = t.priceRanges
          .map(
            (r) => PriceRange(
              id: r.id,
              minKg: r.minKg,
              maxKg: r.maxKg,
              pricePerKg: r.pricePerKg,
            ),
          )
          .toList();
    } else {
      // Default price ranges for Create mode
      _priceRanges = [
        PriceRange(id: 'r1', minKg: 0, maxKg: 5, pricePerKg: 5),
        PriceRange(id: 'r2', minKg: 5, maxKg: 10, pricePerKg: 4),
        PriceRange(id: 'r3', minKg: 10, maxKg: 20, pricePerKg: 3),
      ];
    }
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _volumeCtrl.dispose();
    _minKgCtrl.dispose();
    _maxKgCtrl.dispose();
    _pickupFeeCtrl.dispose();
    _deliveryFeeCtrl.dispose();
    super.dispose();
  }

  // ── Date pickers ───────────────────────────────────
  Future<void> _pickDepartureDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _departureDate ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _departureDate = picked);
  }

  Future<void> _pickArrivalDate() async {
    final now = DateTime.now();
    final earliest = (_departureDate ?? now).add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: _arrivalDate ?? earliest,
      firstDate: earliest,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _arrivalDate = picked);
  }

  // ── Price ranges ───────────────────────────────────
  void _addPriceRange() {
    setState(() {
      _priceRanges.add(
        PriceRange(id: 'r${DateTime.now().millisecondsSinceEpoch}'),
      );
    });
  }

  void _removeRange(String id) {
    if (_priceRanges.length <= 1) return;
    setState(() => _priceRanges.removeWhere((r) => r.id == id));
  }

  // ── Submit ─────────────────────────────────────────
  Future<void> _onSubmit() async {
    if (_departureDate == null || _arrivalDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.selectDepartureDates),
        ),
      );
      return;
    }

    if (_isEditing) {
      await _submitUpdate();
    } else {
      await _submitCreate();
    }
  }

  /// CREATE — delegates to TripsController.createTrip
  Future<void> _submitCreate() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_departureCountry == null ||
        _departureCity == null ||
        _arrivalCountry == null ||
        _arrivalCity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.fillRequiredFields)),
      );
      return;
    }

    final result = await ref
        .read(tripsControllerProvider.notifier)
        .createTrip(
          departureCountry: _departureCountry!,
          departureCity: _departureCity!,
          arrivalCountry: _arrivalCountry!,
          arrivalCity: _arrivalCity!,
          departureDate: _departureDate!,
          arrivalDate: _arrivalDate!,
          capacityKg: double.tryParse(_weightCtrl.text) ?? 0,
          capacityM3: double.tryParse(_volumeCtrl.text) ?? 0,
          pricingRules: _priceRanges
              .map((r) => {'minKg': r.minKg, 'maxKg': r.maxKg, 'price': r.pricePerKg})
              .toList(),
        );

    if (!mounted) return;

    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error ?? 'An error occurred'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_addTripStops) {
      context.push(
        '/delivery/trips/stops',
        extra: {
          'tripId': result.tripId ?? '',
          'departureCity': _departureCity!,
          'arrivalCity': _arrivalCity!,
          'isEditing': false,
          'initialStops': <TripStop>[],
        },
      );
    } else {
      context.go('/delivery/trips');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tripCreatedSuccess)),
      );
    }
  }

  /// UPDATE — delegates to TripsController.updateTrip
  Future<void> _submitUpdate() async {
    final result = await ref
        .read(tripsControllerProvider.notifier)
        .updateTrip(
          tripId: widget.trip!.id,
          departureDate: _departureDate!,
          arrivalDate: _arrivalDate!,
          capacityKg: double.tryParse(_weightCtrl.text) ?? 0,
          capacityM3: double.tryParse(_volumeCtrl.text) ?? 0,
        );

    if (!mounted) return;

    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.changesSaved)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error ?? 'An error occurred'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  /// Navigate to stops editor with the trip's existing stops pre-loaded.
  void _onManageStops() {
    context.push(
      '/delivery/trips/stops',
      extra: {
        'tripId': widget.trip!.id,
        'departureCity': widget.trip!.origin,
        'arrivalCity': widget.trip!.destination,
        'isEditing': true,
        'initialStops': widget.trip!.fullStops,
      },
    );
  }

  // ── Delete ─────────────────────────────────────────
  Future<void> _onDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Text(
          context.l10n.deleteTripButton,
          style: AppTextStyles.headingSM.copyWith(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.confirmDeleteTrip,
              style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate600),
            ),
            SizedBox(height: 8.h),
            Text(
              context.l10n.deleteTripCannotUndo,
              style: AppTextStyles.bodySM.copyWith(
                color: AppColors.slate400,
                height: 1.45,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              context.l10n.cancelAction,
              style: AppTextStyles.buttonMD.copyWith(color: AppColors.slate600),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              context.l10n.deleteTripButton,
              style: AppTextStyles.buttonMD.copyWith(color: AppColors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final result = await ref
        .read(tripsControllerProvider.notifier)
        .deleteTrip(widget.trip!.id);

    if (!mounted) return;

    if (result.success) {
      context.go('/delivery/trips');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tripDeletedSuccess)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error ?? 'Failed to delete trip'),
          backgroundColor: AppColors.error,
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
          icon: const Icon(Icons.arrow_back_rounded),
          color: AppColors.slate800,
        ),
        title: Text(
          _isEditing ? context.l10n.manageTripTitle : context.l10n.createTripTitle,
          style: AppTextStyles.headingSM.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: _isEditing
            ? [
                IconButton(
                  onPressed: _onDelete,
                  tooltip: 'Delete trip',
                  icon: Container(
                    width: 34.w,
                    height: 34.w,
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 18.sp,
                      color: AppColors.error,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
              ]
            : null,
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
                    // ── Section 1: Route Details ───────
                    _SectionCard(
                      icon: Icons.location_on_outlined,
                      iconColor: AppColors.primary,
                      title: context.l10n.routeDetailsTitle,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Departure row: country + city
                          FieldLabel(label: context.l10n.departureLabel, required: !_isEditing),
                          SizedBox(height: 6.h),
                          Row(
                            children: [
                              _CountryPicker(
                                value: _departureCountry,
                                enabled: !_isEditing,
                                onChanged: (v) => setState(() {
                                  _departureCountry = v;
                                  _departureCity = null;
                                }),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: _CitySearchField(
                                  value: _departureCity,
                                  countryCode: _departureCountry,
                                  enabled: !_isEditing,
                                  onChanged: (v) =>
                                      setState(() => _departureCity = v),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 14.h),

                          // Arrival row: country + city
                          FieldLabel(label: context.l10n.arrivalLabel, required: !_isEditing),
                          SizedBox(height: 6.h),
                          Row(
                            children: [
                              _CountryPicker(
                                value: _arrivalCountry,
                                enabled: !_isEditing,
                                onChanged: (v) => setState(() {
                                  _arrivalCountry = v;
                                  _arrivalCity = null;
                                }),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: _CitySearchField(
                                  value: _arrivalCity,
                                  countryCode: _arrivalCountry,
                                  enabled: !_isEditing,
                                  onChanged: (v) =>
                                      setState(() => _arrivalCity = v),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 14.h),

                          // Dates row: departure + arrival side by side
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    FieldLabel(
                                      label: context.l10n.departureDateLabel,
                                      required: true,
                                    ),
                                    SizedBox(height: 6.h),
                                    _DateField(
                                      date: _departureDate,
                                      onTap: _pickDepartureDate,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    FieldLabel(
                                      label: context.l10n.arrivalDateLabel,
                                      required: true,
                                    ),
                                    SizedBox(height: 6.h),
                                    _DateField(
                                      date: _arrivalDate,
                                      onTap: _pickArrivalDate,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 14.h),

                          // ── Stops: toggle (create) or manage button (edit) ──
                          if (_isEditing && widget.trip!.fullStops.isNotEmpty) ...[
                            _StopsPreview(stops: widget.trip!.fullStops),
                            SizedBox(height: 10.h),
                          ],
                          if (_isEditing)
                            _ManageStopsButton(onTap: _onManageStops)
                          else
                            _StopsToggle(
                              value: _addTripStops,
                              onChanged: (v) =>
                                  setState(() => _addTripStops = v),
                            ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // ── Section 2: Capacity ────────────
                    _SectionCard(
                      icon: Icons.inventory_2_outlined,
                      iconColor: AppColors.primary,
                      title: context.l10n.capacityConfigTitle,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FieldLabel(
                            label: context.l10n.totalCapacityWeight,
                            required: true,
                          ),
                          SizedBox(height: 6.h),
                          _SuffixField(
                            controller: _weightCtrl,
                            suffix: 'kg',
                            validator: (v) =>
                                v == null || v.isEmpty ? 'Required' : null,
                          ),

                          SizedBox(height: 14.h),

                          FieldLabel(
                            label: context.l10n.totalCapacityVolume,
                            required: true,
                          ),
                          SizedBox(height: 6.h),
                          _SuffixField(
                            controller: _volumeCtrl,
                            suffix: 'm³',
                            validator: (v) =>
                                v == null || v.isEmpty ? 'Required' : null,
                          ),

                          SizedBox(height: 12.h),

                          _InfoNote(
                            text:
                                'Capacity limits help manage space and prevent overloading. '
                                'Bookings will stop when either weight or volume capacity is reached.',
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // ── Section 3: Pricing Rules ───────
                    _SectionCard(
                      icon: Icons.euro_rounded,
                      iconColor: AppColors.primary,
                      title: context.l10n.pricingRules,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Price ranges header
                          FieldLabel(label: context.l10n.priceRangesLabel, required: true),

                          SizedBox(height: 10.h),

                          // Range rows
                          ..._priceRanges.asMap().entries.map(
                            (entry) => Padding(
                              padding: EdgeInsets.only(bottom: 10.h),
                              child: _PriceRangeRow(
                                index: entry.key,
                                range: entry.value,
                                canDelete: _priceRanges.length > 1,
                                onDelete: () => _removeRange(entry.value.id),
                                onChanged: (r) {
                                  setState(() {
                                    _priceRanges[entry.key] = r;
                                  });
                                },
                              ),
                            ),
                          ),

                          // Add range
                          GestureDetector(
                            onTap: _addPriceRange,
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
                                  context.l10n.addPriceRange,
                                  style: AppTextStyles.labelLG.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 14.h),

                          _InfoNote(
                            text:
                                'Set different prices based on weight ranges.\n'
                                'Example: 0–5kg = €5/kg, 5–10kg = €4/kg.\n'
                                'Lower prices for higher weights encourage bulk shipments.',
                          ),

                          SizedBox(height: 16.h),

                          // ── Admin-configured fields (read-only) ──
                          _AdminLockedSection(
                            minKg: _minKgCtrl.text,
                            maxKg: _maxKgCtrl.text,
                            pickupFee: _pickupFeeCtrl.text,
                            deliveryFee: _deliveryFeeCtrl.text,
                          ),
                        ],
                      ),
                    ),

                    // ── Danger zone (manage mode only) ────
                    if (_isEditing) ...[
                      SizedBox(height: 8.h),
                      _DangerZone(onDelete: _onDelete),
                    ],

                    SizedBox(height: 80.h),
                  ],
                ),
              ),
            ),

            // ── Sticky CTA ────────────────────────────────
            _SubmitBar(
              label: _isEditing
                  ? (_addTripStops
                        ? context.l10n.saveAndContinueToStops
                        : context.l10n.saveChangesAction)
                  : (_addTripStops
                        ? context.l10n.createTripAndAddStops
                        : context.l10n.createTripButton),
              isLoading: ref.watch(tripsControllerProvider).isLoading,
              onTap: _onSubmit,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section card shell — icon badge + title + content
// ─────────────────────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final Color iconColor;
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
          // Section header
          Row(
            children: [
              Container(
                width: 28.w,
                height: 28.w,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 14.sp, color: iconColor),
              ),
              SizedBox(width: 8.w),
              Text(
                title,
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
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
// Field label — with optional required asterisk
// ─────────────────────────────────────────────────────────────────────────────

class FieldLabel extends StatelessWidget {
  const FieldLabel({required this.label, this.required = false});
  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: label,
            style: AppTextStyles.labelLG.copyWith(
              color: AppColors.slate800,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (required)
            TextSpan(
              text: ' *',
              style: AppTextStyles.labelLG.copyWith(color: AppColors.error),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// City search field — tappable chip that opens a searchable bottom sheet
// ─────────────────────────────────────────────────────────────────────────────

class _CitySearchField extends StatelessWidget {
  const _CitySearchField({
    required this.value,
    required this.countryCode,
    required this.onChanged,
    this.enabled = true,
  });

  final String? value;
  final String? countryCode;
  final ValueChanged<String?> onChanged;
  final bool enabled;

  Future<void> _openSheet(BuildContext context) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (_) => _CityPickerSheet(countryCode: countryCode!),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final canInteract = enabled && countryCode != null;
    return GestureDetector(
      onTap: canInteract ? () => _openSheet(context) : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.55,
        child: Container(
          height: 48.h,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(
            color: canInteract ? AppColors.slate50 : AppColors.slate100,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.slate200),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value ??
                      (countryCode == null
                          ? context.l10n.selectCountryFirst
                          : context.l10n.searchCityHint),
                  style: AppTextStyles.bodyMD.copyWith(
                    color: value != null
                        ? AppColors.slate900
                        : AppColors.slate400,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                Icons.search_rounded,
                size: 18.sp,
                color: canInteract ? AppColors.slate400 : AppColors.slate300,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// City picker bottom sheet — search field + live API results
// ─────────────────────────────────────────────────────────────────────────────

class _CityPickerSheet extends ConsumerStatefulWidget {
  const _CityPickerSheet({required this.countryCode});
  final String countryCode;

  @override
  ConsumerState<_CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends ConsumerState<_CityPickerSheet> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearch(String val) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _query = val.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    final citiesAsync = _query.isNotEmpty
        ? ref.watch(citySuggestProvider(
            (countryCode: widget.countryCode, query: _query)))
        : const AsyncData<List<String>>([]);

    return Container(
      height: screenHeight * 0.88,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        children: [
          // ── Handle ────────────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.slate200,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
          ),

          // ── Title ─────────────────────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                context.l10n.searchCityTitle,
                style: AppTextStyles.headingSM.copyWith(
                  color: AppColors.slate900,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          // ── Search field ──────────────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 8.h),
            child: TextField(
              controller: _searchCtrl,
              autofocus: true,
              onChanged: _onSearch,
              style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
              decoration: InputDecoration(
                hintText: context.l10n.typeCityNameHint,
                hintStyle:
                    AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20.sp,
                  color: AppColors.slate400,
                ),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? GestureDetector(
                        onTap: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                        child: Icon(
                          Icons.close_rounded,
                          size: 18.sp,
                          color: AppColors.slate400,
                        ),
                      )
                    : null,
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
                  borderSide:
                      const BorderSide(color: AppColors.primary, width: 1.5),
                ),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                isDense: true,
              ),
            ),
          ),

          Divider(height: 1, color: AppColors.slate100),

          // ── Results ───────────────────────────────────
          Expanded(
            child: citiesAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(
                child: Text(
                  'Could not load cities. Try again.',
                  style: AppTextStyles.bodyMD
                      .copyWith(color: AppColors.slate400),
                ),
              ),
              data: (cities) {
                if (_query.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_rounded,
                            size: 48.sp, color: AppColors.slate200),
                        SizedBox(height: 12.h),
                        Text(
                          context.l10n.typeToSearchCities,
                          style: AppTextStyles.bodyMD
                              .copyWith(color: AppColors.slate400),
                        ),
                      ],
                    ),
                  );
                }
                if (cities.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.location_off_outlined,
                            size: 48.sp, color: AppColors.slate200),
                        SizedBox(height: 12.h),
                        Text(
                          'No results for "$_query"',
                          style: AppTextStyles.bodyMD
                              .copyWith(color: AppColors.slate400),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                  itemCount: cities.length,
                  itemBuilder: (_, i) {
                    final city = cities[i];
                    return GestureDetector(
                      onTap: () => Navigator.pop(context, city),
                      child: Container(
                        margin: EdgeInsets.only(bottom: 8.h),
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 13.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.slate50,
                          borderRadius:
                              BorderRadius.circular(AppRadius.lg),
                          border:
                              Border.all(color: AppColors.slate100),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_city_outlined,
                              size: 16.sp,
                              color: AppColors.slate400,
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Text(
                                city,
                                style: AppTextStyles.bodyMD.copyWith(
                                  color: AppColors.slate900,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 12.sp,
                              color: AppColors.slate300,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Country picker — compact flag + code button that opens a bottom sheet
// ─────────────────────────────────────────────────────────────────────────────

class _CountryPicker extends StatelessWidget {
  const _CountryPicker({
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });
  final String? value;
  final ValueChanged<String?> onChanged;
  final bool enabled;

  _Country? get _selected => value == null
      ? null
      : _kAllowedCountries.firstWhere(
          (c) => c.code == value,
          orElse: () => _kAllowedCountries.first,
        );

  Future<void> _openSheet(BuildContext context) async {
    final picked = await showModalBottomSheet<_Country>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _CountryPickerSheet(selected: value),
    );
    if (picked != null) onChanged(picked.code);
  }

  @override
  Widget build(BuildContext context) {
    final sel = _selected;
    return GestureDetector(
      onTap: enabled ? () => _openSheet(context) : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.55,
        child: Container(
          height: 48.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: enabled ? AppColors.slate50 : AppColors.slate100,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: sel != null && enabled
                  ? AppColors.primary.withOpacity(0.4)
                  : AppColors.slate200,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(sel?.flag ?? '🌍', style: TextStyle(fontSize: 20.sp)),
              SizedBox(width: 6.w),
              Text(
                sel?.code ?? '??',
                style: AppTextStyles.labelLG.copyWith(
                  color: sel != null ? AppColors.slate900 : AppColors.slate400,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 4.w),
              Icon(
                enabled
                    ? Icons.keyboard_arrow_down_rounded
                    : Icons.lock_outline_rounded,
                size: 16.sp,
                color: AppColors.slate400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountryPickerSheet extends StatelessWidget {
  const _CountryPickerSheet({this.selected});
  final String? selected;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return SafeArea(
      bottom: false,
      child: DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, scrollCtrl) => Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: Column(
            children: [
              // Handle + title — fixed header
              Padding(
                padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 0),
                child: Column(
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
                      context.l10n.selectCountry,
                      style: AppTextStyles.headingSM.copyWith(
                        color: AppColors.slate900,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 16.h),
                  ],
                ),
              ),
              // Scrollable list
              Expanded(
                child: ListView.builder(
                  controller: scrollCtrl,
                  padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 16.h + bottom),
                  itemCount: _kAllowedCountries.length,
                  itemBuilder: (_, i) {
                    final c = _kAllowedCountries[i];
                    final isSelected = c.code == selected;
                    return GestureDetector(
                      onTap: () => Navigator.pop(context, c),
                      child: Container(
                        margin: EdgeInsets.only(bottom: 8.h),
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 13.h),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary.withOpacity(0.07)
                              : AppColors.slate50,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary.withOpacity(0.35)
                                : AppColors.slate100,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(c.flag, style: TextStyle(fontSize: 22.sp)),
                            SizedBox(width: 12.w),
                            Text(
                              c.name,
                              style: AppTextStyles.bodyMD.copyWith(
                                color: AppColors.slate900,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              c.code,
                              style: AppTextStyles.labelMD.copyWith(
                                color: AppColors.slate400,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (isSelected) ...[
                              SizedBox(width: 8.w),
                              Icon(Icons.check_rounded,
                                  size: 16.sp, color: AppColors.primary),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Date field — shows selected date or empty, tappable
// ─────────────────────────────────────────────────────────────────────────────

class _DateField extends StatelessWidget {
  const _DateField({required this.date, required this.onTap});
  final DateTime? date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.slate50,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.slate200),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                date == null ? '' : DateFormat('dd MMM yyyy').format(date!),
                style: AppTextStyles.bodyMD.copyWith(
                  color: date == null ? AppColors.slate400 : AppColors.slate900,
                ),
              ),
            ),
            Icon(
              Icons.calendar_today_outlined,
              size: 18.sp,
              color: AppColors.slate400,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Suffix/prefix numeric field
// ─────────────────────────────────────────────────────────────────────────────

class _SuffixField extends StatelessWidget {
  const _SuffixField({
    required this.controller,
    this.suffix,
    // ignore: unused_element_parameter
    this.prefix,
    this.validator,
  });

  final TextEditingController controller;
  final String? suffix;
  final String? prefix;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
      validator: validator,
      style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
      decoration: InputDecoration(
        prefixText: prefix,
        prefixStyle: AppTextStyles.bodyMD.copyWith(color: AppColors.slate600),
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
        isDense: true,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Price range row — Range N header + 3 fields + delete
// ─────────────────────────────────────────────────────────────────────────────

class _PriceRangeRow extends StatefulWidget {
  const _PriceRangeRow({
    required this.index,
    required this.range,
    required this.canDelete,
    required this.onDelete,
    required this.onChanged,
  });

  final int index;
  final PriceRange range;
  final bool canDelete;
  final VoidCallback onDelete;
  final ValueChanged<PriceRange> onChanged;

  @override
  State<_PriceRangeRow> createState() => _PriceRangeRowState();
}

class _PriceRangeRowState extends State<_PriceRangeRow> {
  late final TextEditingController _minCtrl;
  late final TextEditingController _maxCtrl;
  late final TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    final r = widget.range;
    _minCtrl = TextEditingController(text: r.minKg.toString());
    _maxCtrl = TextEditingController(text: r.maxKg.toString());
    _priceCtrl = TextEditingController(text: r.pricePerKg.toString());
  }

  @override
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _notify() {
    widget.onChanged(
      widget.range.copyWith(
        minKg: double.tryParse(_minCtrl.text) ?? 0,
        maxKg: double.tryParse(_maxCtrl.text) ?? 0,
        pricePerKg: double.tryParse(_priceCtrl.text) ?? 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.slate50,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Range ${widget.index + 1}',
                style: AppTextStyles.labelMD.copyWith(
                  color: AppColors.slate700,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (widget.canDelete)
                GestureDetector(
                  onTap: widget.onDelete,
                  child: Container(
                    width: 28.w,
                    height: 28.w,
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 14.sp,
                      color: AppColors.error,
                    ),
                  ),
                ),
            ],
          ),

          SizedBox(height: 10.h),

          // Fields
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _RangeField(
                      controller: _minCtrl,
                      onChanged: (_) => _notify(),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      context.l10n.minKgLabel,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.slate400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _RangeField(
                      controller: _maxCtrl,
                      onChanged: (_) => _notify(),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      context.l10n.maxKgLabel,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.slate400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _RangeField(
                      controller: _priceCtrl,
                      onChanged: (_) => _notify(),
                      prefix: '€ ',
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      context.l10n.pricePerKgLabel,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.slate400,
                      ),
                      textAlign: TextAlign.center,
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

class _RangeField extends StatelessWidget {
  const _RangeField({
    required this.controller,
    required this.onChanged,
    this.prefix,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? prefix;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
      textAlign: TextAlign.center,
      style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
      decoration: InputDecoration(
        prefixText: prefix,
        prefixStyle: AppTextStyles.bodyMD.copyWith(color: AppColors.slate600),
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.slate200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.slate200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
        isDense: true,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Info note — blue info icon + text
// ─────────────────────────────────────────────────────────────────────────────

class _InfoNote extends StatelessWidget {
  const _InfoNote({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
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
            size: 15.sp,
            color: AppColors.primary,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primary700,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sticky submit bar
// ─────────────────────────────────────────────────────────────────────────────

class _SubmitBar extends StatelessWidget {
  const _SubmitBar({
    required this.label,
    required this.isLoading,
    required this.onTap,
  });

  final String label;
  final bool isLoading;
  final VoidCallback onTap;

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
            backgroundColor: AppColors.primary,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          onPressed: isLoading ? null : onTap,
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
                  label,
                  style: AppTextStyles.buttonLG.copyWith(
                    color: AppColors.white,
                  ),
                ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Admin-locked section — min/max kg + fees set by admin, read-only for partner
// ─────────────────────────────────────────────────────────────────────────────

class _AdminLockedSection extends StatelessWidget {
  const _AdminLockedSection({
    required this.minKg,
    required this.maxKg,
    required this.pickupFee,
    required this.deliveryFee,
  });

  final String minKg;
  final String maxKg;
  final String pickupFee;
  final String deliveryFee;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.slate50,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 14.sp,
                color: AppColors.slate400,
              ),
              SizedBox(width: 6.w),
              Text(
                context.l10n.adminConfiguredLabel,
                style: AppTextStyles.labelMD.copyWith(
                  color: AppColors.slate500,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: AppColors.slate200,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  context.l10n.readOnlyLabel,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.slate500,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 10.h),

          Text(
            context.l10n.adminConfiguredNote,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.slate400,
              height: 1.45,
            ),
          ),

          SizedBox(height: 14.h),

          // Fields grid
          Row(
            children: [
              Expanded(
                child: _LockedField(
                  label: context.l10n.minPerBookingLabel,
                  value: '$minKg kg',
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _LockedField(
                  label: context.l10n.maxPerBookingLabel,
                  value: '$maxKg kg',
                ),
              ),
            ],
          ),

          SizedBox(height: 10.h),

          Row(
            children: [
              Expanded(
                child: _LockedField(
                  label: context.l10n.pickupExtraFeeLabel,
                  value: '€ $pickupFee',
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _LockedField(
                  label: context.l10n.deliveryExtraFeeLabel,
                  value: '€ $deliveryFee',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LockedField extends StatelessWidget {
  const _LockedField({required this.label, required this.value});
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
        SizedBox(height: 4.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
          decoration: BoxDecoration(
            color: AppColors.slate100,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.slate200),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: AppTextStyles.bodyMD.copyWith(
                    color: AppColors.slate500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(
                Icons.lock_outline_rounded,
                size: 13.sp,
                color: AppColors.slate300,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Danger zone — red section with delete button
// ─────────────────────────────────────────────────────────────────────────────

class _DangerZone extends StatelessWidget {
  const _DangerZone({required this.onDelete});
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.error.withOpacity(0.30)),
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
          Row(
            children: [
              Container(
                width: 28.w,
                height: 28.w,
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 14.sp,
                  color: AppColors.error,
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                context.l10n.dangerZoneTitle,
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          // Description
          Text(
            context.l10n.dangerZoneDesc,
            style: AppTextStyles.bodySM.copyWith(
              color: AppColors.slate500,
              height: 1.5,
            ),
          ),

          SizedBox(height: 14.h),

          // Delete button
          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: AppColors.error.withOpacity(0.50),
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
                backgroundColor: AppColors.error.withOpacity(0.04),
              ),
              onPressed: onDelete,
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 17.sp,
                color: AppColors.error,
              ),
              label: Text(
                context.l10n.deleteThisTrip,
                style: AppTextStyles.buttonMD.copyWith(color: AppColors.error),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stops preview — compact horizontal chips shown above Manage Stops button
// ─────────────────────────────────────────────────────────────────────────────

class _StopsPreview extends StatelessWidget {
  const _StopsPreview({required this.stops});
  final List<TripStop> stops;

  static const _maxVisible = 3;

  @override
  Widget build(BuildContext context) {
    final visible = stops.take(_maxVisible).toList();
    final overflow = stops.length - _maxVisible;

    return Wrap(
      spacing: 6.w,
      runSpacing: 6.h,
      children: [
        ...visible.map(
          (s) => Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: AppColors.primary50,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: AppColors.primary100),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.location_on_rounded,
                    size: 11.sp, color: AppColors.primary),
                SizedBox(width: 4.w),
                Text(
                  s.name.trim().isEmpty ? 'Stop ${s.order + 1}' : s.name.trim(),
                  style: AppTextStyles.labelSM.copyWith(
                    color: AppColors.primary700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (overflow > 0)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: AppColors.slate100,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              '+$overflow more',
              style: AppTextStyles.labelSM.copyWith(
                color: AppColors.slate500,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Manage Stops button — shown in edit mode instead of the toggle
// ─────────────────────────────────────────────────────────────────────────────

class _ManageStopsButton extends StatelessWidget {
  const _ManageStopsButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
        decoration: BoxDecoration(
          color: AppColors.primary50,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.primary.withOpacity(0.30)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.edit_location_alt_outlined,
              size: 18.sp,
              color: AppColors.primary,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                context.l10n.manageTripStopsLabel,
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 13.sp,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

// Stops toggle — shown in Route Details card; activates Step 2 on submit
// ─────────────────────────────────────────────────────────────────────────────

class _StopsToggle extends StatelessWidget {
  const _StopsToggle({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
        decoration: BoxDecoration(
          color: value
              ? AppColors.primary.withOpacity(0.06)
              : AppColors.slate50,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: value
                ? AppColors.primary.withOpacity(0.35)
                : AppColors.slate200,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.alt_route_rounded,
              size: 18.sp,
              color: value ? AppColors.primary : AppColors.slate400,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.addTripStopsLabel,
                    style: AppTextStyles.labelLG.copyWith(
                      color: value ? AppColors.primary : AppColors.slate800,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    value
                        ? context.l10n.stopsConfigureAfterSave
                        : context.l10n.stopsSetPickupDropoff,
                    style: AppTextStyles.caption.copyWith(
                      color: value ? AppColors.primary700 : AppColors.slate400,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: AppColors.primary,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
      ),
    );
  }
}
