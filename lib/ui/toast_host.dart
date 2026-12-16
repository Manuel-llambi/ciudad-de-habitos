import 'package:ds_tokens/ds_tokens.dart';
import 'package:ds_ui/ds_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'toast_provider.dart';

/// Shows the DS danger toast with the message in [toastProvider], at the
/// bottom center inside the safe area; nothing when there is no message.
///
/// The only file of the app that knows the [DsToast] signature. The style is
/// the toast's own; only the icon is chosen here, as the DS asks of the app.
/// None of the wrappers catches taps: outside the toast they reach the scene.
class ToastHost extends ConsumerWidget {
  const ToastHost({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = ref.watch(toastProvider);
    if (message == null) return const SizedBox.shrink();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(
          left: DsSpacing.s16,
          right: DsSpacing.s16,
          bottom: DsSpacing.s16,
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          // A transparent Material around the toast only gives its texts a
          // DefaultTextStyle (no fallback underline) without painting or
          // absorbing taps elsewhere.
          child: Material(
            type: MaterialType.transparency,
            child: DsToast(
              type: DsToastType.danger,
              icon: const Icon(LucideIcons.circleX),
              title: message.title,
              description: message.description,
            ),
          ),
        ),
      ),
    );
  }
}
