import 'dart:ui';

import 'package:ciudad_de_habitos/game/scatter/decor.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_painters.dart';
import 'package:ciudad_de_habitos/game/terrain/scene_colors.dart';
import 'package:flutter_test/flutter_test.dart';

/// A canvas that only records the paints it receives.
class SpyCanvas implements Canvas {
  final paints = <Paint>[];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    paints.addAll(invocation.positionalArguments.whereType<Paint>());
    return null;
  }
}

/// Every scene token a decor element may use, as 32-bit ARGB values.
final decorTokens = {
  SceneColors.treeLight,
  SceneColors.tree,
  SceneColors.treeShadow,
  SceneColors.pine,
  SceneColors.pineLight,
  SceneColors.pineShadow,
  SceneColors.cherry,
  SceneColors.cherryLight,
  SceneColors.cherryShadow,
  SceneColors.trunk,
  SceneColors.trunkShadow,
  SceneColors.rock,
  SceneColors.rockLight,
  SceneColors.rockHighlight,
  SceneColors.orange,
  SceneColors.yellow,
  SceneColors.coral,
  SceneColors.cream,
  SceneColors.contactShadow,
}.map((c) => c.toARGB32()).toSet();

void main() {
  for (final kind in DecorKind.values) {
    group('$kind', () {
      test('paints on a real canvas without throwing', () {
        final recorder = PictureRecorder();
        paintDecor(Canvas(recorder), kind);
        recorder.endRecording().dispose();
      });

      test('uses only scene tokens, fills only, with a contact shadow', () {
        final canvas = SpyCanvas();
        paintDecor(canvas, kind);

        expect(canvas.paints, isNotEmpty);
        for (final paint in canvas.paints) {
          expect(
            decorTokens,
            contains(paint.color.toARGB32()),
            reason: '${paint.color}',
          );
          expect(paint.style, PaintingStyle.fill);
        }
        expect(
          canvas.paints.map((p) => p.color.toARGB32()),
          contains(SceneColors.contactShadow.toARGB32()),
        );
      });
    });
  }

  group('trunk reaches the crown', () {
    const crownCenterHeight = {
      DecorKind.roundTree: 17,
      DecorKind.cherry: 17,
      DecorKind.bigTree: 20,
      DecorKind.pine: 20,
    };

    for (final MapEntry(key: kind, value: height)
        in crownCenterHeight.entries) {
      test('$kind has no gap between trunk and crown', () async {
        final recorder = PictureRecorder();
        final canvas = Canvas(recorder)..translate(32, 48);
        paintDecor(canvas, kind);
        final picture = recorder.endRecording();
        final image = await picture.toImage(64, 64);
        final bytes = (await image.toByteData(
          format: ImageByteFormat.rawRgba,
        ))!;

        for (var y = -3; y >= -height; y--) {
          final alpha = bytes.getUint8(((48 + y) * 64 + 32) * 4 + 3);
          expect(alpha, 255, reason: '$kind: gap at row $y');
        }
        image.dispose();
        picture.dispose();
      });
    }

    test('the trunk is drawn before the crown', () {
      final trunk = SceneColors.trunk.toARGB32();
      final crowns = {
        DecorKind.roundTree: [
          SceneColors.treeShadow,
          SceneColors.tree,
          SceneColors.treeLight,
        ],
        DecorKind.bigTree: [
          SceneColors.treeShadow,
          SceneColors.tree,
          SceneColors.treeLight,
        ],
        DecorKind.cherry: [
          SceneColors.cherryShadow,
          SceneColors.cherry,
          SceneColors.cherryLight,
        ],
      };
      for (final MapEntry(key: kind, value: crown) in crowns.entries) {
        final canvas = SpyCanvas();
        paintDecor(canvas, kind);
        final colors = canvas.paints.map((p) => p.color.toARGB32()).toList();
        final crownValues = crown.map((c) => c.toARGB32()).toSet();

        expect(
          colors.indexOf(trunk),
          lessThan(colors.indexWhere(crownValues.contains)),
          reason: '$kind',
        );
      }
    });
  });

  test('scene tokens match the design system', () {
    expect(SceneColors.treeLight, const Color(0xFF7CC672));
    expect(SceneColors.tree, const Color(0xFF5FAE5C));
    expect(SceneColors.treeShadow, const Color(0xFF3F8C4A));
    expect(SceneColors.pine, const Color(0xFF4C9F78));
    expect(SceneColors.pineLight, const Color(0xFF6DBB93));
    expect(SceneColors.pineShadow, const Color(0xFF357C5B));
    expect(SceneColors.cherry, const Color(0xFFFFB48A));
    expect(SceneColors.cherryLight, const Color(0xFFFFD2B5));
    expect(SceneColors.cherryShadow, const Color(0xFFF08F66));
    expect(SceneColors.trunk, const Color(0xFF8A5A3B));
    expect(SceneColors.trunkShadow, const Color(0xFF6E4630));
    expect(SceneColors.rock, const Color(0xFFB5AA9C));
    expect(SceneColors.rockLight, const Color(0xFFCFC5B8));
    expect(SceneColors.rockHighlight, const Color(0xFFE3DACD));
    expect(SceneColors.orange, const Color(0xFFFF8A2B));
    expect(SceneColors.yellow, const Color(0xFFFFC83D));
    expect(SceneColors.coral, const Color(0xFFD6452F));
    expect(SceneColors.cream, const Color(0xFFFFF8EE));
    expect(SceneColors.contactShadow, const Color(0x212B2520));
  });
}
