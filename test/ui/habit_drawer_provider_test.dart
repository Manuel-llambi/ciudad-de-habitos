import 'package:ciudad_de_habitos/ui/habit_drawer_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('habitDrawerProvider', () {
    late ProviderContainer container;

    setUp(() => container = ProviderContainer.test());

    test('a new container starts folded, even if another one was expanded', () {
      container.read(habitDrawerProvider.notifier).expand();
      expect(container.read(habitDrawerProvider), isTrue);

      final reopened = ProviderContainer.test();

      expect(reopened.read(habitDrawerProvider), isFalse);
    });

    test('toggle goes from folded to expanded and back', () {
      final notifier = container.read(habitDrawerProvider.notifier);

      notifier.toggle();
      expect(container.read(habitDrawerProvider), isTrue);

      notifier.toggle();
      expect(container.read(habitDrawerProvider), isFalse);
    });

    test('expand leaves it expanded, from folded and from expanded', () {
      final notifier = container.read(habitDrawerProvider.notifier);

      notifier.expand();
      expect(container.read(habitDrawerProvider), isTrue);

      notifier.expand();
      expect(container.read(habitDrawerProvider), isTrue);
    });

    test('collapse leaves it folded, from expanded and from folded', () {
      final notifier = container.read(habitDrawerProvider.notifier);
      notifier.expand();

      notifier.collapse();
      expect(container.read(habitDrawerProvider), isFalse);

      notifier.collapse();
      expect(container.read(habitDrawerProvider), isFalse);
    });

    test('expand when expanded and collapse when folded do not notify', () {
      final notified = <bool>[];
      container.listen<bool>(
        habitDrawerProvider,
        (_, next) => notified.add(next),
      );
      final notifier = container.read(habitDrawerProvider.notifier);

      notifier.collapse();
      expect(notified, isEmpty);

      notifier.expand();
      expect(notified, [true]);

      notifier.expand();
      expect(notified, [true]);

      notifier.collapse();
      expect(notified, [true, false]);
    });
  });
}
