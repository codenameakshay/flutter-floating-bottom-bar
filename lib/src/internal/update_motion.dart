import 'package:motor/motor.dart';

extension UpdateMotion<T extends Object> on MotionController<T> {
  /// Sets [motion], except while an animation with an equal one runs. The
  /// setter restarts a running animation even for an equal motion, so a
  /// rebuild would start a curve's full time again.
  void updateMotion(Motion value) {
    // At rest nothing restarts, so take every value: an app's own motion can
    // equal a different one, and comparing a zero duration spring asserts.
    if (isAnimating) {
      final current = motion;
      // Spring equality leaves out snapToEnd.
      final sameSnap =
          current is! SpringMotion ||
          value is! SpringMotion ||
          current.snapToEnd == value.snapToEnd;
      if (current == value && sameSnap) return;
    }
    motion = value;
  }
}
