import 'package:flutter/material.dart';

/// Centralized motion durations, curves, and reduced-motion helper.
abstract final class KnowMotionTokens {
  // Standardized Durations
  static const Duration instant = Duration(milliseconds: 100); // 80-120ms
  static const Duration button = Duration(milliseconds: 150); // 120-180ms
  static const Duration hover = Duration(milliseconds: 175); // 150-200ms
  static const Duration dropdown = Duration(milliseconds: 220); // 180-250ms
  static const Duration card = Duration(milliseconds: 250); // 200-300ms
  static const Duration modal = Duration(milliseconds: 280); // 250-350ms
  static const Duration page = Duration(milliseconds: 320); // 250-400ms
  static const Duration celebration = Duration(milliseconds: 650); // 500-900ms

  // Natural Curves
  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve easeInOut = Curves.easeInOutCubic;
  static const Curve spring = Curves.easeOutBack;

  /// True when OS or app-level Reduced Motion is active.
  static bool isReduced(BuildContext context) =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  /// Returns [Duration.zero] when Reduced Motion is active.
  static Duration duration(BuildContext context, Duration normal) =>
      isReduced(context) ? Duration.zero : normal;
}
