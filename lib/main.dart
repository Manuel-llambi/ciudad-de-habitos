import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/shared_prefs_habit_repository.dart';
import 'ui/app_root.dart';

/// Loads the saved habit before the first frame, so the scene starts
/// already knowing it (no trees that flash and then disappear).
Future<void> main() async {
  // SharedPreferences uses a platform channel before runApp.
  WidgetsFlutterBinding.ensureInitialized();
  final repo = SharedPrefsHabitRepository(
    await SharedPreferences.getInstance(),
  );
  runApp(AppRoot(repository: repo, initialHabit: repo.load()));
}
