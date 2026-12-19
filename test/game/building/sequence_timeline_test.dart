import 'package:ciudad_de_habitos/game/building/sequence_timeline.dart';
import 'package:ciudad_de_habitos/game/building/stage_transition.dart';
import 'package:flutter_test/flutter_test.dart';

const full = SequenceStyle.full;

/// The three kinds that share the 1.9 s advance timeline.
const advanceLike = [
  StageTransition.advance,
  StageTransition.start,
  StageTransition.inauguration,
];

SequenceFrame frameAt(StageTransition kind, double t) =>
    sequenceFrame(kind, full, t);

/// Samples every 10 ms from [from] to [to] (inclusive), with exact `i / 100`.
Iterable<double> samples(double from, double to) sync* {
  for (var i = (from * 100).round(); i <= (to * 100).round(); i++) {
    yield i / 100;
  }
}

void main() {
  group('full advance', () {
    test(
      '2.1 lengths: 1.9 s for advance and start, 2.8 s for inauguration',
      () {
        const ms1900 = Duration(milliseconds: 1900);
        expect(sequenceLength(StageTransition.advance, full), ms1900);
        expect(sequenceLength(StageTransition.start, full), ms1900);
        expect(
          sequenceLength(StageTransition.inauguration, full),
          const Duration(milliseconds: 2800),
        );
        for (final kind in [StageTransition.advance, StageTransition.start]) {
          expect(frameAt(kind, 1.89).done, isFalse, reason: '$kind');
          expect(frameAt(kind, 1.9).done, isTrue, reason: '$kind');
        }
      },
    );

    test('2.1 truck arrives, parks with the bed up and leaves', () {
      for (final kind in advanceLike) {
        expect(frameAt(kind, 0).truckProgress, 0, reason: '$kind');
        double? previous;
        for (final t in samples(0, 0.9)) {
          final p = frameAt(kind, t).truckProgress!;
          if (previous != null) {
            expect(p, greaterThanOrEqualTo(previous), reason: '$kind at $t');
          }
          previous = p;
        }
        for (final t in samples(0.9, 1.3)) {
          expect(frameAt(kind, t).truckProgress, 1, reason: '$kind at $t');
        }
        expect(frameAt(kind, 0.9).truckBedTilt, 18, reason: '$kind');
        previous = null;
        for (final t in samples(1.3, 1.89)) {
          final p = frameAt(kind, t).truckProgress!;
          if (previous != null) {
            expect(p, lessThan(previous), reason: '$kind at $t');
          }
          previous = p;
        }
        for (final t in samples(0, 2.8)) {
          final tilt = frameAt(kind, t).truckBedTilt;
          expect(tilt, inInclusiveRange(0, 18), reason: '$kind at $t');
          if (t < 0.5) expect(tilt, 0, reason: '$kind at $t');
        }
      }
    });

    test('2.2 / 5.2 the stage is not swapped before 1.1 s', () {
      for (final kind in advanceLike) {
        for (final t in [0.0, 0.5, 0.9, 1.09]) {
          expect(frameAt(kind, t).stageSwapped, isFalse, reason: '$kind $t');
        }
      }
    });

    test('2.3 / 5.3 the stage is swapped from 1.1 s on', () {
      for (final kind in advanceLike) {
        for (final t in [1.11, 1.3, 1.5, 1.9]) {
          expect(frameAt(kind, t).stageSwapped, isTrue, reason: '$kind $t');
        }
      }
    });

    test('2.1 dust phases and opacity', () {
      for (final kind in advanceLike) {
        double? previousFading;
        for (final t in samples(0, 1.89)) {
          final f = frameAt(kind, t);
          final why = '$kind at $t';
          expect(f.dustSpread, inInclusiveRange(0, 1), reason: why);
          if (t < 0.5) {
            expect(f.dustPhase, DustPhase.none, reason: why);
          } else if (t < 0.9) {
            expect(f.dustPhase, DustPhase.rising, reason: why);
            expect(f.dustOpacity, 0.95, reason: why);
          } else if (t < 1.3) {
            expect(f.dustPhase, DustPhase.peak, reason: why);
            expect(f.dustOpacity, 0.94, reason: why);
          } else {
            expect(f.dustPhase, DustPhase.fading, reason: why);
            if (previousFading != null) {
              expect(
                f.dustOpacity,
                lessThanOrEqualTo(previousFading),
                reason: why,
              );
            }
            previousFading = f.dustOpacity;
          }
        }
        expect(frameAt(kind, 1.3).dustOpacity, closeTo(0.32, 0.01));
        expect(frameAt(kind, 1.9).dustOpacity, 0);
      }
    });

    test('2.1 bounce peaks inside 1.3–1.9 s and is 1 outside', () {
      for (final kind in advanceLike) {
        var maxY = 0.0, maxX = 0.0, atY = 0.0, atX = 0.0;
        for (final t in samples(0, 2.8)) {
          final f = frameAt(kind, t);
          if (f.bounceY > maxY) (maxY, atY) = (f.bounceY, t);
          if (f.bounceX > maxX) (maxX, atX) = (f.bounceX, t);
          if (t < 1.3 || t > 1.9) {
            expect(f.bounceY, 1, reason: '$kind at $t');
            expect(f.bounceX, 1, reason: '$kind at $t');
          }
        }
        expect(maxY, closeTo(1.05, 0.001), reason: '$kind');
        expect(maxX, closeTo(1.012, 0.001), reason: '$kind');
        expect(atY, inInclusiveRange(1.3, 1.9), reason: '$kind');
        expect(atX, inInclusiveRange(1.3, 1.9), reason: '$kind');
      }
    });

    test('2.5 at rest from 1.9 s on', () {
      for (final kind in advanceLike) {
        for (final t in [1.9, 2.0, 2.5, 3.0, 10.0]) {
          final f = frameAt(kind, t);
          final why = '$kind at $t';
          expect(f.truckProgress, isNull, reason: why);
          expect(f.dustPhase, DustPhase.none, reason: why);
          expect(f.bounceX, 1, reason: why);
          expect(f.bounceY, 1, reason: why);
          expect(f.boomAngle, 0, reason: why);
        }
      }
      for (final kind in [StageTransition.advance, StageTransition.start]) {
        final rest = frameAt(kind, 1.9);
        for (final t in [1.95, 2.5, 10.0]) {
          expect(frameAt(kind, t), rest, reason: '$kind at $t');
        }
      }
    });

    test('6.4 (support) boom swings up to 12 inside 1.3–1.9 s', () {
      for (final kind in advanceLike) {
        var max = 0.0, at = 0.0;
        for (final t in samples(0, 2.8)) {
          final angle = frameAt(kind, t).boomAngle;
          if (angle > max) (max, at) = (angle, t);
        }
        expect(max, closeTo(12, 0.001), reason: '$kind');
        expect(at, inInclusiveRange(1.3, 1.9), reason: '$kind');
        expect(frameAt(kind, 1.3).boomAngle, 0, reason: '$kind');
        expect(frameAt(kind, 1.9).boomAngle, 0, reason: '$kind');
      }
    });

    test('3.1 / 3.4 confetti starts at 1.3 s only in the inauguration', () {
      for (final t in samples(0, 2.8)) {
        expect(
          frameAt(StageTransition.inauguration, t).confettiStarted,
          t >= 1.3,
          reason: 'inauguration at $t',
        );
        expect(frameAt(StageTransition.advance, t).confettiStarted, isFalse);
        expect(frameAt(StageTransition.start, t).confettiStarted, isFalse);
      }
    });

    test('3.5 (support) the inauguration is done at 2.8 s', () {
      const kind = StageTransition.inauguration;
      expect(frameAt(kind, 1.9).done, isFalse);
      expect(frameAt(kind, 2.79).done, isFalse);
      expect(frameAt(kind, 2.8).done, isTrue);
      final end = frameAt(kind, 2.8);
      for (final t in [2.85, 3.5, 10.0]) {
        expect(frameAt(kind, t), end, reason: 'at $t');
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
      expect(sequenceLength(kind, full), const Duration(milliseconds: 600));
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
      expect(sequenceLength(StageTransition.jump, full), Duration.zero);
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
        expect(() => sequenceLength(kind, full), returnsNormally);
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
        sequenceFrame(kind, reduced, t);
    double lengthOf(StageTransition kind) =>
        sequenceLength(kind, reduced).inMilliseconds / 1000;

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
          sequenceLength(kind, reduced),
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
      expect(sequenceLength(kind, reduced), const Duration(milliseconds: 1650));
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
      expect(sequenceLength(StageTransition.jump, reduced), Duration.zero);
      expect(at(StageTransition.jump, 0), frameAt(StageTransition.jump, 0));
    });

    test('total for every kind and style', () {
      for (final style in SequenceStyle.values) {
        for (final kind in StageTransition.values) {
          for (final t in [0.0, 0.15, 1.0, 3.0]) {
            expect(
              () => sequenceFrame(kind, style, t),
              returnsNormally,
              reason: '$kind $style $t',
            );
          }
          expect(() => sequenceLength(kind, style), returnsNormally);
        }
      }
    });
  });
}
