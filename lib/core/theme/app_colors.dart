import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors (from your UI design)
  static const Color primary = Color(0xFF007AFF); // Blue
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);

  // Background
  static const Color background = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFF8F8F8);
  static const Color scaffoldBackground = Color(0xFFFFFFFF);

  // Text Colors
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color textTertiary = Color(0xFFC7C7CC);

  // Borders & Dividers
  static const Color border = Color(0xFFE5E5EA);
  static const Color divider = Color(0xFFE5E5EA);

  // Status Colors
  static const Color success = Color(0xFF34C759);
  static const Color error = Color(0xFFFF3B30);
  static const Color warning = Color(0xFFFF9500);
  static const Color info = Color(0xFF5AC8FA);

  // Following Badge (green badge in your UI)
  static const Color followingBadge = Color(0xFF34C759);

  // Social Actions
  static const Color likeRed = Color(0xFFFF3B30);
  static const Color commentGray = Color(0xFF8E8E93);
  static const Color shareBlue = Color(0xFF007AFF);

  // Gradient (for reel overlay)
  static const List<Color> reelOverlayGradient = [
    Color(0x00000000),
    Color(0x99000000),
  ];
}
