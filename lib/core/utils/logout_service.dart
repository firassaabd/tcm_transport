import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../router/app_router.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/client/profile/application/profile_controller.dart';
import '../../features/client/profile/application/recipient_controller.dart';
import '../../features/hub/data/hub_session_provider.dart';
import '../../features/partner/profile/application/partner_status_provider.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/theme/app_text_styles.dart';

abstract class LogoutService {
  /// Shows confirmation sheet, calls POST /auth/logout, then clears session.
  /// Pass [ref] so the repository can be accessed.
  static Future<void> confirm(BuildContext context, WidgetRef ref) async {
    final confirmed = await _showConfirmSheet(context);
    if (confirmed != true) return;
    if (!context.mounted) return;

    // Call the API (repo clears cookies + prefs internally)
    await ref.read(authRepositoryProvider).logout();

    // Invalidate all user-scoped providers so the next user gets fresh data.
    ref.invalidate(profileProvider);
    ref.invalidate(recipientsProvider);
    ref.invalidate(partnerStatusProvider);
    ref.invalidate(hubSessionProvider);

    if (context.mounted) context.go(AppRoutes.login);
  }

  /// Silently clears session without showing a confirmation dialog.
  /// Used for forced logout (e.g. KYC rejected on app start).
  static Future<void> silentLogout(WidgetRef ref) async {
    await ref.read(authRepositoryProvider).logout();
    ref.invalidate(profileProvider);
    ref.invalidate(recipientsProvider);
    ref.invalidate(partnerStatusProvider);
    ref.invalidate(hubSessionProvider);
  }

  static Future<bool?> _showConfirmSheet(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const _LogoutConfirmSheet(),
    );
  }
}

class _LogoutConfirmSheet extends StatelessWidget {
  const _LogoutConfirmSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        24 + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.slate200,
              borderRadius: BorderRadius.circular(100),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.logout_rounded, size: 26, color: AppColors.error),
          ),
          const SizedBox(height: 16),
          Text(
            'Log Out',
            style: AppTextStyles.headingMD.copyWith(
              color: AppColors.slate900,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Are you sure you want to log out\nof your account?',
            style: AppTextStyles.bodyMD.copyWith(
              color: AppColors.slate500,
              height: 1.55,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                'Yes, Log Out',
                style: AppTextStyles.buttonLG.copyWith(color: AppColors.white),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.slate200),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Cancel',
                style: AppTextStyles.buttonLG.copyWith(
                  color: AppColors.slate700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
