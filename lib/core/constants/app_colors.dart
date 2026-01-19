import 'package:flutter/material.dart';

/// App color palette matching the web app design
class AppColors {
  // Primary colors (Sunrise theme - Orange/Amber gradient)
  static const Color primary = Color(0xFFF97316); // Orange-500
  static const Color primaryLight = Color(0xFFFB923C); // Orange-400
  static const Color primaryDark = Color(0xFFEA580C); // Orange-600

  // Secondary colors
  static const Color secondary = Color(0xFF3B82F6); // Blue-500
  static const Color secondaryLight = Color(0xFF60A5FA); // Blue-400
  static const Color secondaryDark = Color(0xFF2563EB); // Blue-600

  // Accent colors
  static const Color accent = Color(0xFFF59E0B); // Amber-500
  static const Color accentLight = Color(0xFFFBBF24); // Amber-400

  // Background colors - Light theme
  static const Color backgroundLight = Color(0xFFF8FAFC); // Slate-50
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);

  // Background colors - Dark theme
  static const Color backgroundDark = Color(0xFF0F172A); // Slate-900
  static const Color surfaceDark = Color(0xFF1E293B); // Slate-800
  static const Color cardDark = Color(0xFF334155); // Slate-700

  // Text colors - Light theme (MAXIMUM CONTRAST - BLACK)
  static const Color textPrimaryLight = Color(0xFF000000); // Pure black
  static const Color textSecondaryLight = Color(0xFF1A1A1A); // Near black
  static const Color textTertiaryLight = Color(0xFF333333); // Dark gray

  // Text colors - Dark theme (HIGH CONTRAST)
  static const Color textPrimaryDark = Color(0xFFFFFFFF); // White
  static const Color textSecondaryDark = Color(0xFFE2E8F0); // Slate-200 - bright gray
  static const Color textTertiaryDark = Color(0xFFCBD5E1); // Slate-300 - light gray

  // Status colors
  static const Color success = Color(0xFF22C55E); // Green-500
  static const Color successLight = Color(0xFFDCFCE7); // Green-100
  static const Color successDark = Color(0xFF16A34A); // Green-600

  static const Color warning = Color(0xFFEAB308); // Yellow-500
  static const Color warningLight = Color(0xFFFEF9C3); // Yellow-100
  static const Color warningDark = Color(0xFFCA8A04); // Yellow-600

  static const Color error = Color(0xFFEF4444); // Red-500
  static const Color errorLight = Color(0xFFFEE2E2); // Red-100
  static const Color errorDark = Color(0xFFDC2626); // Red-600

  static const Color info = Color(0xFF3B82F6); // Blue-500
  static const Color infoLight = Color(0xFFDBEAFE); // Blue-100
  static const Color infoDark = Color(0xFF2563EB); // Blue-600

  // Lead status colors
  static const Color leadNew = Color(0xFF3B82F6); // Blue
  static const Color leadContacted = Color(0xFFF59E0B); // Amber
  static const Color leadQualified = Color(0xFF8B5CF6); // Violet
  static const Color leadProposal = Color(0xFF06B6D4); // Cyan
  static const Color leadNegotiation = Color(0xFFEC4899); // Pink
  static const Color leadWon = Color(0xFF22C55E); // Green
  static const Color leadLost = Color(0xFFEF4444); // Red
  static const Color leadFollowUp = Color(0xFFF97316); // Orange

  // Priority colors
  static const Color priorityHigh = Color(0xFFEF4444); // Red
  static const Color priorityMedium = Color(0xFFF59E0B); // Amber
  static const Color priorityLow = Color(0xFF22C55E); // Green

  // Border colors
  static const Color borderLight = Color(0xFFE2E8F0); // Slate-200
  static const Color borderDark = Color(0xFF475569); // Slate-600

  // Divider colors
  static const Color dividerLight = Color(0xFFF1F5F9); // Slate-100
  static const Color dividerDark = Color(0xFF334155); // Slate-700

  // Overlay colors
  static const Color overlayLight = Color(0x80000000);
  static const Color overlayDark = Color(0xB3000000);

  // Shimmer colors
  static const Color shimmerBase = Color(0xFFE2E8F0);
  static const Color shimmerHighlight = Color(0xFFF8FAFC);

  // Chart colors
  static const List<Color> chartColors = [
    Color(0xFFF97316), // Orange
    Color(0xFF3B82F6), // Blue
    Color(0xFF22C55E), // Green
    Color(0xFF8B5CF6), // Violet
    Color(0xFFEC4899), // Pink
    Color(0xFF06B6D4), // Cyan
    Color(0xFFF59E0B), // Amber
    Color(0xFF14B8A6), // Teal
  ];

  // Gradient for primary actions
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Gradient for cards
  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFF97316), Color(0xFFF59E0B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
