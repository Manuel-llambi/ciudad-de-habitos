# Tareas — Herramientas de prueba

**Estado:** Aprobado (2026-12-28)
**Fecha:** 2026-12-28
**Requisitos:** ./requirements.md
**Diseño:** ./design.md

## Resumen de tareas

Cada tarea es un ciclo TDD (test que falla → implementación → test que pasa). Verificación de cada tarea: `flutter analyze && flutter test`. Los tests viven en `test/`, espejando `lib/` (`test/domain/`, `test/data/`, `test/game/habit/`, `test/ui/`).

Estado del código al planificar (2026-12-28, rama `feat/dev-tools`): no hay nada de esta feature. Ya existen `Habit._withCompletedDates`, `Habit.complete` y `Habit.uncomplete` (`lib/domain/habit.dart`), `CalendarDate.addDays` (`lib/domain/calendar_date.dart`), `HabitRepository` con `load` y `save` (`lib/domain/habit_repository.dart`), `SharedPrefsHabitRepository` con la clave `habit` (`lib/data/shared_prefs_habit_repository.dart`), `HabitStore.toggleToday` con el patrón publicar → guardar → deshacer si `identical` (`lib/game/habit/habit_providers.dart`), `habitDetailProvider` (`lib/game/habit/habit_detail.dart`), `toggleTodayOrToast` con el `ToastMessage` de §7.9 escrito adentro (`lib/ui/habit_toggle.dart`), `toastProvider` y `ToastHost`, y `CityApp` con el `Stack` escena · `BuildingBadgeLayer` · `BottomPanel` · `ToastHost` (`lib/ui/city_app.dart`). `main()` monta un `ProviderScope` con `habitRepositoryProvider` e `initialHabitProvider` sobre `const CityApp()`. Todavía no existen `app_root.dart`, `dev_tools_button.dart`, `dev_tools_actions.dart` ni `dev_tools_texts.dart`. `HabitRepository` lo implementan solo `SharedPrefsHabitRepository` y `FakeHabitRepository` (`test/game/habit/fake_habit_repository.dart`, con `saved`, `saveCount`, `failNext` y `pending`). Los tests de la app usan `pumpCityApp` (`test/ui/city_app_test.dart`) y `pumpMain` (`test/main_test.dart`, corre el `main()` real; en los tests `kDebugMode` vale `true`).

`context/decisions.md`, `context/design-system.md` ("Regla de origen") y `context/spec.md` §5.11 ya tienen lo que pide design.md (commit 26ae434); no hace falta tarea de contexto previa. Solo queda, al cerrar la feature, el link de la fila de §8 (T14).

Ninguna tarea usa `ds_ui`: el botón y el menú son los de Flutter (`PopupMenuButton`, `PopupMenuItem`), por decisión de design.md.

Algunas tareas de integración (T10b, T12, T13) prueban comportamiento que sale de piezas hechas antes y pueden quedar en verde apenas se escribe el test. En ese caso se prueba el test con una mutación revertida (por ejemplo, sacar la `key` del `ProviderScope` en T10b) y se anota en el Decision log, como en T1 de `docs/specs/2026-12-22-habit-detail/tasks.md`.

| ID | Tarea | Requisitos | Estado |
|----|-------|------------|--------|
| T1 | `Habit.shiftedBackOneDay()`: corre las fechas un día atrás | 2.1 (soporte), 2.2 (soporte), 2.3, 2.4, 2.5, 2.6 (soporte) | [x] Hecho |
| T2 | `HabitRepository.clear()`: `SharedPrefsHabitRepository` y `FakeHabitRepository` | 3.2, 3.5, 3.6 (soporte) | [x] Hecho |
| T3 | `HabitStore.advanceDay()`: publica, guarda y deshace si falla | 2.1, 2.2, 2.6, 2.7 (soporte), 2.8 (vuelta atrás), 2.9 (store) | [x] Hecho |
| T4 | `saveErrorToast` compartido y `advanceDayOrToast` | 2.8 | [x] Hecho |
| T5 | `appRestartProvider` y `resetOrToast` | 3.1 (soporte), 3.5 (soporte), 3.6 | [x] Hecho |
| T6 | `DevToolsButton`: llave inglesa arriba a la derecha, zona táctil y etiqueta | 1.1, 1.3, 1.5 | [x] Hecho |
| T7 | `CityApp.showDevTools`: el botón solo se monta en `debug` | 1.1, 1.2 | [x] Hecho |
| T8 | `DevToolsButton`: menú con dos opciones, cierre y "Avanzar un día" deshabilitado sin hábito | 1.6, 1.7, 2.9 | [x] Hecho |
| T9 | `DevToolsButton`: cada opción llama a su acción | 2.1 (soporte), 2.8 (soporte), 2.9 (soporte), 3.1 (soporte), 3.6 (soporte) | [x] Hecho |
| T10 | `AppRoot`: reiniciar con un hábito rearma la app como en la primera apertura | 3.1, 3.2, 3.7 | [x] Hecho |
| T10b | `AppRoot`: reiniciar desde parcela o formulario, sin hábito, volver a crear y borrado fallido | 3.3, 3.4, 3.5, 3.6 | [x] Hecho |
| T11 | `main()` monta `AppRoot`: lo avanzado y lo reiniciado sobreviven a reabrir | 2.7, 3.2 | [x] Hecho |
| T12 | `CityApp`: avanzar el día libera las casillas sin animación, y de 0 a 7 | 2.1, 2.2, 2.6, 2.10 | [x] Hecho |
| T13 | `CityApp`: el botón no se superpone con la tarjeta, el formulario ni el cajón | 1.4 | [x] Hecho |
| T14 | Verificación en el A55 y cierre de la feature | 1.1, 1.3, 1.4, 2.7, 2.10, 3.1, 3.2, 3.3 (manual) | [x] Hecho |

### Cobertura de requisitos

| Criterio | Tareas |
|----------|--------|
| 1.1 | T6, T7, T14 |
| 1.2 | T7 |
| 1.3 | T6, T14 |
| 1.4 | T13, T14 (teclado abierto) |
| 1.5 | T6 |
| 1.6 | T8 |
| 1.7 | T8 |
| 2.1 | T1 (soporte), T3, T9 (soporte), T12 |
| 2.2 | T1 (soporte), T3, T12 |
| 2.3 | T1 |
| 2.4 | T1 |
| 2.5 | T1 |
| 2.6 | T1 (soporte), T3, T12 |
| 2.7 | T3 (soporte), T11, T14 |
| 2.8 | T3, T4, T9 (soporte) |
| 2.9 | T3, T8, T9 (soporte) |
| 2.10 | T12, T14 |
| 3.1 | T5 (soporte), T9 (soporte), T10, T14 |
| 3.2 | T2, T10, T11, T14 |
| 3.3 | T10b, T14 |
| 3.4 | T10b |
| 3.5 | T2, T5 (soporte), T10b |
| 3.6 | T2 (soporte), T5, T9 (soporte), T10b |
| 3.7 | T10 |

## T1 — `Habit.shiftedBackOneDay()`: corre las fechas un día atrás

**Requisitos:** 2.1 (soporte), 2.2 (soporte), 2.3, 2.4, 2.5, 2.6 (soporte) — en el dominio se prueban las fechas, la cantidad y la etapa; la casilla, la animación y lo guardado se ven en T3 y T12
**Depende de:** ninguno

**Descripción:**

Agregar `Habit.shiftedBackOneDay()` en `lib/domain/habit.dart`, con el comentario de design.md (`Habit.shiftedBackOneDay()`): devuelve `_withCompletedDates({for (final date in completedDates) date.addDays(-1)})`. No mira "hoy" ni valida de nuevo nombre ni motivo. Dart puro; `CalendarDate.addDays` ya existe y resuelve fin de mes, fin de año y bisiestos, así que no hace falta tocar `calendar_date.dart`.

Test nuevo en `test/domain/habit_test.dart`, grupo `Habit.shiftedBackOneDay` (como los grupos `Habit.complete` y `Habit.uncomplete` del archivo), con hábitos armados con `Habit.restore` y fechas fijas. `CalendarDate`, `Plot` y `ReminderTime` tienen `==`, así que las fechas se comparan como conjuntos con `equals` y los campos uno por uno. Rojo: el método no existe y el test no compila.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 (soporte) — con fechas 13 y 14 de diciembre de 2026, `completedDates` del resultado es exactamente {12, 13 de diciembre}; `isCompletedOn(14 de diciembre)` es falso.
- 2.4 — {1 de marzo de 2028} → {29 de febrero de 2028}; {1 de marzo de 2027} → {28 de febrero de 2027}; {1 de enero de 2027} → {31 de diciembre de 2026}.
- 2.2 (soporte) / 2.5 — para 0 a 7 fechas, seguidas y salteadas (por ejemplo 7, 9 y 12 de diciembre, donde la más nueva no es la de "hoy"), `completedDates` del resultado es cada fecha con `addDays(-1)`, y `completedCount` y `stage` son iguales antes y después.
- 2.6 (soporte) — con 7 fechas seguidas, el resultado tiene las 7 fechas corridas un día, `completedCount` 7, `stage` igual y `isCompleted` verdadero.
- 2.3 — `name`, `purpose` (no vacío), `reminder`, `plot` y `seed` son iguales a los del original (comparados campo por campo; `Habit` no tiene `==`).
- Sin fechas devuelve un hábito sin fechas (`completedDates` vacío).
- Diseño — el original no cambia (sus `completedDates` son las mismas después de llamar al método); `flutter analyze` sin issues; los tests previos pasan.

**Estado:** [x] Hecho

**Decision log:**

- Los hábitos del grupo se arman con un helper local `restoreOn(dates)` (`Habit.restore` con nombre "Leer 20 minutos", motivo "Para dormir mejor", recordatorio 21:00, parcela `Plot(6, 7)`, semilla 1234567), igual que `restoreWith` del grupo `Habit.restore`, que es local a ese grupo.
- 2.4 se prueba en un solo test con un mapa de origen → destino (los tres casos), con `reason` para saber cuál falla.
- 2.2 / 2.5 recorre de 0 a 7 fechas seguidas desde el 6 de diciembre de 2026 y, aparte, las salteadas 7, 9 y 12 de diciembre; en cada caso compara las fechas con `addDays(-1)` de cada una, `completedCount` y `stage`.
- 2.3 compara `reminder` con `==` (ya lo tiene `ReminderTime`) y comprueba antes que el motivo no esté vacío.
- Rojo visto: el archivo no compilaba (`The method 'shiftedBackOneDay' isn't defined for the type 'Habit'`).
- Mutaciones (todas revertidas):
  - `date.addDays(1)` en lugar de `-1`: fallan 2.1, 2.4, 2.2 / 2.5 y 2.6 (4 tests).
  - `completedDates.skip(1)` (pierde una fecha): fallan 2.1, 2.4, 2.2 / 2.5 y 2.6 (4 tests).
  - Armar el hábito con `Habit._` y `purpose: ''` (pierde un campo): falla 2.3 (1 test).
- `sd` no está instalado en esta máquina; las mutaciones se aplicaron y revirtieron con el editor.

**Outcome:**

- `Habit.shiftedBackOneDay()` agregado en `lib/domain/habit.dart` con el comentario de design.md, por `_withCompletedDates`; `calendar_date.dart` sin cambios.
- 7 tests nuevos en `test/domain/habit_test.dart`, grupo `Habit.shiftedBackOneDay` (el archivo pasa de 29 a 36 tests).
- `flutter analyze`: No issues found. `flutter test`: 910 tests, todos pasan.

## T2 — `HabitRepository.clear()`: `SharedPrefsHabitRepository` y `FakeHabitRepository`

**Requisitos:** 3.2, 3.5, 3.6 (soporte: la falla la muestra T5 y la ve T10b)
**Depende de:** ninguno

**Descripción:**

Agregar `Future<void> clear()` a la interfaz `HabitRepository` (`lib/domain/habit_repository.dart`, con el comentario de design.md) e implementarlo en `SharedPrefsHabitRepository` copiando la forma de `save`: `_prefs.remove(key)`; una excepción o un `false` pasan a `HabitStorageException` (design.md, `SharedPrefsHabitRepository.clear()`).

Como la interfaz cambia, en el mismo ciclo `FakeHabitRepository` (`test/game/habit/fake_habit_repository.dart`) suma `clear()`, `clearCount` (contado al entrar, también los fallidos) y `failNextClear` (hace fallar el próximo `clear()` con `HabitStorageException` sin tocar `saved`, y se apaga solo, como `failNext`). `clear()` copia el orden de `save`: suma `clearCount`, si `failNextClear` lanza, si `pending` está puesto lo espera, y recién ahí pone `saved` en null. Que `clear()` también espere `pending` (el mismo `Completer` que ya usa `save`, con su comentario actualizado a "save and clear wait for it") no está en design.md: lo necesita T5 para probar que el reinicio se llama recién cuando terminó el borrado; se agrega acá porque es el ciclo que cambia el fake, y se anota en el Decision log. Sin el fake, el resto de los tests no compila.

Tests nuevos en `test/data/shared_prefs_habit_repository_test.dart`, grupo `clear`, con `prefsWith` y `restoreWith` del archivo. Para las fallas, `_FailingPrefs` suma `remove` (devuelve `false` o lanza), como hace hoy con `setString`, y su comentario pasa a nombrar las dos. El borrado sin nada guardado se prueba con el almacenamiento simulado de `setMockInitialValues`, que devuelve `true` al borrar una clave que no está. Que en Android pase lo mismo lo da por hecho design.md (Manejo de errores, "Reiniciar sin hábito guardado") y no se prueba en el teléfono. Rojo: `clear` no existe y el test no compila.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.2 — con un hábito guardado (`save` de `restoreWith()`), después de `clear()` `prefs.containsKey('habit')` es falso y `load()` de un repositorio nuevo sobre las mismas preferencias devuelve null.
- 3.5 — `clear()` sin nada guardado termina sin lanzar y `load()` sigue en null.
- `clear()` no toca otras claves (una clave `other` guardada antes sigue con su valor).
- 3.6 (soporte) — `clear()` lanza `HabitStorageException` cuando `remove` devuelve `false` y cuando lanza.
- Fake — `FakeHabitRepository` implementa `clear()`, `clearCount`, `failNextClear` y la espera de `pending` en `clear()` como dice la Descripción (lo ejercitan T5, T9, T10 y T10b; lectura del código en esta tarea). `save`, `saveCount`, `failNext` y `pending` siguen funcionando igual para `save`.
- Diseño — `HabitRepository.clear()` con el comentario de design.md; `SharedPrefsHabitRepository.clear()` igual al de design.md (lectura del código); `flutter analyze` sin issues; los tests previos pasan.

**Estado:** [x] Hecho

**Decision log:**

- `clear()` del fake espera `pending` (el mismo `Completer` de `save`), aunque design.md no lo dice: lo necesita T5 para probar que el reinicio se llama recién cuando terminó el borrado. El comentario de `pending` pasa a "save and clear wait for it". Orden copiado de `save`: suma `clearCount`, si `failNextClear` lanza (y lo apaga) sin tocar `saved`, espera `pending` y recién ahí pone `saved` en null.
- `_FailingPrefs` suma `remove` (devuelve `false` o lanza `Exception('disk error')`), y su comentario nombra `setString` y `remove`.
- 3.5 usa `expectLater(repo.clear(), completes)` con el almacenamiento simulado de `setMockInitialValues`, que devuelve `true` al borrar una clave que no está.
- El test de "otras claves" arranca con `habit` (el `exampleJson`) y `other` guardados, para que el borrado tenga algo que borrar.
- Rojo visto: el archivo de tests no compilaba (`The method 'clear' isn't defined for the type 'SharedPrefsHabitRepository'`).
- Mutaciones en `SharedPrefsHabitRepository.clear()` (todas revertidas):
  - `removed = true` sin llamar a `remove` (no borra la clave): fallan 3.2 y los dos de 3.6 (3 tests).
  - `_prefs.clear()` en lugar de `_prefs.remove(key)` (borra todas las claves): falla "leaves other keys untouched" (1 test).
  - Ignorar el `false` (`if (!removed && false)`): falla 3.6 "remove returns false" (1 test).
- Las mutaciones del fake (que `failNextClear` borre `saved`, que `clear()` no espere `pending`) no las detecta ningún test en esta tarea: nadie llama todavía a `clear()` del fake, y el criterio de aceptación lo deja en lectura del código. Las ejercitan T5, T9, T10 y T10b.

**Outcome:**

- `HabitRepository.clear()` agregado en `lib/domain/habit_repository.dart` con el comentario de design.md.
- `SharedPrefsHabitRepository.clear()` agregado en `lib/data/shared_prefs_habit_repository.dart`, igual al de design.md.
- `FakeHabitRepository` (`test/game/habit/fake_habit_repository.dart`) suma `clear()`, `clearCount`, `failNextClear` y la espera de `pending` en `clear()`; `save` sin cambios.
- 5 tests nuevos en `test/data/shared_prefs_habit_repository_test.dart`, grupo `clear` (el archivo pasa de 8 a 13 tests).
- `flutter analyze`: No issues found. `flutter test`: 915 tests, todos pasan.

## T3 — `HabitStore.advanceDay()`: publica, guarda y deshace si falla

**Requisitos:** 2.1, 2.2, 2.6, 2.7 (soporte: lo guardado es lo que carga `main()` en T11), 2.8 (la vuelta atrás; el aviso lo muestra T4), 2.9 (la defensa del store; el ítem deshabilitado es T8) — la casilla en pantalla y la escena sin animación se ven en T12
**Depende de:** T1

**Descripción:**

Agregar `HabitStore.advanceDay()` en `lib/game/habit/habit_providers.dart`, después de `toggleToday()`, con el comentario de design.md (`HabitStore.advanceDay()`) y el mismo patrón: guarda `before`; sin hábito no hace nada; publica `after = before.shiftedBackOneDay()` antes de guardar; guarda con `habitRepositoryProvider`; con `HabitStorageException` vuelve a `before` solo si `identical(state, after)` y relanza. No lee ni toca `todayProvider`. No hace falta tocar `toggleToday()` ni `FakeHabitRepository` (usa `save`, `saveCount`, `failNext` y `pending`, que ya existen; no depende de T2).

Tests nuevos en `test/game/habit/habit_providers_test.dart`, grupo `advanceDay`, después del grupo `toggleToday`. Los helpers `habitWith` y `containerWith` de `toggleToday` son locales a ese grupo y usan el 15 de diciembre de 2020, así que `advanceDay` arma los suyos con la misma forma: `today = CalendarDate(2026, 12, 14)`, `clockProvider` fijo en `DateTime(2026, 12, 14, 10)`, `habitRepositoryProvider` con el `fake` del `setUp` de arriba e `initialHabitProvider` con el hábito del caso. Los tests de `toggleToday` no se tocan. Rojo: el método no existe y el test no compila.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 — con días 13 y 14 de diciembre de 2026 cumplidos y hoy 14, después de `advanceDay()` `completedDates` del estado es exactamente {12, 13 de diciembre}, y `habitDetailProvider` tiene `completedToday` falso, `checked` falso y `toggleEnabled` verdadero.
- Publica antes de guardar — con `fake.pending` puesto, apenas se llama a `advanceDay()` (sin esperar) el estado ya tiene 12 y 13 y `fake.saved` sigue null; al completar `pending`, `fake.saved` es el mismo objeto que el estado.
- 2.7 (soporte) — al terminar, `fake.saved` tiene 12 y 13 y `saveCount` es 1.
- 2.2 — `completedCount` y `habitDetailProvider.stage` son los mismos antes y después.
- 2.6 — con 7 días seguidos cumplidos (el último hoy), después de `advanceDay()` siguen 7 días, `isCompleted` es verdadero, `habitDetailProvider.toggleEnabled` es falso y `checked` sigue verdadero.
- 2.8 — con `fake.failNext`, `advanceDay()` lanza `HabitStorageException`, el estado vuelve a ser el mismo objeto de antes (`same(before)`, días 13 y 14), `fake.saved` sigue null y `saveCount` es 1.
- 2.8 (cambio más nuevo) — como el test `4.4` de `toggleToday`: con `first = fake.pending = Completer()`, se llama a `advanceDay()` sin esperar; con `second = fake.pending = Completer()`, se llama a `toggleToday()` (vuelve a cumplir hoy sobre 12 y 13); `first.completeError(HabitStorageException(...))` hace que `advanceDay()` lance, pero el estado sigue siendo el de `toggleToday()` (12, 13 y 14), no el de antes; al completar `second`, `fake.saved` es ese estado y `saveCount` es 2.
- 2.9 — sin hábito, `advanceDay()` termina sin lanzar, el estado sigue null y `saveCount` es 0.
- Diseño — `advanceDay()` con el comentario de design.md y sin leer `todayProvider` (lectura del código); `flutter analyze` sin issues; los tests previos (incluidos los de `toggleToday`) pasan.

**Estado:** [x] Hecho

**Decision log:**

- Helpers locales del grupo `advanceDay`: `habitWith` (misma forma que el de `toggleToday`), `containerWith` (con `clockProvider` fijo en `DateTime(2026, 12, 14, 10)`) y `advance`; constantes `today` (14), `dec12` y `dec13` de diciembre de 2026.
- 2.1, publicar antes de guardar, 2.7 (soporte) y 2.2 van en tests separados, todos sobre el hábito con 13 y 14 cumplidos. El de publicar antes de guardar compara `fake.saved` con `same` contra el estado al completar `pending`.
- 2.6 arma los 7 días seguidos terminando hoy (8 a 14 de diciembre).
- 2.8 (cambio más nuevo) copia la forma del test `4.4` de `toggleToday`: `advanceDay()` queda esperando `first`, `toggleToday()` queda esperando `second` y vuelve a cumplir hoy sobre 12 y 13; la falla tardía de `first` no deshace ese estado.
- `habitDetailProvider` se lee del mismo contenedor (import de `habit_detail.dart` en el test).
- Rojo visto: el archivo de tests no compilaba (`The method 'advanceDay' isn't defined for the type 'HabitStore'`).
- Mutaciones en `HabitStore.advanceDay()` (todas revertidas, con el editor):
  - No deshacer al fallar (`if (identical(state, after) && false)`): falla 2.8 "a failed save rethrows and restores the state" (1 test).
  - Deshacer siempre (`state = before` sin `identical`): falla 2.8 "a late failure does not undo a newer change" (1 test).
  - No relanzar (sin `rethrow`): fallan los dos de 2.8 (2 tests).
  - Guardar antes de publicar (`state = after` después del `save`): fallan "publishes before the save" y 2.8 "a late failure..." (2 tests).
  - No guardar: fallan "publishes before the save", 2.7 (soporte) y los dos de 2.8 (4 tests).

**Outcome:**

- `HabitStore.advanceDay()` agregado en `lib/game/habit/habit_providers.dart`, después de `toggleToday()`, con el comentario de design.md y el mismo patrón (publica, guarda, deshace solo si `identical(state, after)` y relanza); no lee `todayProvider`. `toggleToday()` y `FakeHabitRepository` sin cambios.
- 8 tests nuevos en `test/game/habit/habit_providers_test.dart`, grupo `advanceDay` (el archivo pasa de 16 a 24 tests).
- `flutter analyze`: No issues found. `flutter test`: 923 tests, todos pasan.

## T4 — `saveErrorToast` compartido y `advanceDayOrToast`

**Requisitos:** 2.8
**Depende de:** T3

**Descripción:**

En `lib/ui/habit_toggle.dart`, el `ToastMessage` escrito dentro de `toggleTodayOrToast` pasa a la constante pública `const saveErrorToast = ToastMessage(...)` (design.md, `saveErrorToast`), con un comentario que nombre `Content System` §7.9, "Error al guardar"; `toggleTodayOrToast` la muestra sin cambiar de comportamiento. Se hace en esta tarea porque `advanceDayOrToast` es la primera que la necesita: sola no tiene un test que falle. `ToastMessage` no tiene `==`, así que "el mismo aviso" se prueba con `same(saveErrorToast)` (al ser `const`, es el mismo objeto).

Crear `lib/ui/dev_tools_actions.dart` con `advanceDayOrToast(WidgetRef ref)` y su comentario (design.md, Acciones del menú): espera `ref.read(habitStoreProvider.notifier).advanceDay()` y, con `HabitStorageException` (ya deshecho por el store), muestra `saveErrorToast` con `toastProvider`. No captura otras excepciones: `advanceDay()` solo relanza `HabitStorageException`.

Test nuevo: `test/ui/dev_tools_actions_test.dart`, grupo `advanceDayOrToast`. Copia la forma de `test/ui/habit_toggle_test.dart`: `ProviderContainer.test` con `habitRepositoryProvider` (un `FakeHabitRepository`), `initialHabitProvider` y `clockProvider` fijo en `DateTime(2026, 12, 14, 10)`, y un `Consumer` dentro de `UncontrolledProviderScope` que captura el `WidgetRef`. El helper de montaje va a nivel de archivo (no dentro del grupo) y acepta overrides extra, así T5 lo reusa sumando `appRestartProvider`. Hábitos con `Habit.restore` y días 13 y 14 de diciembre de 2026. Rojo: `dev_tools_actions.dart` y `saveErrorToast` no existen y el test no compila.

Test nuevo en `test/ui/habit_toggle_test.dart`, dentro del grupo actual, sin tocar los cuatro que hay: con `repo.failNext`, `toggleTodayOrToast` deja en `toastProvider` el mismo objeto `saveErrorToast`. Es lo que prueba "el mismo de la casilla" de 2.8.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.8 — con días 13 y 14, hoy 14 y `fake.failNext`, `advanceDayOrToast` termina sin lanzar; después, el estado de `habitStoreProvider` es el mismo objeto de antes (`same(before)`, días 13 y 14) y `toastProvider` tiene `same(saveErrorToast)`.
- 2.8 (mismo aviso que la casilla) — con `repo.failNext`, `toggleTodayOrToast` deja `same(saveErrorToast)` en `toastProvider`; `saveErrorToast.title` es "No pudimos guardar los cambios." y `saveErrorToast.description` es "Probá de nuevo en un rato." (literales, en el test de acciones).
- Sin falla — con días 13 y 14 y hoy 14, después de `advanceDayOrToast` el estado tiene exactamente {12, 13 de diciembre}, `fake.saved` es el mismo objeto que el estado y `toastProvider` es null.
- Diseño — los cuatro tests actuales de `test/ui/habit_toggle_test.dart` pasan sin cambios; `toggleTodayOrToast` ya no tiene el `ToastMessage` escrito adentro y `advanceDayOrToast` tiene el comentario de design.md (lectura del código); `flutter analyze` sin issues; los tests previos pasan.

**Estado:** [x] Hecho

**Decision log:**

- Helper de montaje a nivel de archivo en `test/ui/dev_tools_actions_test.dart`: `_mount(tester, habit, {extra})` arma el `ProviderContainer.test` (fake, `initialHabitProvider`, `clockProvider` fijo en `DateTime(2026, 12, 14, 10)`) más los overrides de `extra`, monta el `Consumer` y devuelve un record `(container, repo, ref)`. `habit` es `Habit?` para que T5 pueda probar "sin hábito"; `extra` es donde T5 suma `appRestartProvider`. Constantes y `_habitWith` también a nivel de archivo (hábito con `Habit.restore`, días 13 y 14 de diciembre de 2026).
- Grupo `advanceDayOrToast` con 3 tests: sin falla (fechas {12, 13}, `fake.saved` igual al estado, sin aviso), 2.8 con `failNext` (`expectLater(..., completes)`, `same(before)`, días 13 y 14, `same(saveErrorToast)`) y los literales de `saveErrorToast` en un `test` aparte.
- En `test/ui/habit_toggle_test.dart`, un test nuevo al final del grupo (`2.8: a failed save shows the shared saveErrorToast`); los cuatro de antes no se tocaron.
- El comentario de `toggleTodayOrToast` pasa a nombrar `[saveErrorToast]`; la referencia a `Content System` §7.9, "Error al guardar", queda en el comentario de la constante.
- Rojo visto: los dos archivos de tests no compilaban (`Undefined name 'saveErrorToast'` y falta `dev_tools_actions.dart`).
- Mutaciones (todas revertidas, con el editor):
  - `advanceDayOrToast` sin capturar `HabitStorageException` (captura otra excepción): falla 2.8 "a failed save rolls back and shows saveErrorToast" (1 test).
  - `advanceDayOrToast` muestra un `ToastMessage` nuevo (no `const`) con los mismos textos: falla el mismo 2.8 (1 test).
  - `toggleTodayOrToast` arma otra vez su `ToastMessage` sin `const`: falla "2.8: a failed save shows the shared saveErrorToast" (1 test).
  - `toggleTodayOrToast` arma otra vez su `ToastMessage` **con** `const` y los mismos textos: no falla ningún test. Dart canonicaliza las constantes iguales en todo el programa, así que es el mismo objeto que `saveErrorToast` y `same` no lo distingue. Solo lo detecta la lectura del código (criterio de Diseño).
  - Capturar toda excepción (`catch (_)`) en `advanceDayOrToast`: no falla ningún test, porque `advanceDay()` solo relanza `HabitStorageException` y no hay forma de hacerle lanzar otra cosa desde el fake. Solo lectura del código.
  - Cambiar el título de `saveErrorToast`: fallan el test de literales y 5.6 de `toggleTodayOrToast` (2 tests).

**Outcome:**

- `saveErrorToast` agregado como constante pública en `lib/ui/habit_toggle.dart`, con comentario que nombra `Content System` §7.9, "Error al guardar"; `toggleTodayOrToast` la muestra en lugar de su `ToastMessage` escrito adentro, sin cambiar de comportamiento.
- `lib/ui/dev_tools_actions.dart` nuevo con `advanceDayOrToast(WidgetRef ref)` y el comentario de design.md; solo captura `HabitStorageException`.
- 3 tests nuevos en `test/ui/dev_tools_actions_test.dart` (archivo nuevo, grupo `advanceDayOrToast`) y 1 en `test/ui/habit_toggle_test.dart` (pasa de 4 a 5 tests).
- `flutter analyze`: No issues found. `flutter test`: 927 tests, todos pasan.

## T5 — `appRestartProvider` y `resetOrToast`

**Requisitos:** 3.1 (soporte: el rearmado lo hace `AppRoot` en T10), 3.5 (soporte), 3.6
**Depende de:** T2, T4

**Descripción:**

Crear `lib/ui/app_root.dart` con `appRestartProvider` solo, con su comentario (design.md, `AppRoot` y `appRestartProvider`): `Provider<VoidCallback>` que lanza `UnimplementedError('overridden in AppRoot')` si no se sobrescribe. Va en esta tarea porque `resetOrToast` es la primera que lo usa: solo no tiene un test que falle. `AppRoot` se agrega al mismo archivo en T10.

En `lib/ui/dev_tools_actions.dart` (lo crea T4), agregar `resetOrToast(WidgetRef ref)` con su comentario (design.md, Acciones del menú): lee `appRestartProvider` **antes** del `await` (después del reinicio el contenedor viejo ya no existe), espera `ref.read(habitRepositoryProvider).clear()` y recién después llama al reinicio. Con `HabitStorageException` muestra `saveErrorToast` con `toastProvider` y no reinicia. No pasa por `HabitStore` ni captura otras excepciones.

Tests nuevos en `test/ui/dev_tools_actions_test.dart`, grupo `resetOrToast`, reusando el helper de montaje de archivo que deja T4 y sumándole el override `appRestartProvider.overrideWithValue(() => restarts++)` (un contador local del test). Para "un hábito guardado", el test pone en `fake.saved` el mismo hábito que pasa a `initialHabitProvider` (días 13 y 14 de diciembre de 2026). `FakeHabitRepository.clear()` ya cuenta, falla y espera `pending` desde T2. Rojo: `resetOrToast` y `appRestartProvider` no existen y el test no compila.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.1 (soporte) — con un hábito guardado, después de `await resetOrToast(ref)`: `fake.saved` es null, `clearCount` es 1, el contador de reinicio es 1, `toastProvider` es null, y `habitStoreProvider` sigue siendo el mismo objeto de antes (`same(before)`: no pasa por el store; el contenedor lo tira `AppRoot`, T10).
- 3.1 (orden: reinicia después de borrar) — con un hábito guardado y `fake.pending = Completer()`, se llama a `resetOrToast(ref)` sin esperar y se deja correr (`await tester.pump()`): `clearCount` es 1, el contador de reinicio es 0 y `fake.saved` sigue siendo el hábito; al completar `pending` y esperar el `Future` de `resetOrToast`, el contador es 1 y `fake.saved` es null.
- 3.5 (soporte) — sin hábito (`initialHabitProvider` en null y `fake.saved` null), `resetOrToast` termina sin lanzar, `clearCount` es 1, el contador de reinicio es 1 y `toastProvider` es null.
- 3.6 — con un hábito guardado y `fake.failNextClear`, `resetOrToast` termina sin lanzar; el contador de reinicio es 0, `toastProvider` tiene `same(saveErrorToast)`, `habitStoreProvider` es `same(before)` y `fake.saved` sigue siendo el hábito.
- Diseño — `appRestartProvider` sin sobrescribir: leerlo en un `ProviderContainer.test()` sin overrides lanza, y el error es `UnimplementedError` (si Riverpod 3 lo envuelve en `ProviderException`, se compara el error envuelto y se anota en el Decision log); `resetOrToast` lee `appRestartProvider` antes del `await` y tiene el comentario de design.md (lectura del código); `flutter analyze` sin issues; los tests previos (incluidos los de `advanceDayOrToast`) pasan.

**Estado:** [x] Hecho

**Decision log:**

- `resetOrToast` lee `appRestartProvider` en una variable local antes del `try`/`await`, con un comentario de una línea que explica por qué; si el borrado falla muestra `saveErrorToast` y sale con `return`, así el reinicio queda fuera del `try` y solo se llama si `clear()` terminó bien. Solo captura `HabitStorageException`.
- `lib/ui/app_root.dart` solo tiene `appRestartProvider` con el comentario de design.md; importa `VoidCallback` de `package:flutter/foundation.dart`. `AppRoot` llega en T10.
- Tests: grupo `resetOrToast` (4 tests: 3.1, 3.1 orden, 3.5 y 3.6) que reusa `_mount` de T4 con `extra: [appRestartProvider.overrideWithValue(() => restarts++)]`, y grupo `appRestartProvider` (1 test de Diseño). El test de orden usa `fake.pending` (de T2) y guarda el `Future` de `resetOrToast` para esperarlo después de completar `pending`.
- Riverpod 3 **sí** envuelve el `UnimplementedError` en `ProviderException` al leer el provider (primer intento con `throwsA(isA<UnimplementedError>())` falló: "which is not an instance of 'UnimplementedError'"). El test compara `isA<ProviderException>().having((e) => e.exception, 'exception', isA<UnimplementedError>())`; `ProviderException` se importa de `flutter_riverpod/misc.dart`.
- Rojo visto: el test no compilaba (`Undefined name 'appRestartProvider'`, `Method not found: 'resetOrToast'`).
- Mutaciones (todas revertidas, con el editor):
  - Reiniciar antes de esperar `clear()`: fallan "3.1: restarts only after the delete finishes" y 3.6 (2 tests).
  - Reiniciar también cuando `clear()` falla (sin `return`, reinicio después del `try`): falla 3.6 (1 test).
  - Sin aviso cuando `clear()` falla: falla 3.6 (1 test).
  - Pasar por `HabitStore` (poner el estado del store en null después de borrar): falla "3.1: deletes the saved habit and restarts once" por `same(before)` (1 test).
  - `appRestartProvider` devuelve una función vacía en lugar de lanzar: falla el test de Diseño (1 test).
  - Leer `appRestartProvider` **después** del `await`: no falla ningún test. En los tests el contenedor sigue vivo después del borrado (nadie lo tira); el problema real solo aparece con `AppRoot` (T10). Solo lo detecta la lectura del código (criterio de Diseño).
  - Capturar toda excepción: no se probó con un test porque el fake solo lanza `HabitStorageException`; queda en lectura del código, igual que en T4.

**Outcome:**

- `lib/ui/app_root.dart` nuevo con `appRestartProvider` (`Provider<VoidCallback>` que lanza `UnimplementedError('overridden in AppRoot')`) y su comentario de design.md.
- `resetOrToast(WidgetRef ref)` agregado a `lib/ui/dev_tools_actions.dart` con el comentario de design.md: lee el reinicio antes del `await`, espera `habitRepositoryProvider.clear()` y recién ahí reinicia; con `HabitStorageException` muestra `saveErrorToast` y no reinicia. No pasa por `HabitStore`.
- 5 tests nuevos en `test/ui/dev_tools_actions_test.dart` (grupos `resetOrToast` y `appRestartProvider`; el archivo pasa de 3 a 8 tests).
- `flutter analyze`: No issues found. `flutter test`: 932 tests, todos pasan.

## T6 — `DevToolsButton`: llave inglesa arriba a la derecha, zona táctil y etiqueta

**Requisitos:** 1.1 (lugar e ícono; "con o sin hábito creado" se prueba en `CityApp`, T7), 1.3, 1.5
**Depende de:** ninguno

**Descripción:**

Crear `lib/ui/dev_tools_texts.dart` con `devToolsLabel`, `advanceDayLabel` y `resetLabel` y su comentario de cabecera, tal cual design.md (Textos de las herramientas), y `lib/ui/dev_tools_button.dart` (imports de `material_ui`, `lucide_icons_flutter` y `ds_tokens`, como `habit_form_sheet.dart`) con `enum DevTool { advanceDay, reset }` y `DevToolsButton` con el comentario de design.md (`DevToolsButton`): `SafeArea` → `Align(alignment: Alignment.topRight)` → `Padding(EdgeInsets.all(DsSpacing.s8))` → `PopupMenuButton<DevTool>` con `icon: Icon(LucideIcons.wrench, size: DsSize.s20)` y `tooltip: devToolsLabel`. Tiene que ser `icon:` y no `child:`: con `icon:` el `PopupMenuButton` arma un `IconButton` (48 × 48 con el `materialTapTargetSize` por defecto, 1.3); con `child:` arma un `InkWell` sin tamaño mínimo.

`Material` alrededor del `PopupMenuButton`: el `IconButton` de `material_ui` exige un `Material` arriba (`debugCheckHasMaterial`) y el `Stack` de `CityApp` no tiene ninguno (`BottomPanel` y el formulario traen el suyo). Por eso `DevToolsButton` envuelve el `PopupMenuButton` en `Material(type: MaterialType.transparency)`, que no pinta nada. design.md no lo nombra; se anota en el Decision log.

En esta tarea `DevToolsButton` es un `StatelessWidget` y el `itemBuilder` devuelve los dos ítems con su `value` y su texto (`PopupMenuItem(value: DevTool.advanceDay, child: Text(advanceDayLabel))` y `PopupMenuItem(value: DevTool.reset, child: Text(resetLabel))`), sin `enabled` ni `onSelected`. T8 lo pasa a `ConsumerWidget` y suma `enabled`; T9 suma `onSelected`. En T6 no se prueba el menú.

Test nuevo: `test/ui/dev_tools_button_test.dart`, grupo `DevToolsButton`. Un helper de montaje a nivel de archivo (lo reusan T8 y T9, que le suman overrides) pone `tester.view` en 400 × 800 con `devicePixelRatio = 1` y `padding = FakeViewPadding(top: 24)` (24 lógicos de barra de estado; con `devicePixelRatio` 1 los píxeles físicos son lógicos), `addTearDown(tester.view.reset)`, y monta `ProviderScope` → `MaterialApp(theme: buildAppTheme(textTheme: testTextTheme), home: const DevToolsButton())`, **sin** `Scaffold` ni `Material`, igual que en el `Stack` de `CityApp`. Rojo: `dev_tools_button.dart` no existe y el test no compila.

Semántica: el `tooltip` del `IconButton` no llega como `label` sino como `SemanticsData.tooltip` (lo pone el `Tooltip` de `material_ui`, `semanticsTooltip`), que TalkBack lee igual. Así que `find.bySemanticsLabel` no lo encuentra: el test busca con `find.semantics.byPredicate` el nodo que no está fusionado en su padre, tiene `isButton` y tiene "Herramientas de prueba" en `tooltip` o en `label`, y anota en el Decision log en cuál de los dos quedó.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — `find.byIcon(LucideIcons.wrench)` encuentra uno. El rectángulo del `IconButton` (`tester.getRect`) tiene `right == 400 - DsSpacing.s8` y `top == 24 + DsSpacing.s8`: pegado a la derecha y por debajo del `padding` superior simulado, dentro del área segura.
- 1.3 — ese rectángulo mide al menos 44 × 44 (`size.44`; se espera 48 × 48).
- 1.5 — con `tester.ensureSemantics()`, hay exactamente un nodo no fusionado con `isButton` y "Herramientas de prueba" (literal en el test) como `tooltip` o `label`; el ícono no agrega una lectura propia.
- Diseño — montado como `home` sin `Scaffold` ni `Material` no lanza (`tester.takeException()` es null); el `Icon` tiene `size == DsSize.s20`; `devToolsLabel`, `advanceDayLabel` y `resetLabel` y los comentarios de cabecera y de `DevToolsButton` como en design.md, y espaciado sin números sueltos (lectura del código); `flutter analyze` sin issues; los tests previos pasan.

**Estado:** [x] Hecho

**Decision log:**

- Helper de montaje a nivel de archivo en `test/ui/dev_tools_button_test.dart`: `pumpDevToolsButton(tester, {overrides})`, con `tester.view` en 400 × 800, `devicePixelRatio = 1`, `FakeViewPadding(top: 24)` y `addTearDown(tester.view.reset)`; monta `ProviderScope(overrides: overrides)` → `MaterialApp(theme: buildAppTheme(textTheme: testTextTheme), home: const DevToolsButton())`, sin `Scaffold` ni `Material`. `overrides` (lista de `Override` de `flutter_riverpod/misc.dart`) es donde T8 y T9 suman sus providers.
- El rectángulo del botón se toma del `IconButton` ancestro del ícono (`find.ancestor(of: find.byIcon(LucideIcons.wrench), matching: find.byType(IconButton))`).
- 1.5: el tooltip llega como **`SemanticsData.tooltip`**, con `label` vacío (comprobado con un predicado temporal `d.tooltip == label && d.label.isEmpty`, que pasó; después se volvió al de la tarea, `tooltip` o `label`). El test además pide que un solo nodo visible tenga el texto, así el ícono no agrega una lectura propia. Para `isButton` se usa `flagsCollection.isButton` (`hasFlag` está deprecado y `flutter analyze` lo marca).
- `Material(type: MaterialType.transparency)` alrededor del `PopupMenuButton`, como pide la Descripción (design.md no lo nombra). **Hallazgo:** con el tema de la app (Material 3, el valor por defecto) no hace falta: en `material_ui` 1.12.0 `debugCheckHasMaterial` solo está en el camino de Material 2 del `IconButton` (`icon_button.dart`, línea 841, después del `if (theme.useMaterial3)`); el `IconButton` de Material 3 trae su propio `Material`. Sin él, los 4 tests pasan y, con un test temporal (borrado), tocar el botón abre el menú sin excepción. Se deja porque no pinta nada y cubre un tema Material 2; el comentario del código lo explica.
- Rojo visto: el test no compilaba (`Error when reading 'lib/ui/dev_tools_button.dart'`, `Couldn't find constructor 'DevToolsButton'`).
- Mutaciones (todas revertidas, con el editor):
  - `child:` en lugar de `icon:`: fallan 1.1 y 1.3 (2 tests). Fallan porque el `PopupMenuButton` ya no arma un `IconButton` y el buscador del rectángulo no encuentra nada; el efecto en el teléfono es la zona táctil chica.
  - Sacar el `Material` (cambiado por un `SizedBox`): no falla ningún test, por lo del hallazgo de arriba. Solo lectura del código.
  - `Alignment.topLeft`: falla 1.1 (1 test).
  - Sacar el `SafeArea` (cambiado por `SizedBox.expand`): falla 1.1 (1 test).
  - Sacar el `tooltip` (queda el "Show menu" por defecto de `PopupMenuButton`): falla 1.5 (1 test).
  - `size: DsSize.s16` en el ícono: falla el test de Diseño (1 test).

**Outcome:**

- `lib/ui/dev_tools_texts.dart` nuevo con `devToolsLabel`, `advanceDayLabel`, `resetLabel` y el comentario de cabecera de design.md.
- `lib/ui/dev_tools_button.dart` nuevo con `enum DevTool { advanceDay, reset }` y `DevToolsButton` (`StatelessWidget`, comentario de design.md): `SafeArea` → `Align(topRight)` → `Padding(DsSpacing.s8)` → `Material(transparency)` → `PopupMenuButton<DevTool>` con `icon: Icon(LucideIcons.wrench, size: DsSize.s20)`, `tooltip: devToolsLabel` y los dos ítems con `value` y texto, sin `enabled` ni `onSelected`.
- 4 tests nuevos en `test/ui/dev_tools_button_test.dart` (archivo nuevo, grupo `DevToolsButton`: 1.1, 1.3, 1.5 y Diseño).
- `flutter analyze`: No issues found. `flutter test`: 936 tests, todos pasan.

## T7 — `CityApp.showDevTools`: el botón solo se monta en `debug`

**Requisitos:** 1.1 (con o sin hábito, y el lugar dentro de `CityApp`; el área segura con `padding` simulado ya la prueba T6), 1.2
**Depende de:** T6

**Descripción:**

Agregar a `CityApp` (`lib/ui/city_app.dart`) el parámetro `final bool showDevTools`, por defecto `kDebugMode`, con un comentario corto (solo `debug`; los tests lo pasan a mano porque `kDebugMode` no se puede cambiar en un test), y en el `Stack`, `if (showDevTools) const DevToolsButton()` después de `Positioned.fill(child: BuildingBadgeLayer())` y antes de `Align(... BottomPanel())` (design.md, `CityApp`). El comentario de la clase, que hoy enumera las capas del `Stack`, suma el botón. `kDebugMode` viene de `package:flutter/foundation.dart` (hoy ningún archivo de `lib/ui/` lo importa); si `material_ui` ya lo exporta, `flutter analyze` marca el import de más y se saca.

`pumpCityApp` (`test/ui/city_app_test.dart`) suma el parámetro con nombre `bool showDevTools = false` y lo pasa a `CityApp`, así los tests actuales ven la app como hasta ahora. `main()` sigue montando `const CityApp()` (lo cambia T11), así que desde esta tarea los tests de `test/main_test.dart` corren con el botón montado (`kDebugMode` vale `true` en los tests).

Tests nuevos en `test/ui/city_app_test.dart`, grupo `dev tools button` (T13 suma los suyos al mismo grupo). Para "con un hábito creado", un hábito local del grupo con `Habit.create`, como `savedHabit` en los grupos `habit form` y `building badge`, pasado por `initialHabitProvider`. Rojo: `CityApp` y `pumpCityApp` no tienen el parámetro y el test no compila.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 (sin hábito) — con `pumpCityApp(tester, showDevTools: true)`, se ve la bienvenida ("Elegí una parcela para construir tu hábito") y `find.byType(DevToolsButton)` encuentra uno; el rectángulo del `IconButton` dentro de `DevToolsButton` tiene `right == 400 - DsSpacing.s8` y `top == DsSpacing.s8` (arriba a la derecha de la pantalla de 400 × 800, sin `padding` simulado).
- 1.1 (con hábito) — con `showDevTools: true` y el hábito en `initialHabitProvider`, se ve el badge (`BuildingBadge`) y `find.byType(DevToolsButton)` encuentra uno.
- 1.2 — con `pumpCityApp(tester)` (por defecto `false`) y explícito `showDevTools: false`, `find.byType(DevToolsButton)` y `find.byIcon(LucideIcons.wrench)` no encuentran nada.
- Orden del `Stack` — el botón está después de `BuildingBadgeLayer` y antes de `BottomPanel` (lectura del código; lo usan T10b con el formulario abierto y T13).
- Diseño — los tests actuales de `city_app_test.dart` pasan sin cambios fuera de `pumpCityApp`; los de `test/main_test.dart` pasan sin cambios con el botón montado; `tester.takeException()` es null en los tests nuevos; `flutter analyze` sin issues.

**Estado:** [x] Hecho

**Decision log:**

- `pumpCityApp` suma `bool showDevTools = false` y monta `CityApp(textTheme: testTextTheme, showDevTools: showDevTools)` (deja de ser `const`). El test actual del orden del `Stack` ("the badge layer sits between the game and the panel, the toast on top", grupo `building badge`, `hasLength(4)` y `stack.children[3]`) **no se tocó**: usa `pumpCityApp(tester)` con `false`, así que el `Stack` sigue teniendo 4 hijos.
- El rectángulo del botón se toma del `IconButton` dentro de `DevToolsButton` (`find.descendant(of: find.byType(DevToolsButton), matching: find.byType(IconButton))`), como helper local del grupo (`iconButton()`), para que T13 lo reuse. Nunca el de `DevToolsButton` entero, que por el `Align` ocupa la pantalla.
- El orden del `Stack` (lectura del código según la tarea) además se probó con un test: con `showDevTools: true`, los tipos de los hijos (desenvolviendo `Positioned` y `Align`) son `[ReduceMotionSync, BuildingBadgeLayer, DevToolsButton, BottomPanel, ToastHost]`. Así las mutaciones de lugar las detecta un test.
- 1.2 en un solo test: primero `pumpCityApp(tester)` (por defecto) y después `pumpCityApp(tester, showDevTools: false)` explícito; en los dos casos no están ni `DevToolsButton` ni la llave inglesa.
- `import 'package:flutter/foundation.dart'` en `city_app.dart` hace falta: `flutter analyze` no lo marca de más (`material_ui` no exporta `kDebugMode`).
- No se usa `pumpAndSettle` en estos tests (Flame sigue pidiendo frames).
- Rojo visto: el test no compilaba (`No named parameter with the name 'showDevTools'` en `CityApp`).
- Mutaciones (todas revertidas, con el editor):
  - `if (true)` en lugar de `if (widget.showDevTools)` (botón siempre): fallan 1.2 y el test actual del orden del `Stack` del grupo `building badge` (2 tests).
  - Por defecto `true` en lugar de `kDebugMode`: no falla ningún test (`city_app_test.dart` y `main_test.dart`), porque en los tests `kDebugMode` vale `true` y `pumpCityApp` siempre pasa el valor. Solo lectura del código.
  - Botón antes de `BuildingBadgeLayer`: falla el test de orden del grupo `dev tools button` (1 test).
  - Botón después de `BottomPanel`: falla el test de orden del grupo `dev tools button` (1 test).
  - `Alignment.topLeft` en `DevToolsButton` (archivo de T6, revertido): falla 1.1 sin hábito (1 test).

**Outcome:**

- `lib/ui/city_app.dart`: parámetro `showDevTools` (por defecto `kDebugMode`, con comentario), `if (widget.showDevTools) const DevToolsButton()` entre `Positioned.fill(BuildingBadgeLayer)` y `Align(BottomPanel)`, el comentario de la clase suma el botón, e imports de `package:flutter/foundation.dart` y `dev_tools_button.dart`.
- `test/ui/city_app_test.dart`: `pumpCityApp` suma `showDevTools = false`; grupo nuevo `dev tools button` con 4 tests (1.1 sin hábito, 1.1 con hábito, 1.2 y el orden del `Stack`).
- `test/main_test.dart` pasa sin cambios con el botón montado.
- `flutter analyze`: No issues found. `flutter test`: 940 tests, todos pasan.

## T8 — `DevToolsButton`: menú con dos opciones, cierre y "Avanzar un día" deshabilitado sin hábito

**Requisitos:** 1.6, 1.7, 2.9
**Depende de:** T6

**Descripción:**

`DevToolsButton` (`lib/ui/dev_tools_button.dart`) pasa de `StatelessWidget` (como lo deja T6) a `ConsumerWidget`, con el comentario de design.md (`DevToolsButton`, incluido "watches habitStoreProvider to enable "Avanzar un día""). En `build` lee `final hasHabit = ref.watch(habitStoreProvider) != null;` y el `itemBuilder` usa ese valor: `PopupMenuItem(value: DevTool.advanceDay, enabled: hasHabit, child: Text(advanceDayLabel))` y `PopupMenuItem(value: DevTool.reset, child: Text(resetLabel))`, en ese orden. El `watch` va en `build` y no adentro del `itemBuilder` (que Flutter llama al abrir el menú, fuera de `build`); es lo mismo que el `ref.watch(habitStoreProvider) != null` de design.md, puesto donde Riverpod lo permite. Sin `onSelected` todavía (T9). Nada más cambia: `SafeArea`, `Align`, `Padding`, `Material` e `IconButton` quedan como en T6 y sus tests pasan sin tocarlos.

Tests nuevos en `test/ui/dev_tools_button_test.dart`, grupo `menu`, con el helper de montaje de T6 más estos overrides: `habitRepositoryProvider` con un `FakeHabitRepository` (no lo usa T8, pero así estos tests siguen andando cuando T9 conecte `onSelected` y "Avanzar un día" guarde) e `initialHabitProvider` con un hábito local del grupo (`Habit.create`, como `savedHabit` en `test/ui/city_app_test.dart`) o null. El menú se abre con `tester.tap(find.byIcon(LucideIcons.wrench))` y `pumpAndSettle`. Los textos van literales en los tests ("Avanzar un día", "Reiniciar").

Rojo: el test de 2.9 (sin hábito, `enabled` falso) falla porque T6 dejó los ítems sin `enabled` (por defecto `true`); falta el `ConsumerWidget`. Los tests de 1.6 y 1.7 prueban lo que ya arman T6 y `PopupMenuButton`, y pueden quedar en verde de entrada: el de orden se prueba con una mutación revertida (invertir los dos ítems) y se anota en el Decision log; los de cierre quedan como tests de regresión del comportamiento de Flutter, y también se anota.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.6 — con un hábito, después de tocar la llave inglesa aparecen "Avanzar un día" y "Reiniciar" (uno de cada uno), y `tester.getTopLeft` de "Avanzar un día" tiene `dy` menor que el de "Reiniciar". Antes de tocar, ninguno de los dos textos está.
- 1.7 (elegir) — con un hábito, abrir el menú y tocar "Avanzar un día" lo cierra: después de `pumpAndSettle` no está ninguno de los dos textos. Se elige "Avanzar un día" y no "Reiniciar" a propósito: en T9 "Reiniciar" llama al reinicio, que este grupo no sobrescribe.
- 1.7 (tocar fuera) — con el menú abierto, `tester.tapAt` en un punto lejos del menú (por ejemplo `Offset(20, 700)`) lo cierra: no está ninguno de los dos textos.
- 2.9 — sin hábito, el `PopupMenuItem<DevTool>` de "Avanzar un día" tiene `enabled` falso y el de "Reiniciar" `enabled` verdadero; tocar "Avanzar un día" no cierra el menú (después de `pumpAndSettle` siguen los dos textos) y `habitStoreProvider` sigue null. Con un hábito, el de "Avanzar un día" tiene `enabled` verdadero.
- Diseño — `DevToolsButton` es `ConsumerWidget`, con el comentario de design.md y el `watch` en `build` (lectura del código); los tests de T6 pasan sin cambios; `tester.takeException()` es null en los tests nuevos; `flutter analyze` sin issues; los tests previos pasan.

**Estado:** [x] Hecho

**Decision log:**

- Helper local del grupo `menu`: `pumpMenu(tester, {habit})` llama a `pumpDevToolsButton` con `habitRepositoryProvider` → `FakeHabitRepository()` e `initialHabitProvider` → `habit` (null sin hábito). El hábito del grupo es `Habit.create(name: 'Leer', reminder: ReminderTime(21, 0), plot: Plot(12, 3), seed: 1)`, como `savedHabit` en `city_app_test.dart`. `openMenu` toca la llave inglesa y hace `pumpAndSettle` (acá no hay Flame).
- El `PopupMenuItem<DevTool>` de cada opción se toma como ancestro de su texto (`find.ancestor(of: find.text(...), matching: find.byType(PopupMenuItem<DevTool>))`) y se mira su `enabled`.
- 2.9: el toque sobre el ítem deshabilitado lleva `warnIfMissed: false` (el ítem deshabilitado no recibe el toque y `tester.tap` avisaría). `habitStoreProvider` se lee del contenedor con `ProviderScope.containerOf(tester.element(find.byType(DevToolsButton)))`.
- El `watch` va en `build` con un comentario que explica por qué no va en el `itemBuilder`. El comentario de la clase queda como el de design.md; la línea "watches habitStoreProvider..." de design.md va como comentario junto al `watch`.
- Import relativo `../game/habit/habit_providers.dart`, como los demás archivos de `lib/ui/`.
- Rojo visto: falló solo el test de 2.9 sin hábito (`Expected: false, Actual: <true>` en `enabled` de "Avanzar un día"). Los de 1.6, 1.7 (elegir), 1.7 (tocar fuera) y 2.9 con hábito pasaron de entrada: el orden se probó con la mutación de abajo; los de cierre quedan como tests de regresión del comportamiento de `PopupMenuButton`.
- Mutaciones (todas revertidas, con el editor):
  - Invertir los dos ítems: falla 1.6 (1 test).
  - `enabled: true` en "Avanzar un día": falla 2.9 sin hábito (1 test).
  - `enabled: hasHabit` también en "Reiniciar": falla 2.9 sin hábito (1 test).
  - `ref.read` en lugar de `ref.watch`: no falla ningún test, porque ningún test cambia el hábito con el botón ya montado (el valor de `build` es el mismo). Solo lectura del código.

**Outcome:**

- `lib/ui/dev_tools_button.dart`: `DevToolsButton` pasa a `ConsumerWidget`; en `build`, `final hasHabit = ref.watch(habitStoreProvider) != null;` y el ítem "Avanzar un día" con `enabled: hasHabit`; "Reiniciar" sin cambios; sin `onSelected`. Imports de `flutter_riverpod` y `habit_providers.dart`. El resto (`SafeArea`, `Align`, `Padding`, `Material`, `IconButton`) como en T6.
- `test/ui/dev_tools_button_test.dart`: grupo nuevo `menu` con 5 tests (1.6, 1.7 elegir, 1.7 tocar fuera, 2.9 sin hábito, 2.9 con hábito). Los 4 tests de T6 pasan sin cambios.
- `flutter analyze`: No issues found. `flutter test`: 945 tests, todos pasan.

## T9 — `DevToolsButton`: cada opción llama a su acción

**Requisitos:** 2.1 (soporte), 2.8 (soporte), 2.9 (soporte), 3.1 (soporte), 3.6 (soporte) — lo que hace cada acción ya lo prueban T4 y T5; acá se prueba que cada opción del menú llega a la suya. La pantalla (casillas, escena, rearmado) se ve en T10 y T12
**Depende de:** T4, T5, T8

**Descripción:**

En `lib/ui/dev_tools_button.dart`, el `PopupMenuButton<DevTool>` suma `onSelected`: con `DevTool.advanceDay` llama a `advanceDayOrToast(ref)` y con `DevTool.reset` a `resetOrToast(ref)` (design.md, `DevToolsButton`), por ejemplo con un `switch` sobre el valor. El `Future` que devuelven no se espera (`onSelected` es `void`); el aviso de error lo manejan las acciones. Sin confirmación antes de reiniciar. Nada más cambia: ítems, `enabled`, `SafeArea`, `Align`, `Padding`, `Material` e `IconButton` quedan como en T8.

Tests nuevos en `test/ui/dev_tools_button_test.dart`, grupo `actions`, con el helper de montaje de archivo de T6 más estos overrides: `habitRepositoryProvider` con un `FakeHabitRepository`, `initialHabitProvider` con un hábito local del grupo armado con `Habit.restore` y días 13 y 14 de diciembre de 2026 (o null), `clockProvider` fijo en `DateTime(2026, 12, 14, 10)` (como T4) y `appRestartProvider.overrideWithValue(() => restarts++)` (un contador local del test, como T5). Para "un hábito guardado" en los casos de "Reiniciar", el test pone en `fake.saved` el mismo hábito que pasa a `initialHabitProvider`, como T5. Como el helper monta `DevToolsButton` solo (sin `ToastHost`), el estado se lee del contenedor con `ProviderScope.containerOf(tester.element(find.byType(DevToolsButton)))`: `habitStoreProvider` y `toastProvider`. Se abre el menú con `tester.tap(find.byIcon(LucideIcons.wrench))` y `pumpAndSettle`, se toca el texto de la opción (literal: "Avanzar un día", "Reiniciar") y se vuelve a `pumpAndSettle` (Flutter llama a `onSelected` al cerrar el menú; el guardado del fake termina en ese mismo `pumpAndSettle`). El temporizador del aviso lo cancela el contenedor al desmontarse el `ProviderScope` al final del test.

Rojo: sin `onSelected`, elegir una opción solo cierra el menú (T8): el estado no cambia, `saveCount` y `clearCount` quedan en 0 y el contador de reinicio en 0. Los tests de T8 no se tocan y siguen en verde: nunca eligen "Reiniciar" (no sobrescriben `appRestartProvider`) y el de 1.7 (elegir) ahora guarda en su `FakeHabitRepository`.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 (soporte) — con días 13 y 14, elegir "Avanzar un día" deja en `habitStoreProvider` exactamente {12, 13 de diciembre de 2026}, `fake.saved` es el mismo objeto que el estado, `saveCount` es 1 y `toastProvider` es null.
- 2.8 (soporte) — con `fake.failNext`, elegir "Avanzar un día" deja `habitStoreProvider` en el mismo objeto de antes (`same(before)`, días 13 y 14), `fake.saved` en null, `saveCount` en 1 y `same(saveErrorToast)` en `toastProvider`; `tester.takeException()` es null (la excepción no se escapa de `onSelected`).
- 2.9 (soporte) — sin hábito, tocar "Avanzar un día" (deshabilitado) no guarda nada: `saveCount` es 0 y `habitStoreProvider` sigue null. Ahora que `onSelected` está conectado, confirma que Flutter no lo llama con el ítem deshabilitado.
- 3.1 (soporte) — con un hábito guardado, elegir "Reiniciar" deja `fake.saved` en null, `clearCount` en 1, el contador de reinicio en 1 y `toastProvider` en null, y después del `pumpAndSettle` no hay ningún diálogo en pantalla (`find.byType(Dialog)` no encuentra nada) ni el menú (no están "Avanzar un día" ni "Reiniciar").
- 3.6 (soporte) — con un hábito guardado y `fake.failNextClear`, elegir "Reiniciar" deja el contador de reinicio en 0, `clearCount` en 1, `fake.saved` en el hábito, `habitStoreProvider` en `same(before)` y `same(saveErrorToast)` en `toastProvider`; `tester.takeException()` es null.
- Diseño — `onSelected` solo elige la acción según el `DevTool`, sin `try`, sin `await` y sin diálogo (lectura del código); los tests de T6 y T8 pasan sin cambios; `flutter analyze` sin issues; los tests previos pasan.

**Estado:** [x] Hecho

**Decision log:**

- `onSelected: (tool) => switch (tool) { DevTool.advanceDay => advanceDayOrToast(ref), DevTool.reset => resetOrToast(ref) }`: una expresión `switch` exhaustiva sobre el enum (si se suma un `DevTool`, el analizador obliga a cubrirlo). El `Future` que devuelve la flecha se descarta porque `onSelected` es `void`; un comentario dice que no se espera porque las acciones muestran su propio aviso.
- Helper local del grupo `actions`: `pumpActions(tester, {repo, habit, onRestart})` llama a `pumpDevToolsButton` con `habitRepositoryProvider` → `repo`, `initialHabitProvider` → `habit`, `clockProvider` → `DateTime(2026, 12, 14, 10)` y `appRestartProvider` → `onRestart` (el contador `restarts++` del test). El hábito del grupo es `Habit.restore` con los mismos datos que `_habitWith` de `dev_tools_actions_test.dart` (días 13 y 14). `containerOf` lee el contenedor con `ProviderScope.containerOf(tester.element(find.byType(DevToolsButton)))`.
- `choose(tester, text)` abre el menú, toca el texto y hace `pumpAndSettle` dos veces (acá no hay Flame). El toque lleva `warnIfMissed: false` porque lo usa también el caso de 2.9 con el ítem deshabilitado; en los demás casos, si el toque no llegara, fallarían las aserciones de estado.
- 2.1 suma `restarts` en 0 (elegir "Avanzar un día" no reinicia). 2.8 comprueba también que los días siguen en {13, 14}.
- Rojo visto: fallaron 2.1 (días {13, 14} en lugar de {12, 13}), 2.8 (`saveCount` 0), 3.1 (`fake.saved` sigue con el hábito) y 3.6 (`clearCount` 0). 2.9 pasó de entrada, como se esperaba: sin `onSelected` tampoco guarda; queda como test de regresión de que Flutter no llama a `onSelected` con el ítem deshabilitado. Los tests de T6 y T8 siguieron en verde.
- Mutaciones (todas revertidas, con el editor):
  - Invertir los dos casos: fallan 2.1, 2.8, 3.1, 3.6 y además 1.7 (elegir) del grupo `menu`, porque "Avanzar un día" llama al reinicio y ese grupo no sobrescribe `appRestartProvider` (5 tests).
  - "Reiniciar" no llama a nada (`DevTool.reset => null`): fallan 3.1 y 3.6 (2 tests).
  - "Avanzar un día" no llama a nada: fallan 2.1 y 2.8 (2 tests).
  - `onSelected` `async` con `await` y `try`/`catch` alrededor: no falla ningún test, porque las acciones nunca lanzan (atrapan `HabitStorageException` ellas mismas). Solo lectura del código.

**Outcome:**

- `lib/ui/dev_tools_button.dart`: el `PopupMenuButton<DevTool>` suma `onSelected` con el `switch` sobre `DevTool` que llama a `advanceDayOrToast(ref)` o `resetOrToast(ref)`, sin `await`, sin `try` y sin diálogo. Import de `dev_tools_actions.dart`. Ítems, `enabled`, `SafeArea`, `Align`, `Padding`, `Material` e `IconButton` como en T8.
- `test/ui/dev_tools_button_test.dart`: grupo nuevo `actions` con 5 tests (2.1, 2.8, 2.9, 3.1, 3.6). Los 4 tests de T6 y los 5 de T8 pasan sin cambios.
- `flutter analyze`: No issues found. `flutter test`: 950 tests, todos pasan.

## T10 — `AppRoot`: reiniciar con un hábito rearma la app como en la primera apertura

**Requisitos:** 3.1, 3.2, 3.7 — los casos desde parcela o formulario, sin hábito, volver a crear y borrado fallido son T10b; que lo borrado sobreviva a reabrir con `SharedPreferences` es T11
**Depende de:** T7, T9

**Descripción:**

Agregar `AppRoot` a `lib/ui/app_root.dart`, debajo de `appRestartProvider` (T5), con el comentario de design.md (`AppRoot` y `appRestartProvider`): `StatefulWidget` con `repository` (`HabitRepository`), `initialHabit` (`Habit?`), `showDevTools` (por defecto `kDebugMode`) y `textTheme`. El estado guarda `_initialHabit` (arranca en `widget.initialHabit`) y `_generation` (arranca en 0); `build` devuelve `ProviderScope(key: ValueKey(_generation), overrides: [habitRepositoryProvider.overrideWithValue(widget.repository), initialHabitProvider.overrideWithValue(_initialHabit), appRestartProvider.overrideWithValue(_restart)], child: CityApp(showDevTools: widget.showDevTools, textTheme: widget.textTheme))`; `_restart()` hace `setState` con `_initialHabit = null` y `_generation++`. `AppRoot` importa la interfaz `HabitRepository` de `lib/domain/` y no importa `lib/data/`. `main()` no cambia todavía (T11).

Tests nuevos en `test/ui/city_app_test.dart`, grupo `AppRoot restart`, con dos helpers a nivel de archivo (los reusa T10b):

- `pumpAppRoot(tester, {required FakeHabitRepository repo, Habit? initialHabit})`: 400 × 800 con `devicePixelRatio = 1` y `addTearDown(tester.view.reset)`, como `pumpCityApp`; monta `AppRoot(repository: repo, initialHabit: initialHabit, showDevTools: true, textTheme: testTextTheme)`, espera `loaded` del `CityGame` con `tester.runAsync` y dos `pump`, y devuelve el juego.
- `restartFromMenu(tester)`: toca `find.byIcon(LucideIcons.wrench)`, deja abrir el menú y toca "Reiniciar" (literal), y deja correr el reinicio; después toma el `CityGame` que haya en el árbol (`_gameOf`), espera su `loaded` con `tester.runAsync` y dos `pump`, y lo devuelve. **Sin `pumpAndSettle`**: la escena de Flame pide cuadros siempre y no termina nunca; las animaciones del menú se dejan correr con `pump` de duración fija (por ejemplo `const Duration(milliseconds: 500)`, más que los 300 ms del menú). Si el reinicio no ocurrió (T10b, borrado fallido), devuelve el mismo juego de antes.

El caso usa un hábito local del grupo armado con `Habit.restore` en la parcela `Plot(12, 3)` (tiene árboles encima: `test/game/plot/plot_placement_test.dart`), pasado por `initialHabit` y puesto también en `repo.saved` ("un hábito guardado", como T5). `containerOf` (`test/game/city_game_harness.dart`) busca el contenedor desde el `GameWidget`, así que después del reinicio lee el contenedor **nuevo**.

Rojo: `AppRoot` no existe y el test no compila.

**Criterios de aceptación (trazados desde requirements.md):**

- Antes de reiniciar — se ven el badge (`BuildingBadge`) y el cajón (`HabitDrawer`), no se ve la bienvenida, y ningún árbol toca `Plot(12, 3)` (`_decorOf(game).where((c) => touchesPlot(c.decor, Plot(12, 3)))` vacío). Así el después prueba un cambio y no un estado que ya estaba.
- 3.1 (sin confirmación) — un solo `restartFromMenu`: no aparece ningún diálogo (`find.byType(Dialog)` no encuentra nada) ni el menú ("Avanzar un día" y "Reiniciar" no están).
- 3.1 (la app como en la primera apertura) — el juego que devuelve `restartFromMenu` no es el de antes (`isNot(same(old))`) y en él: `_decorOf` tiene 45 árboles y alguno toca `Plot(12, 3)`; no hay `BuildingComponent` en `world.children`; la parcela fantasma no se ve (`_ghostOf(game).isVisible` falso); la cámara está en el encuadre inicial (`camera.viewfinder.position` en `isVectorCloseTo(0, 256)` y `zoom == MapConfig.initialZoom`, los valores del test `7.2` del grupo `habit form`). En la pantalla: se ve "Elegí una parcela para construir tu hábito" y no están `BuildingBadge` ni `HabitDrawer`; no hay aviso: `find.descendant(of: find.byType(ToastHost), matching: find.byType(DsToast))` no encuentra nada y `containerOf(tester).read(toastProvider)` es null (la tarjeta de bienvenida `PlotCard` también es un `DsToast`, así que nunca se busca `find.byType(DsToast)` suelto); `containerOf(tester).read(habitStoreProvider)` es null.
- 3.2 — `repo.saved` es null y `repo.clearCount` es 1 (lo que pasa al reabrir de verdad es T11).
- 3.7 — después de reiniciar, `find.byType(DevToolsButton)` y `find.byIcon(LucideIcons.wrench)` encuentran uno.
- Diseño — `tester.takeException()` es null; `AppRoot` con el comentario de design.md, sin imports de `lib/data/`, y `_restart` que pone `_initialHabit` en null y suma `_generation` dentro de `setState` (lectura del código); `flutter analyze` sin issues; los tests previos pasan.

**Estado:** [x] Hecho

**Decision log:**

- `_AppRootState` guarda `late Habit? _initialHabit = widget.initialHabit` e `int _generation = 0`; `_restart()` es `setState(() { _initialHabit = null; _generation++; })`, tal cual design.md. Al reiniciar no se vuelve a leer el repositorio (`repository.load()`): design.md pide poner el hábito inicial en null, y como el reinicio solo ocurre después de un `clear()` que salió bien, es lo mismo.
- `AppRoot` importa `domain/habit.dart`, `domain/habit_repository.dart`, `habit_providers.dart`, `city_app.dart` y `material_ui` (por `TextTheme`); no importa `lib/data/`. El import de `game/city_game.dart` está solo por la referencia `[CityGame]` del comentario de design.md; `flutter analyze` no lo marca.
- Helpers a nivel de archivo en `test/ui/city_app_test.dart` (los reusa T10b): `pumpAppRoot(tester, {required repo, initialHabit})` (400 × 800, `devicePixelRatio = 1`, `addTearDown(tester.view.reset)`, monta `AppRoot(..., showDevTools: true, textTheme: testTextTheme)`, espera `loaded` con `runAsync` y dos `pump`) y `restartFromMenu(tester)`: toca la llave inglesa, `pump()` + `pump(500 ms)`, toca "Reiniciar", `pump()` + `pump(500 ms)` (el `clear()` del fake termina en ese tramo y el `setState` del reinicio se construye), toma el juego con `_gameOf`, espera su `loaded` con `runAsync` y dos `pump`. Sin `pumpAndSettle`.
- El caso usa un hábito local del grupo con `Habit.restore` en `Plot(12, 3)` (días 13 y 14 de diciembre de 2026), en `initialHabit` y en `repo.saved`. El aviso se busca dentro de `ToastHost` y con `toastProvider`, nunca con `find.byType(DsToast)` suelto (la `PlotCard` de bienvenida también es un `DsToast`). "Sin edificio" se comprueba con `BuildingComponent` (el `HabitSiteComponent` siempre existe).
- Rojo visto: el test no compilaba (`Method not found: 'AppRoot'`).
- Mutaciones (todas revertidas, con el editor):
  - `ProviderScope` sin `key`: falla el test por `isNot(same(old))` (el juego sigue siendo el mismo).
  - `_restart` sin `_generation++` (solo pone el hábito en null): falla igual, por `isNot(same(old))`.
  - `_restart` sin `_initialHabit = null` (solo suma la generación): falla por `_decorOf(game)` con 41 árboles en lugar de 45 (el juego nuevo arranca con el hábito y despeja su parcela).
  - `resetOrToast` (T5) leyendo `appRestartProvider` **después** del `await`: **tampoco** falla con el `AppRoot` real. El `DevToolsButton` y su contenedor siguen vivos mientras se espera `clear()`; el contenedor viejo recién se tira cuando se llama al reinicio, así que leerlo después del `await` todavía funciona. Sigue quedando en lectura del código (criterio de Diseño de T5).

**Outcome:**

- `lib/ui/app_root.dart`: `AppRoot` (`StatefulWidget` con `repository`, `initialHabit`, `showDevTools` por defecto `kDebugMode` y `textTheme`, y el comentario de design.md) debajo de `appRestartProvider`. `build` devuelve `ProviderScope(key: ValueKey(_generation), overrides: [habitRepositoryProvider, initialHabitProvider, appRestartProvider → _restart], child: CityApp(showDevTools, textTheme))`. `main()` sin cambios (T11).
- `test/ui/city_app_test.dart`: helpers de archivo `pumpAppRoot` y `restartFromMenu`; grupo nuevo `AppRoot restart` con 1 test (antes de reiniciar, 3.1 sin confirmación y como en la primera apertura, 3.2 y 3.7).
- `flutter analyze`: No issues found. `flutter test`: 951 tests, todos pasan.

## T10b — `AppRoot`: reiniciar desde parcela o formulario, sin hábito, volver a crear y borrado fallido

**Requisitos:** 3.3, 3.4, 3.5, 3.6 (en pantalla; la acción ya la prueban T5 y T9)
**Depende de:** T10

**Descripción:**

Tests de integración en `test/ui/city_app_test.dart`, grupo `AppRoot restart` (el de T10), con `pumpAppRoot` y `restartFromMenu` de T10, un `FakeHabitRepository` nuevo por test y los textos literales. No se espera código nuevo: lo que prueban sale de `AppRoot` (T10), `resetOrToast` (T5) y `DevToolsButton` (T9). Pueden quedar en verde apenas se escriben; entonces cada caso se prueba con una mutación revertida y se anota en el Decision log: para 3.3, 3.4 y 3.5, `AppRoot` sin la `key` del `ProviderScope` (el contenedor viejo sigue); para 3.6, `resetOrToast` que reinicia también cuando el borrado falla. Si un test falla por otra causa, se anota y se arregla en esta tarea solo si está dentro de lo que dice design.md; si no, se frena y se pregunta.

Para la parcela elegida y el formulario se usan los mismos toques que el grupo `habit form`: tocar `Offset(129.6, 352)` elige `Plot(4, 7)` y `_buttonOf('Construir acá')` abre el formulario. Con el formulario abierto el botón está debajo del velo en el `Stack` (T7), pero el velo es `IgnorePointer` (`lib/ui/bottom_panel.dart`; design.md, `CityApp`), así que la llave inglesa se toca igual.

Para 3.3, `createWithTaps` hoy es local al grupo `building badge`: se sube a nivel de archivo sin cambiarla (sus dos usos en `building badge` quedan igual) y se reusa. Justo después de crear, el `BuildingComponent` todavía no muestra etapa (`stage` null hasta que corre la secuencia de inicio), así que para ver `plotMarked` en la escena se corre la secuencia como el test `1.2 / 2.2` de `building badge`: `game.update(0)` y `game.update(0.01)` hasta `sequenceLength(StageTransition.start, SequenceStyle.full, travel: truckRouteFor(const Plot(4, 7)).travelTime)`, sobre el juego que devolvió `restartFromMenu`.

Avisos: la tarjeta de parcela (`PlotCard`) también es un `DsToast`, así que "hay aviso" o "no hay aviso" se busca dentro de `ToastHost` (`find.descendant(of: find.byType(ToastHost), matching: find.byType(DsToast))`) y con `toastProvider`, nunca con `find.byType(DsToast)` suelto. El caso de 3.6 deja el aviso a la vista: al final se hace `await tester.pump(ToastNotifier.visibleFor)`, como el grupo `checkbox flow`, para que no quede el temporizador pendiente.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.4 (parcela elegida) — sin hábito, después de elegir `Plot(4, 7)` (se ve "Parcela lista" y `plotSelectionProvider` es `ChoosingPlot`), `restartFromMenu` devuelve otro `CityGame` (`isNot(same(old))`); se ve "Elegí una parcela para construir tu hábito", no se ve "Parcela lista", `containerOf(tester).read(plotSelectionProvider)` es `NoPlot()` y en el juego nuevo `_ghostOf(game).isVisible` es falso.
- 3.4 (formulario abierto) — sin hábito, después de elegir `Plot(4, 7)` y tocar "Construir acá" (se ve `HabitFormSheet`), `restartFromMenu` devuelve otro `CityGame`; no está `HabitFormSheet`, se ve la bienvenida y `plotSelectionProvider` es `NoPlot()`. Que la llave inglesa se pudo tocar con el velo encima queda probado porque el juego cambió.
- 3.5 — sin hábito, sin parcela elegida y con `repo.saved` null, `restartFromMenu` devuelve otro `CityGame`, se ve la bienvenida, `repo.clearCount` es 1, `toastProvider` del contenedor nuevo es null, no hay `DsToast` dentro de `ToastHost` y `tester.takeException()` es null.
- 3.3 — con un hábito guardado (como en T10, en `Plot(12, 3)`), después de `restartFromMenu` y `createWithTaps`: `repo.saved` no es null, tiene nombre "Leer", parcela `Plot(4, 7)` y `completedDates` vacío, y `repo.saveCount` es 1; `containerOf(tester).read(habitDetailProvider)!.stage` es `BuildingStage.plotMarked`; en el juego nuevo hay un solo `BuildingComponent`, en `Plot(4, 7)`, y después de correr la secuencia de inicio su `stage` es `BuildingStage.plotMarked`; se ven el badge (`BuildingBadge`, nombre "Leer") y el cajón (`HabitDrawer`).
- 3.6 — con un hábito guardado (como en T10) y `repo.failNextClear`, `restartFromMenu` devuelve el mismo `CityGame` (`same(old)`); siguen el badge (`BuildingBadge`) y el cajón (`HabitDrawer`), no se ve la bienvenida, `containerOf(tester).read(habitStoreProvider)` no es null, `repo.saved` sigue siendo el hábito, `repo.clearCount` es 1, y dentro de `ToastHost` se ven "No pudimos guardar los cambios." y "Probá de nuevo en un rato." (literales); `tester.takeException()` es null.
- Diseño — `createWithTaps` a nivel de archivo sin cambios en su cuerpo y los tests de `building badge` pasan sin tocarlos; cada caso en verde de entrada probado con su mutación revertida y anotado; `flutter analyze` sin issues; los tests previos (incluidos los de T10) pasan.

**Estado:** [x] Hecho

**Decision log:**

- No hubo código de producción nuevo: los cinco tests quedaron en verde apenas se escribieron (lo que prueban ya lo hacen `AppRoot`, `resetOrToast` y `DevToolsButton`).
- `createWithTaps` se movió del grupo `building badge` al nivel de archivo (debajo de `_cardContent`) con el mismo cuerpo y el mismo comentario; sus dos usos en `building badge` no cambiaron.
- Parcela y formulario se eligen con los toques del grupo `habit form` (`tapAt(Offset(129.6, 352))` y `_buttonOf('Construir acá')`), sin el helper `openForm` porque es local a ese grupo. Con el formulario abierto la llave inglesa se tocó sin problema (el velo es `IgnorePointer`).
- En 3.3 la secuencia de inicio se corre sobre el juego que devolvió `restartFromMenu`, igual que el test `1.2 / 2.2` (`game.update(0)` y pasos de 0.01 hasta `sequenceLength(...)`), antes de mirar `stage` del `BuildingComponent`.
- Avisos: en 3.5 y 3.6 se buscan dentro de `ToastHost` (y en 3.5 también `toastProvider` null); en 3.6 los dos textos literales se buscan dentro del `DsToast` de `ToastHost`, y el test termina con `pump(ToastNotifier.visibleFor)`. Sin `pumpAndSettle`.
- Mutaciones (todas revertidas, con el editor):
  - `ProviderScope` sin `key` en `AppRoot`: fallan 3.4 (parcela), 3.4 (formulario) y 3.5 por `isNot(same(old))` (además del test de T10); 3.3 falla en `createWithTaps` porque no aparece "Construir acá" (el contenedor viejo sigue con el hábito, así que tocar la parcela no la elige). 3.6 sigue en verde, como corresponde.
  - `resetOrToast` sin el `return` después del aviso (reinicia también cuando el borrado falla): falla solo 3.6, por `same(old)` (el juego es otro). Los demás siguen en verde.

**Outcome:**

- `test/ui/city_app_test.dart`: `createWithTaps` a nivel de archivo; grupo `AppRoot restart` con 5 tests nuevos: 3.4 con parcela elegida, 3.4 con el formulario abierto, 3.5 sin hábito, 3.3 volver a crear después de reiniciar y 3.6 borrado fallido.
- Sin cambios en `lib/`.
- `flutter analyze`: No issues found. `flutter test`: 956 tests, todos pasan.

## T11 — `main()` monta `AppRoot`: lo avanzado y lo reiniciado sobreviven a reabrir

**Requisitos:** 2.7, 3.2
**Depende de:** T10

**Descripción:**

`lib/main.dart` sigue creando el `SharedPrefsHabitRepository` y leyendo el hábito antes de `runApp`, pero monta `AppRoot(repository: repo, initialHabit: repo.load())` en lugar del `ProviderScope` (design.md, `main()`); `showDevTools` queda en su valor por defecto, `kDebugMode`. Los imports de `flutter_riverpod` y `habit_providers.dart` quedan sin uso y se sacan (lo marca `flutter analyze`). El comentario de `main()` sigue valiendo.

Tests nuevos en `test/main_test.dart`, grupo `dev tools`, con `pumpMain` (corre el `main()` real; en los tests `kDebugMode` vale `true`, así que el botón está). Los hábitos guardados se arman con `Habit.restore` (nombre "Leer", parcela `Plot(12, 3)` = `_plot`) y se pasan a `pumpMain` con `HabitJsonCodec.encode`, como el test `8.1 / 8.2`.

Reloj: `pumpMain` no permite fijar `clockProvider` (el `ProviderScope` lo arma `main()`), pero no hace falta: `advanceDay()` no lee "hoy" (T3) y lo que se compara son las fechas guardadas y cargadas. Se usan fechas fijas (13 y 14 de diciembre de 2026) sin depender del día en que corre el test.

Elegir una opción del menú: tocar `find.byIcon(LucideIcons.wrench)`, `pump(const Duration(milliseconds: 500))`, tocar el texto (literal: "Avanzar un día", "Reiniciar") y otro `pump(const Duration(milliseconds: 500))`. **Sin `pumpAndSettle`**: la escena de Flame pide cuadros siempre (como `restartFromMenu` de T10, que vive en `city_app_test.dart` y no se importa desde acá).

Reabrir: no se llama a `pumpMain` sobre la app montada, porque un segundo `runApp` con otro `AppRoot` en la raíz reusa el `State` viejo (mismo tipo, sin `key`): conserva `_initialHabit` y el contenedor, y el test pasaría sin leer nada del almacenamiento. Se copia lo guardado (`(await SharedPreferences.getInstance())` → mapa con la clave `SharedPrefsHabitRepository.key` si está), se desmonta la app con `await tester.pumpWidget(const SizedBox.shrink())` y recién ahí se llama a `pumpMain(tester, copia)`, que con `setMockInitialValues` arranca un almacenamiento nuevo con esos valores.

Rojo: con el `main()` actual (`ProviderScope` sin `appRestartProvider`), elegir "Reiniciar" hace que `resetOrToast` lance `UnimplementedError` desde `onSelected` y el test de 3.2 falla. El de 2.7 puede quedar en verde de entrada (el guardado ya lo hace `HabitStore.advanceDay()`, T3); se prueba con una mutación revertida (`advanceDay()` sin `save`) y se anota en el Decision log.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.7 — con un hábito guardado con días 13 y 14 de diciembre de 2026, elegir "Avanzar un día" deja en las preferencias un JSON que `HabitJsonCodec.decode` lee con `completedDates` exactamente {12, 13 de diciembre}; después de desmontar y volver a correr `pumpMain` con esa copia, el juego es otro (`isNot(same(old))`) y `containerOf(tester).read(habitStoreProvider)` tiene nombre "Leer", parcela `_plot` y `completedDates` exactamente {12, 13 de diciembre}; `tester.takeException()` es null.
- 3.2 — con un hábito guardado, elegir "Reiniciar" deja las preferencias sin la clave `habit` (`containsKey(SharedPrefsHabitRepository.key)` falso) y se ve "Elegí una parcela para construir tu hábito"; después de desmontar y volver a correr `pumpMain` con esa copia (vacía), se ve la bienvenida, `habitStoreProvider` es null y `_decorOf(game)` tiene 45 árboles; `tester.takeException()` es null.
- Diseño — `main()` monta `AppRoot` sin pasar `showDevTools` y sin `ProviderScope` propio (lectura del código); los tres tests actuales de `main_test.dart` pasan sin cambios con `main()` montando `AppRoot` (ya pasaban con el botón desde T7; acá cambia la raíz); `flutter analyze` sin issues; los tests previos pasan.

**Estado:** [x] Hecho

**Decision log:**

- Rojo visto: el test de 3.2 falló con `UnimplementedError: overridden in AppRoot`, lanzado por `resetOrToast` al leer `appRestartProvider` (el `ProviderScope` del `main()` viejo no lo sobrescribe). El de 2.7 quedó en verde de entrada, como se esperaba.
- Helpers locales del grupo `dev tools`: `chooseFromMenu(tester, label)` y `reopen(tester)` (copia la clave `habit` de las preferencias si está, desmonta con `pumpWidget(const SizedBox.shrink())` y llama a `pumpMain` con la copia). El hábito guardado se arma una vez en el grupo con `Habit.restore` (13 y 14 de diciembre de 2026) y `HabitJsonCodec.encode`. Sin `pumpAndSettle`.
- Desvío de la Descripción en `chooseFromMenu`: con solo `pump(500 ms)` después de cada toque, el toque sobre la opción no llegaba (la ruta del menú todavía ignoraba los toques en ese cuadro). Se usa `pump()` + `pump(500 ms)`, como `restartFromMenu` de T10.
- En 3.2, después de "Reiniciar" se espera el `loaded` del juego nuevo (con `runAsync` y dos `pump`, como `restartFromMenu`) antes de desmontar: si se desmonta mientras carga, su `RiverpodAwareGameWidget` llama a `setState` después de `dispose` y `takeException` no da null. Es del test (en el teléfono, cerrar la app termina el proceso); no se tocó `lib/`.
- La copia usa el elemento de mapa null-aware (`key: ?stored`): `flutter analyze` marca `use_null_aware_elements` con un `if`.
- Mutaciones (todas revertidas, con el editor):
  - `advanceDay()` sin `save` (pedida por la tarea): falla 2.7 en lo guardado (`completedDates` 13 y 14 en lugar de 12 y 13).
  - `resetOrToast` sin `clear()` (extra): falla 3.2 en `containsKey(SharedPrefsHabitRepository.key)` (sigue la clave).

**Outcome:**

- `lib/main.dart`: monta `AppRoot(repository: repo, initialHabit: repo.load())` sin `showDevTools` ni `ProviderScope` propio; se sacaron los imports de `flutter_riverpod`, `habit_providers.dart` y `city_app.dart`. El comentario de `main()` no cambió.
- `test/main_test.dart`: grupo `dev tools` con 2 tests (2.7 y 3.2) y sus helpers; los tres tests previos sin cambios.
- `flutter analyze`: No issues found. `flutter test`: 958 tests, todos pasan.

## T12 — `CityApp`: avanzar el día libera las casillas sin animación, y de 0 a 7

**Requisitos:** 2.1, 2.2, 2.6, 2.10 — en pantalla y en la escena; las fechas, el guardado y `habitDetailProvider` ya los prueban T1 y T3
**Depende de:** T7, T9, T10b (deja `createWithTaps` a nivel de archivo)

**Descripción:**

Tests de integración en `test/ui/city_app_test.dart`, grupo `advance a day`, con un `FakeHabitRepository` nuevo por test (`setUp`) y los textos literales. No se espera código nuevo (design.md, Flujo de datos, paso 4: `transitionFor` devuelve null con la misma etapa, "no hace falta ninguna guarda nueva"). Pueden quedar en verde apenas se escriben; entonces se prueban con mutaciones revertidas y se anotan en el Decision log: para 2.1, `advanceDay()` que publica y guarda `before` sin correr las fechas (las casillas siguen tildadas); para 2.2, `shiftedBackOneDay()` que además pierde la fecha más nueva (la cantidad baja, `transitionFor` da `correction` y aparece una `ConstructionSequence`). Si un test falla por otra causa, se anota y se arregla en esta tarea solo si está dentro de lo que dice design.md; si no, se frena y se pregunta.

Helpers locales del grupo:

- `habitWith(Set<CalendarDate> done)`: `Habit.restore` con nombre "Leer", `purpose` vacío, recordatorio 21:00, parcela `Plot(4, 7)` (como el grupo `habit drawer`: con el cajón desplegado el badge no queda en el borde del mapa) y `seed` 1.
- `pumpWith(tester, {Habit? habit})`: enciende "reducir movimiento" **por el sistema**, como el test `8.1` del grupo `reduce motion` (`tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true)` y `addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue)`). No se sobrescribe `reduceMotionProvider`: es un `Notifier` y `ReduceMotionSync` le publica el valor del sistema después del primer cuadro, así que un override quedaría pisado. Monta `pumpCityApp(tester, showDevTools: true, overrides: [clockProvider.overrideWithValue(() => DateTime(2026, 12, 14, 10)), habitRepositoryProvider.overrideWithValue(repo), initialHabitProvider.overrideWithValue(habit)])`, comprueba `containerOf(tester).read(reduceMotionProvider)` verdadero y devuelve el juego.
- `settleScene(game)`: `game.update(0)` y después `game.update(0.01)` mientras haya alguna `ConstructionSequence` en `game.world.children`, con un tope de 10 s simulados que hace fallar el test si se pasa (nunca un bucle sin fin). Con el estilo `reduced` las secuencias duran menos de un segundo y no usan el camión.
- `advanceDayFromMenu(tester, game)`: toca `find.byIcon(LucideIcons.wrench)`, `pump(const Duration(milliseconds: 500))`, toca "Avanzar un día", `pump(const Duration(milliseconds: 500))`, y después `game.update(0)` y un `pump()`: `game.world.add` deja la secuencia en espera hasta el próximo `update`, así que sin ese `update(0)` una `ConstructionSequence` nueva no estaría todavía en `world.children` y el chequeo de 2.2 pasaría aunque se hubiera agregado. **Sin `pumpAndSettle`**: la escena de Flame pide cuadros siempre.
- `buildingOf(game)`: `game.world.children.whereType<BuildingComponent>().single`; `sequencesOf(game)`: `game.world.children.whereType<ConstructionSequence>()`.
- Finders como los del grupo `5.4 badge and card agree`: la casilla del badge es `find.descendant(of: find.byType(BuildingBadge), matching: find.byKey(DsCheckboxChip.pillKey))` y su estado se lee de `tester.widget<BuildingBadge>(...)` (`checked`; habilitada = `onToggle` no null); la de la tarjeta, `find.descendant(of: find.byType(HabitCard), matching: find.byType(DsCheckbox))` (`value`; habilitada = `onChanged` no null). La tarjeta solo está con el cajón desplegado: se despliega como `expandDrawer` del grupo `habit drawer` (`containerOf(tester).read(habitDrawerProvider.notifier).expand()`, `pump()` y `pump(HabitDrawer.motionDuration)`), escrito de nuevo en el grupo porque aquel helper es local.

El texto de la tarjeta se compara con el literal, como el grupo `5.4` ("Día 2 de 7 · pendiente hoy"), que es lo que arma `dayProgressLabel` de `lib/ui/habit_detail_texts.dart`; el nombre de la etapa, con `stageLabel` del mismo archivo ("Cimientos", "Inaugurado").

Para 2.10 se usa `createWithTaps` (archivo, T10b) sobre la app sin hábito: crea "Leer" en `Plot(4, 7)`. Justo después de crear, el `BuildingComponent` todavía no muestra etapa (`stage` null hasta que corre la secuencia de inicio, comentario de `building_component.dart`), así que antes del primer tilde se corre `settleScene`. Con el cajón plegado el badge de `Plot(4, 7)` queda por encima del cajón (test `collapsed` del grupo `habit drawer`) y se toca sin mover el mapa.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 — con `habitWith({13 y 14 de diciembre de 2026})` y el cajón desplegado, antes: badge con `checked` verdadero, casilla de la tarjeta con `value` verdadero y "Día 2 de 7 · cumplido hoy" en la tarjeta. Después de `advanceDayFromMenu`: badge con `checked` falso y `onToggle` no null; casilla de la tarjeta con `value` falso y `onChanged` no null; en la tarjeta se ve "Día 2 de 7 · pendiente hoy" y no "Día 2 de 7 · cumplido hoy"; `containerOf(tester).read(habitStoreProvider)!.completedDates` es exactamente {12, 13 de diciembre}; no hay aviso (`toastProvider` null y ningún `DsToast` dentro de `ToastHost`; nunca `find.byType(DsToast)` suelto, porque la `PlotCard` también es un `DsToast`); `tester.takeException()` es null.
- 2.2 — con el mismo hábito (montado ya guardado: la escena arranca sin secuencia), antes: `sequencesOf(game)` vacío y `buildingOf(game).stage` es `BuildingStage.foundations`. Después de `advanceDayFromMenu` y otros dos `pump(const Duration(milliseconds: 100))` con `game.update(0)` entre medio: `sequencesOf(game)` sigue vacío, `buildingOf(game)` es el mismo objeto de antes (`same`) con `stage` `BuildingStage.foundations`, `habitDetailProvider.stage` es `BuildingStage.foundations` y `completedCount` es 2; el chip de la tarjeta (cajón desplegado) sigue diciendo "Cimientos".
- 2.6 — con 7 días seguidos del 7 al 13 de diciembre de 2026 y hoy 14 (inaugurado sin hoy cumplido, así la casilla ya está deshabilitada antes y "sigue" se prueba de verdad; el caso con hoy cumplido lo cubren T3 y el final de 2.10), con el cajón desplegado, antes: badge con `checked` verdadero y `onToggle` null, casilla de la tarjeta con `value` verdadero y `onChanged` null. Después de `advanceDayFromMenu`: lo mismo (las dos tildadas en gris y deshabilitadas); `completedDates` del estado son del 6 al 12 de diciembre, `isCompleted` verdadero; `buildingOf(game).stage` y `habitDetailProvider.stage` son `BuildingStage.inaugurated`; `sequencesOf(game)` vacío; el chip de la tarjeta dice "Inaugurado".
- 2.10 — con `pumpWith(tester)` sin hábito, `createWithTaps` y `settleScene`: `buildingOf(game).stage` es `BuildingStage.plotMarked` (estado 0). Después, siete veces: tocar la casilla del badge y `pump()`; `habitDetailProvider.stage` es `BuildingStage.values[i]`; `settleScene`; `buildingOf(game).stage` es `BuildingStage.values[i]` y se anota en una lista; `advanceDayFromMenu`; `sequencesOf(game)` vacío y `buildingOf(game).stage` sigue en `BuildingStage.values[i]`; en las vueltas 1 a 6 el badge queda con `checked` falso y `onToggle` no null. Al final la lista anotada es `BuildingStage.values.sublist(1)` (de `excavation` a `inaugurated`, en orden), el estado tiene `isCompleted` verdadero, el badge queda con `checked` verdadero y `onToggle` null, `repo.saveCount` es 15 (crear, 7 tildes y 7 avances) y `tester.takeException()` es null.
- Diseño — sin cambios en `lib/` (salvo un arreglo anotado dentro de design.md); cada caso en verde de entrada probado con su mutación revertida y anotado; los helpers locales del grupo, sin `pumpAndSettle` y sin override de `reduceMotionProvider` (lectura del código); `flutter analyze` sin issues; los tests previos pasan.

**Estado:** [x] Hecho

**Decision log:**

- No hubo código de producción nuevo: los cuatro tests quedaron en verde apenas se escribieron (lo que prueban ya lo hacen `HabitStore.advanceDay()`, `HabitDetail` y `HabitSiteComponent`, que no arma secuencia cuando la etapa no cambia).
- Helpers locales del grupo `advance a day` como dice la Descripción: `habitWith`, `pumpWith` (reducir movimiento por el sistema con `FakeAccessibilityFeatures(disableAnimations: true)` y `addTearDown`, sin override de `reduceMotionProvider`), `settleScene` (tope de 10 s simulados con `fail`), `advanceDayFromMenu`, `expandDrawer` (escrito de nuevo), `buildingOf`, `sequencesOf`. En `advanceDayFromMenu` se usa `pump()` + `pump(500 ms)` después de cada toque, como `restartFromMenu` de T10 (con solo `pump(500 ms)` el toque sobre la opción no llega). Sin `pumpAndSettle`; el aviso se busca dentro de `ToastHost`, nunca con `find.byType(DsToast)` suelto.
- En 2.10 la casilla del badge se toca con el cajón plegado, sin mover el mapa, y `settleScene` corre antes del primer tilde (la etapa es null hasta que termina la secuencia de inicio).
- Mutaciones (todas revertidas, con el editor):
  - 2.1 — `advanceDay()` publica y guarda `before` sin correr las fechas: fallan 2.1 (badge sigue tildado), 2.6 (`completedDates` 7 al 13 en lugar de 6 al 12) y 2.10 (badge tildado después de avanzar). 2.2 sigue en verde, como corresponde (la etapa no cambia).
  - 2.2 — `shiftedBackOneDay()` que además pierde la fecha más nueva: fallan los cuatro; 2.2 en `building.stage` (`excavation` en lugar de `foundations`), 2.1 en "Día 2 de 7 · pendiente hoy", 2.6 en `isCompleted`/la casilla y 2.10 en la etapa.
- Hallazgo sobre 2.2: con estilo `reduced` la corrección dura 0,3 s, y el `pump(500 ms)` después de tocar "Avanzar un día" ya la deja terminar y salir de `world.children`. Con la mutación se comprobó (con un `expect` temporal, ya sacado) que justo después de `advanceDayFromMenu` `sequencesOf(game)` ya está vacío: el chequeo de "sin secuencia" de 2.2 no ve una corrección reducida. El test igual falla con la mutación porque el edificio muestra otra etapa (`same(building)` + `stage`), que es lo que importa para "sin animación". No se cambió el helper (la Descripción fija esos `pump`); no es un bug de producción.

**Outcome:**

- `test/ui/city_app_test.dart`: import de `construction_sequence.dart` y grupo `advance a day` con 4 tests nuevos (2.1, 2.2, 2.6, 2.10) y sus helpers locales.
- Sin cambios en `lib/`.
- `flutter analyze`: No issues found. `flutter test`: 962 tests, todos pasan.

## T13 — `CityApp`: el botón no se superpone con la tarjeta, el formulario ni el cajón

**Requisitos:** 1.4 (sin teclado; con el teclado abierto lo revisa T14 en el A55, como dice design.md, Estrategia de testing)
**Depende de:** T7

**Descripción:**

Tests de integración en `test/ui/city_app_test.dart`, grupo `dev tools button` (lo crea T7), con `pumpCityApp(tester, showDevTools: true, ...)` a 400 × 800 y sin `padding` simulado. No se espera código nuevo en `lib/` (design.md, Interfaz, "No superposición": el botón ocupa 48 + `spacing.8` desde arriba y lo de abajo está alineado abajo). Los tests probablemente quedan en verde de entrada; entonces se prueban con una mutación revertida: `Alignment.bottomRight` en lugar de `Alignment.topRight` en `DevToolsButton` (el botón cae sobre la tarjeta, el formulario y el cajón, y los cinco casos tienen que fallar). Se anota en el Decision log. Si algún caso falla de verdad, se anota y se pregunta antes de mover el botón.

Rectángulos (`tester.getRect`):

- Botón: el del `IconButton` dentro de `DevToolsButton` (`find.descendant(of: find.byType(DevToolsButton), matching: find.byType(IconButton))`, el mismo que usa T7; si T7 lo dejó como helper del grupo, se reusa). Mide lo mismo que el `PopupMenuButton`; nunca el de `DevToolsButton` entero, que por el `Align` ocupa la pantalla.
- Tarjeta de parcela: `find.byType(PlotCard)` (nunca `find.byType(DsToast)` suelto). Incluye su `SafeArea` y su margen, así que es un poco más grande que lo que se ve: más exigente, no menos.
- Formulario: `find.byType(HabitFormSheet)`. Sin teclado, su `SingleChildScrollView` mide lo que mide el contenido.
- Cajón: `find.descendant(of: find.byType(HabitDrawer), matching: find.byType(DsDrawer))` (el formulario también usa `DsDrawer`; con hábito no está, pero así no depende de eso).

Montajes, todos con `tester.takeException()` null al final:

- Bienvenida: sin hábito, como se abre la app.
- Parcela elegida: sin hábito, `containerOf(tester).read(plotSelectionProvider.notifier).select(const Plot(4, 7))` y `pump()`; se ve "Parcela lista".
- Formulario: lo anterior, tocar "Construir acá" (`_buttonOf`) y `pump()`; se ve "Nuevo hábito".
- Cajón plegado y desplegado: con un hábito local del grupo (el mismo de T7 o uno con `Habit.restore`/`Habit.create` en `Plot(4, 7)`) en `initialHabitProvider` y `habitRepositoryProvider` con un `FakeHabitRepository`; plegado es como abre (`habitDrawerProvider` falso). Desplegado: `containerOf(tester).read(habitDrawerProvider.notifier).expand()`, `pump()` y `pump(HabitDrawer.motionDuration)`, y se comprueba que el rectángulo del cajón no cambia con otro `pump()` (como `expandDrawer` del grupo `habit drawer`, escrito de nuevo porque aquel es local). **Sin `pumpAndSettle`**: la escena de Flame pide cuadros siempre.

Para T14: en el Decision log se anota el alto del formulario sin teclado y el margen que queda entre el botón y su borde de arriba (`form.top - button.bottom`). Es cuánto teclado aguanta la pantalla de 800 antes de que el formulario, que crece con `viewInsets`, llegue arriba; T14 lo mira con el teclado real del A55.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.4 — en cada uno de los cinco montajes, el elemento comparado se encuentra una vez y su rectángulo tiene alto mayor que 0 (el test no compara contra algo ausente), y `button.overlaps(otro)` es falso para: la tarjeta de bienvenida, la tarjeta con la parcela elegida, el formulario abierto, el cajón plegado y el cajón desplegado (`habitDrawerProvider` verdadero y rectángulo quieto).
- Diseño — sin cambios en `lib/`; la mutación `Alignment.bottomRight` hace fallar los cinco casos y se revierte, anotada; alto del formulario y margen anotados; sin `pumpAndSettle` ni `find.byType(DsToast)` suelto (lectura del código); `flutter analyze` sin issues; los tests previos pasan.

**Estado:** [x] Hecho

**Decision log:**

- No hubo código de producción nuevo: los cinco tests quedaron en verde apenas se escribieron (el botón ocupa arriba a la derecha y lo demás está alineado abajo, como dice design.md).
- Subgrupo `1.4: does not overlap` dentro de `dev tools button`, que reusa `iconButton()` de T7 para el rectángulo del botón. Helpers locales: `rectOf` (el elemento se encuentra una vez y tiene alto mayor que 0), `expectNoOverlap` (`button.overlaps(otro)` falso), `choosePlot` (`plotSelectionProvider.notifier.select(const Plot(4, 7))`, `pump()` y "Parcela lista" a la vista) y `pumpWithHabit` (`FakeHabitRepository` y el `savedHabit` de T7, en `Plot(12, 3)`: para el cajón la parcela no importa). El cajón es `find.descendant(of: find.byType(HabitDrawer), matching: find.byType(DsDrawer))`; la tarjeta, `find.byType(PlotCard)`; el formulario, `find.byType(HabitFormSheet)`.
- Desplegado: `expand()`, `pump()`, `pump(HabitDrawer.motionDuration)`, y se comprueba que el rectángulo del cajón no cambia con otro `pump()`, además de `habitDrawerProvider` verdadero. Plegado: `habitDrawerProvider` falso. Sin `pumpAndSettle`.
- Medidas para T14 (pantalla de 400 × 800, sin teclado, leídas con un `print` temporal ya sacado): botón `Rect.fromLTRB(344, 8, 392, 56)`; formulario `Rect.fromLTRB(0, 272, 400, 800)`, o sea **alto del formulario 528** lógicos; **margen `form.top - button.bottom` = 272 - 56 = 216** lógicos. Es cuánto puede subir el formulario con el teclado antes de tocar la llave inglesa.
- Mutación (revertida, con el editor): `Alignment.bottomRight` en lugar de `Alignment.topRight` en `DevToolsButton`: fallan los cinco casos (bienvenida, parcela elegida, formulario, cajón plegado y desplegado), todos en `overlaps` (`Expected: false, Actual: <true>`).

**Outcome:**

- `test/ui/city_app_test.dart`: subgrupo `1.4: does not overlap` dentro del grupo `dev tools button`, con 5 tests nuevos (tarjeta de bienvenida, tarjeta con parcela elegida, formulario abierto, cajón plegado y cajón desplegado) y sus helpers locales.
- Sin cambios en `lib/`.
- Alto del formulario sin teclado: 528 lógicos; margen hasta el botón: 216 lógicos.
- `flutter analyze`: No issues found. `flutter test`: 967 tests, todos pasan.

## T14 — Verificación en el A55 y cierre de la feature

**Estado:** [x] Hecho

**Requisitos:** 1.1, 1.3, 1.4, 2.7, 2.10, 3.1, 3.2, 3.3 (revisión manual; y `context/spec.md` §6, "Las herramientas de prueba permiten ver los 8 estados en pocos minutos")
**Depende de:** T1–T13 (incluida T10b)

**Descripción:**

Tarea sin test automático (design.md, Estrategia de testing, "Verificación manual en el A55"). Los pasos los hace el usuario, que no es desarrollador: quien ejecuta la tarea los guía **de a uno**, en palabras simples (qué tocar y qué mirar), espera la respuesta antes del siguiente, anota cada respuesta en el Decision log y resume en el Outcome. Como T24 de `docs/specs/2026-12-22-habit-detail/tasks.md`.

Antes de empezar (lo hace quien guía, no el usuario):

- **Copia del hábito real.** "Reiniciar" **borra** el hábito guardado del usuario, así que antes de cualquier paso, con la app cerrada (`adb shell am force-stop com.ciudaddehabitos.ciudad_de_habitos`, para que no quede un guardado a medias), se copia el archivo guardado: `adb shell run-as com.ciudaddehabitos.ciudad_de_habitos cat shared_prefs/FlutterSharedPreferences.xml` a un archivo del scratchpad (fuera del repo). Se verifica que la copia no esté vacía y tenga la clave `flutter.habit`, y se anotan en el Decision log la ruta de la copia, el nombre del hábito, los días y si hoy está cumplido. Sin copia buena no se sigue. Si no hay clave `flutter.habit` (el usuario no tiene hábito), se le pregunta antes de seguir: el paso 2 necesita un hábito creado.
- **App al día.** Primero se copia el hábito (arriba), después se instala. La ruta que anda en esta máquina (un `flutter run` largo lo cortó la falta de memoria): `flutter build apk --debug`, `adb install -r build/app/outputs/flutter-apk/app-debug.apk` (`-r` reemplaza la app sin borrar sus datos) y `adb shell monkey -p com.ciudaddehabitos.ciudad_de_habitos -c android.intent.category.LAUNCHER 1` para abrirla. Se mira que la fecha del APK sea la de recién (en building-stages se instaló uno viejo sin querer). Confirmar que es la versión nueva: arriba a la derecha está la llave inglesa.
- **Margen para el teclado.** Se lee del Decision log de T13 el alto del formulario sin teclado y el margen `form.top - button.bottom` (en lógicos, pantalla de 400 × 800). Es cuánto puede subir el formulario con el teclado antes de tocar la llave inglesa; se anota acá para compararlo en el paso 4.
- **Ningún cambio en `lib/`, `test/` ni `android/`** durante la prueba, ni siquiera si algo falla: se anota y se pregunta.

Pasos (entre paréntesis, el criterio; al usuario se le dice solo qué hacer y qué mirar):

1. **El botón (1.1, 1.3).** Abrir la app. Arriba a la derecha hay un botón chico con una llave inglesa, sin taparse con la barra de estado del teléfono. El usuario lo toca con el pulgar sin esfuerzo: se abre un menú con "Avanzar un día" arriba y "Reiniciar" abajo. Tocar fuera del menú lo cierra.
2. **Reiniciar (3.1).** Tocar la llave inglesa y "Reiniciar". Sin preguntar nada, la app vuelve a la primera apertura: el mapa con árboles (también donde estaba el edificio), sin edificio, sin la etiqueta con el nombre, sin el cajón de abajo, con la tarjeta "Elegí una parcela para construir tu hábito" y la llave inglesa todavía arriba a la derecha.
3. **Cerrar y reabrir después de reiniciar (3.2).** Cerrar la app del todo (desde las apps recientes) y abrirla. Sigue sin hábito.
4. **Crear de nuevo, con el teclado abierto (3.3, 1.4).** Elegir una parcela y abrir el formulario. Con el teclado abierto (tocar el campo del nombre), el usuario mira que la llave inglesa se vea entera y nada del formulario la tape ni la toque, y cuenta cuánto espacio libre queda entre la llave y el borde de arriba del formulario (mucho, poco, nada). Quien guía saca una captura (`adb exec-out screencap -p` a un archivo del scratchpad) y la compara con el margen de T13. **Si el formulario tapa o toca la llave inglesa:** se anota en el Decision log (lo que dijo el usuario, la captura y el margen de T13), se frena y se le pregunta al usuario qué hacer, sin tocar `lib/` durante la prueba; 1.4 queda sin cumplir hasta que el usuario decida (un arreglo sería una tarea nueva, con su cambio en design.md si hace falta). Escribir un nombre corto (por ejemplo "prueba") y confirmar: aparece el edificio en el primer estado (parcela marcada) y el cajón abajo. Con el cajón desplegado, la llave inglesa tampoco queda tapada (1.4).
5. **Los 8 estados en pocos minutos (2.10, spec §6).** Quien guía toma la hora. El usuario repite siete veces: tildar la casilla de la etiqueta del edificio, mirar la animación de obra hasta que termine, y elegir "Avanzar un día" (la casilla vuelve a quedar sin tildar y no pasa ninguna animación). Anotar, después de cada tilde, el nombre del estado que muestra el cajón (de "Excavación" a "Inaugurado"). Al final el edificio está inaugurado y la casilla gris no responde. Se anota cuánto tardó; si fueron más de unos 5 minutos, se le pregunta al usuario si le parece "pocos minutos".
6. **Cerrar y reabrir después de avanzar (2.7).** Antes de cerrar, el usuario lee en voz alta el texto del cajón ("Día 7 de 7 · …"). Cerrar la app del todo y abrirla: el edificio sigue inaugurado y el texto es el mismo.
7. **Cierre (lo hace quien guía).** Con la app cerrada (`am force-stop`), restaurar la copia en `shared_prefs/FlutterSharedPreferences.xml` con `adb shell run-as` (script en el scratchpad, como en T30 de `docs/specs/2026-12-17-building-stages/tasks.md`), volver a sacar el archivo y compararlo con la copia byte a byte, y abrir la app (con el `monkey` de arriba): el usuario confirma que ve su hábito real con los días que tenía. Si no coincide, se frena todo y se intenta de nuevo antes de seguir. `git status` sin cambios en `lib/`, `test/` ni `android/`. `flutter analyze && flutter test`.

Al cerrar la tarea, si todo lo de arriba pasó, se actualiza `context/` (commits `docs(context): ...` propios, separados del de `tasks.md`; `progress.md` también se commitea):

- `context/spec.md`, sección 8 "Features": la fila "Herramientas de prueba (modo desarrollo)" cambia `TODO` por `[docs/specs/2026-12-28-dev-tools/](../docs/specs/2026-12-28-dev-tools/) (hecha <fecha>)`, con el mismo formato que las otras filas. En §6, la casilla `- [ ] Las herramientas de prueba permiten ver los 8 estados en pocos minutos.` pasa a `- [x]`.
- `context/progress.md`: la feature en "Hecho recientemente", "Estado actual" y "Próximo paso al retomar" al día, y en "Pendientes" lo que haya quedado de los pasos 4 o 5.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 / 1.3 — en el paso 1 el usuario confirma que el botón está arriba a la derecha, sin taparse con la barra de estado, y que lo toca sin esfuerzo.
- 1.4 — en el paso 4 el usuario confirma que, con el teclado abierto y con el cajón desplegado, la llave inglesa no queda tapada; la captura con el teclado y el margen de T13 quedan anotados. Si el formulario la tapa, queda anotado, se le preguntó al usuario y la tarea no se cierra hasta que él decida; `lib/` no cambió durante la prueba.
- 3.1 / 3.2 / 3.3 — en los pasos 2 a 4 la app vuelve a la primera apertura sin pedir confirmación, sigue sin hábito al reabrir, y se crea un hábito nuevo en el primer estado.
- 2.10 / spec §6 — en el paso 5 el edificio pasa por los estados 1 a 7 en orden y termina inaugurado; el tiempo queda anotado y el usuario lo acepta como "pocos minutos".
- 2.7 — en el paso 6 el edificio y el texto del cajón son los mismos al reabrir.
- Preparación — la copia del hábito real (no vacía, con `flutter.habit`) está en el scratchpad y anotada antes del paso 1; la app se instaló con `flutter build apk --debug` + `adb install -r` sin borrar los datos.
- Cierre — el hábito real queda restaurado (archivo igual a la copia byte a byte, confirmado por el usuario en la app); `git status` sin cambios en `lib/`, `test/` ni `android/`; `flutter analyze && flutter test` sin issues ni fallas; `context/spec.md` (§8 y la casilla de §6) y `context/progress.md` actualizados en commits `docs(context): ...`.

**Decision log:**

- 2026-12-29, preparación: con la app cerrada se copió el guardado del A55 a `scratchpad/prefs-backup-devtools.xml` (391 bytes, con `flutter.habit`): hábito "leer", parcela (8, 7), un día cumplido (2026-12-28; hoy, 29, sin cumplir). Instalación con `flutter build apk --debug` (APK de las 09:36) + `adb install -r` + `monkey`.
- Margen de T13 (400 × 800, sin teclado): botón `Rect.fromLTRB(344, 8, 392, 56)`, formulario de alto 528, margen `form.top - button.bottom` = 216.
- Paso 1 (1.1, 1.3): el usuario confirma la llave inglesa arriba a la derecha, sin taparse con la barra de estado, fácil de tocar; menú con "Avanzar un día" arriba y "Reiniciar" abajo; tocar fuera lo cierra.
- Paso 2 (3.1): "Reiniciar" sin confirmación vuelve a la primera apertura (árboles también donde estaba el edificio, sin edificio, etiqueta ni cajón, tarjeta "Elegí una parcela…", llave inglesa visible).
- Paso 3 (3.2): al cerrar y reabrir sigue sin hábito.
- Paso 4 (1.4, 3.3): con el teclado abierto el usuario ve la llave inglesa entera, con poco espacio libre hasta el formulario. La captura salió tarde (ya sin teclado; `scratchpad/devtools-keyboard.png`): muestra el hábito nuevo en "parcela marcada", con obreros, el badge y el cajón plegado, y la llave inglesa sin tapar. No quedó captura con el teclado abierto.
- Pasos 4 (repetición con captura), 5 (los 8 estados cronometrados) y 6 (reabrir después de avanzar): no se hicieron; el usuario dio la verificación por buena y pidió cerrar la feature. Lo cubren los tests automáticos de T12 (2.10, de 0 a 7), T11 (2.7, reabrir) y T13 (1.4 sin teclado). Por eso la casilla de `context/spec.md` §6 ("ver los 8 estados en pocos minutos") queda sin marcar.
- Paso 7: con la app cerrada se restauró la copia con `adb push` + `run-as cp`; el archivo sacado de nuevo es idéntico byte a byte (`cmp`) y la app se reabrió. Sin cambios en `lib/`, `test/` ni `android/` durante la prueba.

**Outcome:**

Verificación en el A55 de los pasos 1 a 4: botón, menú, "Reiniciar", reabrir sin hábito y crear de nuevo con la llave inglesa visible con el teclado abierto (poco margen, sin tapar). Pasos 5 y 6 y la captura con teclado no se hicieron, por decisión del usuario; quedan cubiertos por T11–T13. Hábito real restaurado (idéntico byte a byte). 967 tests, `flutter analyze` sin problemas.
