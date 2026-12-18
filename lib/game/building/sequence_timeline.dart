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

  /// Null: no truck. 0 = off-plot to the right, 1 = parked.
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
  String toString() => 'SequenceFrame(truck: $truckProgress, '
      'tilt: $truckBedTilt, dust: $dustPhase $dustSpread $dustOpacity, '
      'swapped: $stageSwapped, bounce: $bounceX x $bounceY, '
      'boom: $boomAngle, confetti: $confettiStarted, done: $done)';
}

// Advance timeline (design-system, "Secuencias de cambio de estado").
const _arrivedAt = 0.5;
const _parkedAt = 0.9;
const _swapAt = 1.1;
const _leaveAt = 1.3;
const _advanceEnd = 1.9;
const _confettiFall = 1.5;
const _inaugurationEnd = _leaveAt + _confettiFall;

// Correction timeline: no truck, peak then fade.
const _correctionSwapAt = 0.3;
const _correctionEnd = 0.6;

const _maxBedTilt = 18.0;
const _risingOpacity = 0.95;
const _peakOpacity = 0.94;
const _fadingOpacity = 0.32;
const _maxBounceY = 0.05;
const _maxBounceX = 0.012;
const _maxBoomAngle = 12.0;

/// How long [kind] plays with [style].
Duration sequenceLength(StageTransition kind, SequenceStyle style) {
  _checkImplemented(kind, style);
  return Duration(milliseconds: (_endOf(kind) * 1000).round());
}

/// Seconds until [kind] is done with the full style.
double _endOf(StageTransition kind) => switch (kind) {
      StageTransition.start || StageTransition.advance => _advanceEnd,
      StageTransition.inauguration => _inaugurationEnd,
      StageTransition.correction => _correctionEnd,
      StageTransition.jump => 0,
    };

/// The frame of [kind] played with [style], [t] seconds after it started.
SequenceFrame sequenceFrame(
  StageTransition kind,
  SequenceStyle style,
  double t,
) {
  _checkImplemented(kind, style);
  if (kind == StageTransition.jump) {
    return _rest(confettiStarted: false, done: true);
  }
  if (kind == StageTransition.correction) return _correctionFrame(t);

  final confetti = kind == StageTransition.inauguration && t >= _leaveAt;
  if (t >= _advanceEnd) {
    return _rest(confettiStarted: confetti, done: t >= _endOf(kind));
  }

  final swapped = t >= _swapAt;
  if (t < _leaveAt) {
    // Arriving (eases out until it parks at 0.9 s), then parked.
    final truck = t < _parkedAt ? _easeOutCubic(t / _parkedAt) : 1.0;
    final tilt = t < _arrivedAt
        ? 0.0
        : t < _parkedAt
            ? _maxBedTilt * _phase(t, _arrivedAt, _parkedAt)
            : _maxBedTilt;
    final (DustPhase dust, double spread, double opacity) = t < _arrivedAt
        ? (DustPhase.none, 0.0, 0.0)
        : t < _parkedAt
            ? (
                DustPhase.rising,
                _phase(t, _arrivedAt, _parkedAt),
                _risingOpacity,
              )
            : (DustPhase.peak, _phase(t, _parkedAt, _leaveAt), _peakOpacity);
    return SequenceFrame(
      truckProgress: truck,
      truckBedTilt: tilt,
      dustPhase: dust,
      dustSpread: spread,
      dustOpacity: opacity,
      stageSwapped: swapped,
      bounceY: 1,
      bounceX: 1,
      boomAngle: 0,
      confettiStarted: confetti,
      done: false,
    );
  }

  // Leaving: dust fades, the building bounces and the boom swings.
  final p = _phase(t, _leaveAt, _advanceEnd);
  final hump = math.sin(math.pi * p);
  return SequenceFrame(
    truckProgress: 1 - p * p,
    truckBedTilt: _maxBedTilt * (1 - p),
    dustPhase: DustPhase.fading,
    dustSpread: p,
    dustOpacity: _fadingOpacity * (1 - p),
    stageSwapped: swapped,
    bounceY: 1 + _maxBounceY * hump,
    bounceX: 1 + _maxBounceX * hump,
    boomAngle: _maxBoomAngle * hump,
    confettiStarted: confetti,
    done: false,
  );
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

void _checkImplemented(StageTransition kind, SequenceStyle style) {
  if (style == SequenceStyle.reduced) {
    throw UnimplementedError('$kind with $style');
  }
}
