import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../data/hub_batches_provider.dart';
import '../../data/hub_session_provider.dart';
import '../../data/models/hub_batch_model.dart';
import '../../data/models/hub_model.dart';
import '../../profile/presentation/hub_profile_page.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Page
// ─────────────────────────────────────────────────────────────────────────────

class HubDashboardPage extends StatefulWidget {
  const HubDashboardPage({super.key});

  @override
  State<HubDashboardPage> createState() => _HubDashboardPageState();
}

class _HubDashboardPageState extends State<HubDashboardPage> {
  int _selectedIndex = 0;

  static const _navItems = [
    _NavItem(icon: Icons.inventory_2_rounded, label: 'Dashboard'),
    _NavItem(icon: Icons.receipt_long_rounded, label: 'Ledger'),
    _NavItem(icon: Icons.person_rounded, label: 'Profile'),
  ];

  void _goToLedger() => setState(() => _selectedIndex = 1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _DashboardTab(onRequestPayout: _goToLedger),
          const _PlaceholderTab(label: 'Ledger'),
          const HubProfileTab(),
        ],
      ),
      bottomNavigationBar: _HubBottomNav(
        items: _navItems,
        selectedIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Dashboard tab
// ─────────────────────────────────────────────────────────────────────────────

class _DashboardTab extends ConsumerWidget {
  const _DashboardTab({required this.onRequestPayout});
  final VoidCallback onRequestPayout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(hubSessionProvider);

    return sessionAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _ErrorState(message: e.toString()),
      data: (session) {
        final hub = session.first;
        if (hub == null) return const _EmptyState();
        return _DashboardBody(hub: hub, onRequestPayout: onRequestPayout);
      },
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.hub, required this.onRequestPayout});
  final HubModel hub;
  final VoidCallback onRequestPayout;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.pagePadding,
          vertical: AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HubHeaderCard(hub: hub),
            SizedBox(height: 24.h),
            _ActivitySection(hub: hub),
            SizedBox(height: 24.h),
            const _InventorySection(),
            SizedBox(height: 24.h),
            _QuickActionsSection(onRequestPayout: onRequestPayout),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Header card — name, status, capacity bars
// ─────────────────────────────────────────────────────────────────────────────

class _HubHeaderCard extends StatelessWidget {
  const _HubHeaderCard({required this.hub});
  final HubModel hub;

  @override
  Widget build(BuildContext context) {
    final cap = hub.capacity;
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.slate200.withOpacity(0.6),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hub.name,
                      style: AppTextStyles.headingMD.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate900,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: BoxDecoration(
                            color: hub.isActive
                                ? AppColors.success
                                : AppColors.warning,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          hub.isActive ? 'Active' : hub.status.capitalize(),
                          style: AppTextStyles.labelSM.copyWith(
                            color: hub.isActive
                                ? AppColors.success
                                : AppColors.warning,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Icon(
                  Icons.inventory_2_rounded,
                  size: 24.sp,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),

          SizedBox(height: 20.h),

          _CapacityRow(
            label: 'Capacity',
            current: cap.occupiedWeightKg,
            max: cap.maxParcelWeightKg,
            unit: 'kg',
            fraction: (cap.weightUtilizationPercent / 100).clamp(0.0, 1.0),
            color: AppColors.primary,
          ),

          SizedBox(height: 14.h),

          _CapacityRow(
            label: 'Volume',
            current: cap.occupiedVolumeM3,
            max: cap.maxParcelVolumeM3,
            unit: 'm³',
            fraction: (cap.volumeUtilizationPercent / 100).clamp(0.0, 1.0),
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _CapacityRow extends StatelessWidget {
  const _CapacityRow({
    required this.label,
    required this.current,
    required this.max,
    required this.unit,
    required this.fraction,
    required this.color,
  });

  final String label;
  final double current;
  final double max;
  final String unit;
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final cur = current == current.truncate() ? current.toInt() : current;
    final mx = max == max.truncate() ? max.toInt() : max;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTextStyles.bodySM.copyWith(color: AppColors.slate500),
            ),
            Text(
              '$cur / $mx $unit',
              style: AppTextStyles.labelSM.copyWith(
                color: AppColors.slate800,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 6.h,
            backgroundColor: AppColors.slate100,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Today's Activity
// ─────────────────────────────────────────────────────────────────────────────

class _ActivitySection extends StatelessWidget {
  const _ActivitySection({required this.hub});
  final HubModel hub;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.calendar_today_rounded,
                size: 16.sp, color: AppColors.slate700),
            SizedBox(width: 8.w),
            Text(
              "Today's Activity",
              style: AppTextStyles.headingSM.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.slate900,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _ActivityCard(
                label: 'Received',
                value: hub.metrics.stored.today,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _ActivityCard(
                label: 'Released',
                value: hub.metrics.released.today,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.label, required this.value});
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: AppColors.slate200.withOpacity(0.5),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: AppTextStyles.bodySM.copyWith(color: AppColors.slate500)),
          SizedBox(height: 8.h),
          Text(
            '$value',
            style: AppTextStyles.headingLG.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.slate900,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Current Inventory — live from hubBatchesProvider (first 3 parcels)
// ─────────────────────────────────────────────────────────────────────────────

class _InventorySection extends ConsumerWidget {
  const _InventorySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final batchesAsync = ref.watch(hubBatchesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Current Inventory',
              style: AppTextStyles.headingSM.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.slate900,
              ),
            ),
            GestureDetector(
              onTap: () => context.push(AppRoutes.hubInventory),
              child: Text(
                'View All',
                style: AppTextStyles.labelSM.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        batchesAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Text(
              'Could not load inventory.',
              style: AppTextStyles.bodySM.copyWith(color: AppColors.slate400),
            ),
          ),
          data: (batches) {
            final items = batches.allParcels.take(3).toList();
            if (items.isEmpty) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Text(
                  'No items in inventory.',
                  style: AppTextStyles.bodySM
                      .copyWith(color: AppColors.slate400),
                ),
              );
            }
            return Column(
              children: items
                  .map((item) => Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: _BatchItemCard(item: item),
                      ))
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _BatchItemCard extends StatelessWidget {
  const _BatchItemCard({required this.item});
  final HubParcelItem item;

  Color get _statusBg => switch (item.bucket) {
        'STORED' => AppColors.primary100,
        'READY' => AppColors.secondary100,
        _ => AppColors.slate100,
      };

  Color get _statusFg => switch (item.bucket) {
        'STORED' => AppColors.primary700,
        'READY' => AppColors.secondary600,
        _ => AppColors.slate600,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: AppColors.slate200.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.shortRef,
                  style: AppTextStyles.labelMD.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate900,
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Text(
                      item.senderLabel,
                      style: AppTextStyles.bodySM
                          .copyWith(color: AppColors.slate500),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: Icon(Icons.north_east_rounded,
                          size: 12.sp, color: AppColors.slate400),
                    ),
                    Flexible(
                      child: Text(
                        item.recipientName,
                        style: AppTextStyles.bodySM
                            .copyWith(color: AppColors.slate500),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: _statusBg,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(
              item.displayStatus,
              style: AppTextStyles.labelSM.copyWith(
                color: _statusFg,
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
// Quick Actions
// ─────────────────────────────────────────────────────────────────────────────

class _QuickActionsSection extends StatelessWidget {
  const _QuickActionsSection({required this.onRequestPayout});
  final VoidCallback onRequestPayout;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: AppTextStyles.headingSM.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.slate900,
          ),
        ),
        SizedBox(height: 12.h),
        _QuickActionCard(
          icon: Icons.layers_rounded,
          iconBg: AppColors.primary100,
          iconColor: AppColors.primary,
          label: 'See Batches',
          onTap: () {},
        ),
        SizedBox(height: 10.h),
        _QuickActionCard(
          icon: Icons.paid_rounded,
          iconBg: AppColors.secondary100,
          iconColor: AppColors.secondary,
          label: 'Request Payout',
          onTap: onRequestPayout,
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: [
            BoxShadow(
              color: AppColors.slate200.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, size: 20.sp, color: iconColor),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.labelLG.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.slate800,
                ),
              ),
            ),
            Icon(Icons.north_east_rounded,
                size: 18.sp, color: AppColors.slate400),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bottom nav
// ─────────────────────────────────────────────────────────────────────────────

class _NavItem {
  const _NavItem({required this.icon, required this.label});
  final IconData icon;
  final String label;
}

class _HubBottomNav extends StatelessWidget {
  const _HubBottomNav({
    required this.items,
    required this.selectedIndex,
    required this.onTap,
  });

  final List<_NavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.bottomNavHeight + MediaQuery.of(context).padding.bottom,
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.slate200,
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: List.generate(items.length, (i) {
          final isSelected = i == selectedIndex;
          final color = isSelected ? AppColors.primary : AppColors.slate400;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(i),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(items[i].icon, size: 22.sp, color: color),
                  SizedBox(height: 4.h),
                  Text(
                    items[i].label,
                    style: AppTextStyles.caption.copyWith(
                      color: color,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// State screens
// ─────────────────────────────────────────────────────────────────────────────

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(label,
          style: AppTextStyles.headingSM.copyWith(color: AppColors.slate400)),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inventory_2_outlined, size: 48.sp, color: AppColors.slate300),
          SizedBox(height: 12.h),
          Text(
            'No hub found.',
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.pagePadding),
        child: Text(
          'Failed to load hub data.\n$message',
          style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// String helper
// ─────────────────────────────────────────────────────────────────────────────

extension on String {
  String capitalize() =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
}

