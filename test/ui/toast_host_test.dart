import 'package:ciudad_de_habitos/ui/app_theme.dart';
import 'package:ciudad_de_habitos/ui/toast_host.dart';
import 'package:ciudad_de_habitos/ui/toast_provider.dart';
import 'package:ds_tokens/ds_tokens.dart';
import 'package:ds_ui/ds_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'test_text_theme.dart';

const _error = ToastMessage(
  title: 'No pudimos guardar los cambios.',
  description: 'Probá de nuevo en un rato.',
);

final _toast = find.byType(DsToast);

void main() {
  group('ToastHost', () {
    late int taps;

    /// Mounts [ToastHost] over a full-screen background that counts taps.
    Future<void> pumpHost(
      WidgetTester tester,
      ProviderContainer container,
    ) async {
      taps = 0;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: buildAppTheme(textTheme: testTextTheme),
            home: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => taps++,
                  ),
                ),
                const ToastHost(),
              ],
            ),
          ),
        ),
      );
    }

    void show(ProviderContainer container, ToastMessage message) =>
        container.read(toastProvider.notifier).show(message);

    testWidgets('4.2: shows a danger DsToast with the message, no actions', (
      tester,
    ) async {
      final container = ProviderContainer.test();
      await pumpHost(tester, container);

      show(container, _error);
      await tester.pump();

      expect(_toast, findsOneWidget);
      final toast = tester.widget<DsToast>(_toast);
      expect(toast.type, DsToastType.danger);
      expect(toast.appearance, DsToastAppearance.defaultAppearance);
      expect(toast.title, _error.title);
      expect(toast.description, _error.description);
      expect(toast.actions, isEmpty);
      expect((toast.icon! as Icon).icon, LucideIcons.circleX);
      expect(find.text(_error.title), findsOneWidget);
      expect(find.text(_error.description), findsOneWidget);
      expect(
        find.descendant(of: _toast, matching: find.byType(DsButton)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('4.2: the texts have no fallback underline', (tester) async {
      final container = ProviderContainer.test();
      await pumpHost(tester, container);

      show(container, _error);
      await tester.pump();

      for (final text in [_error.title, _error.description]) {
        final decoration = tester
            .widget<RichText>(
              find.descendant(
                of: find.text(text),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style
            ?.decoration;
        expect(
          decoration == null || decoration == TextDecoration.none,
          isTrue,
          reason: 'no fallback underline on "$text", got $decoration',
        );
      }
    });

    testWidgets('4.2: sits at the bottom center inside the safe area', (
      tester,
    ) async {
      tester.view.padding = const FakeViewPadding(bottom: 102);
      addTearDown(tester.view.reset);
      final container = ProviderContainer.test();
      await pumpHost(tester, container);

      show(container, _error);
      await tester.pump();

      final screen = tester.getSize(find.byType(Stack).first);
      final rect = tester.getRect(_toast);
      expect(
        rect.bottom,
        moreOrLessEquals(screen.height - 34 - DsSpacing.s16, epsilon: 0.5),
      );
      expect(rect.center.dx, moreOrLessEquals(screen.width / 2, epsilon: 0.5));
      expect(rect.left, greaterThanOrEqualTo(DsSpacing.s16 - 0.5));
      expect(rect.right, lessThanOrEqualTo(screen.width - DsSpacing.s16 + 0.5));
    });

    testWidgets('4.2: shows nothing without a message or after 4 s', (
      tester,
    ) async {
      final container = ProviderContainer.test();
      await pumpHost(tester, container);
      expect(_toast, findsNothing);

      show(container, _error);
      await tester.pump();
      expect(_toast, findsOneWidget);

      await tester.pump(ToastNotifier.visibleFor);
      expect(container.read(toastProvider), isNull);
      expect(_toast, findsNothing);
    });

    testWidgets('4.2: one notice at a time, the latest one', (tester) async {
      final container = ProviderContainer.test();
      await pumpHost(tester, container);

      show(container, _error);
      await tester.pump();
      const second = ToastMessage(title: 'Otro título', description: 'Otra.');
      show(container, second);
      await tester.pump();

      expect(_toast, findsOneWidget);
      final toast = tester.widget<DsToast>(_toast);
      expect(toast.title, second.title);
      expect(toast.description, second.description);
    });

    testWidgets('design: taps outside the notice reach what is below', (
      tester,
    ) async {
      final container = ProviderContainer.test();
      await pumpHost(tester, container);
      // Screen center, far above the notice.
      final width =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      final above = Offset(width / 2, 100);

      await tester.tapAt(above);
      expect(taps, 1);

      show(container, _error);
      await tester.pump();
      await tester.tapAt(above);
      expect(taps, 2);
    });
  });
}
