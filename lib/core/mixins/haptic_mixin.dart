import 'package:flutter/services.dart';

/// Mixin providing haptic feedback utilities for widgets
///
/// Usage:
/// ```dart
/// class MyWidget extends StatelessWidget with HapticMixin {
///   @override
///   Widget build(BuildContext context) {
///     return GestureDetector(
///       onTap: () {
///         hapticLight();
///         // ... handle tap
///       },
///     );
///   }
/// }
/// ```
mixin HapticMixin {
  /// Light haptic feedback - for button taps, toggles
  void hapticLight() => HapticFeedback.lightImpact();

  /// Medium haptic feedback - for important actions like favorites
  void hapticMedium() => HapticFeedback.mediumImpact();

  /// Heavy haptic feedback - for errors, warnings
  void hapticHeavy() => HapticFeedback.heavyImpact();

  /// Selection click - for scrolling through items
  void hapticSelection() => HapticFeedback.selectionClick();

  /// Vibrate - for strong feedback
  void hapticVibrate() => HapticFeedback.vibrate();
}

/// Static utility class for haptic feedback
class HapticUtils {
  HapticUtils._();

  /// Light haptic feedback - for button taps, toggles
  static void light() => HapticFeedback.lightImpact();

  /// Medium haptic feedback - for important actions like favorites
  static void medium() => HapticFeedback.mediumImpact();

  /// Heavy haptic feedback - for errors, warnings
  static void heavy() => HapticFeedback.heavyImpact();

  /// Selection click - for scrolling through items
  static void selection() => HapticFeedback.selectionClick();

  /// Vibrate - for strong feedback
  static void vibrate() => HapticFeedback.vibrate();
}
