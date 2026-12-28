import 'package:flame_riverpod/flame_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../game/city_game.dart';
import '../game/habit/today_provider.dart';
import 'app_theme.dart';
import 'bottom_panel.dart';
import 'building_badge_layer.dart';
import 'dev_tools_button.dart';
import 'reduce_motion_sync.dart';
import 'toast_host.dart';

/// Set to true only while measuring fps on a device (criterion 6.1).
const bool showPerfOverlay = false;

/// Root widget: the city scene fills the whole screen, the building badge
/// floats over the scene, the dev tools button (debug builds only) sits
/// top right above the badge, and the bottom panel (plot card or habit form)
/// sits on top of all of them, at the bottom. The error toast floats above the
/// panel. Neither the badge layer nor the toast host has a background, so
/// taps outside the badge and the toast still reach the scene. When the app
/// comes back to the foreground it reads the clock again, so a day that
/// changed while it was asleep shows up at once. The scene sits inside a
/// [ReduceMotionSync], which tells it whether the system asks to reduce
/// motion.
///
/// Must sit below a [ProviderScope].
class CityApp extends ConsumerStatefulWidget {
  const CityApp({super.key, this.textTheme, this.showDevTools = kDebugMode});

  /// Overrides the app font; tests pass a local one to avoid the network.
  /// Null in production, so the theme uses Nunito.
  final TextTheme? textTheme;

  /// Mounts the dev tools button; on only in debug builds. Tests pass it by
  /// hand because kDebugMode cannot change inside a test.
  final bool showDevTools;

  @override
  ConsumerState<CityApp> createState() => _CityAppState();
}

class _CityAppState extends ConsumerState<CityApp> {
  // Created once so rebuilds (e.g. hot reload) keep the camera where it is.
  final CityGame _game = CityGame();
  // RiverpodGameMixin reaches the widget state through this key.
  final GlobalKey<RiverpodAwareGameWidgetState<CityGame>> _gameKey =
      GlobalKey();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The midnight Timer may not run while the app sleeps (3.3).
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(todayProvider.notifier).refresh(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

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
        ReduceMotionSync(
          child: RiverpodAwareGameWidget(key: _gameKey, game: _game),
        ),
        const Positioned.fill(child: BuildingBadgeLayer()),
        if (widget.showDevTools) const DevToolsButton(),
        const Align(alignment: Alignment.bottomCenter, child: BottomPanel()),
        const ToastHost(),
      ],
    ),
  );
}
