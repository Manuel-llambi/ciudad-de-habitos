# Diseño — Herramientas de prueba

**Estado:** Aprobado (2026-12-28)
**Fecha:** 2026-12-28
**Requisitos:** ./requirements.md

## Resumen

Las herramientas de prueba son un botón chico con una llave inglesa arriba a la derecha (`DevToolsButton`) que abre el menú de Flutter (`PopupMenuButton`) con "Avanzar un día" y "Reiniciar". Solo se monta si `CityApp` recibe `showDevTools: true`, que en la app vale `kDebugMode`; los tests pasan el valor a mano porque `kDebugMode` no se puede cambiar en un test.

- **Avanzar un día** no toca el reloj ni "hoy": corre para atrás un día cada fecha cumplida del hábito (`Habit.shiftedBackOneDay()`, Dart puro). Hoy queda sin cumplir y la casilla se libera. La cantidad de días cumplidos no cambia, así que la etapa no cambia y la escena no reproduce nada. `HabitStore.advanceDay()` publica y guarda con el mismo patrón que `toggleToday()`, y si el guardado falla vuelve atrás; el aviso de error lo muestra `advanceDayOrToast`, como `toggleTodayOrToast` hace con la casilla.
- **Reiniciar** borra el hábito guardado (`HabitRepository.clear()`) y, solo si el borrado salió bien, rearma la app desde cero: un widget nuevo, `AppRoot`, recrea el `ProviderScope` con otra `key` y sin hábito inicial. Así se construyen de nuevo el contenedor de Riverpod, `CityApp` y un `CityGame` nuevo, igual que en la primera apertura. Si el borrado falla, no se rearma nada y aparece el aviso de error.

## Arquitectura

```
main()
  └─ AppRoot(repository, initialHabit, showDevTools: kDebugMode)
       │  restart(): initialHabit = null, generation++ ──► setState
       └─ ProviderScope(key: ValueKey(generation), overrides: [
            habitRepositoryProvider, initialHabitProvider, appRestartProvider ])
            └─ CityApp(showDevTools)
                 └─ Stack: escena · BuildingBadgeLayer · DevToolsButton · BottomPanel · ToastHost

DevToolsButton (PopupMenuButton)
  ├─ "Avanzar un día" ─► advanceDayOrToast(ref) ─► HabitStore.advanceDay()
  │                                                   │  Habit.shiftedBackOneDay()
  │                                                   │  repo.save()
  │                                                   └─ HabitStorageException ─► toastProvider
  └─ "Reiniciar" ──────► resetOrToast(ref) ─► repo.clear()
                                                ├─ ok ─► appRestartProvider() ─► AppRoot.restart
                                                └─ HabitStorageException ─► toastProvider
```

- `lib/domain/`:
  - `Habit.shiftedBackOneDay()` (cambia `habit.dart`).
  - `HabitRepository.clear()` (cambia `habit_repository.dart`).
- `lib/data/`: `SharedPrefsHabitRepository.clear()`.
- `lib/game/habit/`: `HabitStore.advanceDay()` (cambia `habit_providers.dart`).
- `lib/ui/`:
  - `AppRoot` y `appRestartProvider` (archivo nuevo `app_root.dart`).
  - `DevToolsButton` (archivo nuevo `dev_tools_button.dart`).
  - `advanceDayOrToast` y `resetOrToast` (archivo nuevo `dev_tools_actions.dart`).
  - Textos (archivo nuevo `dev_tools_texts.dart`).
  - `saveErrorToast`, el aviso que hoy está escrito dentro de `toggleTodayOrToast` (cambia `habit_toggle.dart`).
  - `CityApp` (cambia: parámetro `showDevTools` y el botón en el `Stack`).
- `lib/main.dart`: monta `AppRoot` en lugar del `ProviderScope`.
- `test/game/habit/fake_habit_repository.dart`: suma `clear()` y su falla.

## Componentes e interfaces

### `Habit.shiftedBackOneDay()` (R2: 2.1–2.6)

- **Responsabilidad:** devolver el mismo hábito con cada fecha cumplida un día calendario antes. Es lo único que hace "Avanzar un día" en el dominio.
- **Interfaz (`lib/domain/habit.dart`):**

```dart
/// This habit with every completed date moved one calendar day back, as if
/// a day had passed. Name, purpose, reminder, plot and seed stay the same,
/// and so do the completed count and the stage. Dev tools only.
Habit shiftedBackOneDay() => _withCompletedDates({
  for (final date in completedDates) date.addDays(-1),
});
```

- **Comportamiento:**
  - Usa `CalendarDate.addDays(-1)`, que ya resuelve fin de mes, fin de año y bisiestos con `DateTime` (2.4): 1 de marzo de 2028 → 29 de febrero, 1 de marzo de 2027 → 28 de febrero, 1 de enero → 31 de diciembre del año anterior.
  - Correr todas las fechas el mismo día no junta dos fechas en una, así que `completedCount` y `stage` no cambian (2.2, 2.5, 2.6).
  - Pasa por `_withCompletedDates`, el mismo camino que `complete` y `uncomplete`: no valida de nuevo nombre ni motivo y deja iguales nombre, motivo, recordatorio, parcela y semilla (2.3).
  - No mira "hoy": que la casilla quede libre sale de que hoy ya no está entre las fechas (2.1). Un hábito inaugurado sigue con 7 fechas, `isCompleted` sigue en verdadero y, sin hoy cumplido, la casilla sigue deshabilitada por la regla de `HabitDetail.toggleEnabled` (2.6).
- **Depende de:** `CalendarDate`.

### `HabitRepository.clear()` (R3: 3.1, 3.2, 3.5, 3.6)

- **Interfaz (`lib/domain/habit_repository.dart`):**

```dart
/// Deletes the saved habit, if any. Deleting when there is none is not an
/// error. Throws [HabitStorageException] if it could not be deleted.
Future<void> clear();
```

- **Comportamiento:** mismo contrato que `save`: `Future<void>` y `HabitStorageException` si falla. Sin hábito guardado no es un error (3.5).

### `SharedPrefsHabitRepository.clear()` (R3: 3.1, 3.2, 3.6)

- **Interfaz (`lib/data/shared_prefs_habit_repository.dart`):**

```dart
@override
Future<void> clear() async {
  final bool removed;
  try {
    removed = await _prefs.remove(key);
  } catch (error) {
    throw HabitStorageException('could not delete the habit: $error');
  }
  if (!removed) {
    throw const HabitStorageException('the habit was not deleted');
  }
}
```

- **Comportamiento:** borra solo la clave `habit`; después `load()` devuelve null (3.2). Copia la forma de `save`: una excepción o un `false` de `shared_preferences` pasan a ser `HabitStorageException` (3.6).

### `FakeHabitRepository` (tests)

- **Cambio (`test/game/habit/fake_habit_repository.dart`):** suma `clear()`, que pone `saved` en null, un contador `clearCount` y `failNextClear`, que hace fallar el próximo `clear()` con `HabitStorageException` y se apaga solo, como `failNext` con `save`.

### `HabitStore.advanceDay()` (R2: 2.1, 2.7, 2.8, 2.9)

- **Interfaz (`lib/game/habit/habit_providers.dart`):**

```dart
/// Moves every completed date one day back (dev tools), so today is free
/// again. Publishes the new habit at once, then saves. Does nothing without
/// a habit. On [HabitStorageException] restores the previous habit, unless
/// a newer change already replaced it, and rethrows.
Future<void> advanceDay() async;
```

- **Comportamiento:** el mismo patrón que `toggleToday()`: guarda `before`, publica `after = before.shiftedBackOneDay()`, guarda y, si falla, vuelve a `before` solo si `state` sigue siendo `after` (`identical`) y relanza. Sin hábito no hace nada (2.9, defensa además del ítem deshabilitado). No toca `todayProvider`: hoy sigue siendo hoy y lo que cambia son las fechas.
- **Por qué el aviso no vive acá:** el store no conoce la interfaz ni los avisos; hoy `toggleToday()` relanza y `toggleTodayOrToast` muestra el aviso. `advanceDay()` hace lo mismo.

### Acciones del menú (R2: 2.8; R3: 3.1, 3.6)

- **Responsabilidad:** lo que hace cada opción del menú y su aviso de error, fuera del widget, así se prueban con un `WidgetRef` igual que `toggleTodayOrToast`.
- **Interfaz (`lib/ui/dev_tools_actions.dart`):**

```dart
/// "Avanzar un día": moves the habit one day back in time. A failed save,
/// already rolled back by [HabitStore.advanceDay], shows [saveErrorToast].
Future<void> advanceDayOrToast(WidgetRef ref);

/// "Reiniciar": deletes the saved habit and then restarts the app as on
/// the first launch. If the delete fails, nothing is restarted and
/// [saveErrorToast] is shown.
Future<void> resetOrToast(WidgetRef ref);
```

- **Comportamiento de `resetOrToast`:** lee `appRestartProvider` antes del `await` (después del reinicio el contenedor viejo ya no existe), espera `habitRepositoryProvider.clear()` y recién ahí llama al reinicio (3.1). Con `HabitStorageException` muestra el aviso y no reinicia: el hábito sigue en pantalla y guardado (3.6). No pasa por `HabitStore`: el estado no cambia ni si sale bien (el contenedor entero se tira) ni si falla.

### `saveErrorToast` (R2: 2.8; R3: 3.6)

- **Cambio (`lib/ui/habit_toggle.dart`):** el `ToastMessage` que hoy está escrito dentro de `toggleTodayOrToast` pasa a una constante pública, así la casilla y las dos acciones muestran el mismo aviso (`Content System` §7.9, "Error al guardar"):

```dart
const saveErrorToast = ToastMessage(
  title: 'No pudimos guardar los cambios.',
  description: 'Probá de nuevo en un rato.',
);
```

- `toggleTodayOrToast` no cambia de comportamiento; sus tests siguen pasando sin tocarlos.

### `AppRoot` y `appRestartProvider` (R3: 3.1–3.5, 3.7)

- **Responsabilidad:** ser la raíz de la app y poder rearmarla desde cero. Es lo que hoy hace `main()` con el `ProviderScope`, más el reinicio.
- **Interfaz (`lib/ui/app_root.dart`):**

```dart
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
}
```

- **Comportamiento:**
  - El estado guarda `_initialHabit` (arranca en `widget.initialHabit`) y `_generation` (arranca en 0).
  - `build` devuelve `ProviderScope(key: ValueKey(_generation), overrides: [habitRepositoryProvider.overrideWithValue(repository), initialHabitProvider.overrideWithValue(_initialHabit), appRestartProvider.overrideWithValue(_restart)], child: CityApp(showDevTools: …, textTheme: …))`.
  - `_restart()` hace `setState` con `_initialHabit = null` y `_generation++`. Con la `key` nueva Flutter descarta todo el subárbol: el contenedor viejo se libera (con él, el temporizador del aviso y el de la medianoche), `_CityAppState` se crea de nuevo y con él un `CityGame` nuevo. El juego nuevo arranca sin hábito, así que pone los 45 árboles, la parcela fantasma vacía y la cámara en el encuadre inicial (`CityGame.onLoad`); `BottomPanel` muestra la tarjeta de bienvenida y no hay badge ni cajón (3.1). La selección de parcela y el formulario son estado del contenedor viejo, así que desaparecen (3.4).
  - Sin hábito antes de reiniciar es lo mismo: se rearma igual (3.5).
  - `showDevTools` no cambia al reiniciar, así que el botón sigue a la vista (3.7).
  - El repositorio es el mismo objeto: crear un hábito después del reinicio lo guarda como siempre, en estado 0 (3.3).
- **Por qué un provider y no un callback por parámetro:** `DevToolsButton` vive adentro del `ProviderScope` y `AppRoot` afuera. El override pasa la función a través de ese límite sin agregar un parámetro a `CityApp`, `DevToolsButton` y las acciones, y en los tests se reemplaza por un contador.
- **Depende de:** `CityApp`, `habitRepositoryProvider`, `initialHabitProvider`, `HabitRepository` (interfaz del dominio; `AppRoot` no importa `lib/data/`).

### `main()` (R3: 3.2)

- **Cambio (`lib/main.dart`):** sigue creando el `SharedPrefsHabitRepository` y leyendo el hábito antes de `runApp`, pero monta `AppRoot(repository: repo, initialHabit: repo.load())` en lugar del `ProviderScope`. `showDevTools` queda en su valor por defecto, `kDebugMode`.

### `CityApp` (R1: 1.1, 1.2)

- **Cambio (`lib/ui/city_app.dart`):** nuevo parámetro `final bool showDevTools`, por defecto `kDebugMode`. En el `Stack`, después de `BuildingBadgeLayer` y antes de `BottomPanel`: `if (showDevTools) const DevToolsButton()`. Con `false` el botón no está en el árbol de widgets (1.2).
- **Por qué en ese lugar del `Stack`:** queda encima del badge del edificio, así un badge que la cámara lleve debajo del botón no le roba el toque. Queda debajo de `BottomPanel`, así el velo del formulario también lo oscurece; el velo es `IgnorePointer`, así que el botón se sigue pudiendo tocar con el formulario abierto (3.4).

### `DevToolsButton` (R1: 1.1, 1.3–1.7; R2: 2.9; R3)

- **Responsabilidad:** el botón de la llave inglesa y su menú. No tiene lógica propia: cada opción llama a su acción.
- **Interfaz (`lib/ui/dev_tools_button.dart`):**

```dart
/// Dev tools menu, top right inside the safe area: "Avanzar un día" and
/// "Reiniciar". Only mounted in debug builds (see CityApp.showDevTools).
class DevToolsButton extends ConsumerWidget {
  const DevToolsButton({super.key});
  // watches habitStoreProvider to enable "Avanzar un día"
}
```

- **Comportamiento:**
  - `SafeArea` → `Align(alignment: Alignment.topRight)` → `Padding(EdgeInsets.all(DsSpacing.s8))` → `PopupMenuButton<DevTool>` (1.1). `Align` ocupa toda la pantalla pero solo recibe toques sobre su hijo, así que el mapa sigue respondiendo alrededor del botón.
  - Ícono: `Icon(LucideIcons.wrench, size: DsSize.s20)`, con el color por defecto del tema (`onSurface` = `text.default`).
  - Zona táctil: el `IconButton` del `PopupMenuButton` mide 48 × 48 (`kMinInteractiveDimension`), más que `size.44` (1.3).
  - Lector de pantalla: `tooltip: devToolsLabel`. El `IconButton` usa el tooltip como etiqueta y se anuncia como botón (1.5).
  - Ítems, en este orden (1.6):
    1. `PopupMenuItem(value: DevTool.advanceDay, enabled: ref.watch(habitStoreProvider) != null, child: Text(advanceDayLabel))`. Sin hábito está deshabilitado y Flutter no llama a `onSelected` (2.9).
    2. `PopupMenuItem(value: DevTool.reset, child: Text(resetLabel))`.
  - `onSelected` llama a `advanceDayOrToast(ref)` o `resetOrToast(ref)`. El menú se cierra al elegir o al tocar fuera: es lo que hace `PopupMenuButton` (1.7).
  - Sin confirmación al reiniciar (3.1, fuera de alcance).
- **Depende de:** `PopupMenuButton` y `PopupMenuItem` de `material_ui`, `LucideIcons`, `DsSpacing` y `DsSize` de `ds_tokens`, acciones y textos de las herramientas.

```dart
enum DevTool { advanceDay, reset }
```

### Textos de las herramientas (R1: 1.5, 1.6)

- **Interfaz (`lib/ui/dev_tools_texts.dart`):** como `habit_detail_texts.dart`.

```dart
// Dev tools texts. Debug builds only: they never reach the test person, so
// they are not in the Content System (context/decisions.md, 2026-12-28).

/// Screen reader label and tooltip of the dev tools button.
const devToolsLabel = 'Herramientas de prueba';

const advanceDayLabel = 'Avanzar un día';
const resetLabel = 'Reiniciar';
```

## Interfaz (UI)

- **Pantallas y flujos:** una sola pantalla, el mapa. El botón está arriba a la derecha con o sin hábito, con la tarjeta de parcela, el formulario o el cajón abajo. Tocar el botón abre el menú; elegir una opción lo cierra y la ejecuta.
- **Estados:**
  - Versión que no es `debug`: no hay botón (1.2).
  - Sin hábito: "Avanzar un día" deshabilitado (2.9).
  - Con hábito: las dos opciones habilitadas.
  - Error al guardar o borrar: el aviso que ya existe, `ToastHost` con `saveErrorToast` (2.8, 3.6).
  - Avanzar el día o reiniciar bien no muestra aviso ni animación (fuera de alcance). Reiniciar no tiene estado de carga: el borrado es local e inmediato.
- **No superposición (1.4):** el botón ocupa 48 + `spacing.8` desde el borde de arriba del área segura. El cajón (plegado o desplegado), la tarjeta de parcela y el formulario están alineados abajo y no llegan a esa altura en un teléfono. Riesgo: el formulario con el teclado abierto crece desde abajo (`viewInsets`); se mide en el test a 400 × 800 y se revisa en el A55 con el teclado abierto.
- **Componentes usados:** ninguno de `ds_ui`. El DS no tiene botón solo con ícono ni menú (`DsButton` siempre lleva texto). Como es una herramienta de desarrollo que nunca llega a la persona de prueba, se usan el `PopupMenuButton` y el `PopupMenuItem` de Flutter, con el tema de la app (`buildAppTheme`). Espaciado y tamaño del ícono con tokens (`DsSpacing.s8`, `DsSize.s20`); ícono Lucide `wrench` (`context/design-system.md`, Íconos).
- **Textos de interfaz:** "Herramientas de prueba", "Avanzar un día" y "Reiniciar" los decidió el usuario (requirements). "Reiniciar" está en la columna "No usar" del `Content System` §4.2 ("reconstruir" es para empezar de nuevo en la misma parcela, otra cosa); se acepta porque es un texto solo de desarrollo. El aviso de error es el de §7.9.
- **Cambios de documentación (antes de las tareas de interfaz):**
  - `context/decisions.md`:
    - Las herramientas de prueba usan el botón y el menú de Flutter, fuera del DS, porque solo existen en `debug`.
    - Sus textos quedan fuera del `Content System`, incluido "Reiniciar".
    - "Cumplir hoy" no se hace: lo hace la casilla (ya decidido en el brainstorming).
  - `context/design-system.md`: en "Regla de origen", una línea que diga que las herramientas de prueba (solo `debug`) quedan fuera de la regla, con link a `decisions.md`. No es una fila de "Fuera del DS", porque no es deuda.
  - `context/spec.md`:
    - §5.11 pasa a "**Herramientas de prueba (solo en desarrollo):** "Avanzar un día" y "Reiniciar"…".
    - Al cerrar la feature, la fila "Herramientas de prueba (modo desarrollo)" de §8 recibe el link a `docs/specs/2026-12-28-dev-tools/`.
- **Componentes o tokens nuevos propuestos:** ninguno.
- **Links de diseño:** no hay pantalla; el lugar sale de requirements (1.1).

## Modelos de datos

No hay persistencia nueva ni cambia el formato del hábito guardado (`HabitJsonCodec`). "Avanzar un día" guarda el mismo hábito con otras fechas; "Reiniciar" borra la clave `habit` de `shared_preferences`.

Invariantes de `shiftedBackOneDay()`:

- `after.completedCount == before.completedCount` y `after.stage == before.stage`.
- `after.completedDates == { d.addDays(-1) | d ∈ before.completedDates }`.
- `name`, `purpose`, `reminder`, `plot` y `seed` son iguales.
- Si `before.isCompletedOn(today)`, entonces `!after.isCompletedOn(today)`, porque el día más nuevo pasa a ser ayer.

La etapa se sigue calculando desde la cantidad de fechas cumplidas; nunca se guarda (`CLAUDE.md`).

## Flujo de datos

**Avanzar un día (2.1, 2.2, 2.10):**

1. Se toca la llave inglesa y se elige "Avanzar un día". `advanceDayOrToast(ref)` llama a `HabitStore.advanceDay()`.
2. El store publica `habit.shiftedBackOneDay()`: los días 13 y 14 pasan a 12 y 13; hoy (14) no está.
3. `habitDetailProvider` se recalcula: `completedToday` y `checked` en falso, `toggleEnabled` en verdadero (no está completado). La casilla del badge y la de la tarjeta quedan sin tildar y habilitadas, y la tarjeta dice "pendiente hoy" (2.1).
4. `HabitSiteComponent` recibe el cambio del hábito y llama a `_playChange`. `transitionFor(actual, habit.stage)` devuelve null porque la etapa es la misma, así que no corta la secuencia que esté corriendo y no empieza otra (2.2). Revisado en el código: no hace falta ninguna guarda nueva. `PlotSelection` vuelve a `NoPlot` al cambiar el hábito, que ya es su valor con un hábito creado.
5. El store guarda el hábito; al reabrir, `main()` lo carga con las fechas corridas (2.7).
6. Si se tilda la casilla, `toggleToday()` cumple hoy, sube la cantidad y la escena reproduce la secuencia de obra de siempre. Repetir "tildar → avanzar" siete veces lleva del estado 0 al 7 (2.10).

**Reiniciar (3.1–3.5, 3.7):**

1. Se elige "Reiniciar". `resetOrToast(ref)` lee la función de reinicio y espera `repo.clear()`.
2. Si sale bien, llama al reinicio. `AppRoot` pone el hábito inicial en null y cambia la `key` del `ProviderScope`.
3. Flutter descarta el árbol viejo (contenedor, `CityApp`, `CityGame`) y construye uno nuevo. `HabitStore.build()` lee `initialHabitProvider` = null.
4. `CityGame.onLoad` pone los 45 árboles, la parcela fantasma y la cámara inicial. `BottomPanel` muestra "Elegí una parcela para construir tu hábito". El botón de herramientas sigue, porque `showDevTools` no cambió.
5. Elegir parcela y confirmar crea un hábito nuevo en estado 0 y lo guarda en el mismo repositorio (3.3).

## Manejo de errores

| Condición | Manejo | Requisito relacionado |
|-----------|--------|------------------------|
| Falla el guardado al avanzar el día | `advanceDay` vuelve a `before` y relanza; `advanceDayOrToast` muestra `saveErrorToast` | 2.8 |
| Llega otro cambio (por ejemplo un toque en la casilla) antes de que termine un guardado que falla | Solo se deshace el cambio propio (`identical(state, after)`), como en `toggleToday` | 2.8 |
| "Avanzar un día" sin hábito | Ítem deshabilitado; además `advanceDay` no hace nada sin hábito | 2.9 |
| Avanzar el día con el hábito inaugurado | Las fechas se corren igual; la casilla sigue deshabilitada por `toggleEnabled` | 2.6 |
| Avanzar el día sin haber cumplido hoy | Las fechas se corren; la cantidad y la etapa no cambian (la obra se detiene, no retrocede) | 2.5 |
| Falla el borrado al reiniciar | `resetOrToast` muestra `saveErrorToast` y no reinicia; el hábito sigue en pantalla y guardado | 3.6 |
| Reiniciar sin hábito guardado | `remove` de una clave que no existe no es un error; se reinicia igual | 3.5 |
| Reiniciar con la parcela elegida o el formulario abierto | El contenedor nuevo arranca sin selección ni formulario | 3.4 |
| Reiniciar mientras un guardado anterior sigue en curso | No se maneja: herramienta de desarrollo, el guardado local termina enseguida. Si pasara, al reabrir podría aparecer el hábito; se reinicia de nuevo | 3.2 |
| Versión que no es `debug` | `showDevTools` es `false`; el botón no se monta | 1.2 |

## Estrategia de testing

Cada tarea se verifica con `flutter analyze && flutter test`.

- **Dominio (`test/domain/habit_test.dart`):**
  - `shiftedBackOneDay`: 13 y 14 de diciembre → 12 y 13 (2.1).
  - 1 de marzo de 2028 → 29 de febrero; 1 de marzo de 2027 → 28 de febrero; 1 de enero de 2027 → 31 de diciembre de 2026 (2.4).
  - Misma cantidad y misma etapa, de 0 a 7 fechas (2.2, 2.5, 2.6).
  - Nombre, motivo, recordatorio, parcela y semilla iguales (2.3).
  - Sin fechas devuelve un hábito sin fechas.
- **Datos (`test/data/shared_prefs_habit_repository_test.dart`):**
  - `clear` borra la clave y después `load()` devuelve null (3.2).
  - `clear` sin nada guardado no lanza (3.5).
  - No toca otras claves.
- **Estado (`test/game/habit/habit_providers_test.dart`, con `FakeHabitRepository` y `clockProvider` fijo):**
  - `advanceDay` publica y guarda las fechas corridas (2.1, 2.7).
  - `habitDetailProvider` queda con `checked` falso y `toggleEnabled` verdadero (2.1); con 7 días, `toggleEnabled` falso (2.6).
  - La etapa no cambia (2.2).
  - Guardado que falla: vuelve atrás y relanza (2.8).
  - Sin hábito: no hace nada y no guarda (2.9).
- **Acciones (`test/ui/dev_tools_actions_test.dart`):**
  - `advanceDayOrToast` con guardado fallido muestra `saveErrorToast` (2.8).
  - `resetOrToast` borra y llama al reinicio una vez (3.1).
  - Con borrado fallido no llama al reinicio, muestra el aviso y el hábito sigue en el store y en el repositorio (3.6).
  - `toggleTodayOrToast` sigue mostrando el mismo aviso (los tests actuales no cambian).
- **Interfaz (`test/ui/dev_tools_button_test.dart` y `test/ui/city_app_test.dart`):**
  - `CityApp(showDevTools: true)` muestra el botón arriba a la derecha, dentro del área segura (con un `padding` superior simulado), con y sin hábito (1.1).
  - `showDevTools: false`: `find.byType(DevToolsButton)` no encuentra nada (1.2).
  - La zona táctil mide al menos 44 × 44 (1.3).
  - El rectángulo del botón no se cruza con el de la tarjeta de parcela, el formulario y el cajón plegado y desplegado, a 400 × 800 (1.4).
  - Semántica: botón con la etiqueta "Herramientas de prueba" (1.5).
  - El menú muestra "Avanzar un día" y "Reiniciar" en ese orden (1.6).
  - El menú se cierra al elegir y al tocar fuera (1.7).
  - "Avanzar un día" está deshabilitado sin hábito y tocarlo no cambia nada (2.9).
  - `pumpCityApp` suma el parámetro `showDevTools`, por defecto `false`, así los tests actuales ven la app como hasta ahora.
- **Integración (`test/ui/city_app_test.dart`, montando `AppRoot` con `FakeHabitRepository`):**
  - Reiniciar con hábito vuelve a la bienvenida con 45 árboles (también los de la parcela), sin edificio, badge ni cajón, y con la cámara inicial (3.1). El repositorio queda vacío (3.2) y el botón sigue a la vista (3.7).
  - Reiniciar con el formulario abierto y reiniciar sin hábito (3.4, 3.5).
  - Después de reiniciar, elegir parcela y confirmar crea un hábito en estado 0 (3.3).
  - Borrado fallido: no se rearma, el cajón sigue y aparece el aviso (3.6).
  - Desde un hábito nuevo, tildar y avanzar siete veces llega al estado 7, inaugurado (2.10). Con "reducir movimiento" encendido, así las secuencias terminan rápido.
  - Avanzar el día no agrega ninguna `ConstructionSequence` a la escena (2.2).
- **`main` (`test/main_test.dart`):** los tests actuales siguen pasando con `AppRoot`.
- **Verificación manual en el A55 (última tarea, sin test automático):**
  - Botón visible y fácil de tocar.
  - Recorrer los 8 estados en pocos minutos (spec §6).
  - Reiniciar y volver a crear.
  - Formulario con el teclado abierto sin tapar el botón (1.4).
  - Cerrar y reabrir después de avanzar y de reiniciar (2.7, 3.2).

## Decisiones de diseño y trade-offs

- **Decisión:** avanzar el día corre las fechas hacia atrás en lugar de mover "hoy". — **Justificación:** decidido en el brainstorming; no toca el reloj ni `todayProvider` (fuera de alcance) y lo guardado queda coherente con la fecha real al reabrir (2.7). — **Alternativa considerada:** un desfase de días en `todayProvider`; habría que guardarlo y afectaría la medianoche y el día que ve el resto de la app.
- **Decisión:** `shiftedBackOneDay` es un método de `Habit`. — **Justificación:** usa `_withCompletedDates` sin abrir el constructor privado ni validar de nuevo, y se prueba en Dart puro. — **Alternativa considerada:** una función suelta en `lib/domain/` que llame a `Habit.restore`; vuelve a validar nombre y motivo sin necesidad.
- **Decisión:** el aviso de error lo muestran `advanceDayOrToast` y `resetOrToast`, no el store ni el widget. — **Justificación:** repite la división que ya tienen `toggleToday` y `toggleTodayOrToast`, y se prueba sin abrir el menú. — **Alternativa considerada:** el `try` adentro de `onSelected`; mezcla lógica con el widget y es más difícil de probar.
- **Decisión:** `resetOrToast` llama al repositorio directo, sin un método del store. — **Justificación:** el estado no cambia ni si el borrado sale bien (se tira el contenedor) ni si falla (3.6). — **Alternativa considerada:** `HabitStore.reset()`; sería un método que no toca su propio estado.
- **Decisión:** reiniciar rearma todo con un `ProviderScope` con `key` nueva. — **Justificación:** deja la app exactamente como en la primera apertura (árboles, cámara, selección, formulario, aviso) sin escribir un "volver al inicio" para cada parte, y no se desincroniza cuando se agreguen partes nuevas. — **Alternativa considerada:** poner el hábito en null y que la escena devuelva los árboles y la cámara; obliga a `HabitSiteComponent` y `CityGame` a deshacer cosas que hoy solo hacen, y cada estado nuevo sería otro caso para limpiar.
- **Decisión:** la función de reinicio llega a `DevToolsButton` por `appRestartProvider`, sobrescrito en `AppRoot`. — **Justificación:** cruza el límite del `ProviderScope` sin agregar parámetros a `CityApp`, y en los tests se reemplaza fácil. — **Alternativa considerada:** pasar el callback como parámetro de `CityApp` hasta el botón; agrega un parámetro de desarrollo a la raíz de la interfaz.
- **Decisión:** `showDevTools` es un parámetro de `CityApp` (y de `AppRoot`), por defecto `kDebugMode`. — **Justificación:** `kDebugMode` es una constante y en los tests siempre vale `true`; el parámetro permite probar 1.2. En `release` el `if` con la constante deja el botón fuera del árbol. — **Alternativa considerada:** un provider sobrescribible; agrega un provider sin necesidad.
- **Decisión:** el botón y el menú son los de Flutter (`PopupMenuButton`), fuera del DS. — **Justificación:** el DS no tiene botón solo con ícono ni menú, y estas herramientas nunca llegan a la persona de prueba (decisión del usuario, brainstorming; se anota en `decisions.md`). — **Alternativa considerada:** pedir los componentes al DS; frena una herramienta que no es parte del producto.
- **Decisión:** el aviso de error es una constante compartida, `saveErrorToast`. — **Justificación:** la casilla y las dos acciones tienen que mostrar el mismo texto (2.8, 3.6); copiarlo arriesga que se separen. — **Alternativa considerada:** escribir el `ToastMessage` en cada lugar.
