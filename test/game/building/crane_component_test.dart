import 'dart:math' as math;
import 'dart:ui';

import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/game/building/crane_component.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'stages/spy_canvas.dart';

/// Bounds of the crane drawing with the jib at [degrees].
List<Rect> craneBounds(double degrees) {
  final tower = SpyCanvas();
  paintCraneTower(tower);
  return [...tower.shapes.map((s) => s.bounds!), ...jibBounds(degrees)];
}

/// Bounds of [paintCraneJib] rotated [degrees] (Flame's clockwise angle)
/// around its origin and moved to [craneJibPivot].
List<Rect> jibBounds(double degrees) {
  final jib = SpyCanvas();
  paintCraneJib(jib);
  final a = degrees * math.pi / 180;
  Offset turn(Offset p) =>
      Offset(
        p.dx * math.cos(a) - p.dy * math.sin(a),
        p.dx * math.sin(a) + p.dy * math.cos(a),
      ) +
      craneJibPivot;
  return [
    for (final s in jib.shapes)
      Rect.fromPoints(
        turn(s.bounds!.topLeft),
        turn(s.bounds!.bottomRight),
      ).expandToInclude(
        Rect.fromPoints(turn(s.bounds!.topRight), turn(s.bounds!.bottomLeft)),
      ),
  ];
}

void main() {
  test('crane tokens match the design system', () {
    expect(SceneColors.craneLight, const Color(0xFFFFD45E));
    expect(SceneColors.crane, const Color(0xFFFFC83D));
    expect(SceneColors.crane, SceneColors.yellow);
    expect(SceneColors.craneShadow, const Color(0xFFE0A820));
    expect(SceneColors.counterweightLight, const Color(0xFF8A7F73));
    expect(SceneColors.counterweightShadow, const Color(0xFF554C43));
  });

  test('palette: crane material only, fill only', () {
    final allowed = {
      SceneColors.craneLight,
      SceneColors.crane,
      SceneColors.craneShadow,
      SceneColors.counterweightLight,
      SceneColors.counterweightShadow,
    }.map(argb).toSet();
    final tower = SpyCanvas();
    paintCraneTower(tower);
    final jib = SpyCanvas();
    paintCraneJib(jib);
    for (final s in [...tower.shapes, ...jib.shapes]) {
      expect(allowed, contains(s.color));
      expect(s.paint!.style, PaintingStyle.fill);
    }
    final towerColors = tower.shapes.map((s) => s.color).toSet();
    expect(towerColors, contains(argb(SceneColors.craneLight)));
    expect(towerColors, contains(argb(SceneColors.craneShadow)));
    expect(
      jib.shapes.any(
        (s) =>
            s.color == argb(SceneColors.counterweightLight) ||
            s.color == argb(SceneColors.counterweightShadow),
      ),
      isTrue,
    );
  });

  test('6.3 the tower stands behind and right of the footprint', () {
    final tower = SpyCanvas();
    paintCraneTower(tower);
    final b = tower.shapes
        .map((s) => s.bounds!)
        .reduce((a, b) => a.expandToInclude(b));
    final foot = Offset(b.center.dx, b.bottom);
    expect(insideDiamond(foot), isTrue);
    expect(foot.dx, greaterThan(41.6));
    final v = ((foot.dy + 32) / 16 - foot.dx / 32) / 2;
    expect(v, lessThan(0.2));
    expect(craneJibPivot.dx, inInclusiveRange(b.left, b.right));
    expect(craneJibPivot.dy, inInclusiveRange(b.top - 0.01, b.top + 8));
  });

  test('1.3 fits the framing at 0 and 12 degrees, inside craneExtent', () {
    for (final degrees in [0.0, 12.0]) {
      for (final b in craneBounds(degrees)) {
        expect(b.top, greaterThanOrEqualTo(-136), reason: '$degrees $b');
        expect(b.bottom, lessThanOrEqualTo(34), reason: '$degrees $b');
        expect(b.left, greaterThanOrEqualTo(-64), reason: '$degrees $b');
        expect(b.right, lessThanOrEqualTo(64), reason: '$degrees $b');
        expect(rectContains(craneExtent, b, 0.01), isTrue, reason: '$b');
      }
    }
    expect(craneExtent.top, greaterThanOrEqualTo(-136));
    expect(craneExtent.bottom, lessThanOrEqualTo(34));
    expect(craneExtent.left, greaterThanOrEqualTo(-64));
    expect(craneExtent.right, lessThanOrEqualTo(64));
  });

  test('the left jib tip goes up when it turns', () {
    final flat = jibBounds(0).reduce((a, b) => a.expandToInclude(b));
    final turned = jibBounds(12).reduce((a, b) => a.expandToInclude(b));
    expect(turned.top, lessThan(flat.top));
  });

  test('6.3 stageHasCrane: structure and the floors in progress', () {
    const withCrane = {
      BuildingStage.structure,
      BuildingStage.lowerFloors,
      BuildingStage.upperFloors,
    };
    for (final stage in [null, ...BuildingStage.values]) {
      expect(stageHasCrane(stage), withCrane.contains(stage), reason: '$stage');
    }
  });

  testWidgets('6.4 (support) the jib turns around the pivot, not the tower', (
    tester,
  ) async {
    final game = FlameGame();
    await tester.pumpWidget(GameWidget(game: game));
    await tester.runAsync(() => game.loaded);
    final crane = CraneComponent();
    game.add(crane);
    await tester.runAsync(game.ready);

    expect(crane.position, Vector2.zero());
    expect(crane.jib.position, Vector2(craneJibPivot.dx, craneJibPivot.dy));
    final pivot = crane.jib.absolutePositionOf(Vector2.zero());
    crane.setBoomAngle(12);
    expect(crane.jib.angle, closeTo(12 * math.pi / 180, 1e-9));
    expect(crane.angle, 0);
    final after = crane.jib.absolutePositionOf(Vector2.zero());
    expect(after.x, closeTo(pivot.x, 1e-9));
    expect(after.y, closeTo(pivot.y, 1e-9));
    crane.setBoomAngle(0);
    expect(crane.jib.angle, 0);
  });
}
