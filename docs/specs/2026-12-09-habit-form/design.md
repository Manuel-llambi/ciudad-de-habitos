# Diseño — Formulario y guardado local del hábito

**Estado:** Aprobado (2026-12-09)
**Fecha:** 2026-12-09
**Requisitos:** ./requirements.md

## Resumen

El hábito guardado se lee antes de `runApp` y entra a Riverpod como valor inicial de un `Notifier<Habit?>` síncrono (`HabitStore`). Todo lo demás reacciona a ese estado: la selección de parcela se apaga cuando hay hábito, la escena retira los árboles y centra la cámara, y la interfaz cambia la tarjeta de parcela por el formulario o por nada. El dominio define el contrato `HabitRepository`; `lib/data/` lo implementa con `shared_preferences` y un JSON versionado. Crear el hábito guarda primero y cambia el estado después, así un fallo de guardado no deja la app en un estado que no sobrevive a un reinicio.

## Arquitectura

```
main()  ──await──▶ SharedPrefsHabitRepository.load() ──▶ Habit?
  │
  └─ ProviderScope(overrides: [habitRepositoryProvider, initialHabitProvider])
        │
        ├─ habitStoreProvider : Notifier<Habit?>      (lib/game/habit/)
        │     create(...) ─▶ Habit.create ─▶ repo.save ─▶ state = habit
        │
        ├─ plotSelectionProvider (watch habitStore)   (lib/game/plot/)
        │     con hábito: NoPlot fijo; select ignorado; back() nuevo
        │
        ├─ CityGame.onLoad: lee habitStore ─▶ árboles sin la parcela, cámara centrada
        │     HabitSiteComponent: listen habitStore ─▶ clearPlot + centerOnPlot
        │
        └─ UI: BottomPanel ─▶ PlotCard | HabitFormSheet | nada
```

Capas (convención del proyecto):

- `lib/domain/`: `ReminderTime` (igualdad), `Habit.restore`, `HabitRepository` (interfaz) y `HabitStorageException`. Dart puro.
- `lib/data/`: `HabitJsonCodec` y `SharedPrefsHabitRepository`. Única capa que importa `shared_preferences`.
- `lib/game/`: providers de hábito (`habit/`, mismo patrón que `plotSelectionProvider`: la escena es dueña del estado y la interfaz lo lee), `centeredOnPlot` (matemática pura de cámara), `CityGame.centerOnPlot`, `HabitSiteComponent` y los cambios en `PlotSelection`.
- `lib/ui/`: `HabitFormSheet`, `BottomPanel` y los cambios en `CityApp`.

## Componentes e interfaces

### ReminderTime (modificado)

- **Responsabilidad:** hora y minuto del recordatorio; ahora comparable.
- **Interfaz:** `operator ==`, `hashCode` y `toString()` → `"21:00"` (dos dígitos, formato de depuración; la interfaz no lo usa para mostrar).
- **Requisitos:** 9.1.

### Habit.restore (nuevo)

- **Responsabilidad:** reconstruir un hábito guardado, con sus días cumplidos.
- **Interfaz:**

```dart
factory Habit.restore({
  required String name,
  required String purpose,
  required ReminderTime reminder,
  required Plot plot,
  required int seed,
  required Set<CalendarDate> completedDates,
});
```

- Aplica las mismas validaciones que `create` (reusa la lógica, no la duplica) y además exige `completedDates.length <= goalDays`; si no, lanza `InvalidHabitException(HabitField.completedDates, …)` (valor nuevo del enum).
- **Requisitos:** 8.4, 9.1, 9.4.

### HabitRepository (nuevo, dominio)

```dart
abstract interface class HabitRepository {
  /// The saved habit, or null if there is none or it cannot be read.
  /// Never throws: damaged data reads as null and is left untouched.
  Habit? load();

  /// Saves [habit], replacing any previous one. Throws
  /// [HabitStorageException] if it could not be written.
  Future<void> save(Habit habit);
}
```

- `load` es síncrono porque se llama con la instancia de `SharedPreferences` ya obtenida en `main`.
- **Requisitos:** 6.4, 7.1, 8.3, 8.4.

### HabitJsonCodec (nuevo, data)

```dart
abstract final class HabitJsonCodec {
  static const version = 1;
  static String encode(Habit habit);
  /// Null for invalid JSON, an unknown version, missing or mistyped
  /// fields, or data the domain rejects.
  static Habit? decode(String source);
}
```

- **Requisitos:** 8.4, 9.1–9.4.

### SharedPrefsHabitRepository (nuevo, data)

```dart
class SharedPrefsHabitRepository implements HabitRepository {
  SharedPrefsHabitRepository(this._prefs);
  static const key = 'habit';
  final SharedPreferences _prefs;
}
```

- `save` lanza `HabitStorageException` si `setString` devuelve `false` o lanza.
- Usa la API `SharedPreferences` (la que tiene `getInstance`), porque es la que permite leer de forma síncrona en `main`.
- **Requisitos:** 6.4, 7.1, 8.3, 8.4.

### Providers de hábito (nuevo, `lib/game/habit/habit_providers.dart`)

```dart
final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => throw UnimplementedError('overridden in main'));
final initialHabitProvider = Provider<Habit?>((ref) => null);
final habitSeedProvider = Provider<int Function()>(
  (ref) => () => Random().nextInt(1 << 31));

class HabitStore extends Notifier<Habit?> {
  /// Builds and saves the habit, and only then publishes it. Rethrows
  /// [HabitStorageException]; the state does not change on failure.
  Future<void> create({
    required String name,
    required String purpose,
    required ReminderTime reminder,
    required Plot plot,
  });
}
final habitStoreProvider = NotifierProvider<HabitStore, Habit?>(HabitStore.new);
```

- `build()` devuelve `ref.read(initialHabitProvider)`.
- **Requisitos:** 6.3, 6.4, 7.1, 7.2, 8.1.

### PlotSelection (modificado)

- `build()` observa `habitStoreProvider`: con hábito, el estado es `NoPlot`.
- `select` no hace nada si hay hábito (además de la regla actual con `ConfirmedPlot`).
- Nuevo `void back()`: de `ConfirmedPlot(plot)` a `ChoosingPlot(plot)`; en otro estado no hace nada.
- Al crearse el hábito, la selección se reconstruye y queda en `NoPlot`, por lo que `GhostPlotComponent` se oculta sin cambios propios.
- **Requisitos:** 1.3, 1.4, 6.5, 6.8, 8.2.

### centeredOnPlot (nuevo, `lib/game/iso/camera_math.dart`)

```dart
/// Camera centered on the middle of [plot], kept inside the map by
/// [clampToMap], with [zoom] unchanged.
CameraView centeredOnPlot(Plot plot, double zoom);
```

- **Requisitos:** 6.6, 8.1.

### CityGame (modificado)

- `onLoad`: lee `habitStoreProvider`. Con hábito, no agrega los elementos de la escena que tocan la parcela (mismo `touchesPlot` que `clearPlot`) y arranca con `centeredOnPlot(plot, MapConfig.initialZoom)`. Así no se ven árboles que luego desaparecen.
- Nuevo `void centerOnPlot(Plot plot)`: aplica `centeredOnPlot(plot, zoomActual)`.
- `onTapUp` no cambia: la regla de ignorar toques vive en `PlotSelection.select`.
- **Requisitos:** 6.6, 6.8, 8.1.

### HabitSiteComponent (nuevo, `lib/game/plot/`)

- **Responsabilidad:** reaccionar a la creación del hábito en la escena. Sin dibujo propio en esta feature; la feature siguiente le agrega el edificio.
- Con `RiverpodComponentMixin`, escucha `habitStoreProvider`: al pasar de `null` a un hábito, llama a `game.clearPlot(plot)` y `game.centerOnPlot(plot)`.
- **Requisitos:** 6.5, 6.6.

### HabitFormSheet (nuevo, `lib/ui/`)

- **Responsabilidad:** el formulario. `ConsumerStatefulWidget` que guarda los textos, la hora elegida (inicia en 21:00), si está guardando y si hubo error.
- Campos con `maxLength` (24 y 90), que en Flutter cuenta caracteres visibles igual que el dominio; sin contador visible (ni propio ni el que Flutter muestra por defecto con `maxLength`).
- Hora: `showTimePicker` con la hora actual del campo; se muestra con `TimeOfDay.format(context)`. Con el idioma español (`CityApp`), el formato es siempre 24 h `H:mm` ("21:00", "7:30"), sin importar el ajuste de 12/24 h del dispositivo.
- "Empezar obra": habilitado si `name.trim()` no está vacío y no está guardando. Al tocarlo: guardando = true; `await habitStore.create(...)`; si lanza `HabitStorageException`, guardando = false y error = true.
- "Volver": `plotSelection.back()`.
- Envuelto en `SingleChildScrollView` con `padding` inferior `MediaQuery.viewInsetsOf(context).bottom`.
- **Requisitos:** 1.1, 1.3, 1.5, 2.1–2.3, 3.1–3.4, 4.1–4.5, 5.1, 6.1–6.3, 6.7, 7.1, 7.3.

### BottomPanel (nuevo, `lib/ui/`)

- **Responsabilidad:** decidir qué se ve abajo. Con hábito: nada. Sin hábito y con `ConfirmedPlot`: `HabitFormSheet`. Si no: `PlotCard`.
- `PlotCard` no cambia; `CityApp` muestra `BottomPanel` en su lugar.
- **Requisitos:** 1.1, 1.2, 6.5, 6.8, 8.2, 8.3.

### CityApp: idioma (modificado)

- `MaterialApp` con `locale: Locale('es')`, `supportedLocales: [Locale('es')]` y `localizationsDelegates: GlobalMaterialLocalizations.delegates` (paquete `flutter_localizations` del SDK, dependencia nueva en `pubspec.yaml`).
- Así el selector de hora y los demás textos de Material salen en español. `material_es.arb` define `timeOfDayFormat: "H:mm"` y `alwaysUse24HourFormat` solo puede forzar 24 h, nunca 12 h: la hora sale siempre en 24 h (criterio 4.4).
- **Requisitos:** 4.4, 4.5.

### main (modificado)

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = SharedPrefsHabitRepository(await SharedPreferences.getInstance());
  runApp(ProviderScope(
    overrides: [
      habitRepositoryProvider.overrideWithValue(repo),
      initialHabitProvider.overrideWithValue(repo.load()),
    ],
    child: const CityApp(),
  ));
}
```

- **Requisitos:** 8.1–8.3.

## Interfaz (UI)

- **Pantallas y flujos:** mapa con parcela confirmada → formulario "Nuevo hábito" (abajo, sobre el mapa atenuado). "Volver" regresa a la tarjeta "Parcela lista"; "Empezar obra" cierra el formulario y deja el mapa con la parcela limpia y centrada. Ver la sección [Pantallas](#pantallas).
- **Estados:**
  - Vacío: nombre vacío, "Empezar obra" deshabilitado, hora 21:00.
  - Carga: guardando, "Empezar obra" deshabilitado.
  - Error: texto "No se pudo guardar. Probá de nuevo." con el estilo `Field.Error` del DS: fila con ícono `circle-x` de 16 y texto 12/16/400, los dos en `danger.text` (6,67:1 sobre `surface.overlay`), separados 6, arriba de los botones, con los datos intactos (decisión del usuario, 2026-12-09; reemplaza `text.default` con ícono `danger.default`).
  - Éxito: el formulario desaparece.
- **Componentes usados:** Formulario de hábito (`Drawer` del DS: `surface.overlay`, `radius.24` arriba, `shadow.xl`, grab handle 40×4 en `border.strong`; `Field` e `Input` de `radius.12` con borde `border.default`) y el patrón de botones de Botones de parcela, de `context/design-system.md`. Estilos de texto del formulario (`AppTextStyles`: título del `Drawer`, etiqueta, cuerpo, botón y error, con los valores de Tipografía de `context/design-system.md`), solo cambiando el color; los roles del `TextTheme` (`titleMedium`, `bodyMedium`, `labelLarge`) quedan para la tarjeta de parcela (decisión del 2026-12-09).
- **Componentes o tokens nuevos propuestos:** los elementos marcados "nuevo para la app" en [Pantallas](#pantallas). Antes de `tasks.md` se agregan a `context/design-system.md` y se anotan en `context/decisions.md`, con aprobación.
- **Links de diseño:** ver [Pantallas](#pantallas).

## Pantallas

### Nuevo hábito

![Nuevo hábito](screens/habit-form.png)

- **Imagen aprobada:** 2026-12-09. Es el diseño de referencia para implementar.
- **Elementos:**
  1. Mapa atenuado detrás del sheet (velo oscuro) — nuevo para la app
  2. Sheet `surface.overlay` con esquinas superiores redondeadas
  3. Grab handle (solo la barrita), 40×4 en `border.strong`, totalmente redondeado (decisión del 2026-12-09)
  4. Título "Nuevo hábito"
  5. Etiqueta "¿Qué hábito querés construir?"
  6. Campo de texto de una línea, ejemplo "Leer 20 minutos", borde naranja con foco — borde de foco nuevo para la app. Alto: 44 px (zona táctil mínima, regla DR5 del DS, que gana sobre los 36 px del `Input`); la imagen lo dibuja de 52 px y se adapta (decisión del 2026-12-09)
  7. Etiqueta "¿Para qué?". La marca "(opcional)" que dibuja la imagen se quitó (decisión del 2026-12-09); la etiqueta sigue el `Field.Label` del DS, como las demás. El campo sigue siendo opcional (3.4)
  8. Campo de texto de varias líneas (unas 3), ejemplo "Para dormir mejor" — nuevo para la app
  9. Etiqueta "Recordatorio"
  10. Campo de hora: campana, hora en 24 h (`H:mm`, criterio 4.4), reloj; abre el selector nativo — nuevo para la app
  11. Franja de duración: fondo `brand.subtle`, ícono de calendario `brand.default`, "Duración: **7 días**" — nuevo para la app
  12. Botón secundario "Volver" (contorno, píldora). Sigue al `Button` Outline `lg` del DS: alto 44 px, relleno blanco (`bg.default`) y borde `border.default`; la imagen lo dibuja de 52 px, crema y con borde más oscuro, y se adapta al DS (decisión del 2026-12-09)
  13. Botón principal "Empezar obra" (naranja, píldora). Sigue al `Button` Primary `lg` del DS: alto 44 px y sin sombra; la imagen lo dibuja de 52 px con una sombra inferior sólida de 4 px y se adapta al DS (decisión del 2026-12-09)
- **Reporte del DS:** [habit-form / Nuevo hábito](https://www.figma.com/design/XsHRYuRuzQOj7FaXZ8KbIc/?node-id=57-2351). Al 2026-12-09: 13 elementos · 2 🟢 · 8 🟠 · 3 🔴.

### Nuevo hábito – duración (futuro)

![Nuevo hábito – duración](screens/habit-form-duration-future.png)

- **Fuera de alcance.** Referencia para una versión futura: desplegable de duración (Sin duración, 7, 14, 21 y 30 días). No se implementa ni se reporta al DS en esta feature.

## Modelos de datos

JSON guardado en `shared_preferences` bajo la clave `habit`:

```json
{
  "v": 1,
  "name": "Leer 20 minutos",
  "purpose": "Para dormir mejor",
  "reminder": { "hour": 21, "minute": 0 },
  "plot": { "x": 6, "y": 7 },
  "seed": 1234567,
  "completedDates": ["2026-12-09", "2026-12-10"]
}
```

- Solo estos campos (decisión de `context/decisions.md`). El estado del edificio no se guarda (9.3).
- Fechas con `CalendarDate.toString()` (`AAAA-MM-DD`) y un parser nuevo en el codec; una fecha inválida hace que todo sea dato dañado.
- `completedDates` como lista; una lista con repetidos o con más de 7 fechas es dato dañado (9.4).
- `v` distinto de 1 → dato dañado (8.4).

## Flujo de datos

**Crear el hábito (6.x):**

1. `ConfirmedPlot(plot)` y `habitStore == null` → `BottomPanel` muestra `HabitFormSheet`.
2. Se toca "Empezar obra" → `saving = true` (botón deshabilitado, 6.7).
3. `HabitStore.create` arma `Habit.create(name, purpose, reminder, plot, seed: habitSeed())` (6.3) y espera `repo.save` (6.4).
4. Guardado OK → `state = habit`.
5. `PlotSelection` se reconstruye → `NoPlot`; la parcela fantasma se oculta (6.5).
6. `HabitSiteComponent` ve el hábito → `clearPlot` y `centerOnPlot` (6.5, 6.6).
7. `BottomPanel` ve el hábito → no muestra nada (6.5, 6.8).

**Reabrir la app (8.x):**

1. `main` obtiene `SharedPreferences` y `repo.load()` → `Habit?`.
2. `habitStore` arranca con ese valor; `PlotSelection` arranca en `NoPlot` y no acepta selecciones (8.2).
3. `CityGame.onLoad` agrega los elementos de la escena salvo los de la parcela y arranca con la cámara centrada (8.1).

## Manejo de errores

| Condición | Manejo | Requisito relacionado |
|-----------|--------|------------------------|
| `save` falla (`setString` false o excepción) | `HabitStorageException`; el estado no cambia; el formulario muestra el error y rehabilita el botón | 7.1, 7.2, 7.3 |
| Doble toque en "Empezar obra" | El botón está deshabilitado mientras `saving` | 6.7 |
| Nombre vacío o solo espacios | Botón deshabilitado; nunca llega al dominio | 6.1 |
| Texto más largo que el límite | `maxLength` corta la entrada; nunca llega al dominio | 2.3, 3.3 |
| JSON inválido, versión desconocida, campos faltantes o de tipo incorrecto | `decode` devuelve `null`; la app arranca sin hábito; no se borra | 8.4 |
| Datos que el dominio rechaza (nombre largo, más de 7 días, fecha inválida, repetidos) | `decode` atrapa `InvalidHabitException` y devuelve `null` | 8.4, 9.4 |
| Pedir volver fuera de `ConfirmedPlot` | No hace nada | 1.4 |
| Seleccionar parcela con hábito creado | No hace nada | 6.8, 8.2 |

## Estrategia de testing

- **Unitario (dominio):** igualdad y `hashCode` de `ReminderTime`; `Habit.restore` con días cumplidos, con las validaciones de `create` y con más de 7 días.
- **Unitario (data):** codec de ida y vuelta (9.1, 9.2), solo los campos esperados (9.3), y cada caso de dato dañado (8.4, 9.4). Repositorio con `SharedPreferences.setMockInitialValues`: guardar y leer, nada guardado da `null`, dato dañado da `null` y sigue guardado.
- **Unitario (estado):** `HabitStore` con un repositorio falso en memoria y semilla fija: estado inicial, `create` guarda antes de publicar, fallo de guardado deja el estado igual. `PlotSelection.back()` y selección bloqueada con hábito.
- **Unitario (cámara):** `centeredOnPlot` en una parcela central y en una de esquina (límite del mapa), con el zoom intacto.
- **Escena:** `CityGame` con hábito inicial no tiene elementos en la parcela y la cámara arranca centrada; `HabitSiteComponent` retira árboles y centra al crearse el hábito.
- **Widgets (con `testTextTheme`, sin `Scaffold`):** `HabitFormSheet` (textos, cortes en el límite, ningún contador visible, botón habilitado o no, hora por defecto, selector de hora con confirmar y cancelar, error y reintento, doble toque) y `BottomPanel` (qué se ve en cada combinación de hábito y selección).
- **Casos borde:** emojis en el límite (cuentan como un carácter visible) y en el guardado; "para qué" vacío; nombre de 24 con espacios alrededor; parcela en la esquina del mapa.
- **Manual en el A55:** crear el hábito, cerrar la app del todo, reabrir y ver la parcela limpia y centrada sin parpadeo; teclado tapando campos; selector de hora.

## Decisiones de diseño y trade-offs

- **Decisión:** cargar el hábito en `main` y pasarlo por override. — **Justificación:** la escena arranca sabiendo si hay hábito, sin estado de carga ni árboles que parpadean (8.1). — **Alternativa considerada:** `AsyncNotifier`; obliga a manejar `loading` en la escena y la interfaz.
- **Decisión:** `HabitRepository` en el dominio y la implementación en `data/`. — **Justificación:** el estado y los tests dependen del contrato, no de `shared_preferences`. — **Alternativa considerada:** usar `SharedPreferences` desde el notifier; acopla la lógica al almacenamiento.
- **Decisión:** `PlotSelection` observa el hábito y se apaga sola. — **Justificación:** la parcela fantasma, los toques y la tarjeta quedan bien con una sola regla, sin tocar `GhostPlotComponent` ni `CityGame.onTapUp`. — **Alternativa considerada:** un estado nuevo `BuiltPlot`; agrega un caso a cada `switch` sin ganar nada.
- **Decisión:** `HabitSiteComponent` aparte en vez de lógica en `CityGame`. — **Justificación:** unidad chica y testeable; es el lugar natural del edificio en la feature siguiente. — **Alternativa considerada:** escuchar desde `CityGame`; lo agranda y mezcla gestos con reacciones de estado.
- **Decisión:** guardar antes de publicar el estado. — **Justificación:** lo que se ve siempre es lo que sobrevive a un reinicio (6.4, 7.2). — **Alternativa considerada:** publicar y guardar en segundo plano; un fallo dejaría un hábito que desaparece al reabrir.
- **Decisión:** dato dañado = sin hábito, sin borrar. — **Justificación:** el MVP no tiene pantalla de recuperación y no se pierde nada hasta crear otro. — **Alternativa considerada:** borrar al detectar daño; pierde datos que podrían inspeccionarse.
- **Decisión:** providers de hábito en `lib/game/habit/`. — **Justificación:** `PlotSelection`, `CityGame` y `HabitSiteComponent` los leen; con el mismo patrón que `plotSelectionProvider`, la escena no depende de la interfaz. Corregido el 2026-12-09 a partir de un hallazgo del planner. — **Alternativa considerada:** `lib/ui/state/` (la escena dependería de la interfaz) o una capa `lib/state/` (no está en la convención del proyecto).
