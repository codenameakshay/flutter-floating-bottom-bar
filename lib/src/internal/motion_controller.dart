import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart' show internal;

import '../motion.dart';

/// An [AnimationController] that moves to a target on a [Motion].
///
/// It has no bounds, so a spring can overshoot. At rest, a [value] of 0 or
/// less is [AnimationStatus.dismissed] and 1 or more is
/// [AnimationStatus.completed].
@internal
class MotionController extends AnimationController {
  MotionController({required this._motion, required super.vsync, super.value})
    : _target = value,
      super.unbounded() {
    // Reports the first status before anyone listens. Otherwise a bar that
    // starts shown and jumps to hidden tells its listeners nothing.
    if (value > 0) super.value = value;
  }

  Motion _motion;
  double _target;

  Motion get motion => _motion;

  /// A change mid-flight carries on to the same target at the same speed. An
  /// equal motion does not restart it.
  set motion(Motion value) {
    // At rest nothing restarts, so take every value: an app's own motion can
    // equal a different one, and comparing a zero duration spring asserts.
    if (isAnimating && value == _motion) return;
    _motion = value;
    if (isAnimating) moveTo(_target);
  }

  /// Moves to [target] from [from], or from where it is, starting at
  /// [velocity] in units per second, or at its current speed.
  TickerFuture moveTo(double target, {double? from, double? velocity}) {
    _target = target;
    final simulation = _motion.createSimulation(
      start: from ?? value,
      end: target,
      velocity: velocity ?? this.velocity,
    );
    return target <= 0 ? animateBackWith(simulation) : animateWith(simulation);
  }

  @override
  AnimationStatus get status {
    if (!isAnimating) {
      if (value <= 0) return AnimationStatus.dismissed;
      if (value >= 1) return AnimationStatus.completed;
    }
    return super.status;
  }
}
