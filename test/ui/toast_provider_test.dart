import 'package:ciudad_de_habitos/ui/toast_provider.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('toastProvider', () {
    // Riverpod 3's scheduler uses Timer(Duration.zero, ...); the toast Timer
    // never lasts zero, so only longer timers count as our own.
    Iterable<FakeTimer> ownTimers(FakeAsync async) =>
        async.pendingTimers.where((t) => t.duration > Duration.zero);

    const m = ToastMessage(title: 'Title', description: 'Description');
    const m1 = ToastMessage(title: 'First', description: 'First description');
    const m2 = ToastMessage(title: 'Second', description: 'Second one');

    test('visibleFor is 4 seconds', () {
      expect(ToastNotifier.visibleFor, const Duration(seconds: 4));
    });

    test('4.3: shows the message and hides it after 4 s', () {
      fakeAsync((async) {
        // Container and first read inside the callback so the Timer is fake.
        final container = ProviderContainer.test();
        expect(container.read(toastProvider), isNull);

        container.read(toastProvider.notifier).show(m);
        expect(container.read(toastProvider), same(m));

        async.elapse(const Duration(milliseconds: 3999));
        expect(container.read(toastProvider), same(m));

        async.elapse(const Duration(milliseconds: 1));
        expect(container.read(toastProvider), isNull);
        expect(ownTimers(async), isEmpty);
      });
    });

    test('4.3: a new message replaces the current one and restarts the 4 s',
        () {
      fakeAsync((async) {
        final container = ProviderContainer.test();
        final notifier = container.read(toastProvider.notifier);

        notifier.show(m1);
        async.elapse(const Duration(seconds: 3));
        notifier.show(m2);
        expect(container.read(toastProvider), same(m2));
        expect(ownTimers(async), hasLength(1));

        // 1 s after the first message would have expired.
        async.elapse(const Duration(seconds: 3));
        expect(container.read(toastProvider), same(m2));

        // 4 s after the second message.
        async.elapse(const Duration(seconds: 1));
        expect(container.read(toastProvider), isNull);
      });
    });

    test('leaves no own Timer pending after dispose', () {
      fakeAsync((async) {
        final container = ProviderContainer.test();
        container.read(toastProvider.notifier).show(m);
        expect(ownTimers(async), hasLength(1));

        container.dispose();

        expect(ownTimers(async), isEmpty);
      });
    });
  });
}
