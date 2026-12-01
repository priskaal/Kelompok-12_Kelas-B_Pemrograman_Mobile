import 'package:flutter/material.dart';
import 'package:fixcampus/features/reports/models/facility_report.dart';

/// Centralized color tokens for SiPajamma Light & Dark themes.
class AppColors {
  AppColors._();

  // Brand & Light Palette
  static const Color primary = Color(0xFFDC2626);
  static const Color primaryDark = Color(0xFFB91C1C);
  static const Color secondaryCoral = Color(0xFFFC9272);
  static const Color softPeach = Color(0xFFFEE2E2);
  static const Color navy = Color(0xFF1E293B);

  static const Color background = Color(0xFFF6F7F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1F5F9);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);

  // Dark Palette (WCAG AA compliant)
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkElevatedSurface = Color(0xFF273449);
  static const Color darkPrimary = Color(0xFFDC2626);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextMuted = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF334155);

  // Semantic colors
  static const Color success = Color(0xFF16A34A);
  static const Color darkSuccess = Color(0xFF4ADE80);
  static const Color warning = Color(0xFFF59E0B);
  static const Color darkWarning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFEF4444);
  static const Color darkError = Color(0xFFF87171);
  static const Color errorText = Color(0xFF991B1B);
  static const Color info = Color(0xFF2563EB);
  static const Color darkInfo = Color(0xFF60A5FA);

  // Light status chip colors (clearly distinct hues)
  static const Color submittedForeground = Color(0xFF1D4ED8);
  static const Color submittedBackground = Color(0xFFDBEAFE);
  static const Color inProgressForeground = Color(0xFFB45309);
  static const Color inProgressBackground = Color(0xFFFEF3C7);
  static const Color resolvedForeground = Color(0xFF15803D);
  static const Color resolvedBackground = Color(0xFFDCFCE7);

  static Color statusForeground(ReportStatus status, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (status) {
      ReportStatus.submitted => isDark ? darkInfo : submittedForeground,
      ReportStatus.inProgress => isDark ? darkWarning : inProgressForeground,
      ReportStatus.resolved => isDark ? darkSuccess : resolvedForeground,
    };
  }

  static Color statusBackground(ReportStatus status, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    if (!isDark) {
      return switch (status) {
        ReportStatus.submitted => submittedBackground,
        ReportStatus.inProgress => inProgressBackground,
        ReportStatus.resolved => resolvedBackground,
      };
    }
    return statusForeground(status, brightness).withValues(alpha: 0.16);
  }
}
