import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/habit.dart';
import '../domain/habit_repository.dart';
import '../game/city_game.dart';
import '../game/habit/habit_providers.dart';
import 'city_app.dart';

/// Restarts the app as on the first launch, with no habit. Overridden by
/// [AppRoot]; reading it anywhere else is a bug.
final appRestartProvider = Provider<VoidCallback>(
  (ref) => throw UnimplementedError('overridden in AppRoot'),
);

/// Root of the app: a [ProviderScope] over [CityApp] that can be rebuilt
/// from scratch. A restart drops the initial habit and changes the scope
/// key, so Flutter builds a new container, a new [CityApp] and a new
/// [CityGame], as on the first launch.
class AppRoot extends StatefulWidget {
  const AppRoot({
    super.key,
    required this.repository,
    required this.initialHabit,
    this.showDevTools = kDebugMode,
    this.textTheme,
  });

  final HabitRepository repository;
  final Habit? initialHabit;
  final bool showDevTools;
  final TextTheme? textTheme; // tests pass a local font, as in CityApp

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  late Habit? _initialHabit = widget.initialHabit;
  int _generation = 0;

  void _restart() => setState(() {
    _initialHabit = null;
    _generation++;
  });

  @override
  Widget build(BuildContext context) => ProviderScope(
    key: ValueKey(_generation),
    overrides: [
      habitRepositoryProvider.overrideWithValue(widget.repository),
      initialHabitProvider.overrideWithValue(_initialHabit),
      appRestartProvider.overrideWithValue(_restart),
    ],
    child: CityApp(
      showDevTools: widget.showDevTools,
      textTheme: widget.textTheme,
    ),
  );
}
