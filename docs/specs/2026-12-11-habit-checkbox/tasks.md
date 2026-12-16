# Tareas — Casilla de cumplido y cambio de día

**Estado:** Aprobado (2026-12-14)
**Fecha:** 2026-12-13
**Requisitos:** ./requirements.md
**Diseño:** ./design.md

## Resumen de tareas

Cada tarea es un ciclo TDD (test que falla → implementación → test que pasa). Verificación de cada tarea: `flutter analyze && flutter test`. Los tests viven en `test/`, espejando `lib/` (`test/game/habit/`, `test/ui/`). El dominio no cambia: `Habit.complete`, `Habit.uncomplete`, `Habit.isCompletedOn`, `Habit.isCompleted`, `HabitAlreadyCompletedException` y `CalendarDate.fromLocal` ya existen en `lib/domain/`. `BuildingBadge` y `BuildingBadgeLayer` ya existen en `lib/ui/` (casilla vacía e inerte, `checked: false`, `onToggle: null`); `clockProvider`, `todayProvider`, `HabitStore.toggleToday`, `toastProvider`, `ToastHost` y `DsToast` todavía no existen. `flutter_riverpod`, `ds_tokens` (`DsDuration.d200`, `DsOpacity.o40`, `successDefault`, `successOn`), `ds_ui` y `lucide_icons_flutter` ya están en `pubspec.yaml`; la única dependencia nueva es `fake_async` en `dev_dependencies` (hoy solo llega transitiva por `flutter_test`; importarla sin declararla rompe el lint `depend_on_referenced_packages`), que agrega T2. Los tests de providers usan `ProviderContainer.test()` y `FakeHabitRepository` (`test/game/habit/fake_habit_repository.dart`, que ya tiene `failNext` y `pending`); los de la app, `pumpCityApp` de `test/ui/city_app_test.dart`; los de widgets, `testTextTheme` (`test/ui/test_text_theme.dart`). La escena (`lib/game/`) no importa nada de `lib/ui/`: `todayProvider` y `toggleToday` viven en `lib/game/habit/`.

"Tildada" nunca se guarda: siempre se calcula de hábito + hoy (design.md, Resumen). Las tareas de comportamiento de `BuildingBadge` (T6–T9) usan los tokens de `ds_tokens` sin transcribir nada a mano.

**Pendientes previos** (no son ciclos TDD; los resuelve el usuario antes de las tareas que los nombran):

- **P1 — `context/design-system.md` y `context/decisions.md`.** design.md (Interfaz, "Componentes o tokens nuevos propuestos") pide agregar antes de las tareas: el aviso de error (`DsToast` Danger, abajo con margen `spacing.16`, sin cerrar ni acción, 4 s) y la Casilla de cumplido completa (tildada con check Lucide `check` de `size.20` sin borde, "pop" 1 → 1,15 → 1, deshabilitada con `opacity.40`). Hoy `design-system.md` solo define la casilla vacía y la tildada con "pop" sin detalle, y no tiene aviso. Bloquea T6–T8 y T13 (T9 no usa nada de P1). **Resuelto (2026-12-14):** fila "Casilla de cumplido" y "Aviso de error" en `context/design-system.md`, y fila 2026-12-14 en `context/decisions.md`.
- **P2 — `DsToast` en `ds_ui`.** No existe en `Prueba-DS-AI/packages/ui_dart` (hoy solo `DsButton`, `DsInput`, `DsTextArea`); lo construye el usuario (design.md, `DsToast`). Su firma exacta se toma de `ds_ui` cuando exista. Bloquea T13 y T15.

| ID | Tarea | Requisitos | Estado |
|----|-------|------------|--------|
| T1 | `timeUntilNextMidnight`: tiempo hasta la próxima medianoche local | 3.1, 3.5 (soporte) | [x] Hecho |
| T2 | `clockProvider` y `todayProvider`: fecha inicial y `Timer` a la medianoche | 1.4 (soporte), 3.1, 3.2, 3.4, 3.5 | [x] Hecho |
| T3 | `TodayNotifier.refresh()` | 3.3 | [x] Hecho |
| T4 | `HabitStore.toggleToday`: tildar y destildar hoy | 1.1, 1.2, 1.3, 2.1, 2.2, 3.6 | [x] Hecho |
| T5 | `toggleToday`: guardado que falla, vuelta atrás y toques encimados | 4.1, 4.4, 2.4 (soporte) | [x] Hecho |
| T6 | `BuildingBadge`: casilla tildada | 1.5 | [x] Hecho |
| T7 | `BuildingBadge`: "pop" al tildarse | 1.5 | [x] Hecho |
| T8 | `BuildingBadge`: casilla deshabilitada | 2.3, 2.4 (resguardo) | [x] Hecho |
| T9 | `BuildingBadge`: semántica y zona táctil | 5.1, 5.2, 5.3 | [x] Hecho |
| T10 | `BuildingBadgeLayer`: estado de la casilla desde hábito + hoy y toque a `toggleToday` | 1.1, 1.2, 1.4, 2.1, 2.2, 2.3, 2.4, 3.1, 3.6 | [x] Hecho |
| T11 | `ToastMessage` y `toastProvider`: `show` y 4 s visibles | 4.3 | [x] Hecho |
| T12 | `BuildingBadgeLayer`: aviso de error al fallar el guardado | 4.2, 4.4, 2.4 (resguardo) | [x] Hecho |
| T13 | `ToastHost`: `DsToast` Danger con el mensaje | 4.2 | [x] Hecho |
| T14 | `CityApp`: refresco de la fecha al volver a primer plano | 3.3 | [x] Hecho |
| T15 | `CityApp`: `ToastHost` en el `Stack` y flujo completo | 1.1, 1.4, 3.1, 4.2, 4.3 | [x] Hecho |
| T16 | Verificación manual en el A55 | 6.1, 6.2 (en el dispositivo: 1.1, 1.4, 1.5, 2.1, 2.2, 2.3, 2.4, 3.1, 3.2, 3.3, 3.6, 4.1, 4.2, 4.3, 5.1, 5.2) | [x] Hecho |
| T17 | `ToastHost`: textos del aviso sin subrayado de respaldo | 4.2 | [x] Hecho |

### Cobertura de requisitos

| Criterio | Tarea |
|----------|-------|
| 1.1 | T4 (el hábito suma hoy y se publica antes del guardado), T10 (la casilla se ve tildada en el frame del toque, con el guardado todavía pendiente), T15 (en la app), T16 (paso 2) |
| 1.2 | T4 (resta hoy sin tocar días anteriores), T10 (la casilla se ve vacía) |
| 1.3 | T4 (lo guardado es el mismo objeto que el estado, al tildar y al destildar) |
| 1.4 | T2 (soporte: arranca con la fecha del reloj), T10 (hábito cumplido hoy se monta tildado y habilitado; el "sin pop" al montar es T7), T15 (reabrir la app), T16 (paso 3: cierre y reapertura reales) |
| 1.5 | T6 (fondo y check), T7 ("pop"), T16 (paso 2: color, check y sensación del "pop") |
| 2.1 | T4 (6 → 7 días), T10 (casilla tildada), T16 (paso 8) |
| 2.2 | T4 (7 → 6 el mismo día), T10 (casilla vacía y habilitada), T16 (paso 8) |
| 2.3 | T8 (`opacity.40` solo sobre la caja, tildada), T10 (la capa la deshabilita), T16 (paso 8: atenuada) |
| 2.4 | T5 (soporte: `HabitAlreadyCompletedException` sin tocar el estado), T8 (resguardo: el toque no cambia el dibujo ni anima), T10 (deshabilitada: el toque no cambia nada; un toque que cruza la medianoche ignora `HabitAlreadyCompletedException`), T12 (resguardo: ese toque no publica aviso), T16 (paso 8) |
| 3.1 | T1 (soporte), T2 (cambia a la medianoche), T10 (la casilla se vacía y habilita con el `Timer` de `todayProvider`), T15 (en la app), T16 (paso 5: medianoche real con la app abierta) |
| 3.2 | T2, T16 (paso 5) |
| 3.3 | T3 (`refresh`), T14 (`onResume` llama a `refresh` y el badge muestra el día nuevo; sin volver a `resumed` no cambia), T16 (pasos 6 y 7: segundo plano y pantalla apagada reales) |
| 3.4 | T2 |
| 3.5 | T1 (soporte: constructor local de `DateTime`), T2 (`Timer` temprano no cambia el día y reprograma) |
| 3.6 | T4 (tras el cambio de `todayProvider` suma el día nuevo y conserva el anterior), T10 (la casilla habilitada en el día nuevo), T16 (paso 5) |
| 4.1 | T5, T16 (paso 9) |
| 4.2 | T12 (la capa agrega `on HabitStorageException` y pide el aviso con el texto de 7.9), T13 (`ToastHost` lo dibuja con `DsToast`), T15 (en la app), T16 (paso 9: ubicación sobre la barra de navegación) |
| 4.3 | T11, T15 (en la app), T16 (paso 9) |
| 4.4 | T5 (queda el segundo toque; el primer guardado falla tarde con `pending.completeError`), T12 (con dos toques en la capa: queda lo del segundo y el aviso aparece igual) |
| 5.1 | T9 (etiqueta, `checked` y `enabled` en el nodo de la zona táctil; un solo nodo con `tap`; el toque del lector llama a `onToggle`), T16 (paso 4: TalkBack) |
| 5.2 | T9 (tildada y deshabilitada: `enabled` falso, sin `tap`), T16 (paso 8: TalkBack) |
| 5.3 | T9 (56×56 tildada, vacía y deshabilitada) |
| 6.1 | T16 |
| 6.2 | T16 |

## T1 — `timeUntilNextMidnight`: tiempo hasta la próxima medianoche local

**Requisitos:** 3.1, 3.5 (soporte: el `Timer` de `todayProvider` se programa con esta duración)
**Depende de:** ninguno

**Descripción:**

Crear `lib/game/habit/today_provider.dart` con la función pura `Duration timeUntilNextMidnight(DateTime now)` = `DateTime(now.year, now.month, now.day + 1).difference(now)` (design.md, `clockProvider` y `todayProvider`). Usa el constructor local de `DateTime`, que ya contempla días de 23 o 25 horas; nunca una constante de 24 h. Tests en `test/game/habit/today_provider_test.dart` (archivo nuevo), grupo `timeUntilNextMidnight`.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.1 (soporte) — con fechas de mediados de diciembre (ej. 2026-12-15, lejos de las fechas habituales de cambio de horario): a las 23:00 local da `Duration(hours: 1)`; a las 00:00:00 da `Duration(hours: 24)` (valor literal, no recalculado con la misma fórmula); a las 23:59:59 da `Duration(seconds: 1)`. Falla si se usa la medianoche del día actual (resultado negativo o cero) o si se suma un día de más.
- 3.1 (soporte, fin de mes y de año) — a las 23:00 del 31 de diciembre da 1 h (el `day + 1` desborda bien al 1 de enero). Falla si se arma la fecha a mano con `month`/`day` sin el desborde del constructor.
- 3.5 (soporte, invariante) — para cada día de 2026 a las 12:00 local, `now.add(timeUntilNextMidnight(now)) == DateTime(now.year, now.month, now.day + 1)`. En una máquina con zona horaria con cambio de horario falla si se usa una constante de 24 h; en UTC la constante también pasaría, así que no reemplaza a la revisión. Además, revisión del código: calcula con el constructor local, no con `Duration(hours: 24)`. El comportamiento ante un `Timer` temprano lo prueba T2.
- Diseño (sin regresiones) — `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-14 — El rojo fue de compilación (`Method not found: 'timeUntilNextMidnight'`) y no un stub con valor falso — **Justificación:** la función no existía; la fórmula es una sola línea y el stub no aportaba información.
- 2026-12-14 — El invariante de 3.5 recorre 2026 con `DateTime(y, m, d + 1, 12)` en lugar de sumar `Duration(days: 1)` — **Justificación:** sumar 24 h fijas correría la hora en los cambios de horario y el test dejaría de mirar las 12:00 locales.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/habit/today_provider_test.dart`, grupo `timeUntilNextMidnight` (3 tests: 23:00 / 00:00 / 23:59:59 del 2026-12-15, fin de mes y año, invariante para cada día de 2026)
- **Verificación:** `flutter analyze` sin issues; `flutter test` 414 tests pasan.
- **Notas:** `lib/game/habit/today_provider.dart` solo tiene la función pura; `clockProvider` y `todayProvider` llegan en T2.

## T2 — `clockProvider` y `todayProvider`: fecha inicial y `Timer` a la medianoche

**Requisitos:** 1.4 (soporte: al abrir, la fecha sale del reloj), 3.1, 3.2, 3.4, 3.5
**Depende de:** T1

**Descripción:**

En `lib/game/habit/today_provider.dart`, agregar `clockProvider = Provider<DateTime Function()>((ref) => DateTime.now)`, `TodayNotifier extends Notifier<CalendarDate>` y `todayProvider = NotifierProvider<TodayNotifier, CalendarDate>(TodayNotifier.new)` (design.md, `clockProvider` y `todayProvider`). `build()` devuelve `CalendarDate.fromLocal(clock())`, programa un `Timer` con `timeUntilNextMidnight(ahora)` y lo cancela con `ref.onDispose`. Cuando el `Timer` salta, vuelve a leer el reloj: si la fecha cambió, la publica; en cualquier caso programa el próximo `Timer` desde la hora leída. Sin `refresh()` (es T3). Agrega `fake_async` a `dev_dependencies` de `pubspec.yaml` (hoy llega transitiva, 1.3.3). Tests en `test/game/habit/today_provider_test.dart`, grupo `todayProvider`, con `fakeAsync((async) { ... })`; el `ProviderContainer.test(overrides: ...)` y la primera lectura de `todayProvider` van **dentro** del callback (si no, el `Timer` es real y `elapse` no lo mueve). Reloj falso con un atraso ajustable: `var lag = Duration.zero;` y `clockProvider.overrideWithValue(() => inicio.add(async.elapsed - lag))`. Con `lag` en cero el reloj sigue exactamente al tiempo falso: `fake_async` (`_fireTimersWhile`) pone `elapsed` en el instante programado del `Timer` antes de dispararlo, así que con ese reloj el `Timer` nunca salta temprano; el caso 3.5 se arma subiendo `lag` **después** de la primera lectura (el `Timer` ya quedó programado con el reloj sin atraso). `inicio` es una fecha fija del pasado que no puede coincidir con la real, ej. `DateTime(2020, 12, 15, 23, 59, 58)` (diciembre, lejos de los cambios de horario habituales). Las notificaciones se cuentan con `container.listen(todayProvider, (_, next) => notified.add(next))`. Para contar `Timer` propios se miran solo los de duración mayor a cero (`async.pendingTimers.where((t) => t.duration > Duration.zero)`): el planificador de Riverpod 3 usa `Timer(Duration.zero, ...)` y el de la medianoche nunca dura cero.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.4 (soporte) — sin avanzar el tiempo, el provider vale `CalendarDate.fromLocal(inicio)` (2020-12-15). Falla si usa `DateTime.now` directo en lugar de `clockProvider`.
- 3.2 — al avanzar 1 s (23:59:59) la fecha sigue siendo 2020-12-15 y `notified` está vacía.
- 3.1 — al avanzar 2 s desde el inicio (medianoche) la fecha pasa a 2020-12-16 con una sola notificación. Falla si el `Timer` no se programa o se programa más largo que `timeUntilNextMidnight(inicio)` (ej. 24 h fijas).
- 3.4 — al seguir avanzando 24 h desde la primera medianoche, la fecha pasa a 2020-12-17 y `notified` tiene exactamente dos fechas. Falla si el `Timer` no se reprograma después de cambiar el día.
- 3.5 (`Timer` temprano) — leer el provider con `lag` en cero (queda un `Timer` de 2 s), poner `lag = Duration(seconds: 1)` y avanzar 2 s: cuando el `Timer` salta el reloj dice 23:59:59, la fecha sigue en 2020-12-15, `notified` está vacía y queda exactamente un `Timer` propio pendiente. Avanzar 1 s más (el reloj llega a la medianoche): la fecha pasa a 2020-12-16 con una sola notificación. Falla si al saltar publica el día siguiente sin volver a leer el reloj, o si no reprograma cuando la fecha no cambió. La parte de días de 23 o 25 horas de 3.5 la cubre T1 (constructor local); este test no simula un cambio de horario.
- Diseño (limpieza) — tras `container.dispose()`, no queda ningún `Timer` propio pendiente. Falla sin `ref.onDispose` que cancele el `Timer` (también después de un reprogramado: se prueba con el contenedor desechado tras la primera medianoche).
- Diseño (capas) — `today_provider.dart` no importa nada de `lib/ui/` ni de Flame (búsqueda, sin test); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-14 — El rojo fue de compilación (`Undefined name 'todayProvider'` / `'clockProvider'`) y no un stub — **Justificación:** los providers no existían; igual que en T1, un stub no aportaba información.
- 2026-12-14 — El `Timer` vigente se guarda en el campo `_timer` y `ref.onDispose` cancela `_timer` (no una variable local de `build()`) — **Justificación:** tras cada reprogramado el vigente es otro; así el `onDispose` ya cancela el correcto y T3 lo reutiliza.
- 2026-12-14 — La limpieza se prueba con un test por caso (sin reprogramar y tras la primera medianoche) y se confirmó a mano que ambos fallan si se quita el `ref.onDispose` — **Justificación:** el criterio pide que la limpieza falle sin `onDispose` también después de reprogramar.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/habit/today_provider_test.dart`, grupo `todayProvider` (6 tests: fecha inicial del reloj, 23:59:59 sin cambio, medianoche y siguiente medianoche, `Timer` temprano con `lag`, limpieza al desechar y limpieza tras reprogramar)
- **Verificación:** `flutter analyze` sin issues; `flutter test` 420 tests pasan.
- **Notas:** `fake_async: ^1.3.3` agregado a `dev_dependencies`. `today_provider.dart` solo importa `dart:async`, `flutter_riverpod` y `domain/calendar_date.dart` (nada de `lib/ui/` ni Flame). `refresh()` llega en T3.

## T3 — `TodayNotifier.refresh()`

**Requisitos:** 3.3
**Depende de:** T2

**Descripción:**

Agregar `void refresh()` a `TodayNotifier` (design.md, `clockProvider` y `todayProvider`): vuelve a leer el reloj; si la fecha es otra, la publica, cancela el `Timer` pendiente y programa uno nuevo con `timeUntilNextMidnight` desde la hora leída; si es la misma, no hace nada (ni notifica ni reprograma). El `Timer` vigente se guarda en un campo del notifier para poder cancelarlo; el `ref.onDispose` de T2 cancela siempre el vigente. Tests en `test/game/habit/today_provider_test.dart`, grupo `refresh`, con el mismo arreglo de T2 (`fakeAsync`, contenedor y primera lectura dentro del callback, reloj `inicio.add(async.elapsed - lag)`, `notified` con `container.listen`) pero con `inicio = DateTime(2020, 12, 15, 10)` (el `Timer` de la medianoche queda a 14 h). La app dormida en segundo plano, donde el `Timer` no corrió, se simula con `lag` **negativo** sin avanzar el tiempo de `fakeAsync`: el reloj se adelanta y el `Timer` sigue pendiente. Los `Timer` propios se cuentan como en T2: `async.pendingTimers.where((t) => t.duration > Duration.zero)` (el planificador de Riverpod 3 usa `Timer(Duration.zero, ...)`).

**Criterios de aceptación (trazados desde requirements.md):**

- 3.3 — tras la primera lectura, `lag = -Duration(hours: 15)` (el reloj dice 2020-12-16 01:00) sin avanzar el tiempo: antes de `refresh()` el provider sigue en 2020-12-15; después, vale 2020-12-16 y `notified` tiene exactamente una fecha. Falla si `refresh()` no vuelve a leer `clockProvider`.
- 3.3 (reprograma) — en ese mismo caso, después de `refresh()` queda exactamente un `Timer` propio pendiente, de duración `Duration(hours: 23)` (hasta la medianoche del 17 según el reloj leído). Avanzar 14 h (el instante del `Timer` viejo; el reloj dice 2020-12-16 15:00): la fecha sigue en 2020-12-16 y `notified` sigue con una sola fecha. Avanzar 9 h más (el reloj llega a 2020-12-17 00:00): la fecha pasa a 2020-12-17 y `notified` tiene exactamente dos fechas. Falla si el `Timer` viejo no se cancela (lo detecta el conteo de dos `Timer` propios justo después del `refresh()`; al saltar no notifica porque el reloj sigue en el 16) o si el nuevo no se programa desde la hora leída (duración distinta de 23 h).
- 3.3 (misma fecha) — tras la primera lectura, `lag = -Duration(hours: 3)` (el reloj dice 2020-12-15 13:00) y `refresh()`: el provider sigue en 2020-12-15, `notified` está vacía y el único `Timer` propio pendiente es el mismo objeto que antes del `refresh()` (`same`). Falla si reprograma aunque la fecha no cambió.
- Diseño (limpieza) — tras un `refresh()` que cambió la fecha, `container.dispose()` deja cero `Timer` propios pendientes. Falla si `ref.onDispose` cancela el `Timer` de `build()` en lugar del vigente.
- Diseño — `flutter analyze` sin issues; los tests previos (T1, T2) pasan sin cambios.

**Decision log:**

- 2026-12-14 — Rojo en dos pasos: primero de compilación (`The method 'refresh' isn't defined for the type 'TodayNotifier'`) y después, con un `refresh() {}` vacío, de comportamiento (`Expected: CalendarDate:<2020-12-16> Actual: <2020-12-15>`, `Expected: Duration:<23:00:00> Actual: <14:00:00>`, `Expected: [2020-12-16] Actual: []`); el de misma fecha pasó con el stub, como corresponde a un resguardo — **Justificación:** a diferencia de T1/T2, el stub vacío sí aportaba información: confirma que los tests miran el comportamiento y no solo la existencia del método.
- 2026-12-14 — El grupo `refresh` tiene su propio `start` (10:00) y su propio helper `startProvider` en lugar de parametrizar el de `todayProvider` — **Justificación:** el criterio pide que los tests de T2 pasen sin cambios.
- 2026-12-14 — Se confirmó a mano que, sin `_timer?.cancel()` en `refresh()`, fallan el test de reprogramado (dos `Timer` propios) y el de limpieza (queda uno tras `dispose`) — **Justificación:** el criterio pide que el conteo detecte el `Timer` viejo sin cancelar.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/habit/today_provider_test.dart`, grupo `refresh` (4 tests: publica la fecha nueva del reloj, cancela el `Timer` viejo y programa uno de 23 h que cambia al 17, misma fecha sin notificar ni reprogramar (`same`), limpieza al desechar tras un `refresh()`)
- **Verificación:** `flutter analyze` sin issues; `flutter test` 424 tests pasan.
- **Notas:** `refresh()` reutiliza `_scheduleFrom` y el campo `_timer` de T2; el `ref.onDispose` de `build()` no cambió. Quien lo llama al volver a primer plano llega en T14.

## T4 — `HabitStore.toggleToday`: tildar y destildar hoy

**Requisitos:** 1.1, 1.2, 1.3, 2.1, 2.2, 3.6
**Depende de:** T3 (el caso 3.6 usa `refresh()` para cambiar el día)

**Descripción:**

Agregar `Future<void> toggleToday()` a `HabitStore` en `lib/game/habit/habit_providers.dart` (design.md, `HabitStore.toggleToday()`): sin hábito no hace nada; `before = state`; `today = ref.read(todayProvider)` leído en cada llamada (nunca guardado en `build()` ni tomado de `clockProvider` directo); `after = before.isCompletedOn(today) ? before.uncomplete(today) : before.complete(today)`; `state = after`; `await ref.read(habitRepositoryProvider).save(after)`. A diferencia de `create`, publica **antes** de guardar. El manejo de errores de guardado es T5 (en esta tarea no se captura nada). `habit_providers.dart` importa `today_provider.dart`; ambos en `lib/game/habit/`.

Tests en `test/game/habit/habit_providers_test.dart`, grupo `toggleToday`. `todayProvider` es un `NotifierProvider` y en Riverpod 3.5 no tiene `overrideWithValue`: se controla con un reloj mutable, `var now = DateTime(2020, 12, 15, 10);` y `clockProvider.overrideWithValue(() => now)` (hoy = 2020-12-15). Cada test arma su propio `ProviderContainer.test(overrides: [habitRepositoryProvider.overrideWithValue(fake), initialHabitProvider.overrideWithValue(habit), clockProvider.overrideWithValue(() => now)])` con un helper local; el `setUp` y los tests previos no cambian. Los hábitos de partida se arman con `Habit.restore(..., completedDates: {...})` y `CalendarDate` / `addDays`. El `Timer` real que programa `todayProvider` (14 h) lo cancela el `dispose` automático de `ProviderContainer.test`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — hábito sin días y `fake.pending = Completer<void>()`: inmediatamente después de llamar a `toggleToday()` (sin `await`), `container.read(habitStoreProvider)!.isCompletedOn(2020-12-15)` es verdadero y `fake.saved` sigue `null`. Después se completa `pending` y se espera el `Future`. Falla si se publica después del guardado.
- 1.3 — al terminar ese guardado, `fake.saved` es el mismo objeto que el estado (`same`) y `fake.saveCount == 1`.
- 1.2 / 1.3 — hábito con 2020-12-14 y 2020-12-15 cumplidos: tras `await toggleToday()`, el estado tiene solo 2020-12-14 y `fake.saved` es el mismo objeto que el estado.
- 2.1 — hábito con los 6 días anteriores (2020-12-09 a 2020-12-14) sin hoy: tras `await toggleToday()`, `completedCount == 7`, incluye hoy e `isCompleted`.
- 2.2 — sobre ese mismo contenedor, un segundo `await toggleToday()` el mismo día: `completedCount == 6`, sin hoy, `isCompleted` falso, los 6 días anteriores intactos, y no lanza `HabitAlreadyCompletedException`.
- 3.6 — hábito con 2020-12-14 cumplido; se lee `todayProvider` una vez (2020-12-15) para que quede construido antes de mover el reloj. Con `now` movido a 2020-12-16 01:00 **sin** `refresh()`, `await toggleToday()` suma 2020-12-15 (la fecha de `todayProvider`, no la del reloj). Después `container.read(todayProvider.notifier).refresh()` y otro `await toggleToday()`: el estado tiene 2020-12-14, 2020-12-15 y 2020-12-16. Falla si `toggleToday` lee `clockProvider` directo (primer paso) o usa una fecha capturada antes de la llamada (segundo paso).
- Sin hábito — `initialHabitProvider` en `null`: `await toggleToday()` termina sin error, `fake.saveCount == 0` y el estado sigue `null`.
- Diseño — `flutter analyze` sin issues; los tests previos de `habit_providers_test.dart` (`initial state`, `create`) pasan sin cambios.

**Decision log:**

- 2026-12-14 — Rojo en dos pasos, como en T3: primero de compilación (`The method 'toggleToday' isn't defined for the type 'HabitStore'`) y después, con un `toggleToday() async {}` vacío, de comportamiento (1.1: `Expected: true Actual: <false>`; 1.2: `Expected: Set:[2020-12-14] Actual: Set:[2020-12-14, 2020-12-15]`; 2.1: `Expected: <7> Actual: <6>`; 3.6: `Expected: Set:[2020-12-14, 2020-12-15] Actual: Set:[2020-12-14]`); el de sin hábito pasó con el stub, como corresponde a un resguardo — **Justificación:** confirma que los tests miran el comportamiento y no solo la existencia del método.
- 2026-12-14 — El reloj mutable `now` se declara en el grupo `toggleToday` y se reinicia en un `setUp` propio del grupo; el `setUp` de arriba no cambia — **Justificación:** el caso 3.6 mueve `now` y los demás tests deben arrancar siempre en 2020-12-15 10:00.
- 2026-12-14 — 1.1 y 1.3 (tildar) van en un mismo test, y 2.1 y 2.2 en otro sobre el mismo contenedor — **Justificación:** el criterio de 1.3 es "al terminar ese guardado" y el de 2.2 es "sobre ese mismo contenedor".

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/habit/habit_providers_test.dart`, grupo `toggleToday` (5 tests: tilda y publica antes del guardado, destilda sin tocar días anteriores, del día 6 al 7 y de vuelta al 6 el mismo día, usa `todayProvider` leído en cada llamada, sin hábito no hace nada)
- **Verificación:** `flutter analyze` sin issues; `flutter test` 429 tests pasan.
- **Notas:** `habit_providers.dart` importa `today_provider.dart` (ambos en `lib/game/habit/`). No se captura ningún error: el manejo de `HabitStorageException` llega en T5.

## T5 — `toggleToday`: guardado que falla, vuelta atrás y toques encimados

**Requisitos:** 4.1, 4.4, 2.4 (soporte: hábito completado otro día)
**Depende de:** T4

**Descripción:**

En `toggleToday`, envolver solo el `await save(after)` en `try` / `on HabitStorageException`: si `identical(state, after)`, restaurar `state = before`; en cualquier caso relanzar con `rethrow` (design.md, `HabitStore.toggleToday()` y Manejo de errores). `HabitAlreadyCompletedException` sale de `complete` antes de `state = after` y fuera del `try`, así que se propaga sin capturar. Tests en `test/game/habit/habit_providers_test.dart`, grupo `toggleToday`, con el mismo helper de contenedor y reloj de T4 (hoy = 2020-12-15).

`FakeHabitRepository` no cambia. Las dos formas de fallar que ya tiene alcanzan: `failNext` falla en el acto, antes de mirar `pending`, y sirve para 4.1; para un guardado demorado que falla después (4.4) se completa el `Completer` con error, `pending.completeError(const HabitStorageException('…'))`: `save` está esperando `wait.future` y el error sale de ahí. Ya se usa así en `test/ui/habit_form_sheet_test.dart` ("a save failing after the form is gone throws nothing"). Dos detalles del arreglo de 4.4: (a) `save` copia `pending` a `wait` al entrar, así que antes del segundo toque se pone un `Completer` **nuevo** en `fake.pending`; si los dos toques compartieran el mismo, el error haría fallar también el segundo guardado; (b) el `expectLater(primero, throwsA(isA<HabitStorageException>()))` se arma **antes** de `completeError`, para que el `Future` con error tenga quien lo escuche y no termine como error sin manejar.

Orden TDD: el test de 4.1 da el rojo (sin `catch` el estado se queda en `after`); lo mínimo que lo pasa es restaurar siempre. Con eso el test de 4.4 da rojo (la restauración pisa el segundo toque) y lo pasa la comparación con `identical`. El de 2.4 es un resguardo: ya pasa después de T4.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.1 (tildar) — hábito con 2020-12-14 cumplido y `fake.failNext = true`; se guarda `before = container.read(habitStoreProvider)`: `await expectLater(toggleToday(), throwsA(isA<HabitStorageException>()))`, después el estado es `same(before)` y no incluye 2020-12-15, `fake.saved` sigue `null` y `fake.saveCount == 1`. Falla si no se captura el error o si no se restaura.
- 4.1 (destildar) — hábito con 2020-12-14 y 2020-12-15 cumplidos y `fake.failNext = true`: lanza `HabitStorageException`, el estado es `same(before)` y sigue incluyendo 2020-12-15.
- 4.4 — hábito con 2020-12-14 cumplido; `before = container.read(habitStoreProvider)`. `final first = fake.pending = Completer<void>()`; `final firstTap = toggleToday()` sin `await` (el estado incluye hoy y `fake.saveCount == 1`). `fake.pending = Completer<void>()` (el segundo); `final secondTap = toggleToday()` sin `await`; `final afterSecond = container.read(habitStoreProvider)` (sin hoy, distinto de `before`). `final firstFails = expectLater(firstTap, throwsA(isA<HabitStorageException>()))`; `first.completeError(const HabitStorageException('late'))`; `await firstFails`. Entonces el estado es `same(afterSecond)`, **no** `same(before)`, y no incluye 2020-12-15. Al completar el segundo `Completer` y `await secondTap`: `fake.saved` es `same(afterSecond)` y `fake.saveCount == 2`. Falla si se restaura sin comparar con `identical` (el estado vuelve a ser el objeto `before`; por eso se compara con `same` y no solo por los días, que en `before` y `afterSecond` son iguales) o si el primer `toggleToday` se traga el error.
- 2.4 (soporte, resguardo) — hábito con los 7 días anteriores (2020-12-08 a 2020-12-14) y sin hoy: `toggleToday()` lanza `HabitAlreadyCompletedException`, el estado es `same(before)` y `fake.saveCount == 0`. Ya pasa tras T4; falla si T5 mete `complete` dentro del `try` y captura de más (por ejemplo `catch (_)` sin relanzar).
- Diseño — el `try` cubre solo el guardado y captura solo `HabitStorageException` (revisión del código); `FakeHabitRepository` sin cambios; `flutter analyze` sin issues; los tests previos (incluidos los de T4) pasan.

**Decision log:**

- 2026-12-14 — Rojo en dos pasos, siguiendo el orden de la descripción: con los cuatro tests escritos, fallaron solo los dos de 4.1 (`Expected: same instance as <Instance of 'Habit'>`: sin `catch` el estado quedaba en `after`); 4.4 y 2.4 pasaban. Con la restauración incondicional (`state = before; rethrow;`) pasaron los de 4.1 y falló 4.4 en `expect(habit, same(afterSecond))` (`Expected: same instance as <Instance of 'Habit'>`: el error tardío del primer toque pisaba el segundo). Lo pasó `if (identical(state, after)) state = before;` — **Justificación:** cada paso mínimo deja ver qué test exige qué parte del código; 2.4 quedó como resguardo, como pide el criterio.
- 2026-12-14 — `habit_providers.dart` importa `domain/habit_exceptions.dart` para `on HabitStorageException` — **Justificación:** la excepción no llegaba por `habit.dart` ni `habit_repository.dart`.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/habit/habit_providers_test.dart`, grupo `toggleToday` (4 tests nuevos: falla al tildar y restaura, falla al destildar y restaura, un error tardío no deshace un toque más nuevo (`same(afterSecond)`), hábito completado otro día lanza `HabitAlreadyCompletedException` sin tocar el estado ni guardar)
- **Verificación:** `flutter analyze` sin issues; `flutter test` 433 tests pasan.
- **Notas:** el `try` envuelve solo el `await save(after)` y captura solo `HabitStorageException`; `complete`/`uncomplete` quedan fuera. `FakeHabitRepository` sin cambios. El aviso al usuario llega en T12.

## T6 — `BuildingBadge`: casilla tildada

**Requisitos:** 1.5
**Depende de:** P1

**Descripción:**

En `lib/ui/building_badge.dart`, con `checked: true` la caja de 32×32 (`checkboxKey`) lleva fondo `context.ds.successDefault`, sin borde, el mismo `radius.8`, y como hijo el ícono Lucide `LucideIcons.check` (`package:lucide_icons_flutter/lucide_icons.dart`, como en `habit_form_sheet.dart`) de `DsSize.s20` en `context.ds.successOn`, centrado (design.md, `BuildingBadge`, Tildada). Con `checked: false` queda como hoy (borde `border-width.2` `AppColors.checkboxBorder` sobre `bgDefault`, sin ícono). Solo cambian la decoración y el hijo de la caja: el layout no se toca. Actualizar el comentario "Empty checkbox; the checked one … comes with the checkbox feature". Sin "pop" todavía (T7) y sin aspecto deshabilitado (T8). Tests en `test/ui/building_badge_test.dart`, grupo `style`, con `pumpBadge` y el helper `decorationOf` que ya existen; los colores se comparan contra `DsColors.light` (el tema que registra `buildAppTheme`), igual que los tests previos.

Orden TDD: el test de 1.5 da el rojo (hoy la caja tildada sigue con `bgDefault` y sin ícono).

**Criterios de aceptación (trazados desde requirements.md):**

- 1.5 — con `checked: true`: la `BoxDecoration` de la caja tiene `color == DsColors.light.successDefault`, `border == null` y `borderRadius == BorderRadius.circular(8)`; dentro de la caja (`find.descendant(of: _box, ...)`) hay exactamente un `Icon`, con `icon == LucideIcons.check`, `size == DsSize.s20` y `color == DsColors.light.successOn`, y `tester.getCenter` del ícono es igual al de la caja. Falla si el fondo, el borde, el ícono o su color no salen de esos tokens.
- 1.5 (vacía sin cambios) — con `checked: false` no hay ningún `Icon` en el badge y la caja mantiene fondo `bgDefault` y borde `border-width.2` `AppColors.checkboxBorder`. Los tests previos de la casilla vacía pasan sin cambios.
- Diseño (layout) — con `checked: true`, la caja sigue midiendo 32×32, la zona táctil 56×56, y la caja y el nombre ocupan los mismos `Rect` que con `checked: false` (el ícono no empuja nada); el badge sigue con un solo `Text` (el nombre). `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-14 — Rojo: con los tres tests escritos, falló solo el de 1.5 tildada (`Expected: Color(... red: 0.1647, green: 0.4980, blue: 0.2784)` = `successDefault`, `Actual: Color(... 1.0, 1.0, 1.0)` = `bgDefault`); el de la vacía sin cambios y el de layout pasaban (resguardos) — **Justificación:** confirma que la caja tildada todavía se dibujaba como vacía.
- 2026-12-14 — La caja (`Container` de 32×32) elige color, borde e hijo según `checked`; el `Icon` va como hijo directo, sin `Center`: el `Container` le da restricciones fijas de 32×32 y el `Icon` centra su glifo de 20 adentro — **Justificación:** es lo mínimo que pasa el test de centro; el layout no cambia. `Semantics` y `excludeFromSemantics` de T9 quedan intactos.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/building_badge_test.dart`, grupo `style` (3 tests nuevos: tildada con `successDefault`, sin borde, `radius.8` y un check Lucide de `size.20` en `successOn` centrado; vacía sin ícono, con `bgDefault` y borde de 2; tildar no mueve la caja ni el nombre, caja 32×32, zona 56×56 y un solo `Text`)
- **Verificación:** `flutter analyze` sin issues; `flutter test` 458 tests pasan.
- **Notas:** `building_badge.dart` importa `lucide_icons_flutter`, igual que `habit_form_sheet.dart`. Sin "pop" (T7) ni atenuado (T8).

## T7 — `BuildingBadge`: "pop" al tildarse

**Requisitos:** 1.5
**Depende de:** T6, P1 (el "pop" 1 → 1,15 → 1 se agrega a la Casilla de cumplido en `design-system.md`)

**Descripción:**

`BuildingBadge` pasa a `StatefulWidget` con `SingleTickerProviderStateMixin` y un `AnimationController` de `DsDuration.d200`, liberado en `dispose`. La firma no cambia (`name`, `checked`, `onToggle`) y el constructor sigue siendo `const` (los tests previos lo usan así). Cuando `checked` pasa de `false` a `true` entre dos builds (`didUpdateWidget`), el controlador arranca desde 0 (`forward(from: 0)`) y la caja escala 1 → 1,15 → 1, con el pico en la mitad (100 ms): por ejemplo un `ScaleTransition` centrado con un `TweenSequence` de dos tramos de igual peso (1 → 1,15 y 1,15 → 1). Ni design.md ni `ds_tokens` definen una curva (`ds_tokens` solo tiene `DsDuration`); la curva de cada tramo la elige el implementador y la registra en el Decision log, siempre que cada tramo termine en su valor final. No hay "pop" al montarse ya tildada (reabrir la app) ni al destildar (design.md, `BuildingBadge`, "Pop"). La escala envuelve solo la caja (`checkboxKey` queda en la caja, **dentro** de la transformación) y no la zona táctil ni el nombre, que no se mueven porque la escala no cambia el layout.

Tests en `test/ui/building_badge_test.dart`, grupo `pop`. El cambio de `checked` se arma con dos llamadas a `pumpBadge` (el mismo árbol, así el `State` se conserva y corre `didUpdateWidget`), seguidas de `tester.pump(Duration)` parciales. La escala se mide sin depender del widget que la aplique: `tester.getTopLeft` / `getBottomRight` pasan por `localToGlobal` e incluyen la transformación (a diferencia de `getSize`, que da el tamaño de layout), así que la escala de la caja es `(tester.getBottomRight(_box).dx - tester.getTopLeft(_box).dx) / 32`. Un helper local `scaleOfBox(tester)` lo calcula.

Orden TDD: el test del "pop" da el rojo (hoy el badge no tiene animación y la escala medida es 1 a los 100 ms). Los de "sin pop" y el de repetición son resguardos que fallan con implementaciones de más (animar en `build` según `checked`, o `forward()` sin `from: 0`).

**Criterios de aceptación (trazados desde requirements.md):**

- 1.5 (pop) — `pumpBadge` con `checked: false` y `onToggle` no nulo, después con `checked: true`: en ese frame la escala es 1; tras `pump(50 ms)` está estrictamente entre 1 y 1,15; tras otros 50 ms (100 ms en total) es 1,15 (`moreOrLessEquals(1.15, epsilon: 0.01)`); tras otros 100 ms (200 ms en total) es 1 y `tester.hasRunningAnimations` es falso. Falla sin animación, con otra duración que `DsDuration.d200` o con otro pico.
- 1.5 (centro fijo) — durante el "pop" (a los 100 ms), `tester.getCenter(_box)` es igual al de antes del cambio: la caja escala desde su centro.
- 1.5 (sin pop al montar) — montado directamente con `checked: true`: la escala es 1 en el primer frame y tras `pump(100 ms)`, y `tester.hasRunningAnimations` es falso. Falla si la animación arranca en `initState` o en `build` según `checked`.
- 1.5 (sin pop al destildar) — montado con `checked: true`, después `checked: false`: la escala es 1 tras `pump(100 ms)` y no hay animaciones corriendo.
- 1.5 (otra vez) — `false` → `true`, `pump(200 ms)`, `true` → `false`, `false` → `true`: a los 100 ms del segundo tildado la escala es 1,15 otra vez. Falla si el controlador no arranca desde 0 (`forward()` sobre un controlador ya terminado no anima).
- Diseño (layout) — a los 100 ms del "pop", `tester.getRect(_tapZone)` y `tester.getRect(_nameText)` son iguales a los de antes del cambio, y `tester.getSize(_box)` sigue en 32×32 (el tamaño de layout no cambia).
- Diseño (limpieza) — desmontar el badge a mitad del "pop" (`pumpWidget(const SizedBox())` a los 50 ms) no deja excepciones (`tester.takeException()` es `null`). Falla si el `AnimationController` no se libera en `dispose`.
- Diseño — `flutter analyze` sin issues; los tests previos de `BuildingBadge` (incluidos los de T6) pasan sin cambios.

**Decision log:**

- 2026-12-14 — Rojo: los tests del grupo `pop` entraron a `main` en `177d537` (PR #12) sin la implementación — **Justificación:** el paso rojo quedó hecho; la implementación se completa el 2026-12-16.
- 2026-12-16 — Curvas: `Curves.easeOut` en la subida (1 → 1,15) y `Curves.easeInOut` en la vuelta (1,15 → 1) — **Justificación:** el DS no tiene tokens de easing; así la subida llega al pico en reposo y la vuelta sale de ahí y se asienta en 1 sin saltos de velocidad. Cada tramo termina en su valor final.
- 2026-12-16 — Ajuste de dos tests: `pumpBadge` usa un tema armado una sola vez (`_theme`), y "checking pops the box" hace `pump(1 ms)` antes de `hasRunningAnimations` — **Justificación:** `AppTextStyles` no tiene `==`, así que un tema nuevo en cada `pumpBadge` dispara la transición de `AnimatedTheme` (200 ms) y "no pop when unchecking" fallaba incluso sin animación. Además, un `AnimationController` se da por terminado recién cuando el tiempo supera su duración (`>`), o sea en el cuadro siguiente a los 200 ms. La intención de los criterios no cambia. Aprobado por el usuario.
- 2026-12-16 — Mutaciones: `forward()` sin `from: 0` → falla 1 test del grupo (el de "otra vez"); "pop" al montar ya tildada (`initState`) → fallan 2 — **Justificación:** los resguardos detectan las dos implementaciones de más.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/building_badge_test.dart`, grupo `pop` (escala 1 → 1,15 → 1 en 200 ms, centro fijo, sin "pop" al montar ni al destildar, "pop" otra vez, layout sin cambios, desmontar a mitad sin excepciones).
- **Verificación:** `flutter analyze` sin issues; `flutter test` 465 tests pasan.
- **Notas:** `BuildingBadge` pasa a `StatefulWidget` con firma y constructor `const` sin cambios; el `ScaleTransition` envuelve solo la caja. Pendiente fuera de esta tarea: darle `==` a `AppTextStyles` evitaría la transición de tema al reconstruir con un tema equivalente.

## T8 — `BuildingBadge`: casilla deshabilitada

**Requisitos:** 2.3, 2.4 (resguardo)
**Depende de:** T6 (la caja tildada), T7 (la caja ya tiene su escala; el `Opacity` va por fuera), P1 (la deshabilitada con `opacity.40` se agrega a la Casilla de cumplido en `design-system.md`)

**Descripción:**

En `lib/ui/building_badge.dart`, con `onToggle == null` la caja de la casilla va envuelta en un `Opacity` de `DsOpacity.o40` (el estado deshabilitado del DS; `ds_tokens` ya lo tiene, `0.4`); con `onToggle` no nulo no hay `Opacity` o vale 1 (design.md, `BuildingBadge`, Deshabilitada). La opacidad depende solo de `onToggle`, no de `checked`: `onToggle == null` sigue siendo la única señal de deshabilitada y no se agrega un `bool enabled`. Es un `Opacity` fijo, sin transición (el diseño no pide una). Envuelve solo la caja, junto con su escala de T7 (por ejemplo `Opacity` por fuera del `ScaleTransition`); `checkboxKey` sigue en la caja; la zona táctil y el nombre no quedan bajo la opacidad. `Opacity` no cambia el layout. Que el toque no haga nada ya lo cumple el `GestureDetector` con `onTap: null` (test previo "2.4: with onToggle null…"); esta tarea suma el aspecto.

Efecto pasajero conocido: hasta T10, `BuildingBadgeLayer` sigue pasando `onToggle: null`, así que en la app la casilla se ve atenuada; T10 lo corrige. Los tests previos que montan el badge con `onToggle: null` (decoración, medidas, posición) no miran la opacidad y siguen pasando.

Tests en `test/ui/building_badge_test.dart`, grupo `disabled`, con `pumpBadge`. Un helper local `opacitiesAbove(tester, finder)` devuelve los valores de los `Opacity` que son ancestros de `finder` y descendientes de `_badge` (`find.descendant(of: _badge, matching: find.ancestor(of: finder, matching: find.byType(Opacity)))`), para no contar los que pudiera agregar `MaterialApp`.

Orden TDD: el test de 2.3 da el rojo (hoy no hay ningún `Opacity` en el badge). El de habilitada y el del nombre son resguardos contra atenuar de más (todo el badge, o según `checked`); el de 2.4 ya pasa tras T6.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.3 — con `checked: true` y `onToggle: null`: `opacitiesAbove(tester, _box)` es exactamente `[DsOpacity.o40]`, y la caja sigue tildada (fondo `DsColors.light.successDefault` y un `Icon` `LucideIcons.check` dentro). Falla sin `Opacity` o con otro valor.
- 2.3 (solo la caja) — en ese mismo badge, `opacitiesAbove(tester, _nameText)` y `opacitiesAbove(tester, _tapZone)` no tienen ningún valor distinto de 1. Falla si se atenúa el badge entero o la zona táctil.
- 2.3 (una sola señal) — con `checked: false` y `onToggle: null`, `opacitiesAbove(tester, _box)` también es `[DsOpacity.o40]`; con `onToggle` no nulo, tildada y vacía, no tiene ningún valor distinto de 1. Falla si la opacidad depende de `checked`.
- 2.4 (resguardo) — con `checked: true` y `onToggle: null`, `tester.tap(_tapZone, warnIfMissed: false)` y `pump()`: `tester.takeException()` es `null`, la caja sigue con `successDefault` y el check, `opacitiesAbove(tester, _box)` sigue en `[DsOpacity.o40]`, `tester.getRect(_box)` no cambia y `tester.hasRunningAnimations` es falso (no hay "pop").
- Diseño (layout) — con `checked: true`, `tester.getRect(_box)`, `tester.getRect(_tapZone)` y `tester.getRect(_nameText)` son iguales con `onToggle: null` y con `onToggle` no nulo.
- Diseño — `flutter analyze` sin issues; los tests previos de `BuildingBadge` (incluidos los de T6 y T7) pasan sin cambios.

**Decision log:**

- 2026-12-16 — Rojo: con los 5 tests del grupo `disabled`, fallaron los 3 que piden `[DsOpacity.o40]` (`Expected: [0.4]`, `Actual: []`); el del nombre y la zona táctil y el de layout pasaban (resguardos) — **Justificación:** confirma que el badge todavía no tenía ningún `Opacity`.
- 2026-12-16 — `Opacity` por fuera del `ScaleTransition`, con `widget.onToggle == null ? DsOpacity.o40 : 1` (con `onToggle` no nulo queda un `Opacity` de 1, que el criterio permite) — **Justificación:** un solo árbol en los dos estados, así el `State` y el `ScaleTransition` no se reconstruyen al cambiar `onToggle`.
- 2026-12-16 — Mutación: opacidad según `onToggle == null && checked` → falla 1 test (el de "una sola señal") — **Justificación:** el resguardo detecta que la opacidad dependa de `checked`.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/building_badge_test.dart`, grupo `disabled` (5 tests: tildada y deshabilitada con `opacity.40`; solo la caja atenuada; la opacidad depende solo de `onToggle`; tocar una deshabilitada no cambia nada ni hace "pop"; el layout no cambia).
- **Verificación:** `flutter analyze` sin issues; `flutter test` 470 tests pasan.
- **Notas:** el aspecto deshabilitado es de la casilla hecha a mano; se reemplaza junto con ella por la casilla de `ds_ui` cuando exista (`decisions.md`, 2026-12-14).

## T9 — `BuildingBadge`: semántica y zona táctil

**Requisitos:** 5.1, 5.2, 5.3
**Depende de:** ninguno (no usa tokens nuevos ni nada de P1; va después de T8 solo por orden de edición del mismo `build`. Si P1 sigue abierto, puede ejecutarse antes que T6–T8: en ese caso T6–T8 deben conservar el `Semantics`, y sus "tests previos pasan" lo cubren)

**Descripción:**

En `lib/ui/building_badge.dart`, envolver el `GestureDetector` de la zona táctil en `Semantics(container: true, checked: checked, enabled: onToggle != null, label: 'Cumplir «$name» hoy', onTap: onToggle, child: ...)` (design.md, `BuildingBadge`, Semántica; `Content System`, Accesibilidad) y pasar `excludeFromSemantics: true` al `GestureDetector`. El motivo del `excludeFromSemantics`: el `GestureDetector` con `onTap` no nulo también aporta una acción `tap` a la semántica, y dos configuraciones con la misma acción son incompatibles (`SemanticsConfiguration.isCompatibleWith`, `_actionsAsBits & other._actionsAsBits != 0`), así que sin excluirlo el lector de pantalla vería dos nodos con `tap` (uno con la etiqueta y otro vacío debajo, que además es el que encuentra `getSemantics` desde `tapZoneKey`). Con `onToggle: null` no aparece el duplicado (ninguno de los dos aporta `tap`), por eso el resguardo se prueba habilitada. El toque con el dedo sigue yendo por el `GestureDetector` y el del lector de pantalla por `Semantics.onTap`; los dos llaman a `onToggle` una vez. `container: true` hace que la zona táctil sea siempre su propio nodo, sin mezclarse con el del nombre. `MergeSemantics` no sirve acá: fundiría las dos acciones en un nodo sin dejar claro cuál gana. La zona táctil sigue midiendo 56×56 y `tapZoneKey` queda donde está (dentro del `Semantics`). Actualizar el comentario "Only the tap zone reacts to taps…" si hace falta.

Tests en `test/ui/building_badge_test.dart`, grupo `semantics`, con `pumpBadge`, `_name` (`Leer 20 minutos`, la etiqueta es `Cumplir «Leer 20 minutos» hoy`) y `tester.ensureSemantics()` liberado al final. Se usa `containsSemantics` (solo mira lo que se le pasa) y no `matchesSemantics` (exige en falso todo lo no nombrado, frágil ante flags que agregue el framework). El nodo de la casilla se toma con `tester.getSemantics(_tapZone)`; los duplicados se cuentan con `find.semantics.byAction(SemanticsAction.tap)` y `find.semantics.byLabel(...)` (`pumpBadge` monta solo el badge, sin otros nodos con `tap`), y el toque del lector de pantalla se simula con `tester.semantics.tap(...)`.

Orden TDD: el test de 5.1 da el rojo (hoy la zona táctil no tiene etiqueta ni estado). El de un solo nodo con `tap` da rojo si se agrega `Semantics(onTap: ...)` sin `excludeFromSemantics`. Los de 5.3 son resguardos: ya pasan.

**Criterios de aceptación (trazados desde requirements.md):**

- 5.1 — vacía y habilitada (`onToggle` no nulo): `tester.getSemantics(_tapZone)` cumple `containsSemantics(label: 'Cumplir «Leer 20 minutos» hoy', hasCheckedState: true, isChecked: false, hasEnabledState: true, isEnabled: true, hasTapAction: true)`. Tildada y habilitada: lo mismo con `isChecked: true`. Falla sin `Semantics`, con otra etiqueta (comillas «», verbo "Cumplir") o con `checked` fijo.
- 5.1 (un solo nodo) — vacía y habilitada: `find.semantics.byAction(SemanticsAction.tap)` encuentra exactamente un nodo y `find.semantics.byLabel('Cumplir «Leer 20 minutos» hoy')` exactamente uno, y son el mismo (`same` con `tester.getSemantics(_tapZone)`). Falla si el `GestureDetector` no lleva `excludeFromSemantics: true` (aparece un segundo nodo con `tap`, sin etiqueta).
- 5.1 (acción del lector) — con `onToggle: () => calls++`: `tester.semantics.tap(find.semantics.byLabel('Cumplir «Leer 20 minutos» hoy'))` deja `calls == 1`; después `tester.tap(_tapZone)` deja `calls == 2` (el dedo sigue funcionando con `excludeFromSemantics`).
- 5.2 — tildada y `onToggle: null`: `tester.getSemantics(_tapZone)` cumple `containsSemantics(label: 'Cumplir «Leer 20 minutos» hoy', hasCheckedState: true, isChecked: true, hasEnabledState: true, isEnabled: false, hasTapAction: false)` y `find.semantics.byAction(SemanticsAction.tap)` no encuentra nada. Falla si `enabled` no sale de `onToggle` o si queda una acción `tap`.
- 5.3 — `tester.getSize(_tapZone)` es `Size(56, 56)` tildada y habilitada, y tildada y deshabilitada (el test previo "2.3: … 32x32 and its tap zone 56x56" ya cubre la vacía y habilitada con `iOSTapTargetGuideline`, y sigue pasando).
- Diseño — los tests previos de `BuildingBadge` pasan sin cambios (incluido "2.4 (support): the tap zone calls onToggle, the name does not"); el nombre sigue siendo un nodo aparte (`find.semantics.byLabel(_name)` encuentra uno); `flutter analyze` sin issues.

**Decision log:**

- 2026-12-14 — Se ejecutó antes que T6–T8 (P1 abierto), como permite "Depende de". `checked` ya existía en `BuildingBadge` (se agregó con el badge, sin dibujo de tildada), así que no hubo que sumar nada a la firma; solo se pasa al `Semantics`. T6–T8 deben conservar el `Semantics` — **Justificación:** T9 no usa nada de P1.
- 2026-12-14 — Rojo en dos pasos: con los tests escritos y sin `Semantics`, fallaron los cuatro de 5.1/5.2 (`Which: label was` sobre un nodo sin etiqueta, `Found 0 SemanticsNodes with label "Cumplir «Leer 20 minutos» hoy"`, `Bad state: No element` en el toque del lector); 5.3 pasó (resguardo). Con `Semantics` pero sin `excludeFromSemantics`, falló el de un solo nodo (`Found 2 SemanticsNodes with action "SemanticsAction.tap"`, es "too many") y el de 5.1 (`getSemantics(_tapZone)` daba el nodo vacío del `GestureDetector`, `label was` vacío); `excludeFromSemantics: true` los pasó — **Justificación:** confirma que cada parte del código la exige un test, como pide el orden TDD.
- 2026-12-14 — Se usa `isSemantics` en lugar de `containsSemantics` — **Justificación:** en este Flutter `containsSemantics` está deprecado ("Migrate to isSemantics", `deprecated_member_use`) y `flutter analyze` debe quedar sin issues; `isSemantics` tampoco exige en falso lo no nombrado, así que mantiene la intención del criterio.
- 2026-12-14 — El test importa `SemanticsAction` de `package:flutter/semantics.dart` — **Justificación:** `material_ui` no lo reexporta.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/building_badge_test.dart`, grupo `semantics` (5 tests: etiqueta, `checked` y `enabled` vacía y tildada; un solo nodo con `tap` y con la etiqueta, y el nombre aparte; toque del lector y del dedo llaman a `onToggle`; tildada y deshabilitada sin `tap`; zona táctil 56×56 tildada habilitada y deshabilitada)
- **Verificación:** `flutter analyze` sin issues; `flutter test` 438 tests pasan.
- **Notas:** el `Semantics(container: true, ...)` envuelve el `GestureDetector` de la zona táctil, que lleva `excludeFromSemantics: true`; `tapZoneKey` sigue en el `SizedBox` de 56×56 dentro.

## T10 — `BuildingBadgeLayer`: estado de la casilla desde hábito + hoy y toque a `toggleToday`

**Requisitos:** 1.1, 1.2, 1.4, 2.1, 2.2, 2.3, 2.4, 3.1, 3.6
**Depende de:** T2 (`todayProvider` y su `Timer`), T5 (`toggleToday` completo). No depende de T6–T9 ni de P1: los tests miran las propiedades de `BuildingBadge` (`checked`, `onToggle`), no su dibujo.

**Descripción:**

En `lib/ui/building_badge_layer.dart`, observar `todayProvider` además de `habitStoreProvider`, **después** del `if (habit == null)` (sin hábito no hace falta la fecha), y pasar al badge `checked = habit.isCompletedOn(today) || habit.isCompleted`, `enabled = !habit.isCompleted || habit.isCompletedOn(today)` y `onToggle = enabled ? _toggle : null` (design.md, `BuildingBadgeLayer`). `_toggle` (`Future<void>`) llama a `ref.read(habitStoreProvider.notifier).toggleToday()` y captura **solo** `HabitAlreadyCompletedException`, sin hacer nada. `HabitStorageException` no se captura en esta tarea: la rama `on HabitStorageException` con el aviso es T12, cuyo test de 4.2 da el rojo. Efecto pasajero conocido: hasta T12, un guardado que falla deja la casilla vuelta atrás (T5) y un error asíncrono sin manejar en el log. Actualizar el comentario de la clase ("The checkbox stays inert in this feature…"). La posición y el `LayoutBuilder` no cambian.

Tests en `test/ui/building_badge_layer_test.dart`, grupo `checkbox`. Un helper local arma el contenedor: `var now = DateTime(2020, 12, 15, 10);` (hoy = 2020-12-15) y `ProviderContainer.test(overrides: [habitRepositoryProvider.overrideWithValue(repo), initialHabitProvider.overrideWithValue(habit), clockProvider.overrideWithValue(() => now)])`, con `repo = FakeHabitRepository()`; se monta con `pumpLayer`. Los hábitos se arman con `Habit.restore(..., completedDates: {...})`, nombre `Leer 20 minutos`. El badge se lee con `tester.widget<BuildingBadge>(find.byType(BuildingBadge))` y se toca con `tester.tap(find.byKey(BuildingBadge.tapZoneKey))`. El `Timer` de `todayProvider` (14 h) se crea dentro de la zona falsa de `testWidgets`: `tester.pump(Duration(hours: 14))` lo hace saltar, y el `dispose` de `ProviderContainer.test` (un `addTearDown` registrado después del `postTest` de `testWidgets`, así que corre antes) lo cancela antes del chequeo "A Timer is still pending". El cambio de día se arma moviendo `now` a `DateTime(2020, 12, 16)` y haciendo `tester.pump(const Duration(hours: 14))`, sin `refresh()`.

Los tests previos "2.2: a saved habit shows one badge with its name, unchecked" y "2.4: the checkbox is inert and the saved habit does not change" describen la casilla inerte: se borran (el de 1.1 los reemplaza y vuelve a comprobar el nombre y el badge único). Los demás ("2.1: no habit…", "2.2: creating the habit…" y el grupo `position below the plot`) quedan sin cambios.

Orden TDD: el test de 1.1 da el rojo (hoy `onToggle` es `null`). El de la carrera con la medianoche (2.4) da rojo si `_toggle` no captura `HabitAlreadyCompletedException`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — hábito sin días: hay un solo badge, con `name == 'Leer 20 minutos'`, `checked: false` y `onToggle` no nulo. Con `repo.pending = Completer<void>()`, tocar la zona táctil y un solo `pump()`: el badge tiene `checked: true` y el store incluye 2020-12-15 mientras `repo.saved` sigue `null` (el guardado todavía no terminó). Después se completa `pending` y `pump()`: `repo.saved` es `same` que el estado. Falla si la capa no conecta el toque o si espera al guardado para mostrar la casilla tildada.
- 1.2 — hábito con 2020-12-14 y 2020-12-15: el badge arranca `checked: true` y habilitado; tocar y `pump()`: `checked: false`, `onToggle` no nulo, y el estado tiene solo 2020-12-14.
- 1.4 — hábito con 2020-12-15 cumplido como estado inicial (`initialHabitProvider`, lo que carga `main` al reabrir): en el primer frame el badge tiene `checked: true` y `onToggle` no nulo, sin ningún toque. (Que no haya "pop" al montarse ya tildada es de `BuildingBadge`, T7.)
- 2.1 / 2.2 — hábito con 2020-12-09 a 2020-12-14: tocar y `pump()` deja `checked: true`, `onToggle` no nulo y `completedCount == 7`; tocar otra vez y `pump()` deja `checked: false`, `onToggle` no nulo y `completedCount == 6`. Falla si `enabled` sale de `isCompleted` sin mirar `isCompletedOn(today)` (quedaría deshabilitada al llegar a 7 hoy).
- 2.3 — hábito con 2020-12-08 a 2020-12-14 (completado otro día): `checked: true` y `onToggle == null`. Falla si `checked` sale solo de `isCompletedOn(today)`.
- 2.4 — en ese mismo caso, `tester.tap(tapZone, warnIfMissed: false)` y `pump()`: el estado es `same` que antes, `repo.saveCount == 0`, el badge sigue `checked: true` con `onToggle == null`, y `tester.takeException()` es `null`.
- 2.4 (toque que cruza la medianoche) — hábito con 2020-12-09 a 2020-12-15 (7 días, hoy incluido): habilitado; se guarda `final onToggle = badge.onToggle!`. Se pasa el día (`now = DateTime(2020, 12, 16)`, `pump(14 h)`): el badge queda `checked: true` y `onToggle == null` (completado otro día). Se llama `onToggle()` (el callback viejo, como un toque que llegó justo antes de reconstruir) y `pump()`: no hay error sin manejar (`tester.takeException()` es `null` y el test no falla por un error asíncrono), el estado es `same` que antes y `repo.saveCount == 0`. Falla si `_toggle` no captura `HabitAlreadyCompletedException`.
- 3.1 / 3.6 — hábito con 2020-12-15 cumplido (1 día): `checked: true`. Se pasa el día (`now = DateTime(2020, 12, 16)`, `pump(14 h)`): sin tocar nada, el badge tiene `checked: false` y `onToggle` no nulo. Tocar y `pump()`: `checked: true` y el estado tiene 2020-12-15 y 2020-12-16. Falla si la capa no observa `todayProvider` (la casilla seguiría tildada) o si calcula hoy con el reloj directo.
- Diseño — los tests que quedan de `building_badge_layer_test.dart` (incluido el grupo `position below the plot`, que no sobrescribe el reloj ni el repositorio) pasan sin cambios; `building_badge_layer.dart` no lee `clockProvider` (revisión del código; la fecha sale solo de `todayProvider`); `flutter analyze` sin issues.

**Decision log:**

- 2026-12-14 — Rojo en dos pasos: con los tests escritos y la capa inerte, fallaron los 8 del grupo `checkbox` (1.1 `Expected: not null, Actual: <null>` en `onToggle`; 1.2, 1.4, 2.1/2.2, 2.3, 2.4 y 3.1/3.6 `Expected: true, Actual: <false>` en `checked`; el de la medianoche, `Null check operator used on a null value` en `onToggle!`). Con la capa conectada pero `_toggle` sin `try`, solo falló el de la medianoche (`The following HabitAlreadyCompletedException was thrown running a test`); el `on HabitAlreadyCompletedException` lo pasó — **Justificación:** confirma que la captura la exige un test, como pide el orden TDD.
- 2026-12-14 — Los hábitos del grupo `checkbox` van en `Plot(6, 7)` — **Justificación:** con la superficie de test por defecto (800×600) la zona táctil queda en pantalla y `tester.tap` no necesita `warnIfMissed: false` salvo en el toque a la casilla deshabilitada (2.4), que no tiene `onTap`.
- 2026-12-14 — `_toggle` es un método de la clase que recibe el `WidgetRef` y el badge recibe `() => _toggle(ref)` — **Justificación:** `BuildingBadgeLayer` es `ConsumerWidget` (sin `State`), así que `ref` solo llega por parámetro; `onToggle` es `VoidCallback?` y el `Future` se descarta (sus errores de guardado quedan para T12).
- 2026-12-14 — Se borró el helper `savedHabit()` del test — **Justificación:** solo lo usaban los dos tests de la casilla inerte que esta tarea borra.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/building_badge_layer_test.dart`, grupo `checkbox` (8 tests: 1.1 toque tildado antes del guardado; 1.2 destildar; 1.4 monta tildada y habilitada; 2.1/2.2 el séptimo día de hoy se deshace; 2.3 completado otro día, tildada y deshabilitada; 2.4 toque sin efecto; 2.4 toque que cruza la medianoche; 3.1/3.6 a la medianoche se vacía y tilda el día nuevo). Se borraron "2.2: a saved habit shows one badge…" y "2.4: the checkbox is inert…".
- **Verificación:** `flutter analyze` sin issues; `flutter test` 444 tests pasan.
- **Notas:** la fecha sale solo de `todayProvider` (la capa no lee `clockProvider`). Hasta T12, un guardado que falla vuelve la casilla atrás (T5) y deja un error asíncrono sin manejar en el log.

## T11 — `ToastMessage` y `toastProvider`: `show` y 4 s visibles

**Requisitos:** 4.3
**Depende de:** T2 (solo porque agrega `fake_async` a `dev_dependencies`; no usa nada de `todayProvider`)

**Descripción:**

Crear `lib/ui/toast_provider.dart` (archivo nuevo) con `ToastMessage`, `ToastNotifier` y `toastProvider` tal como los define design.md (`toastProvider`, `ToastHost` y `DsToast`): `ToastMessage` con constructor `const` y `title` / `description` (sin `==` propio: los tests comparan con `same`); `ToastNotifier extends Notifier<ToastMessage?>` con `static const visibleFor = Duration(seconds: 4)`; `build()` registra `ref.onDispose(() => _timer?.cancel())` y devuelve `null`; `void show(ToastMessage message)` cancela el `Timer` vigente (campo `_timer`), publica el mensaje y programa un `Timer(visibleFor, ...)` que vuelve el estado a `null`; `toastProvider = NotifierProvider<ToastNotifier, ToastMessage?>(ToastNotifier.new)`. Solo importa `dart:async` y `flutter_riverpod`. Sin `ToastHost` (T13).

Ubicación: design.md pone `toastProvider` y `ToastHost` en `lib/ui/` pero no dice en qué archivo. Van separados: el provider en `lib/ui/toast_provider.dart` y el widget en `lib/ui/toast_host.dart` (T13). Motivos: (a) igual que `today_provider.dart` y `habit_providers.dart`, el estado vive en su propio archivo y no junto a un widget; (b) `BuildingBadgeLayer` (T12) importa solo el provider, sin arrastrar `ds_ui` ni `DsToast`, así T11 y T12 no quedan atadas a P2; (c) cada archivo tiene su espejo de tests sin mezclar `fakeAsync` puro con tests de widgets.

Tests en `test/ui/toast_provider_test.dart` (archivo nuevo), grupo `toastProvider`, con `fakeAsync((async) { ... })` y el mismo arreglo que T2: `ProviderContainer.test()` y la primera lectura **dentro** del callback (si no, el `Timer` es real y `elapse` no lo mueve). Los `Timer` propios se cuentan como en T2: `async.pendingTimers.where((t) => t.duration > Duration.zero)` (el planificador de Riverpod 3 usa `Timer(Duration.zero, ...)`). Los mensajes son `ToastMessage` cualesquiera (`m`, `m1`, `m2` distintos); el texto del aviso de error es T12.

Orden TDD: el test de 4.3 da el rojo (no existe el archivo). El de reemplazo da rojo si `show` no cancela el `Timer` anterior; el de limpieza, si no hay `ref.onDispose`.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.3 — antes de mostrar nada, `container.read(toastProvider)` es `null`. Después de `show(m)`, el estado es `same(m)`; tras `async.elapse(const Duration(milliseconds: 3999))` sigue siendo `same(m)`; tras 1 ms más (4 s en total) es `null` y no queda ningún `Timer` propio pendiente. Falla con otra duración que `visibleFor` o sin `Timer`.
- 4.3 (reemplazo) — `show(m1)`, `elapse(3 s)`, `show(m2)`: el estado es `same(m2)` y queda exactamente un `Timer` propio pendiente; `elapse(3 s)` (6 s en total, 1 s después de que habría vencido el primero): sigue siendo `same(m2)`; `elapse(1 s)` (4 s después del segundo): es `null`. Falla si el `Timer` del primero no se cancela (vuelve el estado a `null` a los 4 s) o si el segundo no reinicia el plazo.
- Diseño (limpieza) — `show(m)`, después `container.dispose()`: no queda ningún `Timer` propio pendiente. Falla sin `ref.onDispose` que cancele el `Timer` vigente.
- Diseño — `ToastNotifier.visibleFor == const Duration(seconds: 4)`; `toast_provider.dart` no importa `ds_ui` ni nada de `lib/game/` (búsqueda, sin test); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-14 — Rojo en dos pasos: sin el archivo, el test no compiló (`Error when reading 'lib/ui/toast_provider.dart'`, `Method not found: 'ToastMessage'`, `Undefined name 'toastProvider'`). Con `show` sin `_timer?.cancel()` y `build()` sin `ref.onDispose`, pasaron `visibleFor` y 4.3 pero fallaron el de reemplazo (`Expected: an object with length of <1>`, `Which: has length of <2>` en los `Timer` propios) y el de limpieza (`Expected: empty`, quedaba un `FakeTimer`); con las dos líneas pasaron los 4 — **Justificación:** confirma que la cancelación y el `onDispose` los exige un test, como pide el orden TDD.
- 2026-12-14 — `visibleFor == 4 s` va como test propio (sin `fakeAsync`) — **Justificación:** el criterio de Diseño lo pide explícito; el de 4.3 lo cubre de forma indirecta con 3999 ms + 1 ms.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/toast_provider_test.dart` (archivo nuevo), grupo `toastProvider` (4 tests: `visibleFor` es 4 s; 4.3 se muestra y se esconde a los 4 s; 4.3 un aviso nuevo reemplaza al actual y reinicia el plazo; no queda ningún `Timer` propio tras `dispose`).
- **Verificación:** `flutter analyze` sin issues; `flutter test` 448 tests pasan.
- **Notas:** `lib/ui/toast_provider.dart` solo importa `dart:async` y `flutter_riverpod` (ni `ds_ui` ni `lib/game/`). Todavía nadie llama a `show`: lo hace T12, y lo dibuja `ToastHost` en T13.

## T12 — `BuildingBadgeLayer`: aviso de error al fallar el guardado

**Requisitos:** 4.2, 4.4, 2.4 (resguardo: sin aviso)
**Depende de:** T10 (`_toggle` y el helper de contenedor con reloj falso), T11 (`toastProvider`). No depende de T13 ni de P2: el test lee `toastProvider`, no dibuja el aviso.

**Descripción:**

En `lib/ui/building_badge_layer.dart`, **agregar** a `_toggle` la rama `on HabitStorageException` (T10 dejó solo `on HabitAlreadyCompletedException`), que llama a `ref.read(toastProvider.notifier).show(const ToastMessage(title: 'No pudimos guardar los cambios.', description: 'Probá de nuevo en un rato.'))` y no relanza (design.md, `BuildingBadgeLayer`, Textos de interfaz y Manejo de errores; `Content System`, 7.9 "Error al guardar", partido en título y descripción). La vuelta atrás no la hace la capa: ya la hace `toggleToday` (T5) antes de relanzar. `HabitAlreadyCompletedException` sigue capturada sin aviso; no se agrega ningún `catch` general. `building_badge_layer.dart` importa `toast_provider.dart` (`lib/ui/`, T11) y no `ds_ui` ni `toast_host.dart`. Las dos excepciones se importan de `lib/domain/habit_exceptions.dart`. Con esto desaparece el efecto pasajero de T10 (error asíncrono sin manejar al fallar el guardado).

Tests en `test/ui/building_badge_layer_test.dart`, grupo `save error`, con el mismo helper de contenedor de T10 (reloj falso, hoy = 2020-12-15, `repo = FakeHabitRepository()`, `pumpLayer`) y nombre `Leer 20 minutos`. El aviso se lee con `container.read(toastProvider)` (el dibujo es T13). Un error que escapa de `_toggle` no aparece en `tester.takeException()` (el `GestureDetector` descarta el `Future`): sale como error asíncrono sin manejar de la zona del test y hace fallar el test por sí solo. El `Timer` de 4 s que programa `show` lo cancela el `dispose` de `ProviderContainer.test` antes del chequeo "A Timer is still pending", igual que el de `todayProvider` en T10.

Arreglo de 4.4 (el mismo de T5, con toques en lugar de llamadas): hábito con 2020-12-14 cumplido; `final before = container.read(habitStoreProvider)`; `final first = repo.pending = Completer<void>()`; tocar y `pump()` (tildada); `repo.pending = Completer<void>()` (un `Completer` **nuevo** antes del segundo toque: `save` copia `pending` al entrar, y si los dos compartieran el mismo, el error haría fallar también el segundo guardado); tocar y `pump()` (vacía); `final afterSecond = container.read(habitStoreProvider)`; `first.completeError(const HabitStorageException('late'))` y `pump()`.

Orden TDD: el test de 4.2 da el rojo (sin la rama, `toastProvider` sigue `null` y el `HabitStorageException` relanzado por `toggleToday` escapa de `_toggle`). Lo mínimo que lo pasa es la rama `on HabitStorageException` con `show`. El de 4.4 es un resguardo (ya pasa con la rama y T5); el de 2.4 da rojo si la rama se escribe como `catch (_)` o `on Exception` (avisaría también ante `HabitAlreadyCompletedException`).

**Criterios de aceptación (trazados desde requirements.md):**

- 4.2 — hábito con 2020-12-14 cumplido, `repo.failNext = true`; antes del toque `container.read(toastProvider)` es `null`. Tocar la zona táctil y `pump()`: el badge tiene `checked: false` y `onToggle` no nulo, el estado es `same` que antes del toque, y `container.read(toastProvider)` es un `ToastMessage` con `title == 'No pudimos guardar los cambios.'` y `description == 'Probá de nuevo en un rato.'`; el test no falla por un error asíncrono sin manejar. Falla sin la rama `on HabitStorageException` o con otro texto.
- 4.4 — con el arreglo de arriba: tras el error del primero, el estado es `same(afterSecond)` y **no** `same(before)`, el badge tiene `checked: false` y `onToggle` no nulo (lo del segundo toque), y `container.read(toastProvider)` tiene el título y la descripción del error. Al completar el segundo `Completer` y `pump()`: `repo.saved` es `same(afterSecond)` y `repo.saveCount == 2`.
- 2.4 (sin aviso, toque que cruza la medianoche) — hábito con 2020-12-09 a 2020-12-15 (7 días, hoy incluido); se guarda `final onToggle = badge.onToggle!`; se pasa el día (`now = DateTime(2020, 12, 16)`, `pump(14 h)`); se llama `onToggle()` y `pump()`: `container.read(toastProvider)` sigue `null`, el estado no cambia y `repo.saveCount == 0`. Falla si `_toggle` avisa ante cualquier excepción.
- Diseño — `building_badge_layer.dart` importa `toast_provider.dart` y no `ds_ui` ni `toast_host.dart` (búsqueda, sin test); `tester.takeException()` es `null` en los tres tests; los tests de T10 (grupo `checkbox`) y el resto de `building_badge_layer_test.dart` pasan sin cambios; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-14 — Rojo con los tests escritos y `_toggle` sin la rama: fallaron 4.2 y 4.4, cada uno con `The following HabitStorageException was thrown running a test` (el error relanzado por `toggleToday` escapó de `_toggle`) y `Expected: not null, Actual: <null>` en `container.read(toastProvider)`; el de 2.4 (sin aviso) ya pasaba. Con la rama `on HabitStorageException` que llama a `show` pasaron los 3 — **Justificación:** confirma que la rama la exige un test, como pide el orden TDD; 4.4 también da rojo sin la rama porque el primer guardado falla igual.
- 2026-12-14 — Los helpers del grupo `checkbox` (`now`, `repo`, `container`, `badge`, `habitWith`, `december`, `pumpWith`, `passToNextDay`, `tapZone`) subieron al nivel de `main()`, sin cambios — **Justificación:** el grupo `save error` usa "el mismo helper de contenedor de T10"; subirlos evita duplicarlos y los tests de `checkbox` siguen idénticos.
- 2026-12-14 — El `ToastMessage` va como `const` en la llamada a `show`, sin constante con nombre — **Justificación:** es lo que dice la descripción de la tarea y hoy hay un solo uso.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/building_badge_layer_test.dart`, grupo `save error` (3 tests: 4.2 un guardado que falla vuelve la casilla atrás y publica el aviso de 7.9; 4.4 un error tardío del primer toque deja lo del segundo y publica el aviso, y el segundo guardado termina; 2.4 un toque que cruza la medianoche no publica aviso).
- **Verificación:** `flutter analyze` sin issues; `flutter test` 451 tests pasan.
- **Notas:** `building_badge_layer.dart` importa `toast_provider.dart` y no `ds_ui` ni `toast_host.dart`; sin `catch` general. Desaparece el error asíncrono sin manejar que dejaba T10 al fallar el guardado. El aviso todavía no se dibuja: lo hace `ToastHost` en T13.

## T13 — `ToastHost`: `DsToast` Danger con el mensaje

**Requisitos:** 4.2
**Depende de:** T11 (`toastProvider`, `ToastMessage`, `ToastNotifier.visibleFor`), P1 (el aviso de error en `design-system.md`), P2 (`DsToast` en `ds_ui`)

**Descripción:**

Crear `lib/ui/toast_host.dart` (archivo nuevo; importa `toast_provider.dart` de T11, `ds_ui` y `ds_tokens`) con `ToastHost extends ConsumerWidget` (design.md, `toastProvider`, `ToastHost` y `DsToast`; ubicación de archivos decidida en T11). Observa `toastProvider`: en `null` devuelve `SizedBox.shrink()`; con un mensaje, devuelve `SafeArea` → `Padding` con `DsSpacing.s16` a la izquierda, derecha y abajo → `Align(alignment: Alignment.bottomCenter)` → un `DsToast` tipo Danger con `message.title` y `message.description`, sin acción ni botón de cerrar. La alineación y el margen los pone `ToastHost`, no `CityApp` (T15 solo lo suma como último hijo del `Stack`). `ToastHost` es el único archivo de la app que conoce la firma de `DsToast`; el estilo (colores, borde, sombra, ícono `circle-x`, tipografía) lo pone `DsToast` y la app no transcribe nada. Ningún widget de la cadena (`SafeArea`, `Padding`, `Align`) atrapa toques: fuera del aviso, los toques siguen llegando a la escena y al badge que quedan debajo en el `Stack`.

**SUPUESTO sobre la API de `DsToast` (P2, todavía no existe en `ds_ui`).** Esta tarea asume la firma siguiente, derivada del `Toast` del DS (`Toast.stories.tsx`: tipos `neutral`, `success`, `warning`, `danger`; título, descripción, acción y cierre opcionales) y del estilo de `DsButton` (enum `DsButtonVariant`):

```dart
enum DsToastType { neutral, success, warning, danger }

class DsToast extends StatelessWidget {
  const DsToast({super.key, this.type = DsToastType.neutral, required this.title,
      this.description, this.action, this.onClose});
  final DsToastType type;
  final String title;
  final String? description;
  final Widget? action;      // null = sin acción
  final VoidCallback? onClose; // null = sin botón de cerrar
}
```

Al ejecutar, se toma la firma real de `ds_ui`. Si difiere solo en nombres (por ejemplo `variant` en lugar de `type`), se adaptan la llamada en `ToastHost` y las lecturas del test sin cambiar la intención de los criterios, y se registra en el Decision log. Si `DsToast` no permite el tipo Danger con título y descripción, u obliga a mostrar acción o botón de cerrar, es un hueco del spec: se frena y se pregunta al usuario.

Tests en `test/ui/toast_host_test.dart` (archivo nuevo), grupo `ToastHost`. Un helper local `pumpHost(tester, container)` monta `UncontrolledProviderScope(container: container, child: MaterialApp(theme: buildAppTheme(textTheme: testTextTheme), home: Stack(children: [<fondo>, const ToastHost()])))`, como `pumpLayer` en `building_badge_layer_test.dart`; `<fondo>` es un `Positioned.fill` con un `GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => taps++)` para el criterio de toques. Contenedor `ProviderContainer.test()` creado dentro del test (así el `Timer` de 4 s de `show` corre en la zona falsa de `testWidgets` y lo cancela el `dispose` automático). El mensaje se publica con `container.read(toastProvider.notifier).show(const ToastMessage(title: 'No pudimos guardar los cambios.', description: 'Probá de nuevo en un rato.'))` y `pump()`. El `DsToast` se lee con `tester.widget<DsToast>(find.byType(DsToast))`. El área segura se simula con `tester.view.padding = const FakeViewPadding(bottom: 102)` (34 lógicos con el `devicePixelRatio` 3.0 de los tests) y `addTearDown(tester.view.reset)`.

Orden TDD: el test de 4.2 da el rojo (no existe `toast_host.dart`). Los de ubicación, "sin mensaje" y toques son resguardos contra un `ToastHost` que no alinea, no se vacía o tapa la pantalla.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.2 — con el mensaje publicado: `find.byType(DsToast)` encuentra exactamente uno, con `type == DsToastType.danger`, `title == 'No pudimos guardar los cambios.'`, `description == 'Probá de nuevo en un rato.'`, `action == null` y `onClose == null`; `find.text` encuentra el título y la descripción (visibles); no hay ningún `DsButton` dentro del `DsToast`. Falla si `ToastHost` no lee `toastProvider`, usa otro tipo, mezcla los textos o agrega acción o cierre.
- 4.2 (ubicación) — con el área segura de 34 abajo: `tester.getRect(find.byType(DsToast)).bottom == altoDePantalla - 34 - DsSpacing.s16`; el centro horizontal del `DsToast` es el de la pantalla; `left >= DsSpacing.s16` y `right <= anchoDePantalla - DsSpacing.s16`. Falla sin `SafeArea`, sin el margen o sin `Alignment.bottomCenter`. (No se fija si el aviso ocupa todo el ancho o se ajusta al contenido: lo decide `DsToast`.)
- 4.2 (sin mensaje) — sin `show`, no hay ningún `DsToast`. Con el mensaje publicado, `tester.pump(ToastNotifier.visibleFor)`: el estado vuelve a `null` (T11) y ya no hay ningún `DsToast`. Falla si `ToastHost` deja el último aviso dibujado.
- 4.2 (un aviso por vez) — `show` de un segundo `ToastMessage` con otros textos y `pump()`: sigue habiendo exactamente un `DsToast`, con el título y la descripción del segundo.
- Diseño (no tapa la escena) — con el mensaje publicado, `tester.tapAt(Offset(anchoDePantalla / 2, 100))` (muy por encima del aviso) suma un toque al fondo (`taps == 1`); sin mensaje, lo mismo. Falla si algún widget de `ToastHost` ocupa toda la pantalla y atrapa los toques.
- Diseño — el estilo del `DsToast` no se prueba acá (se prueba en `ds_ui`); `toast_host.dart` es el único archivo de `lib/` que usa `DsToast` y no importa nada de `lib/game/` (búsqueda, sin test); `tester.takeException()` es `null`; `flutter analyze` sin issues; los tests previos (incluidos los de T11) pasan.

**Decision log:**

- 2026-12-16 — Firma real de `DsToast` distinta del supuesto: no tiene `action` ni `onClose`, sino `actions` (lista, vacía por defecto); suma `appearance` (`defaultAppearance` o `card`), y el ícono lo elige la app (`icon`) y `DsToast` lo colorea según `type` — **Justificación:** el criterio de 4.2 se adapta a `actions` vacía; se usa la apariencia por defecto (las medidas de design.md, título 14/20/600, padding `spacing.16` e ícono `size.20`, son las de esa apariencia, no las de `card`), y `ToastHost` pasa `Icon(LucideIcons.circleX)`, el ícono que nombra design.md. Es el único dato de estilo que pone la app, porque el DS lo deja en manos de quien lo usa. La intención de los criterios no cambia.
- 2026-12-16 — Rojo: con un `ToastHost` vacío (`SizedBox.shrink()`), fallaron los 4 tests que buscan el `DsToast`; el de los toques pasaba (resguardo) — **Justificación:** un rojo por los asserts y no por compilación.
- 2026-12-16 — "Único archivo que usa `DsToast`": ya no se cumple, porque desde el 2026-12-14 la tarjeta de parcela también es `DsToast` (`plot_card.dart`, `decisions.md`). `toast_host.dart` sigue siendo el único que lo usa para el aviso de error y no importa nada de `lib/game/` — **Justificación:** el criterio se escribió antes de esa decisión.
- 2026-12-16 — Mutación: `SafeArea` reemplazado por un `KeyedSubtree` → falla solo el test de ubicación — **Justificación:** el criterio de ubicación detecta la falta del área segura.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/toast_host_test.dart` (archivo nuevo), grupo `ToastHost` (5 tests: `DsToast` Danger con el mensaje, el ícono `circleX` y sin acciones; abajo y centrado dentro del área segura con margen `spacing.16`; nada sin mensaje ni a los 4 s; un aviso por vez; los toques por encima del aviso llegan al fondo, con y sin mensaje).
- **Verificación:** `flutter analyze` sin issues; `flutter test` 475 tests pasan.
- **Notas:** `ToastHost` todavía no está en `CityApp`; lo suma T15.

## T14 — `CityApp`: refresco de la fecha al volver a primer plano

**Requisitos:** 3.3
**Depende de:** T3 (`refresh()`), T10 (la capa observa `todayProvider`; sin eso el badge no cambia aunque cambie la fecha)

**Descripción:**

En `lib/ui/city_app.dart`, `CityApp` pasa de `StatefulWidget` a `ConsumerStatefulWidget` (y `_CityAppState` a `ConsumerState<CityApp>`), con el constructor `const` y la firma de hoy (`textTheme`), y conserva `_game`, `_gameKey` y el `build` sin cambios (el `Stack` sigue con 3 hijos; `ToastHost` es T15). En `initState` crea `_lifecycle = AppLifecycleListener(onResume: () => ref.read(todayProvider.notifier).refresh())` y en `dispose` llama a `_lifecycle.dispose()` antes de `super.dispose()` (design.md, `CityApp`; Flujo de datos, 4). Solo `onResume`: no `onShow`, `onRestart` ni `onStateChange`. `city_app.dart` importa `today_provider.dart` (`lib/game/habit/`, igual que la capa importa `habit_providers.dart`). Actualizar el comentario de la clase.

Tests en `test/ui/city_app_test.dart`, grupo nuevo `day change on resume`. Arreglo: `var now = DateTime(2020, 12, 15, 10);` y `pumpCityApp(tester, overrides: [clockProvider.overrideWithValue(() => now), initialHabitProvider.overrideWithValue(habit)])`, con `habit = Habit.restore(name: 'Leer', purpose: '', reminder: ReminderTime(21, 0), plot: const Plot(12, 3), seed: 1, completedDates: {CalendarDate(2020, 12, 15)})` (cumplido hoy). La app "dormida", donde el `Timer` de la medianoche (14 h) no corrió, se simula moviendo `now` a `DateTime(2020, 12, 16, 1)` **sin** avanzar el tiempo del test. El ciclo de vida se mueve con `tester.binding.handleAppLifecycleStateChanged(...)`, siempre por transiciones válidas: `AppLifecycleListener` afirma el orden (`resumed ↔ inactive ↔ hidden ↔ paused`; un salto `resumed → paused` rompe con "Invalid state transition"). Dos helpers locales: `toBackground(tester)` recorre `inactive`, `hidden`, `paused`, y `toForeground(tester)` recorre `hidden`, `inactive`, `resumed`; las dos secuencias son válidas tanto si el estado inicial del binding es `null` como `resumed`. Con `hidden` o `paused` el binding apaga los frames: el `pump()` va después de volver a `resumed`, y todo test que pase a segundo plano termina en `resumed`. El binding de test reinicia el estado del ciclo de vida entre tests, y el `Timer` de `todayProvider` lo cancela el `dispose` del `ProviderScope` cuando se desmonta el árbol, antes del chequeo "A Timer is still pending even after the widget tree was disposed". La fecha se lee con `containerOf(tester).read(todayProvider)` y el badge con `tester.widget<BuildingBadge>(find.byType(BuildingBadge))`.

Orden TDD: el test de 3.3 da el rojo (hoy `CityApp` no escucha el ciclo de vida y la fecha sigue en 2020-12-15). Los de "sin volver" y "solo `inactive`" son resguardos que fallan si el refresco se engancha a otro evento.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.3 — antes de todo, el badge tiene `checked: true` y `onToggle` no nulo. Se mueve `now` al 2020-12-16 01:00, `toBackground` y `toForeground`, y `pump()`: `todayProvider` vale 2020-12-16 y el badge tiene `checked: false` y `onToggle` no nulo, sin haber tocado nada ni avanzado el tiempo. Falla sin listener o si `CityApp` no llama a `refresh()`.
- 3.3 (sin volver no cambia) — mismo arreglo: se mueve `now` y solo `toBackground`: `todayProvider` sigue en 2020-12-15. Después `toForeground` y `pump()`: vale 2020-12-16. Falla si el refresco va en `onInactive`, `onHide`, `onPause` o `onStateChange` sin filtrar.
- 3.3 (solo `inactive`) — mismo arreglo: se mueve `now` y se pasa `inactive` → `resumed` (por ejemplo, la cortina de notificaciones) y `pump()`: `todayProvider` vale 2020-12-16 y el badge `checked: false`. Falla si el refresco va en `onShow` o `onRestart` (no se disparan en esta transición) en lugar de `onResume`.
- Diseño (limpieza) — tras el arreglo, `tester.pumpWidget(const SizedBox())` (desmonta `CityApp` y el `ProviderScope`), después `toBackground` y `toForeground`: `tester.takeException()` es `null` y el test no falla. Falla si `dispose` no libera el listener (al volver a `resumed` llamaría a `ref` de un `ConsumerState` ya desmontado).
- Diseño — los tests previos de `city_app_test.dart` pasan sin cambios (incluido "the badge layer sits between the game and the panel", con 3 hijos en el `Stack`); `flutter analyze` sin issues.

**Decision log:**

- 2026-12-14 — Rojo con los tests escritos y `CityApp` sin listener: fallaron los tres de 3.3, cada uno con `Expected: CalendarDate:<2020-12-16>`, `Actual: CalendarDate:<2020-12-15>`; el de limpieza ya pasaba (sin listener no hay nada que liberar). Con el `AppLifecycleListener` en `onResume` pasaron los 4 — **Justificación:** confirma que el refresco lo exige un test, como pide el orden TDD.
- 2026-12-14 — El de limpieza se probó a mano quitando `_lifecycle.dispose()`: falla con `Expected: null`, `Actual: FlutterError:<This widget has been unmounted, so the State no longer has a context ...>` en `tester.takeException()`; se restauró la línea — **Justificación:** confirma que el resguardo detecta un listener sin liberar.
- 2026-12-14 — `now` es `late DateTime` del grupo y lo fija a 2020-12-15 10:00 un helper local `pumpOnDay(tester)` (en lugar de un `var now` por test) — **Justificación:** los cuatro tests usan el mismo arreglo; el valor se reinicia en cada test y el cierre `() => now` lee siempre el actual.
- 2026-12-14 — `city_app.dart` importa `flutter_riverpod` además de `flame_riverpod` — **Justificación:** `ConsumerStatefulWidget` y `ConsumerState` vienen de `flutter_riverpod`, igual que en `building_badge_layer.dart`; `flutter analyze` no marca el import como innecesario.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/city_app_test.dart`, grupo `day change on resume` (4 tests: 3.3 al volver en un día nuevo el badge muestra el día nuevo; 3.3 sin volver a `resumed` la fecha no cambia; 3.3 volver solo desde `inactive` también refresca; el listener se libera al desmontar la app).
- **Verificación:** `flutter analyze` sin issues; `flutter test` 455 tests pasan.
- **Notas:** `CityApp` es `ConsumerStatefulWidget`; el `Stack` sigue con 3 hijos (`ToastHost` es T15). Solo `onResume`, sin `onShow`, `onRestart` ni `onStateChange`.

## T15 — `CityApp`: `ToastHost` en el `Stack` y flujo completo

**Requisitos:** 1.1, 1.4, 3.1, 4.2, 4.3
**Depende de:** T12 (la capa pide el aviso; trae T10), T13 (`ToastHost`; trae P1 y P2, así que esta tarea queda bloqueada hasta que exista `DsToast`), T14 (`CityApp` ya es `ConsumerStatefulWidget` y el grupo `day change on resume` ya está en el archivo)

**Descripción:**

En `lib/ui/city_app.dart`, sumar `const ToastHost()` como **cuarto y último** hijo del `Stack`, después del `Align` con `BottomPanel`, sin envolverlo: la alineación abajo, el margen y la `SafeArea` los pone `ToastHost` (T13), y con `null` dibuja `SizedBox.shrink()` (design.md, `CityApp` y `toastProvider`, `ToastHost` y `DsToast`, Ubicación). `city_app.dart` importa `toast_host.dart`. Actualizar el comentario de la clase (el aviso flota encima del panel). Nada más cambia en `CityApp`: el listener de T14 queda igual.

Tests en `test/ui/city_app_test.dart`:

- El test previo "the badge layer sits between the game and the panel" (grupo `building badge`) se **actualiza**: `hasLength(3)` pasa a `hasLength(4)` y se agrega `expect(stack.children[3], isA<ToastHost>())`; los chequeos de los hijos 0 a 2 no cambian. Conviene renombrarlo a "the badge layer sits between the game and the panel, the toast on top".
- Grupo nuevo `checkbox flow`, con el mismo arreglo de reloj falso de T14: `var now = ...;` mutable y `clockProvider.overrideWithValue(() => now)`, hábitos con `Habit.restore(name: 'Leer', purpose: '', reminder: ReminderTime(21, 0), plot: const Plot(12, 3), seed: 1, completedDates: {...})`. A diferencia de T14, acá sí se toca la casilla, así que cada test sobrescribe también `habitRepositoryProvider` con un `FakeHabitRepository` (sin eso el toque iría al repositorio real). Un helper local del grupo arma la lista de overrides (`clockProvider`, `habitRepositoryProvider`, `initialHabitProvider`) para `pumpCityApp`. El badge se lee con `tester.widget<BuildingBadge>(find.byType(BuildingBadge))` y se toca con `tester.tap(find.byKey(BuildingBadge.tapZoneKey))` (con un hábito guardado no hay tarjeta abajo y el badge del plot (12, 3) queda en y ≈ 440, lejos del aviso). Los helpers de ciclo de vida de T14 (`toBackground`, `toForeground`) no se usan: el refresco al volver a primer plano (3.3) ya lo prueba T14. El `Timer` de `todayProvider` y el de 4 s de `show` los cancela el `dispose` del `ProviderScope` al desmontarse el árbol, como en T14.
- Para 3.1 el reloj arranca a las 23:59:59 (`Timer` de la medianoche a 1 s) en lugar de las 10:00 de T14: así se pasa la medianoche con `tester.pump(const Duration(seconds: 1))` y no con un `pump` de 14 h, que le daría a la escena de Flame un solo frame con un `dt` de 14 h.

Orden TDD: el rojo lo da el test del `Stack` actualizado (hoy tiene 3 hijos) y el de 4.2 (sin `ToastHost` no hay ningún `DsToast` en la app). Lo mínimo que los pasa es sumar `const ToastHost()` al final del `Stack`. Los de 1.1 / 3.1 y 1.4 son resguardos de integración: ya pasan tras T10 y T14, y fallan si sumar `ToastHost` rompe el cableado o tapa el badge.

**Criterios de aceptación (trazados desde requirements.md):**

- Diseño (orden) — el test del `Stack` actualizado: 4 hijos, `[0]` `RiverpodAwareGameWidget<CityGame>`, `[1]` `Positioned` con `BuildingBadgeLayer`, `[2]` `Align` con `BottomPanel`, `[3]` `ToastHost`. Falla si `ToastHost` falta, está envuelto o va antes de `BottomPanel` (el aviso quedaría debajo del panel).
- 4.2 — `now = DateTime(2020, 12, 15, 10)`, hábito con 2020-12-14 cumplido y `repo.failNext = true`; sin tocar nada, `find.byType(DsToast)` no encuentra nada. Tocar la zona táctil y `pump()`: el badge tiene `checked: false` y `onToggle` no nulo, el estado no incluye 2020-12-15, hay exactamente un `DsToast` y `find.text('No pudimos guardar los cambios.')` y `find.text('Probá de nuevo en un rato.')` encuentran uno cada uno; `tester.takeException()` es `null`. Falla si `ToastHost` no está en el `Stack`.
- 4.3 — en ese mismo test, `tester.pump(ToastNotifier.visibleFor - const Duration(milliseconds: 1))`: el `DsToast` sigue; `tester.pump(const Duration(milliseconds: 1))`: ya no hay ningún `DsToast` ni los textos del error. Después, con `failNext` ya consumido, tocar de nuevo y `pump()`: `checked: true` y sigue sin haber aviso (el `ToastHost` vacío no atrapa el toque).
- 1.1 / 3.1 — `now = DateTime(2020, 12, 15, 23, 59, 59)`, hábito sin días: el badge arranca `checked: false` con `onToggle` no nulo. Tocar y `pump()`: `checked: true` y el store incluye 2020-12-15; otro `pump()`: `repo.saved` es `same` que el estado. Después `now = DateTime(2020, 12, 16)` y `tester.pump(const Duration(seconds: 1))`, sin tocar nada: `containerOf(tester).read(todayProvider)` vale 2020-12-16, el badge tiene `checked: false` y `onToggle` no nulo, y el store sigue incluyendo 2020-12-15 (el día anterior no se borra). Falla si la app no conecta el toque o si la casilla no sigue a `todayProvider`.
- 1.4 — reabrir como lo hace `main`: `repo = FakeHabitRepository()..saved = hábito con 2020-12-15 cumplido`, `initialHabitProvider.overrideWithValue(repo.load())`, `now = DateTime(2020, 12, 15, 10)`. Tras `pumpCityApp`, sin tocar nada: el badge tiene `checked: true` y `onToggle` no nulo, y `repo.saveCount == 0`. (Que no haya "pop" al montarse es T7; acá no se mira `hasRunningAnimations`, que siempre es verdadero por el bucle de Flame. El "pop" en la app real es T16.)
- Diseño — los demás tests previos de `city_app_test.dart` pasan sin cambios (incluidos los toques sobre la escena con el `ToastHost` vacío encima y el grupo `day change on resume` de T14); `city_app.dart` no usa `DsToast` directo (solo `ToastHost`); `flutter analyze` sin issues.

**Decision log:**

- 2026-12-16 — Rojo: fallaron el test del `Stack` (`Expected: an object with length of <4>`, había 3 hijos) y el de 4.2/4.3 (ningún `DsToast`); los de 1.1/3.1 y 1.4 pasaban (resguardos de integración) — **Justificación:** coincide con el orden TDD previsto.
- 2026-12-16 — Un helper del grupo, `pumpWith(tester, at:, habit:)`, arma los overrides (`clockProvider`, `habitRepositoryProvider` con un `FakeHabitRepository` nuevo por test en `setUp`, `initialHabitProvider`) — **Justificación:** los tres tests montan la app igual y solo cambian la hora y el hábito.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/city_app_test.dart`: test del orden del `Stack` actualizado (4 hijos, `ToastHost` arriba) y grupo nuevo `checkbox flow` (3 tests: guardado que falla con el aviso durante 4 s y el toque siguiente que sí guarda; tildar hoy y la medianoche que libera la casilla sin borrar el día anterior; reabrir con hoy tildado sin guardar).
- **Verificación:** `flutter analyze` sin issues; `flutter test` 478 tests pasan.
- **Notas:** el "pop" y el aviso en la app real quedan para T16.

## T16 — Verificación manual en el A55

**Requisitos:** 6.1, 6.2 (y, en el dispositivo, lo que los tests no ven: 1.1, 1.4, 1.5, 2.1, 2.2, 2.3, 2.4, 3.1, 3.2, 3.3, 3.6, 4.1, 4.2, 4.3, 5.1, 5.2)
**Depende de:** T1–T15 (por T13 y T15, también P1 y P2: sin `DsToast` no hay aviso que mirar)

**Descripción:**

Tarea sin test automático (requirements.md, Requirement 6; design.md, Estrategia de testing, Manual en el A55). Cubre lo que los tests no pueden medir en el teléfono real: la sensación del "pop", la medianoche y el segundo plano con el reloj y el ciclo de vida reales de Android, TalkBack, y el aviso sobre el área segura con la barra de navegación real. Los pasos los hace el usuario; quien ejecuta la tarea los guía de a uno, anota la respuesta de cada paso en el Decision log y resume en el Outcome.

Tres cosas a saber antes de empezar:

- **El `Timer` de la medianoche cuenta tiempo transcurrido, no la hora del reloj.** Si se cambia la hora en Ajustes con la app ya abierta, el `Timer` programado al abrir no se entera (y `refresh()` al volver de Ajustes no reprograma si la fecha no cambió). Por eso, en la prueba con la app abierta, la hora se cambia **con la app cerrada** y la app se abre después. En las de segundo plano da igual: ahí el cambio de día lo hace `refresh()` al volver.
- **La pantalla tiene que quedar encendida** durante la espera con la app abierta (con la pantalla apagada Android pasa la app a segundo plano y la prueba sería otra). Con el A55 conectado por USB, activar Opciones de desarrollador → "Permanecer activo", o subir Ajustes → Pantalla → Tiempo de espera de la pantalla a 10 minutos. No bajar la cortina de notificaciones durante esa espera (pasa la app a `inactive` y dispara `refresh()`).
- **La prueba ensucia el hábito** con días de fechas cambiadas a mano y borra cualquier hábito guardado. Se empieza y se termina con los datos de la app borrados; si el usuario tiene un hábito real en uso, lo anota para volver a crearlo al final.

Ajustes del A55 que se usan (One UI): fecha y hora en Ajustes → Administración general → Fecha y hora (desactivar "Fecha y hora automáticas" y usar "Establecer fecha" / "Establecer hora"); barra de navegación en Ajustes → Pantalla → Barra de navegación ("Botones" o "Gestos de deslizamiento"); TalkBack en Ajustes → Accesibilidad → TalkBack (conviene activar su acceso directo, mantener las dos teclas de volumen 3 s, para prenderlo y apagarlo sin navegar con TalkBack). Antes de empezar se anota cómo están los tres para dejarlos igual al final. Para borrar los datos: Ajustes → Aplicaciones → Ciudad de Hábitos → Almacenamiento → Borrar datos (o `adb shell pm clear com.ciudaddehabitos.ciudad_de_habitos`).

1. **Arranque limpio (`flutter run --profile` en el A55).** Con "Fecha y hora automáticas" activado, borrar los datos de la app y abrirla con `flutter run --profile` (perfil para ver el "pop" y la fluidez a velocidad real). Crear un hábito en una parcela válida (nombre corto, ej. "Leer"). El badge aparece debajo de la parcela con la casilla vacía, sin atenuar.
2. **Tildar y "pop" (1.1, 1.5).** Tocar la casilla: en el mismo instante del toque se pone verde (`success.default`) con un check blanco (`success.on`) centrado y sin borde, y hace un "pop" corto (crece un poco y vuelve, unos 0,2 s) sin mover el nombre ni el badge. Tocar de nuevo: queda vacía (borde gris sobre fondo claro), **sin** "pop". Tocar otra vez: tildada con "pop". Arrastrar y pellizcar el mapa unos segundos: el badge sigue debajo de la parcela y la escena se mueve fluida, igual que antes de esta feature.
3. **Reabrir (1.4, 6.1).** Con la casilla tildada, cerrar la app del todo (quitarla de recientes) y abrirla desde el ícono: la casilla sale tildada y **sin** "pop". Destildar, cerrar del todo y reabrir: sale vacía. Tildar, cerrar del todo y reabrir: sale tildada (la deja lista para el paso 4).
4. **Lector de pantalla (5.1).** Prender TalkBack y tocar una vez la casilla: anuncia "Cumplir «Leer» hoy", que es una casilla (en español, algo como "casilla de verificación") y su estado ("marcada"). El nombre del hábito se enfoca aparte, no dentro del anuncio de la casilla. Tocar dos veces (la activación de TalkBack): la casilla queda vacía y TalkBack anuncia "no marcada". Volver a tocar dos veces: tildada. Apagar TalkBack.
5. **Medianoche con la app abierta (3.1, 3.2, 3.6, 6.2).** Con la casilla tildada, cerrar la app del todo. En Ajustes, desactivar "Fecha y hora automáticas" y poner la hora en 23:59 (misma fecha). Abrir la app desde el ícono enseguida: casilla tildada. Sin tocar nada, mirar el reloj de la barra de estado: mientras marca 23:59 la casilla sigue tildada (3.2); cuando pasa a 0:00, en ese mismo momento (con 1 o 2 s de diferencia como mucho) la casilla queda vacía y sin atenuar, sin haber tocado nada (3.1). Si el minuto pasa antes de abrir la app, cerrarla y repetir desde poner 23:59. Tocar la casilla: tildada con "pop" (3.6, el día nuevo se suma).
6. **Medianoche en segundo plano (3.3, 6.2).** Con la casilla tildada del paso 5, apretar Inicio (la app queda en segundo plano, sin cerrarla). En Ajustes, poner la hora en 23:59 (la fecha que muestra el teléfono). Quedarse fuera de la app hasta que la barra de estado marque 0:00 o más, y volver a la app desde recientes: la casilla ya se ve vacía y sin atenuar al aparecer, sin tocar nada.
7. **Medianoche con la pantalla apagada.** Tocar la casilla (tildada). Apretar Inicio, poner la hora en 23:59 en Ajustes, volver a la app desde recientes (sigue tildada) y apagar la pantalla con el botón lateral. Esperar hasta pasada la medianoche (el reloj de la pantalla de bloqueo marca 0:00 o más), desbloquear: la app vuelve con la casilla vacía y sin atenuar. Es el caso de todos los días (dormir con la app abierta).
8. **Hábito completado (2.1, 2.2, 2.3, 2.4, 5.2).** Borrar los datos de la app, abrirla desde el ícono y crear el hábito de nuevo (la fecha del teléfono queda como día 1). Repetir seis veces: tocar la casilla (tildada); apretar Inicio; en Ajustes, "Establecer fecha" un día más adelante; volver a la app desde recientes (vacía). Al terminar, el hábito tiene 6 días y la casilla está vacía en el día 7. Tocar: tildada (7 días, 2.1). Tocar de nuevo: vacía y sin atenuar (vuelve a 6, 2.2). Tocar otra vez: tildada. Apretar Inicio, adelantar la fecha un día más y volver: la casilla sale tildada y **atenuada** (2.3). Tocarla varias veces: no cambia, no hay "pop" ni aviso (2.4). Cerrar del todo y reabrir: sigue tildada y atenuada. Prender TalkBack y tocar una vez la casilla: anuncia la etiqueta, "marcada" y que está desactivada (en español, algo como "desactivado" o "atenuado") (5.2); tocar dos veces no la cambia. Apagar TalkBack.
9. **Aviso de error (4.1, 4.2, 4.3).** Volver a activar "Fecha y hora automáticas". Borrar los datos de la app, abrirla desde el ícono y crear el hábito (con el guardado sano). Detener `flutter run`. **Cambio temporal, sin commitear:** en `lib/data/shared_prefs_habit_repository.dart`, agregar como primera línea de `save` `throw const HabitStorageException('manual test');`. Volver a correr `flutter run --profile` (reinstala sin borrar los datos: el hábito sigue). Tocar la casilla: se ve tildada un instante y vuelve a vacía (4.1), y abajo aparece el aviso con el título "No pudimos guardar los cambios." y la descripción "Probá de nuevo en un rato.", ícono de error rojo, sin botón de cerrar ni acción (4.2). Comprobar la ubicación: queda **por encima** de la barra de navegación (no la tapa ni queda cortado por ella), con el mismo margen a los lados y abajo, centrado, y por encima del edificio y la escena. Mientras se ve, arrastrar el mapa por arriba del aviso: el mapa se mueve. A los 4 s el aviso desaparece solo (4.3). Tocar la casilla otra vez y, con el aviso visible, una vez más: sigue habiendo un solo aviso y desaparece 4 s después del último toque. Cambiar la barra de navegación al otro modo (botones ↔ gestos), volver a la app y repetir un toque: el aviso sigue por encima de la barra en ese modo también. Devolver la barra de navegación a como estaba. Detener `flutter run` y deshacer el cambio con `git checkout -- lib/data/shared_prefs_habit_repository.dart`.
10. **Cierre.** Dejar fecha y hora automáticas, la barra de navegación, TalkBack, "Permanecer activo" y el tiempo de espera de la pantalla como estaban. Borrar los datos de la app (no quedan días de fechas cambiadas a mano) y, si el usuario tenía un hábito real, volver a crearlo. `git status` no muestra cambios en `lib/`, `test/` ni `android/`. `flutter analyze && flutter test`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 / 1.5 — en el paso 2, el usuario confirma que la casilla se tilda en el instante del toque, con fondo verde, check blanco centrado y un "pop" que se siente corto y no mueve el nombre; y que al destildar no hay "pop".
- 1.4 / 6.1 — en el paso 3, la casilla reabre siempre como se dejó (tildada, vacía, tildada), sin "pop" al reabrir tildada.
- 5.1 — en el paso 4, TalkBack anuncia la etiqueta "Cumplir «Leer» hoy", que es una casilla y su estado, y el doble toque la tilda y la destilda.
- 3.1 / 3.2 / 6.2 (app abierta) — en el paso 5, la casilla sigue tildada durante el minuto 23:59 y queda vacía y sin atenuar cuando la barra de estado pasa a 0:00, sin tocar nada; 3.6: después se puede tildar el día nuevo.
- 3.3 / 6.2 (segundo plano) — en el paso 6, al volver desde recientes después de la medianoche la casilla ya muestra el día nuevo (vacía); en el paso 7, lo mismo al desbloquear tras dormir con la app en primer plano.
- 2.1 / 2.2 / 2.3 / 2.4 / 5.2 — en el paso 8, el séptimo día se tilda y se destilda el mismo día; al día siguiente la casilla queda tildada y atenuada, los toques no cambian nada ni muestran aviso, sigue así al reabrir, y TalkBack la anuncia como desactivada.
- 4.1 / 4.2 / 4.3 — en el paso 9, con el guardado fallando, la casilla vuelve a vacía, aparece un solo aviso con los textos de 7.9 por encima de la barra de navegación en los dos modos (botones y gestos), con margen igual a los lados y abajo, sin tapar los gestos sobre el mapa, y desaparece solo a los 4 s.
- Fluidez (sin regresiones) — en el paso 2, el usuario confirma que el badge sigue debajo de la parcela y el mapa se mueve tan fluido como antes.
- Cierre — `flutter analyze && flutter test` pasa; T16 no deja cambios en `lib/`, `test/` ni `android/` (el `throw` del paso 9 está deshecho); los ajustes del A55 quedan como estaban y los datos de prueba borrados.

**Decision log:**

- 2026-12-16 — Pasos 1 a 8: el usuario los confirmó en el A55 sin observaciones (arranque, tildar con "pop" y sin "pop" al destildar, fluidez, reabrir, TalkBack, medianoche con la app abierta, en segundo plano y con la pantalla apagada, hábito completado y atenuado) — **Justificación:** criterios 1.1, 1.4, 1.5, 2.1–2.4, 3.1–3.3, 3.6, 5.1, 5.2, 6.1 y 6.2 cumplidos en el dispositivo.
- 2026-12-16 — Paso 9: el aviso cumple ubicación, toques, un solo aviso y 4 s en los dos modos de la barra, pero el título y la descripción se veían con el subrayado amarillo de respaldo — **Justificación:** se abrió T17, que lo corrige; el usuario confirmó el arreglo en el A55.
- 2026-12-16 — Paso 10: antes de borrar los datos se guardó el hábito real del usuario ("leer", parcela (9, 8), días 2026-12-14 y 2026-12-16); al final se instaló la versión debug y se restauró el archivo de preferencias con `run-as` — **Justificación:** el usuario pidió recuperar el hábito con sus días; recrearlo a mano los habría perdido.

**Outcome:**

- **Estado:** Hecho
- **Verificación:** pasos 1 a 9 confirmados por el usuario en el A55; `flutter analyze` sin issues y `flutter test` 479 tests pasan; el `throw` temporal del paso 9 se deshizo (`git status` sin cambios en `lib/`, `test/` ni `android/`).
- **Notas:** el subrayado del aviso (T17) es el único hallazgo. Los ajustes del A55 los restaura el usuario.

## T17 — `ToastHost`: textos del aviso sin subrayado de respaldo

**Requisitos:** 4.2
**Depende de:** T13, T16 (paso 9, donde apareció)

**Descripción:**

En el paso 9 de T16, el título y la descripción del aviso se veían con el subrayado amarillo doble de respaldo de Flutter: `ToastHost` cuelga del `Stack` de `CityApp` sin ningún `Material` encima, así que los `Text` de `DsToast` no tienen `DefaultTextStyle`. Como en la tarjeta de parcela (`plot_card.dart`), un `Material` de tipo `transparency` envuelve solo el `DsToast` (dentro del `Align`), sin pintar nada ni atrapar toques fuera del aviso.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.2 — con el mensaje publicado, el estilo efectivo del título y de la descripción no tiene subrayado (`decoration` nula o `TextDecoration.none`). Falla sin el `Material`.
- Diseño — el test de toques por encima del aviso (T13) sigue pasando; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-16 — Rojo: el test nuevo falló con `got TextDecoration.underline` en el título — **Justificación:** reproduce lo que el usuario vio en el A55.
- 2026-12-16 — `Material(type: MaterialType.transparency)` solo alrededor del `DsToast`, no del `SafeArea` ni del `Align` — **Justificación:** el `Align` ocupa toda la pantalla; envolver solo el aviso evita cualquier efecto sobre los toques a la escena.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/toast_host_test.dart`, test nuevo "4.2: the texts have no fallback underline".
- **Verificación:** `flutter analyze` sin issues; `flutter test` 479 tests pasan. El usuario confirmó en el A55 que los textos se ven sin subrayado.
