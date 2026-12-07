import 'package:ciudad_de_habitos/game/scatter/decor.dart';
import 'package:ciudad_de_habitos/game/terrain/decor_pictures.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('records each kind once and reuses it', () {
    final pictures = DecorPictures();

    expect(
      identical(pictures[DecorKind.pine], pictures[DecorKind.pine]),
      isTrue,
    );
    expect(
      identical(pictures[DecorKind.pine], pictures[DecorKind.rock]),
      isFalse,
    );
    pictures.dispose();
  });

  test('dispose frees every recorded picture', () {
    final pictures = DecorPictures();
    final recorded = [for (final kind in DecorKind.values) pictures[kind]];

    pictures.dispose();

    for (final picture in recorded) {
      expect(picture.debugDisposed, isTrue);
    }
  });
}
