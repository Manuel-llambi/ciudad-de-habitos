import 'dart:math' as math;

import 'package:ciudad_de_habitos/game/building/sequence_timeline.dart';
import 'package:ciudad_de_habitos/game/building/stage_transition.dart';
import 'package:flutter_test/flutter_test.dart';

const full = SequenceStyle.full;

/// The three kinds that share the advance timeline.
const advanceLike = [
  StageTransition.advance,
  StageTransition.start,
  StageTransition.inauguration,
];

/// Travel times (V): a plot next to its edge, `Plot(12, 3)`, one second and
/// the middle of the map, `Plot(7, 7)`.
const travels = [0.05 / 3, 2.05 / 3, 1.0, 7.05 / 3];

/// The travel used by the kinds that have no truck.
const anyTravel = 1.0;

SequenceFrame frameAt(
  StageTransition kind,
  double t, {
  double travel = anyTravel,
}) => sequenceFrame(kind, full, t, travel: travel);

/// When [kind] played in full with travel [v] is done.
double endOf(StageTransition kind, double v) =>
    kind == StageTransition.inauguration
    ? math.max(2 * v + 0.8, v + 2.3)
    : math.max(2 * v + 0.8, v + 1.4);

/// Samples every 10 ms from [from] to [to] (inclusive), with exact `i / 100`.
Iterable<double> samples(double from, double to) sync* {
  for (var i = (from * 100).round(); i <= (to * 100).round(); i++) {
    yield i / 100;
  }
}

/// [steps] + 1 evenly spaced instants from [from] to [to], both included.
Iterable<double> between(double from, double to, [int steps = 100]) sync* {
  for (var i = 0; i <= steps; i++) {
    yield i == steps ? to : from + (to - from) * i / steps;
  }
}

void main() {
  group('full advance', () {
    test('2.1 / 2.5 lengths: max(2V + 0.8, V + 1.4), inauguration '
        'max(2V + 0.8, V + 2.3)', () {
      for (final v in travels) {
        for (final kind in advanceLike) {
          final end = endOf(kind, v);
          final why = '$kind with V $v';
          expect(
            sequenceLength(kind, full, travel: v),
            Duration(milliseconds: (end * 1000).round()),
            reason: why,
          );
          expect(frameAt(kind, end - 0.01, travel: v).done, isFalse);
          final last = frameAt(kind, end, travel: v);
          expect(last.done, isTrue, reason: why);
          for (final t in [end + 0.001, end + 0.5, end + 10]) {
            expect(frameAt(kind, t, travel: v), last, reason: '$why at $t');
          }
        }
      }
      // The middle of the map: the stage swaps at 2.95 s, the advance ends
      // at 5.5 s.
      expect(
        sequenceLength(StageTransition.advance, full, travel: 7.05 / 3),
        const Duration(milliseconds: 5500),
      );
    });

    test('2.1 / 2.7 the truck travels to the plot and brakes', () {
      for (final v in travels) {
        final brake = math.min(0.3, v);
        for (final kind in advanceLike) {
          SequenceFrame at(double t) => frameAt(kind, t, travel: v);
          final why = '$kind with V $v';
          expect(at(0).truckProgress, 0, reason: why);
          double? previous;
          for (final t in between(0, v)) {
            final p = at(t).truckProgress!;
            if (previous != null) {
              expect(p, greaterThan(previous), reason: '$why at $t');
            }
            previous = p;
          }
          expect(at(v).truckProgress, 1, reason: why);
          for (final t in between(v, v + 0.8)) {
            expect(at(t).truckProgress, 1, reason: '$why at $t');
          }
          // Braking: every step covers no more than the one before, and the
          // last one clearly less than the first.
          double? step, firstStep;
          previous = null;
          for (final t in between(v - brake, v)) {
            final p = at(t).truckProgress!;
            if (previous != null) {
              final now = p - previous;
              if (step != null) {
                expect(now, lessThanOrEqualTo(step + 1e-12), reason: '$why $t');
              }
              step = now;
              firstStep ??= now;
            }
            previous = p;
          }
          expect(step, lessThan(firstStep! / 2), reason: why);
          for (final t in between(0, v)) {
            expect(at(t).truckBedTilt, 0, reason: '$why at $t');
          }
        }
      }
    });

    test('2.1 the bed goes up while parked and down while the dust fades', () {
      for (final v in travels) {
        for (final kind in advanceLike) {
          SequenceFrame at(double t) => frameAt(kind, t, travel: v);
          final why = '$kind with V $v';
          double? previous;
          for (final t in between(v, v + 0.4)) {
            final tilt = at(t).truckBedTilt;
            if (previous != null) {
              expect(tilt, greaterThanOrEqualTo(previous), reason: '$why $t');
            }
            previous = tilt;
          }
          expect(at(v).truckBedTilt, 0, reason: why);
          expect(at(v + 0.4).truckBedTilt, closeTo(18, 1e-9), reason: why);
          for (final t in between(v + 0.4, v + 0.8)) {
            expect(at(t).truckBedTilt, closeTo(18, 1e-9), reason: '$why $t');
          }
          previous = null;
          for (final t in between(v + 0.8, v + 1.4)) {
            final tilt = at(t).truckBedTilt;
            if (previous != null) {
              expect(tilt, lessThanOrEqualTo(previous), reason: '$why $t');
            }
            previous = tilt;
          }
          for (final t in between(v + 1.4, endOf(kind, v) + 1)) {
            expect(at(t).truckBedTilt, 0, reason: '$why at $t');
          }
          for (final t in samples(0, 10)) {
            expect(at(t).truckBedTilt, inInclusiveRange(0, 18), reason: why);
          }
        }
      }
    });

    test(
      '2.7 the truck backs out, starting slowly, and is gone at 2V + 0.8',
      () {
        for (final v in travels) {
          for (final kind in advanceLike) {
            SequenceFrame at(double t) => frameAt(kind, t, travel: v);
            final why = '$kind with V $v';
            final leave = v + 0.8, gone = 2 * v + 0.8;
            expect(at(leave).truckProgress, 1, reason: why);
            double? previous;
            for (final t in between(leave, gone).take(100)) {
              final p = at(t).truckProgress!;
              if (previous != null) {
                expect(p, lessThanOrEqualTo(previous), reason: '$why at $t');
              }
              previous = p;
            }
            expect(
              at(gone - v / 100).truckProgress,
              lessThan(0.05),
              reason: why,
            );
            for (final t in between(gone, endOf(kind, v) + 1)) {
              expect(at(t).truckProgress, isNull, reason: '$why at $t');
            }
            double progress(double share) =>
                at(leave + v * share).truckProgress!;
            final firstQuarter = 1 - progress(0.25);
            final lastQuarter = progress(0.75) - 0;
            expect(firstQuarter, lessThan(lastQuarter), reason: why);
          }
        }
      },
    );

    test('2.2 / 5.2 the stage is not swapped before V + 0.6 s', () {
      for (final v in travels) {
        for (final kind in advanceLike) {
          for (final t in [0.0, v, v + 0.4, v + 0.59]) {
            expect(
              frameAt(kind, t, travel: v).stageSwapped,
              isFalse,
              reason: '$kind with V $v at $t',
            );
          }
        }
      }
    });

    test('2.3 / 5.3 the stage is swapped from V + 0.6 s on', () {
      for (final v in travels) {
        for (final kind in advanceLike) {
          for (final t in [
            v + 0.6,
            v + 0.61,
            v + 0.8,
            v + 1.4,
            endOf(kind, v),
          ]) {
            expect(
              frameAt(kind, t, travel: v).stageSwapped,
              isTrue,
              reason: '$kind with V $v at $t',
            );
          }
        }
      }
    });

    test('2.1 dust phases and opacity', () {
      for (final v in travels) {
        for (final kind in advanceLike) {
          double? previousFading;
          for (final t in [
            ...between(0, v + 1.4, 400),
            ...between(v + 1.4, endOf(kind, v) + 1),
          ]) {
            final f = frameAt(kind, t, travel: v);
            final why = '$kind with V $v at $t';
            expect(f.dustSpread, inInclusiveRange(0, 1), reason: why);
            if (t < v) {
              expect(f.dustPhase, DustPhase.none, reason: why);
            } else if (t < v + 0.4) {
              expect(f.dustPhase, DustPhase.rising, reason: why);
              expect(f.dustOpacity, 0.95, reason: why);
            } else if (t < v + 0.8) {
              expect(f.dustPhase, DustPhase.peak, reason: why);
              expect(f.dustOpacity, 0.94, reason: why);
            } else if (t < v + 1.4) {
              expect(f.dustPhase, DustPhase.fading, reason: why);
              if (previousFading != null) {
                expect(
                  f.dustOpacity,
                  lessThanOrEqualTo(previousFading),
                  reason: why,
                );
              }
              previousFading = f.dustOpacity;
            } else {
              expect(f.dustPhase, DustPhase.none, reason: why);
              expect(f.dustOpacity, 0, reason: why);
            }
          }
          expect(
            frameAt(kind, v + 0.8, travel: v).dustOpacity,
            closeTo(0.32, 0.01),
          );
        }
      }
    });

    test('2.1 bounce and 6.4 (support) boom peak inside V + 0.8 – V + 1.4 s '
        'and rest outside', () {
      for (final v in travels) {
        for (final kind in advanceLike) {
          final why = '$kind with V $v';
          var maxY = 0.0, maxX = 0.0, maxBoom = 0.0;
          var atY = 0.0, atX = 0.0, atBoom = 0.0;
          for (final t in [
            ...between(0, v + 0.8),
            ...between(v + 0.8, v + 1.4, 600),
            ...between(v + 1.4, endOf(kind, v) + 1),
          ]) {
            final f = frameAt(kind, t, travel: v);
            if (f.bounceY > maxY) (maxY, atY) = (f.bounceY, t);
            if (f.bounceX > maxX) (maxX, atX) = (f.bounceX, t);
            if (f.boomAngle > maxBoom) (maxBoom, atBoom) = (f.boomAngle, t);
            if (t < v + 0.8 || t > v + 1.4) {
              expect(f.bounceY, 1, reason: '$why at $t');
              expect(f.bounceX, 1, reason: '$why at $t');
              expect(f.boomAngle, 0, reason: '$why at $t');
            }
          }
          expect(maxY, closeTo(1.05, 0.001), reason: why);
          expect(maxX, closeTo(1.012, 0.001), reason: why);
          expect(maxBoom, closeTo(12, 0.1), reason: why);
          for (final at in [atY, atX, atBoom]) {
            expect(at, inInclusiveRange(v + 0.8, v + 1.4), reason: why);
          }
        }
      }
    });

    test('2.5 at rest while the truck backs out', () {
      const v = 7.05 / 3;
      for (final kind in advanceLike) {
        for (final t in between(v + 1.4, 2 * v + 0.8).take(100)) {
          final f = frameAt(kind, t, travel: v);
          final why = '$kind at $t';
          expect(f.dustPhase, DustPhase.none, reason: why);
          expect(f.bounceX, 1, reason: why);
          expect(f.bounceY, 1, reason: why);
          expect(f.boomAngle, 0, reason: why);
          expect(f.stageSwapped, isTrue, reason: why);
          expect(f.truckProgress, isNotNull, reason: why);
          expect(f.done, isFalse, reason: why);
        }
      }
      // A truck next to its edge is gone while the building still bounces.
      const short = 0.05 / 3;
      for (final kind in advanceLike) {
        final f = frameAt(kind, 2 * short + 0.8, travel: short);
        expect(f.truckProgress, isNull, reason: '$kind');
        expect(f.bounceY, greaterThan(1), reason: '$kind');
        expect(f.done, isFalse, reason: '$kind');
      }
    });

    test('3.1 / 3.4 confetti starts at V + 0.8 s only in the inauguration', () {
      for (final v in travels) {
        SequenceFrame at(StageTransition kind, double t) =>
            frameAt(kind, t, travel: v);
        const inauguration = StageTransition.inauguration;
        expect(at(inauguration, v + 0.79).confettiStarted, isFalse);
        for (final t in between(0, endOf(inauguration, v) + 1, 400)) {
          expect(
            at(inauguration, t).confettiStarted,
            t >= v + 0.8,
            reason: 'inauguration with V $v at $t',
          );
          for (final kind in [StageTransition.advance, StageTransition.start]) {
            expect(at(kind, t).confettiStarted, isFalse, reason: '$kind $t');
          }
        }
      }
    });

    test('3.5 (support) the inauguration waits for the truck or the '
        'confetti', () {
      const kind = StageTransition.inauguration;
      const far = 7.05 / 3, near = 2.05 / 3;
      expect(
        sequenceLength(kind, full, travel: far),
        Duration(milliseconds: ((2 * far + 0.8) * 1000).round()),
      );
      expect(frameAt(kind, 2 * far + 0.79, travel: far).done, isFalse);
      expect(frameAt(kind, 2 * far + 0.8, travel: far).done, isTrue);
      expect(
        sequenceLength(kind, full, travel: near),
        Duration(milliseconds: ((near + 2.3) * 1000).round()),
      );
      expect(frameAt(kind, near + 2.29, travel: near).done, isFalse);
      expect(frameAt(kind, near + 2.3, travel: near).done, isTrue);
    });

    test('the truck-less kinds do not use the travel', () {
      final kinds = [
        for (final kind in StageTransition.values)
          (kind, SequenceStyle.reduced),
        (StageTransition.correction, full),
        (StageTransition.jump, full),
      ];
      for (final (kind, style) in kinds) {
        final why = '$kind $style';
        final length = sequenceLength(kind, style, travel: 0);
        for (final v in [1.0, 7.05 / 3]) {
          expect(sequenceLength(kind, style, travel: v), length, reason: why);
        }
        for (final t in samples(0, 2)) {
          final frame = sequenceFrame(kind, style, t, travel: 0);
          for (final v in [1.0, 7.05 / 3]) {
            expect(
              sequenceFrame(kind, style, t, travel: v),
              frame,
              reason: '$why at $t',
            );
          }
        }
      }
    });

    test('frames compare by value', () {
      SequenceFrame make({
        double? truckProgress = 0.5,
        DustPhase dustPhase = DustPhase.peak,
        bool done = false,
      }) => SequenceFrame(
        truckProgress: truckProgress,
        truckBedTilt: 18,
        dustPhase: dustPhase,
        dustSpread: 0.5,
        dustOpacity: 0.94,
        stageSwapped: true,
        bounceY: 1,
        bounceX: 1,
        boomAngle: 0,
        confettiStarted: false,
        done: done,
      );

      expect(make(), make());
      expect(make().hashCode, make().hashCode);
      expect(make(truckProgress: null), isNot(make(truckProgress: 0)));
      expect(make(dustPhase: DustPhase.fading), isNot(make()));
      expect(make(done: true), isNot(make()));
    });
  });

  group('full correction', () {
    const kind = StageTransition.correction;

    test('4.1 lasts 0.6 s and swaps at 0.3 s under the peak', () {
      expect(
        sequenceLength(kind, full, travel: anyTravel),
        const Duration(milliseconds: 600),
      );
      for (final t in [0.0, 0.29]) {
        expect(frameAt(kind, t).stageSwapped, isFalse, reason: 'at $t');
      }
      for (final t in [0.31, 0.45, 0.6]) {
        expect(frameAt(kind, t).stageSwapped, isTrue, reason: 'at $t');
      }
      expect(frameAt(kind, 0.3).dustPhase, DustPhase.peak);
    });

    test('4.1 dust is peak until 0.3 s and fades after', () {
      var maxOpacity = 0.0;
      for (final t in samples(0, 0.59)) {
        final f = frameAt(kind, t);
        final why = 'at $t';
        expect(
          f.dustPhase,
          t <= 0.3 ? DustPhase.peak : DustPhase.fading,
          reason: why,
        );
        expect(f.dustOpacity, inInclusiveRange(0, 0.95), reason: why);
        expect(f.dustSpread, inInclusiveRange(0, 1), reason: why);
        if (f.dustOpacity > maxOpacity) maxOpacity = f.dustOpacity;
      }
      expect(maxOpacity, greaterThan(0));
    });

    test('4.1 dust grows up to the peak', () {
      double? previous;
      for (final t in samples(0, 0.3)) {
        final spread = frameAt(kind, t).dustSpread;
        if (previous != null) {
          expect(spread, greaterThanOrEqualTo(previous), reason: 'at $t');
        }
        previous = spread;
      }
      expect(
        frameAt(kind, 0.3).dustSpread,
        greaterThan(frameAt(kind, 0).dustSpread),
      );
    });

    test('4.1 the building bounces while the dust fades', () {
      var maxY = 0.0, maxX = 0.0, atY = 0.0, atX = 0.0;
      for (final t in samples(0, 1)) {
        final f = frameAt(kind, t);
        if (f.dustPhase != DustPhase.fading) {
          expect(f.bounceY, 1, reason: 'at $t');
          expect(f.bounceX, 1, reason: 'at $t');
        }
        if (f.bounceY > maxY) (maxY, atY) = (f.bounceY, t);
        if (f.bounceX > maxX) (maxX, atX) = (f.bounceX, t);
      }
      expect(maxY, closeTo(1.05, 0.001));
      expect(maxX, closeTo(1.012, 0.001));
      for (final t in [atY, atX]) {
        expect(t, greaterThan(0.3));
        expect(frameAt(kind, t).dustPhase, DustPhase.fading);
      }
    });

    test('4.1 / 4.2 no truck, boom swing or confetti', () {
      for (final t in samples(0, 1)) {
        final f = frameAt(kind, t);
        expect(f.truckProgress, isNull, reason: 'at $t');
        expect(f.truckBedTilt, 0, reason: 'at $t');
        expect(f.boomAngle, 0, reason: 'at $t');
        expect(f.confettiStarted, isFalse, reason: 'at $t');
      }
    });

    test('4.3 done and at rest from 0.6 s on', () {
      expect(frameAt(kind, 0.59).done, isFalse);
      final end = frameAt(kind, 0.6);
      expect(end.done, isTrue);
      expect(end.dustPhase, DustPhase.none);
      expect(end.dustOpacity, 0);
      expect(end.bounceX, 1);
      expect(end.bounceY, 1);
      expect(end.stageSwapped, isTrue);
      for (final t in [0.65, 1.0, 10.0]) {
        expect(frameAt(kind, t), end, reason: 'at $t');
      }
    });
  });

  group('full jump', () {
    test('a jump is not animated', () {
      expect(
        sequenceLength(StageTransition.jump, full, travel: anyTravel),
        Duration.zero,
      );
      final f = frameAt(StageTransition.jump, 0);
      expect(f.done, isTrue);
      expect(f.stageSwapped, isTrue);
      expect(f.truckProgress, isNull);
      expect(f.dustPhase, DustPhase.none);
      expect(f.bounceX, 1);
      expect(f.bounceY, 1);
      expect(f.boomAngle, 0);
      expect(f.confettiStarted, isFalse);
    });

    test('full is total for every kind', () {
      for (final kind in StageTransition.values) {
        for (final t in [0.0, 0.3, 1.0, 3.0]) {
          expect(() => frameAt(kind, t), returnsNormally, reason: '$kind $t');
        }
        expect(
          () => sequenceLength(kind, full, travel: anyTravel),
          returnsNormally,
        );
      }
    });
  });

  group('reduced', () {
    const reduced = SequenceStyle.reduced;
    const animated = [
      StageTransition.start,
      StageTransition.advance,
      StageTransition.inauguration,
      StageTransition.correction,
    ];
    const short = [
      StageTransition.start,
      StageTransition.advance,
      StageTransition.correction,
    ];
    SequenceFrame at(StageTransition kind, double t) =>
        sequenceFrame(kind, reduced, t, travel: anyTravel);
    double lengthOf(StageTransition kind) =>
        sequenceLength(kind, reduced, travel: anyTravel).inMilliseconds / 1000;

    test('8.1 no truck, bounce or boom swing', () {
      for (final kind in animated) {
        for (final t in samples(0, lengthOf(kind))) {
          final f = at(kind, t);
          final why = '$kind at $t';
          expect(f.truckProgress, isNull, reason: why);
          expect(f.truckBedTilt, 0, reason: why);
          expect(f.bounceX, 1, reason: why);
          expect(f.bounceY, 1, reason: why);
          expect(f.boomAngle, 0, reason: why);
        }
      }
    });

    test('8.1 the stage swaps at 0.15 s', () {
      for (final kind in animated) {
        for (final t in [0.0, 0.14]) {
          expect(at(kind, t).stageSwapped, isFalse, reason: '$kind $t');
        }
        for (final t in [0.16, 0.3, lengthOf(kind)]) {
          expect(at(kind, t).stageSwapped, isTrue, reason: '$kind $t');
        }
      }
    });

    test('8.1 a 0.3 s dust fade with its peak at 0.15 s', () {
      for (final kind in animated) {
        var max = 0.0;
        double? previous;
        for (final t in samples(0, 0.3)) {
          final f = at(kind, t);
          final why = '$kind at $t';
          expect(f.dustOpacity, inInclusiveRange(0, 0.95), reason: why);
          expect(f.dustSpread, inInclusiveRange(0, 1), reason: why);
          if (t < 0.3) {
            expect(f.dustPhase, isNot(DustPhase.none), reason: why);
            expect(f.dustPhase, isNot(DustPhase.rising), reason: why);
          } else {
            expect(f.dustPhase, DustPhase.none, reason: why);
            expect(f.dustOpacity, 0, reason: why);
          }
          if (previous != null) {
            if (t <= 0.15) {
              expect(
                f.dustOpacity,
                greaterThanOrEqualTo(previous),
                reason: why,
              );
            } else {
              expect(f.dustOpacity, lessThanOrEqualTo(previous), reason: why);
            }
          }
          previous = f.dustOpacity;
          if (f.dustOpacity > max) max = f.dustOpacity;
        }
        expect(at(kind, 0.15).dustPhase, DustPhase.peak, reason: '$kind');
        expect(max, greaterThan(0), reason: '$kind');
      }
    });

    test('8.1 start, advance and correction last 0.3 s', () {
      for (final kind in short) {
        expect(
          sequenceLength(kind, reduced, travel: anyTravel),
          const Duration(milliseconds: 300),
        );
        expect(at(kind, 0.29).done, isFalse, reason: '$kind');
        final end = at(kind, 0.3);
        expect(end.done, isTrue, reason: '$kind');
        for (final t in [0.35, 1.0, 10.0]) {
          expect(at(kind, t), end, reason: '$kind at $t');
        }
      }
    });

    test('8.3 / 3.5 the reduced inauguration lasts 1.65 s', () {
      const kind = StageTransition.inauguration;
      expect(
        sequenceLength(kind, reduced, travel: anyTravel),
        const Duration(milliseconds: 1650),
      );
      expect(at(kind, 0.14).confettiStarted, isFalse);
      for (final t in [0.15, 0.3, 1.0, 1.65]) {
        expect(at(kind, t).confettiStarted, isTrue, reason: 'at $t');
      }
      for (final t in [0.3, 1.64]) {
        final f = at(kind, t);
        expect(f.dustPhase, DustPhase.none, reason: 'at $t');
        expect(f.bounceX, 1, reason: 'at $t');
        expect(f.bounceY, 1, reason: 'at $t');
        expect(f.done, isFalse, reason: 'at $t');
      }
      final end = at(kind, 1.65);
      expect(end.done, isTrue);
      for (final t in [1.7, 3.0, 10.0]) {
        expect(at(kind, t), end, reason: 'at $t');
      }
    });

    test('3.4 (support) no confetti outside the inauguration', () {
      for (final kind in short) {
        for (final t in samples(0, 1)) {
          expect(at(kind, t).confettiStarted, isFalse, reason: '$kind $t');
        }
      }
    });

    test('a reduced jump is the same as a full jump', () {
      expect(
        sequenceLength(StageTransition.jump, reduced, travel: anyTravel),
        Duration.zero,
      );
      expect(at(StageTransition.jump, 0), frameAt(StageTransition.jump, 0));
    });

    test('total for every kind and style', () {
      for (final style in SequenceStyle.values) {
        for (final kind in StageTransition.values) {
          for (final t in [0.0, 0.15, 1.0, 3.0]) {
            expect(
              () => sequenceFrame(kind, style, t, travel: anyTravel),
              returnsNormally,
              reason: '$kind $style $t',
            );
          }
          expect(
            () => sequenceLength(kind, style, travel: anyTravel),
            returnsNormally,
          );
        }
      }
    });
  });
}
