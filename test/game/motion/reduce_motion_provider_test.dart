import 'package:ciudad_de_habitos/game/motion/reduce_motion_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer.test());

  test('starts off', () {
    expect(container.read(reduceMotionProvider), isFalse);
  });

  test('set(true) turns it on and notifies once; a second set(true) does '
      'not notify again', () {
    final notified = <bool>[];
    container.listen<bool>(
      reduceMotionProvider,
      (_, next) => notified.add(next),
    );

    container.read(reduceMotionProvider.notifier).set(true);

    expect(container.read(reduceMotionProvider), isTrue);
    expect(notified, [true]);

    container.read(reduceMotionProvider.notifier).set(true);

    expect(notified, [true]);
  });
}
