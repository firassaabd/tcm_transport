import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/l10n/l10n_extension.dart';
import 'package:tcm_transport/core/network/dio_client.dart';
import 'package:tcm_transport/features/partner/trips/application/trips_controller.dart';
import 'package:tcm_transport/features/partner/trips/data/models/partner_trip_model.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Country data (same list as create_trip_page)
// ─────────────────────────────────────────────────────────────────────────────

class _Country {
  const _Country(this.code, this.flag, this.name);
  final String code;
  final String flag;
  final String name;
}

const _kCountries = [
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
// TripStopsPage — Step 2 of the Create/Manage Trip flow.
//
// Receives:
//   tripId   — the already-created trip's server ID
//   isEditing — true when coming from Manage Trip (pre-loads existing stops)
//   initialStops — existing stops in Manage mode (empty list for Create mode)
//
// On finish → POST /trips/{tripId}/stops then pops all the way back to trips.
// ─────────────────────────────────────────────────────────────────────────────

class TripStopsPage extends ConsumerStatefulWidget {
  const TripStopsPage({
    super.key,
    required this.tripId,
    required this.departureCity,
    required this.arrivalCity,
    this.isEditing = false,
    this.initialStops = const [],
  });

  final String tripId;
  final String departureCity;
  final String arrivalCity;
  final bool isEditing;
  final List<TripStop> initialStops;

  @override
  ConsumerState<TripStopsPage> createState() => _TripStopsPageState();
}

class _TripStopsPageState extends ConsumerState<TripStopsPage> {
  late List<TripStop> _stops;
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _stops = widget.initialStops.isNotEmpty
        ? List.from(widget.initialStops)
        : [];
  }

  // ── Add a new empty stop ───────────────────────────────────────────────────

  void _addStop() {
    setState(() {
      _stops.add(
        TripStop(
          id: 'ts_${DateTime.now().millisecondsSinceEpoch}',
          order: _stops.length,
        ),
      );
    });
  }

  // ── Remove a stop ──────────────────────────────────────────────────────────

  void _removeStop(int index) {
    setState(() {
      _stops.removeAt(index);
      _reorder();
    });
  }

  // ── Reindex order fields after any reorder/remove ──────────────────────────

  void _reorder() {
    for (var i = 0; i < _stops.length; i++) {
      _stops[i] = _stops[i].copyWith(order: i);
    }
  }

  // ── Submit ─────────────────────────────────────────────────────────────────

  Future<void> _onFinish() async {
    final invalid = _stops.any((s) => s.name.trim().isEmpty);
    if (invalid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.fillCityForEachStop)),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      final dio = ref.read(dioClientProvider);

      if (widget.isEditing) {
        // Bulk-sync: PUT /transporteur/trip-stops/trip/{tripId}/bulk-sync
        await dio.patch(
          '/transporteur/trip-stops/trip/${widget.tripId}/bulk-sync',
          data: {
            'tripStops': _stops.asMap().entries.map((e) {
              final s = e.value;
              final Map<String, dynamic> body = {
                'city': s.name.trim(),
                'address': s.address.trim(),
                if (s.country != null) 'country': s.country,
                'order': e.key + 1,
                'allowPickup': s.allowPickup,
                'allowDropoff': s.allowDropoff,
                if (s.openDate != null) 'openDate': s.openDate,
                if (s.openTime != null) 'openTime': s.openTime,
                if (s.closeTime != null) 'closeTime': s.closeTime,
              };
              // Include id only for existing stops (not locally-created ones)
              if (!s.isNew) body['id'] = s.id;
              return body;
            }).toList(),
          },
        );
      } else {
        // Create: POST /transporteur/trip-stops/bulk
        await dio.post(
          '/transporteur/trip-stops/bulk',
          data: {
            'tripId': widget.tripId,
            'tripStops': _stops.asMap().entries.map((e) {
              final s = e.value;
              return {
                'city': s.name.trim(),
                'address': s.address.trim(),
                if (s.country != null) 'country': s.country,
                'order': e.key + 1,
                'allowPickup': s.allowPickup,
                'allowDropoff': s.allowDropoff,
              };
            }).toList(),
          },
        );
      }

      if (!mounted) return;
      // Refresh trips list so stops are visible immediately
      await ref.read(tripsControllerProvider.notifier).fetchTrips();
      if (!mounted) return;
      context.go('/delivery/trips');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Stops saved successfully'
                : 'Trip created successfully',
          ),
        ),
      );
    } on DioException catch (e) {
      if (!mounted) return;
      final msg = e.response?.data is Map
          ? e.response!.data['message'] as String? ?? 'Failed to save stops'
          : 'Failed to save stops';
      setState(() {
        _isSubmitting = false;
        _submitError = msg;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppColors.error),
      );
    }
  }

  // ── Skip (no stops) ────────────────────────────────────────────────────────

  void _onSkip() => context.go('/delivery/trips');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // ── Step indicator ─────────────────────────────────────────────────
          _StepIndicator(currentStep: 2),

          // ── Route pill ─────────────────────────────────────────────────────
          _RoutePill(
            departure: widget.departureCity,
            arrival: widget.arrivalCity,
            stopCount: _stops.length,
          ),

          // ── Stops list (drag-reorder) ──────────────────────────────────────
          Expanded(
            child: _stops.isEmpty
                ? _EmptyState(onAdd: _addStop)
                : _StopsList(
                    stops: _stops,
                    isEditing: widget.isEditing,
                    onReorder: (oldIdx, newIdx) {
                      setState(() {
                        if (newIdx > oldIdx) newIdx--;
                        final item = _stops.removeAt(oldIdx);
                        _stops.insert(newIdx, item);
                        _reorder();
                      });
                    },
                    onChanged: (index, stop) {
                      setState(() => _stops[index] = stop);
                    },
                    onRemove: _removeStop,
                  ),
          ),

          // ── Bottom action bar ──────────────────────────────────────────────
          _ActionBar(
            stopCount: _stops.length,
            isSubmitting: _isSubmitting,
            onAdd: _addStop,
            onFinish: _onFinish,
            onSkip: _onSkip,
            isEditing: widget.isEditing,
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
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
        widget.isEditing ? 'Manage Stops' : 'Add Trip Stops',
        style: AppTextStyles.headingSM.copyWith(
          color: AppColors.slate900,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Step indicator — "Step 1 ✓  →  Step 2 •"
// ─────────────────────────────────────────────────────────────────────────────

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.currentStep});
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
      child: Row(
        children: [
          _StepDot(label: 'Trip Details', done: true, active: false),
          Expanded(
            child: Container(
              height: 2,
              margin: EdgeInsets.symmetric(horizontal: 8.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primary],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          _StepDot(label: 'Stops', done: false, active: true),
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.label,
    required this.done,
    required this.active,
  });
  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = done || active ? AppColors.primary : AppColors.slate300;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 26.w,
          height: 26.w,
          decoration: BoxDecoration(
            color: done
                ? AppColors.primary
                : (active ? AppColors.primary50 : AppColors.slate100),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: active && !done ? 2 : 0),
          ),
          child: Center(
            child: done
                ? Icon(Icons.check_rounded, size: 13.sp, color: AppColors.white)
                : Text(
                    active ? '2' : '1',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: active ? AppColors.primary : AppColors.slate400,
                    ),
                  ),
          ),
        ),
        SizedBox(width: 6.w),
        Text(
          label,
          style: AppTextStyles.labelSM.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Route pill — shows departure → N stops → arrival
// ─────────────────────────────────────────────────────────────────────────────

class _RoutePill extends StatelessWidget {
  const _RoutePill({
    required this.departure,
    required this.arrival,
    required this.stopCount,
  });
  final String departure;
  final String arrival;
  final int stopCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        0,
        AppSpacing.pagePadding,
        14.h,
      ),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: AppColors.primary50,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.primary100),
        ),
        child: Row(
          children: [
            Icon(Icons.route_outlined, size: 15.sp, color: AppColors.primary),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                stopCount == 0
                    ? '$departure  →  $arrival'
                    : '$departure  →  $stopCount stop${stopCount == 1 ? '' : 's'}  →  $arrival',
                style: AppTextStyles.labelMD.copyWith(
                  color: AppColors.primary700,
                  fontWeight: FontWeight.w600,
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
// Empty state
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72.w,
              height: 72.w,
              decoration: BoxDecoration(
                color: AppColors.primary50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add_location_alt_outlined,
                size: 32.sp,
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              'No stops yet',
              style: AppTextStyles.headingSM.copyWith(
                color: AppColors.slate800,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Add intermediate stops where passengers can drop off or pick up parcels along the route.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMD.copyWith(
                color: AppColors.slate400,
                height: 1.55,
              ),
            ),
            SizedBox(height: 28.h),
            SizedBox(
              height: 48.h,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                ),
                onPressed: onAdd,
                icon: Icon(Icons.add_rounded, size: 18.sp),
                label: Text(
                  'Add First Stop',
                  style: AppTextStyles.buttonLG.copyWith(
                    color: AppColors.white,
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
// Stops list — ReorderableListView for drag-and-drop
// ─────────────────────────────────────────────────────────────────────────────

class _StopsList extends StatelessWidget {
  const _StopsList({
    required this.stops,
    required this.onReorder,
    required this.onChanged,
    required this.onRemove,
    required this.isEditing,
  });

  final List<TripStop> stops;
  final void Function(int oldIndex, int newIndex) onReorder;
  final void Function(int index, TripStop stop) onChanged;
  final void Function(int index) onRemove;
  final bool isEditing;

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        12.h,
        AppSpacing.pagePadding,
        16.h,
      ),
      onReorder: onReorder,
      proxyDecorator: (child, index, animation) =>
          Material(color: Colors.transparent, child: child),
      itemCount: stops.length,
      itemBuilder: (context, index) {
        return _StopCard(
          key: ValueKey(stops[index].id),
          stop: stops[index],
          index: index,
          total: stops.length,
          isEditing: isEditing,
          onChanged: (updated) => onChanged(index, updated),
          onRemove: () => onRemove(index),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stop card — editable fields + toggles + drag handle
// ─────────────────────────────────────────────────────────────────────────────

class _StopCard extends StatefulWidget {
  const _StopCard({
    super.key,
    required this.stop,
    required this.index,
    required this.total,
    required this.isEditing,
    required this.onChanged,
    required this.onRemove,
  });

  final TripStop stop;
  final int index;
  final int total;
  final bool isEditing;
  final ValueChanged<TripStop> onChanged;
  final VoidCallback onRemove;

  @override
  State<_StopCard> createState() => _StopCardState();
}

class _StopCardState extends State<_StopCard> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.stop.name);
    _addressCtrl = TextEditingController(text: widget.stop.address);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  void _notify({
    String? name,
    String? address,
    String? country,
    bool? allowPickup,
    bool? allowDropoff,
    String? openDate,
    String? openTime,
    String? closeTime,
  }) {
    widget.onChanged(
      widget.stop.copyWith(
        name: name ?? _nameCtrl.text,
        address: address ?? _addressCtrl.text,
        country: country ?? widget.stop.country,
        allowPickup: allowPickup,
        allowDropoff: allowDropoff,
        openDate: openDate ?? widget.stop.openDate,
        openTime: openTime ?? widget.stop.openTime,
        closeTime: closeTime ?? widget.stop.closeTime,
      ),
    );
  }

  Future<void> _pickOpenDate() async {
    final now = DateTime.now();
    final initial = widget.stop.openDate != null
        ? DateTime.tryParse(widget.stop.openDate!) ?? now
        : now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 730)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      _notify(
        openDate:
            '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}',
      );
    }
  }

  Future<void> _pickTime({required bool isOpen}) async {
    final current = isOpen ? widget.stop.openTime : widget.stop.closeTime;
    TimeOfDay initial = const TimeOfDay(hour: 8, minute: 0);
    if (current != null) {
      final parts = current.split(':');
      if (parts.length == 2) {
        initial = TimeOfDay(
          hour: int.tryParse(parts[0]) ?? 8,
          minute: int.tryParse(parts[1]) ?? 0,
        );
      }
    }
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      final formatted =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      if (isOpen) {
        _notify(openTime: formatted);
      } else {
        _notify(closeTime: formatted);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final stop = widget.stop;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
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
          // ── Card header — order badge + label + drag handle + delete ────────
          Container(
            padding: EdgeInsets.fromLTRB(14.w, 12.h, 8.w, 0),
            child: Row(
              children: [
                // Order number badge
                Container(
                  width: 26.w,
                  height: 26.w,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${widget.index + 1}',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    stop.name.trim().isEmpty
                        ? 'Stop ${widget.index + 1}'
                        : stop.name.trim(),
                    style: AppTextStyles.labelLG.copyWith(
                      color: stop.name.trim().isEmpty
                          ? AppColors.slate400
                          : AppColors.slate900,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                // Delete button
                GestureDetector(
                  onTap: widget.onRemove,
                  child: Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 16.sp,
                      color: AppColors.error,
                    ),
                  ),
                ),
                SizedBox(width: 4.w),

                // Drag handle — must use ReorderableDragStartListener
                ReorderableDragStartListener(
                  index: widget.index,
                  child: Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: BoxDecoration(
                      color: AppColors.slate100,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.drag_indicator_rounded,
                      size: 16.sp,
                      color: AppColors.slate400,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Fields ─────────────────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 0),
            child: Column(
              children: [
                // Country picker + city field on the same row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StopCountryPicker(
                      value: widget.stop.country,
                      onChanged: (code) => _notify(country: code),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: _StopTextField(
                        controller: _nameCtrl,
                        hint: 'City (e.g. Lyon)',
                        icon: Icons.location_on_outlined,
                        onChanged: (_) => _notify(),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10.h),

                // Address
                _StopTextField(
                  controller: _addressCtrl,
                  hint: 'Full address (optional)',
                  icon: Icons.map_outlined,
                  onChanged: (_) => _notify(),
                ),
              ],
            ),
          ),

          // ── Toggles ────────────────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(
              14.w,
              12.h,
              14.w,
              widget.isEditing ? 0 : 14.h,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _TogglePill(
                    icon: Icons.archive_outlined,
                    label: 'Allow Pickup',
                    value: stop.allowPickup,
                    onChanged: (v) => _notify(allowPickup: v),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: _TogglePill(
                    icon: Icons.unarchive_outlined,
                    label: 'Allow Dropoff',
                    value: stop.allowDropoff,
                    onChanged: (v) => _notify(allowDropoff: v),
                  ),
                ),
              ],
            ),
          ),

          // ── Schedule (edit mode only) ──────────────────────────────────────
          if (widget.isEditing)
            Padding(
              padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 14.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(height: 1, color: AppColors.slate100),
                  SizedBox(height: 10.h),
                  Text(
                    'Schedule',
                    style: AppTextStyles.labelSM.copyWith(
                      color: AppColors.slate500,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  // Open date
                  _ScheduleTile(
                    icon: Icons.calendar_today_outlined,
                    label: 'Open Date',
                    value: stop.openDate ?? 'Not set',
                    onTap: _pickOpenDate,
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Expanded(
                        child: _ScheduleTile(
                          icon: Icons.access_time_rounded,
                          label: 'Opens',
                          value: stop.openTime ?? '--:--',
                          onTap: () => _pickTime(isOpen: true),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: _ScheduleTile(
                          icon: Icons.access_time_filled_rounded,
                          label: 'Closes',
                          value: stop.closeTime ?? '--:--',
                          onTap: () => _pickTime(isOpen: false),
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
// Small text field used inside each stop card
// ─────────────────────────────────────────────────────────────────────────────

class _StopTextField extends StatelessWidget {
  const _StopTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
        prefixIcon: Icon(icon, size: 16.sp, color: AppColors.slate400),
        prefixIconConstraints: BoxConstraints(minWidth: 38.w, minHeight: 0),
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
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        isDense: true,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Toggle pill — compact on/off tile
// ─────────────────────────────────────────────────────────────────────────────

class _TogglePill extends StatelessWidget {
  const _TogglePill({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: value
              ? AppColors.primary.withOpacity(0.07)
              : AppColors.slate50,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: value
                ? AppColors.primary.withOpacity(0.30)
                : AppColors.slate200,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 14.sp,
              color: value ? AppColors.primary : AppColors.slate400,
            ),
            SizedBox(width: 6.w),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.labelSM.copyWith(
                  color: value ? AppColors.primary : AppColors.slate500,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(width: 4.w),
            _MiniSwitch(value: value),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Schedule tile — tappable row showing a date or time value
// ─────────────────────────────────────────────────────────────────────────────

class _ScheduleTile extends StatelessWidget {
  const _ScheduleTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: AppColors.slate50,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.slate200),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14.sp, color: AppColors.primary),
            SizedBox(width: 6.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.slate400,
                    ),
                  ),
                  Text(
                    value,
                    style: AppTextStyles.labelSM.copyWith(
                      color: AppColors.slate800,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.edit_outlined, size: 12.sp, color: AppColors.slate400),
          ],
        ),
      ),
    );
  }
}

class _MiniSwitch extends StatelessWidget {
  const _MiniSwitch({required this.value});
  final bool value;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 30.w,
      height: 17.h,
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: value ? AppColors.primary : AppColors.slate300,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Align(
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 13.w,
          height: 13.w,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Country picker — compact flag+code button used inside each stop card
// ─────────────────────────────────────────────────────────────────────────────

class _StopCountryPicker extends StatelessWidget {
  const _StopCountryPicker({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  _Country? get _selected => value == null
      ? null
      : _kCountries.firstWhere(
          (c) => c.code == value,
          orElse: () => _kCountries.first,
        );

  Future<void> _openSheet(BuildContext context) async {
    final picked = await showModalBottomSheet<_Country>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _CountryPickerSheet(selected: value),
    );
    if (picked != null) onChanged(picked.code);
  }

  @override
  Widget build(BuildContext context) {
    final sel = _selected;
    return GestureDetector(
      onTap: () => _openSheet(context),
      child: Container(
        height: 48.h,
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: BoxDecoration(
          color: AppColors.slate50,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: sel != null
                ? AppColors.primary.withOpacity(0.4)
                : AppColors.slate200,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(sel?.flag ?? '🌍', style: TextStyle(fontSize: 18.sp)),
            SizedBox(width: 4.w),
            Text(
              sel?.code ?? '??',
              style: AppTextStyles.labelLG.copyWith(
                color: sel != null ? AppColors.slate900 : AppColors.slate400,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(width: 2.w),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 14.sp,
              color: AppColors.slate400,
            ),
          ],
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
                      'Select Country',
                      style: AppTextStyles.headingSM.copyWith(
                        color: AppColors.slate900,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 16.h),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollCtrl,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: _kCountries.length,
                  itemBuilder: (_, i) {
                    final c = _kCountries[i];
                    final isSelected = c.code == selected;
                    return ListTile(
                      onTap: () => Navigator.pop(context, c),
                      leading: Text(
                        c.flag,
                        style: TextStyle(fontSize: 24.sp),
                      ),
                      title: Text(
                        c.name,
                        style: AppTextStyles.bodyMD.copyWith(
                          color: AppColors.slate900,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(
                              Icons.check_rounded,
                              color: AppColors.primary,
                              size: 18.sp,
                            )
                          : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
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
// Bottom action bar
// ─────────────────────────────────────────────────────────────────────────────

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.stopCount,
    required this.isSubmitting,
    required this.onAdd,
    required this.onFinish,
    required this.onSkip,
    required this.isEditing,
  });

  final int stopCount;
  final bool isSubmitting;
  final VoidCallback onAdd;
  final VoidCallback onFinish;
  final VoidCallback onSkip;
  final bool isEditing;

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Add stop + Finish row
          Row(
            children: [
              // Add stop button
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: AppSizes.buttonHeightLG,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                    ),
                    onPressed: isSubmitting ? null : onAdd,
                    icon: Icon(
                      Icons.add_rounded,
                      size: 18.sp,
                      color: AppColors.primary,
                    ),
                    label: Text(
                      'Add Stop',
                      style: AppTextStyles.buttonLG.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(width: 12.w),

              // Finish / Save button
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: AppSizes.buttonHeightLG,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                    ),
                    onPressed: isSubmitting ? null : onFinish,
                    child: isSubmitting
                        ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.white,
                            ),
                          )
                        : Text(
                            isEditing ? 'Save Stops' : 'Finish',
                            style: AppTextStyles.buttonLG.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),

          // Skip link (Create mode only, and only when no stops added yet)
          if (!isEditing && stopCount == 0) ...[
            SizedBox(height: 10.h),
            GestureDetector(
              onTap: onSkip,
              child: Text(
                'Skip — no stops needed',
                style: AppTextStyles.bodyMD.copyWith(
                  color: AppColors.slate400,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.slate400,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
