import 'package:motor/motor.dart';

extension UpdateMotion<T extends Object> on MotionController<T> {
  /// Sets [motion] only when it changes. The setter restarts a running
  /// animation even for an equal motion, so a rebuild would start a curve's
  /// full time again.
  void updateMotion(Motion value) {
    final current = motion;
    // Spring equality leaves out snapToEnd.
    final sameSnap =
        current is! SpringMotion ||
        value is! SpringMotion ||
        current.snapToEnd == value.snapToEnd;
    if (current == value && sameSnap) return;
    motion = value;
  }
}
