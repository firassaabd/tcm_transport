import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/l10n/l10n_extension.dart';
import 'package:tcm_transport/features/partner/pickups/data/remaining_pickups_controller.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';

class RemainingPickupsPage extends ConsumerStatefulWidget {
  const RemainingPickupsPage({required this.tripId, super.key});

  final String tripId;

  @override
  ConsumerState<RemainingPickupsPage> createState() =>
      _RemainingPickupsPageState();
}

class _RemainingPickupsPageState extends ConsumerState<RemainingPickupsPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref
          .read(remainingPickupsControllerProvider.notifier)
          .fetchRemainingPickups(widget.tripId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(remainingPickupsControllerProvider);
    final isLoading = state.isLoadingFor(widget.tripId);
    final hasError = state.error != null && !state.isCachedFor(widget.tripId);
    final pickups = state.listFor(widget.tripId);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          context.l10n.remainingPickupsTitle,
          style: AppTextStyles.headingSM.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          color: AppColors.slate700,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Builder(
        builder: (_) {
          if (isLoading) return const _LoadingBody();
          if (hasError) {
            return _ErrorBody(
              onRetry: () => ref
                  .read(remainingPickupsControllerProvider.notifier)
                  .refreshRemainingPickups(widget.tripId),
            );
          }
          if (pickups.isEmpty) return const _EmptyBody();
          return _PickupList(pickups: pickups);
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Body states
// ─────────────────────────────────────────────────────────────────────────────

class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.somethingWentWrong,
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
          ),
          SizedBox(height: 16.h),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
            child: Text(
              context.l10n.retryAction,
              style: AppTextStyles.buttonMD.copyWith(color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 48.sp,
            color: AppColors.slate300,
          ),
          SizedBox(height: 16.h),
          Text(
            context.l10n.noRemainingPickups,
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Scrollable list
// ─────────────────────────────────────────────────────────────────────────────

class _PickupList extends StatelessWidget {
  const _PickupList({required this.pickups});
  final List<RemainingPickup> pickups;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.pagePadding,
        vertical: 20.h,
      ),
      itemCount: pickups.length,
      separatorBuilder: (_, i) => SizedBox(height: 12.h),
      itemBuilder: (_, i) => _PickupCard(pickup: pickups[i]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Individual pickup card
// ─────────────────────────────────────────────────────────────────────────────

class _PickupCard extends StatelessWidget {
  const _PickupCard({required this.pickup});
  final RemainingPickup pickup;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSm,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Avatar ───────────────────────────────
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: AppColors.primary50,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.person_rounded,
              size: 22.sp,
              color: AppColors.primary,
            ),
          ),

          SizedBox(width: 14.w),

          // ── Info (fills remaining width) ─────────
          // The badge lives INSIDE the Expanded so it is always
          // constrained — putting it as a Row sibling of Expanded
          // lets it grow unbounded and overflow.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        pickup.fullName.isNotEmpty ? pickup.fullName : '—',
                        style: AppTextStyles.labelLG.copyWith(
                          color: AppColors.slate900,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (pickup.pickupOption.isNotEmpty) ...[
                      SizedBox(width: 8.w),
                      _OptionBadge(option: pickup.pickupOption),
                    ],
                  ],
                ),
                SizedBox(height: 3.h),
                Text(
                  pickup.phone.isNotEmpty ? pickup.phone : '—',
                  style: AppTextStyles.bodySM.copyWith(
                    color: AppColors.slate500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionBadge extends StatelessWidget {
  const _OptionBadge({required this.option});
  final String option;

  String get _label => switch (option.toUpperCase()) {
    'STANDARD_HOME_PICKUP' => 'Standard',
    'ADVANCED_HOME_PICKUP' => 'Advanced',
    'SELF_DROPOFF_AT_TRANSPORTEUR_WAREHOUSE' => 'Warehouse',
    'SELF_DROPOFF_AT_TRANSPORTEUR_TRIPSTOP' => 'Trip Stop',
    'SELF_DROPOFF_AT_HUB' => 'Hub',
    _ => option.split('_').last,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        _label,
        style: AppTextStyles.labelSM.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
