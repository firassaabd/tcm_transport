import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';
import '../../../../core/l10n/l10n_extension.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Earning entry model
// ─────────────────────────────────────────────────────────────────────────────

class EarningEntry {
  const EarningEntry({
    required this.ref,
    required this.origin,
    required this.destination,
    required this.amount,
    required this.date,
    this.parcelCount = 1,
  });

  final String ref;
  final String origin;
  final String destination;
  final double amount;
  final DateTime date;
  final int parcelCount;
}

// ─────────────────────────────────────────────────────────────────────────────
// Mock data
// ─────────────────────────────────────────────────────────────────────────────

final _kEarnings = <EarningEntry>[
  EarningEntry(
    ref: 'SHP-4521',
    origin: 'Paris',
    destination: 'Tunis',
    amount: 145.50,
    date: DateTime(2026, 2, 23),
    parcelCount: 2,
  ),
  EarningEntry(
    ref: 'SHP-4519',
    origin: 'Lyon',
    destination: 'Algiers',
    amount: 220.00,
    date: DateTime(2026, 2, 23),
    parcelCount: 3,
  ),
  EarningEntry(
    ref: 'SHP-4518',
    origin: 'Paris',
    destination: 'Casablanca',
    amount: 95.00,
    date: DateTime(2026, 2, 22),
    parcelCount: 1,
  ),
  EarningEntry(
    ref: 'SHP-4515',
    origin: 'Marseille',
    destination: 'Tunis',
    amount: 185.00,
    date: DateTime(2026, 2, 21),
    parcelCount: 2,
  ),
  EarningEntry(
    ref: 'SHP-4512',
    origin: 'Paris',
    destination: 'Rabat',
    amount: 165.50,
    date: DateTime(2026, 2, 20),
    parcelCount: 2,
  ),
  EarningEntry(
    ref: 'SHP-4508',
    origin: 'Lyon',
    destination: 'Tunis',
    amount: 205.00,
    date: DateTime(2026, 2, 19),
    parcelCount: 3,
  ),
  EarningEntry(
    ref: 'SHP-4505',
    origin: 'Paris',
    destination: 'Algiers',
    amount: 175.00,
    date: DateTime(2026, 2, 18),
    parcelCount: 2,
  ),
  EarningEntry(
    ref: 'SHP-4502',
    origin: 'Marseille',
    destination: 'Casablanca',
    amount: 135.00,
    date: DateTime(2026, 2, 17),
    parcelCount: 1,
  ),
  EarningEntry(
    ref: 'SHP-4498',
    origin: 'Paris',
    destination: 'Tunis',
    amount: 155.50,
    date: DateTime(2026, 2, 16),
    parcelCount: 2,
  ),
  EarningEntry(
    ref: 'SHP-4495',
    origin: 'Lyon',
    destination: 'Rabat',
    amount: 190.00,
    date: DateTime(2026, 2, 15),
    parcelCount: 3,
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// Page
// ─────────────────────────────────────────────────────────────────────────────

class PartnerLedgerPage extends StatelessWidget {
  const PartnerLedgerPage({super.key});

  double get _totalEarned => _kEarnings.fold(0, (s, e) => s + e.amount);

  double get _thisMonth {
    final now = DateTime.now();
    return _kEarnings
        .where((e) => e.date.month == now.month && e.date.year == now.year)
        .fold(0, (s, e) => s + e.amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Page title ─────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.pagePadding,
                  20.h,
                  AppSpacing.pagePadding,
                  16.h,
                ),
                child: Text(
                  context.l10n.ledgerTitle,
                  style: AppTextStyles.displaySmall.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            // ── Summary card ───────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding,
                ),
                child: _SummaryCard(
                  totalEarned: _totalEarned,
                  thisMonth: _thisMonth,
                ),
              ),
            ),

            SliverToBoxAdapter(child: SizedBox(height: 24.h)),

            // ── Section label ──────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding,
                ),
                child: Text(
                  'Earnings History',
                  style: AppTextStyles.labelLG.copyWith(
                    color: AppColors.slate700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(child: SizedBox(height: 12.h)),

            // ── Entries list ───────────────────────────
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pagePadding,
                0,
                AppSpacing.pagePadding,
                32.h,
              ),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: _EarningCard(entry: _kEarnings[i]),
                  ),
                  childCount: _kEarnings.length,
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
// Summary card — Total earned + This Month, no payout/balance/banking
// ─────────────────────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.totalEarned, required this.thisMonth});

  final double totalEarned;
  final double thisMonth;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Total earned label
          Text(
            'Total Earned',
            style: AppTextStyles.bodySM.copyWith(color: AppColors.slate500),
          ),

          SizedBox(height: 6.h),

          // Big amount
          Text(
            '€${totalEarned.toStringAsFixed(2)}',
            style: AppTextStyles.displayMedium.copyWith(
              color: AppColors.slate900,
              fontWeight: FontWeight.w700,
            ),
          ),

          SizedBox(height: 14.h),
          Divider(height: 1, color: AppColors.slate100),
          SizedBox(height: 14.h),

          // This month row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'This Month',
                style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
              ),
              Text(
                '€${thisMonth.toStringAsFixed(2)}',
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          SizedBox(height: 10.h),

          // Trips collected row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Trips Completed',
                style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
              ),
              Text(
                '${_kEarnings.length}',
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.slate800,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // Info note — replaces the payout button
          Container(
            width: double.infinity,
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
                  size: 14.sp,
                  color: AppColors.primary,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'Payments are collected directly from clients. '
                    'This ledger tracks your earnings per completed shipment.',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary700,
                      height: 1.5,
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

// ─────────────────────────────────────────────────────────────────────────────
// Earning entry card — ref + route + amount + date, no status badge
// ─────────────────────────────────────────────────────────────────────────────

class _EarningCard extends StatelessWidget {
  const _EarningCard({required this.entry});
  final EarningEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.slate100),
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
          // ── Row 1: ref + parcel count ──────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                entry.ref,
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.slate900,
                  fontWeight: FontWeight.w700,
                ),
              ),
              // Parcel count chip — lightweight, no status color
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: AppColors.slate100,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 11.sp,
                      color: AppColors.slate500,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      '${entry.parcelCount} parcel${entry.parcelCount != 1 ? 's' : ''}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.slate500,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 6.h),

          // ── Row 2: route ───────────────────────────
          Row(
            children: [
              Text(
                entry.origin,
                style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate600),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 12.sp,
                  color: AppColors.slate400,
                ),
              ),
              Text(
                entry.destination,
                style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate600),
              ),
            ],
          ),

          SizedBox(height: 10.h),

          // ── Row 3: amount + date ───────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Amount — green + prefix
              Text(
                '+€${entry.amount.toStringAsFixed(2)}',
                style: AppTextStyles.headingSM.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w700,
                ),
              ),

              // Date
              Text(
                DateFormat('d MMM yyyy').format(entry.date),
                style: AppTextStyles.bodySM.copyWith(color: AppColors.slate400),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
