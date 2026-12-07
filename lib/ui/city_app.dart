import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../game/city_game.dart';

/// Set to true only while measuring fps on a device (criterion 6.1).
const bool showPerfOverlay = false;

/// Root widget: the city scene fills the whole screen.
class CityApp extends StatefulWidget {
  const CityApp({super.key});

  @override
  State<CityApp> createState() => _CityAppState();
}

class _CityAppState extends State<CityApp> {
  // Created once so rebuilds (e.g. hot reload) keep the camera where it is.
  final CityGame _game = CityGame();

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    showPerformanceOverlay: showPerfOverlay,
    home: GameWidget(game: _game),
  );
}
