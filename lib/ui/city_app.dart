import 'package:flame_riverpod/flame_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../game/city_game.dart';
import 'app_theme.dart';
import 'bottom_panel.dart';
import 'building_badge_layer.dart';

/// Set to true only while measuring fps on a device (criterion 6.1).
const bool showPerfOverlay = false;

/// Root widget: the city scene fills the whole screen, the building badge
/// floats over the scene, and the bottom panel (plot card or habit form)
/// sits on top of both, at the bottom. The badge layer has no background,
/// so taps outside the badge still reach the scene.
///
/// Must sit below a [ProviderScope].
class CityApp extends StatefulWidget {
  const CityApp({super.key, this.textTheme});

  /// Overrides the app font; tests pass a local one to avoid the network.
  /// Null in production, so the theme uses Nunito.
  final TextTheme? textTheme;

  @override
  State<CityApp> createState() => _CityAppState();
}

class _CityAppState extends State<CityApp> {
  // Created once so rebuilds (e.g. hot reload) keep the camera where it is.
  final CityGame _game = CityGame();
  // RiverpodGameMixin reaches the widget state through this key.
  final GlobalKey<RiverpodAwareGameWidgetState<CityGame>> _gameKey =
      GlobalKey();

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    showPerformanceOverlay: showPerfOverlay,
    theme: buildAppTheme(textTheme: widget.textTheme),
    // Spanish Material texts (time picker included). Its time format is
    // always 24 h H:mm, whatever the device 12/24 h setting. The delegates
    // are material_ui's own: the SDK flutter_localizations ones localize
    // package:flutter/material, not these widgets.
    locale: const Locale('es'),
    supportedLocales: const [Locale('es')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Stack(
      children: [
        RiverpodAwareGameWidget(key: _gameKey, game: _game),
        const Positioned.fill(child: BuildingBadgeLayer()),
        const Align(alignment: Alignment.bottomCenter, child: BottomPanel()),
      ],
    ),
  );
}
