import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1565C0);
  static const Color primaryDark = Color(0xFF003c8f);
  static const Color accent = Color(0xFF00897B);
  static const Color background = Color(0xFFF5F7FA);
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF9A825);
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color statusPending = Color(0xFFF9A825);
  static const Color statusActive = Color(0xFF1565C0);
  static const Color statusCompleted = Color(0xFF2E7D32);
  static const Color statusCancelled = Color(0xFFD32F2F);
}

const primaryGradient = LinearGradient(
  colors: [AppColors.primary, AppColors.primaryDark],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
