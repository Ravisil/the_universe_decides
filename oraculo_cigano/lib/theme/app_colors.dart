import 'package:flutter/material.dart';

/// Palette for the reading table: deep indigo night, candle gold, dried rose.
abstract final class AppColors {
  static const seed = Color(0xFF7B4BC9);

  static const scaffoldBackground = Color(0xFF0E0A18);
  static const surface = Color(0xFF17102A);
  static const surfaceRaised = Color(0xFF1F1736);

  /// Candle gold — used for the numbers the app asks to be checked.
  static const gold = Color(0xFFE8B84B);

  /// Dried rose — the negative polarity marker.
  static const rose = Color(0xFFC9607B);

  /// Sage — the positive polarity marker.
  static const sage = Color(0xFF6FBF9B);

  static const textPrimary = Color(0xFFF2ECFF);
  static const textMuted = Color(0xFFA79BC4);

  static const warning = Color(0xFF8A5A1E);
}
