import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/router/app_router.dart';
import 'package:tcm_transport/features/client/profile/application/recipient_controller.dart';
import 'package:tcm_transport/features/client/profile/data/models/recipient_models.dart';
import 'package:tcm_transport/shared/theme/app_colors.dart';
import 'package:tcm_transport/shared/theme/app_text_styles.dart';

import 'personal_information_page.dart' show ProfileBackButton;
import '../../../../core/l10n/l10n_extension.dart';

class SavedReceiversPage extends ConsumerWidget {
  const SavedReceiversPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipientsAsync = ref.watch(recipientsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 3,
        shadowColor: const Color(0x1A0F172A),
        leading: ProfileBackButton(),
        title: Text(
          'Saved Receivers',
          style: AppTextStyles.headingSM.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          // Refresh button
          IconButton(
            onPressed: () => ref.read(recipientsProvider.notifier).refresh(),
            icon: Icon(
              Icons.refresh_rounded,
              size: 20.sp,
              color: AppColors.slate600,
            ),
          ),
        ],
      ),
      body: recipientsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _ErrorState(
          message: e.toString(),
          onRetry: () => ref.read(recipientsProvider.notifier).refresh(),
        ),
        data: (recipients) => recipients.isEmpty
            ? _EmptyState()
            : ListView.separated(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding,
                  vertical: 16.h,
                ),
                itemCount: recipients.length,
                separatorBuilder: (_, __) => SizedBox(height: 12.h),
                itemBuilder: (ctx, i) => _ReceiverCard(
                  receiver: recipients[i],
                  onEdit: () => context.push(
                    AppRoutes.addReceiver,
                    extra: recipients[i],
                  ),
                  onDelete: () => _confirmDelete(ctx, ref, recipients[i]),
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.addReceiver),
        backgroundColor: AppColors.primary,
        child: Icon(Icons.add_rounded, color: AppColors.white, size: 26.sp),
      ),
    );
  }

  // ── Delete confirmation ────────────────────────────

  void _confirmDelete(BuildContext context, WidgetRef ref, Recipient r) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Text(
          'Remove Receiver',
          style: AppTextStyles.headingSM.copyWith(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Remove ${r.fullName} from your saved receivers?',
          style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate600),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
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
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ref.read(recipientsProvider.notifier).delete(r.id);
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(context.l10n.failedDeleteItem),
                    ),
                  );
                }
              }
            },
            child: Text(
              'Remove',
              style: AppTextStyles.buttonMD.copyWith(color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Receiver card
// ─────────────────────────────────────────────────────────────────────────────

class _ReceiverCard extends StatelessWidget {
  const _ReceiverCard({
    required this.receiver,
    required this.onEdit,
    required this.onDelete,
  });
  final Recipient receiver;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar initials
          Container(
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(
              color: AppColors.primary50,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${receiver.firstName.isNotEmpty ? receiver.firstName[0] : ''}${receiver.lastName.isNotEmpty ? receiver.lastName[0] : ''}'
                    .toUpperCase(),
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          SizedBox(width: 12.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name
                Text(
                  receiver.fullName,
                  style: AppTextStyles.labelLG.copyWith(
                    color: AppColors.slate900,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: 6.h),

                // Phone
                _InfoRow(icon: Icons.phone_outlined, text: receiver.phone),

                if (receiver.email != null) ...[
                  SizedBox(height: 4.h),
                  _InfoRow(icon: Icons.email_outlined, text: receiver.email!),
                ],

                SizedBox(height: 4.h),

                // Address
                _InfoRow(
                  icon: Icons.location_on_outlined,
                  text: [
                    receiver.address,
                    if ((receiver.postalCode ?? '').isNotEmpty)
                      receiver.postalCode!,
                    receiver.city,
                    receiver.country,
                  ].where((s) => s.isNotEmpty).join(', '),
                  multiline: true,
                ),
              ],
            ),
          ),

          SizedBox(width: 8.w),

          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: onEdit,
                child: Container(
                  width: 34.w,
                  height: 34.w,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.edit_outlined,
                    size: 15.sp,
                    color: AppColors.primary,
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              GestureDetector(
                onTap: onDelete,
                child: Container(
                  width: 34.w,
                  height: 34.w,
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: 15.sp,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.text,
    this.multiline = false,
  });
  final IconData icon;
  final String text;
  final bool multiline;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: multiline
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.only(top: multiline ? 2.h : 0),
          child: Icon(icon, size: 13.sp, color: AppColors.slate400),
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodySM.copyWith(color: AppColors.slate600),
            maxLines: multiline ? 3 : 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty + Error states
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.group_outlined, size: 52.sp, color: AppColors.slate300),
          SizedBox(height: 14.h),
          Text(
            context.l10n.noReceivers,
            style: AppTextStyles.headingSM.copyWith(color: AppColors.slate500),
          ),
          SizedBox(height: 6.h),
          Text(
            'Recipients you ship to will appear here.',
            style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate400),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 48.sp,
              color: AppColors.slate300,
            ),
            SizedBox(height: 14.h),
            Text(
              'Could not load receivers',
              style: AppTextStyles.headingSM.copyWith(
                color: AppColors.slate700,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              message,
              style: AppTextStyles.bodySM.copyWith(color: AppColors.slate400),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh_rounded, size: 16.sp),
              label: Text(context.l10n.retryAction),
            ),
          ],
        ),
      ),
    );
  }
}
