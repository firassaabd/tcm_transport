import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/router/app_router.dart';
import 'package:tcm_transport/features/client/bookings/data/payment_provider.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Entry point — call this to show the sheet
// ─────────────────────────────────────────────────────────────────────────────

Future<void> showPaymentBottomSheet({
  required BuildContext context,
  required String bookingId,
  required double totalAmount,
  required double minimumAmount,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    useSafeArea: true,
    builder: (_) => _PaymentSheet(
      bookingId: bookingId,
      totalAmount: totalAmount,
      minimumAmount: minimumAmount,
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Bottom sheet
// ─────────────────────────────────────────────────────────────────────────────

class _PaymentSheet extends ConsumerWidget {
  const _PaymentSheet({
    required this.bookingId,
    required this.totalAmount,
    required this.minimumAmount,
  });

  final String bookingId;
  final double totalAmount;
  final double minimumAmount;

  Future<void> _pay(
    BuildContext context,
    WidgetRef ref,
    PaymentOption option,
  ) async {
    final checkout = await ref.read(paymentProvider.notifier).fetchCheckout(
      bookingId: bookingId,
      option: option,
    );

    if (!context.mounted) return;

    if (checkout == null) {
      final error =
          ref.read(paymentProvider).errorMessage ?? 'Payment failed.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    // Close the bottom sheet, then open WebView
    Navigator.pop(context);
    context.push(AppRoutes.paymentWebView, extra: <String, dynamic>{
      'url': checkout.checkoutUrl,
      'bookingId': bookingId,
      'paymentOption': option.name, // 'total' or 'minimum'
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(paymentProvider.select((s) => s.isLoading));

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLg,
            blurRadius: 32,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        0,
        AppSpacing.pagePadding,
        24.h + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Drag handle ───────────────────────────────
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

          // ── Header ────────────────────────────────────
          Row(
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.lock_outline_rounded,
                  size: 18.sp,
                  color: AppColors.success,
                ),
              ),
              SizedBox(width: 10.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Powered by',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.slate400,
                    ),
                  ),
                  Text(
                    'Stripe',
                    style: AppTextStyles.labelLG.copyWith(
                      color: AppColors.slate900,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 32.w,
                  height: 32.w,
                  decoration: BoxDecoration(
                    color: AppColors.slate100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16.sp,
                    color: AppColors.slate600,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 24.h),

          Text(
            'Choose payment option',
            style: AppTextStyles.headingSM.copyWith(
              color: AppColors.slate900,
              fontWeight: FontWeight.w700,
            ),
          ),

          SizedBox(height: 8.h),

          Text(
            'Stripe handles card, Apple Pay, and Google Pay.',
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate500),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: 24.h),

          // ── Pay Total button ──────────────────────────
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
              onPressed: isLoading
                  ? null
                  : () => _pay(context, ref, PaymentOption.total),
              child: isLoading
                  ? SizedBox(
                      width: 20.w,
                      height: 20.h,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : Text(
                      'Pay Total — €${totalAmount.toInt()}',
                      style: AppTextStyles.buttonLG.copyWith(
                        color: AppColors.white,
                      ),
                    ),
            ),
          ),

          SizedBox(height: 12.h),

          // ── Pay Minimum button ────────────────────────
          SizedBox(
            width: double.infinity,
            height: AppSizes.buttonHeightLG,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              onPressed: isLoading
                  ? null
                  : () => _pay(context, ref, PaymentOption.minimum),
              child: Text(
                'Pay Minimum — €${minimumAmount.toInt()}',
                style: AppTextStyles.buttonLG.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ),

          SizedBox(height: 14.h),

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
