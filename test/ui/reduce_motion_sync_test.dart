import 'package:ciudad_de_habitos/game/motion/reduce_motion_provider.dart';
import 'package:ciudad_de_habitos/ui/reduce_motion_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _childKey = Key('child');
const _child = SizedBox(key: _childKey);

/// Mounts [ReduceMotionSync] under a [MediaQuery] that reports
/// [disableAnimations]. Pumping again with another value rebuilds the same
/// tree, so the sync widget keeps its state.
Future<void> pumpSync(WidgetTester tester, {required bool disableAnimations}) =>
    tester.pumpWidget(
      ProviderScope(
        child: MediaQuery(
          data: MediaQueryData(disableAnimations: disableAnimations),
          child: const ReduceMotionSync(child: _child),
        ),
      ),
    );

bool reduceMotionOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(ReduceMotionSync)))
        .read(reduceMotionProvider);

void main() {
  testWidgets('8.1 publishes the system setting at the end of the frame', (
    tester,
  ) async {
    await pumpSync(tester, disableAnimations: true);
    expect(tester.takeException(), isNull);
    expect(reduceMotionOf(tester), isTrue);

    await pumpSync(tester, disableAnimations: false);
    expect(tester.takeException(), isNull);
    expect(reduceMotionOf(tester), isFalse);

    await pumpSync(tester, disableAnimations: true);
    expect(tester.takeException(), isNull);
    expect(reduceMotionOf(tester), isTrue);
  });

  testWidgets('draws nothing of its own: its only child is the given one', (
    tester,
  ) async {
    await pumpSync(tester, disableAnimations: false);

    final children = <Element>[];
    tester.element(find.byType(ReduceMotionSync)).visitChildren(children.add);
    expect(children, hasLength(1));
    expect(identical(children.single.widget, _child), isTrue);
    expect(
      find.descendant(
        of: find.byType(ReduceMotionSync),
        matching: find.byType(SizedBox),
      ),
      findsOneWidget,
    );
  });
}
