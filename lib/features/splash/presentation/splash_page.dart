import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/logout_service.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../features/partner/kyc/data/kyc_repository.dart';
import '../../../shared/theme/app_text_styles.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with SingleTickerProviderStateMixin {
  static const _minDisplayDuration = Duration(milliseconds: 2000);

  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _wordmarkFade;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnim = CurvedAnimation(
      parent: _animCtrl,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );

    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _animCtrl,
            curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
          ),
        );

    _wordmarkFade = CurvedAnimation(
      parent: _animCtrl,
      curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
    );

    _animCtrl.forward();
    _resolveAndNavigate();
  }

  Future<void> _resolveAndNavigate() async {
    final results = await Future.wait([
      Future.delayed(_minDisplayDuration),
      _resolveRoute(),
    ]);
    if (mounted) context.go(results[1] as String);
  }

  Future<String> _resolveRoute() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.prefAccessToken);
    final role = prefs.getString(AppConstants.prefUserRole);
    final onboardingDone =
        prefs.getBool(AppConstants.prefOnboardingDone) ?? false;

    if (!onboardingDone) return AppRoutes.onboarding;

    if (token != null && token.isNotEmpty) {
      if (role == AppConstants.roleClient) return AppRoutes.clientHome;

      if (role == AppConstants.roleHub) return AppRoutes.hubDetails;

      if (role == AppConstants.roleDelivery) {
        try {
          final status =
              await ref.read(kycRepositoryProvider).getStatus();
          switch (status) {
            case KycStatus.approved:
              return AppRoutes.deliveryDashboard;
            case KycStatus.rejected:
              await LogoutService.silentLogout(ref);
              return AppRoutes.login;
            case KycStatus.pending:
              return AppRoutes.kycPending;
            case KycStatus.notStarted:
              return AppRoutes.kycUpload;
          }
        } catch (_) {
          // Network error — let them in; the dashboard will handle it
          return AppRoutes.deliveryDashboard;
        }
      }
    }
    return AppRoutes.login;
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Dark gradient background matching the logo aesthetic
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: Stack(
        children: [
          // ── Background glow ──────────────────────────
          Positioned(
            top: -80,
            left: -60,
            child: Container(
              width: 320.w,
              height: 320.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF2563EB).withOpacity(0.18),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            right: -40,
            child: Container(
              width: 260.w,
              height: 260.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF10B981).withOpacity(0.14),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ── Main content ─────────────────────────────
          SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Icon logo ─────────────────────────
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: _PulsingIcon(),
                    ),
                  ),

                  SizedBox(height: 28.h),

                  // ── TAMTRAK wordmark ──────────────────
                  FadeTransition(
                    opacity: _wordmarkFade,
                    child: Image.asset(
                      'assets/images/logo_wordmark_v2.png',
                      width: 220.w,
                      fit: BoxFit.contain,
                    ),
                  ),

                  SizedBox(height: 10.h),

                  FadeTransition(
                    opacity: _wordmarkFade,
                    child: Text(
                      context.l10n.splashTagline,
                      style: AppTextStyles.bodySM.copyWith(
                        color: Colors.white.withOpacity(0.40),
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Bottom loader ─────────────────────────────
          Positioned(
            bottom: 48.h,
            left: 0,
            right: 0,
            child: Column(
              children: [
                SizedBox(
                  width: 22.w,
                  height: 22.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
                    color: const Color(0xFF10B981).withOpacity(0.70),
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  context.l10n.loading,
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white.withOpacity(0.30),
                    letterSpacing: 0.5,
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
// Pulsing T icon with glow ring
// ─────────────────────────────────────────────────────────────────────────────

class _PulsingIcon extends StatefulWidget {
  @override
  State<_PulsingIcon> createState() => _PulsingIconState();
}

class _PulsingIconState extends State<_PulsingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  late final Animation<double> _scale;
  late final Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _scale = Tween<double>(
      begin: 1.0,
      end: 1.04,
    ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));

    _glow = Tween<double>(
      begin: 0.3,
      end: 0.7,
    ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer glow ring
            Container(
              width: 130.w,
              height: 130.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(
                      0xFF2563EB,
                    ).withOpacity(_glow.value * 0.3),
                    blurRadius: 40,
                    spreadRadius: 8,
                  ),
                  BoxShadow(
                    color: const Color(
                      0xFF10B981,
                    ).withOpacity(_glow.value * 0.2),
                    blurRadius: 60,
                    spreadRadius: 4,
                  ),
                ],
              ),
            ),

            // Icon image
            ScaleTransition(scale: _scale, child: child!),
          ],
        );
      },
      child: Image.asset(
        'assets/images/logo_icon.png',
        width: 110.w,
        height: 110.w,
        fit: BoxFit.contain,
      ),
    );
  }
}
