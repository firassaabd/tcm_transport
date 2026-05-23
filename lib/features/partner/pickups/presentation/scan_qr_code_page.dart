import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tcm_transport/core/constants/app_spacing.dart';
import 'package:tcm_transport/core/router/app_router.dart';
import 'package:tcm_transport/features/partner/pickups/data/pickup_scan_provider.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_text_styles.dart';
import '../../../../core/l10n/l10n_extension.dart';

/// Scan Pickup QR — camera preview with viewfinder overlay.
/// Scanned/entered value = bookingId (plain UUID string from the QR code).
/// Flow: scan → POST /transporteur/pickups/scan → GET /transporteur/pickups/{id}
///       → navigate to VerifyPickupPage with full PickupApiResponse.
class ScanPickupQrPage extends ConsumerStatefulWidget {
  const ScanPickupQrPage({super.key});

  @override
  ConsumerState<ScanPickupQrPage> createState() => _ScanPickupQrPageState();
}

class _ScanPickupQrPageState extends ConsumerState<ScanPickupQrPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanCtrl;
  late final Animation<double> _scanAnim;
  final MobileScannerController _cameraCtrl = MobileScannerController();

  /// Guards against processing the same QR multiple times in quick succession.
  bool _hasScanned = false;

  @override
  void initState() {
    super.initState();
    _scanCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _scanAnim = CurvedAnimation(parent: _scanCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _scanCtrl.dispose();
    _cameraCtrl.dispose();
    super.dispose();
  }

  // ── QR detected by camera ─────────────────────────────────────────────────

  void _onQrDetected(BarcodeCapture capture) {
    if (_hasScanned) return;
    final raw = capture.barcodes.firstOrNull?.rawValue;
    if (raw == null || raw.trim().isEmpty) return;
    _hasScanned = true;
    _processBookingId(raw.trim());
  }

  // ── Manual entry ──────────────────────────────────────────────────────────

  void _onManualEntry() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ManualCodeSheet(
        onSubmit: (code) => _processBookingId(code),
      ),
    );
  }

  // ── Core flow: bookingId → API → navigate ─────────────────────────────────

  Future<void> _processBookingId(String bookingId) async {
    final pickup = await ref
        .read(pickupScanProvider.notifier)
        .scan(bookingId);

    if (!mounted) return;

    if (pickup != null) {
      // Reset scan guard so the page is ready next time
      _hasScanned = false;
      ref.read(pickupScanProvider.notifier).reset();
      context.push(AppRoutes.verifyPickup, extra: pickup);
    } else {
      _hasScanned = false;
      final err =
          ref.read(pickupScanProvider).errorMessage ?? 'Unknown error.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(
      pickupScanProvider.select((s) => s.isLoading),
    );

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          context.l10n.scanQrTitle,
          style: AppTextStyles.headingSM.copyWith(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Stack(
        children: [
          // ── Live camera feed ────────────────────────────────────────────
          MobileScanner(
            controller: _cameraCtrl,
            onDetect: isLoading ? null : _onQrDetected,
          ),

          // ── Viewfinder overlay ──────────────────────────────────────────
          Center(child: _Viewfinder(scanAnim: _scanAnim)),

          // ── Bottom panel ────────────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _BottomPanel(
              onManualEntry: isLoading ? null : _onManualEntry,
            ),
          ),

          // ── Loading overlay (during API calls) ──────────────────────────
          if (isLoading) _LoadingOverlay(),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Loading overlay — shown while the two API calls are in progress
// ─────────────────────────────────────────────────────────────────────────────

class _LoadingOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.55),
      child: Center(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 22.h),
          decoration: BoxDecoration(
            color: const Color(0xFF1A2235),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 16.h),
              Text(
                context.l10n.loadingPickupDetails,
                style: AppTextStyles.bodyMD.copyWith(
                  color: Colors.white.withOpacity(0.85),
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
// Viewfinder — unchanged visual design
// ─────────────────────────────────────────────────────────────────────────────

class _Viewfinder extends StatelessWidget {
  const _Viewfinder({required this.scanAnim});
  final Animation<double> scanAnim;

  @override
  Widget build(BuildContext context) {
    final size = 270.w;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Semi-transparent tint
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: const Color(0xFF1A2235).withOpacity(0.35),
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),

          // Center parcel icon hint
          Center(
            child: Container(
              width: 60.w,
              height: 60.w,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: Colors.white.withOpacity(0.15),
                  width: 1.5,
                ),
              ),
              child: Icon(
                Icons.inventory_2_outlined,
                size: 28.sp,
                color: Colors.white.withOpacity(0.30),
              ),
            ),
          ),

          // Animated blue scan line
          AnimatedBuilder(
            animation: scanAnim,
            builder: (_, __) {
              final top = scanAnim.value * (size - 4.h);
              return Positioned(
                top: top,
                left: 12.w,
                right: 12.w,
                child: Container(
                  height: 2.h,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        AppColors.primary.withOpacity(0.8),
                        AppColors.primary,
                        AppColors.primary.withOpacity(0.8),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // Corner brackets
          CustomPaint(
            size: Size(size, size),
            painter: _CornerBracketsPainter(),
          ),
        ],
      ),
    );
  }
}

/// Draws 4 blue corner L-brackets inside the viewfinder
class _CornerBracketsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const len = 28.0;
    const r = 14.0;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(r, 0)
        ..lineTo(len, 0)
        ..moveTo(0, r)
        ..lineTo(0, len),
      paint,
    );
    canvas.drawArc(Rect.fromLTWH(0, 0, r * 2, r * 2), 3.14, 1.57, false, paint);

    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - len, 0)
        ..lineTo(size.width - r, 0)
        ..moveTo(size.width, r)
        ..lineTo(size.width, len),
      paint,
    );
    canvas.drawArc(
      Rect.fromLTWH(size.width - r * 2, 0, r * 2, r * 2),
      4.71,
      1.57,
      false,
      paint,
    );

    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - len)
        ..lineTo(0, size.height - r)
        ..moveTo(r, size.height)
        ..lineTo(len, size.height),
      paint,
    );
    canvas.drawArc(
      Rect.fromLTWH(0, size.height - r * 2, r * 2, r * 2),
      1.57,
      1.57,
      false,
      paint,
    );

    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width, size.height - len)
        ..lineTo(size.width, size.height - r)
        ..moveTo(size.width - len, size.height)
        ..lineTo(size.width - r, size.height),
      paint,
    );
    canvas.drawArc(
      Rect.fromLTWH(size.width - r * 2, size.height - r * 2, r * 2, r * 2),
      0,
      1.57,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Bottom panel — hint text + manual entry button
// ─────────────────────────────────────────────────────────────────────────────

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({required this.onManualEntry});
  final VoidCallback? onManualEntry; // null while loading

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.25),
      padding: EdgeInsets.fromLTRB(
        24.w,
        28.h,
        24.w,
        28.h + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.scanQrHint,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMD.copyWith(
              color: Colors.white.withOpacity(0.80),
              height: 1.55,
            ),
          ),

          SizedBox(height: 20.h),

          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              onPressed: onManualEntry,
              icon: Icon(
                Icons.keyboard_outlined,
                size: 18.sp,
                color: Colors.black87,
              ),
              label: Text(
                context.l10n.enterCodeManually,
                style: AppTextStyles.buttonLG.copyWith(color: Colors.black87),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Manual code entry bottom sheet
// ─────────────────────────────────────────────────────────────────────────────

class _ManualCodeSheet extends StatefulWidget {
  const _ManualCodeSheet({required this.onSubmit});
  final ValueChanged<String> onSubmit;

  @override
  State<_ManualCodeSheet> createState() => _ManualCodeSheetState();
}

class _ManualCodeSheetState extends State<_ManualCodeSheet> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
            Text(
              context.l10n.enterBookingId,
              style: AppTextStyles.headingSM.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: _ctrl,
              autofocus: true,
              style: AppTextStyles.bodyMD.copyWith(color: AppColors.slate900),
              decoration: InputDecoration(
                hintText: context.l10n.pasteBookingIdHint,
                hintStyle: AppTextStyles.bodyMD.copyWith(
                  color: AppColors.slate400,
                ),
                filled: true,
                fillColor: AppColors.slate100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 18.w,
                  vertical: 14.h,
                ),
              ),
            ),
            SizedBox(height: 16.h),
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
                onPressed: () {
                  final code = _ctrl.text.trim();
                  if (code.isEmpty) return;
                  Navigator.pop(context);
                  widget.onSubmit(code);
                },
                child: Text(
                  context.l10n.confirmAction,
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
