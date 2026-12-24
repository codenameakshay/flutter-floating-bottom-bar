// The motion types are adapted from motor 1.1.0
// (https://pub.dev/packages/motor), under this licence:
//
// MIT License
//
// Copyright (c) 2024 Tim Lehmann for whynotmake.it
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';

/// How a value moves to its target: on a spring, or on a curve over a fixed
/// time.
///
/// Extend this class to write your own, by returning a [Simulation] from
/// [createSimulation]. Make it const or override `==`, because a bar that gets
/// a different motion mid-flight starts over from where it is.
@immutable
abstract class Motion {
  /// Const constructor for subclasses.
  const Motion({this.tolerance = Tolerance.defaultTolerance});

  /// A fixed [Duration] on a [Curve], linear by default. See [CurvedMotion].
  const factory Motion.curved(Duration duration, [Curve curve]) = CurvedMotion;

  /// A fixed [Duration] at a constant speed. See [LinearMotion].
  const factory Motion.linear(Duration duration) = LinearMotion;

  /// Holds the current value for [duration], zero by default, and never moves
  /// to the target.
  const factory Motion.none([Duration duration]) = _NoMotion;

  /// A spring with the given physics. See [SpringMotion].
  const factory Motion.customSpring(SpringDescription spring) = SpringMotion;

  /// A spring with a duration and a bounce. See [CupertinoMotion.new].
  const factory Motion.cupertino({
    Duration duration,
    double bounce,
    bool snapToEnd,
  }) = CupertinoMotion;

  /// A spring that overshoots. See [CupertinoMotion.bouncy].
  const factory Motion.bouncySpring({
    Duration duration,
    double extraBounce,
    bool snapToEnd,
  }) = CupertinoMotion.bouncy;

  /// A spring with a small bounce. See [CupertinoMotion.snappy].
  const factory Motion.snappySpring({
    Duration duration,
    double extraBounce,
    bool snapToEnd,
  }) = CupertinoMotion.snappy;

  /// A spring with no bounce. See [CupertinoMotion.smooth].
  const factory Motion.smoothSpring({
    Duration duration,
    double extraBounce,
    bool snapToEnd,
  }) = CupertinoMotion.smooth;

  /// A fast spring for following a finger. See [CupertinoMotion.interactive].
  const factory Motion.interactiveSpring({
    Duration duration,
    double extraBounce,
    bool snapToEnd,
  }) = CupertinoMotion.interactive;

  /// How close to the target, and how slow, counts as settled. Defaults to
  /// [Tolerance.defaultTolerance].
  final Tolerance tolerance;

  /// The simulation that moves from [start] to [end], starting at [velocity]
  /// in units per second.
  Simulation createSimulation({
    double start = 0,
    double end = 1,
    double velocity = 0,
  });
}

/// A motion that follows a [Curve] over a fixed [Duration], as
/// [AnimationController.animateTo] does. It ignores the starting velocity.
class CurvedMotion extends Motion {
  /// Creates a motion with a fixed duration and curve.
  const CurvedMotion(this.duration, [this.curve = Curves.linear]);

  /// The total time of the motion.
  final Duration duration;

  /// The curve of the motion. Defaults to [Curves.linear].
  final Curve curve;

  /// Returns a copy with the given fields replaced.
  CurvedMotion copyWith({Duration? duration, Curve? curve}) =>
      CurvedMotion(duration ?? this.duration, curve ?? this.curve);

  /// Returns a copy on [curve].
  CurvedMotion withCurve(Curve curve) => copyWith(curve: curve);

  @override
  Simulation createSimulation({
    double start = 0,
    double end = 1,
    double velocity = 0,
  }) => _CurveSimulation(this, start, end);

  @override
  bool operator ==(Object other) =>
      other is CurvedMotion &&
      other.duration == duration &&
      other.curve == curve;

  @override
  int get hashCode => Object.hash(duration, curve);

  @override
  String toString() => 'CurvedMotion($duration, curve: $curve)';
}

/// A [CurvedMotion] at a constant speed.
class LinearMotion extends CurvedMotion {
  /// Creates a linear motion with a fixed duration.
  const LinearMotion(super.duration);

  @override
  String toString() => 'LinearMotion($duration)';
}

class _NoMotion extends Motion {
  const _NoMotion([this.duration = Duration.zero]);

  final Duration duration;

  @override
  Simulation createSimulation({
    double start = 0,
    double end = 1,
    double velocity = 0,
  }) => _CurveSimulation(CurvedMotion(duration), start, start);

  @override
  bool operator ==(Object other) =>
      other is _NoMotion && other.duration == duration;

  @override
  int get hashCode => Object.hash(_NoMotion, duration);

  @override
  String toString() => 'Motion.none($duration)';
}

class _CurveSimulation extends Simulation {
  _CurveSimulation(CurvedMotion motion, this._start, this._end)
    : _seconds =
          motion.duration.inMicroseconds / Duration.microsecondsPerSecond,
      _curve = motion.curve,
      super(tolerance: motion.tolerance);

  final double _seconds;
  final Curve _curve;
  final double _start;
  final double _end;

  @override
  double x(double time) {
    if (_seconds <= 0 || time >= _seconds) return _end;
    return _start +
        (_end - _start) * _curve.transform(clampDouble(time / _seconds, 0, 1));
  }

  @override
  double dx(double time) {
    final delta = tolerance.time;
    return (x(time + delta) - x(time - delta)) / (2 * delta);
  }

  @override
  bool isDone(double time) => time > _seconds;
}

/// A motion on a spring. It runs until the spring settles, not for a fixed
/// time, and carries the starting velocity on.
abstract class SpringMotion extends Motion {
  /// A spring with the physics of [description].
  const factory SpringMotion(SpringDescription description, {bool snapToEnd}) =
      _DescriptionSpringMotion;

  const SpringMotion._({this.snapToEnd = false});

  /// The mass, stiffness and damping of the spring.
  SpringDescription get description;

  /// Whether the spring lands exactly on its target when it settles, instead
  /// of within [tolerance] of it. Defaults to false.
  final bool snapToEnd;

  /// Returns a copy. Subclasses take the fields to replace.
  SpringMotion copyWith();

  @override
  Simulation createSimulation({
    double start = 0,
    double end = 1,
    double velocity = 0,
  }) => SpringSimulation(
    description,
    start,
    end,
    velocity,
    tolerance: tolerance,
    snapToEnd: snapToEnd,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpringMotion &&
          other.description.damping == description.damping &&
          other.description.mass == description.mass &&
          other.description.stiffness == description.stiffness &&
          other.snapToEnd == snapToEnd;

  @override
  int get hashCode => Object.hash(
    description.damping,
    description.mass,
    description.stiffness,
    snapToEnd,
  );

  @override
  String toString() => 'SpringMotion($description, snapToEnd: $snapToEnd)';
}

class _DescriptionSpringMotion extends SpringMotion {
  const _DescriptionSpringMotion(this.description, {super.snapToEnd})
    : super._();

  @override
  final SpringDescription description;

  @override
  SpringMotion copyWith({SpringDescription? description, bool? snapToEnd}) =>
      _DescriptionSpringMotion(
        description ?? this.description,
        snapToEnd: snapToEnd ?? this.snapToEnd,
      );
}

/// A collection of spring motions that are commonly used in Cupertino apps.
class CupertinoMotion extends SpringMotion {
  /// Creates a new [CupertinoMotion] with the specified duration and bounce.
  ///
  /// The duration is the duration of the spring motion, and the bounce is the
  /// amount of bounce in the spring motion.
  ///
  /// By default, this creates a smooth spring with no bounce, matching the
  /// [standard iOS spring motion behavior](https://developer.apple.com/documentation/swiftui/animation/default).
  const CupertinoMotion({
    this.duration = const Duration(milliseconds: 550),
    this.bounce = 0,
    super.snapToEnd,
  }) : super._();

  /// A spring animation with a predefined duration and higher amount of bounce.
  ///
  /// See also:
  /// * https://developer.apple.com/documentation/swiftui/animation/bouncy
  const CupertinoMotion.bouncy({
    Duration duration = const Duration(milliseconds: 500),
    double extraBounce = 0.0,
    bool snapToEnd = false,
  }) : this(
         duration: duration,
         bounce: 0.3 + extraBounce,
         snapToEnd: snapToEnd,
       );

  /// A spring animation with a predefined duration and small amount of bounce
  /// that feels more snappy.
  ///
  /// See also:
  /// * https://developer.apple.com/documentation/swiftui/animation/snappy
  const CupertinoMotion.snappy({
    Duration duration = const Duration(milliseconds: 500),
    double extraBounce = 0.0,
    bool snapToEnd = false,
  }) : this(
         duration: duration,
         bounce: 0.15 + extraBounce,
         snapToEnd: snapToEnd,
       );

  /// A smooth spring animation with a predefined duration and no bounce.
  ///
  /// See also:
  /// * https://developer.apple.com/documentation/swiftui/animation/smooth
  const CupertinoMotion.smooth({
    Duration duration = const Duration(milliseconds: 500),
    double extraBounce = 0.0,
    bool snapToEnd = false,
  }) : this(duration: duration, bounce: extraBounce, snapToEnd: snapToEnd);

  /// A spring animation with a lower response value,
  /// intended for driving interactive animations.
  ///
  /// See also:
  /// * https://developer.apple.com/documentation/swiftui/animation/interactivespring(response:dampingfraction:blendduration:)
  const CupertinoMotion.interactive({
    Duration duration = const Duration(milliseconds: 150),
    double extraBounce = 0.0,
    bool snapToEnd = false,
  }) : this(
         duration: duration,
         bounce: 0.14 + extraBounce,
         snapToEnd: snapToEnd,
       );

  /// The estimated duration of the spring motion.
  final Duration duration;

  /// The bounce of the spring motion.
  final double bounce;

  @override
  SpringDescription get description => SpringDescription.withDurationAndBounce(
    duration: duration,
    bounce: bounce,
  );

  /// Creates a new [CupertinoMotion] with the same properties as this one, but
  /// with the specified [bounce] and [duration].
  @override
  CupertinoMotion copyWith({
    Duration? duration,
    double? bounce,
    bool? snapToEnd,
  }) {
    return CupertinoMotion(
      duration: duration ?? this.duration,
      bounce: bounce ?? this.bounce,
      snapToEnd: snapToEnd ?? this.snapToEnd,
    );
  }
}

/// Material Design 3 spring motion tokens for expressive design system.
///
/// This class provides predefined spring motion tokens that follow the
/// Material Design 3 motion guidelines for creating expressive and natural
/// animations. The tokens are organized into two categories:
/// - **Spatial**: For animating position, size, and layout changes
/// - **Effects**: For animating visual properties like opacity and color
///
/// Each category has three speed variants: fast, default, and slow.
///
/// See also:
/// * [Material Design 3 Motion Guidelines](https://m3.material.io/styles/motion/overview/how-it-works#spring-tokens)
/// * [SpringMotion] for the base spring motion implementation
class MaterialSpringMotion extends SpringMotion {
  /// Creates a new [MaterialSpringMotion] with the specified damping and
  /// stiffness.
  const MaterialSpringMotion._({
    required this.damping,
    required this.stiffness,
    super.snapToEnd,
  }) : super._();

  /// Standard spatial motion token - fast variant.
  ///
  /// Used for quick spatial animations like position changes, resizing,
  /// and layout transitions. This is the fastest of the standard spatial
  /// motion tokens.
  ///
  /// **Damping**: 0.9, **Stiffness**: 1400, **Mass**: 1
  const MaterialSpringMotion.standardSpatialFast({bool snapToEnd = false})
    : this._(damping: 0.9, stiffness: 1400, snapToEnd: snapToEnd);

  /// Standard spatial motion token - default variant.
  ///
  /// The recommended spatial motion for most position changes, resizing,
  /// and layout transitions. Provides a balanced animation speed.
  ///
  /// **Damping**: 0.9, **Stiffness**: 700, **Mass**: 1
  const MaterialSpringMotion.standardSpatialDefault({bool snapToEnd = false})
    : this._(damping: 0.9, stiffness: 700, snapToEnd: snapToEnd);

  /// Standard spatial motion token - slow variant.
  ///
  /// Used for deliberate spatial animations where a slower, more gentle
  /// motion is desired for position changes, resizing, and layout transitions.
  ///
  /// **Damping**: 0.9, **Stiffness**: 300, **Mass**: 1
  const MaterialSpringMotion.standardSpatialSlow({bool snapToEnd = false})
    : this._(damping: 0.9, stiffness: 300, snapToEnd: snapToEnd);

  /// Standard effects motion token - fast variant.
  ///
  /// Used for quick visual property animations like opacity, color,
  /// and other non-spatial effects. This is the fastest of the standard
  /// effects motion tokens.
  ///
  /// **Damping**: 1, **Stiffness**: 3800, **Mass**: 1
  const MaterialSpringMotion.standardEffectsFast({bool snapToEnd = false})
    : this._(damping: 1, stiffness: 3800, snapToEnd: snapToEnd);

  /// Standard effects motion token - default variant.
  ///
  /// The recommended effects motion for most visual property animations
  /// like opacity, color, and other non-spatial effects. Provides a
  /// balanced animation speed.
  ///
  /// **Damping**: 1, **Stiffness**: 1600, **Mass**: 1
  const MaterialSpringMotion.standardEffectsDefault({bool snapToEnd = false})
    : this._(damping: 1, stiffness: 1600, snapToEnd: snapToEnd);

  /// Standard effects motion token - slow variant.
  ///
  /// Used for deliberate visual property animations where a slower,
  /// more gentle motion is desired for opacity, color, and other
  /// non-spatial effects.
  ///
  /// **Damping**: 1, **Stiffness**: 800, **Mass**: 1
  const MaterialSpringMotion.standardEffectsSlow({bool snapToEnd = false})
    : this._(damping: 1, stiffness: 800, snapToEnd: snapToEnd);

  /// Expressive spatial motion token - fast variant.
  ///
  /// Used for more dynamic and bouncy spatial animations with increased
  /// expressiveness. Features lower damping for more spring-like behavior
  /// in position changes, resizing, and layout transitions.
  ///
  /// **Damping**: 0.6, **Stiffness**: 800, **Mass**: 1
  const MaterialSpringMotion.expressiveSpatialFast({bool snapToEnd = false})
    : this._(damping: 0.6, stiffness: 800, snapToEnd: snapToEnd);

  /// Expressive spatial motion token - default variant.
  ///
  /// The recommended expressive spatial motion for creating more dynamic
  /// and bouncy animations with moderate expressiveness. Features lower
  /// damping for spring-like behavior in spatial transitions.
  ///
  /// **Damping**: 0.8, **Stiffness**: 380, **Mass**: 1
  const MaterialSpringMotion.expressiveSpatialDefault({bool snapToEnd = false})
    : this._(damping: 0.8, stiffness: 380, snapToEnd: snapToEnd);

  /// Expressive spatial motion token - slow variant.
  ///
  /// Used for slower, more deliberate expressive spatial animations
  /// with gentle spring-like behavior. Features lower damping for
  /// increased bounce in position changes and layout transitions.
  ///
  /// **Damping**: 0.8, **Stiffness**: 200, **Mass**: 1
  const MaterialSpringMotion.expressiveSpatialSlow({bool snapToEnd = false})
    : this._(damping: 0.8, stiffness: 200, snapToEnd: snapToEnd);

  /// Expressive effects motion token - fast variant.
  ///
  /// Used for quick expressive visual property animations. While maintaining
  /// the same spring characteristics as standard effects, this token is part
  /// of the expressive motion system for consistent design language.
  ///
  /// **Damping**: 1, **Stiffness**: 3800, **Mass**: 1
  const MaterialSpringMotion.expressiveEffectsFast({bool snapToEnd = false})
    : this._(damping: 1, stiffness: 3800, snapToEnd: snapToEnd);

  /// Expressive effects motion token - default variant.
  ///
  /// The recommended expressive effects motion for visual property animations
  /// like opacity and color. Part of the expressive motion system while
  /// maintaining optimal characteristics for non-spatial effects.
  ///
  /// **Damping**: 1, **Stiffness**: 1600, **Mass**: 1
  const MaterialSpringMotion.expressiveEffectsDefault({bool snapToEnd = false})
    : this._(damping: 1, stiffness: 1600, snapToEnd: snapToEnd);

  /// Expressive effects motion token - slow variant.
  ///
  /// Used for slower, more deliberate expressive visual property animations.
  /// Part of the expressive motion system while maintaining characteristics
  /// optimized for opacity, color, and other non-spatial effects.
  ///
  /// **Damping**: 1, **Stiffness**: 800, **Mass**: 1
  const MaterialSpringMotion.expressiveEffectsSlow({bool snapToEnd = false})
    : this._(damping: 1, stiffness: 800, snapToEnd: snapToEnd);

  /// The damping factor of the spring motion.
  ///
  /// Works exactly like the [SpringDescription.damping] property.
  final double damping;

  /// The stiffness factor of the spring motion.
  ///
  /// Works exactly like the [SpringDescription.stiffness] property.
  final double stiffness;

  @override
  SpringDescription get description => SpringDescription.withDampingRatio(
    ratio: damping,
    stiffness: stiffness,
    mass: 1,
  );

  @override
  MaterialSpringMotion copyWith({
    double? damping,
    double? stiffness,
    bool? snapToEnd,
  }) {
    return MaterialSpringMotion._(
      damping: damping ?? this.damping,
      stiffness: stiffness ?? this.stiffness,
      snapToEnd: snapToEnd ?? this.snapToEnd,
    );
  }
}
