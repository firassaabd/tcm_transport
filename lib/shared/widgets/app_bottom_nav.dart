import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/l10n/l10n_extension.dart';
import '../../core/router/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

// ─────────────────────────────────────────────────────────────────────────────
// CLIENT bottom nav  (Home · My Bookings · Profile)  — matches Figma
// ─────────────────────────────────────────────────────────────────────────────

class ClientBottomNav extends StatelessWidget {
  const ClientBottomNav({super.key, required this.currentLocation});

  final String currentLocation;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = [
      _NavItem(label: l.navHome, icon: Icons.home_outlined, activeIcon: Icons.home_rounded, route: AppRoutes.clientHome),
      _NavItem(label: l.navBookings, icon: Icons.inventory_2_outlined, activeIcon: Icons.inventory_2_rounded, route: AppRoutes.clientBookings),
      _NavItem(label: l.navProfile, icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, route: AppRoutes.clientProfile),
    ];
    return _BottomNavBar(items: items, currentLocation: currentLocation);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// DELIVERY bottom nav  (Dashboard · Trips · Pickups · Profile)
// ─────────────────────────────────────────────────────────────────────────────

class DeliveryBottomNav extends StatelessWidget {
  const DeliveryBottomNav({super.key, required this.currentLocation});

  final String currentLocation;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = [
      _NavItem(label: l.navDashboard, icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard_rounded, route: AppRoutes.deliveryDashboard),
      _NavItem(label: l.navPickups, icon: Icons.inventory_2_outlined, activeIcon: Icons.inventory_2_rounded, route: AppRoutes.deliveryPickups),
      _NavItem(label: l.navTrips, icon: Icons.route_outlined, activeIcon: Icons.route_rounded, route: AppRoutes.deliveryTrips),
      _NavItem(label: l.navLedger, icon: Icons.account_balance_wallet_outlined, activeIcon: Icons.account_balance_wallet_rounded, route: AppRoutes.deliveryLedger),
      _NavItem(label: l.navProfile, icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, route: AppRoutes.deliveryProfile),
    ];
    return _BottomNavBar(items: items, currentLocation: currentLocation);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared internal implementation
// ─────────────────────────────────────────────────────────────────────────────

class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar({required this.items, required this.currentLocation});

  final List<_NavItem> items;
  final String currentLocation;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.bottomNavHeight + MediaQuery.of(context).padding.bottom,
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.slate200, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: items.map((item) {
            final isActive = currentLocation.startsWith(item.route);
            return Expanded(
              child: _NavItemTile(
                item: item,
                isActive: isActive,
                onTap: () => context.go(item.route),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _NavItemTile extends StatelessWidget {
  const _NavItemTile({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  final _NavItem item;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: AppSizes.bottomNavHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon with animated indicator pill
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary100 : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Icon(
                isActive ? item.activeIcon : item.icon,
                size: 22.sp,
                color: isActive ? AppColors.primary : AppColors.slate400,
              ),
            ),
            SizedBox(height: 2.h),
            // Label
            Text(
              item.label,
              style: AppTextStyles.labelSM.copyWith(
                color: isActive ? AppColors.primary : AppColors.slate400,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Data model
// ─────────────────────────────────────────────────────────────────────────────

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String route;
}
