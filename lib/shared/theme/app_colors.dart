import 'package:flutter/material.dart';

/// Central color palette for Transport Colis Maghreb.
/// All colors reference this file — never hardcode hex values elsewhere.
///
/// Design System:
///   Primary  → Mediterranean Blue #2563EB  (trustworthy, strong)
///   Secondary → North African Amber #F59E0B (warm, energetic)
///   Neutrals  → Slate-based grayscale       (clean, high-contrast)
abstract class AppColors {
  AppColors._();

  // ── Brand: Mediterranean Blue ──────────────────────
  static const Color primary = Color(0xFF2563EB);
  static const Color primary700 = Color(0xFF1D4ED8); // pressed / active
  static const Color primary600 = Color(0xFF2563EB); // default (alias)
  static const Color primary500 = Color(0xFF3B82F6); // hover tint
  static const Color primary200 = Color.fromARGB(255, 194, 220, 255);
  static const Color primary100 = Color(0xFFDBEAFE); // chip / badge bg
  static const Color primary50 = Color(0xFFEFF6FF); // very light tint

  // ── Brand: North African Amber ─────────────────────
  static const Color secondary = Color(0xFFF59E0B);
  static const Color secondary600 = Color(0xFFD97706); // pressed
  static const Color secondary100 = Color(0xFFFEF3C7); // badge bg
  static const Color secondary50 = Color(0xFFFFFBEB); // light tint

  // ── Slate Neutrals (high-contrast readability) ─────
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color white = Color(0xFFFFFFFF);

  // Aliases so existing code doesn't break ───────────
  static const Color black = slate900;
  static const Color grey900 = slate900;
  static const Color grey800 = slate800;
  static const Color grey700 = slate700;
  static const Color grey500 = slate500;
  static const Color grey400 = slate400;
  static const Color grey300 = slate300;
  static const Color grey200 = slate200;
  static const Color grey100 = slate100;

  // ── Semantic: Emerald Success ──────────────────────
  static const Color success = Color(0xFF10B981);
  static const Color success600 = Color(0xFF059669);
  static const Color success100 = Color(0xFFD1FAE5);
  static const Color success50 = Color(0xFFECFDF5);

  // ── Semantic: Amber Warning ────────────────────────
  static const Color warning = Color(0xFFF59E0B);
  static const Color warning600 = Color(0xFFD97706);
  static const Color warning100 = Color(0xFFFEF3C7);
  static const Color warning50 = Color(0xFFFFFBEB);

  // ── Semantic: Red Error ────────────────────────────
  static const Color error = Color(0xFFEF4444);
  static const Color error600 = Color(0xFFDC2626);
  static const Color error100 = Color(0xFFFEE2E2);
  static const Color error50 = Color(0xFFFEF2F2);

  // ── Semantic: Info (Cyan) ─────────────────────────
  static const Color info = Color(0xFF06B6D4);
  static const Color info100 = Color(0xFFCFFAFE);
  static const Color info50 = Color(0xFFECFEFF);

  // ── Legacy light aliases ───────────────────────────
  static const Color successLight = success50;
  static const Color warningLight = warning50;
  static const Color errorLight = error50;
  static const Color infoLight = info50;
  static const Color primaryLight = primary50;
  static const Color secondaryLight = secondary50;
  static const Color primaryDark = primary700;
  static const Color secondaryDark = secondary600;

  // ── Surfaces ──────────────────────────────────────
  static const Color background = slate50;
  static const Color surface = white;
  static const Color surfaceVariant = slate100;

  // ── Status / Badge Colors ─────────────────────────
  static const Color badgeDefaultBg = slate100;
  static const Color badgeDefaultFg = slate700;
  static const Color badgeSecondaryBg = secondary100;
  static const Color badgeSecondaryFg = secondary600;
  static const Color badgeSuccessBg = success100;
  static const Color badgeSuccessFg = success600;
  static const Color badgeWarningBg = warning100;
  static const Color badgeWarningFg = warning600;
  static const Color badgeErrorBg = error100;
  static const Color badgeErrorFg = error600;
  static const Color badgeInfoBg = primary100;
  static const Color badgeInfoFg = primary700;
  static const Color badgeVerifiedBg = success100;
  static const Color badgeVerifiedFg = success600;
  static const Color badgeCompletedBg = slate200;
  static const Color badgeCompletedFg = slate700;

  // ── Legacy status aliases ──────────────────────────
  static const Color statusPending = warning;
  static const Color statusConfirmed = success;
  static const Color statusInTransit = primary;
  static const Color statusDelivered = success600;
  static const Color statusCancelled = error;

  // ── Dark Theme Surfaces ───────────────────────────
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceVariant = Color(0xFF293548);

  // ── Shadows ───────────────────────────────────────
  static const Color shadowSm = Color(0x0A0F172A); // 4% opacity
  static const Color shadowMd = Color(0x140F172A); // 8% opacity
  static const Color shadowLg = Color(0x1F0F172A); // 12% opacity
}
