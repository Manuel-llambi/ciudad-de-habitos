import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../game/motion/reduce_motion_provider.dart';

/// Publishes the system "reduce motion" setting
/// ([MediaQuery.disableAnimationsOf]) to [reduceMotionProvider], so the
/// scene can read it. Draws nothing of its own: [build] returns [child]
/// as is.
///
/// Must sit below a [ProviderScope] and a [MediaQuery].
class ReduceMotionSync extends ConsumerStatefulWidget {
  const ReduceMotionSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ReduceMotionSync> createState() => _ReduceMotionSyncState();
}

class _ReduceMotionSyncState extends ConsumerState<ReduceMotionSync> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Subscribes to this one MediaQuery field only.
    final value = MediaQuery.disableAnimationsOf(context);
    // Riverpod does not allow changing a provider while the tree is
    // building, so the value is published at the end of this frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(reduceMotionProvider.notifier).set(value);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
