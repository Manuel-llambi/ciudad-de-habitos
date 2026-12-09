# Tareas — Formulario y guardado local del hábito

**Estado:** Borrador
**Fecha:** 2026-12-09
**Requisitos:** ./requirements.md
**Diseño:** ./design.md

## Resumen de tareas

Cada tarea es un ciclo TDD (test que falla → implementación → test que pasa). Verificación de cada tarea: `flutter analyze && flutter test`. Los tests viven en `test/`, espejando `lib/` (`test/domain/`, `test/data/`, `test/game/`, `test/ui/`). `lib/domain/` es Dart puro; `lib/data/` es la única capa que importa `shared_preferences`; los providers de hábito viven en `lib/game/habit/` (la escena es dueña del estado y la interfaz lo lee, como `plotSelectionProvider`). `shared_preferences` (`^2.5.6`), `flutter_riverpod`, `flame_riverpod` y `characters` ya están en `pubspec.yaml`; la única dependencia nueva es `flutter_localizations` del SDK, para el selector de hora en español (criterio 4.5, design.md, CityApp: idioma). Los widgets importan `package:material_ui/material_ui.dart` (convención de `lib/ui/`). Los tests de widgets usan `testTextTheme` (`test/ui/test_text_theme.dart`) y no montan `Scaffold`. Los tests de escena usan `pumpCityGame` y `containerOf` de `test/game/city_game_harness.dart`; los de la app, `pumpCityApp` de `test/ui/city_app_test.dart`. El repositorio falso en memoria que crea T6 (`test/game/habit/fake_habit_repository.dart`) lo reutilizan T8, T10, T11, T16–T19.

`context/design-system.md` todavía no tiene los elementos marcados "nuevo para la app" en design.md (Pantallas): velo sobre el mapa, campo de varias líneas, campo de hora, franja de duración, botón secundario de contorno, borde de foco y mensaje de error. Las tareas de comportamiento de la interfaz (T12–T19) usan solo tokens existentes (`AppColors`, `AppShapes`, roles del tema) y no fijan estilos nuevos; todo el estilo de la pantalla aprobada (`screens/habit-form.png`) se concentra en T21, que **no se ejecuta hasta que esos elementos estén en `context/design-system.md` y anotados en `context/decisions.md`**. La pantalla de duración futura (`screens/habit-form-duration-future.png`) queda fuera de alcance.

| ID | Tarea | Requisitos | Estado |
|----|-------|------------|--------|
| T1 | `ReminderTime`: `==`, `hashCode` y `toString` | 9.1 (soporte) | [ ] Pendiente |
| T2 | `Habit.restore` y `HabitField.completedDates` | 8.4, 9.1, 9.4 | [ ] Pendiente |
| T3 | `HabitJsonCodec`: `encode` y `decode` de ida y vuelta | 9.1, 9.2, 9.3 | [ ] Pendiente |
| T4 | `HabitJsonCodec.decode`: datos dañados dan `null` | 8.4, 9.4 | [ ] Pendiente |
| T5 | `HabitRepository`, `HabitStorageException` y `SharedPrefsHabitRepository` | 6.4, 7.1, 8.3, 8.4 | [ ] Pendiente |
| T6 | Providers de hábito y `HabitStore.create`: guardar antes de publicar | 6.3, 6.4, 7.1, 7.2, 7.3, 8.1 | [ ] Pendiente |
| T7 | `PlotSelection.back()` | 1.3, 1.4 | [ ] Pendiente |
| T8 | `PlotSelection` se apaga con hábito creado | 6.5, 6.8, 8.2 | [ ] Pendiente |
| T9 | `centeredOnPlot`: cámara centrada en la parcela | 6.6, 8.1 | [ ] Pendiente |
| T10 | `CityGame.onLoad` con hábito inicial: sin elementos en la parcela y cámara centrada | 8.1, 8.2 | [ ] Pendiente |
| T11 | `CityGame.centerOnPlot` y `HabitSiteComponent`: limpiar y centrar al crear | 6.5, 6.6, 7.2 | [ ] Pendiente |
| T12 | `HabitFormSheet`: contenido inicial | 1.1, 2.1, 3.1, 4.1, 5.1, 6.1 | [ ] Pendiente |
| T13 | `HabitFormSheet`: límites y "Empezar obra" habilitado | 2.3, 3.3, 6.1, 6.2 | [ ] Pendiente |
| T14 | `HabitFormSheet`: selector de hora y formato 12/24 h | 4.2, 4.3, 4.4 | [ ] Pendiente |
| T15 | `HabitFormSheet`: desplazamiento sobre el teclado | 1.5 | [ ] Pendiente |
| T16 | `HabitFormSheet`: "Empezar obra" crea el hábito y "Volver" regresa | 1.3, 3.4, 6.3, 6.7 | [ ] Pendiente |
| T17 | `HabitFormSheet`: error al guardar y reintento | 7.1, 7.3 | [ ] Pendiente |
| T18 | `BottomPanel`: tarjeta, formulario o nada | 1.1, 1.2, 6.5, 6.8, 8.2, 8.3 | [ ] Pendiente |
| T19 | `CityApp` con `BottomPanel`: flujo completo | 1.1, 1.3, 6.5, 6.6, 6.8, 7.2, 8.1, 8.2, 8.3 | [ ] Pendiente |
| T20 | `main`: cargar el hábito antes de `runApp` | 8.1, 8.2, 8.3 (cableado) | [ ] Pendiente |
| T21 | Estilo del formulario según la pantalla aprobada (bloqueada hasta actualizar `design-system.md`) | 1.1, 2.1, 3.1, 4.1, 5.1, 7.1 (estilo) | [ ] Pendiente |
| T22 | Verificación manual en el A55 | 1.5, 4.2, 4.4, 6.6, 8.1 | [ ] Pendiente |

### Cobertura de requisitos

| Criterio | Tarea |
|----------|-------|
| 1.1 | T12 (título y botones), T18 (formulario con `ConfirmedPlot`), T19 (al tocar "Construir acá"), T21 (estilo) |
| 1.2 | T18 |
| 1.3 | T7 (regla), T16 (botón "Volver"), T19 (vuelve "Parcela lista" con sus botones) |
| 1.4 | T7 |
| 1.5 | T15, T22 (teclado real) |
| 2.1 | T12, T21 (estilo) |
| 2.3 | T13 |
| 3.1 | T12, T21 (estilo) |
| 3.3 | T13 |
| 3.4 | T16 |
| 4.1 | T12, T21 (estilo) |
| 4.2, 4.3 | T14, T22 (selector real) |
| 4.4 | T14, T22 (ajuste del dispositivo) |
| 5.1 | T12, T21 (estilo) |
| 6.1 | T12 (inicial), T13 (solo espacios) |
| 6.2 | T13 |
| 6.3 | T6 (estado), T16 (desde el formulario) |
| 6.4 | T5 (escritura), T6 (orden guardar → publicar) |
| 6.5 | T8 (fantasma oculto vía `NoPlot`), T11 (árboles retirados), T18 (formulario oculto), T19 (flujo completo) |
| 6.6 | T9 (matemática), T11 (al crear), T19 (flujo), T22 (en el dispositivo) |
| 6.7 | T16 |
| 6.8 | T8 (regla), T18 (sin bienvenida), T19 (flujo) |
| 7.1 | T5 (excepción), T6 (estado intacto), T17 (mensaje y botón), T21 (estilo del mensaje) |
| 7.2 | T6 (estado intacto), T11 (escena intacta), T19 (flujo) |
| 7.3 | T6, T17 |
| 8.1 | T6 (estado inicial), T9, T10, T19, T20 (cableado), T22 (sin parpadeo) |
| 8.2 | T8, T10 (toque en la escena), T18, T19, T20 |
| 8.3 | T5, T18, T19, T20 |
| 8.4 | T2 (validación de dominio), T4 (codec), T5 (no se borra) |
| 9.1 | T1 (igualdad de la hora), T2, T3 |
| 9.2, 9.3 | T3 |
| 9.4 | T2 (más de 7 días), T4 (repetidos y más de 7) |

## T1 — `ReminderTime`: `==`, `hashCode` y `toString`

**Requisitos:** 9.1 (soporte: sin igualdad no se puede comparar la hora recuperada)
**Depende de:** ninguno

**Descripción:**

En `lib/domain/reminder_time.dart`, agregar `operator ==` (`other is ReminderTime` con mismos `hour` y `minute`), `hashCode` (`Object.hash(hour, minute)`) y `toString()` → `"21:00"`, con dos dígitos en hora y minuto (design.md, ReminderTime). Formato solo de depuración: la interfaz no lo usa. Hoy la clase no tiene ninguno de los tres (compara por identidad). La igualdad es la que usan después las comparaciones de hora de T2, T3, T6 y T16 (`expect(habit.reminder, ReminderTime(7, 30))`). Tests en `test/domain/reminder_time_test.dart`, grupo nuevo `equality and toString`.

**Criterios de aceptación (trazados desde requirements.md):**

- 9.1 (soporte) — dos instancias distintas de `ReminderTime(21, 0)` son iguales y tienen el mismo `hashCode` (`{ReminderTime(21, 0), ReminderTime(21, 0)}` tiene un solo elemento); `ReminderTime(21, 0)` es distinto de `ReminderTime(21, 1)` y de `ReminderTime(20, 0)`. Falla sin `==` (compara identidad) y si `==` mira un solo campo.
- Diseño (`toString`) — `ReminderTime(7, 5).toString() == '07:05'` y `ReminderTime(21, 0).toString() == '21:00'`. Falla si no rellena con ceros.
- Diseño (sin regresiones) — los 3 tests previos de validación de `reminder_time_test.dart` pasan sin cambios; `flutter analyze` sin issues.

**Decision log:**

**Outcome:**

## T2 — `Habit.restore` y `HabitField.completedDates`

**Requisitos:** 8.4, 9.1, 9.4
**Depende de:** T1 (los tests comparan `reminder` con `ReminderTime(21, 0)` por igualdad)

**Descripción:**

En `lib/domain/habit.dart`, agregar `factory Habit.restore({required name, required purpose, required reminder, required plot, required seed, required completedDates})` (design.md, Habit.restore; a diferencia de `create`, `purpose` es obligatorio). Aplica las mismas validaciones de nombre y para qué que `create` reusando la lógica, no duplicándola: `create` pasa a delegar en `restore` con `completedDates: const {}`. Además exige `completedDates.length <= goalDays`; si no, lanza `InvalidHabitException(HabitField.completedDates, …)`. Construye con `Habit._`, que ya copia el `Set` a uno no modificable. En `lib/domain/habit_exceptions.dart`, `HabitField` suma el valor `completedDates` (hoy no hay ningún `switch` sobre `HabitField` que haya que ampliar). La hora no se valida acá: `ReminderTime` ya lanza al construirse (el codec de T4 atrapa esa excepción). Los días repetidos tampoco son un caso de `restore` (recibe un `Set`): los detecta el codec en T4.

Tests en `test/domain/habit_test.dart`, grupo nuevo `Habit.restore`, reusando `throwsInvalid` y con un helper local `restoreWith({name, purpose, dates})` que completa el resto con los datos del ejemplo de design.md (Modelos de datos). Las fechas se arman con `CalendarDate(2026, 12, 9).addDays(i)`.

**Criterios de aceptación (trazados desde requirements.md):**

- 9.1 — `restore` con nombre "Leer 20 minutos", para qué "Para dormir mejor", `ReminderTime(21, 0)`, `Plot(6, 7)`, semilla 1234567 y tres fechas (`2026-12-09`, `2026-12-10`, `2026-12-11`) devuelve un hábito con esos mismos datos (`reminder == ReminderTime(21, 0)`, `completedDates` igual al `Set` recibido), `completedCount == 3` y `stage == stageFor(3)`.
- 9.1 (borde) — con 7 fechas consecutivas desde `2026-12-09`, `restore` funciona, `completedCount == 7` e `isCompleted` es verdadero.
- 9.4 — con 8 fechas consecutivas desde `2026-12-09` (y el resto de los datos válidos), `restore` lanza `InvalidHabitException` con `field == HabitField.completedDates`. Falla si se usa `<` en vez de `<=` (el caso de 7 fallaría) o si falta el chequeo.
- 8.4 (validaciones de `create`) — `restore` con nombre `''`, con nombre `'   '` o con nombre de 25 caracteres lanza `InvalidHabitException` con `field == HabitField.name`; con para qué de 91 caracteres, con `field == HabitField.purpose`. Nombre `'  Leer  '` y para qué `'  Para dormir  '` quedan `'Leer'` y `'Para dormir'`, como en `create`.
- Diseño (sin duplicar) — en `habit.dart` los chequeos de largo de nombre y para qué aparecen una sola vez (`create` no tiene validaciones propias; se revisa al cerrar la tarea y se anota en el Decision log).
- Diseño (sin regresiones) — los tests previos de `habit_test.dart` y `reminder_time_test.dart` pasan sin cambios; `flutter analyze` sin issues.

**Decision log:**

**Outcome:**

## T3 — `HabitJsonCodec`: `encode` y `decode` de ida y vuelta

**Requisitos:** 9.1, 9.2, 9.3
**Depende de:** T1, T2

**Descripción:**

Crear `lib/data/habit_json_codec.dart` con `abstract final class HabitJsonCodec` (`static const version = 1`, `encode`, `decode`), según design.md (HabitJsonCodec, Modelos de datos). `encode` escribe exactamente `v`, `name`, `purpose`, `reminder: {hour, minute}`, `plot: {x, y}`, `seed` y `completedDates` como lista de `CalendarDate.toString()` ordenada (para que la salida sea determinista; `CalendarDate` no es `Comparable`, así que se ordenan los textos `AAAA-MM-DD`, cuyo orden alfabético coincide con el cronológico). `decode` lee ese formato, parsea las fechas `AAAA-MM-DD` con un parser propio del codec (privado; `CalendarDate` no tiene `parse` y no se le agrega) y reconstruye con `Habit.restore`. En esta tarea solo el camino feliz; los datos dañados son T4. Como es el primer archivo de `lib/data/`, borrar `lib/data/.gitkeep` en esta tarea. Crea la carpeta `test/data/` (todavía no existe) con `test/data/habit_json_codec_test.dart`. Como `Habit` no tiene `==`, los tests comparan campo por campo (un helper local `expectSameHabit`: `name`, `purpose`, `reminder`, `plot`, `seed`, `completedDates` y `stage`). Los hábitos de prueba se arman con `Habit.restore` (T2) con los datos del ejemplo de design.md (Modelos de datos).

**Criterios de aceptación (trazados desde requirements.md):**

- 9.1 — un hábito restaurado con nombre "Leer 20 minutos", para qué "Para dormir mejor", `ReminderTime(21, 0)`, `Plot(6, 7)`, semilla 1234567 y tres fechas (`2026-12-09`, `2026-12-10`, `2026-12-11`), pasado por `decode(encode(h))`, no es `null` y tiene nombre, para qué, `reminder`, `plot`, `seed` y `completedDates` iguales, y el mismo `stage`. Falla si `encode` u `decode` omite o confunde un campo (por ejemplo, `x` con `y`).
- 9.1 (sin días) — un hábito sin fechas cumplidas vuelve con `completedDates` vacío.
- 9.1 (formato) — `decode` del JSON de ejemplo de design.md (Modelos de datos), copiado literal en el test, da el hábito "Leer 20 minutos" / "Para dormir mejor" con `ReminderTime(21, 0)`, `Plot(6, 7)`, semilla 1234567 y las fechas `{CalendarDate(2026, 12, 9), CalendarDate(2026, 12, 10)}`. Fija el formato guardado independientemente de `encode`.
- 9.2 — un hábito con nombre `'Café ☕ y 📚'` (tildes y emojis) y para qué vacío vuelve con el texto idéntico y el para qué `''`.
- 9.3 — `jsonDecode(encode(h))` es un mapa con claves exactamente `{v, name, purpose, reminder, plot, seed, completedDates}`, `v == HabitJsonCodec.version == 1`, `reminder` con claves exactamente `{hour, minute}`, `plot` con exactamente `{x, y}` y `completedDates` una lista de textos `AAAA-MM-DD`; no hay ninguna clave de estado del edificio. Falla si se agrega `stage` u otra clave.
- Diseño (determinista) — un hábito restaurado con las fechas en un `Set` armado fuera de orden (`2026-12-11`, `2026-12-09`, `2026-12-10`) se codifica con `completedDates == ['2026-12-09', '2026-12-10', '2026-12-11']`.
- Diseño (capas) — `habit_json_codec.dart` importa solo `dart:convert` y `lib/domain/`; `flutter analyze` sin issues.

**Decision log:**

**Outcome:**

## T4 — `HabitJsonCodec.decode`: datos dañados dan `null`

**Requisitos:** 8.4, 9.4
**Depende de:** T3

**Descripción:**

`decode` devuelve `null` (nunca lanza) para JSON inválido, versión desconocida, campos faltantes o de tipo incorrecto, fechas inválidas y datos que el dominio rechaza (design.md, Manejo de errores). Se sugiere validar la forma con patrones de Dart 3 (`case {'v': 1, 'name': String name, …}`) en vez de atrapar `TypeError` de un `as`, y atrapar solo `FormatException` (de `jsonDecode`) e `InvalidHabitException` (del dominio o de `ReminderTime`). Una fecha es válida si respeta `AAAA-MM-DD` y `DateTime(a, m, d)` no la normaliza a otro día (`2026-02-30` es inválida). Una lista de fechas con repetidos es dato dañado (9.4), aunque el `Set` los colapsaría: el codec compara el largo de la lista con el del `Set` y devuelve `null` él mismo (no es un caso de `Habit.restore`, ver T2). Las fechas inválidas también las rechaza el codec directamente. Tests en `test/data/habit_json_codec_test.dart`, grupo `damaged data`, un caso por fila: cada caso parte del mapa del JSON de ejemplo de design.md (Modelos de datos), cambia o quita una sola clave y lo pasa por `jsonEncode`, así el único defecto es el que se prueba (un caso de control comprueba que el mapa sin cambios da un hábito no nulo).

**Criterios de aceptación (trazados desde requirements.md):**

- 8.4 (JSON) — `decode('no es json')`, `decode('')`, `decode('[]')` y `decode('null')` dan `null`.
- 8.4 (versión) — el JSON de ejemplo con `"v": 2` y sin `v` da `null`.
- 8.4 (campos) — sin `name`, con `name` numérico, sin `purpose`, sin `plot`, con `seed` como texto, con `reminder` sin `minute`, con `completedDates` como texto (`"2026-12-09"`) y con un número dentro de `completedDates` dan `null`. El caso sin `purpose` falla si `decode` lo completa con `''` en vez de tratarlo como dato dañado.
- 8.4 (dominio) — con `"hour": 25`, con un nombre de 25 caracteres visibles, con nombre `"   "` y con un para qué de 91 caracteres da `null`. Falla si `decode` no atrapa `InvalidHabitException` (de `ReminderTime` o de `Habit.restore`).
- 8.4 (fechas) — con `"2026-02-30"`, con `"2026-12-9"` y con `"ayer"` en `completedDates` da `null`. El primero falla si el parser acepta lo que `DateTime` normaliza (daría `2026-03-02`).
- 9.4 — con 8 fechas distintas y con `["2026-12-09", "2026-12-09"]` da `null`. El segundo falla si el codec convierte la lista a `Set` sin comparar longitudes.
- Diseño (nunca lanza) — ningún caso del grupo lanza: todos se escriben como `expect(HabitJsonCodec.decode(s), isNull)`, que falla si `decode` deja escapar `FormatException`, `TypeError` o `InvalidHabitException`.
- Diseño (sin regresiones) — los tests de T3 siguen pasando; `flutter analyze` sin issues.

**Decision log:**

**Outcome:**

## T5 — `HabitRepository`, `HabitStorageException` y `SharedPrefsHabitRepository`

**Requisitos:** 6.4, 7.1, 8.3, 8.4
**Depende de:** T4

**Descripción:**

Dominio: crear `lib/domain/habit_repository.dart` con `abstract interface class HabitRepository` (`Habit? load()`, `Future<void> save(Habit)`, con los comentarios de design.md) y agregar `HabitStorageException implements Exception` a `lib/domain/habit_exceptions.dart`, junto a las otras dos, con `toString` legible (design.md, HabitRepository). La interfaz y la excepción no tienen test propio (no pueden fallar solas): las ejercita esta implementación y el falso de T6.

Data: crear `lib/data/shared_prefs_habit_repository.dart` con `SharedPrefsHabitRepository(SharedPreferences)` y `static const key = 'habit'` (design.md, SharedPrefsHabitRepository). `load` lee la clave y la pasa por `HabitJsonCodec.decode`; no lanza y no borra nada. Ojo: `SharedPreferences.getString` (2.5.6) hace `as String?` y lanza `TypeError` si la clave guarda otro tipo; `load` lee con `_prefs.get(key)` y trata como dato dañado cualquier valor que no sea `String`. `save` escribe `HabitJsonCodec.encode` y lanza `HabitStorageException` si `setString` devuelve `false` o lanza (atrapa la excepción y lanza la propia). Usa la API `SharedPreferences` (la de `getInstance`). `lib/data/.gitkeep` ya lo borra T3.

Tests en `test/data/shared_prefs_habit_repository_test.dart` (la carpeta la crea T3), con `SharedPreferences.setMockInitialValues(...)` y `await SharedPreferences.getInstance()` por test. Los hábitos de prueba se arman con `Habit.restore` (T2) con los datos del ejemplo de design.md (Modelos de datos) y se comparan campo por campo, como en T3. Para los fallos de escritura, un falso local `class _FailingPrefs implements SharedPreferences` que sobreescribe `setString` (devuelve `false` en un caso, lanza en otro) y `noSuchMethod` para el resto: no hace falta sumar `shared_preferences_platform_interface` como dependencia.

**Criterios de aceptación (trazados desde requirements.md):**

- 8.3 — con valores iniciales vacíos, `load()` da `null`.
- 6.4 — después de `await save(h)` (con `h` con días cumplidos), `prefs.getString('habit')` es `HabitJsonCodec.encode(h)`, y un `SharedPrefsHabitRepository` nuevo sobre la misma instancia devuelve con `load()` un hábito con los mismos datos (nombre, para qué, `reminder`, `plot`, `seed`, `completedDates`). Falla si `save` no escribe o usa otra clave.
- 6.4 (reemplazo) — dos `save` seguidos con hábitos distintos dejan en `load()` el segundo.
- Diseño (lectura) — con el JSON de ejemplo de design.md como valor inicial de `'habit'`, `load()` da el hábito "Leer 20 minutos" (fija que `load` lee la clave `'habit'`, no solo lo que escribió `save`).
- 8.4 — con `{'habit': 'basura'}` iniciales, `load()` da `null` y `prefs.getString('habit')` sigue siendo `'basura'`. Falla si `load` borra lo dañado.
- 8.4 (tipo) — con `{'habit': 42}` iniciales, `load()` da `null` sin lanzar y `prefs.get('habit')` sigue siendo `42`. Falla si `load` usa `getString` (lanza `TypeError`).
- 7.1 (soporte) — con `_FailingPrefs` que devuelve `false`, `save` lanza `HabitStorageException`; con `_FailingPrefs` que lanza, también (no se filtra la excepción original). Falla si `save` ignora el `false`.
- Diseño (capas) — `shared_preferences` se importa solo en `lib/data/` (búsqueda en `lib/`, sin test); `habit_repository.dart` es Dart puro; `flutter analyze` sin issues.

**Decision log:**

**Outcome:**

## T6 — Providers de hábito y `HabitStore.create`: guardar antes de publicar

**Requisitos:** 6.3, 6.4, 7.1, 7.2, 7.3, 8.1
**Depende de:** T5

**Descripción:**

Crear `lib/game/habit/habit_providers.dart` (carpeta nueva; design.md, Providers de hábito) con `habitRepositoryProvider` (lanza `UnimplementedError('overridden in main')` si no se sobreescribe), `initialHabitProvider` (`null` por defecto), `habitSeedProvider` (`() => Random().nextInt(1 << 31)`), `HabitStore extends Notifier<Habit?>` con `build() => ref.read(initialHabitProvider)` y `Future<void> create({required name, required purpose, required reminder, required plot})`, y `habitStoreProvider` (`NotifierProvider<HabitStore, Habit?>(HabitStore.new)`, mismo patrón que `plotSelectionProvider`). `create` arma `Habit.create(name: …, purpose: …, reminder: …, plot: …, seed: ref.read(habitSeedProvider)())`, espera `ref.read(habitRepositoryProvider).save(habit)` y recién entonces hace `state = habit`; si `save` lanza `HabitStorageException`, la deja salir y el estado no cambia. El archivo importa solo `dart:math`, `flutter_riverpod` y `lib/domain/` (nada de `lib/ui/` ni `lib/data/`).

Crear `test/game/habit/fake_habit_repository.dart`: `FakeHabitRepository implements HabitRepository` en memoria, con:

- `Habit? saved` — el último hábito cuyo `save` terminó bien (no cambia si `save` falla o sigue pendiente).
- `int saveCount` — cantidad de llamadas a `save`, incluidas las que fallan; se incrementa al entrar.
- `bool failNext` — si es verdadero, el próximo `save` lanza `HabitStorageException` y lo vuelve a `false`.
- `Completer<void>? pending` — si no es `null`, `save` espera su `future` antes de terminar (para probar el orden).
- `load()` devuelve `saved`.

Lo reutilizan T8, T10, T11 y T16–T19. Tests en `test/game/habit/habit_providers_test.dart`, con `ProviderContainer.test(overrides: [habitRepositoryProvider.overrideWithValue(fake), habitSeedProvider.overrideWithValue(() => 42)])` (técnica de `plot_selection_test.dart`). Los hábitos para `initialHabitProvider` se arman con `Habit.create` (no hace falta `restore`).

**Criterios de aceptación (trazados desde requirements.md):**

- 8.1 (estado inicial) — sin override de `initialHabitProvider`, `habitStoreProvider` es `null`; con `initialHabitProvider.overrideWithValue(h)`, es el mismo `h` (`same(h)`) y `fake.saveCount == 0` (leer el estado inicial no guarda).
- 6.3 — `await create(name: '  Leer  ', purpose: '  Para dormir  ', reminder: ReminderTime(7, 30), plot: Plot(4, 7))` deja en el estado un hábito con nombre `'Leer'`, para qué `'Para dormir'`, `reminder == ReminderTime(7, 30)`, `plot == Plot(4, 7)`, `seed == 42` y `completedDates` vacío; `fake.saved` es ese mismo hábito (`same`) y `saveCount == 1`.
- 6.4 — con `fake.pending = Completer()`, después de llamar a `create` sin esperarlo (y un `await Future<void>.delayed(Duration.zero)`), `saveCount == 1` y el estado sigue `null`; al completar `pending` y esperar el `Future` de `create`, el estado es el hábito. Falla si `create` publica antes de que `save` termine.
- 7.1 / 7.2 — con `fake.failNext = true`, `create(...)` termina con `throwsA(isA<HabitStorageException>())`, el estado sigue `null` y `fake.saved` sigue `null`. Falla si `create` atrapa la excepción o publica antes de guardar.
- 7.3 — después de ese fallo, un segundo `create` con los mismos datos (el falso ya funciona: `failNext` volvió a `false`) deja el hábito en el estado y `saveCount == 2`.
- Diseño (semilla) — sin override de `habitSeedProvider`, 100 llamadas a la función que devuelve están todas en `[0, 2^31)`.
- Diseño (capas) — `habit_providers.dart` no importa nada de `lib/ui/` ni de `lib/data/` (búsqueda, sin test); `flutter analyze` sin issues y los tests previos pasan.

**Decision log:**

**Outcome:**

## T7 — `PlotSelection.back()`

**Requisitos:** 1.3, 1.4
**Depende de:** ninguno

**Descripción:**

En `lib/game/plot/plot_selection.dart`, agregar `void back()`: de `ConfirmedPlot(plot)` pasa a `ChoosingPlot(plot)`; en cualquier otro estado no hace nada (design.md, PlotSelection). Tests en `test/game/plot/plot_selection_test.dart`, grupo `back`, con la misma técnica de los tests existentes (`ProviderContainer.test()` del `setUp`, las constantes `valid` = `Plot(4, 7)` e `invalid` = `Plot(15, 5)` del archivo, y `ConfirmedPlot` alcanzado con `select` + `confirm`). Sin hábito todavía: el cruce con `habitStoreProvider` es T8.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.3 / 1.4 — desde `ConfirmedPlot(Plot(4, 7))`, `back()` da `ChoosingPlot(Plot(4, 7))`, y después `confirm()` vuelve a `ConfirmedPlot(Plot(4, 7))`; en un segundo caso, después de `back()`, `select(Plot(10, 2))` da `ChoosingPlot(Plot(10, 2))` (la elección quedó abierta de verdad). Falla si `back` pasa a `NoPlot` (perdería la parcela) o no cambia nada.
- 1.4 — `back()` desde `NoPlot` deja `NoPlot`; desde `ChoosingPlot(Plot(4, 7))` y desde `ChoosingPlot(Plot(15, 5))` (inválida) deja el mismo estado. Falla si `back` no mira el estado (por ejemplo, si actúa como `cancel` desde `ChoosingPlot`).
- Diseño (sin regresiones) — los 11 tests previos de `plot_selection_test.dart` pasan sin cambios.

**Decision log:**

**Outcome:**

## T8 — `PlotSelection` se apaga con hábito creado

**Requisitos:** 6.5, 6.8, 8.2
**Depende de:** T6

**Descripción:**

En `lib/game/plot/plot_selection.dart`, `PlotSelection.build()` hace `ref.watch(habitStoreProvider)` y devuelve `NoPlot` (con o sin hábito: el `watch` es lo que hace que la selección se reconstruya al crearse el hábito). `select` no hace nada si `ref.read(habitStoreProvider) != null`, además de la regla actual con `ConfirmedPlot` (design.md, PlotSelection). `plot_selection.dart` suma el import relativo `../habit/habit_providers.dart` (`lib/game/habit/habit_providers.dart`, de T6): las dos piezas quedan en `lib/game/` y la escena no importa nada de `lib/ui/`. `GhostPlotComponent` y `CityGame.onTapUp` no cambian.

Tests en `test/game/plot/plot_selection_test.dart`, grupo `with a habit`, con `FakeHabitRepository` de `test/game/habit/fake_habit_repository.dart` (T6). Cada test del grupo arma su propio `ProviderContainer.test(overrides: [...])` en vez del contenedor del `setUp`: `habitRepositoryProvider.overrideWithValue(fake)` en los casos que llaman a `create`, e `initialHabitProvider.overrideWithValue(h)` en el de hábito inicial, con `h` armado con `Habit.create` (como en T6). `create` se llama con `container.read(habitStoreProvider.notifier).create(name: 'Leer', purpose: '', reminder: ReminderTime(21, 0), plot: Plot(4, 7))`. Los tests previos siguen con el contenedor sin overrides: `habitStoreProvider` arranca en `null` sin leer `habitRepositoryProvider`, así que no lanza `UnimplementedError`.

**Criterios de aceptación (trazados desde requirements.md):**

- 8.2 / 6.8 (regla) — con `initialHabitProvider` sobreescrito con un hábito, el estado inicial es `NoPlot` y `select(Plot(4, 7))` lo deja en `NoPlot`. Falla si `select` no mira el hábito.
- 6.5 (regla) — sin hábito inicial, `select(Plot(4, 7))` + `confirm()` da `ConfirmedPlot(Plot(4, 7))`; después de `await create(...)` con el falso, la selección es `NoPlot` y un nuevo `select(Plot(10, 2))` la deja en `NoPlot`. Falla si `build` lee el hábito con `ref.read` en vez de `ref.watch` (quedaría `ConfirmedPlot`).
- Diseño (guarda del fallo) — con `fake.failNext = true`, desde `ConfirmedPlot(Plot(4, 7))`, `create(...)` termina con `throwsA(isA<HabitStorageException>())` y la selección sigue en `ConfirmedPlot(Plot(4, 7))` (el formulario debe seguir visible para el reintento de 7.3, T17). Falla si la selección se apaga por intentar crear y no por el hábito publicado.
- Diseño (capas) — `plot_selection.dart` no importa nada de `lib/ui/` (búsqueda, sin test).
- Diseño (sin regresiones) — los tests previos de `plot_selection_test.dart` (sin overrides, incluido el grupo `back` si T7 ya está hecha) y de `ghost_plot_component_test.dart` pasan sin cambios; `flutter analyze` sin issues.

**Decision log:**

**Outcome:**

## T9 — `centeredOnPlot`: cámara centrada en la parcela

**Requisitos:** 6.6, 8.1
**Depende de:** ninguno

**Descripción:**

En `lib/game/iso/camera_math.dart`, agregar `CameraView centeredOnPlot(Plot plot, double zoom)` con el comentario de design.md (centeredOnPlot): centro en `clampToMap(tileToWorld(Point(plot.x + half, plot.y + half)))` con `half = MapConfig.plotSize / 2` (el medio del 2×2; no un `1.0` fijo), y `zoom` devuelto tal cual, sin `clampZoom`. Suma el import relativo `../../domain/plot.dart` (`camera_math.dart` sigue sin imports de Flutter ni Flame). Tests en `test/game/iso/camera_math_test.dart`, grupo nuevo `centeredOnPlot`, con `isPointCloseTo` de `point_matchers.dart` sobre `view.center` y `view.zoom` comparado aparte (`CameraView` no tiene `==`); el test suma los imports de `package:ciudad_de_habitos/domain/plot.dart` y `package:ciudad_de_habitos/game/map_config.dart` (hoy no los tiene).

Nota del planner: para toda parcela válida (origen 0..14) el centro cae en tiles 1..15, dentro de `[0, 16]`, así que `clampToMap` no cambia nada; el caso de límite se prueba con una parcela fuera del mapa para fijar que el `clamp` está aplicado. Sin `clamp`, ese caso daría `(-736, 272)`.

**Criterios de aceptación (trazados desde requirements.md):**

- 6.6 — `centeredOnPlot(Plot(4, 7), 1.7)` tiene centro `(-96, 208)` (`tileToWorld(5, 8)`) y zoom 1,7. Falla si se centra en el origen de la parcela (`(-96, 176)`, `tileToWorld(4, 7)`) o si confunde `x` con `y` (`(96, 208)`).
- 6.6 (esquinas válidas) — `centeredOnPlot(Plot(0, 0), 0.5)` → centro `(0, 32)` y zoom 0,5; `centeredOnPlot(Plot(14, 14), 2.5)` → centro `(0, 480)` y zoom 2,5.
- 6.6 (límite del mapa) — `centeredOnPlot(Plot(-4, 19), MapConfig.initialZoom)` tiene centro `(-512, 256)` (tile (−3, 20) recortado a (0, 16)) y zoom `MapConfig.initialZoom`. Falla si no se aplica `clampToMap`.
- 8.1 / 6.6 (zoom intacto) — en los cuatro casos anteriores el zoom devuelto es exactamente el recibido (`equals`, no `closeTo`), cada uno con un valor distinto. Falla si la función fija `MapConfig.initialZoom` o un zoom constante.
- Diseño (sin regresiones) — los tests previos de `camera_math_test.dart` pasan sin cambios; `flutter analyze` sin issues.

**Decision log:**

**Outcome:**

## T10 — `CityGame.onLoad` con hábito inicial: sin elementos en la parcela y cámara centrada

**Requisitos:** 8.1, 8.2
**Depende de:** T6 (`initialHabitProvider`, `habitStoreProvider`), T8 (toques ignorados con hábito), T9 (`centeredOnPlot`)

**Descripción:**

En `lib/game/city_game.dart`, `CityGame.onLoad`, después de `await super.onLoad()`, leer `final habit = ref.read(habitStoreProvider);` (import relativo `habit/habit_providers.dart`, es decir `lib/game/habit/habit_providers.dart` de T6; la escena no importa nada de `lib/ui/`). Con hábito: agregar solo los elementos de `decorOutsidePlot(scatterDecor(MapConfig.terrainSeed), habit.plot)` (mismo `touchesPlot` que `clearPlot`, mismo orden) y arrancar con la cámara en `centeredOnPlot(habit.plot, MapConfig.initialZoom)` aplicada con `_apply`. Sin hábito: igual que hoy (centro del mapa, zoom inicial, 45 elementos). `GroundLayer` y `GhostPlotComponent` se agregan igual en los dos casos (el fantasma queda oculto porque la selección es `NoPlot`, T8). Así no se ven árboles que luego desaparecen (design.md, CityGame).

`ref.read` en `onLoad` está verificado en el código de `flame_riverpod` 5.5.5 (`lib/src/consumer.dart`, `widget.dart`) y `flame` 1.38.2 (`game_widget.dart`): `RiverpodGameMixin.onLoad` asigna `ref.game = this` antes de devolver; `ComponentRef.read` va a `game.widgetKey!.currentState`, cuyo `widgetKey` asigna `RiverpodAwareGameWidgetState.initState`; y `game.load()` lo dispara recién el `FutureBuilder` del `build` de `GameWidget` (`loaderFuture`), después de `initState`. Requisito: el `RiverpodAwareGameWidget` debe tener `key` (el harness y `CityApp` ya la pasan). No hace falta pasar el hábito por constructor.

Harness: `pumpCityGame` (`test/game/city_game_harness.dart`) suma un parámetro con nombre opcional `List<Override> overrides = const []` que pasa a `ProviderScope(overrides: overrides, …)`; `Override` se importa de `package:flutter_riverpod/misc.dart` (Riverpod 3). Las llamadas sin argumentos siguen funcionando. Tests en `test/game/city_game_test.dart`, grupo nuevo `with a saved habit`, con `pumpCityGame(tester, overrides: [initialHabitProvider.overrideWithValue(habit)])` y `habit = Habit.create(name: 'Leer', reminder: ReminderTime(21, 0), plot: const Plot(12, 3), seed: 1)` (Plot(12, 3) tiene elementos encima: lo fija el test de `clearPlot` existente). No hace falta `FakeHabitRepository`: `HabitStore.build` solo lee `initialHabitProvider`. El helper `decorIn` del grupo `clearPlot` sube al nivel de `main` para reutilizarlo.

**Criterios de aceptación (trazados desde requirements.md):**

- 8.1 (árboles) — con hábito en `Plot(12, 3)`, `decorIn(game)` es exactamente `decorOutsidePlot(scatterDecor(MapConfig.terrainSeed), Plot(12, 3))` (mismos elementos, mismo orden) y ese largo es menor que 45. Falla si `onLoad` no lee el hábito (habría 45) o si filtra con otra parcela.
- 8.1 (cámara) — con ese hábito, justo después de `pumpCityGame` (sin gestos ni `pump` extra), `camera.viewfinder.position` es `isVectorCloseTo(288, 272)` (`tileToWorld(13, 4)`, el medio de la parcela) y `zoom` es `MapConfig.initialZoom`. Falla si arranca en el centro del mapa `(0, 256)` o en el origen de la parcela (`tileToWorld(12, 3)` = `(288, 240)`).
- 8.2 (escena) — con hábito, `tester.tapAt(const Offset(200, 400))` + `pump` deja `containerOf(tester).read(plotSelectionProvider)` en `const NoPlot()` y el `GhostPlotComponent` del `world` con `isVisible == false`. Falla si el override no llega a la escena (sin hábito el toque daría `ChoosingPlot`).
- Diseño (capas) — `city_game.dart` no importa nada de `lib/ui/` (búsqueda, sin test).
- Diseño (sin regresiones) — sin overrides siguen los 45 `DecorComponent` y la cámara en `(0, 256)`: los tests previos de `city_game_test.dart`, `ghost_plot_component_test.dart` y `city_app_test.dart` pasan sin cambios; `flutter analyze` sin issues.

**Decision log:**

**Outcome:**

## T11 — `CityGame.centerOnPlot` y `HabitSiteComponent`: limpiar y centrar al crear

**Requisitos:** 6.5, 6.6, 7.2
**Depende de:** T10

**Descripción:**

`CityGame` suma `void centerOnPlot(Plot plot)`, que aplica `centeredOnPlot(plot, camera.viewfinder.zoom)`. Crear `lib/game/plot/habit_site_component.dart` con `HabitSiteComponent extends Component with RiverpodComponentMixin` (design.md, HabitSiteComponent): en `onMount` registra con `addToGameWidgetBuild` un `ref.listen(habitStoreProvider, …)` **antes** de `super.onMount()` (lección de plot-selection T6: si se registra después, nunca se copia al juego) que, al pasar de `null` a un hábito, llama a `game.clearPlot(habit.plot)` y `game.centerOnPlot(habit.plot)`. Sin dibujo propio. `CityGame.onLoad` lo agrega al `world`.

Tests en `test/game/plot/habit_site_component_test.dart`, con `pumpCityGame(overrides: [habitRepositoryProvider.overrideWithValue(fake)])`. El hábito se crea con `containerOf(tester).read(habitStoreProvider.notifier).create(...)` seguido de `pump`.

**Criterios de aceptación (trazados desde requirements.md):**

- 6.5 — con `select(Plot(12, 3))` + `confirm()` y `create(... plot: Plot(12, 3))`, después del `pump` ningún `DecorComponent` toca `Plot(12, 3)` y el fantasma está oculto (`NoPlot`, T8).
- 6.6 — con `camera.viewfinder.zoom = 1.7` antes de crear, después del `pump` la posición es `(288, 272)` y el zoom sigue 1,7. Falla si `centerOnPlot` usa `MapConfig.initialZoom`.
- 7.2 — con el falso en modo fallo, `create` lanza y después del `pump` siguen los 45 `DecorComponent` y la cámara en `(0, 256)`.
- Diseño (montaje) — hay exactamente un `HabitSiteComponent` en el `world`. Mutación esperada en el Decision log: registrar el listener después de `super.onMount()` hace fallar 6.5 y 6.6.
- Diseño (sin regresiones) — los tests previos de `city_game_test.dart`, `ghost_plot_component_test.dart` y `city_app_test.dart` pasan (si alguno cuenta los hijos del `world`, se ajusta y se anota).

**Decision log:**

**Outcome:**

## T12 — `HabitFormSheet`: contenido inicial

**Requisitos:** 1.1, 2.1, 3.1, 4.1, 5.1, 6.1
**Depende de:** ninguno

**Descripción:**

Crear `lib/ui/habit_form_sheet.dart` con `HabitFormSheet extends ConsumerStatefulWidget` (design.md, HabitFormSheet) que muestra, en orden y con los roles del tema (`titleMedium`, `bodyMedium`, `labelLarge`) y tokens existentes: título "Nuevo hábito"; etiqueta "¿Qué hábito querés construir?"; `TextField` de una línea con ejemplo "Leer 20 minutos" y `maxLength: Habit.maxNameLength`; etiqueta "¿Para qué?" + "(opcional)"; `TextField` de varias líneas (`minLines: 3`) con ejemplo "Para dormir mejor" y `maxLength: Habit.maxPurposeLength`; ninguno de los dos campos muestra contador (se oculta el que Flutter agrega por defecto con `maxLength`, por ejemplo con `buildCounter` que devuelve `null`); etiqueta "Recordatorio" y el campo de hora (no editable como texto) con 21:00 mostrado con `TimeOfDay.format(context)`; franja "Duración: **7 días**" sin interacción; botones "Volver" y "Empezar obra", este último deshabilitado. Las acciones y el comportamiento son T13–T17; el estilo nuevo (velo, borde de foco, relleno, botón de contorno, sombra, franja) es T21: acá no se fijan colores ni medidas que `context/design-system.md` todavía no define.

Tests en `test/ui/habit_form_sheet_test.dart`, con un helper `pumpForm(tester, {overrides, use24h = true})` que monta `ProviderScope` → `MaterialApp(theme: buildAppTheme(textTheme: testTextTheme))` → `MediaQuery(alwaysUse24HourFormat: use24h)` → `Material` → `HabitFormSheet`, sin `Scaffold`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — se ven "Nuevo hábito", un botón "Volver" y un botón "Empezar obra" (`ButtonStyleButton` ancestros de cada texto).
- 2.1 — se ven "¿Qué hábito querés construir?", el ejemplo "Leer 20 minutos" (como `hintText` del primer `TextField`, con el campo vacío); no aparece ningún texto con forma de contador (`find.textContaining(RegExp(r'^\d+/\d+$'))` no encuentra nada), es decir, el contador por defecto de Flutter no se muestra.
- 3.1 — se ven "¿Para qué?" y "(opcional)", el ejemplo "Para dormir mejor" en un `TextField` con `minLines >= 3` o `maxLines > 1`, y tampoco se muestra su contador por defecto.
- 4.1 — se ven "Recordatorio" y "21:00"; hay exactamente dos `TextField` en el formulario (el de hora no es un campo de texto).
- 5.1 — se ve "Duración: 7 días" (`find.text(..., findRichText: true)` si el número va en negrita con un `TextSpan`) y la franja no contiene `EditableText` ni widgets que respondan a toques (`InkWell`, `GestureDetector`, `ButtonStyleButton`).
- 6.1 (inicial) — "Empezar obra" está deshabilitado (`onPressed == null`) con el nombre vacío.

**Decision log:**

**Outcome:**

## T13 — `HabitFormSheet`: límites y "Empezar obra" habilitado

**Requisitos:** 2.3, 3.3, 6.1, 6.2
**Depende de:** T12

**Descripción:**

Los campos cortan en su límite de caracteres visibles (`maxLength` en Flutter cuenta `text.characters.length`, igual que el dominio), sin contador visible, y "Empezar obra" se habilita cuando `name.trim()` no está vacío (design.md, HabitFormSheet). Tests en `test/ui/habit_form_sheet_test.dart`, grupo `typing`, con `tester.enterText` (pasa por los `inputFormatters`, incluido el de `maxLength`).

**Criterios de aceptación (trazados desde requirements.md):**

- 2.3 — escribir 25 caracteres deja en el campo los primeros 24; con 23 letras más `'📚'` el campo acepta el emoji (24 visibles); con 23 letras más `'👨‍👩‍👧'` (un emoji compuesto) también lo acepta. Falla si el límite usa `text.length` (cortaría antes). En ningún caso aparece un contador.
- 3.3 — escribir 91 caracteres deja 90.
- 6.1 — con el nombre `'   '`, "Empezar obra" sigue deshabilitado.
- 6.2 — con `' a '`, se habilita; al borrar el nombre vuelve a deshabilitarse.

**Decision log:**

**Outcome:**

## T14 — `HabitFormSheet`: selector de hora y formato 12/24 h

**Requisitos:** 4.2, 4.3, 4.4
**Depende de:** T12

**Descripción:**

Tocar el campo de hora llama a `showTimePicker` con la hora elegida como `initialTime`; si devuelve una hora, el campo la muestra; si devuelve `null` (cancelar), no cambia. La hora se muestra con `TimeOfDay.format(context)` (design.md, HabitFormSheet). Tests en `test/ui/habit_form_sheet_test.dart`, grupo `reminder`. Para elegir una hora en el diálogo, pasar a modo de entrada con el ícono de teclado, escribir hora y minuto con `enterText` y confirmar con el botón de aceptar del diálogo. La app no configura `localizationsDelegates`, así que los textos del diálogo salen de `DefaultMaterialLocalizations` ("OK", "Cancel"): los tests los buscan por esos textos o por `MaterialLocalizations.of(context)` y lo anotan (ver HALLAZGOS del planner sobre el idioma del selector).

**Criterios de aceptación (trazados desde requirements.md):**

- 4.2 — tocar el campo abre un `TimePickerDialog` con `initialTime == TimeOfDay(hour: 21, minute: 0)`.
- 4.3 (confirmar) — elegir 7:30 y confirmar muestra "07:30" en el campo (con 24 h); al volver a tocar, el diálogo abre con `initialTime` 7:30.
- 4.3 (cancelar) — elegir 7:30 y cancelar deja "21:00".
- 4.4 — con `alwaysUse24HourFormat: false`, el campo muestra "9:00 PM"; con `true`, "21:00". Falla si el campo arma el texto a mano.

**Decision log:**

**Outcome:**

## T15 — `HabitFormSheet`: desplazamiento sobre el teclado

**Requisitos:** 1.5
**Depende de:** T12

**Descripción:**

El contenido va dentro de un `SingleChildScrollView` con `padding` inferior `MediaQuery.viewInsetsOf(context).bottom` (design.md, HabitFormSheet). Tests en `test/ui/habit_form_sheet_test.dart`, grupo `keyboard`, simulando el teclado con `tester.view.viewInsets = const FakeViewPadding(bottom: 300)` (y `addTearDown(tester.view.reset)`) en una pantalla de 400 × 800.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.5 (sube) — con el teclado de 300, después de `tester.ensureVisible(find.text('Empezar obra'))` el borde inferior del botón queda en `y <= 500` (arriba del teclado). Falla sin el `padding` de `viewInsets`.
- 1.5 (desplaza) — con la pantalla en 400 × 500 y el teclado de 300, el formulario es desplazable: un `drag` hacia arriba cambia la posición de "Nuevo hábito" y no hay errores de overflow (`tester.takeException()` es `null`).
- Diseño (sin teclado) — con `viewInsets` en cero, los tests de T12 pasan sin cambios.

**Decision log:**

**Outcome:**

## T16 — `HabitFormSheet`: "Empezar obra" crea el hábito y "Volver" regresa

**Requisitos:** 1.3, 3.4, 6.3, 6.7
**Depende de:** T6, T7, T13, T14

**Descripción:**

"Empezar obra": la parcela sale de `ref.read(plotSelectionProvider)` (`ConfirmedPlot(plot)`); pone `saving = true` (botón deshabilitado), espera `ref.read(habitStoreProvider.notifier).create(name, purpose, reminder: ReminderTime(hora, minuto), plot)` y, si sigue montado, `saving = false`. "Volver": `ref.read(plotSelectionProvider.notifier).back()` (design.md, HabitFormSheet). El error es T17. Tests en `test/ui/habit_form_sheet_test.dart`, grupo `actions`, con `FakeHabitRepository` y semilla fija por overrides, y la selección llevada a `ConfirmedPlot(Plot(4, 7))` con `select` + `confirm` sobre el contenedor antes de interactuar.

**Criterios de aceptación (trazados desde requirements.md):**

- 6.3 — con nombre `'  Leer  '`, para qué `'  Para dormir  '` y hora 7:30 elegida (técnica de T14), tocar "Empezar obra" deja en `fake.saved` y en `habitStoreProvider` un hábito con `'Leer'`, `'Para dormir'`, `ReminderTime(7, 30)`, `Plot(4, 7)`, semilla 42 y sin días.
- 3.4 — con nombre `'Leer'` y para qué vacío, el hábito se crea con para qué `''`.
- 6.7 — con el `save` del falso pendiente, después de tocar "Empezar obra" el botón está deshabilitado y un segundo toque no llama a `save` (`saveCount == 1`); al completar el guardado, `saveCount` sigue en 1.
- 1.3 — tocar "Volver" deja la selección en `ChoosingPlot(Plot(4, 7))` y no guarda nada (`saveCount == 0`).
- Diseño (montaje) — si el widget se desmonta antes de que termine `create` (lo hace `BottomPanel` al crearse el hábito), no hay `setState` después de `dispose` (sin excepciones en el test de T19).

**Decision log:**

**Outcome:**

## T17 — `HabitFormSheet`: error al guardar y reintento

**Requisitos:** 7.1, 7.3
**Depende de:** T16

**Descripción:**

Si `create` lanza `HabitStorageException`: `saving = false` y `error = true`; el formulario muestra "No se pudo guardar. Probá de nuevo." en `AppColors.coral`, arriba de los botones, con los datos intactos (design.md, Interfaz, Estados). Tests en `test/ui/habit_form_sheet_test.dart`, grupo `save error`, con el falso en modo fallo.

**Criterios de aceptación (trazados desde requirements.md):**

- 7.1 — tras un guardado fallido, se ve "No se pudo guardar. Probá de nuevo." con color `AppColors.coral`, su borde inferior está por encima del borde superior de "Volver", los dos campos conservan lo escrito, la hora sigue la elegida, "Empezar obra" está habilitado y `habitStoreProvider` es `null`.
- 7.1 (sin error) — antes de tocar "Empezar obra" el mensaje no está.
- 7.3 — con el falso funcionando de nuevo, tocar "Empezar obra" crea el hábito como en T16 (`habitStoreProvider` no nulo, `saveCount == 2`).

**Decision log:**

**Outcome:**

## T18 — `BottomPanel`: tarjeta, formulario o nada

**Requisitos:** 1.1, 1.2, 6.5, 6.8, 8.2, 8.3
**Depende de:** T8, T12

**Descripción:**

Crear `lib/ui/bottom_panel.dart` con `BottomPanel extends ConsumerWidget` (design.md, BottomPanel): con hábito (`habitStoreProvider` no nulo), nada; sin hábito y con `ConfirmedPlot`, `HabitFormSheet`; si no, `PlotCard`. `PlotCard` no cambia. Tests en `test/ui/bottom_panel_test.dart`, montado como `HabitFormSheet` en T12.

**Criterios de aceptación (trazados desde requirements.md):**

- 8.3 / 1.2 — sin hábito y con `NoPlot`, se ve la bienvenida de `PlotCard` y no hay `HabitFormSheet`; con `ChoosingPlot(Plot(4, 7))`, se ve "Parcela lista" y no hay `HabitFormSheet`.
- 1.1 — con `ConfirmedPlot(Plot(4, 7))` y sin hábito, hay un `HabitFormSheet` ("Nuevo hábito") y ningún texto de `PlotCard`.
- 8.2 / 6.8 — con `initialHabitProvider` sobreescrito, no hay `PlotCard` ni `HabitFormSheet` (aunque la selección sea `NoPlot`). Falla si `BottomPanel` mira la selección antes que el hábito (mostraría la bienvenida).
- 6.5 — con `ConfirmedPlot(Plot(4, 7))`, después de `create` con el falso y un `pump`, el `HabitFormSheet` ya no está.

**Decision log:**

**Outcome:**

## T19 — `CityApp` con `BottomPanel`: flujo completo

**Requisitos:** 1.1, 1.3, 6.5, 6.6, 6.8, 7.2, 8.1, 8.2, 8.3
**Depende de:** T11, T16, T17, T18

**Descripción:**

En `lib/ui/city_app.dart`, el `Align` de abajo muestra `BottomPanel` en vez de `PlotCard` (design.md, BottomPanel). `pumpCityApp` (`test/ui/city_app_test.dart`) suma un parámetro opcional `overrides`. El test existente `tap, confirm, then further taps change nothing` hoy espera que tras "Construir acá" no haya tarjeta: ahora aparece el formulario, que puede tapar `Offset(200, 400)`; se actualiza para esperar el formulario y para tocar la escena en un punto fuera del formulario, y se anota en el Decision log. Tests en `test/ui/city_app_test.dart`, grupo `habit form`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — `tapAt(Offset(129.6, 352))`, tocar "Construir acá" y `pump`: se ve "Nuevo hábito" con "Volver" y "Empezar obra".
- 1.3 — desde ahí, tocar "Volver": no está el formulario, se ven "Parcela lista", "Construir acá" y "Cancelar", la selección es `ChoosingPlot(Plot(4, 7))` y el fantasma sigue en `Plot(4, 7)`.
- 6.5 / 6.6 — con el falso, seleccionar `Plot(12, 3)` vía `containerOf(tester)` (queda fuera de la pantalla con la cámara inicial), tocar "Construir acá", escribir `'Leer'` y tocar "Empezar obra" (`pump` hasta que termine): no hay formulario ni bienvenida, ningún `DecorComponent` toca `Plot(12, 3)`, el fantasma está oculto y la cámara está en `(288, 272)` con zoom 1.
- 6.8 — después, un toque en la escena no muestra ninguna parcela ni tarjeta.
- 7.2 — con el falso en modo fallo, el mismo recorrido deja el formulario con el error, los 45 `DecorComponent` y la cámara en `(0, 256)`.
- 8.1 / 8.2 — con `initialHabitProvider` sobreescrito con un hábito en `Plot(12, 3)`: no hay bienvenida ni formulario, ningún elemento toca la parcela, la cámara arranca en `(288, 272)` y un toque en la escena no muestra nada.
- 8.3 — sin overrides, el test existente de la bienvenida pasa sin cambios.

**Decision log:**

**Outcome:**

## T20 — `main`: cargar el hábito antes de `runApp`

**Requisitos:** 8.1, 8.2, 8.3 (cableado)
**Depende de:** T5, T6, T19

**Descripción:**

`lib/main.dart` pasa a `Future<void> main() async` según design.md (main): `WidgetsFlutterBinding.ensureInitialized()`, `SharedPrefsHabitRepository(await SharedPreferences.getInstance())` y `ProviderScope(overrides: [habitRepositoryProvider.overrideWithValue(repo), initialHabitProvider.overrideWithValue(repo.load())], child: const CityApp())`.

Sin test automático propio: `main` monta `CityApp` sin `textTheme`, así que en `flutter test` dispara la descarga de Nunito de `google_fonts`; la lectura (T5) y el arranque con hábito (T19) ya están probados por separado. Se verifica con `flutter analyze`, con `flutter test` sin regresiones y en el A55 (T22). Si quien ejecuta encuentra una forma barata de probar `main` sin red, la agrega y la anota.

**Criterios de aceptación (trazados desde requirements.md):**

- 8.1–8.3 (cableado) — `main.dart` sobreescribe `habitRepositoryProvider` y `initialHabitProvider` con el repositorio y su `load()`, antes de `runApp`; `flutter run` en el A55 arranca sin errores con y sin hábito guardado (se comprueba en T22).
- Diseño (capas) — `main.dart` es el único archivo fuera de `lib/data/` que importa `shared_preferences` (búsqueda en `lib/`); `flutter analyze` sin issues y `flutter test` pasa completo.

**Decision log:**

**Outcome:**

## T21 — Estilo del formulario según la pantalla aprobada

**Requisitos:** 1.1, 2.1, 3.1, 4.1, 5.1, 7.1 (estilo)
**Depende de:** T12–T19. **Precondición:** los elementos "nuevo para la app" de design.md (Pantallas) están en `context/design-system.md` y anotados en `context/decisions.md`, con aprobación del usuario. Hasta entonces esta tarea no se ejecuta y sus criterios no están cerrados: el planner los completa con los valores del design system en la iteración de T21.

**Descripción:**

Aplicar el estilo de `screens/habit-form.png` (design.md, Pantallas, elementos 1–13) con los tokens del design system, sin inventar valores: velo oscuro sobre el mapa detrás del sheet (elemento 1; definir en el DS qué widget lo pinta, probablemente `BottomPanel` cuando muestra el formulario, y si absorbe los toques); sheet `cream` con esquinas superiores de 24 y grab handle de 44×5 (ya en el DS); título del sheet más grande que `titleMedium` (según el rol que defina el DS); inputs de radio 14 con borde `checkboxBorder`, relleno blanco y borde de foco naranja oscuro; campo de hora con campana y reloj; franja de duración `peach` con ícono de calendario naranja; botón secundario de contorno con fondo `cream`; botón principal naranja con sombra inferior sólida; botones en forma de píldora; mensaje de error `coral`. Los tokens nuevos se agregan a `AppColors`/`AppShapes` en esta tarea. Tests de estilo en `test/ui/habit_form_sheet_test.dart` (y `bottom_panel_test.dart` para el velo), con la técnica de `plot_card_test.dart` (decoraciones, `TextStyle` y `ButtonStyle` resueltos).

**Criterios de aceptación (trazados desde requirements.md):**

- Pendientes de los valores de `context/design-system.md`. Mínimo esperado: un criterio por elemento 1–13 de design.md (Pantallas) con su token, más los roles tipográficos del tema cambiando solo el color.
- Diseño (sin regresiones) — los tests de comportamiento de T12–T19 pasan sin cambios.

**Decision log:**

**Outcome:**

## T22 — Verificación manual en el A55

**Requisitos:** 1.5, 4.2, 4.4, 6.6, 8.1
**Depende de:** T1–T21

**Descripción:**

Tarea sin test automático (design.md, Estrategia de testing, Manual en el A55). Cubre lo que los tests no pueden medir en el dispositivo real: teclado, selector de hora nativo, persistencia entre aperturas reales y ausencia de parpadeo. Los pasos los hace el usuario; quien ejecuta la tarea los guía de a uno y anota la respuesta.

1. **Arranque limpio (`flutter run` en el Samsung A55).** Si ya hay un hábito guardado de pruebas anteriores, borrar los datos de la app (Ajustes → Aplicaciones → Ciudad de Hábitos → Almacenamiento → Borrar datos). Ver la bienvenida y los árboles completos.
2. **Formulario.** Tocar una parcela válida → "Construir acá" → ver el formulario y compararlo con `screens/habit-form.png`. Tocar "Volver" y comprobar que vuelve "Parcela lista" con la misma parcela; volver a "Construir acá".
3. **Teclado.** Tocar el nombre y después el para qué: con el teclado abierto, los campos y "Empezar obra" se pueden alcanzar desplazando, nada queda tapado sin remedio.
4. **Hora.** Tocar el campo de hora: se abre el selector nativo en 21:00. Cancelar (queda 21:00); volver a abrir, elegir otra hora y aceptar (se ve la nueva). Comprobar que el formato coincide con el ajuste de 12/24 h del teléfono; si es posible, cambiar el ajuste y volver a mirar.
5. **Crear.** Escribir un nombre con un emoji, tocar "Empezar obra": el formulario desaparece, los árboles de la parcela ya no están, la cámara queda centrada en la parcela con el mismo zoom y tocar el terreno no hace nada.
6. **Reabrir.** Cerrar la app del todo (quitarla de recientes) y abrirla desde el ícono: la escena arranca sin árboles en la parcela y centrada en ella, sin que se vean árboles que después desaparecen ni un salto de cámara; sin bienvenida ni formulario.
7. **Cierre.** `flutter analyze && flutter test`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.5 — en el paso 3, el usuario confirma que el formulario sube sobre el teclado y que todo se puede alcanzar desplazando.
- 4.2 / 4.4 — en el paso 4, el selector nativo abre con la hora elegida y el campo respeta el formato 12/24 h del dispositivo.
- 6.6 — en el paso 5, la parcela queda en el centro de la pantalla y el zoom no cambia.
- 8.1 — en el paso 6, la parcela arranca limpia y centrada, sin parpadeo de árboles ni salto de cámara al abrir, y sin bienvenida ni formulario (el hábito sobrevivió al cierre real).
- Fidelidad — el usuario confirma que el formulario se corresponde con `screens/habit-form.png` (después de T21).
- Cierre — `flutter analyze && flutter test` pasa, y T22 no deja cambios en `lib/`, `test/` ni `android/`.

**Decision log:**

**Outcome:**
