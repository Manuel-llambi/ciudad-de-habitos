import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../../terrain/scene_colors.dart';
import '../stages/stage_shapes.dart';
import 'worker_timeline.dart';

/// Size of the worker figure relative to the reference drawing
/// (`sources/animacion/ObrerosCaminando.html`): one base unit is
/// [workerScale] px.
const workerScale = 1.35;

/// One worker standing on [feet] plus `frame.bob` px, facing
/// `frame.facing`.
///
/// [WorkerPose.walk] and [WorkerPose.hammerDown] share the arm-down drawing
/// (reference pose "a"): no hammer is drawn. [WorkerPose.hammerUp] is
/// reference pose "b": the body (not the floor shadow) rises 1.1 base units
/// and the right arm is raised as a round-capped line holding the hammer.
///
/// Every shape is computed from `feet + (0; frame.bob)` in base units times
/// [workerScale]; `frame.position` is not used (the caller places the feet).
/// The bob is in screen px and lifts the whole figure, floor shadow
/// included. Facing left mirrors the whole drawing (shadow, hammer and clips
/// included) about the vertical through the feet; the mirrored coordinates
/// are computed here, without canvas transforms, so recorded bounds are the
/// drawn ones. The shadow halves are clipped at a vertical line, between
/// save and restore.
void paintWorker(Canvas canvas, Offset feet, WorkerFrame frame) {
  final armUp = frame.pose == WorkerPose.hammerUp;
  final lift = armUp ? -1.1 : 0.0;
  final base = feet + Offset(0, frame.bob);
  final mirrored = frame.facing == WorkerFacing.left;

  /// [r], drawn facing right, as it is drawn facing `frame.facing`.
  Rect facing(Rect r) => mirrored
      ? Rect.fromLTRB(
          2 * base.dx - r.right,
          r.top,
          2 * base.dx - r.left,
          r.bottom,
        )
      : r;

  /// A body point facing right, lifted with the pose.
  Offset right(double x, double y) => base + Offset(x, y + lift) * workerScale;

  /// A body point, lifted with the pose and facing `frame.facing`.
  Offset at(double x, double y) {
    final p = right(x, y);
    return mirrored ? Offset(2 * base.dx - p.dx, p.dy) : p;
  }

  Rect box(double x, double y, double w, double h) =>
      facing(right(x, y) & Size(w, h) * workerScale);
  RRect rounded(double x, double y, double w, double h, double r) =>
      RRect.fromRectAndRadius(
        box(x, y, w, h),
        Radius.circular(r * workerScale),
      );

  /// Paints [draw] only where x (base units, facing right) is between
  /// [fromX] and [toX]; mirrored with the figure.
  void clipped(double fromX, double toX, void Function() draw) {
    canvas
      ..save()
      ..clipRect(
        facing(
          Rect.fromLTRB(
            right(fromX, 0).dx,
            right(0, -40).dy,
            right(toX, 0).dx,
            right(0, 20).dy,
          ),
        ),
      );
    draw();
    canvas.restore();
  }

  /// Paints [draw] only where x (base units) is right of [fromX].
  void rightOf(double fromX, void Function() draw) => clipped(fromX, 30, draw);

  /// Paints [draw] only where x (base units) is left of [toX].
  void leftOf(double toX, void Function() draw) => clipped(-30, toX, draw);

  // Floor shadow, under everything; it does not rise with hammerUp, but it
  // bobs with the figure.
  canvas.drawOval(
    facing(
      Rect.fromCenter(
        center: base + const Offset(1.4, 0.2) * workerScale,
        width: 2 * 4.4 * workerScale,
        height: 2 * 1.5 * workerScale,
      ),
    ),
    fill(SceneColors.workerShadow),
  );

  // Legs: left light, right in shadow.
  canvas
    ..drawRRect(rounded(-2.6, -3.6, 2.4, 3.6, 1), fill(SceneColors.workerPants))
    ..drawRRect(
      rounded(0.2, -3.6, 2.4, 3.6, 1),
      fill(SceneColors.workerPantsShadow),
    );

  // Left arm down, in light.
  canvas.drawRRect(
    rounded(-4.7, -6.6, 1.8, 3.4, 0.9),
    fill(SceneColors.workerSkinLight),
  );
  if (armUp) {
    // Right arm raised, in shadow, holding the hammer; its round end goes
    // under the vest drawn next.
    canvas
      ..drawLine(
        at(3.2, -6.0),
        at(5.0, -10.6),
        _stroke(SceneColors.workerSkinShadow, 1.8),
      )
      ..drawLine(
        at(5.0, -10.4),
        at(5.4, -15.0),
        _stroke(SceneColors.workerHammerHandle, 1.1),
      )
      ..drawRRect(
        rounded(3.6, -16.6, 3.6, 2.0, 0.5),
        fill(SceneColors.workerHammerHead),
      )
      ..drawRRect(
        rounded(5.4, -16.6, 1.8, 2.0, 0.5),
        fill(SceneColors.workerHammerHeadShadow),
      );
  } else {
    // Right arm down, in shadow.
    canvas.drawRRect(
      rounded(2.9, -6.6, 1.8, 3.4, 0.9),
      fill(SceneColors.workerSkinShadow),
    );
  }

  // Vest, with its right half in shadow.
  final vest = rounded(-3.2, -7.0, 6.4, 3.9, 1.5);
  canvas.drawRRect(vest, fill(SceneColors.orange));
  rightOf(0, () => canvas.drawRRect(vest, fill(SceneColors.workerVestShadow)));

  // Reflective stripe, with its right half in shadow.
  final stripe = box(-3.2, -5.5, 6.4, 0.8);
  canvas.drawRect(stripe, fill(SceneColors.cream));
  rightOf(
    0,
    () => canvas.drawRect(stripe, fill(SceneColors.workerStripeShadow)),
  );

  // Head, with its right half in shadow, and the eyes.
  final headCenter = at(0, -8.5);
  const headRadius = 1.95 * workerScale;
  canvas.drawCircle(headCenter, headRadius, fill(SceneColors.workerSkinLight));
  rightOf(
    0,
    () => canvas.drawCircle(
      headCenter,
      headRadius,
      fill(SceneColors.workerSkinShadow),
    ),
  );
  canvas
    ..drawCircle(
      at(-0.8, -8.0),
      0.38 * workerScale,
      fill(SceneColors.workerPantsShadow),
    )
    ..drawCircle(
      at(0.9, -8.0),
      0.38 * workerScale,
      fill(SceneColors.workerPantsShadow),
    );

  // Helmet: half an ellipse on y = -9.3, light on the left of x = -0.9,
  // shadow on the right of x = 1.1.
  final helmet = Path()
    ..arcTo(
      Rect.fromCenter(
        center: at(0, -9.3),
        width: 2 * 2.85 * workerScale,
        height: 2 * 2.65 * workerScale,
      ),
      math.pi,
      math.pi,
      true,
    )
    ..close();
  canvas.drawPath(helmet, fill(SceneColors.workerHelmet));
  leftOf(
    -0.9,
    () => canvas.drawPath(helmet, fill(SceneColors.workerHelmetLight)),
  );
  rightOf(
    1.1,
    () => canvas.drawPath(helmet, fill(SceneColors.workerHelmetShadow)),
  );

  // Brim, with its right half in shadow.
  final brim = rounded(-3.4, -9.6, 6.8, 0.9, 0.45);
  canvas.drawRRect(brim, fill(SceneColors.workerHelmetLight));
  rightOf(
    0,
    () => canvas.drawRRect(brim, fill(SceneColors.workerHelmetShadow)),
  );
}

/// Center of the sparkle from the feet of a worker facing right, in screen
/// px (not times [workerScale]); the caller mirrors its x with the facing.
const sparkleOffset = Offset(13, -15);

/// Radius of the sparkle star at scale 1, in px.
const _sparkleRadius = 4.2;

/// The four-point star of the reference (`gpop`), centered at the origin:
/// each point is a cubic with control points at 0.18 and 0.28 of the
/// radius. Symmetric about both axes, so it is never mirrored. Built once.
final Path _sparkleStar = () {
  const r = _sparkleRadius;
  const a = 0.18 * r;
  const b = 0.28 * r;
  return Path()
    ..moveTo(0, -r)
    ..cubicTo(a, -b, b, -a, r, 0)
    ..cubicTo(b, a, a, b, 0, r)
    ..cubicTo(-a, b, -b, a, -r, 0)
    ..cubicTo(-b, -a, -a, -b, 0, -r)
    ..close();
}();

/// The four-point sparkle centered at [center], at [progress] (0..1):
/// scaled about its center and faded by [sparkleLook].
///
/// One filled `drawPath` of a copy of the star already scaled and moved to
/// [center], without canvas transforms, so recorded bounds are the drawn
/// ones.
void paintSparkle(Canvas canvas, Offset center, double progress) {
  final look = sparkleLook(progress);
  final s = look.scale;
  final matrix = Float64List.fromList([
    s, 0, 0, 0, //
    0, s, 0, 0, //
    0, 0, 1, 0, //
    center.dx, center.dy, 0, 1, //
  ]);
  canvas.drawPath(
    _sparkleStar.transform(matrix),
    fill(SceneColors.workerSparkle.withValues(alpha: look.opacity)),
  );
}

/// A round-capped line paint [width] base units wide.
Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width * workerScale
  ..strokeCap = StrokeCap.round;
