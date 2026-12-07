import 'dart:ui';

import 'package:flame/components.dart';

import '../iso/iso_projection.dart';
import '../scatter/decor.dart';
import '../scatter/scatter.dart';
import 'decor_pictures.dart';

/// One decor element in the world, drawn in depth order so that
/// elements in front cover the ones behind (and, later, the building).
class DecorComponent extends PositionComponent {
  DecorComponent(this.decor, this._pictures)
    : super(
        position: _worldPosition(decor),
        priority: depthPriority(decor.tile),
      );

  final Decor decor;
  final DecorPictures _pictures;

  @override
  void render(Canvas canvas) => canvas.drawPicture(_pictures[decor.kind]);

  static Vector2 _worldPosition(Decor decor) {
    final p = tileToWorld(decor.tile);
    return Vector2(p.x, p.y);
  }
}
