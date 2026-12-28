import 'package:ds_tokens/ds_tokens.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'dev_tools_texts.dart';

/// The options of the dev tools menu.
enum DevTool { advanceDay, reset }

/// Dev tools menu, top right inside the safe area: "Avanzar un día" and
/// "Reiniciar". Only mounted in debug builds (see CityApp.showDevTools).
class DevToolsButton extends StatelessWidget {
  const DevToolsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.s8),
          // The CityApp Stack has no Material. The Material 3 IconButton
          // brings its own, but a Material 2 one asserts on it; transparency
          // paints nothing.
          child: Material(
            type: MaterialType.transparency,
            child: PopupMenuButton<DevTool>(
              // `icon:` (not `child:`) builds a 48 x 48 IconButton.
              icon: const Icon(LucideIcons.wrench, size: DsSize.s20),
              tooltip: devToolsLabel,
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: DevTool.advanceDay,
                  child: Text(advanceDayLabel),
                ),
                PopupMenuItem(value: DevTool.reset, child: Text(resetLabel)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
