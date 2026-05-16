import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Colors - Deep Indigo/Violet
  static const primary = Color(0xFF5B5FE6);
  static const primaryDark = Color(0xFF4345CC);
  static const primaryLight = Color(0xFFEDEEFF);
  static const primaryGradientStart = Color(0xFF5B5FE6);
  static const primaryGradientCenter = Color(0xFF7C5FE6);
  static const primaryGradientEnd = Color(0xFF9F6FE8);
  static const primarySurface = Color(0xFFF0EFFE);

  // Accent Colors - Vibrant Teal
  static const accent = Color(0xFF0DCFAD);
  static const accentDark = Color(0xFF0AB394);
  static const accentLight = Color(0xFFD4FBF2);

  // Text Colors
  static const textPrimary = Color(0xFF1A1D2E);
  static const textSecondary = Color(0xFF6E7191);
  static const textTertiary = Color(0xFFA0A3BD);
  static const textOnPrimary = Color(0xFFFFFFFF);

  // Background Colors
  static const background = Color(0xFFF7F7FC);
  static const backgroundSecondary = Color(0xFFEFEFFA);
  static const cardBackground = Color(0xFFFFFFFF);
  static const divider = Color(0xFFE8E8F0);

  // Status Colors
  static const success = Color(0xFF12C48C);
  static const successLight = Color(0xFFE3FAF0);
  static const warning = Color(0xFFF5A623);
  static const warningLight = Color(0xFFFFF5E0);
  static const error = Color(0xFFF25C5C);
  static const errorLight = Color(0xFFFEECEC);
  static const info = Color(0xFF4E8AFF);

  // Medicine Status
  static const statusTaken = Color(0xFF12C48C);
  static const statusPending = Color(0xFFF5A623);
  static const statusMissed = Color(0xFFF25C5C);

  // Auth Gradient
  static const authGradientStart = Color(0xFF4A3AE8);
  static const authGradientCenter = Color(0xFF6B4FEE);
  static const authGradientEnd = Color(0xFF8E62F4);

  // Bottom Nav
  static const bottomNavBg = Color(0xFFFFFFFF);
  static const bottomNavActive = Color(0xFF5B5FE6);
  static const bottomNavInactive = Color(0xFFA0A3BD);

  // Card
  static const cardStroke = Color(0x0A5B5FE6);

  // Gradients
  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryGradientStart, primaryGradientCenter, primaryGradientEnd],
  );

  static const authGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [authGradientStart, authGradientCenter, authGradientEnd],
  );
}
