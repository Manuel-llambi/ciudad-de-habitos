import 'dart:io';
import 'dart:math' as math;
import 'dart:math' show Point;
import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/domain/plot.dart';
import 'package:ciudad_de_habitos/game/building/crane_component.dart';
import 'package:ciudad_de_habitos/game/building/dust_cloud_component.dart';
import 'package:ciudad_de_habitos/game/building/sequence_timeline.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_stage.dart';
import 'package:ciudad_de_habitos/game/building/truck_component.dart';
import 'package:ciudad_de_habitos/game/iso/iso_projection.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'stages/spy_canvas.dart';

typedef StagePair = (BuildingStage?, BuildingStage);

const spreads = [0.0, 0.5, 1.0];

/// Every pair of stages a sequence can play: the start, each advance and
/// each correction.
final List<StagePair> sequencePairs = [
  (null, BuildingStage.plotMarked),
  for (var n = 0; n + 1 < BuildingStage.values.length; n++) ...[
    (BuildingStage.values[n], BuildingStage.values[n + 1]),
    (BuildingStage.values[n + 1], BuildingStage.values[n]),
  ],
];

const cranePairs = <StagePair>[
  (BuildingStage.foundations, BuildingStage.structure),
  (BuildingStage.structure, BuildingStage.lowerFloors),
  (BuildingStage.lowerFloors, BuildingStage.upperFloors),
  (BuildingStage.upperFloors, BuildingStage.roofAndGlass),
];

List<DustCircle> circlesOf(StagePair pair, DustPhase phase, double spread) =>
    dustCircles(
      phase,
      spread,
      coverHeight: dustCoverHeight(pair.$1, pair.$2),
      coverCrane: dustCoversCrane(pair.$1, pair.$2),
    );

bool isCovered(Offset point, List<DustCircle> circles) =>
    circles.any((c) => (point - c.center).distance <= c.radius);

/// The points the peak has to hide: the plot and everything standing on it
/// up to [height], and the crane when [crane].
List<Offset> coverZone(double height, {required bool crane}) {
  final rows = [for (var y = 32.0; y >= -height; y -= 8) y, -height];
  const e = craneExtent;
  return [
    for (var x = -64.0; x <= 64; x += 8)
      for (final y in rows)
        if (y <= 0 || insideDiamond(Offset(x, y))) Offset(x, y),
    Offset.zero,
    const Offset(-64, 0),
    const Offset(64, 0),
    const Offset(0, -32),
    const Offset(0, 32),
    if (crane)
      for (final x in [for (var x = e.left; x < e.right; x += 8) x, e.right])
        for (final y in [for (var y = e.top; y < e.bottom; y += 8) y, e.bottom])
          Offset(x, y),
  ];
}

int rgb(Color c) => argb(c) & 0xFFFFFF;

final dustTones = {
  SceneColors.dustLight,
  SceneColors.dustLightAlt,
  SceneColors.dustShadow,
  SceneColors.dustShadowAlt,
}.map(rgb).toSet();

Future<DustCloudComponent> mountDust(
  WidgetTester tester, {
  BuildingStage? from = BuildingStage.upperFloors,
  BuildingStage to = BuildingStage.roofAndGlass,
}) async {
  final game = FlameGame();
  await tester.pumpWidget(GameWidget(game: game));
  await tester.runAsync(() => game.loaded);
  final dust = DustCloudComponent(plot: const Plot(7, 7), from: from, to: to);
  game.add(dust);
  await tester.runAsync(game.ready);
  return dust;
}

void main() {
  group('what it covers', () {
    test('2.4 the taller of both stages, whichever it is', () {
      for (final (from, to) in sequencePairs) {
        final expected = math.max(
          from == null ? 0.0 : stageTopHeight(from),
          stageTopHeight(to),
        );
        expect(dustCoverHeight(from, to), expected, reason: '$from > $to');
      }
      const a = BuildingStage.upperFloors, b = BuildingStage.roofAndGlass;
      expect(dustCoverHeight(a, b), dustCoverHeight(b, a));
    });

    test('6.3 the crane when either stage has it', () {
      for (final (from, to) in cranePairs) {
        expect(dustCoversCrane(from, to), isTrue, reason: '$from > $to');
        expect(dustCoversCrane(to, from!), isTrue, reason: '$to > $from');
      }
      for (final (from, to) in const <StagePair>[
        (null, BuildingStage.plotMarked),
        (BuildingStage.roofAndGlass, BuildingStage.inaugurated),
        (BuildingStage.excavation, BuildingStage.foundations),
      ]) {
        expect(dustCoversCrane(from, to), isFalse, reason: '$from > $to');
      }
    });
  });

  group('peak', () {
    test('2.4 hides the plot, the taller stage and the crane', () {
      for (final pair in sequencePairs) {
        final zone = coverZone(
          dustCoverHeight(pair.$1, pair.$2),
          crane: dustCoversCrane(pair.$1, pair.$2),
        );
        for (final s in spreads) {
          final circles = circlesOf(pair, DustPhase.peak, s);
          expect(
            zone.where((p) => !isCovered(p, circles)),
            isEmpty,
            reason: '$pair at $s',
          );
        }
      }
    });

    test('6.3 hides every corner of the crane', () {
      final tower = SpyCanvas();
      paintCraneTower(tower);
      final jib = SpyCanvas();
      paintCraneJib(jib);
      final corners = [
        for (final r in [
          ...tower.shapes.map((s) => s.bounds!),
          ...jib.shapes.map((s) => s.bounds!.shift(craneJibPivot)),
        ]) ...[r.topLeft, r.topRight, r.bottomLeft, r.bottomRight],
      ];
      for (final (from, to) in cranePairs) {
        for (final pair in <StagePair>[(from, to), (to, from!)]) {
          for (final s in spreads) {
            final circles = circlesOf(pair, DustPhase.peak, s);
            expect(
              corners.where((p) => !isCovered(p, circles)),
              isEmpty,
              reason: '$pair at $s',
            );
          }
        }
      }
    });

    test('60 to 68 px circles in the four tones', () {
      for (final pair in sequencePairs) {
        for (final s in spreads) {
          final circles = circlesOf(pair, DustPhase.peak, s);
          for (final c in circles) {
            expect(c.radius * 2, inInclusiveRange(60, 68), reason: '$pair $s');
          }
          expect(circles.map((c) => rgb(c.color)).toSet(), dustTones);
        }
      }
    });
  });

  group('rising', () {
    test('2.1 4 to 6 small circles beside the wheels of the parked truck', () {
      final counts = <int>{};
      for (final s in spreads) {
        final circles = dustCircles(
          DustPhase.rising,
          s,
          coverHeight: 60,
          coverCrane: true,
        );
        counts.add(circles.length);
        expect(circles.length, inInclusiveRange(4, 6));
        for (final c in circles) {
          expect(c.radius * 2, inInclusiveRange(11, 19));
          // Inverse of x = (u - v) * 32, y = (u + v) * 16 - 32.
          final u = ((c.center.dy + 32) / 16 + c.center.dx / 32) / 2;
          final v = ((c.center.dy + 32) / 16 - c.center.dx / 32) / 2;
          // Half the 0.5 x 1 tile footprint plus 0.25 tile per side.
          expect((u - truckParkedUV.dx).abs(), lessThanOrEqualTo(0.5));
          expect((v - truckParkedUV.dy).abs(), lessThanOrEqualTo(0.75));
        }
      }
      expect(counts, hasLength(1));
    });
  });

  group('fading', () {
    test('the circles of the peak, bigger and floating up', () {
      for (final pair in sequencePairs) {
        final peak = circlesOf(pair, DustPhase.peak, 1);
        final samples = [
          for (var i = 0; i <= 10; i++)
            circlesOf(pair, DustPhase.fading, i / 10),
        ];
        for (final circles in samples) {
          expect(circles.map((c) => c.color), peak.map((c) => c.color));
          for (final c in circles) {
            expect(c.radius * 2, inInclusiveRange(70, 78), reason: '$pair');
          }
        }
        for (var i = 0; i < peak.length; i++) {
          // The same circle: it starts where the peak left it.
          expect(
            (samples.first[i].center - peak[i].center).distance,
            closeTo(0, 0.01),
          );
          for (var s = 1; s < samples.length; s++) {
            expect(
              samples[s][i].center.dy,
              lessThanOrEqualTo(samples[s - 1][i].center.dy),
            );
            expect(
              samples[s][i].center.dx,
              closeTo(samples.first[i].center.dx, 0.01),
            );
          }
          expect(
            samples.first[i].center.dy - samples.last[i].center.dy,
            inInclusiveRange(7, 11),
          );
        }
      }
    });
  });

  test('none has no circles', () {
    for (final s in spreads) {
      expect(
        dustCircles(DustPhase.none, s, coverHeight: 60, coverCrane: true),
        isEmpty,
      );
    }
  });

  test('the same arguments give equal circles', () {
    for (final phase in DustPhase.values) {
      for (final s in spreads) {
        List<DustCircle> build() =>
            dustCircles(phase, s, coverHeight: 92, coverCrane: true);
        expect(build(), build(), reason: '$phase $s');
        expect(Object.hashAll(build()), Object.hashAll(build()));
      }
    }
  });

  group('component', () {
    testWidgets('2.4 draws the circles of its stages over the plot', (
      tester,
    ) async {
      final dust = await mountDust(tester);
      final center = tileToWorld(const Point(8.0, 8.0));
      expect(dust.position, Vector2(center.x, center.y));
      final height = dustCoverHeight(
        BuildingStage.upperFloors,
        BuildingStage.roofAndGlass,
      );
      expect(dust.coverHeight, height);
      expect(dust.coverCrane, isTrue);

      // Every phase, so no frame of the previous one is left behind.
      for (final (phase, spread, opacity) in [
        (DustPhase.rising, 0.5, 0.95),
        (DustPhase.peak, 0.5, 0.94),
        (DustPhase.fading, 0.25, 0.24),
      ]) {
        dust.apply(phase, spread, opacity);
        final calls = callsOf(dust.render);
        final circles = dustCircles(
          phase,
          spread,
          coverHeight: height,
          coverCrane: true,
        );
        expect(calls, hasLength(circles.length));
        for (var i = 0; i < circles.length; i++) {
          final call = calls[i], circle = circles[i];
          expect(call.method, #drawCircle);
          expect(call.bounds!.center.dx, closeTo(circle.center.dx, 0.01));
          expect(call.bounds!.center.dy, closeTo(circle.center.dy, 0.01));
          expect(call.bounds!.width / 2, closeTo(circle.radius, 0.01));
          expect(rgb(call.paint!.color), rgb(circle.color));
          expect(call.color >>> 24, closeTo((opacity * 255).round(), 1));
        }
      }
    });

    testWidgets('draws nothing without dust or at opacity 0', (tester) async {
      final dust = await mountDust(tester);
      expect(callsOf(dust.render), isEmpty);
      dust.apply(DustPhase.peak, 0.5, 0);
      expect(callsOf(dust.render), isEmpty);
      dust.apply(DustPhase.peak, 0.5, 0.94);
      expect(callsOf(dust.render), isNotEmpty);
      dust.apply(DustPhase.none, 0, 0.94);
      expect(callsOf(dust.render), isEmpty);
    });

    testWidgets('two equal clouds draw the same', (tester) async {
      final a = await mountDust(tester);
      final b = await mountDust(tester);
      for (final phase in DustPhase.values) {
        a.apply(phase, 0.3, 0.5);
        b.apply(phase, 0.3, 0.5);
        expectSameCalls(callsOf(a.render), callsOf(b.render));
      }
    });

    testWidgets('palette: dust tones only, fill only', (tester) async {
      final dust = await mountDust(tester);
      for (final phase in [
        DustPhase.rising,
        DustPhase.peak,
        DustPhase.fading,
      ]) {
        dust.apply(phase, 0.5, 0.9);
        final calls = callsOf(dust.render);
        expect(calls, isNotEmpty);
        for (final c in calls) {
          expect(dustTones, contains(rgb(c.paint!.color)));
          expect(c.paint!.style, PaintingStyle.fill);
        }
      }
    });
  });

  group('tokens', () {
    test('dust tokens are aliases with the design system values', () {
      expect(SceneColors.dustLight, SceneColors.cream);
      expect(SceneColors.dustLightAlt, SceneColors.fenceShadow);
      expect(SceneColors.dustShadow, SceneColors.soilStripe);
      expect(SceneColors.dustShadowAlt, SceneColors.soil);

      expect(SceneColors.dustLight, const Color(0xFFFFF8EE));
      expect(SceneColors.dustLightAlt, const Color(0xFFEBD9BE));
      expect(SceneColors.dustShadow, const Color(0xFFDEC297));
      expect(SceneColors.dustShadowAlt, const Color(0xFFE6CDA4));
    });

    test('dust tokens do not repeat their literal', () {
      final lines = File('lib/game/terrain/scene_colors.dart')
          .readAsLinesSync();
      for (final literal in ['0xFFEBD9BE', '0xFFDEC297', '0xFFE6CDA4']) {
        expect(
          lines.where((l) => l.contains(literal)),
          hasLength(1),
          reason: literal,
        );
      }
    });
  });
}
