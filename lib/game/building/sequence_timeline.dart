import 'dart:math' as math;

import 'stage_transition.dart';

/// Whether the sequence plays in full or with reduced motion.
enum SequenceStyle { full, reduced }

/// Stage of the dust cloud during a sequence.
enum DustPhase { none, rising, peak, fading }

/// What every piece of a construction sequence looks like at one instant.
class SequenceFrame {
  const SequenceFrame({
    required this.truckProgress,
    required this.truckBedTilt,
    required this.dustPhase,
    required this.dustSpread,
    required this.dustOpacity,
    required this.stageSwapped,
    required this.bounceY,
    required this.bounceX,
    required this.boomAngle,
    required this.confettiStarted,
    required this.done,
  });

  /// Null: no truck. 0 = at `spawnUV`, the map edge; 1 = parked.
  final double? truckProgress;

  /// Degrees, 0..18.
  final double truckBedTilt;

  final DustPhase dustPhase;

  /// 0..1 inside the current dust phase.
  final double dustSpread;

  /// 0..0.95.
  final double dustOpacity;

  /// True from the moment the building shows the new stage.
  final bool stageSwapped;

  /// Height scale from the base, 1..1.05.
  final double bounceY;

  /// Width scale from the base, 1..1.012.
  final double bounceX;

  /// Crane boom rotation in degrees, 0..12.
  final double boomAngle;

  final bool confettiStarted;
  final bool done;

  @override
  bool operator ==(Object other) =>
      other is SequenceFrame &&
      other.truckProgress == truckProgress &&
      other.truckBedTilt == truckBedTilt &&
      other.dustPhase == dustPhase &&
      other.dustSpread == dustSpread &&
      other.dustOpacity == dustOpacity &&
      other.stageSwapped == stageSwapped &&
      other.bounceY == bounceY &&
      other.bounceX == bounceX &&
      other.boomAngle == boomAngle &&
      other.confettiStarted == confettiStarted &&
      other.done == done;

  @override
  int get hashCode => Object.hash(
    truckProgress,
    truckBedTilt,
    dustPhase,
    dustSpread,
    dustOpacity,
    stageSwapped,
    bounceY,
    bounceX,
    boomAngle,
    confettiStarted,
    done,
  );

  @override
  String toString() =>
      'SequenceFrame(truck: $truckProgress, '
      'tilt: $truckBedTilt, dust: $dustPhase $dustSpread $dustOpacity, '
      'swapped: $stageSwapped, bounce: $bounceX x $bounceY, '
      'boom: $boomAngle, confetti: $confettiStarted, done: $done)';
}

// Advance timeline (design-system, "Secuencias de cambio de estado"), in
// seconds after the truck parks: it takes the travel time V to get there and
// the same V to back out from [_leaveAfter].
const _bedUpAfter = 0.4;
const _swapAfter = 0.6;
const _leaveAfter = 0.8;
const _bounceEndAfter = 1.4;
const _confettiFall = 1.5;
const _confettiEndAfter = _leaveAfter + _confettiFall;

/// The truck brakes over the last [_brakeTime] of its trip (or the whole trip
/// when it is shorter).
const _brakeTime = 0.3;

// Correction timeline: no truck, peak then fade.
const _correctionSwapAt = 0.3;
const _correctionEnd = 0.6;

// Reduced motion: a 0.3 s dust fade, swap at its peak.
const _reducedSwapAt = 0.15;
const _reducedEnd = 0.3;
const _reducedInaugurationEnd = _reducedSwapAt + _confettiFall;

const _maxBedTilt = 18.0;
const _risingOpacity = 0.95;
const _peakOpacity = 0.94;
const _fadingOpacity = 0.32;
const _maxBounceY = 0.05;
const _maxBounceX = 0.012;
const _maxBoomAngle = 12.0;

/// How long [kind] plays with [style].
Duration sequenceLength(
  StageTransition kind,
  SequenceStyle style, {
  required double travel,
}) {
  return Duration(milliseconds: (_endOf(kind, style, travel) * 1000).round());
}

/// Seconds until [kind] played with [style] is done; [travel] only counts
/// for the kinds with a truck.
double _endOf(StageTransition kind, SequenceStyle style, double travel) =>
    switch ((kind, style)) {
      (StageTransition.jump, _) => 0,
      (StageTransition.inauguration, SequenceStyle.reduced) =>
        _reducedInaugurationEnd,
      (_, SequenceStyle.reduced) => _reducedEnd,
      (StageTransition.start || StageTransition.advance, _) => math.max(
        2 * travel + _leaveAfter,
        travel + _bounceEndAfter,
      ),
      (StageTransition.inauguration, _) => math.max(
        2 * travel + _leaveAfter,
        travel + _confettiEndAfter,
      ),
      (StageTransition.correction, _) => _correctionEnd,
    };

/// The frame of [kind] played with [style], [t] seconds after it started.
/// [travel] is the route's travel time (V); the correction, the jump and the
/// reduced style have no truck and ignore it.
SequenceFrame sequenceFrame(
  StageTransition kind,
  SequenceStyle style,
  double t, {
  required double travel,
}) {
  if (kind == StageTransition.jump) {
    return _rest(confettiStarted: false, done: true);
  }
  if (style == SequenceStyle.reduced) return _reducedFrame(kind, t);
  if (kind == StageTransition.correction) return _correctionFrame(t);
  return _advanceFrame(kind, t, travel);
}

/// Advance, start and inauguration: the truck travels for [travel] seconds,
/// parks, raises its bed under the rising dust, the stage swaps at the peak,
/// and while the dust fades the building bounces, the boom swings and the
/// truck backs out the way it came.
SequenceFrame _advanceFrame(StageTransition kind, double t, double travel) {
  final parked = travel;
  final bedUp = travel + _bedUpAfter;
  final leave = travel + _leaveAfter;
  final bounceEnd = travel + _bounceEndAfter;
  final gone = 2 * travel + _leaveAfter;
  final confetti = kind == StageTransition.inauguration && t >= leave;
  final end = _endOf(kind, SequenceStyle.full, travel);
  if (t >= end) return _rest(confettiStarted: confetti, done: true);

  final double? truck = t < leave
      ? _trip(t, travel)
      : t < gone
      // Backing out is the trip played backwards: it starts slowly.
      ? _trip(travel - (t - leave), travel)
      : null;
  final tilt = t < parked
      ? 0.0
      : t < bedUp
      ? _maxBedTilt * _phase(t, parked, bedUp)
      : t < leave
      ? _maxBedTilt
      : t < bounceEnd
      ? _maxBedTilt * (1 - _phase(t, leave, bounceEnd))
      : 0.0;
  final (DustPhase dust, double spread, double opacity) = t < parked
      ? (DustPhase.none, 0.0, 0.0)
      : t < bedUp
      ? (DustPhase.rising, _phase(t, parked, bedUp), _risingOpacity)
      : t < leave
      ? (DustPhase.peak, _phase(t, bedUp, leave), _peakOpacity)
      : t < bounceEnd
      ? (
          DustPhase.fading,
          _phase(t, leave, bounceEnd),
          _fadingOpacity * (1 - _phase(t, leave, bounceEnd)),
        )
      : (DustPhase.none, 0.0, 0.0);
  // The building bounces and the boom swings while the dust fades.
  final hump = t >= leave && t < bounceEnd
      ? math.sin(math.pi * _phase(t, leave, bounceEnd))
      : 0.0;
  return SequenceFrame(
    truckProgress: truck,
    truckBedTilt: tilt,
    dustPhase: dust,
    dustSpread: spread,
    dustOpacity: opacity,
    stageSwapped: t >= travel + _swapAfter,
    bounceY: 1 + _maxBounceY * hump,
    bounceX: 1 + _maxBounceX * hump,
    boomAngle: _maxBoomAngle * hump,
    confettiStarted: confetti,
    done: false,
  );
}

/// How far along its trip of [travel] seconds the truck is after [t] seconds:
/// constant speed, then a constant deceleration to a stop over the last
/// `min(0.3 s, travel)`, so it is exactly 1 at [travel].
double _trip(double t, double travel) {
  if (t >= travel) return 1;
  if (t <= 0) return 0;
  final brake = math.min(_brakeTime, travel);
  // Cruise speed that covers the whole trip (1) in [travel] seconds.
  final speed = 1 / (travel - brake / 2);
  final cruise = travel - brake;
  if (t <= cruise) return speed * t;
  final s = t - cruise;
  return speed * (cruise + s - s * s / (2 * brake));
}

/// Correction: the dust grows to the peak, the stage swaps at 0.3 s, then the
/// dust fades while the building bounces.
SequenceFrame _correctionFrame(double t) {
  if (t >= _correctionEnd) return _rest(confettiStarted: false, done: true);
  if (t <= _correctionSwapAt) {
    final p = _phase(t, 0, _correctionSwapAt);
    return SequenceFrame(
      truckProgress: null,
      truckBedTilt: 0,
      dustPhase: DustPhase.peak,
      dustSpread: p,
      dustOpacity: _peakOpacity * _easeOutCubic(p),
      stageSwapped: t >= _correctionSwapAt,
      bounceY: 1,
      bounceX: 1,
      boomAngle: 0,
      confettiStarted: false,
      done: false,
    );
  }
  final p = _phase(t, _correctionSwapAt, _correctionEnd);
  final hump = math.sin(math.pi * p);
  return SequenceFrame(
    truckProgress: null,
    truckBedTilt: 0,
    dustPhase: DustPhase.fading,
    dustSpread: p,
    dustOpacity: _peakOpacity * (1 - p),
    stageSwapped: true,
    bounceY: 1 + _maxBounceY * hump,
    bounceX: 1 + _maxBounceX * hump,
    boomAngle: 0,
    confettiStarted: false,
    done: false,
  );
}

/// Reduced motion: no truck, bounce or boom swing; the dust fades in up to
/// 0.15 s (the stage swaps there) and out by 0.3 s.
SequenceFrame _reducedFrame(StageTransition kind, double t) {
  final confetti = kind == StageTransition.inauguration && t >= _reducedSwapAt;
  if (t >= _reducedEnd) {
    return _rest(
      confettiStarted: confetti,
      done: t >= _endOf(kind, SequenceStyle.reduced, 0),
    );
  }
  final rising = t <= _reducedSwapAt;
  final p = rising
      ? _phase(t, 0, _reducedSwapAt)
      : _phase(t, _reducedSwapAt, _reducedEnd);
  return SequenceFrame(
    truckProgress: null,
    truckBedTilt: 0,
    dustPhase: rising ? DustPhase.peak : DustPhase.fading,
    dustSpread: p,
    dustOpacity: _peakOpacity * (rising ? p : 1 - p),
    stageSwapped: t >= _reducedSwapAt,
    bounceY: 1,
    bounceX: 1,
    boomAngle: 0,
    confettiStarted: confetti,
    done: false,
  );
}

SequenceFrame _rest({required bool confettiStarted, required bool done}) =>
    SequenceFrame(
      truckProgress: null,
      truckBedTilt: 0,
      dustPhase: DustPhase.none,
      dustSpread: 0,
      dustOpacity: 0,
      stageSwapped: true,
      bounceY: 1,
      bounceX: 1,
      boomAngle: 0,
      confettiStarted: confettiStarted,
      done: done,
    );

/// Progress of [t] inside [from, to), clamped to 0..1.
double _phase(double t, double from, double to) =>
    ((t - from) / (to - from)).clamp(0.0, 1.0);

double _easeOutCubic(double x) => 1 - math.pow(1 - x, 3).toDouble();
