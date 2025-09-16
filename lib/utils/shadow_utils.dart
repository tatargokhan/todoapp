import 'package:flutter/material.dart';

class ShadowUtils {
  /// Creates a safe shadow with guaranteed non-negative blur radius
  static Shadow createSafeShadow({
    Color color = const Color(0x33000000),
    Offset offset = Offset.zero,
    double blurRadius = 0.0,
  }) {
    // Ensure blur radius is never negative
    final safeBlurRadius = blurRadius.clamp(0.0, double.infinity);
    
    return Shadow(
      color: color,
      offset: offset,
      blurRadius: safeBlurRadius,
    );
  }

  /// Creates a safe box shadow with guaranteed non-negative blur radius
  static BoxShadow createSafeBoxShadow({
    Color color = const Color(0x33000000),
    Offset offset = Offset.zero,
    double blurRadius = 0.0,
    double spreadRadius = 0.0,
  }) {
    // Ensure blur radius is never negative
    final safeBlurRadius = blurRadius.clamp(0.0, double.infinity);
    
    return BoxShadow(
      color: color,
      offset: offset,
      blurRadius: safeBlurRadius,
      spreadRadius: spreadRadius,
    );
  }

  /// Validates and fixes a list of shadows to ensure no negative blur radius
  static List<Shadow> validateShadows(List<Shadow>? shadows) {
    if (shadows == null || shadows.isEmpty) {
      return [];
    }
    
    return shadows.map((shadow) {
      if (shadow.blurRadius < 0) {
        return Shadow(
          color: shadow.color,
          offset: shadow.offset,
          blurRadius: 0.0, // Fix negative blur radius
        );
      }
      return shadow;
    }).toList();
  }

  /// Validates and fixes a list of box shadows to ensure no negative blur radius
  static List<BoxShadow> validateBoxShadows(List<BoxShadow>? shadows) {
    if (shadows == null || shadows.isEmpty) {
      return [];
    }
    
    return shadows.map((shadow) {
      if (shadow.blurRadius < 0) {
        return BoxShadow(
          color: shadow.color,
          offset: shadow.offset,
          blurRadius: 0.0, // Fix negative blur radius
          spreadRadius: shadow.spreadRadius,
        );
      }
      return shadow;
    }).toList();
  }
}