import 'package:flutter/material.dart';

/// Light theme palette (Dribbble light fitness style): soft grey
/// background, white cards, near-black text, green as the brand
/// accent. One place for every colour, so the theme is easy to tune.
abstract final class AppColors {
  static const background = Color(0xFFF6F7F9);
  static const surface = Colors.white;
  static const border = Color(0xFFE8EAED);
  static const text = Color(0xFF111827);
  static const textSecondary = Color(0xFF6B7280);
  static const primary = Color(0xFF22C55E);
  static const primaryDark = Color(0xFF16A34A);
  static const ringTrack = Color(0xFFE5E7EB);
  static const blue = Color(0xFF3B82F6);
  static const orange = Color(0xFFF97316);
  static const purple = Color(0xFF8B5CF6);
  static const pink = Color(0xFFEC4899);

  /// Soft shadow for white cards on the light background.
  static const cardShadow = BoxShadow(
    color: Color(0x0D000000),
    blurRadius: 16,
    offset: Offset(0, 6),
  );
}
