import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// ─────────────────────────────────────────────────────────────────────────────
// TamtrakIcon — the circular T mark
// ─────────────────────────────────────────────────────────────────────────────

class TamtrakIcon extends StatelessWidget {
  const TamtrakIcon({super.key, this.size});
  final double? size;

  @override
  Widget build(BuildContext context) {
    final s = size ?? 48.w;
    return Image.asset(
      'assets/images/logo_icon.png',
      width: s,
      height: s,
      fit: BoxFit.contain,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TamtrakWordmark — "TAMTRAK" horizontal text logo
// ─────────────────────────────────────────────────────────────────────────────

class TamtrakWordmark extends StatelessWidget {
  const TamtrakWordmark({super.key, this.width});
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo_wordmark.png',
      width: width ?? 140.w,
      fit: BoxFit.contain,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TamtrakAppBar — dark rounded badge with icon, used in auth screens
// ─────────────────────────────────────────────────────────────────────────────

class TamtrakAppBar extends StatelessWidget {
  const TamtrakAppBar({super.key, this.size});
  final double? size;

  @override
  Widget build(BuildContext context) {
    final s = size ?? 72.w;
    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        color: const Color(0xFF0A0E1A),
        borderRadius: BorderRadius.circular(s * 0.27),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: const Color(0xFF10B981).withOpacity(0.15),
            blurRadius: 30,
            spreadRadius: -4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(s * 0.27),
        child: Padding(
          padding: EdgeInsets.all(s * 0.10),
          child: Image.asset(
            'assets/images/logo_icon.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
