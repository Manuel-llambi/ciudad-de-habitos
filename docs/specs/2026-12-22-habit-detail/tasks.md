# Tareas — Detalle del hábito

**Estado:** Aprobado (2026-12-22). Cambiado el 2026-12-28: T27 y T28 nuevas (la tarjeta como la pantalla del diseño).
**Fecha:** 2026-12-22
**Requisitos:** ./requirements.md
**Diseño:** ./design.md

## Resumen de tareas

Cada tarea es un ciclo TDD (test que falla → implementación → test que pasa). T27 y T28 se agregaron el 2026-12-28 (cambio de la tarjeta por decisión del usuario); van antes de T24 y reemplazan en parte lo hecho en T10–T12 (T27 reacomoda la tarjeta; T28 agrega el botón "Ver en el mapa"). Verificación de cada tarea: `flutter analyze && flutter test`. Los tests viven en `test/`, espejando `lib/` (`test/game/habit/`, `test/ui/`).

Estado del código al planificar (2026-12-22): el dominio no cambia (`Habit`, `Habit.goalDays`, `Habit.isCompleted`, `Habit.isCompletedOn`, `BuildingStage`, `stageFor`, `ReminderTime`, `CalendarDate` ya existen en `lib/domain/`). Ya existen `habitStoreProvider` y `HabitStore.toggleToday` (`lib/game/habit/habit_providers.dart`), `clockProvider` y `todayProvider` (`lib/game/habit/today_provider.dart`), `reduceMotionProvider` (`lib/game/motion/reduce_motion_provider.dart`), `toastProvider` y `ToastMessage` (`lib/ui/toast_provider.dart`). `BuildingBadgeLayer` calcula hoy `checked` y `enabled` en su `build` y tiene el método privado `_toggle` con el aviso de §7.9. `BottomPanel` devuelve `SizedBox.shrink()` cuando existe el hábito. Todavía no existen `habit_detail.dart`, `habit_detail_texts.dart`, `habit_drawer_provider.dart`, `habit_toggle.dart`, `habit_drawer.dart` ni `habit_card.dart`. Los tests de providers usan `ProviderContainer.test()` y `FakeHabitRepository` (`test/game/habit/fake_habit_repository.dart`, con `failNext` y `pending`); los de widgets, `testTextTheme` (`test/ui/test_text_theme.dart`) y `buildAppTheme`; los de la app, `pumpCityApp` de `test/ui/city_app_test.dart`.

La feature está partida (design.md, Resumen): **T1–T9 y T25 son lógica y textos y se hacen ya** (T25 se agregó después de numerar el resto, para no renumerar; en la tabla va después de T9 y se hace en ese lugar, antes de T13). **T10–T21 son interfaz y quedan bloqueadas** por los pendientes previos de abajo. Regla del proyecto: `lib/ui/` solo combina widgets de `ds_ui`; nunca se hace a mano un componente que falta. Las tareas de interfaz se planifican contra el comportamiento de design.md; al ejecutarlas se toma la firma real de cada pieza de `ds_ui` y, si difiere solo en nombres, se adaptan la llamada y las lecturas del test sin cambiar la intención de los criterios y se registra en el Decision log (como `DsToast` en T13 de habit-checkbox). Si la pieza real no permite algo que exige un criterio, es un hueco del spec: se frena y se pregunta al usuario.

`context/design-system.md` y `context/decisions.md` ya tienen lo que pide design.md (commit cc46c06: filas **pendiente** en "Adopción de ds_ui" y decisiones del cajón); no hace falta tarea de contexto previa.

**Pendientes previos** (no son ciclos TDD; los resuelve el usuario antes de las tareas que los nombran):

- **P1 — Textos fuera del `Content System`.** Pregunta abierta de requirements.md: "Ver mis edificios", "{n} edificios", "Construir nuevo hábito", "Edificio residencial", "cumplido hoy" y "pendiente hoy" no están en `sources/brief/Content System - Ciudad de Habitos.md`. El usuario decide si se agregan tal cual. **Resuelto (2026-12-22):** se agregaron tal cual al `Content System` (§7.10). Ya no bloquea. T4–T6 usan las palabras literales de requirements.md; si P1 cambia alguna, se ajusta solo el texto en `habit_detail_texts.dart` y en su test.
- **P2 — Cajón (`Drawer`) en `ds_ui`.** Existe en el DS; falta en `ds_ui`. Bloquea T14–T21. **Resuelto (2026-12-23):** `DsDrawer` de `ds_ui` (pin del DS en `a714dc6`; lo usa `habit_form_sheet.dart`) ofrece `title`, `description`, `child`, el grab handle (`showGrabber`, `Drawer.Grabber`) y un `trailing` a la derecha del título y la descripción para el conteo (`Drawer.Header`), los huecos de T14 que el usuario completó en el DS. No se cambia el spec. Ya no bloquea. **Cambio (2026-12-23):** al ejecutar T16, T17 y T21 se vio que `DsDrawer` es solo la superficie (sin estado desplegado, toque de la fila, arrastre ni duración), y las tres se frenaron. El usuario decidió que el toque, el arrastre y la animación son de la app, alrededor de `DsDrawer` (ADR 0024 del DS, regla 12; `context/decisions.md`, 2026-12-23; design.md, "Gesto y movimiento del cajón"). Se reescribieron T16, T17, T21 y T22. P2 queda resuelto para el cajón. El mismo día el usuario aprobó la banda de T16, el arrastre desde cualquier parte del cajón de T17 y el movimiento de T21 (`DsDuration.d300`, `easeOut` al desplegar y `easeIn` al plegar): T16, T17 y T21 quedan pendientes y desbloqueadas.
- **P3 — Casilla grande (`Checkbox`) en `ds_ui`.** Existe en el DS; falta en `ds_ui`. Bloquea T13 y las que dependen de ella (T20, y por ella T23 y T24). **Resuelto (2026-12-23):** `DsCheckbox` de `ds_ui` (`Checkbox` del DS, PR #68 del DS; pin en `2f7e1b0`): `value`, `onChanged` (nulo la deshabilita), `indeterminate` y `size` (`md` o `lg`, caja de `size.44`). No tiene parte de etiqueta: la etiqueta es de la app. Ya no bloquea.
- **P4 — Barra de progreso (`Meter`) en `ds_ui`.** Existe en el DS; falta en `ds_ui`. Bloquea T11 y, a través de ella, T12 (el pie va debajo de la barra). **Resuelto (2026-12-27):** `DsMeter` de `ds_ui` (`Meter` del DS, PR #69 del DS; pin en `8feee55`): `value`, `min` y `max` (rango de Base UI), `label` (`Meter.Label`, al inicio de la fila de arriba de la barra), `showValue` (`Meter.Value`, al final de esa fila) y `valueText` (el texto del valor, que también anuncia el lector). Llena el ancho que le da el padre. El relleno es siempre `brand.default`: el usuario decidió el 2026-12-27 que el `Meter` no cambia de color según el avance (el DS sacó la propiedad `level`). Ya no bloquea.
- **P5 — Tarjeta con borde de estado.** No existe en el DS ni en `ds_ui`: primero se define en el DS y después se construye en `ds_ui`. Bloquea T10–T13 (todas montan la tarjeta). **Resuelto (2026-12-23):** `DsCard` de `ds_ui` (`Card` del DS), con `variant` y `tone` (`neutral` / `success`, borde `success.default`). Ya no bloquea.
- **P6 — Chip de estado con ícono.** No existe en el DS ni en `ds_ui`: primero se define en el DS y después se construye en `ds_ui`. Bloquea T11 y, a través de ella, T12. **Resuelto (2026-12-23):** ya existía. Es `Badge` del DS (ADR 0022, eje `Icon = Leading`) y `ds_ui` lo trae como `DsBadge` (`child` para el texto, `icon` opcional y decorativo) en el pin actual (`a714dc6`). Tiene un solo aspecto: pill `brand.subtle`, ícono de `size.16` en `text.default` y texto `label.md` (14/20/700). T11 lo usa con `LucideIcons.building` y `stageLabel(detail.stage)`. No se cambia el spec. Ya no bloquea.

`DsButton` ya existe en `ds_ui` (lo usan `plot_card.dart` y `habit_form_sheet.dart`).

| ID | Tarea | Requisitos | Estado |
|----|-------|------------|--------|
| T1 | `HabitDetail.of`: datos de la tarjeta, estado, progreso y porcentaje | 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.9, 4.11 (soporte) | [x] Hecho |
| T2 | `HabitDetail.of`: cumplido hoy, tildada y habilitada | 4.7, 4.8, 5.5 (soporte) | [x] Hecho |
| T3 | `habitDetailProvider`: null sin hábito, se recalcula al tildar y a la medianoche | 1.1 (soporte), 4.10, 5.4 (soporte) | [x] Hecho |
| T4 | Textos del cajón: título, conteo y etiqueta del lector | 1.2 (soporte), 1.4, 6.1 (soporte) | [x] Hecho |
| T5 | Textos del chip y del porcentaje: `stageLabel` y `percentLabel` | 4.4, 4.5, 4.11 (soporte) | [x] Hecho |
| T6 | Textos del pie: `dayProgressLabel` y `reminderLabel` | 4.7, 4.8, 4.9 (soporte) | [x] Hecho |
| T7 | `habitDrawerProvider`: arranca plegado; `expand`, `collapse` y `toggle` | 1.5, 2.1, 2.2, 2.3, 2.4 (soporte) | [x] Hecho |
| T8 | `toggleTodayOrToast`: sale de `BuildingBadgeLayer` a una función compartida | 5.1, 5.2, 5.6 | [x] Hecho |
| T9 | `BuildingBadgeLayer`: `checked` y `toggleEnabled` desde `habitDetailProvider` | 5.4 (soporte) | [x] Hecho |
| T25 | `checkTodayLabel`: la etiqueta del lector de la casilla, compartida por badge y tarjeta | 6.2 (soporte), 5.4 (soporte) | [x] Hecho |
| T10 | `HabitCard`: tarjeta, encabezado y motivo | 4.1, 4.2, 4.3 | [x] Hecho |
| T11 | `HabitCard`: chip de estado, porcentaje y barra | 4.4, 4.5, 4.6, 4.11 | [x] Hecho |
| T12 | `HabitCard`: pie con día y hora, y borde de estado | 4.7, 4.8, 4.9 | [x] Hecho |
| T13 | `HabitCard`: casilla, deshabilitada, semántica y zona táctil | 5.5, 6.2, 6.3, 5.1 / 5.2 (soporte) | [x] Hecho |
| T14 | `HabitDrawer` plegado: grab handle, título y conteo | 1.2 | [x] Hecho |
| T15 | `BottomPanel`: el cajón aparece con el hábito | 1.1, 1.3, 1.5 | [x] Hecho |
| T16 | `HabitDrawer`: tocar la fila del título; semántica y zona táctil | 1.5 (soporte), 2.1, 2.3, 6.1, 6.3 | [x] Hecho |
| T17 | `HabitDrawer`: arrastrar para desplegar y plegar | 2.2, 2.4 | [x] Hecho |
| T18 | `HabitDrawer` desplegado: botón "Construir nuevo hábito" deshabilitado | 3.1, 3.2, 3.3 | [x] Hecho |
| T19 | `HabitDrawer` desplegado: tarjeta desde `habitDetailProvider` y alto del contenido | 2.5, 4.10, 3.1 (ubicación) | [x] Hecho |
| T20 | `HabitDrawer`: casilla de la tarjeta a `toggleTodayOrToast` sin plegar | 5.1, 5.2, 5.3, 5.6, 5.5 (soporte) | [x] Hecho |
| T21 | `HabitDrawer`: animación y "reducir movimiento" | 2.6, 2.7 | [x] Hecho |
| T22 | `CityApp`: el mapa responde por encima del cajón, plegado y desplegado | 2.8 | [x] Hecho |
| T23 | `CityApp`: badge y tarjeta muestran el mismo estado | 5.4 | [x] Hecho |
| T26 | `HabitDrawer`: el plegado es el despliegue al revés | 2.6, 2.7 | [x] Hecho |
| T27 | `HabitCard`: la tarjeta como la pantalla del diseño | 4.1, 4.2, 4.3, 4.4, 4.5, 4.7, 4.8, 4.9, 4.11 | [x] Hecho |
| T28 | `HabitCard`: botón "Ver en el mapa" deshabilitado | 4.12 | [x] Hecho |
| T24 | Verificación en el A55 | 7.1, 7.2 | [x] Hecho |

### Cobertura de requisitos

| Criterio | Tareas |
|----------|--------|
| 1.1 | T3 (soporte), T15 |
| 1.2 | T4, T14 |
| 1.3 | T15 |
| 1.4 | T4 |
| 1.5 | T7, T15, T16 |
| 2.1 | T7, T16 |
| 2.2 | T7, T17 |
| 2.3 | T7, T16 |
| 2.4 | T7, T17 |
| 2.5 | T19 |
| 2.6 | T21, T26 |
| 2.7 | T21, T26 |
| 2.8 | T22 |
| 3.1 | T18, T19 |
| 3.2 | T18 |
| 3.3 | T18 |
| 4.1 | T1, T10 (reemplazada por T27), T27 |
| 4.2 | T1, T10 (reemplazada por T27), T27 |
| 4.3 | T1, T10 (reemplazada por T27), T27 |
| 4.4 | T1, T5, T11 (en parte reemplazada por T27), T27 |
| 4.5 | T1, T5, T11, T27 (ubicación) |
| 4.6 | T1, T11 |
| 4.7 | T2, T6, T12 (en parte reemplazada por T27), T27 |
| 4.8 | T2, T6, T12 (en parte reemplazada por T27), T27 |
| 4.9 | T12 (reemplazada por T27), T27 |
| 4.10 | T3, T19 |
| 4.11 | T1, T5, T11, T27 (chip sin ícono) |
| 4.12 | T28, T24 (7.2) |
| 5.1 | T8, T13 (soporte), T20, T24 (7.1) |
| 5.2 | T8, T13 (soporte), T20 |
| 5.3 | T20 |
| 5.4 | T3, T9, T25 (soporte), T23 |
| 5.5 | T2, T13, T20 (soporte) |
| 5.6 | T8, T20 |
| 6.1 | T4, T16 |
| 6.2 | T25 (soporte), T13 |
| 6.3 | T13, T16 |
| 7.1 | T24 |
| 7.2 | T24 (con T27 y T28) |

## T1 — `HabitDetail.of`: datos de la tarjeta, estado, progreso y porcentaje

**Requisitos:** 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.9, 4.11 (soporte: la tarjeta muestra estos valores en T10–T12)
**Depende de:** ninguno

**Descripción:**

Crear `lib/game/habit/habit_detail.dart` con la clase `HabitDetail` y su factory `HabitDetail.of(Habit habit, CalendarDate today)` (design.md, `HabitDetail` y `habitDetailProvider`), con los campos `name`, `purpose`, `reminder`, `completedDays` (`habit.completedCount`), `stage` (`stageFor(completedDays)`) y los getters `progress` (`completedDays / Habit.goalDays`) y `percent` (`(completedDays * 100 / Habit.goalDays).round()`). En esta tarea `completedToday`, `checked` y `toggleEnabled` todavía no existen (los agrega T2), así que `today` se recibe pero todavía no se usa. `HabitDetail` no importa nada de Flutter ni de `lib/ui/`.

Test nuevo: `test/game/habit/habit_detail_test.dart`, grupo `HabitDetail.of`. Un helper arma el hábito con `Habit.restore` (nombre, motivo, `ReminderTime(8, 0)`, `Plot` y `seed` fijos) y N fechas cumplidas **anteriores** a un `today` fijo (`today.addDays(-1)` … `today.addDays(-N)`), para que ninguno de estos casos dependa de "cumplido hoy". Rojo: el test no compila porque `habit_detail.dart` no existe.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.1 — `name` es el nombre del hábito.
- 4.2 — con un motivo de 90 caracteres, `purpose` es ese texto completo, sin cortar; con un motivo con espacios alrededor, `purpose` es el texto recortado (lo recorta `Habit`; `HabitDetail` no lo vuelve a tocar).
- 4.3 — con motivo vacío, `purpose == ''`.
- 4.4 / 4.11 — para N = 0..7, `completedDays == N` y `stage` es, en orden, `plotMarked`, `excavation`, `foundations`, `structure`, `lowerFloors`, `upperFloors`, `roofAndGlass` e `inaugurated` (valores literales en el test, no `stageFor(N)`).
- 4.5 / 4.11 — `percent` para N = 0..7 es 0, 14, 29, 43, 57, 71, 86 y 100.
- 4.6 / 4.11 — `progress` es N / 7 para N = 0..7 (`closeTo`), con 0.0 en N = 0 y 1.0 en N = 7.
- 4.9 — `reminder` es la hora del hábito (`ReminderTime(8, 0)`: `hour == 8`, `minute == 0`).
- Diseño — `habit_detail.dart` no importa `package:flutter/` ni nada de `lib/ui/` (búsqueda, sin test); el 7 sale de `Habit.goalDays`, no de un literal (lectura del código); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-22 — `HabitDetail` tiene un constructor privado `HabitDetail._` y solo se arma con `HabitDetail.of`, para que nadie publique un detalle con valores que no salgan del hábito. Importa solo `lib/domain/` (imports relativos, como `habit_providers.dart`).
- 2026-12-22 — `today` se recibe y no se lee (comentario en la factory); lo empieza a usar T2.
- 2026-12-22 — El motivo de 90 caracteres del test se escribe literal y el test verifica `length == 90`, para que no deje de medir 90 si alguien lo edita.
- 2026-12-22 — Prueba del test (mutaciones, revertidas): `percent` con división entera (`~/`) en vez de `.round()` hace fallar 4.5 (28 en vez de 29 con 2 días); `progress` con `/ 8` hace fallar 4.6. Cambiar `Habit.goalDays` por un `7` literal no hace fallar ningún test (da el mismo número): ese criterio se cumple por lectura del código, como dice la tarea.

**Outcome:**

Hecho. `lib/game/habit/habit_detail.dart` con `HabitDetail`, `HabitDetail.of`, `progress` y `percent`; 8 tests en `test/game/habit/habit_detail_test.dart` (grupo `HabitDetail.of`). `flutter analyze` sin issues; 770 tests pasan.

## T2 — `HabitDetail.of`: cumplido hoy, tildada y habilitada

**Requisitos:** 4.7, 4.8, 5.5 (soporte: la tarjeta y el badge leen estos valores en T9, T12 y T13)
**Depende de:** T1

**Descripción:**

Agregar a `HabitDetail` los campos `completedToday` (`habit.isCompletedOn(today)`), `checked` (`completedToday || habit.isCompleted`) y `toggleEnabled` (`!habit.isCompleted || completedToday`), con las mismas reglas que hoy calcula `BuildingBadgeLayer.build` (líneas de `completedToday`, `checked` y `enabled`; design.md, `HabitDetail`; invariantes en "Modelos de datos"). `HabitDetail.of` pasa a usar `today`. `BuildingBadgeLayer` no se toca en esta tarea (lo hace T9).

Test: en `test/game/habit/habit_detail_test.dart`, grupo nuevo `HabitDetail.of today`. El helper de T1 suma un parámetro opcional `includeToday` (por defecto `false`, así los casos de T1 no cambian): con `true`, una de las N fechas cumplidas es `today` y las otras N − 1 son anteriores. Rojo: el test no compila porque `completedToday`, `checked` y `toggleEnabled` no existen.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.7 — N = 3 con hoy entre las fechas: `completedToday`, `checked` y `toggleEnabled` son verdaderos, y `completedDays == 3` (el día de hoy cuenta en "Día N de 7").
- 4.8 — N = 3 sin hoy, y N = 0: `completedToday` y `checked` son falsos, `toggleEnabled` es verdadero.
- 5.5 — N = 7, ninguna fecha es hoy: `completedToday` es falso, `checked` es verdadero y `toggleEnabled` es falso.
- Séptimo día cumplido hoy (se puede deshacer): N = 7 con hoy entre las fechas: `completedToday`, `checked` y `toggleEnabled` son verdaderos.
- Diseño — los tests de T1 siguen pasando sin cambios en sus casos; `habit_detail.dart` sigue sin importar `package:flutter/` ni `lib/ui/` (búsqueda, sin test); `flutter analyze` sin issues.

**Decision log:**

- 2026-12-22 — `completedToday`, `checked` y `toggleEnabled` son campos `final` que calcula `HabitDetail.of` (como en design.md), con las mismas expresiones que `BuildingBadgeLayer.build`; `completedToday` se calcula una vez y las otras dos lo reusan. Se quitó el comentario de T1 que decía que `today` no se leía.
- 2026-12-22 — El helper `habitWith` suma `includeToday` (por defecto `false`): con `true` las fechas son `today` y las N − 1 anteriores (`today.addDays(0)` … `today.addDays(-(N − 1))`). Los casos de T1 no cambiaron.
- 2026-12-22 — Rojo confirmado: el test no compilaba porque `HabitDetail` no tenía `completedToday`, `checked` ni `toggleEnabled`.
- 2026-12-22 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico): `toggleEnabled` sin `|| completedToday` hace fallar "séptimo día cumplido hoy" (queda deshabilitada); `checked` sin `|| habit.isCompleted` hace fallar 5.5 (la casilla de un hábito terminado antes de hoy aparece sin tildar).
- 2026-12-22 — Sin imports de `package:flutter/` ni de `lib/ui/` en `habit_detail.dart` (búsqueda).

**Outcome:**

Hecho. `HabitDetail` suma `completedToday`, `checked` y `toggleEnabled`; 4 tests nuevos en el grupo `HabitDetail.of today` (12 en el archivo). `BuildingBadgeLayer` sin tocar (T9). `flutter analyze` sin issues; 774 tests pasan.

## T3 — `habitDetailProvider`: null sin hábito, se recalcula al tildar y a la medianoche

**Requisitos:** 1.1 (soporte: sin detalle no hay cajón), 4.10, 5.4 (soporte: única fuente para badge y tarjeta)
**Depende de:** T2

**Descripción:**

Agregar `habitDetailProvider` en `lib/game/habit/habit_detail.dart`: `Provider<HabitDetail?>` que observa (`ref.watch`) `habitStoreProvider` y `todayProvider`, devuelve `null` sin hábito y si no `HabitDetail.of(habit, today)` (design.md, interfaz de `habitDetailProvider`). No guarda nada ni cachea el detalle fuera del provider.

Test: en `test/game/habit/habit_detail_test.dart`, grupo nuevo `habitDetailProvider`, con `ProviderContainer.test()` y overrides de `habitRepositoryProvider` (`FakeHabitRepository`), `initialHabitProvider` (hábito armado con el helper de T1/T2) y `clockProvider`. Para los casos sin medianoche, `clockProvider` fijo (un mediodía de una fecha fija). Para la medianoche, como en `today_provider_test.dart`: el contenedor se crea y se lee dentro de `fakeAsync`, el reloj es `start.add(async.elapsed)` con `start` dos segundos antes de la medianoche de una fecha pasada fija de diciembre, y se mantiene escuchado `habitDetailProvider` con `container.listen`. Rojo: el test no compila porque `habitDetailProvider` no existe.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 (soporte) — sin `initialHabitProvider`, `habitDetailProvider` es `null`.
- Con hábito (N = 3 anteriores a hoy), el detalle no es `null` y coincide con `HabitDetail.of(habit, today)` en `name`, `completedDays`, `stage`, `completedToday`, `checked` y `toggleEnabled`.
- 5.4 (soporte) — con N = 3 anteriores a hoy, después de `await HabitStore.toggleToday()` el detalle tiene `completedToday` y `checked` verdaderos, `completedDays == 4`, `stage == lowerFloors` y `percent == 57`; después de un segundo `await toggleToday()`, `completedToday` falso, `completedDays == 3`, `stage == structure` y `percent == 43`.
- 4.10 — con N = 3 y hoy entre las fechas (`completedToday` verdadero al empezar), al hacer `async.elapse` más allá de la medianoche, sin llamar a nada más, el detalle tiene `completedToday` y `checked` falsos, `toggleEnabled` verdadero y `completedDays == 3` (el día de ayer sigue contando); el listener recibió el detalle nuevo.
- Diseño — `habit_detail.dart` sigue sin importar `package:flutter/` (solo `flutter_riverpod`) ni `lib/ui/` (búsqueda, sin test); los tests de T1 y T2 siguen pasando; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-22 — `habitDetailProvider` es un `Provider<HabitDetail?>` al final de `habit_detail.dart`: observa `habitStoreProvider` y, solo si hay hábito, `todayProvider`, y devuelve `HabitDetail.of(habit, today)`. No guarda ni cachea nada. Imports: `flutter_riverpod`, `lib/domain/` y los vecinos `habit_providers.dart` y `today_provider.dart` (sin import circular: ninguno de los dos importa `habit_detail.dart`).
- 2026-12-22 — Test: grupo `habitDetailProvider` con 4 casos. Los casos sin medianoche usan `clockProvider` fijo en el mediodía del `today` del archivo (2020-12-15 12:00) y `initialHabitProvider` solo cuando hay hábito. El de medianoche arranca a las 23:59:58 del 2020-12-15 dentro de `fakeAsync`, con el reloj `start.add(async.elapsed)`, avanza 3 segundos y comprueba que el listener recibió un único detalle nuevo.
- 2026-12-22 — Rojo confirmado: el test no compilaba porque `habitDetailProvider` no existía.
- 2026-12-22 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico): `ref.read` en vez de `ref.watch` sobre `todayProvider` hace fallar 4.10 (a la medianoche el detalle sigue diciendo "cumplido hoy"); `ref.read` sobre `habitStoreProvider` hace fallar 5.4 (después de destildar, el detalle sigue tildado).
- 2026-12-22 — Sin imports de `package:flutter/` ni de `lib/ui/` en `habit_detail.dart` (búsqueda).

**Outcome:**

Hecho. `habitDetailProvider` en `lib/game/habit/habit_detail.dart`; 4 tests nuevos en el grupo `habitDetailProvider` (16 en el archivo). `flutter analyze` sin issues; 778 tests pasan.

## T4 — Textos del cajón: título, conteo y etiqueta del lector

**Requisitos:** 1.2 (soporte: el cajón muestra estos textos en T14), 1.4, 6.1 (soporte: la fila del título usa esta etiqueta en T16)
**Depende de:** ninguno

**Descripción:**

Crear `lib/ui/habit_detail_texts.dart` con `const drawerTitle`, `buildingCountLabel(int count)` y `drawerTitleSemantics(int count)` (design.md, Textos del detalle). Dart puro: funciones y constantes, sin widgets ni imports de Flutter. `drawerTitleSemantics` se arma con `drawerTitle` y `buildingCountLabel(count)`, sin repetir los literales. Los textos son los literales de requirements.md; ver P1. El resto de los textos del archivo llega en T5, T6, T10 y T18.

Test nuevo: `test/ui/habit_detail_texts_test.dart`, grupo `drawer texts`. Rojo: el test no compila porque `habit_detail_texts.dart` no existe.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.2 (soporte) — `drawerTitle == 'Ver mis edificios'`.
- 1.4 — `buildingCountLabel(1) == '1 edificio'`; `buildingCountLabel(0) == '0 edificios'`; `buildingCountLabel(4) == '4 edificios'`.
- 6.1 (soporte) — `drawerTitleSemantics(1) == 'Ver mis edificios, 1 edificio'`; `drawerTitleSemantics(4) == 'Ver mis edificios, 4 edificios'` (el conteo sale de `buildingCountLabel`).
- Diseño — `habit_detail_texts.dart` no importa `package:flutter/` ni `ds_ui` (búsqueda, sin test); `drawerTitleSemantics` usa `drawerTitle` y `buildingCountLabel` (lectura del código); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-22 — `lib/ui/habit_detail_texts.dart` es Dart puro, sin ningún import: `const drawerTitle`, `buildingCountLabel` (singular solo con `count == 1`) y `drawerTitleSemantics`, que interpola `drawerTitle` y `buildingCountLabel(count)` sin repetir los literales.
- 2026-12-22 — Test: grupo `drawer texts` con 3 casos (título; singular y plural del conteo con 1, 0 y 4; etiqueta del lector con 1 y 4).
- 2026-12-22 — Rojo confirmado: el test no compilaba porque `habit_detail_texts.dart` no existía.
- 2026-12-22 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico): `count <= 1` en vez de `count == 1` hace fallar 1.4 ("0 edificio" en vez de "0 edificios"); un "1 edificio" fijo en `drawerTitleSemantics` hace fallar 6.1 ("Ver mis edificios, 1 edificio" con 4 edificios).
- 2026-12-22 — Sin imports de `package:flutter/` ni de `ds_ui` en `habit_detail_texts.dart` (búsqueda).

**Outcome:**

Hecho. `lib/ui/habit_detail_texts.dart` con `drawerTitle`, `buildingCountLabel` y `drawerTitleSemantics`; 3 tests en `test/ui/habit_detail_texts_test.dart` (grupo `drawer texts`). `flutter analyze` sin issues; 781 tests pasan.

## T5 — Textos del chip y del porcentaje: `stageLabel` y `percentLabel`

**Requisitos:** 4.4, 4.5, 4.11 (soporte: el chip y el porcentaje de T11)
**Depende de:** T4 (mismo archivo)

**Descripción:**

Agregar a `lib/ui/habit_detail_texts.dart` `stageLabel(BuildingStage stage)` con los nombres de `context/spec.md` §5.7 y `percentLabel(int percent)` con el formato pegado "57%" (design.md, "Decisiones": sin espacio, como la pantalla; requirements.md 4.5 dice lo mismo). `stageLabel` es un `switch` exhaustivo sobre `BuildingStage`, sin rama `default`, para que un estado nuevo no compile sin su nombre. El archivo sigue siendo Dart puro: importa `lib/domain/building_stage.dart`, no Flutter. Hoy ningún archivo de `lib/` tiene estos nombres como texto de interfaz (solo en comentarios de `lib/game/building/stages/`), así que no hay nada que reutilizar.

Test: en `test/ui/habit_detail_texts_test.dart`, grupos nuevos `stageLabel` y `percentLabel`. Rojo: el test no compila porque `stageLabel` y `percentLabel` no existen.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.4 — un caso por estado, con el valor del enum y el texto literales en el test: `plotMarked` → "Parcela marcada", `excavation` → "Excavación", `foundations` → "Cimientos", `structure` → "Estructura", `lowerFloors` → "Pisos bajos", `upperFloors` → "Pisos altos", `roofAndGlass` → "Techo y vidrios".
- 4.11 — `stageLabel(BuildingStage.inaugurated) == 'Inaugurado'` y `percentLabel(100) == '100%'`.
- 4.5 — `percentLabel` para 0, 14, 29, 43, 57, 71 y 86 da "0%", "14%", "29%", "43%", "57%", "71%" y "86%" (sin espacio antes de `%`).
- Diseño — `stageLabel` no tiene rama `default` (lectura del código); `habit_detail_texts.dart` sigue sin importar `package:flutter/` ni `ds_ui` (búsqueda, sin test); los tests de T4 siguen pasando; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-22 — `stageLabel` es una expresión `switch` exhaustiva sobre `BuildingStage`, sin rama `default`, con los nombres de `context/spec.md` §5.7. `percentLabel` devuelve `'$percent%'`, sin espacio. El archivo suma un único import relativo, `../domain/building_stage.dart` (como `habit_detail.dart` con `lib/domain/`).
- 2026-12-22 — Test: grupo `stageLabel` con un caso por estado (8, con el valor del enum y el texto literales) y grupo `percentLabel` con 2 casos (0, 14, 29, 43, 57, 71 y 86; y 100 aparte, por 4.11).
- 2026-12-22 — Rojo confirmado: el test no compilaba porque `stageLabel` y `percentLabel` no existían.
- 2026-12-22 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico): intercambiar "Pisos bajos" y "Pisos altos" hace fallar 4.4 (los casos `lowerFloors` y `upperFloors`); un espacio antes de `%` hace fallar 4.5 y 4.11 ("0 %" y "100 %").
- 2026-12-22 — Sin imports de `package:flutter/` ni de `ds_ui` en `habit_detail_texts.dart`; la palabra `default` solo aparece en el comentario (búsqueda).

**Outcome:**

Hecho. `stageLabel` y `percentLabel` en `lib/ui/habit_detail_texts.dart`; 10 tests nuevos en los grupos `stageLabel` y `percentLabel` (13 en el archivo). `flutter analyze` sin issues; 791 tests pasan.

## T6 — Textos del pie: `dayProgressLabel` y `reminderLabel`

**Requisitos:** 4.7, 4.8, 4.9 (soporte: el pie de T12)
**Depende de:** T4 (mismo archivo)

**Descripción:**

Agregar a `lib/ui/habit_detail_texts.dart` `dayProgressLabel(int completedDays, {required bool completedToday})` y `reminderLabel(ReminderTime reminder)` (design.md, Textos del detalle). `dayProgressLabel` arma "Día {n} de {Habit.goalDays} · " más "cumplido hoy" o "pendiente hoy" (literales de requirements.md; ver P1). `reminderLabel` arma el texto con `hour` y `minute` y `padLeft(2, '0')`; no usa `ReminderTime.toString()`, que su propio comentario marca como formato de depuración. Hoy no hay en `lib/ui/` ningún formateador de hora para reutilizar. El archivo sigue siendo Dart puro: suma imports de `lib/domain/habit.dart` y `lib/domain/reminder_time.dart`, no de Flutter.

Test: en `test/ui/habit_detail_texts_test.dart`, grupos nuevos `dayProgressLabel` y `reminderLabel`. Rojo: el test no compila porque `dayProgressLabel` y `reminderLabel` no existen.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.7 — `dayProgressLabel(3, completedToday: true) == 'Día 3 de 7 · cumplido hoy'`; `dayProgressLabel(7, completedToday: true) == 'Día 7 de 7 · cumplido hoy'`.
- 4.8 — `dayProgressLabel(3, completedToday: false) == 'Día 3 de 7 · pendiente hoy'`; con 0 días, `'Día 0 de 7 · pendiente hoy'`.
- 4.9 — `reminderLabel(ReminderTime(8, 0)) == '08:00'`; `reminderLabel(ReminderTime(21, 30)) == '21:30'`; `reminderLabel(ReminderTime(0, 5)) == '00:05'`.
- Diseño — el "7" sale de `Habit.goalDays`, no de un literal (lectura del código); `reminderLabel` no llama a `toString()` de `ReminderTime` (lectura del código); `habit_detail_texts.dart` sigue sin importar `package:flutter/` ni `ds_ui` (búsqueda, sin test); los tests de T4 y T5 siguen pasando; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-22 — `dayProgressLabel` interpola `Habit.goalDays` (sin un 7 literal) y elige "cumplido hoy" o "pendiente hoy" según `completedToday`. `reminderLabel` arma la hora con `hour` y `minute` de `ReminderTime` y `padLeft(2, '0')`, sin llamar a `ReminderTime.toString()`. El archivo suma dos imports relativos, `../domain/habit.dart` y `../domain/reminder_time.dart`.
- 2026-12-22 — Test: grupo `dayProgressLabel` con 2 casos (cumplido hoy con 3 y 7 días; pendiente hoy con 3 y 0 días) y grupo `reminderLabel` con 1 caso (08:00, 21:30 y 00:05).
- 2026-12-22 — Rojo confirmado: el test no compilaba porque `dayProgressLabel` y `reminderLabel` no existían.
- 2026-12-22 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico): intercambiar "cumplido hoy" y "pendiente hoy" hace fallar 4.7 y 4.8; quitar el `padLeft` de los minutos hace fallar 4.9 ("08:0" en vez de "08:00"); poner 8 en lugar de `Habit.goalDays` hace fallar 4.7 y 4.8 ("Día 3 de 8").
- 2026-12-22 — Sin imports de `package:flutter/` ni de `ds_ui` en `habit_detail_texts.dart`; el 7 solo aparece en un comentario (búsqueda).

**Outcome:**

Hecho. `dayProgressLabel` y `reminderLabel` en `lib/ui/habit_detail_texts.dart`; 3 tests nuevos en los grupos `dayProgressLabel` y `reminderLabel` (16 en el archivo). `flutter analyze` sin issues; 794 tests pasan.

## T7 — `habitDrawerProvider`: arranca plegado; `expand`, `collapse` y `toggle`

**Requisitos:** 1.5, 2.1, 2.2, 2.3, 2.4 (soporte: `BottomPanel` lo muestra plegado en T15 y el cajón llama a estos métodos en T16 y T17)
**Depende de:** ninguno

**Descripción:**

Crear `lib/ui/habit_drawer_provider.dart` con `HabitDrawerNotifier extends Notifier<bool>` (`build()` devuelve `false`, plegado) con `expand()`, `collapse()` y `toggle()`, y `habitDrawerProvider = NotifierProvider<HabitDrawerNotifier, bool>(HabitDrawerNotifier.new)` (design.md, `habitDrawerProvider`). Mismo patrón que `ReduceMotion` en `lib/game/motion/reduce_motion_provider.dart`. Estado en memoria: no se guarda y no es `autoDispose`, para que el cajón no se pliegue solo si por un momento nadie lo escucha. Dart puro más `flutter_riverpod`: sin widgets ni imports de `package:flutter/`.

Test nuevo: `test/ui/habit_drawer_provider_test.dart`, grupo `habitDrawerProvider`, con `ProviderContainer.test()` en `setUp` (como `test/game/motion/reduce_motion_provider_test.dart`). Rojo: el test no compila porque `habit_drawer_provider.dart` no existe.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.5 (soporte) — un `ProviderContainer` nuevo (equivalente a reabrir la app) arranca en `false` (plegado), aunque otro contenedor haya quedado en `true` con `expand()`.
- 2.1 / 2.3 (soporte) — `toggle()` pasa de `false` a `true` y, llamado otra vez, de `true` a `false`.
- 2.2 (soporte) — `expand()` deja `true`, desde plegado y desde desplegado.
- 2.4 (soporte) — `collapse()` deja `false`, desde desplegado y desde plegado.
- Con un `container.listen` activo, `expand()` con el cajón ya desplegado y `collapse()` con el cajón ya plegado no notifican (el cajón no vuelve a animar sin cambio).
- Diseño — `habit_drawer_provider.dart` no importa `package:flutter/`, `ds_ui`, `habitRepositoryProvider` ni nada de guardado (búsqueda, sin test); el provider no es `autoDispose` (lectura del código); los tests previos pasan; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-22 — `HabitDrawerNotifier` sigue el patrón de `ReduceMotion`: `build()` devuelve `false` (plegado), `expand()` y `collapse()` asignan `true` y `false`, y `toggle()` asigna `!state`. No hace falta comparar antes de asignar: Riverpod no notifica si el valor nuevo es igual al anterior. `habitDrawerProvider` es un `NotifierProvider` común, no `autoDispose`. Único import: `flutter_riverpod`.
- 2026-12-22 — Test: grupo `habitDrawerProvider` con 5 casos (contenedor nuevo arranca plegado aunque otro quedó desplegado; `toggle` ida y vuelta; `expand` desde plegado y desde desplegado; `collapse` desde desplegado y desde plegado; con `container.listen`, `collapse` plegado y `expand` desplegado no notifican, y los cambios reales notifican una vez cada uno).
- 2026-12-22 — Rojo confirmado: el test no compilaba porque `habit_drawer_provider.dart` no existía.
- 2026-12-22 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico): `build()` que devuelve `true` hace fallar 1.5, 2.1/2.3 y el caso de notificaciones; `toggle()` que solo despliega hace fallar 2.1/2.3 (no vuelve a plegar); `collapse()` que notifica siempre (`ref.notifyListeners()`) hace fallar el caso de notificaciones.
- 2026-12-22 — Sin imports de `package:flutter/`, `ds_ui`, `habitRepositoryProvider` ni de guardado en `habit_drawer_provider.dart`; `autoDispose` solo aparece en el comentario (búsqueda).

**Outcome:**

Hecho. `lib/ui/habit_drawer_provider.dart` con `HabitDrawerNotifier` y `habitDrawerProvider`; 5 tests en `test/ui/habit_drawer_provider_test.dart` (grupo `habitDrawerProvider`). `flutter analyze` sin issues; 799 tests pasan.

## T8 — `toggleTodayOrToast`: sale de `BuildingBadgeLayer` a una función compartida

**Requisitos:** 5.1, 5.2, 5.6 (soporte: la casilla de la tarjeta la llama en T20; acá se prueba la función y que el badge sigue igual)
**Depende de:** ninguno

**Descripción:**

Crear `lib/ui/habit_toggle.dart` con `Future<void> toggleTodayOrToast(WidgetRef ref)`, moviendo el cuerpo de `BuildingBadgeLayer._toggle` sin cambiar su comportamiento (design.md, `toggleTodayOrToast`): llama a `HabitStore.toggleToday()`, ignora `HabitAlreadyCompletedException` y, con `HabitStorageException`, muestra en `toastProvider` el aviso de `Content System` §7.9. `BuildingBadgeLayer` pasa a llamarla (`onToggle: enabled ? () => toggleTodayOrToast(ref) : null`) y se borra `_toggle`; el cálculo de `checked` y `enabled` no se toca acá (lo cambia T9). `habit_toggle.dart` es lógica, no un widget: importa `flutter_riverpod`, `habit_providers.dart`, `habit_exceptions.dart` y `toast_provider.dart`, y no `material_ui` ni `ds_ui`.

Test nuevo: `test/ui/habit_toggle_test.dart`, grupo `toggleTodayOrToast`. Cada caso crea un `ProviderContainer.test()` con overrides de `habitRepositoryProvider` (`FakeHabitRepository`), `initialHabitProvider` y `clockProvider` fijo (un mediodía de una fecha fija), y monta dentro de `UncontrolledProviderScope` un `Consumer` cuyo `builder` guarda `ref` en una variable del test y devuelve `SizedBox.shrink()`. El test hace `await toggleTodayOrToast(ref)` y después `await tester.pump()`. Hábitos armados con `Habit.restore` y fechas relativas al día fijo, como en `building_badge_layer_test.dart`. Rojo: el test no compila porque `habit_toggle.dart` no existe. `test/ui/building_badge_layer_test.dart` no se toca.

**Criterios de aceptación (trazados desde requirements.md):**

- 5.1 — hábito con 2 días anteriores y hoy sin cumplir: después de la llamada, el hábito de `habitStoreProvider` tiene hoy cumplido (3 días), `repo.saved` es ese hábito y `toastProvider` sigue en `null`.
- 5.2 — hábito con hoy cumplido: después de la llamada, hoy ya no está cumplido, `repo.saved` es ese hábito y `toastProvider` sigue en `null`.
- 5.6 — con `repo.failNext = true` y hoy sin cumplir: la llamada termina sin lanzar, el hábito vuelve a ser el de antes (`same(before)`) y `toastProvider` tiene título "No pudimos guardar los cambios." y descripción "Probá de nuevo en un rato." (literales en el test).
- Hábito con 7 días cumplidos antes de hoy (el caso del toque que cruzó la medianoche: `toggleToday` lanza `HabitAlreadyCompletedException`): la llamada termina sin lanzar, el hábito sigue siendo `same(h)`, `repo.saveCount == 0` y `toastProvider` sigue en `null`.
- Diseño — `building_badge_layer.dart` ya no tiene `_toggle` ni importa `habit_exceptions.dart` ni `toast_provider.dart`, y `habit_toggle.dart` no importa `material_ui` ni `ds_ui` (búsqueda, sin test); todos los tests de `building_badge_layer_test.dart` (incluidos los grupos `checkbox` y `save error`) y de `city_app_test.dart` pasan sin cambios; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-22 — `toggleTodayOrToast` es una función de nivel superior con el cuerpo de `_toggle` copiado tal cual: `toggleToday()`, `HabitAlreadyCompletedException` se ignora y `HabitStorageException` muestra el aviso de §7.9 en `toastProvider`. Imports: `flutter_riverpod`, `habit_exceptions.dart`, `habit_providers.dart` y `toast_provider.dart`; sin `material_ui` ni `ds_ui`. `BuildingBadgeLayer` la llama con `onToggle: enabled ? () => toggleTodayOrToast(ref) : null`; se borró `_toggle` y los imports de `habit_exceptions.dart` y `toast_provider.dart` (pasa a importar `habit_toggle.dart`). `checked` y `enabled` quedan como estaban (T9).
- 2026-12-22 — Test: grupo `toggleTodayOrToast` con 4 casos (5.1 cumple hoy; 5.2 deshace hoy; 5.6 guardado que falla; hábito terminado con 7 días antes de hoy). Cada caso arma su `ProviderContainer.test()` con `FakeHabitRepository`, `initialHabitProvider` y `clockProvider` fijo en 2020-12-15 a las 12, y toma el `ref` de un `Consumer` montado en `UncontrolledProviderScope`. Usa `import 'package:flutter/widgets.dart'` para `SizedBox`, porque el test no necesita `material_ui`.
- 2026-12-22 — Rojo confirmado: el test no compilaba porque `habit_toggle.dart` no existía (`Method not found: 'toggleTodayOrToast'`).
- 2026-12-22 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico por hash): no mostrar el aviso con `HabitStorageException` hace fallar 5.6; dejar pasar `HabitAlreadyCompletedException` (`rethrow`) hace fallar el caso del hábito terminado; cambiar la descripción del aviso hace fallar 5.6.
- 2026-12-22 — `building_badge_layer.dart` ya no tiene `_toggle` ni importa `habit_exceptions.dart` ni `toast_provider.dart`, y `habit_toggle.dart` no importa `material_ui` ni `ds_ui` (búsqueda). `building_badge_layer_test.dart` y `city_app_test.dart` sin cambios (`git diff` vacío) y pasan.

**Outcome:**

Hecho. `lib/ui/habit_toggle.dart` con `toggleTodayOrToast`; `BuildingBadgeLayer` la usa en lugar de `_toggle`. 4 tests en `test/ui/habit_toggle_test.dart` (grupo `toggleTodayOrToast`). `flutter analyze` sin issues; 803 tests pasan.

## T9 — `BuildingBadgeLayer`: `checked` y `toggleEnabled` desde `habitDetailProvider`

**Requisitos:** 5.4 (soporte: el badge lee la misma fuente que la tarjeta; la sincronía de las dos casillas en la app completa se prueba en T23)
**Depende de:** T3, T8

**Descripción:**

`BuildingBadgeLayer.build` deja de calcular `completedToday`, `checked` y `enabled` y los toma de `habitDetailProvider` (design.md, `BuildingBadgeLayer`): `checked: detail.checked`, `onToggle: detail.toggleEnabled ? () => toggleTodayOrToast(ref) : null`. Sigue observando `habitStoreProvider` para la parcela y `name`; si el hábito o el detalle son `null`, devuelve `SizedBox.shrink()` como hoy. Deja de observar `todayProvider` (el cambio de día le llega por `habitDetailProvider`). Se actualiza el comentario de la clase: las reglas de la casilla ya no están acá, vienen de `HabitDetail`. Lo que se ve no cambia.

Test: en `test/ui/building_badge_layer_test.dart`, grupo nuevo `detail source`. Cada caso crea su `ProviderContainer.test()` con overrides de `habitRepositoryProvider` (`FakeHabitRepository`), `initialHabitProvider`, `clockProvider` fijo (2020-12-15 a las 10, como `pumpWith`) y `habitDetailProvider.overrideWithValue(HabitDetail.of(otroHábito, CalendarDate(2020, 12, 15)))`, y lo monta con `pumpLayer`. El hábito guardado se arma con `habitWith` y `december`; el del detalle, con `Habit.restore` con el nombre `'Otro hábito'` y las mismas fechas que pida el caso. Así el detalle publicado contradice a propósito lo que se calcularía del hábito guardado. Rojo: el test compila (T3 ya creó `habitDetailProvider`) y falla porque la capa todavía calcula desde el hábito.

**Criterios de aceptación (trazados desde requirements.md):**

- 5.4 (soporte) — hábito guardado sin días y detalle de un hábito con 7 días cumplidos otro día (`december(1, 7)`): el badge sale con `checked` verdadero y `onToggle == null`.
- 5.4 (soporte) — al revés: hábito guardado con 7 días cumplidos otro día y detalle de un hábito sin días: el badge sale con `checked` falso y `onToggle != null`.
- En los dos casos el `name` del badge es el del hábito de `habitStoreProvider` (`'Leer 20 minutos'`), no el del detalle.
- Diseño — `building_badge_layer.dart` no llama a `isCompletedOn` ni a `isCompleted` y no importa `today_provider.dart` (búsqueda, sin test); los tests previos de `building_badge_layer_test.dart` (incluidos `checkbox`, `save error` y los de medianoche) y de `city_app_test.dart` (grupos `building badge`, `day change on resume` y `checkbox flow`) pasan sin cambios; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-22 — `BuildingBadgeLayer.build` observa `habitStoreProvider` (parcela y `name`) y `habitDetailProvider`; si cualquiera de los dos es `null` devuelve `SizedBox.shrink()`. Pasa `checked: detail.checked` y `onToggle: detail.toggleEnabled ? () => toggleTodayOrToast(ref) : null`. Se borró el cálculo de `completedToday`, `checked` y `enabled` y el import de `today_provider.dart` (pasa a importar `habit_detail.dart`). El comentario de la clase dice que el nombre sale del hábito guardado y que la casilla sale de `habitDetailProvider`, con las reglas en `HabitDetail`.
- 2026-12-22 — Test: grupo `detail source` con 2 casos, con un helper `pumpWithDetail` local al grupo que arma el mismo `ProviderContainer.test()` que `pumpWith` más `habitDetailProvider.overrideWithValue(HabitDetail.of(otroHábito, 2020-12-15))`; el otro hábito se arma con `Habit.restore` y el nombre `'Otro hábito'`. Al archivo de test solo se le agregaron líneas (el import de `habit_detail.dart` y el grupo); `city_app_test.dart` sin cambios.
- 2026-12-22 — Rojo confirmado: el test compilaba y los dos casos fallaban en `checked` (esperado `true`, fue `false`; y al revés), porque la capa todavía calculaba desde el hábito guardado.
- 2026-12-22 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico por hash): volver al cálculo local correcto (`isCompletedOn(today) || isCompleted` y `!isCompleted || isCompletedOn(today)`) hace fallar solo los 2 casos de `detail source` (los previos pasan, como se esperaba); tomar el nombre del detalle (`detail.name`) hace fallar los 2 casos; una mutación más burda (`checked: habit.isCompleted`) hace fallar además los grupos previos.
- 2026-12-22 — `building_badge_layer.dart` no llama a `isCompletedOn` ni a `isCompleted` y no importa `today_provider.dart` (búsqueda sin resultados).

**Outcome:**

Hecho. `BuildingBadgeLayer` toma `checked` y `toggleEnabled` de `habitDetailProvider` y ya no observa `todayProvider`; el nombre sigue saliendo del hábito guardado. 2 tests nuevos en `test/ui/building_badge_layer_test.dart` (grupo `detail source`); los previos y los de `city_app_test.dart` pasan sin cambios. `flutter analyze` sin issues; 805 tests pasan.

## T25 — `checkTodayLabel`: la etiqueta del lector de la casilla, compartida por badge y tarjeta

**Requisitos:** 6.2 (soporte: la casilla de la tarjeta usa esta etiqueta en T13), 5.4 (soporte: badge y tarjeta se anuncian con el mismo texto porque sale de la misma función)
**Depende de:** T4 (crea `habit_detail_texts.dart`)

**Descripción:**

Agregar a `lib/ui/habit_detail_texts.dart` `String checkTodayLabel(String name)`, que arma "Cumplir «{name}» hoy" (design.md, Textos del detalle: "shared by the badge and the card … Replaces the literal in building_badge.dart"). El nombre se interpola tal cual, sin recortar ni cortar (el recorte lo hace `Habit`; el corte con "…" es solo visual, del `Text` del badge). Después, `BuildingBadge` deja el literal de `lib/ui/building_badge.dart:41` (`label: 'Cumplir «$name» hoy'`) y pasa a `label: checkTodayLabel(name)`, importando `habit_detail_texts.dart`; nada más cambia en el badge (lo que se ve y lo que se anuncia son iguales). El archivo de textos sigue siendo Dart puro. El texto ya está en uso en la app desde habit-checkbox, así que no depende de P1.

Test: en `test/ui/habit_detail_texts_test.dart`, grupo nuevo `checkTodayLabel`. Rojo: el test no compila porque `checkTodayLabel` no existe. El cambio de `BuildingBadge` es un refactor sobre tests en verde: no tiene test nuevo; lo cubren los del grupo `semantics` de `test/ui/building_badge_test.dart`, que conservan el literal `'Cumplir «Leer 20 minutos» hoy'` y no se tocan (así siguen comprobando el texto, no la función).

**Criterios de aceptación (trazados desde requirements.md):**

- 6.2 (soporte) — `checkTodayLabel('Leer 20 minutos') == 'Cumplir «Leer 20 minutos» hoy'`; `checkTodayLabel('Correr') == 'Cumplir «Correr» hoy'` (literales en el test).
- El nombre va tal cual — con un nombre de 60 caracteres (literal en el test), el resultado es `'Cumplir «' + nombre + '» hoy'` completo, sin "…".
- 5.4 (soporte) — `building_badge.dart` usa `checkTodayLabel(name)` y ya no contiene el literal "Cumplir" (búsqueda en `lib/`: el único "Cumplir" queda en `habit_detail_texts.dart`); todos los tests de `building_badge_test.dart` (incluido el grupo `semantics`), `building_badge_layer_test.dart` y `city_app_test.dart` pasan sin cambios.
- Diseño — `habit_detail_texts.dart` sigue sin importar `package:flutter/` ni `ds_ui` (búsqueda, sin test); los tests de T4–T6 siguen pasando; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-22 — Rojo confirmado: el test no compilaba (`Method not found: 'checkTodayLabel'`), como se predijo.
- 2026-12-22 — El nombre de 60 caracteres del test es `'Leer veinte minutos de un libro de historia antes de dormir.'`; el test comprueba además que mide 60, para que el caso no pierda sentido si alguien lo edita.
- 2026-12-22 — `BuildingBadge` importa `habit_detail_texts.dart` con ruta relativa, como el resto de `lib/ui/`. `test/ui/building_badge_test.dart` no se tocó (`git diff` vacío); su grupo `semantics` sigue comprobando el literal.
- 2026-12-22 — Prueba del test (mutaciones, revertidas y archivos verificados idénticos por hash): comillas rectas en vez de «» hacen fallar los 2 casos de `checkTodayLabel` y 4 de `semantics` del badge; cortar el nombre a 40 caracteres con "…" hace fallar solo el caso de 60 caracteres; que el badge pase `checkTodayLabel('Correr')` en vez del nombre hace fallar los 4 casos de `semantics`.
- 2026-12-22 — Búsquedas: el único "Cumplir" en `lib/` está en `habit_detail_texts.dart`; ese archivo no importa `package:flutter/` ni `ds_ui`.

**Outcome:**

Hecho. `checkTodayLabel(name)` arma "Cumplir «{name}» hoy" en `habit_detail_texts.dart` y `BuildingBadge` la usa en lugar del literal. 2 tests nuevos en `test/ui/habit_detail_texts_test.dart` (grupo `checkTodayLabel`); `building_badge_test.dart`, `building_badge_layer_test.dart` y `city_app_test.dart` pasan sin cambios. `flutter analyze` sin issues; 807 tests pasan.

## T10 — `HabitCard`: tarjeta, encabezado y motivo

**Requisitos:** 4.1, 4.2, 4.3
**Depende de:** T1, T4 (mismo archivo de textos), P1, P5

**Descripción:**

Crear `lib/ui/habit_card.dart` con `HabitCard({super.key, required HabitDetail detail, required VoidCallback? onToggle})` (design.md, `HabitCard`): `StatelessWidget` que no lee providers. En esta tarea monta la tarjeta de `ds_ui` (P5) y, adentro, el encabezado (`detail.name` y debajo `buildingTypeLabel`) y, si `detail.purpose` no está vacío, el motivo debajo del encabezado. El encabezado es un único widget de layout (por ejemplo, el `Column` con el nombre y "Edificio residencial") con la clave pública `HabitCard.headerKey` (`static const headerKey = ValueKey('habitCard.header')`); es solo una clave para ubicar el bloque en los tests, no un componente visual. Todo lo que T13 sume al encabezado (la casilla) va dentro de ese mismo widget con la clave, así su borde de abajo sigue siendo el borde de abajo de todo el encabezado; con motivo vacío no se agrega ningún widget en su lugar (ni `Text('')` ni separación). `onToggle` se recibe pero todavía no se usa (la casilla llega en T13). Agregar `const buildingTypeLabel = 'Edificio residencial'` a `habit_detail_texts.dart` (literal de requirements.md; ver P1). El chip, el porcentaje y la barra llegan en T11; el pie y el borde, en T12. Los estilos de texto y las separaciones son los que defina el DS para la tarjeta (P5); si la tarjeta de `ds_ui` recibe el título, el subtítulo o el cuerpo como propiedades en vez de hijos, se usan esas propiedades y se anota en el Decision log.

Test nuevo: `test/ui/habit_card_test.dart`, grupo `header and purpose`. Un helper `pumpCard(tester, detail)` monta `MaterialApp(theme: buildAppTheme(textTheme: testTextTheme), home: Align(alignment: Alignment.bottomCenter, child: Padding(EdgeInsets.all(DsSpacing.s16), child: HabitCard(detail: detail, onToggle: null))))` con la pantalla en 390×844 (`tester.view.physicalSize` y `devicePixelRatio = 1`, restaurados con `addTearDown`), **sin** `ProviderScope` (si `HabitCard` leyera un provider, el test fallaría). Otro helper local arma el detalle con `HabitDetail.of(Habit.restore(...), today)` con nombre `'Leer 20 minutos'`, el motivo que pida el caso, `ReminderTime(8, 0)` y `Plot` y `seed` fijos (como el helper de T1, sin importarlo de `habit_detail_test.dart`). Rojo: el test no compila porque `habit_card.dart` no existe.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.1 — se ven una vez `'Leer 20 minutos'` y `'Edificio residencial'` (literales en el test), y el borde de arriba de "Edificio residencial" está por debajo del borde de abajo del nombre (`tester.getRect`).
- 4.2 — con un motivo de 90 caracteres (literal en el test), `find.text` encuentra el texto completo, su borde de arriba está por debajo del borde de abajo del encabezado (`tester.getRect(find.byKey(HabitCard.headerKey)).bottom`) y su `RenderParagraph` tiene `didExceedMaxLines == false` (no se corta ni pone elipsis, aunque ocupe más de una línea en 358 de ancho).
- 4.3 — con motivo vacío, ningún `Text` dentro de la tarjeta (`find.descendant` sobre la tarjeta) tiene el texto vacío o solo espacios, y el motivo del caso con motivo (literal del test) no aparece (`findsNothing`); el chequeo no cuenta cuántos `Text` hay, así sigue valiendo cuando T11 y T12 agregan el chip, el porcentaje y el pie. Y no queda hueco: `alto(tarjeta con motivo) − alto(tarjeta sin motivo) == bottom(motivo) − bottom(encabezado)`, medidos con `tester.getRect`, donde `bottom(encabezado)` es `tester.getRect(find.byKey(HabitCard.headerKey)).bottom` (lo de abajo sube exactamente lo que ocupaban el motivo y su separación). Se mide desde el encabezado y no desde "Edificio residencial" para que la comparación siga valiendo cuando T13 agrega la casilla y el encabezado puede quedar más alto que el nombre más "Edificio residencial". Además, `find.byKey(HabitCard.headerKey)` encuentra un solo widget y contiene (`find.descendant`) al nombre y a "Edificio residencial".
- Diseño — la tarjeta es el widget de `ds_ui` (P5), sin `Container`, `DecoratedBox`, `Card` ni `BoxDecoration` hechos a mano para el fondo, el radio o el borde (búsqueda, sin test); `habit_card.dart` no importa `flutter_riverpod` ni ningún provider, y usa `buildingTypeLabel`, no el literal (lectura del código); `tester.takeException()` es `null`; los tests previos pasan; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-23 — La tarjeta es `DsCard` (pin del DS en `35a2c6a`). Recibe el encabezado como propiedades: el nombre va en `title` y "Edificio residencial" en `description`, y el DS les pone el estilo (18/24/700 `text.default` y 14/20/400 `text.muted`) y los apila sin separación. El motivo va en `child`, con el rol Cuerpo de la app (`AppTextStyles.body`, `text.default`), porque el DS no le pone estilo al contenido.
- 2026-12-23 — No se crea `HabitCard.headerKey`: el encabezado es la fila `Card.Header` de `DsCard`, y los tests lo ubican con `DsCard.headerKey`. La casilla de T13 irá en `leading`, dentro de esa misma fila, así las mediciones desde el encabezado siguen valiendo.
- 2026-12-23 — Con el detalle se adelanta el borde de estado de T12: `tone` es `success` si `detail.completedToday` y `neutral` si no (tests del grupo `style`, incluido el de 7 días sin hoy, borde neutral). El pie de T12 sigue esperando el `Meter` (T11).
- 2026-12-28 — **T27 y T28 reemplazan parte de esta tarea** (decisión del usuario: la tarjeta como la pantalla del diseño): "Edificio residencial" deja de ser la descripción (pasa a serlo el texto del día) y el motivo deja de mostrarse; los criterios 4.1–4.3 de acá los reemplazan los de T27. El borde de estado sigue igual.

**Outcome:**

Hecho. `lib/ui/habit_card.dart` con `DsCard` (`outlined`), nombre, "Edificio residencial" (`buildingTypeLabel` en `habit_detail_texts.dart`) y motivo, que no se dibuja si está vacío. 9 tests en `test/ui/habit_card_test.dart` (grupos `header and purpose` y `style`). `flutter analyze` sin issues; 816 tests pasan. La tarjeta todavía no se monta en la app (T19).

## T11 — `HabitCard`: chip de estado, porcentaje y barra

**Requisitos:** 4.4, 4.5, 4.6, 4.11
**Depende de:** T5 (`stageLabel` y `percentLabel`), T10 (y con ella P1 y P5), P4, P6

**Descripción:**

Agregar a `HabitCard`, debajo del motivo (o del encabezado, si el motivo está vacío), la fila del progreso: a la izquierda el chip de estado de `ds_ui` (P6) con el ícono Lucide `LucideIcons.building` y el texto `stageLabel(detail.stage)`, y a la derecha `percentLabel(detail.percent)`; debajo de la fila, el `Meter` de `ds_ui` (P4) con `detail.progress` (design.md, `HabitCard`, contenido; `context/design-system.md`, filas "Barra de progreso" y "Detalle del hábito"; orden y ubicación como en `sources/screenshots/Home - drawer desplegado@2x.png`: chip con el ícono de edificio a la izquierda, porcentaje alineado a la derecha, barra de todo el ancho debajo). El ícono es el mismo para los 8 estados. La separación entre el bloque de arriba y la fila del chip es una sola, la que defina el DS para la tarjeta (P5), y es la misma haya motivo o no: así se mantiene el criterio 4.3 de T10 (no queda hueco). Los estilos del chip, del porcentaje y de la barra son los de `ds_ui` y del DS; no se definen acá. Si el chip o el `Meter` de `ds_ui` reciben el ícono, el texto o el valor con otros nombres (por ejemplo, un `max` en vez de un valor de 0 a 1), se adaptan la llamada y las lecturas del test sin cambiar la intención de los criterios y se anota en el Decision log.

Test: en `test/ui/habit_card_test.dart`, grupo nuevo `stage, percent and meter`, con `pumpCard` de T10. El helper del detalle de T10 suma un parámetro para N fechas cumplidas **anteriores** a `today` (como el helper de T1), con el motivo que pida el caso. Los textos esperados van literales en el test. Rojo: el test compila (`HabitCard` existe desde T10 y las clases del chip y del `Meter` existen en `ds_ui` por P4 y P6) y falla porque la tarjeta todavía no tiene chip, porcentaje ni barra (`find.byType` del chip no encuentra nada).

**Criterios de aceptación (trazados desde requirements.md):**

- 4.4 — con N = 0, 3 y 6 días, hay un solo chip de estado de `ds_ui` y dentro de él (`find.descendant`) se ven "Parcela marcada", "Estructura" y "Techo y vidrios", respectivamente, y el ícono `LucideIcons.building`.
- 4.5 — con N = 0, 4 y 6 días, se ve una vez "0%", "57%" y "86%", respectivamente.
- 4.6 — el `Meter` de `ds_ui` recibe `N / 7` como valor para N = 0, 3 y 6 (`closeTo`; se lee la propiedad del widget), y es único en la tarjeta.
- 4.11 — con N = 7: el chip dice "Inaugurado" (con el mismo ícono), se ve "100%" y el `Meter` recibe 1.0.
- Ubicación (pantalla) — con `tester.getRect`: el borde izquierdo del porcentaje queda a la derecha del borde derecho del chip, y el centro vertical del porcentaje está dentro del alto del chip (misma fila); el borde derecho del porcentaje coincide con el borde derecho del `Meter`; el borde de arriba del `Meter` está por debajo de los bordes de abajo del chip y del porcentaje.
- Ubicación respecto del bloque de arriba — con motivo, el borde de arriba del chip está por debajo del borde de abajo del motivo; sin motivo, por debajo del borde de abajo del encabezado (`tester.getRect(find.byKey(HabitCard.headerKey)).bottom`, la clave de T10). Y la separación es la misma en los dos casos: `top(chip con motivo) − bottom(motivo) == top(chip sin motivo) − bottom(encabezado)`, con `bottom(encabezado)` medido igual. Se mide desde el encabezado y no desde "Edificio residencial" para que siga valiendo cuando T13 agrega la casilla dentro del encabezado y este puede quedar más alto que el nombre más "Edificio residencial".
- Diseño — el chip y la barra son los widgets de `ds_ui` (P6 y P4), sin `LinearProgressIndicator`, `Chip`, `Container`, `DecoratedBox` ni `BoxDecoration` hechos a mano (búsqueda, sin test); `habit_card.dart` usa `stageLabel`, `percentLabel` y `detail.progress`, sin literales de estados, porcentajes ni el 7 (lectura del código), y sigue sin importar `flutter_riverpod` ni ningún provider; los tests de T10 siguen pasando, incluida la comparación de altos de 4.3; `tester.takeException()` es `null`; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-27 — La barra es `DsMeter` de `ds_ui` (P4, pin del DS en `8feee55`) y es **un solo** widget para la fila y la barra: el chip va en `label` (`Meter.Label`, al inicio de la fila de arriba de la barra), el porcentaje es el valor (`showValue: true` y `valueText: percentLabel(detail.percent)`, `Meter.Value`, al final de la fila) y la barra se llena con `value: detail.progress`, `min: 0` y `max: 1` (el `max` por defecto de `DsMeter` es 100, así que se pasa el rango de 0 a 1 para que el valor sea `N / 7`, como piden 4.6 y 4.11). El estilo del porcentaje (14/20/400 `text.muted`), la separación `spacing.8` entre la fila y la barra, el riel `bg.muted`, el relleno `brand.default` (siempre el mismo, decisión del usuario del 2026-12-27) y el alto de `size.8` los pone el DS.
- 2026-12-27 — El chip es `DsBadge` (P6) con `icon: Icon(LucideIcons.building)` y `child: Text(stageLabel(detail.stage))`. `DsMeter` le da a la etiqueta todo el ancho de la columna `1fr` (un `Expanded`), y `DsBadge` se estira al ancho que recibe: sin más, el chip ocupaba toda la fila hasta el porcentaje. Se envuelve en `Align(alignment: AlignmentDirectional.centerStart)` (layout, no estilo) para que el chip tenga su propio ancho, como el `Badge` en línea dentro de `Meter.Label` en la web. Se avisa al DS: puede corresponder que `DsMeter` alinee la etiqueta al inicio.
- 2026-12-27 — `DsCard` tiene un solo `child`: el contenido pasa a ser un `Column` con el motivo (si no está vacío) y el `DsMeter`, separados `spacing.8`, la misma separación que el DS pone entre las partes de la tarjeta. Así el chip queda a `spacing.8` del motivo o, sin motivo, del encabezado (`DsCard.headerKey`; no existe `HabitCard.headerKey`, ver T10), y la comparación de altos de 4.3 (T10) sigue valiendo sin cambiarla.
- 2026-12-27 — El lector anuncia la barra como un solo nodo de `DsMeter`, con el nombre del estado como etiqueta y el porcentaje como valor ("Estructura", "43%"); el ícono y el texto repetido del valor quedan fuera, como los deja el DS.
- 2026-12-28 — **T27 y T28 reemplazan parte de esta tarea** (decisión del usuario): el chip sale de la etiqueta de `DsMeter` y pasa al `trailing` de `DsCard`, sin el ícono `building` (y sin el `Align`); `DsMeter` queda sin etiqueta, con el porcentaje y la barra como hasta ahora. Los criterios 4.4 (ícono y ubicación) y "Ubicación" de acá los reemplazan los de T27.
- 2026-12-27 — Tests (grupo `stage, percent and meter` de `test/ui/habit_card_test.dart`): chip, ícono y porcentaje se buscan dentro de `DsBadge` y de las partes de `DsMeter` (`labelKey`, `valueKey`, `trackKey`, `indicatorKey`); `value`, `min`, `max`, `showValue` y `valueText` se leen de `tester.widget<DsMeter>`. Además de los criterios, se prueba el aspecto del DS: relleno `brand.default` de 0 a 7 días, riel `bg.muted` y chip `brand.subtle`. Prueba del test (mutación revertida): sin el `Align`, falla la ubicación (el borde izquierdo del porcentaje queda pegado al borde derecho del chip).

**Outcome:**

- 2026-12-27 — Hecho. `HabitCard` muestra, debajo del motivo (o del encabezado), un `DsMeter` con el `DsBadge` del estado como etiqueta, el porcentaje como valor y la barra llena en `N / 7`. 8 tests nuevos en el grupo `stage, percent and meter`; los de T10, el borde y T13 siguen pasando sin cambios. `flutter analyze` sin issues; 863 tests pasan. La tarjeta todavía no se monta en el cajón (T19).

## T12 — `HabitCard`: pie con día y hora, y borde de estado

**Requisitos:** 4.7, 4.8, 4.9
**Depende de:** T2 (`completedToday`), T6 (`dayProgressLabel` y `reminderLabel`), T11 (y con ella T10, P1, P4, P5 y P6)

**Descripción:**

Agregar a `HabitCard`, debajo del `Meter` de T11 (último bloque de la tarjeta, design.md, `HabitCard`, contenido), el pie: a la izquierda `dayProgressLabel(detail.completedDays, completedToday: detail.completedToday)` y, a la derecha, el ícono Lucide `LucideIcons.bell` seguido de `reminderLabel(detail.reminder)` (el mismo ícono que ya usa `habit_form_sheet.dart` para la hora). El borde de la tarjeta es `success.default` si `detail.completedToday`; si no, el normal de la tarjeta del DS (design.md, `HabitCard`; `context/design-system.md`, "Lista de edificios … con borde `success.default` al cumplir"). El borde se pide a la tarjeta de `ds_ui` (P5) por su propiedad de estado, derivada solo de `detail.completedToday` (no de `detail.checked`: con 7 días cumplidos otro día la casilla está tildada pero hoy no se cumplió, y el borde es el normal); no se pinta a mano. La separación entre la barra y el pie y los estilos del pie son los que defina el DS para la tarjeta (P5). Si la tarjeta de `ds_ui` expresa el borde con otro nombre (por ejemplo, un color en vez de un estado), se pasa el token `success.default` de `ds_tokens`, se adaptan la llamada y la lectura del test sin cambiar la intención de los criterios y se anota en el Decision log. Si P5 no define un borde de estado que dé `success.default`, es un hueco del spec: se frena y se pregunta al usuario.

Test: en `test/ui/habit_card_test.dart`, grupo nuevo `footer and border`, con `pumpCard` de T10. El helper del detalle de T11 suma un parámetro opcional `includeToday` (por defecto `false`, así los casos de T10 y T11 no cambian; con `true`, una de las N fechas cumplidas es `today` y las otras N − 1 son anteriores, como el helper de T2) y otro para la hora del recordatorio (por defecto `ReminderTime(8, 0)`). Los textos esperados van literales en el test; el estado del borde se lee de la propiedad del widget de tarjeta de `ds_ui` (`tester.widget`). Rojo: el test compila (`HabitCard` existe desde T10 y la propiedad de estado de la tarjeta existe en `ds_ui` por P5) y falla porque la tarjeta todavía no tiene pie (`find.text('Día 3 de 7 · cumplido hoy')` no encuentra nada) y su borde sigue en el estado normal.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.7 — N = 3 con hoy entre las fechas: se ve una vez "Día 3 de 7 · cumplido hoy" y la tarjeta de `ds_ui` está en su estado de borde de cumplido (`success.default`). N = 7 con hoy entre las fechas: "Día 7 de 7 · cumplido hoy" y el mismo estado de borde.
- 4.8 — N = 3 sin hoy: se ve "Día 3 de 7 · pendiente hoy" y la tarjeta está en su estado de borde normal; N = 0: "Día 0 de 7 · pendiente hoy" y borde normal. N = 7, ninguna fecha es hoy: "Día 7 de 7 · pendiente hoy" y borde normal (el borde sigue a "cumplido hoy", no a la casilla tildada).
- 4.9 — con `ReminderTime(8, 0)` hay un solo `Icon` con `LucideIcons.bell` en la tarjeta y se ve "08:00"; con `ReminderTime(21, 30)`, "21:30". Ubicación, con `tester.getRect`: la campana y la hora están en la misma fila que el texto del día (sus centros verticales dentro del alto del texto del día); el borde izquierdo de la campana queda a la derecha del borde derecho del texto del día; el borde izquierdo de la hora queda a la derecha del borde derecho de la campana; el borde derecho de la hora coincide con el borde derecho del `Meter`, y el borde izquierdo del texto del día con el borde izquierdo del `Meter`.
- Orden — el borde de arriba del texto del día, de la campana y de la hora está por debajo del borde de abajo del `Meter` (el pie es lo último de la tarjeta).
- Diseño — el borde lo pone la tarjeta de `ds_ui` (P5), sin `Container`, `DecoratedBox`, `Border` ni `BoxDecoration` hechos a mano (búsqueda, sin test); `habit_card.dart` usa `dayProgressLabel`, `reminderLabel` y `detail.completedToday`, sin literales de "cumplido hoy", "pendiente hoy", el 7 ni la hora (lectura del código), y sigue sin importar `flutter_riverpod` ni ningún provider; los tests de T10 y T11 siguen pasando, incluida la comparación de altos de 4.3 y la separación del chip; `tester.takeException()` es `null`; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-27 — El borde ya estaba hecho desde T10: `DsCard` recibe `tone: success` si `detail.completedToday` y `neutral` si no. Los casos de borde del grupo nuevo pasaban antes de implementar; el rojo lo dio el pie.
- 2026-12-27 — Hueco del spec, resuelto por el usuario: el `footer` de `DsCard` solo define layout (`ds_card.contract.json`: "`.footer` sets only layout") y ni el DS ni `context/design-system.md` definían el estilo del pie. Decisión del usuario (2026-12-27, `decisions.md` y fila "Detalle del hábito"): día y hora en 14/20/400 `text.muted` (`AppTextStyles.body` con `context.ds.textMuted`) y campana Lucide `bell` de `size.16` en `text.subtle`, a `spacing.8` de la hora.
- 2026-12-27 — El pie va en el `footer` de `DsCard`, que lo pone `spacing.8` debajo del contenido dentro de un `Align` al final. Adentro, un `Row` con `spaceBetween` ocupa todo el ancho: el día al inicio y, al final, un `Row` con la campana y la hora. Así el día queda alineado con el borde izquierdo del `DsMeter` y la hora con el derecho.
- 2026-12-27 — El día va en un `Flexible` y la fila tiene `spacing.8` como separación mínima. Con la fuente de los tests (cada letra mide lo mismo que el tamaño de la fuente) "Día 3 de 7 · pendiente hoy" no entraba en 330 y la fila se desbordaba; también puede pasar en el teléfono con texto grande. Ahora el día pasa a dos líneas, y la campana y la hora mantienen su ancho. Con texto normal, `spaceBetween` decide la separación y los 8 no se notan.
- 2026-12-27 — Tests (grupo `footer and border` de `test/ui/habit_card_test.dart`): el helper del detalle suma `reminder` (por defecto `ReminderTime(8, 0)`); `includeToday` ya existía desde T13. El tono se lee de `tester.widget<DsCard>`. Además de los criterios, se comprueba que el día y la campana estén dentro de `DsCard.footerKey`, y el estilo decidido: tamaño, alto de línea, peso y color del día y de la hora, tamaño y color de la campana, y `spacing.8` entre la campana y la hora. Rojo confirmado: 6 tests fallan porque `find.text('Día 3 de 7 · cumplido hoy')`, la campana y la hora no encuentran nada.
- 2026-12-28 — **T27 y T28 reemplazan parte de esta tarea** (decisión del usuario): el pie deja de tener el día, la campana y la hora; el día pasa a la descripción de `DsCard` y el `footer` lleva el botón "Ver en el mapa" deshabilitado (T28). El estilo del pie decidido el 2026-12-27 queda reemplazado (`context/decisions.md`, 2026-12-28). El borde de estado sigue igual.
- 2026-12-27 — Prueba del test (mutaciones revertidas; `habit_card.dart` verificado idéntico por hash): `tone` derivado de `detail.checked` hace fallar el caso de 7 días sin hoy en `footer and border` (4.8) y en `style`; la campana cambiada por `clock` hace fallar 4 casos (4.9 en sus dos casos, el orden y el estilo); el pie en `trailing` (dentro del encabezado) hace fallar los 33 casos por desborde; el día y la hora en `text.default` hacen fallar solo el caso de estilo.

**Outcome:**

- 2026-12-27 — Hecho. `HabitCard` muestra el pie en el `footer` de `DsCard`, debajo del `DsMeter`: a la izquierda "Día N de 7 · cumplido hoy / pendiente hoy" (`dayProgressLabel`) y a la derecha la campana con la hora (`reminderLabel`), con el estilo que decidió el usuario. El borde de estado ya estaba hecho desde T10 y ahora tiene tests del grupo nuevo. 6 tests nuevos en el grupo `footer and border`; los de T10, T11 y T13 siguen pasando sin cambios. `flutter analyze` sin issues; 869 tests pasan. La tarjeta todavía no se monta en el cajón (T19).

## T13 — `HabitCard`: casilla, deshabilitada, semántica y zona táctil

**Requisitos:** 5.5, 6.2, 6.3 (la parte de la casilla; la de la fila del título es de T16), 5.1 / 5.2 (soporte: la casilla llama a `onToggle`; que eso tilde y destilde el hábito lo prueba T20)
**Depende de:** T2 (`checked` y `toggleEnabled`), T10 (`HabitCard`, `pumpCard` y el helper del detalle; y con ella P1 y P5), T25 (`checkTodayLabel`), P3

**Descripción:**

Agregar al encabezado de `HabitCard` la casilla grande de `ds_ui` (P3, `Checkbox` del DS; `context/design-system.md`, fila "Casilla grande de la tarjeta"), a la izquierda del nombre y de "Edificio residencial" (design.md, `HabitCard`, encabezado; `sources/screenshots/Home - drawer desplegado@2x.png`). Su valor es `detail.checked`; al tocarla llama a `onToggle`; con `onToggle: null` queda deshabilitada. Habilitada o no depende **solo** de `onToggle` (design.md: "null disables the checkbox"), no de `detail.toggleEnabled`: decidir el callback es de quien monta la tarjeta (T20, con la misma regla que el badge desde T9). `HabitCard` sigue sin estado: tocar la casilla no cambia su valor por sí sola; el valor nuevo llega con el próximo `detail`. La etiqueta para el lector es `checkTodayLabel(detail.name)` (T25), la misma función que usa `BuildingBadge`, nunca el literal.

Todo lo visual es de la casilla de `ds_ui`: tamaño, caja, check, colores, anillo de foco, aspecto deshabilitado y zona táctil; la separación entre la casilla y el nombre es la que defina el DS para la tarjeta (P5). La etiqueta se pasa por la propiedad de etiqueta que ofrezca la casilla de `ds_ui`; si no tiene, se envuelve la casilla en un `Semantics(label: checkTodayLabel(detail.name))` (metadato para el lector, no un componente visual), como hace `BuildingBadge`, y se anota en el Decision log. Si la casilla recibe el valor o el callback con otros nombres (por ejemplo `value`/`onChanged(bool)`), se adapta la llamada (`onChanged: onToggle == null ? null : (_) => onToggle()`, como `BuildingBadge`) y las lecturas del test sin cambiar la intención de los criterios, y se anota. Si la casilla de `ds_ui` no expone el estado deshabilitado, o su zona táctil mide menos de 44×44, es un hueco del spec: se frena y se pregunta al usuario; no se agrega `GestureDetector`, `InkWell`, `SizedBox`/`ConstrainedBox` para agrandarla, `Opacity` ni un `Checkbox` de Material a mano.

La casilla va **dentro** del widget del encabezado que tiene la clave `HabitCard.headerKey` (T10): por ejemplo, ese widget pasa a ser una fila con la casilla y, a su derecha, el `Column` con el nombre y "Edificio residencial", y la clave se mueve a la fila. Así el borde de abajo del widget con la clave sigue siendo el borde de abajo de todo el encabezado, aunque la casilla lo haga más alto que el nombre más "Edificio residencial", y la comparación de altos de 4.3 (T10) y la separación del chip (T11), que ya miden desde `find.byKey(HabitCard.headerKey)`, siguen valiendo sin tocar esos tests. La casilla no va fuera del widget con la clave (ni como hermano del encabezado dentro de la tarjeta).

Test: en `test/ui/habit_card_test.dart`, grupo nuevo `checkbox`. `pumpCard` de T10 suma un parámetro opcional `onToggle` (por defecto `null`, así los casos de T10–T12 no cambian). El helper del detalle usa los parámetros de N fechas cumplidas e `includeToday` de T11 y T12 (si T13 se hace antes, los agrega con los mismos valores por defecto). La casilla se busca con `find.descendant(of: find.byType(HabitCard), matching: find.byType(<casilla de ds_ui>))` (o su `Key`), no por su etiqueta; el valor y el callback se leen de sus propiedades (`tester.widget`). Los casos de semántica usan `tester.ensureSemantics()` con `handle.dispose()` al final y el filtro `!isMergedIntoParent`, como el grupo `semantics` de `building_badge_test.dart`. Etiquetas literales en el test (`'Cumplir «Leer 20 minutos» hoy'`). Rojo: el test compila (`HabitCard` existe desde T10, `checkTodayLabel` desde T25 y la clase de la casilla en `ds_ui` por P3) y falla porque la tarjeta todavía no tiene casilla (el `find.descendant` no encuentra nada).

**Criterios de aceptación (trazados desde requirements.md):**

- Valor — hay una sola casilla de `ds_ui` en la tarjeta. Su valor es `true` con N = 3 y hoy entre las fechas, `false` con N = 3 sin hoy y con N = 0, y `true` con N = 7 sin hoy (sigue a `detail.checked`).
- Ubicación — la casilla está dentro del encabezado: `find.descendant(of: find.byKey(HabitCard.headerKey), matching: <la casilla>)` la encuentra una vez, y `find.byKey(HabitCard.headerKey)` sigue encontrando un solo widget que contiene al nombre y a "Edificio residencial". Con `tester.getRect`: el rect de la casilla queda dentro del rect del encabezado (su borde de arriba no está por encima del borde de arriba del encabezado y su borde de abajo no está por debajo del borde de abajo del encabezado); el borde derecho de la casilla queda a la izquierda de los bordes izquierdos del nombre y de "Edificio residencial"; y la casilla comparte fila con el nombre: su borde de arriba está por encima del borde de abajo del nombre y su borde de abajo, por debajo del borde de arriba del nombre.
- 5.1 / 5.2 (soporte) — con `onToggle` que cuenta llamadas y N = 3 sin hoy: `await tester.tap(casilla)` y `await tester.pump()` lo llaman una vez; otro toque, dos. El valor de la casilla sigue en `false` después de los toques (la tarjeta no cambia sola). Lo mismo con N = 3 y hoy (valor `true`, sigue en `true`).
- 5.5 — detalle de N = 7 sin hoy (`checked` verdadero, `toggleEnabled` falso) y `onToggle: null`: la casilla tiene valor `true` y su callback es `null` (deshabilitada según `ds_ui`); `await tester.tap(casilla, warnIfMissed: false)` y `await tester.pump()` no lanzan (`tester.takeException()` es `null`) y el valor sigue en `true`.
- Habilitada depende solo de `onToggle` — con N = 3 sin hoy (`toggleEnabled` verdadero) y `onToggle: null`, la casilla está deshabilitada; con N = 7 sin hoy (`toggleEnabled` falso) y un `onToggle`, está habilitada y el toque lo llama.
- 6.2 — habilitada, con N = 3 sin hoy y con hoy: `tester.getSemantics` de la casilla cumple `isSemantics(label: 'Cumplir «Leer 20 minutos» hoy', hasCheckedState: true, isChecked: false/true, hasEnabledState: true, isEnabled: true, hasTapAction: true)`. En el caso de 5.5: `isChecked: true, isEnabled: false, hasTapAction: false`. Entre los nodos que ve el lector dentro de la tarjeta hay uno solo con esa etiqueta y uno solo con acción `tap`, y es el mismo nodo (la tarjeta no agrega otro punto de toque). `tester.semantics.tap(find.semantics.byLabel('Cumplir «Leer 20 minutos» hoy'))` y `await tester.pump()` llaman a `onToggle` una vez.
- 6.3 — habilitada: el `rect` del nodo de semántica de la casilla mide al menos `DsSize.s44` de ancho y de alto, y `meetsGuideline(iOSTapTargetGuideline)` pasa (sin la guía de Android de 48×48: decisión del usuario, 2026-12-23, Decision log).
- Diseño — la casilla es la de `ds_ui` (P3), sin `Checkbox` de Material, `GestureDetector`, `InkWell`, `Opacity`, `Container`, `DecoratedBox`, `BoxDecoration` ni cajas que la agranden hechos a mano (búsqueda, sin test); `habit_card.dart` usa `checkTodayLabel(detail.name)` sin el literal "Cumplir", no lee `detail.toggleEnabled` y sigue sin importar `flutter_riverpod` ni ningún provider (lectura del código); los tests de T10, y de T11 y T12 si ya están hechas, siguen pasando sin modificar sus criterios, incluidas la comparación de altos de 4.3 (T10) y la separación del chip con motivo y sin él (T11), que miden desde `HabitCard.headerKey`; los de `building_badge_test.dart` pasan; `tester.takeException()` es `null`; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-23 — La casilla es `DsCheckbox` de `ds_ui` (P3), con `size: DsCheckboxSize.lg` (la "casilla grande": caja de `size.44`, borde de 2, radio 12, check de 28). Firma real: `value` y `onChanged(bool)`; se adapta como en `BuildingBadge`: `value: detail.checked`, `onChanged: onToggle == null ? null : (_) => onToggle()`. Los tests leen `value`, `onChanged` y `size` con `tester.widget<DsCheckbox>` y tocan la caja por `DsCheckbox.boxKey`.
- 2026-12-23 — Va en `leading` de `DsCard`: la fila `Card.Header` (`DsCard.headerKey`, ver Decision log de T10, no existe `HabitCard.headerKey`), a la izquierda del título y la descripción, con la separación `spacing.16` del DS. Los tests de ubicación usan `DsCard.headerKey`.
- 2026-12-23 — `DsCheckbox` no tiene propiedad de etiqueta (README de `ds_ui`: la etiqueta es de la app). Se envuelve en `MergeSemantics(child: Semantics(label: checkTodayLabel(detail.name), child: DsCheckbox(…)))`, metadato para el lector, no componente visual. El `MergeSemantics` hace falta: con solo `Semantics` la etiqueta no queda en el nodo de la casilla (el nodo de `DsCheckbox` es su propio límite de semántica) y fallan los casos de 6.2; se probó y se revirtió.
- 2026-12-23 — **Hueco del spec (6.3):** la zona táctil es la caja de `DsCheckbox` `lg`, 44×44. Cumple el requisito 6.3 (al menos 44×44) y `iOSTapTargetGuideline`, pero `androidTapTargetGuideline` pide 48×48 y falla ("expected tap target size of at least Size(48.0, 48.0), but found Size(44.0, 44.0)"). La tarea prohíbe agrandarla a mano, y `DsCheckbox` no tiene tamaño más grande. Se frena y se pregunta al usuario: quitar la guía de Android del criterio (como en T7 de building-state-0, `docs/specs/2026-12-10-building-state-0/tasks.md`, 2026-12-11, donde eligió `iOSTapTargetGuideline` y 44×44) o pedir al DS una zona táctil de 48. Mientras tanto, el chequeo de Android queda en un test con `skip: true` en `habit_card_test.dart`.
- 2026-12-23 — **Decisión del usuario:** la zona táctil queda en 44×44, la caja de `DsCheckbox` `lg`. Se quita `androidTapTargetGuideline` del criterio 6.3 de esta tarea, como en T7 de building-state-0, y se borra el test saltado.

**Outcome:**

- 2026-12-23 — Hecho. `HabitCard` muestra `DsCheckbox` `lg` en el encabezado, con valor `detail.checked`, deshabilitada con `onToggle: null`, anunciada como casilla con "Cumplir «{hábito}» hoy" y su estado, y un solo nodo con la etiqueta y el toque. Grupo `checkbox` de `test/ui/habit_card_test.dart`: 10 tests que pasan (el de Android 48×48 se borró por decisión del usuario). Los de T10 y `building_badge_test.dart` siguen pasando sin cambios. La tarjeta todavía no se monta (T19) ni recibe `onToggle` (T20).

## T14 — `HabitDrawer` plegado: grab handle, título y conteo

**Requisitos:** 1.2 (1.1 y 1.3 —cuándo aparece el cajón en la pantalla— son de T15, que lo monta en `BottomPanel`)
**Depende de:** T3 (`habitDetailProvider`), T4 (`drawerTitle` y `buildingCountLabel`), P1, P2

**Descripción:**

Crear `lib/ui/habit_drawer.dart` con `HabitDrawer` (`ConsumerWidget`, `const HabitDrawer({super.key})`; design.md, `HabitDrawer`). En esta tarea solo existe el estado plegado: observa (`ref.watch`) `habitDetailProvider` y monta el `Drawer` de `ds_ui` (P2) con su grab handle y, debajo, la fila del título: `drawerTitle` a la izquierda y `buildingCountLabel(1)` a la derecha, en la misma fila (como `sources/screenshots/Home - drawer plegado@2x.png`; el conteo es 1 cuando hay detalle, design.md). Si el detalle es `null` devuelve `SizedBox.shrink()`, como `BuildingBadgeLayer`: quien decide mostrar el cajón es `BottomPanel` (T15), pero `HabitDrawer` lee un provider que puede ser `null` y no tiene qué dibujar sin él. Todavía no observa `habitDrawerProvider` ni `reduceMotionProvider`, no responde a toques ni arrastres y no agrega semántica propia (llegan en T16, T17 y T21); el botón y la tarjeta llegan en T18 y T19.

El grab handle es el del `Drawer` de `ds_ui`; no se reutiliza ni se copia `_GrabHandle` de `habit_form_sheet.dart` (ese es de la ventana del formulario, armada a mano y pendiente de pasar al `Drawer`; `context/design-system.md`, "Adopción de ds_ui"). Los estilos del título y del conteo, los paddings y la separación entre el grab handle y la fila son los que defina el `Drawer` del DS (`Drawer.Title` para el título, `context/design-system.md`, Tipografía); no se definen acá. Si el `Drawer` de `ds_ui` recibe el título, el conteo o el grab handle como propiedades en vez de hijos, se usan esas propiedades, se adaptan las lecturas del test sin cambiar la intención de los criterios y se anota en el Decision log. Si el `Drawer` de `ds_ui` no tiene un lugar para un texto a la derecha del título (el conteo), es un hueco del spec: se frena y se pregunta al usuario; no se arma la fila a mano por fuera del `Drawer`.

Test nuevo: `test/ui/habit_drawer_test.dart`, grupo `collapsed`. Un helper `pumpDrawer(tester, container)` monta, como `pumpPanel` de `bottom_panel_test.dart`, `UncontrolledProviderScope(container: container, child: MaterialApp(theme: buildAppTheme(textTheme: testTextTheme), home: const Align(alignment: Alignment.bottomCenter, child: HabitDrawer())))` con la pantalla en 390×844 (`tester.view.physicalSize` y `devicePixelRatio = 1`, restaurados con `addTearDown`) y hace `await tester.pump()`. Cada caso crea su `ProviderContainer.test()` con overrides de `habitRepositoryProvider` (`FakeHabitRepository`), `clockProvider` fijo (2020-12-15 a las 10, como `pumpWith` de `building_badge_layer_test.dart`) y, en los casos con hábito, `initialHabitProvider` con un `Habit.restore` de nombre `'Leer 20 minutos'`, `ReminderTime(8, 0)` y `Plot` y `seed` fijos (helper local del test). El grab handle se busca por el tipo o la `Key` que exponga el `Drawer` de `ds_ui` (P2). Rojo: el test no compila porque `habit_drawer.dart` no existe.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.2 — con hábito: hay un solo `Drawer` de `ds_ui` y, dentro de él (`find.descendant`), se ven una vez el grab handle, "Ver mis edificios" y "1 edificio" (literales en el test).
- 1.2 (ubicación, con `tester.getRect`) — el borde de abajo del grab handle está por encima de los bordes de arriba del título y del conteo; el centro vertical del conteo está dentro del alto del título (misma fila); el borde izquierdo del conteo queda a la derecha del borde derecho del título; y el borde derecho del conteo queda a la derecha del centro horizontal de la pantalla (195), con el borde izquierdo del título a la izquierda de ese centro (título a la izquierda y conteo a la derecha, como la pantalla).
- 1.2 (plegado) — con hábito, no hay `HabitCard`, ni `DsButton`, ni texto "Construir nuevo hábito" (`findsNothing`); estos chequeos quedan como guardas del estado plegado para T18 y T19.
- Sin hábito (sin override de `initialHabitProvider`): no hay `Drawer` de `ds_ui` ni se ven "Ver mis edificios" ni ningún texto de conteo (`find.textContaining('edificio')` no encuentra nada), y `tester.getSize(find.byType(HabitDrawer))` es `Size.zero`.
- Diseño — el cajón y el grab handle son del `Drawer` de `ds_ui` (P2), sin `Container`, `DecoratedBox`, `BoxDecoration`, `BottomSheet` ni `_GrabHandle` hechos a mano o copiados (búsqueda, sin test); `habit_drawer.dart` usa `drawerTitle` y `buildingCountLabel(1)`, sin los literales "Ver mis edificios" ni "edificio" (lectura del código), y no importa `habit_form_sheet.dart`; `tester.takeException()` es `null`; los tests previos pasan; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-23 — El cajón es `DsDrawer` de `ds_ui` (pin `a714dc6`): `showGrabber: true` para el grab handle (`Drawer.Grabber`), `title: Text(drawerTitle)` (`Drawer.Title`) y el conteo en `trailing: Text(buildingCountLabel(1))` (`Drawer.Header`), a la derecha del título y centrado con él. El grab handle se busca con `DsDrawer.grabberKey`. Los nombres son los del DS; la intención de los criterios no cambia.
- 2026-12-23 — `trailing` no recibe estilo de texto del DS (su comentario dice "give it one"): el conteo usa el estilo de `Drawer.Description`, rol Cuerpo (`AppTextStyles.body`, 14/20/400) en `text.muted`, como "4 edificios" en gris de `Home - drawer plegado@2x.png`.
- 2026-12-23 — Test: grupo `collapsed` con 4 casos en `test/ui/habit_drawer_test.dart` (grab handle, título y conteo; ubicación; sin tarjeta ni botón plegado; sin hábito no dibuja nada). `drawerContainer` arma el contenedor con `FakeHabitRepository`, `clockProvider` fijo en 2020-12-15 a las 10 y el hábito opcional.
- 2026-12-23 — Rojo confirmado: el test no compilaba (`Undefined name 'HabitDrawer'`).
- 2026-12-23 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico): `showGrabber: false` hace fallar los casos del grab handle y de la ubicación; pasar el conteo como `description` en vez de `trailing` hace fallar la ubicación (el conteo queda debajo del título).
- 2026-12-23 — `habit_drawer.dart` no tiene `Container`, `DecoratedBox`, `BoxDecoration`, `BottomSheet` ni `_GrabHandle`, usa `drawerTitle` y `buildingCountLabel(1)` sin los literales y no importa `habit_form_sheet.dart` (búsqueda).

**Outcome:**

Hecho. `lib/ui/habit_drawer.dart` con `HabitDrawer`: `DsDrawer` con grab handle, "Ver mis edificios" y "1 edificio" a la derecha; sin detalle, `SizedBox.shrink()`. 4 tests en `test/ui/habit_drawer_test.dart` (grupo `collapsed`). `flutter analyze` sin issues; 820 tests pasan.

## T15 — `BottomPanel`: el cajón aparece con el hábito

**Requisitos:** 1.1, 1.3, 1.5 (soporte: la regla "arranca plegado" la prueba T7; acá se comprueba que `BottomPanel` no la rompe)
**Depende de:** T7 (`habitDrawerProvider`, para el caso de 1.5), T14 (`HabitDrawer` plegado), P1, P2

**Descripción:**

`BottomPanel.build` devuelve `const HabitDrawer()` en lugar de `const SizedBox.shrink()` cuando `habitStoreProvider` no es `null`; sin hábito no cambia nada (tarjeta de parcela, o velo y formulario; design.md, `BottomPanel`). El cajón va solo, sin velo, sin `Material` y sin `Align` propios: `BottomPanel` ya está alineado abajo en el `Stack` de `CityApp` (design.md, Interfaz). `BottomPanel` no observa `habitDrawerProvider` ni `habitDetailProvider`: plegado o desplegado lo decide `HabitDrawer` (T16). Se actualiza el comentario de la clase ("nothing once the habit exists" pasa a decir que muestra el cajón del hábito). No hay piezas de `ds_ui` nuevas acá: el cajón ya lo arma T14 con el `Drawer` de `ds_ui` (P2).

Test: en `test/ui/bottom_panel_test.dart`, con `pumpPanel` tal como está. Como `HabitDrawer` observa `habitDetailProvider` (que lee `todayProvider`), los casos con hábito suman el override `clockProvider.overrideWithValue(() => DateTime(2020, 12, 15, 10))` (como `pumpWith` de `building_badge_layer_test.dart` y T14), para no depender de la fecha real. Cambios:

- `8.2 / 6.8: with a saved habit nothing shows` pasa a llamarse `1.2 / 1.5: with a saved habit the collapsed drawer shows`: conserva sus tres `findsNothing` y agrega los chequeos del criterio 1.5 de abajo.
- `6.5 / 6.8: creating the habit removes the form` pasa a llamarse `1.3: creating the habit swaps the form for the collapsed drawer`: conserva sus `findsNothing` y agrega los chequeos del criterio 1.3.
- Grupo nuevo `habit drawer` con el caso de 1.1.
- `1.1: no veil with a saved habit` (grupo `style`) suma el override del reloj y no cambia sus chequeos.

Los textos esperados van literales en el test. Rojo: el test compila (`HabitDrawer` existe desde T14 y `habitDrawerProvider` desde T7) y los casos de 1.3 y 1.5 fallan porque `BottomPanel` devuelve `SizedBox.shrink()` (`find.byType(HabitDrawer)` no encuentra nada). El caso de 1.1 pasa desde el principio: es la guarda de que el cambio no toca el camino sin hábito.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — sin hábito, en los tres estados de hoy (sin parcela; parcela elegida con `select(const Plot(4, 7))`; parcela confirmada con `confirm()`): no hay `HabitDrawer` ni se ve "Ver mis edificios" (`findsNothing`), y se ve lo de hoy: `PlotCard` en los dos primeros y `HabitFormSheet` en el tercero. Los demás tests del archivo (bienvenida, parcela elegida, formulario y velo) pasan sin cambios en sus chequeos.
- 1.3 — con la parcela confirmada y el formulario a la vista, después de `await habitStoreProvider.notifier.create(...)` y `await tester.pump()`: no hay `HabitFormSheet`, `PlotCard` ni velo (`bgBackdrop`); hay un solo `HabitDrawer` y dentro de él (`find.descendant`) se ven "Ver mis edificios" y "1 edificio"; y está plegado: no hay `HabitCard` ni texto "Construir nuevo hábito" (`findsNothing`).
- 1.5 (soporte) — un contenedor A con el hábito guardado queda en `habitDrawerProvider == true` con `expand()` (sin montarlo); después se monta `BottomPanel` con un contenedor B nuevo con el mismo `initialHabitProvider` (equivalente a reabrir la app): `B.read(habitDrawerProvider)` es `false`, hay un solo `HabitDrawer` con "Ver mis edificios" y "1 edificio", y no hay `HabitCard` ni texto "Construir nuevo hábito". Los dos `findsNothing` quedan como guardas del estado plegado para cuando T18 y T19 agreguen el botón y la tarjeta.
- Ubicación — con hábito, el borde de abajo de `HabitDrawer` coincide con el borde de abajo de la pantalla (`tester.getRect`, contra `tester.view.physicalSize / tester.view.devicePixelRatio`, como el test del velo): `BottomPanel` no le agrega margen ni relleno abajo.
- Diseño — `bottom_panel.dart` importa `habit_drawer.dart`, no importa `habit_drawer_provider.dart` ni `habit_detail.dart` y no arma ningún contenedor, velo ni `Material` alrededor del cajón (lectura del código); `1.1: no veil with a saved habit` sigue pasando; `tester.takeException()` es `null` en los casos de 1.3 y 1.5; los tests de `city_app_test.dart` pasan (si alguno esperaba que con hábito no hubiera nada abajo, se actualiza para esperar el cajón y se anota en el Decision log); los tests previos pasan; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-23 — `BottomPanel` devuelve `const HabitDrawer()` cuando existe el hábito, sin velo, `Material` ni `Align` propios; no observa `habitDrawerProvider` ni `habitDetailProvider`. Se actualizó el comentario de la clase.
- 2026-12-23 — Test: los dos casos renombrados como pide la tarea (`1.2 / 1.5: with a saved habit the collapsed drawer shows`, con los contenedores A y B, y `1.3: creating the habit swaps the form for the collapsed drawer`, que suma el chequeo de que no queda velo), con un helper `expectCollapsedDrawer`; grupo nuevo `habit drawer` con el caso de 1.1 en los tres estados sin hábito; `1.1: no veil with a saved habit` suma el reloj fijo (`_clock`) sin cambiar sus chequeos. El chequeo de ubicación (borde de abajo del cajón en el borde de la pantalla) va en el caso de 1.2 / 1.5.
- 2026-12-23 — Rojo confirmado: fallaban los casos de 1.3 y 1.5 (`find.byType(HabitDrawer)` no encontraba nada); el de 1.1 pasaba desde el principio, como guarda.
- 2026-12-23 — `city_app_test.dart` pasa sin cambios: ningún test esperaba que con hábito no hubiera nada abajo.

**Outcome:**

Hecho. `BottomPanel` muestra el cajón plegado cuando existe el hábito; sin hábito, lo de siempre. 1 test nuevo (grupo `habit drawer`) y 2 casos ampliados en `test/ui/bottom_panel_test.dart`. `flutter analyze` sin issues; 821 tests pasan.

## T16 — `HabitDrawer`: tocar la fila del título; semántica y zona táctil

**Requisitos:** 2.1, 2.3, 6.1, 6.3 (la parte de la fila del título; la de la casilla es de T13), 1.5 (soporte: con el cajón ya conectado a `habitDrawerProvider`, un arranque nuevo lo muestra plegado)
**Depende de:** T4 (`drawerTitleSemantics`), T7 (`habitDrawerProvider`), T14 (`HabitDrawer` plegado), T18 (el contenido desplegado sigue a `habitDrawerProvider`), P1, P2

**Descripción:**

El toque de la fila del título es de la app (design.md, "Gesto y movimiento del cajón"; ADR 0024 del DS, regla 12). `HabitDrawer` ya observa `habitDrawerProvider` y le pasa a `DsDrawer` el contenido solo desplegado (T18). En esta tarea agrega, encima de la parte de arriba del `DsDrawer` (en un `Stack`), una banda táctil transparente: todo el ancho del cajón, desde su borde de arriba hasta el borde de abajo de la fila del encabezado (grab handle, título y conteo). El borde de abajo de la banda se toma del layout real (por ejemplo, el `RenderBox` del título con una `GlobalKey`; el encabezado de `DsDrawer` centra el conteo con el título), nunca de un número calculado a mano. La banda es un `Semantics(button: true, expanded: <provider>, label: drawerTitleSemantics(1))` con un `GestureDetector(onTap: () => ref.read(habitDrawerProvider.notifier).toggle())` (2.1, 2.3). El título y el conteo se pasan a `DsDrawer` dentro de `ExcludeSemantics`, para que el lector lea la fila una sola vez. La banda mide al menos `DsSize.s44` de alto y de ancho; si por el layout midiera menos, se agranda hasta `DsSize.s44` sin tapar el contenido desplegado. El contenido desplegado (botón y tarjeta) queda fuera de la banda: tocarlo no pliega el cajón.

La banda es un envoltorio de gesto y de semántica, no un componente: no se dibuja fondo, borde, sombra ni otra fila de encabezado (`DsDrawer` sigue dibujando la superficie, el grab handle, el título y el conteo). Sin detalle, `HabitDrawer` sigue devolviendo `SizedBox.shrink()` (T14).

Test: en `test/ui/habit_drawer_test.dart`, grupos nuevos `title row` y `semantics`, con `pumpDrawer` y el helper de hábito de T14, siempre con hábito. Desplegado o plegado se lee de `container.read(habitDrawerProvider)` y de si se ve el contenido desplegado (el `DsButton` de T18), porque `DsDrawer` no tiene estado propio. Los casos de semántica usan `tester.ensureSemantics()` con `handle.dispose()` al final, como `building_badge_test.dart`. Etiquetas y textos literales en el test. Rojo: el test compila y falla porque, después de `await tester.tap(find.text('Ver mis edificios'))`, `habitDrawerProvider` sigue en `false`.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 — plegado, `await tester.tap(find.text('Ver mis edificios'))` y `await tester.pumpAndSettle()`: `habitDrawerProvider` queda en `true` y se ve el `DsButton`. Lo mismo tocando `find.text('1 edificio')` y tocando el grab handle (`DsDrawer.grabberKey`) desde plegado (la banda cubre toda la fila).
- 2.3 — desplegado con un toque previo, tocar otra vez la fila deja `habitDrawerProvider` en `false` y el `DsButton` deja de verse. Con dos toques seguidos se vuelve al estado del principio, y la fila sigue visible y tocable desplegado.
- El contenido no pliega — desplegado, `await tester.tap(find.text('Construir nuevo hábito'), warnIfMissed: false)` deja `habitDrawerProvider` en `true` (la banda no cubre el contenido).
- 1.5 (soporte) — un contenedor A con el hábito queda en `habitDrawerProvider == true` con `expand()` (sin montarlo); se monta `HabitDrawer` con un contenedor B nuevo con el mismo `initialHabitProvider`: no se ve el `DsButton` y el nodo de la fila dice plegado (`isExpanded: false`).
- 6.1 — plegado: `tester.getSemantics(find.bySemanticsLabel('Ver mis edificios, 1 edificio'))` cumple `isSemantics(label: 'Ver mis edificios, 1 edificio', isButton: true, hasExpandedState: true, isExpanded: false, hasTapAction: true)`; desplegado, lo mismo con `isExpanded: true`. Entre los nodos que ve el lector (`!isMergedIntoParent`) hay uno solo con esa etiqueta y ninguno con la etiqueta `'Ver mis edificios'` ni `'1 edificio'` sueltas (el título y el conteo no se leen dos veces).
- 6.1 (activar con el lector) — `tester.semantics.tap(find.semantics.byLabel('Ver mis edificios, 1 edificio'))` y `await tester.pumpAndSettle()` despliegan el cajón (`habitDrawerProvider == true`); otra vez, lo pliegan.
- 6.3 (fila del título) — el `rect` del nodo de la fila mide al menos `DsSize.s44` de alto y de ancho, su ancho es el del cajón (`tester.getRect(find.byType(DsDrawer)).width`), su borde de abajo no está por encima del borde de abajo del título, y `meetsGuideline(iOSTapTargetGuideline)` pasa, plegado y desplegado (sin la guía de Android de 48×48: decisión del usuario, 2026-12-28, Decision log de T20; la casilla de la tarjeta mide 44×44, como en T13).
- Diseño — `habit_drawer.dart` usa `drawerTitleSemantics(1)` sin el literal y llama a `toggle()`, no a `expand()`/`collapse()`, desde la banda (lectura del código); la banda no pinta nada (sin `Container`, `ColoredBox`, `DecoratedBox` ni `BoxDecoration`) y su alto no es un literal (búsqueda, sin test); los tests de T14, T15 y T18 siguen pasando sin cambios en sus chequeos; `tester.takeException()` es `null`; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-23 — Spec cambiado por decisión del usuario: el toque, el arrastre y la animación del cajón son de la app, alrededor de `DsDrawer` (ADR 0024 del DS, regla 12; `context/decisions.md`, 2026-12-23). La tarea vuelve a quedar pendiente con la descripción y los criterios nuevos; reemplaza la nota anterior de "frenada" por el hueco de `DsDrawer`.
- 2026-12-23 — El usuario aprobó la banda táctil transparente superpuesta (en un `Stack`, medida del layout real, con el título y el conteo en `ExcludeSemantics`) tal como está escrita.
- 2026-12-23 — `HabitDrawer` pasa de `ConsumerWidget` a `ConsumerStatefulWidget`: la banda necesita medir el layout (dos `GlobalKey`, la del `Stack` y la del título) y recordar su alto. La interfaz pública no cambia (`const HabitDrawer({super.key})`).
- 2026-12-23 — La banda es un `Positioned` arriba del `Stack` con alto `_bandHeight`, medido en un `addPostFrameCallback` después de cada build: el borde de abajo del título (`localToGlobal` contra el `Stack`); si diera menos de `DsSize.s44`, se usa `DsSize.s44`. En el primer frame la banda todavía no existe (se dibuja desde el segundo); `pumpDrawer` ya hace un `pump()` extra. Es `Semantics(container, button, expanded, label: drawerTitleSemantics(1), onTap: toggle)` con un `GestureDetector(behavior: opaque, excludeFromSemantics: true, onTap: toggle)`; no pinta nada. El título y el conteo van en `ExcludeSemantics` dentro de `DsDrawer`.
- 2026-12-23 — Como `DsDrawer` no tiene estado propio, desplegado o plegado se lee de `habitDrawerProvider` y de si se ve el `DsButton` (T18), como dice la tarea.
- 2026-12-23 — Test: grupos `title row` (5 casos) y `semantics` (3 casos). En 2.3 la tarea pide que la fila "siga visible y tocable" desplegada: se comprueba que el título se ve y que el toque siguiente pliega; no con `.hitTestable()`, porque la banda está encima del texto a propósito y el hit test devuelve la banda.
- 2026-12-23 — Rojo confirmado: fallaban los casos de toque y semántica (`habitDrawerProvider` seguía en `false` y no había nodo con la etiqueta de la fila).
- 2026-12-23 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico): la banda llama a `expand()` en vez de `toggle()` → fallan 2.3 y 6.1 (activar con el lector); `MergeSemantics` en vez de `ExcludeSemantics` en el título → falla 6.1 (el título se lee aparte); alto de la banda a la mitad → fallan 6.3 y los toques del título y del conteo.

**Outcome:**

Hecho. Tocar la fila del título (grab handle, título o conteo) despliega y pliega el cajón; el lector la anuncia como un solo botón "Ver mis edificios, 1 edificio" con estado desplegado o plegado, de al menos 44×44 y del ancho del cajón. Tocar el contenido no lo pliega. 8 tests nuevos en `test/ui/habit_drawer_test.dart`. `flutter analyze` sin issues; 834 tests pasan.

## T17 — `HabitDrawer`: arrastrar para desplegar y plegar

**Requisitos:** 2.2, 2.4 (el mapa por encima del cajón mientras se arrastra, 2.8, es de T22)
**Depende de:** T7 (`expand()` y `collapse()`), T16 (`HabitDrawer` con la banda de la fila: el arrastre no se puede comer su toque), P1, P2

**Descripción:**

El arrastre es de la app (design.md, "Gesto y movimiento del cajón"). `HabitDrawer` envuelve todo el `DsDrawer` (con la banda de T16) en un `GestureDetector` con `onVerticalDragUpdate` y `onVerticalDragEnd`: suma el desplazamiento vertical del gesto y, al soltar, si es negativo (hacia arriba) llama a `ref.read(habitDrawerProvider.notifier).expand()` (2.2) y si es positivo (hacia abajo), a `collapse()` (2.4). Nunca `toggle()`: el sentido decide el estado, así un arrastre hacia abajo con el cajón plegado no lo despliega. No hay umbral propio: alcanza con el umbral de arrastre de Flutter, que ya separa un arrastre de un toque. El cajón no sigue al dedo durante el gesto; al soltar cambia al estado pedido (con la animación de T21). No se usa `DraggableScrollableSheet` (design.md: mide fracciones de la pantalla, contra 2.5, y lleva un estado propio).

Test: en `test/ui/habit_drawer_test.dart`, grupo nuevo `drag`, con `pumpDrawer` y el helper de hábito de T14, siempre con hábito. Cada arrastre es `await tester.drag(find.byKey(DsDrawer.grabberKey), const Offset(0, -200))` (hacia arriba) o `Offset(0, 200)` (hacia abajo), seguido de `await tester.pumpAndSettle()`; el arrastre hacia abajo desplegado se prueba también desde el título y desde el contenido (`find.text('Construir nuevo hábito')`). El estado se lee de `container.read(habitDrawerProvider)` y de si se ve el `DsButton`, como en T16; el cajón desplegado de partida se arma con `expand()` y `await tester.pumpAndSettle()`. Rojo: el test compila y falla porque, después de arrastrar hacia arriba, `habitDrawerProvider` sigue en `false`.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.2 — plegado, arrastrar el grab handle hacia arriba deja `habitDrawerProvider` en `true` y se ve el `DsButton`; la fila del título sigue visible.
- 2.4 — desplegado (por `expand()`), arrastrar hacia abajo desde el grab handle, desde el título o desde el botón deja `habitDrawerProvider` en `false`. Y desplegado con un arrastre hacia arriba (no por el provider), un arrastre hacia abajo lo pliega: ida y vuelta solo con arrastres.
- El sentido manda (no es `toggle()`) — plegado, arrastrar hacia abajo lo deja plegado; desplegado, arrastrar hacia arriba lo deja desplegado. Con un `container.listen` sobre `habitDrawerProvider` activo, ninguno de estos dos arrastres notifica.
- El arrastre no se come el toque — los criterios de toque de T16 siguen pasando sin cambios.
- Lector — después de desplegar arrastrando, el nodo de la fila (`find.bySemanticsLabel('Ver mis edificios, 1 edificio')`) dice `isExpanded: true`; después de plegar arrastrando, `isExpanded: false`.
- Diseño — `habit_drawer.dart` llama a `expand()` y `collapse()` desde el arrastre, y no a `toggle()`; no usa `DraggableScrollableSheet` ni umbrales de distancia o velocidad propios (lectura del código); los tests de T14–T16 y T18 siguen pasando sin cambios en sus chequeos; los de `bottom_panel_test.dart` (T15) pasan; `tester.takeException()` es `null`; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-23 — Spec cambiado por decisión del usuario: el toque, el arrastre y la animación del cajón son de la app, alrededor de `DsDrawer` (ADR 0024 del DS, regla 12; `context/decisions.md`, 2026-12-23). La tarea vuelve a quedar pendiente con la descripción y los criterios nuevos; reemplaza la nota anterior de "frenada" por el hueco de `DsDrawer`.
- 2026-12-23 — El usuario aprobó plegar arrastrando hacia abajo desde cualquier parte del cajón, también desde el botón y la tarjeta. Riesgo a futuro: si el contenido del cajón llega a desplazarse (scroll), el arrastre compite con el desplazamiento y hay que revisarlo.
- 2026-12-23 — Un `GestureDetector` con `onVerticalDragStart` (pone la distancia en 0), `onVerticalDragUpdate` (suma `primaryDelta`) y `onVerticalDragEnd` (negativo → `expand()`, positivo → `collapse()`) envuelve el `Stack` del cajón con la banda. Sin umbral propio ni `DraggableScrollableSheet`.
- 2026-12-23 — Test: grupo `drag` con 6 casos (2.2 desde el grab handle; 2.4 desde el grab handle, el título y el botón; ida y vuelta solo con arrastres; el sentido manda y no notifica; plegado hacia abajo no notifica; el lector oye el estado). El arrastre desde el botón usa `warnIfMissed: false`, porque el `DsButton` deshabilitado no es el destino del hit test.
- 2026-12-23 — Rojo confirmado: fallaban 2.2, 2.4, la ida y vuelta y el caso del lector; los dos casos de "no notifica" pasaban desde el principio, como guardas.
- 2026-12-23 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico): el arrastre llama a `toggle()` → fallan "el sentido manda" y "plegado hacia abajo no notifica".
- 2026-12-23 — Los toques de T16 siguen pasando sin cambios: un arrastre vertical no se come el toque.

**Outcome:**

Hecho. Arrastrar hacia arriba desde el grab handle despliega el cajón y arrastrar hacia abajo desde cualquier parte (grab handle, título o botón) lo pliega; el sentido decide, no alterna. 6 tests nuevos en `test/ui/habit_drawer_test.dart`. `flutter analyze` sin issues; 840 tests pasan.

## T18 — `HabitDrawer` desplegado: botón "Construir nuevo hábito" deshabilitado

**Requisitos:** 3.1, 3.2, 3.3 (que el botón quede arriba de la tarjeta se completa en T19, cuando llega la tarjeta)
**Depende de:** T4 (mismo archivo de textos), T14 (`HabitDrawer` y `pumpDrawer`), T16 (`HabitDrawer` sigue a `habitDrawerProvider`: el test lo despliega con `expand()`), P1, P2

**Descripción:**

`HabitDrawer`, desplegado, agrega debajo de la fila del título un `DsButton` de `ds_ui` (ya existe: `Prueba-DS-AI/packages/ui_dart/lib/src/button/ds_button.dart`) con `onPressed: null`, `icon: const Icon(LucideIcons.plus)` y `child: const Text(buildNewHabitLabel)` (design.md, `HabitDrawer`: "El botón es `DsButton` con `onPressed: null`"). Variante `DsButtonVariant.primary` y tamaño `DsButtonSize.lg`: primary es el botón naranja de `sources/screenshots/Home - drawer desplegado@2x.png` y `lg` es el tamaño de botón de `context/design-system.md` (Tipografía, fila "Botón"), como en `plot_card.dart` y `habit_form_sheet.dart`. Ocupa todo el ancho del contenido del cajón, como la pantalla: `DsButton` se achica a su contenido (`Row` con `mainAxisSize.min`), así que se lo estira con el ancho del padre (por ejemplo `SizedBox(width: double.infinity)`), que es disposición y no un componente; no se toca su estilo. El aspecto deshabilitado (`opacity.40`) lo pone `DsButton` solo con `onPressed: null`; no se agrega `Opacity` ni colores a mano. Agregar `const buildNewHabitLabel = 'Construir nuevo hábito'` a `habit_detail_texts.dart` (literal de requirements.md; ver P1).

El botón va en el lugar que el `Drawer` de `ds_ui` (P2) tenga para el contenido desplegado (por ejemplo `child`, `body` o `content`), que en T19 suma la tarjeta debajo. La separación entre la fila del título y el botón y los paddings laterales son los del `Drawer` del DS; no se definen acá. Plegado, el botón no se ve: si el `Drawer` de `ds_ui` desmonta su contenido plegado, alcanza con pasárselo; si lo deja montado y recortado, `HabitDrawer` lo pasa solo cuando `habitDrawerProvider` es `true` (o se adaptan las guardas a `.hitTestable()`) y se anota en el Decision log. Si el `Drawer` de `ds_ui` no tiene un lugar para contenido desplegado, es un hueco del spec: se frena y se pregunta al usuario; no se arma a mano por fuera del `Drawer`.

Test: en `test/ui/habit_drawer_test.dart`, grupo nuevo `build new habit button`, con `pumpDrawer` y el helper de hábito de T14, siempre con hábito. El cajón se despliega con `container.read(habitDrawerProvider.notifier).expand()` seguido de `await tester.pumpAndSettle()` (criterio "el cajón sigue al provider" de T16; `pumpAndSettle` para que el test no cambie cuando T21 agregue la animación). El botón se busca con `find.byType(DsButton)` y el texto literal en el test; el ícono, con `find.descendant(of: find.byType(DsButton), matching: find.byIcon(LucideIcons.plus))`; el aspecto deshabilitado, con los `Opacity` ancestros del texto, como `opacitiesAbove` de `plot_card_test.dart`. Los casos de semántica usan `tester.ensureSemantics()` con `handle.dispose()` al final, como T16. Rojo: el test compila (`HabitDrawer` existe desde T14, está conectado al provider desde T16 y `DsButton` y `LucideIcons` ya están en las dependencias) y falla porque, desplegado, `find.byType(DsButton)` no encuentra nada.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.1 — desplegado: hay un solo `DsButton` dentro del `Drawer` de `ds_ui` (`find.descendant`), con el texto "Construir nuevo hábito" (una vez) y el ícono `LucideIcons.plus` dentro de él; `tester.widget<DsButton>` tiene `onPressed == null`, `variant == DsButtonVariant.primary` y `size == DsButtonSize.lg`; entre los `Opacity` ancestros del texto hay uno con `DsOpacity.o40` (aspecto deshabilitado del DS).
- 3.1 (plegado) — con el cajón plegado (al montar, y otra vez después de `expand()` y `collapse()` con `pumpAndSettle`): no hay `DsButton` ni texto "Construir nuevo hábito" (`findsNothing`), y siguen pasando sin cambios en sus chequeos las guardas de plegado de T14 y T15.
- 3.1 (ubicación, con `tester.getRect`) — desplegado: el borde de arriba del botón está por debajo de los bordes de abajo del título y del conteo; el borde izquierdo del botón coincide con el borde izquierdo de "Ver mis edificios" y el borde derecho, con el borde derecho de "1 edificio" (ancho del contenido, como la pantalla); y el alto del botón es `DsSize.s44` (tamaño `lg`). Que quede arriba de la tarjeta lo comprueba T19.
- 3.2 — desplegado, con `final before = container.read(habitStoreProvider)`: `await tester.tap(find.text('Construir nuevo hábito'), warnIfMissed: false)` y `await tester.pumpAndSettle()` no lanzan (`tester.takeException()` es `null`); `habitDrawerProvider` sigue en `true` y el `Drawer` de `ds_ui` sigue desplegado (propiedad de estado, como T16); `toastProvider` sigue en `null`; `habitStoreProvider` sigue siendo `same(before)` y `repo.saveCount == 0`; y siguen viéndose una vez el botón, "Ver mis edificios" y "1 edificio" (la pantalla no cambia).
- 3.3 — desplegado: `tester.getSemantics(find.bySemanticsLabel('Construir nuevo hábito'))` cumple `isSemantics(label: 'Construir nuevo hábito', isButton: true, hasEnabledState: true, isEnabled: false, hasTapAction: false)`; entre los nodos que ve el lector (`!isMergedIntoParent`, como T16) hay uno solo con esa etiqueta (el ícono no agrega otra lectura).
- Diseño — el botón es `DsButton` de `ds_ui`, sin `TextButton`, `ElevatedButton`, `ButtonStyle`, `Opacity`, `Container`, `DecoratedBox` ni `BoxDecoration` hechos a mano (búsqueda, sin test); `habit_drawer.dart` usa `buildNewHabitLabel`, sin el literal "Construir nuevo hábito" (lectura del código), y no le pasa un `onPressed` distinto de `null` ni lee `toastProvider`; los tests de T14, T16 y T17 siguen pasando sin cambios en sus chequeos (incluidos los toques y arrastres de la fila: el botón no se come el toque); los de `bottom_panel_test.dart` (T15) pasan; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-23 — `DsDrawer` no tiene estado desplegado (hueco de T16): `HabitDrawer` observa `habitDrawerProvider` y le pasa el botón como `child` (el contenido de `Drawer.Content`) solo cuando es `true`; plegado le pasa `null`. Es la variante que la tarea prevé ("`HabitDrawer` lo pasa solo cuando `habitDrawerProvider` es `true`"). Donde un criterio lee "el `Drawer` sigue desplegado (propiedad de estado, como T16)", el test lee `habitDrawerProvider` y que el contenido siga a la vista. En la app todavía no hay forma de desplegarlo (T16 y T17 frenadas).
- 2026-12-23 — `DsButton(onPressed: null, variant: primary, size: lg, icon: Icon(LucideIcons.plus), child: Text(buildNewHabitLabel))`: la firma real coincide con la de la tarea (ícono por `icon`, deshabilitado con `onPressed: null`, `Opacity` `DsOpacity.o40` que pone el propio `DsButton`). No hizo falta `SizedBox(width: double.infinity)`: la columna de `DsDrawer` estira cada hijo (`CrossAxisAlignment.stretch`) y el botón ya ocupa el ancho del contenido.
- 2026-12-23 — `buildNewHabitLabel = 'Construir nuevo hábito'` en `habit_detail_texts.dart`.
- 2026-12-23 — Test: grupo `build new habit button` con 5 casos (3.1 botón, ícono, variante, tamaño y 40 %; 3.1 plegado al montar y después de `expand()`/`collapse()`; 3.1 ubicación y alto `DsSize.s44`; 3.2 tocarlo no hace nada; 3.3 semántica de botón deshabilitado, un solo nodo con la etiqueta). `drawerContainer` suma un `repo` opcional para `saveCount`.
- 2026-12-23 — Rojo confirmado: los 5 casos fallaban porque, desplegado, no había `DsButton`.
- 2026-12-23 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico): `onPressed: () {}` hace fallar 3.1 y 3.3; pasar el botón siempre (también plegado) hace fallar las guardas de plegado de T14 y T18; tamaño `md` hace fallar 3.1 (tamaño y alto).
- 2026-12-23 — `habit_drawer.dart` no tiene `TextButton`, `ElevatedButton`, `ButtonStyle`, `Opacity`, `Container`, `DecoratedBox` ni `BoxDecoration`, usa `buildNewHabitLabel` sin el literal y no lee `toastProvider` (búsqueda).

**Outcome:**

Hecho. Desplegado (por `habitDrawerProvider`), `HabitDrawer` muestra debajo de la fila del título el `DsButton` "Construir nuevo hábito" con `plus`, deshabilitado, del ancho del contenido; plegado no lo muestra. 5 tests nuevos en `test/ui/habit_drawer_test.dart` (9 en el archivo). `flutter analyze` sin issues; 826 tests pasan. Todavía no se puede desplegar desde la app: lo bloquea el hueco de `DsDrawer` de T16/T17.

## T19 — `HabitDrawer` desplegado: tarjeta desde `habitDetailProvider` y alto del contenido

**Requisitos:** 2.5, 4.10, 3.1 (la mitad que faltaba de T18: el botón queda arriba de la tarjeta)
**Depende de:** T3 (`habitDetailProvider`), T12 (`HabitCard` con pie y borde de estado, y con ella T10, T11, P1, P4, P5 y P6), T18 (botón en el contenido desplegado del `Drawer`, y con ella T14, T16 y P2)

**Descripción:**

`HabitDrawer`, desplegado, agrega debajo del `DsButton` de T18 una `HabitCard(detail: detail, onToggle: null)` con el mismo `detail` que ya observa de `habitDetailProvider` desde T14 (design.md, `HabitDrawer`: "Desplegado agrega el botón … y la `HabitCard`"). No calcula `HabitDetail.of` ni observa `habitStoreProvider` ni `todayProvider`: la medianoche le llega por `habitDetailProvider` (T3; design.md, flujo "Medianoche"). En esta tarea `onToggle` es `null`; el toque de la casilla llega en T20. T19 no necesita la casilla (T13): los criterios de abajo no la leen y comparan posiciones y altos entre sí, no contra números fijos, así que valen igual con o sin casilla en el encabezado de la tarjeta.

La tarjeta va en el mismo lugar del `Drawer` de `ds_ui` (P2) que T18 usó para el contenido desplegado, después del botón. La separación entre el botón y la tarjeta es la que defina el `Drawer` del DS para su contenido; si el `Drawer` recibe un solo hijo, el botón y la tarjeta se apilan en un `Column` (disposición, no un componente) con el espacio que defina el DS para el `Drawer`, tomado de `ds_tokens` y nunca como literal, y se anota en el Decision log. Plegado, la tarjeta no se ve, con la misma regla que el botón en T18 (si el `Drawer` deja el contenido montado y recortado, `HabitDrawer` lo pasa solo desplegado).

El alto del cajón es el de su contenido (2.5): no se le fija un alto, ni una fracción de la pantalla, ni un máximo hecho a mano; el `Drawer` de `ds_ui` crece con lo que tiene adentro. Si el `Drawer` de `ds_ui` impone un alto fijo o una fracción de la pantalla para el estado desplegado, es un hueco del spec: se frena y se pregunta al usuario.

Test: en `test/ui/habit_drawer_test.dart`, grupo nuevo `card`, con `pumpDrawer` de T14, siempre con hábito. El helper de hábito de T14 suma, si todavía no los tiene, parámetros opcionales para el motivo (por defecto `''`) y las fechas cumplidas (por defecto ninguna), así los casos de T14–T18 no cambian. Cada caso crea su `ProviderContainer.test()` con `clockProvider.overrideWithValue(() => now)` y `now = DateTime(2020, 12, 15, 10)` en una variable del test, para poder pasar al día siguiente como `passToNextDay` de `building_badge_layer_test.dart` (`now = DateTime(2020, 12, 16)` y `await tester.pump(const Duration(hours: 14))`). El cajón se despliega con `container.read(habitDrawerProvider.notifier).expand()` y `await tester.pumpAndSettle()`, como T18. El estado del borde se lee de la propiedad de la tarjeta de `ds_ui` (P5) dentro de `HabitCard` (`tester.widget` sobre `find.descendant(of: find.byType(HabitCard), matching: …)`), como T12. Textos literales en el test. Rojo: el test compila (`HabitDrawer` y `HabitCard` existen desde T14 y T10) y falla porque, desplegado, `find.byType(HabitCard)` no encuentra nada.

**Criterios de aceptación (trazados desde requirements.md):**

- Desplegado: hay una sola `HabitCard` dentro del `Drawer` de `ds_ui` (`find.descendant`), y `tester.widget<HabitCard>(…).detail` es `same(container.read(habitDetailProvider))`; dentro de ella se ven una vez "Leer 20 minutos" y "Día 0 de 7 · pendiente hoy".
- Plegado (al montar, y otra vez después de `expand()` y `collapse()` con `pumpAndSettle`): no hay `HabitCard` (`findsNothing`), y siguen pasando sin cambios en sus chequeos las guardas de plegado de T14, T15 y T18.
- 3.1 (ubicación, con `tester.getRect`) — desplegado: el borde de arriba de la tarjeta está por debajo del borde de abajo del botón (el botón queda arriba de la tarjeta), y los bordes izquierdo y derecho de la tarjeta coinciden con los del botón (mismo ancho de contenido, como `sources/screenshots/Home - drawer desplegado@2x.png`).
- 2.5 (el cajón mide su contenido) — desplegado, en 390×844, con un motivo de 90 caracteres (literal en el test) y con motivo vacío, en dos montajes: `alto(cajón con motivo) − alto(cajón sin motivo) == alto(tarjeta con motivo) − alto(tarjeta sin motivo)` (el cajón crece exactamente lo que crece la tarjeta); y en el montaje sin motivo, `bottom(cajón) − bottom(tarjeta)` desplegado es igual a `bottom(cajón) − bottom("1 edificio")` plegado (abajo del último elemento queda el mismo margen del `Drawer` en los dos estados, sin relleno extra; si el `Drawer` del DS define márgenes distintos por estado, se compara contra esos y se anota en el Decision log). "Cajón" es el `Rect` del `Drawer` de `ds_ui`.
- 2.5 (el resto muestra el mapa) — desplegado y con el motivo de 90 caracteres: el borde de abajo del cajón coincide con el borde de abajo de la pantalla y su borde de arriba es mayor que 0 (queda pantalla libre arriba). Que el mapa responda en esa zona lo prueba T22 (2.8).
- 4.10 — hábito con 2020-12-13, 14 y 15 cumplidos (hoy incluido), desplegado: se ve "Día 3 de 7 · cumplido hoy" y la tarjeta de `ds_ui` está en su estado de borde de cumplido. Después de pasar al día siguiente, sin tocar nada: se ve "Día 3 de 7 · pendiente hoy" (y "Día 3 de 7 · cumplido hoy" ya no, `findsNothing`), la tarjeta vuelve a su estado de borde normal, el `detail` de la tarjeta es `same(container.read(habitDetailProvider))` con `completedToday` falso, y el cajón sigue desplegado (`habitDrawerProvider` en `true` y la tarjeta visible).
- Diseño — `habit_drawer.dart` le pasa a `HabitCard` el `detail` de `ref.watch(habitDetailProvider)` y `onToggle: null`, no llama a `HabitDetail.of` ni observa `habitStoreProvider` ni `todayProvider` (lectura del código); no fija altos (`SizedBox`/`ConstrainedBox` con alto, `FractionallySizedBox`, `DraggableScrollableSheet`, `MediaQuery…size.height`) ni arma `Container`, `DecoratedBox` o `BoxDecoration` a mano (búsqueda, sin test); los tests de T14–T18 siguen pasando sin cambios en sus chequeos (incluidos los toques y arrastres de la fila); los de `habit_card_test.dart` y `bottom_panel_test.dart` pasan; `tester.takeException()` es `null`; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-27 — `DsDrawer` (pin `8feee55`) recibe un solo `child` y no fija alto en el lado de abajo (sin `height`, columna con `MainAxisSize.min`): crece con el contenido, sin hueco de 2.5. El botón y la tarjeta van en un `Column` (`MainAxisSize.min`, `CrossAxisAlignment.stretch`) con `spacing: DsSpacing.s16`, la separación que el `Drawer` del DS pone entre sus partes en el lado de abajo. El `Column` se pasa solo desplegado, como el botón en T18.
- 2026-12-27 — `HabitCard(detail: detail, onToggle: null)` con el mismo `detail` de `ref.watch(habitDetailProvider)`; la medianoche llega por ese provider.
- 2026-12-27 — Test: grupo `card` con 5 casos (tarjeta del provider con nombre y día; plegado sin tarjeta al montar y después de `expand()`/`collapse()`; tarjeta debajo del botón y del mismo ancho; 2.5 alto del contenido y pantalla libre arriba, con un motivo de 90 caracteres y sin motivo; 4.10 cambio de día desplegado). `drawerHabit` suma `purpose` y `completedDates` opcionales y `drawerContainer` un `clock` opcional; con los valores por defecto los casos de T14–T18 no cambian.
- 2026-12-27 — 2.5, margen de abajo: plegado, "1 edificio" (alto de línea 20) va centrado en la fila del encabezado, cuyo alto lo da el título (28), así que su borde de abajo queda por encima del de la fila. El margen plegado se mide contra el borde de abajo de la fila (`DsDrawer.headerKey`), que es el último elemento del cajón, y se comprueba que "1 edificio" no la pasa. El `Drawer` del DS no define márgenes distintos por estado (el padding de abajo es `spacing.24` en los dos).
- 2026-12-27 — 2.5, alto: se compara la diferencia entre los dos montajes (cajón contra tarjeta), no altos absolutos, así vale aunque el pie de la tarjeta se parta en dos líneas con la fuente de los tests (T12).
- 2026-12-27 — Rojo confirmado: los 5 casos fallaban porque, desplegado, no había `HabitCard`.
- 2026-12-27 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico): tarjeta también plegado → fallan las guardas de plegado de T14, T18 y T19 y 2.5; `SizedBox(height: 200)` alrededor de la tarjeta → falla 2.5; tarjeta arriba del botón → fallan 3.1 (ubicación) y 2.5; `detail` calculado en el widget con `HabitDetail.of` → fallan el caso del provider (`same`) y 4.10.
- 2026-12-27 — `habit_drawer.dart` no llama a `HabitDetail.of`, no observa `habitStoreProvider` ni `todayProvider` y no tiene `Container`, `DecoratedBox`, `BoxDecoration`, `ConstrainedBox`, `FractionallySizedBox`, `DraggableScrollableSheet` ni `MediaQuery` (búsqueda); el único alto es el de la banda de T16, medido del layout.

**Outcome:**

Hecho. Desplegado, `HabitDrawer` muestra debajo del botón la `HabitCard` del `detail` de `habitDetailProvider` (sin casilla activa, `onToggle: null`), del mismo ancho; plegado no la muestra. El cajón mide su contenido y sigue el cambio de día sin plegarse. 5 tests nuevos en `test/ui/habit_drawer_test.dart`. `flutter analyze` sin issues; 874 tests pasan.

## T20 — `HabitDrawer`: casilla de la tarjeta a `toggleTodayOrToast` sin plegar

**Requisitos:** 5.1, 5.2, 5.3, 5.6, 5.5 (soporte: el cajón le pasa `onToggle: null` a la tarjeta; cómo se ve y se anuncia la casilla deshabilitada es de T13)
**Depende de:** T8 (`toggleTodayOrToast`), T13 (la casilla de la tarjeta, que llama a `onToggle`, y con ella P3), T19 (`HabitCard` en el contenido desplegado, y con ella T10–T12, T14, T16, T18, P1, P2, P4, P5 y P6)

**Descripción:**

`HabitDrawer` deja de pasarle `onToggle: null` a la `HabitCard` de T19 y le pasa `onToggle: detail.toggleEnabled ? () => toggleTodayOrToast(ref) : null`, con el mismo `detail` de `habitDetailProvider` (design.md, flujo "Tildar desde la tarjeta"; es la misma línea que `BuildingBadgeLayer` tiene desde T9, así el badge y la tarjeta hacen exactamente lo mismo, error incluido). El tildado, la vuelta atrás y el aviso de §7.9 los hace `toggleTodayOrToast` (T8); `HabitDrawer` no llama a `HabitStore.toggleToday()`, no atrapa excepciones ni lee `toastProvider`. El toque de la casilla **no** pliega el cajón (5.3; `context/decisions.md`, 2026-12-22: "La casilla de la tarjeta cumple el día igual que la del badge y no pliega el cajón"): el callback no toca `habitDrawerProvider`, y la casilla está en el contenido desplegado del `Drawer` de `ds_ui`, no en la fila del título que llama a `toggle()` (T16). Si el `Drawer` de `ds_ui` (P2) tratara un toque en su contenido como pedido de plegar, es un hueco del spec: se frena y se pregunta al usuario; no se tapa el toque a mano. Con esta tarea deja de valer la lectura de código de T19 "le pasa `onToggle: null`"; el resto de los criterios de T19 sigue igual.

Test: en `test/ui/habit_drawer_test.dart`, grupo nuevo `card checkbox`, con `pumpDrawer` de T14 y el helper de hábito con fechas de T19, siempre con hábito y nombre `'Leer 20 minutos'`. Cada caso crea su `ProviderContainer.test()` con su `FakeHabitRepository` guardado en una variable del test (`repo`, para `failNext`, `pending`, `saved` y `saveCount`) y `clockProvider.overrideWithValue(() => now)` con `now = DateTime(2020, 12, 15, 10)`, como T19, para poder pasar al día siguiente (`now = DateTime(2020, 12, 16)` y `await tester.pump(const Duration(hours: 14))`, como `passToNextDay` de `building_badge_layer_test.dart`). Fechas cumplidas con un helper `december(from, to)` como el de ese archivo. El cajón se despliega con `container.read(habitDrawerProvider.notifier).expand()` y `await tester.pumpAndSettle()`, como T18 y T19. La casilla se busca como en el test de T13 (el tipo o la `Key` de la casilla de `ds_ui`, P3, con `find.descendant(of: find.byType(HabitCard), …)`), no por su etiqueta de semántica; se toca con `await tester.tap(casilla)` seguido de `await tester.pump()`, y su estado tildado se lee de la propiedad de la casilla de `ds_ui` (`tester.widget`), como T13. Los textos del aviso y del pie van literales en el test. Rojo: el test compila (`HabitDrawer`, `HabitCard` con casilla y `toggleTodayOrToast` existen desde T19, T13 y T8) y falla porque, después de tocar la casilla, el hábito de `habitStoreProvider` sigue sin hoy (el cajón todavía le pasa `onToggle: null`).

**Criterios de aceptación (trazados desde requirements.md):**

- 5.1 — hábito con `december(13, 14)` y hoy sin cumplir, desplegado: `tester.widget<HabitCard>(…).onToggle` no es `null`; con `repo.pending` sin completar, tocar la casilla deja, antes de que termine el guardado, hoy cumplido en `habitStoreProvider` (`completedCount == 3`), la casilla de `ds_ui` tildada y "Día 3 de 7 · cumplido hoy" a la vista; al completar `repo.pending` y `await tester.pump()`, `repo.saved` es `same(container.read(habitStoreProvider))` y `toastProvider` sigue en `null`.
- 5.2 — hábito con `december(14, 15)` (hoy cumplido), desplegado: tocar la casilla deja hoy sin cumplir (`completedDates == {2020-12-14}`), la casilla sin tildar, "Día 1 de 7 · pendiente hoy" a la vista, `onToggle` sigue sin ser `null` y `toastProvider` sigue en `null`.
- 5.3 — en los casos de 5.1 (también mientras el guardado está pendiente), 5.2 y 5.6, con un `container.listen` sobre `habitDrawerProvider` activo desde antes del toque: después del toque `habitDrawerProvider` sigue en `true`, el `Drawer` de `ds_ui` sigue desplegado (propiedad de estado, como T16), se siguen viendo una vez la `HabitCard`, el `DsButton` y "Ver mis edificios", y el listener no recibió ninguna notificación. Con dos toques seguidos (tildar y destildar) el cajón sigue desplegado.
- 5.6 — hábito con `december(14, 14)`, desplegado, `final before = container.read(habitStoreProvider)` y `repo.failNext = true`: tocar la casilla no lanza (`tester.takeException()` es `null`), el hábito vuelve a ser `same(before)`, la casilla queda sin tildar con `onToggle` no `null`, se ve "Día 1 de 7 · pendiente hoy" y `toastProvider` tiene título "No pudimos guardar los cambios." y descripción "Probá de nuevo en un rato.".
- El séptimo día de hoy se puede deshacer — hábito con `december(9, 14)`: tocar la casilla deja `completedCount == 7` con `onToggle` no `null`; tocarla otra vez, `completedCount == 6`.
- 5.5 (soporte) — hábito con `december(8, 14)` (completado otro día), desplegado: `tester.widget<HabitCard>(…).onToggle` es `null`; `await tester.tap(casilla, warnIfMissed: false)` y `await tester.pump()` no lanzan, el hábito sigue siendo `same(h)`, `repo.saveCount == 0`, `toastProvider` sigue en `null` y el cajón sigue desplegado.
- Toque que cruza la medianoche — hábito con `december(9, 15)`, desplegado: se guarda `final onToggle = tester.widget<HabitCard>(…).onToggle!`, se pasa al día siguiente (la tarjeta pasa a `onToggle == null`) y se llama `onToggle()` con `await tester.pump()`: no lanza, el hábito sigue siendo `same(h)`, `repo.saveCount == 0`, `toastProvider` sigue en `null` y el cajón sigue desplegado.
- Diseño — `habit_drawer.dart` le pasa a `HabitCard` `onToggle: detail.toggleEnabled ? () => toggleTodayOrToast(ref) : null` con el `detail` de `ref.watch(habitDetailProvider)`, no llama a `toggleToday`, no tiene `try`/`catch`, no lee `toastProvider` y no llama a `expand()`, `collapse()` ni `toggle()` desde ese callback (lectura del código); no agrega `GestureDetector`, `InkWell`, `AbsorbPointer` ni `IgnorePointer` a mano alrededor de la tarjeta o la casilla (búsqueda, sin test); los tests de T14–T19 siguen pasando sin cambios en sus chequeos (incluidos los toques y arrastres de la fila y el cambio de día de 4.10); los de `habit_card_test.dart`, `bottom_panel_test.dart`, `building_badge_layer_test.dart` y `habit_toggle_test.dart` pasan; `tester.takeException()` es `null`; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-28 — `HabitDrawer` le pasa a la `HabitCard` `onToggle: detail.toggleEnabled ? () => toggleTodayOrToast(ref) : null`, con el `detail` de `ref.watch(habitDetailProvider)`; la misma línea que `BuildingBadgeLayer`. Sin `try`/`catch`, sin `toastProvider`, sin `toggleToday` directo y sin `expand()`/`collapse()`/`toggle()` en el callback; no se agregó ningún `GestureDetector`, `InkWell`, `AbsorbPointer` ni `IgnorePointer` (búsqueda). `DsDrawer` no trata un toque en su contenido como pedido de plegar: la casilla está debajo de la banda de la fila (T16), así que no hubo hueco por ese lado.
- 2026-12-28 — Test: grupo `card checkbox` con 7 casos (5.1 con guardado pendiente; 5.2; 5.3 con dos toques seguidos; 5.6 con `failNext` y el aviso; séptimo día de hoy que se deshace; 5.5 soporte con `onToggle` nulo; toque guardado que cruza la medianoche). 5.3 se comprueba en todos los casos con toque (`expectStillExpanded`), con un `container.listen` sobre `habitDrawerProvider` activo desde el despliegue y cero notificaciones. La casilla se busca por tipo (`DsCheckbox`) dentro de `HabitCard` y se toca en su caja (`DsCheckbox.boxKey`), como T13.
- 2026-12-28 — "El `Drawer` sigue desplegado (propiedad de estado)": `DsDrawer` no tiene propiedad de estado (es solo una superficie); se lee su `child`, que `HabitDrawer` le pasa solo desplegado (T18/T19), además de `habitDrawerProvider` en `true` y el botón, la tarjeta y "Ver mis edificios" a la vista.
- 2026-12-28 — Ningún test de T19 comprobaba `onToggle == null` (era lectura de código): no se cambió ningún test de T14–T19.
- 2026-12-28 — Rojo confirmado: 6 de los 7 casos fallaban porque el cajón le pasaba `onToggle: null` a la tarjeta (el toque no cambiaba el hábito; en la medianoche, `onToggle!` sobre nulo). El de 5.5 (soporte) ya pasaba, como corresponde.
- 2026-12-28 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico): sin la guarda `toggleEnabled` → fallan 5.5 y la medianoche; el callback además llama a `collapse()` → fallan los 6 casos con toque; `onToggle: null` → fallan los 6 del rojo; `toggleToday()` directo sin `toggleTodayOrToast` → falla 5.6.
- 2026-12-28 — **Hueco del spec (6.3 de T16 contra la casilla de T13):** con la casilla habilitada, el test de T16 "6.3: the row is at least 44 by 44, as wide as the drawer" falla desplegado en `meetsGuideline(androidTapTargetGuideline)`: la guía revisa toda la pantalla y encuentra la caja de la casilla ("Cumplir «Leer 20 minutos» hoy") de 44×44, no 48×48. El 2026-12-23 el usuario decidió que la casilla queda en 44×44 sin la guía de Android (T13, `context/decisions.md`), pero T20 pide que los tests de T14–T19 pasen sin cambios en sus chequeos. No se tocó el test de T16 ni se agrandó la casilla: se frena y se pregunta al usuario.
- 2026-12-28 — **Decisión del usuario:** se quita `androidTapTargetGuideline` del test 6.3 de T16 (queda `iOSTapTargetGuideline` y los 44×44 de la fila), como en T13 y en T7 de building-state-0. Se corrigió el criterio 6.3 de T16.

**Outcome:**

Hecho. Desplegado, la casilla de la `HabitCard` del cajón tilda y destilda hoy con `toggleTodayOrToast`, igual que el badge (aviso de error incluido), sin plegar el cajón; con el hábito completado otro día la casilla queda sin `onToggle`. 7 tests nuevos en `test/ui/habit_drawer_test.dart`. El test 6.3 de T16 ya no pide la guía de Android de 48×48 (decisión del usuario). `flutter analyze` sin issues; 881 tests pasan.

## T21 — `HabitDrawer`: animación y "reducir movimiento"

**Requisitos:** 2.6, 2.7
**Depende de:** T16 (toque de la fila), T17 (arrastre, para el caso de arrastre), T18 (contenido desplegado: sin él plegado y desplegado miden lo mismo y no hay recorrido que medir), P1, P2

**Descripción:**

La animación es de la app (design.md, "Gesto y movimiento del cajón"). `HabitDrawer` envuelve el `DsDrawer` en un `AnimatedSize` anclado abajo (`alignment: Alignment.bottomCenter`): como el cajón está pegado al borde de abajo, crecer o achicarse hace que su borde de arriba y la fila del título se deslicen. Observa (`ref.watch`) `reduceMotionProvider` (`lib/game/motion/reduce_motion_provider.dart`; en la app lo publica `ReduceMotionSync`) y le pasa al `AnimatedSize` `Duration.zero` si el provider es `true` (2.7) y, si no, la duración del cajón (2.6). Vale igual para las tres formas de cambiar el estado (toque de la fila, arrastre y `expand()`/`collapse()` desde el provider), porque las tres terminan en `habitDrawerProvider`.

Duración y curva (aprobadas por el usuario el 2026-12-23; design.md, "Gesto y movimiento del cajón"; `context/design-system.md`): `DsDuration.d300` (`duration.300` del DS) al desplegar y al plegar; curva `Curves.easeOut` al desplegar y `Curves.easeIn` al plegar (`docs/design/motion.md` del DS, DR4 y DR5). El DS no tiene tokens de curva (`motion.md`, OQ1): si el DS los define, reemplazan a estas curvas de Flutter. `AnimatedSize` tiene una sola curva, así que `HabitDrawer` le pasa `Curves.easeOut` cuando el estado nuevo es desplegado y `Curves.easeIn` cuando es plegado. La duración y las curvas se exponen en constantes públicas de `HabitDrawer` (por ejemplo `HabitDrawer.motionDuration`, `expandCurve` y `collapseCurve`) para que los tests las lean; la duración es el token, nunca un literal. No se le pisa el `MediaQuery` a `DsDrawer` ni se arma la animación con `AnimationController` propio.

Test: en `test/ui/habit_drawer_test.dart`, grupo nuevo `motion`, con `pumpDrawer` y el helper de hábito de T14, siempre con hábito. "Reducir movimiento" se enciende con `container.read(reduceMotionProvider.notifier).set(true)` antes de `pumpDrawer` (o, en el caso de cambio en caliente, con el cajón ya montado, seguido de `await tester.pump()`). La duración esperada `d` es `DsDuration.d300`, leída de la constante de `HabitDrawer` y comparada con el token. La posición del cajón se mide con `tester.getRect(find.text('Ver mis edificios')).top`; `topPlegado` se mide al montar y `topDesplegado` al final del primer despliegue. Rojo: fallan los casos de 2.6 porque el cajón cambia de alto en un frame (no hay `AnimatedSize`).

**Criterios de aceptación (trazados desde requirements.md):**

- 2.6 (desplegar) — apagado, plegado: el `AnimatedSize` de `HabitDrawer` tiene duración `d == DsDuration.d300` y, al desplegar, curva `Curves.easeOut`. Tocar la fila, `await tester.pump()` y `await tester.pump(d ~/ 2)`: `tester.hasRunningAnimations` es `true` y el `top` del título está estrictamente entre `topPlegado` y `topDesplegado`. `await tester.pump(d ~/ 2)` y `await tester.pump()`: `hasRunningAnimations` es `false` y el `top` es `topDesplegado`, menor que `topPlegado`; un `pumpAndSettle()` posterior no lo cambia.
- 2.6 (plegar) — desde ahí, otro toque de la fila con los mismos pasos: a mitad de `d` el `top` está estrictamente entre `topDesplegado` y `topPlegado` con la animación corriendo, y al terminar `d` vuelve a `topPlegado` sin animaciones corriendo; durante el plegado la curva del `AnimatedSize` es `Curves.easeIn`.
- 2.6 (arrastre y provider) — apagado: arrastrar el grab handle hacia arriba (como T17) seguido de `await tester.pump()` y `await tester.pump(d ~/ 2)` deja `hasRunningAnimations` en `true` y el `top` del título a medio camino; lo mismo con `expand()` y `collapse()` desde el provider.
- 2.7 — encendido desde antes de montar: la duración del `AnimatedSize` es `Duration.zero`. Tocar la fila y un solo `await tester.pump()`: `hasRunningAnimations` es `false` y el `top` del título ya es el desplegado (igual al que deja un `pumpAndSettle()` posterior); tocar otra vez y un solo `pump()`: ya es `topPlegado`. Lo mismo arrastrando y con `expand()`/`collapse()`.
- 2.7 (cambio en caliente) — con el cajón montado y el provider apagado, `set(true)` y `await tester.pump()`: la duración pasa a `Duration.zero` y el siguiente toque cambia en un solo frame; `set(false)` y `pump()`: vuelve a `d` y el siguiente toque anima otra vez.
- Diseño — `habit_drawer.dart` hace `ref.watch(reduceMotionProvider)` (no `ref.read`), usa `Duration.zero`, `DsDuration.d300`, `Curves.easeOut` y `Curves.easeIn`, sin `Duration(milliseconds: …)` ni otro literal de duración, y no lee `MediaQuery.disableAnimationsOf` (lectura del código); no usa `AnimationController`, `SlideTransition` ni `DraggableScrollableSheet` (búsqueda, sin test); los tests de T14–T20 que ya estén hechos siguen pasando sin cambios en sus chequeos; los de `bottom_panel_test.dart`, `reduce_motion_sync_test.dart` y `city_app_test.dart` pasan; `tester.takeException()` es `null`; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-23 — Spec cambiado por decisión del usuario: el toque, el arrastre y la animación del cajón son de la app, alrededor de `DsDrawer` (ADR 0024 del DS, regla 12; `context/decisions.md`, 2026-12-23). La tarea vuelve a quedar pendiente con la descripción y los criterios nuevos; reemplaza la nota anterior de "frenada" por el hueco de `DsDrawer`.
- 2026-12-23 — El usuario aprobó el movimiento: `DsDuration.d300`, `Curves.easeOut` al desplegar y `Curves.easeIn` al plegar (DR4 y DR5 de `docs/design/motion.md` del DS; sin tokens de curva en el DS, OQ1). La tarea queda desbloqueada.
- 2026-12-23 — `HabitDrawer.motionDuration = DsDuration.d300`, `expandCurve = Curves.easeOut` y `collapseCurve = Curves.easeIn` (constantes públicas). Un `AnimatedSize` con esa duración, la curva según el estado nuevo y `alignment: Alignment.topCenter` envuelve el cajón con el arrastre. La alineación es arriba (no abajo, como decía design.md): el cajón está pegado al borde de abajo, así que el `AnimatedSize` crece hacia arriba; con el hijo arriba, el título sube junto con el borde y el contenido aparece desde abajo. Con el hijo abajo, el título saltaría al lugar final y quedaría recortado. Se corrigió design.md.
- 2026-12-23 — **Adaptación de "reducir movimiento":** un `AnimatedSize` con `Duration.zero` hace fallar una aserción de Flutter ("A RenderAnimatedSize was mutated in its own performLayout"): la animación termina dentro de su propio layout. Con el provider encendido, `HabitDrawer` no monta el `AnimatedSize` y el cambio se hace en el mismo frame. La intención de 2.7 no cambia; el test comprueba que no hay `AnimatedSize` en vez de leer su duración. Se corrigió design.md.
- 2026-12-23 — En la prueba de 2.6, a `d` exacto el título ya está en su lugar final, pero el controlador hace un tick más (Flutter termina una animación cuando el tiempo pasa la duración, no cuando la iguala). El test comprueba la posición final a `d` y que un `pumpAndSettle()` posterior no la cambia y deja todo quieto, en vez de leer `hasRunningAnimations == false` a `d` exacto.
- 2026-12-23 — Test: grupo `motion` con 5 casos (duración y curvas; toque que desliza al desplegar y al plegar; arrastre y provider que deslizan; reducir movimiento en un frame con toque, arrastre y provider; cambio en caliente). `topDesplegado` se mide en un montaje aparte con reducir movimiento.
- 2026-12-23 — Rojo confirmado: el test no compilaba (`motionDuration`, `expandCurve` y `collapseCurve` no existían).
- 2026-12-23 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico): `DsDuration.d500` → fallan 4 casos; una sola curva → falla el caso de curvas; `ref.read` sobre `reduceMotionProvider` → falla el cambio en caliente; animar también con reducir movimiento → fallan los 2 casos de 2.7; alineación abajo → fallan 4 casos.

**Outcome:**

Hecho. El cajón se desliza al desplegar y al plegar en `duration.300` (`DsDuration.d300`), con `easeOut` al desplegar y `easeIn` al plegar, sea por toque, arrastre o provider; con "reducir movimiento" cambia en el mismo frame. 5 tests nuevos en `test/ui/habit_drawer_test.dart` (28 en el archivo). `flutter analyze` sin issues; 845 tests pasan.

## T22 — `CityApp`: el mapa responde por encima del cajón, plegado y desplegado

**Requisitos:** 2.8
**Depende de:** T15 (`BottomPanel` muestra el cajón dentro de `CityApp`), T16 (banda de la fila del título, de la app, conectada a `habitDrawerProvider`), T17 (arrastre de la app, para la guarda de abajo), T19 (contenido desplegado completo: el alto real del cajón con botón y tarjeta; y con ella T10–T12, T14, T18, P1, P2, P4, P5 y P6)

**Descripción:**

Prueba de integración en la app completa: con el cajón plegado y desplegado, arrastrar, pellizcar y tocar el badge en la zona de la pantalla que queda por encima del borde de arriba del cajón llega a la escena y a `BuildingBadgeLayer` como siempre (2.8). No se espera código nuevo: `BottomPanel` está en un `Align(alignment: Alignment.bottomCenter)` del `Stack` de `CityApp`, que solo recibe toques dentro del cajón, y `BuildingBadgeLayer` no tiene fondo (design.md, Interfaz; es el mismo mecanismo que ya prueba `a scene tap goes through while the plot card is shown`). No depende de la casilla de la tarjeta (T13, P3): ningún criterio la toca, así que T22 se puede hacer antes de que exista. Si un caso falla por algo de `HabitDrawer` o `BottomPanel` (por ejemplo, algo que ocupe toda la pantalla), el arreglo va ahí y se anota en el Decision log. Los envoltorios de gesto y de animación de la app (banda de T16, arrastre de T17, `AnimatedSize` de T21) tienen que medir lo mismo que el cajón: si alguno ocupa más (por ejemplo toda la pantalla) y absorbe los toques del mapa, el arreglo va en `HabitDrawer` y se anota en el Decision log. Si falla porque `DsDrawer` ocupa toda la pantalla o pone un velo, es un hueco del spec: se frena y se pregunta al usuario; no se tapa con `IgnorePointer`, `AbsorbPointer` ni recortes hechos a mano.

Test: en `test/ui/city_app_test.dart`, grupo nuevo `habit drawer`, con `pumpCityApp` (400×800) y un `pumpWith` local como el del grupo `checkbox flow`: overrides de `clockProvider` (`() => now`, `now = DateTime(2020, 12, 15, 10)`), `habitRepositoryProvider` (`FakeHabitRepository` guardado en `repo`) e `initialHabitProvider` con un `Habit.restore` de nombre `'Leer'`, `ReminderTime(21, 0)`, `Plot(12, 3)`, `seed: 1` y dos parámetros con nombre que reutiliza T23: `done` (fechas cumplidas, por defecto `{CalendarDate(2020, 12, 14)}`) y `purpose` (por defecto un motivo de 90 caracteres, literal en el test: el cajón más alto posible, el peor caso para el mapa). Los casos de T22 usan los valores por defecto. Helpers del grupo, que reutiliza T23:

- `drawerRect(tester)`: `tester.getRect` del `DsDrawer` (el mismo finder que T19).
- `expandDrawer(tester)`: `containerOf(tester).read(habitDrawerProvider.notifier).expand()`, `await tester.pump()` y `await tester.pump(d)`, con `d` la duración del cajón (la constante de `HabitDrawer` que define T21; si T21 todavía no está hecha, alcanza con un `pump()`), y comprueba que un `pump` más no cambia `drawerRect`. No se usa `pumpAndSettle`: la escena de Flame pide cuadros sin parar (por eso ningún test de `city_app_test.dart` lo usa).
- `badgePill`: `find.descendant(of: find.byType(BuildingBadge), matching: find.byKey(DsCheckboxChip.pillKey))` (la zona táctil del badge, como `tapZone` de `checkbox flow`, acotada al badge para no confundirla con la casilla de la tarjeta cuando exista).
- `liftBadgeAboveDrawer(tester)`: si `tester.getRect(badgePill).bottom` no queda por encima de `drawerRect(tester).top − 16`, arrastra el mapa en vertical desde `Offset(200, drawerRect.top / 2)` hacia arriba lo que falte (`await tester.dragFrom(...)` y `await tester.pump()`, como `3.3: dragging the map moves the badge with the plot`) y comprueba `tester.getRect(badgePill).bottom < drawerRect(tester).top` (todo el badge en la zona libre). Si la cámara topa con el borde del mapa y no deja subir el badge, se elige otra parcela para el hábito del test y se anota en el Decision log.

"Zona libre" es la franja de la pantalla con `y < drawerRect.top`; todos los gestos de 2.8 empiezan y terminan en ella. Rojo: no se espera; es una guarda de integración (como el caso 1.1 de T15). Para comprobar que el test puede fallar se hace una vez, y se deshace, con `BottomPanel` devolviendo temporalmente `SizedBox.expand(child: AbsorbPointer(child: Align(alignment: Alignment.bottomCenter, child: HabitDrawer())))`: los casos de 2.8 tienen que fallar (la cámara no se mueve y el badge no se tilda). Se anota en el Decision log.

**Criterios de aceptación (trazados desde requirements.md):**

- Precondición — plegado, `drawerRect.top` es mayor que el borde de abajo de `badgePill` (el badge ya está en la zona libre sin mover el mapa); desplegado con `expandDrawer`, `drawerRect.top` es mayor que 0 y `containerOf(tester).read(habitDrawerProvider)` es `true`. Los dos estados se prueban en casos separados, cada uno con su `pumpWith`.
- 2.8 (arrastre) — plegado y desplegado: `tester.dragFrom(Offset(200, drawerRect.top / 2), const Offset(-100, 0))` y `await tester.pump()` cambian el centro de `game.camera.viewfinder` (`isNot(isVectorCloseTo(...))` contra el centro de antes, como el test de 3.3); el cajón sigue en el mismo estado (`habitDrawerProvider` igual que antes y `drawerRect` igual).
- 2.8 (zoom) — plegado y desplegado: un pellizco con dos dedos en la zona libre (`tester.startGesture` en `Offset(150, y)` y `Offset(250, y)` con `y = drawerRect.top / 2`, cada uno se aleja 50 en horizontal con `moveBy`, `up()` y `await tester.pump()`) deja `game.camera.viewfinder.zoom` mayor que antes. Si Flame no toma el pellizco de dos `TestGesture` en el test, se usa la rueda del mouse en el mismo punto (`PointerScrollEvent` hacia arriba con `tester.sendEventToBinding`, que zoomea como `scrolling up zooms in` de `city_game_test.dart` y también pasa por el hit test) y se anota en el Decision log.
- 2.8 (casilla del badge) — plegado y desplegado, después de `liftBadgeAboveDrawer`: `await tester.tap(badgePill)` y `await tester.pump()` dejan hoy cumplido en `habitStoreProvider` (`completedDates` contiene 2020-12-15) y `tester.widget<BuildingBadge>(find.byType(BuildingBadge)).checked` en `true`; el cajón sigue en el mismo estado (desplegado: `habitDrawerProvider` sigue en `true`).
- Guarda (debajo del cajón responde el cajón, no el mapa) — desplegado: arrastrar el grab handle de `DsDrawer` hacia abajo (como T17, arrastre de la app) pliega el cajón (`habitDrawerProvider` en `false`) y deja el centro y el zoom de `game.camera.viewfinder` iguales a los de antes del gesto.
- Diseño — no se agrega código de producción salvo que un caso falle por `HabitDrawer` o `BottomPanel` (Decision log); no se agregan `IgnorePointer`, `AbsorbPointer`, `GestureDetector` ni `Listener` a mano en `city_app.dart`, `bottom_panel.dart` ni `habit_drawer.dart` (búsqueda, sin test); los tests previos de `city_app_test.dart` pasan sin cambios en sus chequeos (incluido `the badge layer sits between the game and the panel, the toast on top`); `tester.takeException()` es `null`; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-28 — Test: grupo `habit drawer` en `test/ui/city_app_test.dart` con 9 casos: las dos precondiciones (plegado: el badge ya está por encima del cajón; desplegado: `drawerRect.top > 0` y `habitDrawerProvider` en `true`), arrastre, pellizco y casilla del badge plegado y desplegado (un `for` sobre los dos estados), y la guarda del grab handle. Helpers `pumpWith` (con `done` y `purpose`), `drawerRect`, `expandDrawer`, `badgePill` y `liftBadgeAboveDrawer`, como pide la tarea, para T23. El motivo por defecto es un literal de 90 caracteres (`Habit.maxPurposeLength`). Sin `pumpAndSettle`: `expandDrawer` espera `HabitDrawer.motionDuration` y comprueba que un `pump` más no cambia `drawerRect`.
- 2026-12-28 — **Parcela cambiada:** con el hábito en `Plot(12, 3)`, `liftBadgeAboveDrawer` desplegado no alcanzaba: la cámara topa con el borde del mapa (`clampToMap`; la coordenada x de la casilla del centro llega a 16) y el badge quedaba con su borde de abajo en 367, con el cajón en 358. El hábito del grupo va en `Plot(4, 7)`, con lugar para subir el badge. Plegado, el badge ya está por encima del cajón sin mover el mapa.
- 2026-12-28 — El pellizco con dos `TestGesture` (cada dedo se aleja 50 en horizontal, en 5 pasos de 10) lo toma Flame en el test: no hizo falta la rueda del mouse.
- 2026-12-28 — En la guarda, el grab handle está debajo de la banda de la fila (T16), así que `tester.drag(grabber)` avisa que el toque no le pega al handle. Se arrastra con `tester.dragFrom(tester.getCenter(grabber), …)`, el mismo punto; el arrastre lo toma el `GestureDetector` de T17 que envuelve todo el cajón.
- 2026-12-28 — Rojo no esperado y no hubo: con la parcela corregida, los 9 casos pasan. No se tocó código de producción; `city_app.dart`, `bottom_panel.dart` y `habit_drawer.dart` no suman `IgnorePointer`, `AbsorbPointer`, `GestureDetector` ni `Listener` (búsqueda: solo están los de T16, T17 y el velo del formulario, que ya existían).
- 2026-12-28 — Prueba del test (mutación, revertida y archivo verificado idéntico con `git diff` vacío): `BottomPanel` devolviendo `SizedBox.expand(child: AbsorbPointer(child: Align(alignment: Alignment.bottomCenter, child: HabitDrawer())))` → fallan los 6 casos de 2.8 (la cámara no se mueve, el zoom no cambia y el badge no se tilda) y también la guarda (el `AbsorbPointer` se come el arrastre del cajón); las dos precondiciones pasan, como corresponde.

**Outcome:**

Hecho. Con el cajón plegado y desplegado (motivo de 90 caracteres, el cajón más alto), arrastrar, pellizcar y tocar la casilla del badge por encima del cajón llegan al mapa y al badge, y arrastrar el grab handle hacia abajo pliega el cajón sin mover el mapa. Sin código de producción nuevo. 9 tests nuevos en `test/ui/city_app_test.dart`. `flutter analyze` sin issues; 890 tests pasan.

## T23 — `CityApp`: badge y tarjeta muestran el mismo estado

**Requisitos:** 5.4
**Depende de:** T9 (el badge lee `checked` y `toggleEnabled` de `habitDetailProvider`), T20 (casilla de la tarjeta a `toggleTodayOrToast`; y con ella T13, T19, P1–P6), T22 (grupo `habit drawer` y sus helpers `pumpWith`, `expandDrawer`, `badgePill` y `liftBadgeAboveDrawer`)

**Descripción:**

Prueba de integración en la app completa: un toque en la casilla del badge o en la de la tarjeta deja las dos casillas, el chip, el porcentaje, la barra, el pie y el borde de la tarjeta en el mismo estado (5.4; design.md, flujo "Tildar desde la tarjeta", paso 4). No se espera código nuevo: las dos casillas leen el mismo `HabitDetail` de `habitDetailProvider` (T9 y T19) y tildan con el mismo `toggleTodayOrToast` (T8, T9 y T20). Si un caso falla, el arreglo va en `HabitDrawer` o `BuildingBadgeLayer` (los dos tienen que observar `habitDetailProvider` con `ref.watch`) y se anota en el Decision log; no se agrega un estado propio ni un listener que copie el valor de una casilla a la otra. Queda bloqueada por T13 (y por ella P3): sin la casilla de la tarjeta no hay segundo punto de toque.

Test: en `test/ui/city_app_test.dart`, grupo `habit drawer` de T22, con su `pumpWith(tester, done: {CalendarDate(2020, 12, 13), CalendarDate(2020, 12, 14)}, purpose: '')` (hoy 2020-12-15 sin cumplir; motivo vacío, porque T22 ya cubre el cajón más alto), `expandDrawer` y `liftBadgeAboveDrawer` antes de cada toque del badge (desplegado puede taparlo). La casilla de la tarjeta se busca como en T13 y T20 (el tipo o la `Key` de la casilla de `ds_ui`, P3, con `find.descendant(of: find.byType(HabitCard), …)`) y su estado tildado se lee de su propiedad (`tester.widget`); el del badge, de `tester.widget<BuildingBadge>(…).checked`; el chip, la barra y el borde, de las propiedades de los widgets de `ds_ui` dentro de `HabitCard`, como T11, T12 y T19. Textos literales en el test. Cada toque va seguido de `await tester.pump()`. Rojo: no se espera; es una guarda de integración. Para comprobar que el test puede fallar se hace una vez, y se deshace, con `HabitDrawer` leyendo temporalmente `habitDetailProvider` con `ref.read` en vez de `ref.watch`: el caso "badge → tarjeta" tiene que fallar (la tarjeta sigue en "Día 2 de 7 · pendiente hoy"). Se anota en el Decision log.

"Estado de 2 días" es: badge y casilla de la tarjeta sin tildar, chip "Cimientos", "29%", `Meter` en `closeTo(2 / 7)`, "Día 2 de 7 · pendiente hoy" y borde normal. "Estado de 3 días" es: las dos casillas tildadas, chip "Estructura", "43%", `Meter` en `closeTo(3 / 7)`, "Día 3 de 7 · cumplido hoy" (y "Día 2 de 7 · pendiente hoy" con `findsNothing`) y borde de cumplido. En los dos, `tester.widget<HabitCard>(…).detail` es `same(containerOf(tester).read(habitDetailProvider))`.

**Criterios de aceptación (trazados desde requirements.md):**

- Precondición — después de montar y de `expandDrawer` (el cajón arranca plegado): `habitDrawerProvider` en `true` y estado de 2 días.
- 5.4 (badge → tarjeta) — tocar `badgePill`: estado de 3 días, `habitStoreProvider` con `completedCount == 3` y el cajón sigue desplegado (`habitDrawerProvider` en `true`).
- 5.4 (tarjeta → badge) — en otro caso, tocar la casilla de la tarjeta: estado de 3 días y `completedCount == 3`.
- 5.4 (destildar cruzado) — después de tildar con la casilla del badge, tocar la de la tarjeta vuelve al estado de 2 días; y, en otro caso, después de tildar con la de la tarjeta, tocar `badgePill` vuelve al estado de 2 días. En los dos, `completedDates == {2020-12-13, 2020-12-14}`.
- 5.4 (guardado que falla) — `repo.failNext = true` y tocar la casilla de la tarjeta: estado de 2 días (las dos casillas sin tildar), el hábito es `same` al de antes del toque y se ven "No pudimos guardar los cambios." y "Probá de nuevo en un rato." (literales). Después de `await tester.pump(ToastNotifier.visibleFor)` (el aviso ya no se ve, `find.byType(DsToast)` con `findsNothing`, como `4.2 / 4.3` de `checkbox flow`, para que el aviso no tape el badge), `liftBadgeAboveDrawer` y el siguiente toque de `badgePill` (sin falla) dejan el estado de 3 días.
- Diseño — no se agrega código de producción salvo que un caso falle (Decision log); `habit_drawer.dart` y `building_badge_layer.dart` observan `habitDetailProvider` con `ref.watch` y ninguno copia el estado de la otra casilla (lectura del código); los tests de T22 y los previos de `city_app_test.dart` pasan sin cambios en sus chequeos; `tester.takeException()` es `null`; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-28 — Test: subgrupo `5.4 badge and card agree` dentro del grupo `habit drawer` de `test/ui/city_app_test.dart`, con 6 casos: la precondición, badge → tarjeta, tarjeta → badge, los dos destildados cruzados y el guardado que falla. Reutiliza `pumpWith` (con `done: {2020-12-13, 2020-12-14}` y `purpose: ''`), `expandDrawer`, `badgePill` y `liftBadgeAboveDrawer` de T22 sin cambiar sus chequeos. Helpers nuevos del subgrupo: `pumpExpanded`, `tapBadge` (siempre `liftBadgeAboveDrawer` antes del toque), `tapCard` y `expectTwoDayState` / `expectThreeDayState`, que comparten un `expectState` con lo que define la tarea: `BuildingBadge.checked` y `DsCheckbox.value` de la tarjeta, el texto del `DsBadge` dentro de `HabitCard`, el porcentaje, `DsMeter.value` en `closeTo(N / 7)` (y su `valueText`), el pie (y el otro pie con `findsNothing`), `DsCard.tone` (`neutral` o `success`, como T19) y `HabitCard.detail` `same` a `habitDetailProvider`. La casilla de la tarjeta se busca como en T20: `DsCheckbox` dentro de `HabitCard` y se toca su `DsCheckbox.boxKey`. Sin `pumpAndSettle`; cada toque va seguido de `pump()`.
- 2026-12-28 — Rojo no esperado y no hubo: los 6 casos pasan al primer intento. No se tocó código de producción; `habit_drawer.dart` y `building_badge_layer.dart` observan `habitDetailProvider` con `ref.watch` y ninguno copia el estado de la otra casilla (lectura del código).
- 2026-12-28 — Prueba del test (mutación, revertida y `git diff lib/` vacío): `HabitDrawer` leyendo `habitDetailProvider` con `ref.read` en vez de `ref.watch` → falla "badge → tarjeta" (la casilla de la tarjeta sigue sin tildar) y también "tarjeta → badge", los dos destildados cruzados y el guardado que falla (`HabitCard.detail` deja de ser el mismo `HabitDetail` del provider); la precondición pasa, como corresponde.

**Outcome:**

Hecho. Un toque en la casilla del badge o en la de la tarjeta deja las dos casillas, el chip, el porcentaje, la barra, el pie y el borde de la tarjeta en el mismo estado, en los dos sentidos y al destildar; un guardado que falla deja todo como estaba, muestra el aviso y el siguiente toque del badge tilda. Sin código de producción nuevo. 6 tests nuevos en `test/ui/city_app_test.dart`. `flutter analyze` sin issues; 896 tests pasan.

## T26 — `HabitDrawer`: el plegado es el despliegue al revés

**Requisitos:** 2.6 (aclarado el 2026-12-28), 2.7 (que "reducir movimiento" siga en un frame)
**Depende de:** T17 (arrastre, para el caso de arrastre), T19 (contenido desplegado con botón y tarjeta, y con ella T18), T21 (`AnimatedSize`, `motionDuration`, curvas y el camino sin `AnimatedSize` de "reducir movimiento")

**Descripción:**

Hallazgo del usuario en el A55 (T24, paso 2): al plegar, el botón y la tarjeta desaparecen de golpe y después baja la cabeza del cajón. Hoy `HabitDrawer` le pasa el contenido a `DsDrawer` solo con `habitDrawerProvider` en `true`: al plegar lo saca en el mismo frame, el `DsDrawer` se achica de golpe a la fila del título y el `AnimatedSize` (con `alignment: Alignment.topCenter`) baja esa superficie chica dentro de un recuadro que todavía mide el alto desplegado. Al desplegar el contenido está desde el primer frame y el `AnimatedSize` lo va mostrando a medida que crece; el plegado tiene que ser eso mismo, al revés (requirements.md 2.6; design.md, "Gesto y movimiento del cajón", Animación, "Plegado = despliegue al revés").

No alcanza con dejar el contenido hasta el final: `AnimatedSize` solo anima cuando cambia el alto de su hijo, y si el contenido sigue el alto no cambia, no hay animación y `onEnd` nunca llega. Cambio (design.md): mientras se pliega, `HabitDrawer` le sigue pasando el contenido a `DsDrawer` y envuelve el cajón, dentro del `AnimatedSize`, en un `Align(alignment: Alignment.topCenter, heightFactor: altoPlegado / altoDesplegado)`: el hijo informa el alto plegado (el `AnimatedSize` anima hacia él) pero dibuja el cajón entero, que desborda hacia abajo y queda tapado por el recorte del `AnimatedSize`. Los dos altos salen del layout real, como la banda de T16 (por ejemplo, el alto desplegado del `DsDrawer` menos la distancia entre el borde de abajo de `DsDrawer.headerKey` y el borde de abajo del contenido), nunca de un número. En el `onEnd` del `AnimatedSize` saca el contenido y el `Align`; el cajón ya mide el alto plegado y no salta. Sin `AnimationController` propio. Si en medio del plegado se vuelve a desplegar (toque, arrastre o `expand()`), el contenido nunca deja de estar y el cajón crece desde donde estaba. Con "reducir movimiento" no hay `AnimatedSize` ni `onEnd` (T21): plegado no hay contenido, en el mismo frame, también si se enciende en medio de un plegado. Mientras se pliega, el área táctil del cajón ya es la plegada; tocar lo que todavía se ve del contenido no está en el spec y no se agrega nada para bloquearlo ni para habilitarlo.

Las guardas de plegado de T14–T21 leen "sin botón ni tarjeta" después de `pumpAndSettle()` (revisado el 2026-12-28 en `test/ui/habit_drawer_test.dart`), que es después del `onEnd`: no se espera cambiarlas. Si alguna lee la ausencia antes de que termine el plegado, se ajusta solo ese chequeo para leerla al terminar y se anota en el Decision log. Los casos de T21 que leen el `AnimatedSize` (duración, alineación, curvas) y que no hay `AnimatedSize` con "reducir movimiento" siguen igual.

Test: en `test/ui/habit_drawer_test.dart`, grupo `motion` de T21, con sus helpers (`pumpWithHabit`, `titleTop`, `expandedTop`, `animatedSize`, `d`). `topPlegado` y `topDesplegado` se miden como en T21. "Mitad del plegado" es: cajón desplegado y quieto (`expand()` y `pumpAndSettle()`), el cambio a plegado, `await tester.pump()` y `await tester.pump(d ~/ 2)`. El alto desplegado del `DsDrawer` (`tester.getRect(find.byType(DsDrawer)).height`) se mide quieto antes de plegar. Rojo: falla el caso de mitad del plegado porque la `HabitCard` y el `DsButton` ya no están en el árbol (y el `DsDrawer` mide el alto plegado).

**Criterios de aceptación (trazados desde requirements.md):**

- 2.6 (plegar con el toque) — "reducir movimiento" apagado, a mitad del plegado por un toque de la fila: `habitDrawerProvider` ya es `false`, `tester.hasRunningAnimations` es `true`, se ven una vez la `HabitCard` y el `DsButton`, el `DsDrawer` mide su alto desplegado (la superficie no se achicó) y el `top` del título está estrictamente entre `topDesplegado` y `topPlegado`. Al terminar (`await tester.pump(d ~/ 2)` y `pumpAndSettle()`): el `top` es `topPlegado`, la `HabitCard` y el `DsButton` ya no están (`findsNothing`) y el `DsDrawer` mide su alto plegado (el que tenía al montar).
- 2.6 (se tapa desde abajo, como al desplegar) — a mitad del plegado: el borde de arriba del `DsDrawer` coincide con el del `AnimatedSize` de `HabitDrawer` y el `DsDrawer` es al menos tan alto como el `AnimatedSize` (la superficie llena todo lo que se ve: no queda un hueco transparente debajo de la cabeza, que es lo que pasa hoy); el borde de abajo del `AnimatedSize` es el de la pantalla y su alto está estrictamente entre el alto plegado y el desplegado del `DsDrawer`; el `AnimatedSize` recorta (`clipBehavior` distinto de `Clip.none`).
- 2.6 (sin salto al final) — el `top` del título en el último frame del plegado (`await tester.pump(d ~/ 2)` y `await tester.pump()`) es igual al que deja el `pumpAndSettle()` posterior, que ya no tiene contenido: sacar el contenido en el `onEnd` no mueve el cajón.
- 2.6 (vuelta atrás) — a mitad del plegado, `expand()`, `await tester.pump()`: la `HabitCard` y el `DsButton` siguen a la vista (una vez cada uno) y, con `pumpAndSettle()`, el `top` del título es `topDesplegado`, `habitDrawerProvider` es `true` y el `DsDrawer` mide su alto desplegado. Un `collapse()` después de eso pliega con el primer criterio.
- 2.6 (arrastre y provider) — lo mismo que el primer criterio plegando con un arrastre hacia abajo desde el grab handle (como T17, `tester.dragFrom(tester.getCenter(grabber), Offset(0, 200))`) y con `collapse()` desde el provider.
- 2.7 — "reducir movimiento" encendido desde antes de montar, desplegado: tocar la fila y un solo `await tester.pump()` deja `hasRunningAnimations` en `false`, el `top` en `topPlegado` y ni `HabitCard` ni `DsButton` (`findsNothing`). Y encendido en caliente a mitad de un plegado (`set(true)` y `await tester.pump()`): ya no están la `HabitCard` ni el `DsButton` y el `top` es `topPlegado`.
- Diseño — `habit_drawer.dart` no usa `AnimationController`, `SlideTransition`, `SizeTransition`, `DraggableScrollableSheet`, `ClipRect`, `IgnorePointer` ni `AbsorbPointer`, ni altos literales (`SizedBox`/`ConstrainedBox` con alto); el `heightFactor` sale de altos medidos del layout (lectura del código y búsqueda, sin test); los tests de T14–T21 siguen pasando sin cambios en sus chequeos (salvo lo que prevé la Descripción, anotado en el Decision log); los de `bottom_panel_test.dart` y `city_app_test.dart` (T22, T23) pasan; `tester.takeException()` es `null`; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-28 — Tarea nueva por el hallazgo del usuario en T24 (paso 2). Se aclaró 2.6 en requirements.md.
- 2026-12-28 — Test: subgrupo `folding is unfolding in reverse` dentro del grupo `motion` de `test/ui/habit_drawer_test.dart`, con 5 casos: plegar con el toque; arrastre (`tester.dragFrom(tester.getCenter(grabber), Offset(0, 200))`) y `collapse()`; vuelta atrás a mitad del plegado (y un `collapse()` posterior que pliega igual); "reducir movimiento" desde antes de montar; y encendido en caliente a mitad del plegado. Helpers: `pumpUnfolded` (mide `topPlegado`, `topDesplegado` con `expandedTop` de T21, y los altos plegado y desplegado del `DsDrawer`), `foldHalfWay`, `expectHalfFolded` (primer y segundo criterio: contenido una vez, `DsDrawer` con su alto desplegado, `top` entre los dos, borde de arriba del `DsDrawer` igual al del `AnimatedSize`, `DsDrawer` al menos tan alto como él, borde de abajo del `AnimatedSize` en 844, su alto entre los dos altos y `clipBehavior` distinto de `Clip.none`) y `expectFold` (lo anterior más el último frame igual al `pumpAndSettle()` posterior, `topPlegado`, sin contenido y el alto plegado).
- 2026-12-28 — Rojo confirmado: fallan los 3 casos de 2.6 porque a mitad del plegado la `HabitCard` ya no está en el árbol. Los 2 casos de 2.7 ya pasaban (hoy el contenido se va en el mismo frame), como corresponde: son guardas de que el cambio no rompe "reducir movimiento".
- 2026-12-28 — Implementación: `_contentShown` (estado de `HabitDrawer`) pasa a `true` al desplegar y vuelve a `false` en el `onEnd` del `AnimatedSize` si el provider sigue plegado; con "reducir movimiento" (también encendido a mitad del plegado) se pone en `false` en el mismo build. Mientras se pliega con contenido, el cajón con el arrastre va dentro de un `Align(alignment: Alignment.topCenter, heightFactor: altoPlegado / altoDesplegado)` dentro del `AnimatedSize`; en el `onEnd` se sacan el contenido y el `Align`. Los altos se miden en el mismo callback de después del frame que la banda de T16: el desplegado es el alto del `Stack` del cajón con contenido y el plegado es ese alto menos lo que hay entre el borde de abajo de la fila del encabezado y el borde de abajo del contenido (`GlobalKey` en la `Column`). Si todavía no hay altos medidos no hay plegado al que esperar y el contenido se va en el mismo frame, como antes. No hubo salto al final: el último frame del plegado y el `pumpAndSettle()` dan el mismo `top`, exacto.
- 2026-12-28 — **Desvío del ejemplo de design.md:** el borde de abajo de la fila del encabezado no se toma de `DsDrawer.headerKey`, porque en `ds_ui` es `@visibleForTesting` y `flutter analyze` avisa (`invalid_use_of_visible_for_testing_member`). Se usa el borde de abajo del título, el mismo que ya mide la banda de T16 ("la fila del encabezado centra el conteo con el título"). Sigue saliendo del layout real; si esa suposición fallara, el test lo detecta (el alto plegado al terminar y el "sin salto" no coincidirían).
- 2026-12-28 — Los tests de T14–T23 pasan sin cambios en sus chequeos: las guardas de plegado leen "sin botón ni tarjeta" después de `pumpAndSettle()`, ya después del `onEnd`. `habit_drawer.dart` no usa `AnimationController`, `SlideTransition`, `SizeTransition`, `DraggableScrollableSheet`, `ClipRect`, `IgnorePointer`, `AbsorbPointer` ni altos literales (búsqueda).
- 2026-12-28 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico): sacar el contenido apenas se pliega → fallan los 3 casos de 2.6; sin el `Align` → fallan 10 casos (el `AnimatedSize` no anima, `onEnd` no llega y el contenido queda; caen también las guardas de plegado de T14–T21); no sacar el contenido en el `onEnd` → fallan 7 casos; `heightFactor: 1` → fallan 10 casos; ignorar "reducir movimiento" al plegar → fallan los 2 casos de 2.7 de T26 y el de 2.7 de T21.

- 2026-12-28 — Verificado en el A55: el usuario confirma que el plegado ahora se ve bien (el contenido se tapa desde abajo mientras el cajón baja).

**Outcome:**

Hecho. Al plegar, el cajón baja con el botón y la tarjeta a la vista y se van tapando desde abajo, igual que al desplegar pero al revés, sea por toque, arrastre o provider; al terminar se saca el contenido sin que el cajón salte. Si se vuelve a desplegar a mitad, el contenido nunca se va y el cajón sube desde donde estaba. Con "reducir movimiento" (también encendido a mitad del plegado) el contenido se va en el mismo frame. 5 tests nuevos en `test/ui/habit_drawer_test.dart` (45 en el archivo). `flutter analyze` sin issues; 901 tests pasan.

## T27 — `HabitCard`: la tarjeta como la pantalla del diseño

**Requisitos:** 4.1, 4.2, 4.3, 4.4, 4.5 (ubicación), 4.7, 4.8, 4.9, 4.11 (cambiados el 2026-12-28 por decisión del usuario; 4.12, el botón "Ver en el mapa", es de T28)
**Depende de:** T10–T13 (`HabitCard` con `DsCard`, `DsCheckbox`, `DsBadge` y `DsMeter`), T5 y T6 (`stageLabel`, `percentLabel` y `dayProgressLabel`), T19 (el caso 2.5 de `habit_drawer_test.dart` que lee el motivo), T22 (el comentario del motivo largo en `city_app_test.dart`)

**Descripción:**

Cambio pedido por el usuario en T24 (paso 2) y aprobado el 2026-12-28: la tarjeta tiene que quedar como `sources/screenshots/Home - drawer desplegado@2x.png`, adaptada al MVP (requirements.md, Requirement 4; design.md, `HabitCard`; `context/decisions.md`, 2026-12-28). Esta tarea reacomoda lo que la tarjeta ya muestra y saca lo que deja de mostrarse; el botón nuevo "Ver en el mapa" (4.12) llega en T28. Todo pasa en `lib/ui/habit_card.dart`; los tests que cambian son lecturas de la misma tarjeta.

`HabitCard` reparte las partes de `DsCard` (`outlined`, tono sin cambios) así:

- `leading`: el `MergeSemantics` + `Semantics` + `DsCheckbox` `lg` de T13, sin cambios.
- `title`: `Text(detail.name)`, sin cambios.
- `description`: `Text(dayProgressLabel(detail.completedDays, completedToday: detail.completedToday))`, sin estilo propio: el estilo lo pone `DsCard` (el mismo que tenía "Edificio residencial", 14/20/400 `text.muted`).
- `trailing`: `DsBadge(child: Text(stageLabel(detail.stage)))`, sin `icon` y sin el `Align` de T11. `DsCard` (pin `8feee55`) arma el encabezado como una fila: `leading`, el título y la descripción en un `Expanded` y `trailing` al final, `spacing.16`; el chip queda con su propio ancho, a la derecha.
- `child`: el `DsMeter` de T11 sin `label` (`value: detail.progress`, `min: 0`, `max: 1`, `showValue: true`, `valueText: percentLabel(detail.percent)`), directo, sin el `Column` ni el motivo. `DsMeter` sin `label` y con `showValue` sigue dibujando la fila de arriba del riel, con el valor al final.
- `footer`: ninguno en esta tarea (el pie con el día, la campana y la hora se va; T28 pone ahí el botón).

Se borran de `habit_card.dart`: `buildingTypeLabel`, el motivo y su estilo, el `Row` del pie con la campana y `reminderLabel`, el `Align` del chip, el ícono `LucideIcons.building` y los imports que queden sin uso (`lucide_icons_flutter`, `app_text_styles.dart`, `ds_theme.dart` y `ds_tokens`, si `flutter analyze` los marca). El comentario de la clase se actualiza al reparto nuevo, y el de `dayProgressLabel` en `habit_detail_texts.dart` deja de decir "Footer of the card". No se toca `HabitDetail` ni el dominio: `purpose` y `reminder` los usan el formulario, el guardado y sus tests. `buildingTypeLabel` y `reminderLabel` quedan sin uso en `lib/ui/` fuera de sus tests: no se borran en esta tarea (lo decide el usuario; se anota en el Outcome). Si `DsCard` no acepta `trailing` junto con `leading`, `title` y `description` en la misma fila, o `DsMeter` exige `label`, es un hueco del spec: se frena y se pregunta al usuario.

**Test:** en `test/ui/habit_card_test.dart`, con `pumpCard` y el helper del detalle de T10–T13 sin cambios (el motivo por defecto sigue siendo `_purpose`). Rojo: fallan los casos nuevos o cambiados de abajo (por ejemplo, el día no está dentro de `DsCard.headerKey`, el chip tiene ícono y `DsMeter.label` no es `null`). Cambios por grupo:

- `header and purpose` pasa a llamarse `header`:
  - "4.1" cambia: se ven una vez `'Leer 20 minutos'` y `'Día 0 de 7 · pendiente hoy'`, los dos dentro de `DsCard.headerKey`, el borde de arriba del día por debajo del borde de abajo del nombre; `'Edificio residencial'` con `findsNothing`.
  - "4.2" cambia: con el motivo de 90 caracteres, `find.text(longPurpose)` con `findsNothing` (y el detalle lo sigue teniendo: `detail.purpose == longPurpose`).
  - "4.3" cambia: el alto de la tarjeta con `_purpose` y con motivo vacío es el mismo, y ningún `Text` de la tarjeta está vacío o es solo espacios.
  - **Se borra** "the purpose has the body style in text.default": el motivo ya no se muestra (4.2), no hay estilo que probar.
  - Nuevo: el texto del día tiene el estilo de la descripción de `DsCard` (14/20/400 `text.muted`, leído del `RichText` como el caso de estilo del pie que se borra).
- `style`: sin cambios (el borde y la superficie no cambian).
- `stage, percent and meter`:
  - "4.4" cambia: con N = 0, 3 y 6, hay un solo `DsBadge` en la tarjeta, dentro de `DsCard.headerKey`, con el nombre del estado; su `icon` es `null` y no hay ningún `Icon` dentro del chip; `DsMeter.label` es `null` y no hay `DsMeter.labelKey` (`findsNothing`).
  - "4.11" cambia: se quita la lectura del ícono `building`; el resto igual.
  - "location: chip at the start, percent at the end, bar below" cambia: el chip queda a la derecha del nombre y del día (su borde izquierdo a la derecha del borde derecho de los dos), comparte fila con el nombre (su centro vertical dentro del alto del encabezado) y su borde derecho coincide con el borde derecho del `DsMeter`; el chip tiene su propio ancho (menos de la mitad del `DsMeter`); el porcentaje sigue con el borde derecho en el del `DsMeter` y arriba del riel, y el borde de arriba del riel queda por debajo del borde de abajo del chip.
  - **Se borra** "location: the same gap below the purpose or the header": ya no hay motivo que separe el encabezado del `DsMeter`. Lo reemplaza un caso nuevo: el borde de arriba del `DsMeter` queda `DsSpacing.s8` debajo del borde de abajo de `DsCard.headerKey` (la separación de las partes de `DsCard`), con motivo y sin motivo.
  - "4.5", "4.6" y "the DS look" sin cambios. "the meter is announced once, by the stage, with the percent" cambia: `DsMeter` (pin `8feee55`) anuncia un solo nodo con `value: valueText` y, sin `label`, sin etiqueta; el nodo de `DsMeter.rootKey` cumple `isSemantics(value: '43%')` con la etiqueta vacía, hay un solo nodo visible con valor `'43%'` y ninguno con la etiqueta `'Estructura'` y valor (el chip ya no nombra la barra). Que el lector lea "Estructura" desde el chip se comprueba con `find.bySemanticsLabel(RegExp('Estructura'))` (al menos uno); si queda unido a otro texto del encabezado en el mismo nodo, se anota en el Decision log.
- `footer and border` pasa a llamarse `day and border`:
  - "4.7" y "4.8" cambian: el texto del día se busca dentro de `DsCard.headerKey` (no en el pie); el borde igual.
  - **Se borran** "4.9: one bell and the reminder time in 24 h", "4.9: day on the left, bell and time on the right, one row", "order: the footer is below the meter" y "style: 14/20/400 text.muted, bell of size.16 in text.subtle": el día ya no está en el pie, la campana y la hora ya no se muestran (4.9) y el estilo del pie del 2026-12-27 está reemplazado (el estilo del día lo cubre el caso nuevo de `header`). Los reemplaza un caso de 4.9: con `ReminderTime(8, 0)` y `ReminderTime(21, 30)`, ningún `Icon` con `LucideIcons.bell` en la tarjeta y `'08:00'` / `'21:30'` con `findsNothing`.
- `checkbox`: "location: inside the header, left of the name, same row" cambia solo el texto que lee: `'Día 0 de 7 · pendiente hoy'` en lugar de `'Edificio residencial'`. El resto del grupo sin cambios (6.2 y 6.3 incluidos: la tarjeta no suma puntos de toque).

Tests de otros archivos (solo sus lecturas, sin cambiar la intención):

- `test/ui/habit_drawer_test.dart`: en el caso 2.5 de T19, `expect(find.text(purpose90), findsOneWidget)` pasa a `findsNothing` (el motivo ya no se ve); la comparación de altos con y sin motivo sigue (ahora la diferencia es 0) y el margen de abajo no cambia. En esta tarea sigue habiendo un solo `DsButton` en el cajón: los finders de "Construir nuevo hábito" no cambian (los adapta T28).
- `test/ui/city_app_test.dart` (T22, T23): no se espera cambiar chequeos. T23 lee el chip como `DsBadge` dentro de `HabitCard`, el porcentaje, `DsMeter.value` y `valueText`, el texto del día con `find.text` y `DsCard.tone`, y todo eso sigue igual. El motivo de 90 caracteres de T22 ya no hace más alto el cajón; se deja (solo el comentario "the tallest drawer" queda viejo y se corrige).
- `test/ui/bottom_panel_test.dart`, `test/ui/building_badge_test.dart` y `test/ui/habit_detail_texts_test.dart`: sin cambios.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.1 — dentro de `DsCard.headerKey` se ven una vez el nombre y, debajo, el texto del día; "Edificio residencial" no se ve.
- 4.2 — con un motivo de 90 caracteres, el motivo no se ve.
- 4.3 — la tarjeta mide lo mismo con motivo y sin motivo, y no tiene `Text` vacíos.
- 4.4 — con N = 0, 3 y 6, un solo `DsBadge` dentro de `DsCard.headerKey`, a la derecha del nombre y del día y con su borde derecho en el del `DsMeter`, con "Parcela marcada", "Estructura" y "Techo y vidrios", sin ícono (`icon == null`, ningún `Icon` dentro); `DsMeter.label` es `null`.
- 4.5 (ubicación) — el porcentaje es el valor del `DsMeter` sin etiqueta, alineado a la derecha y arriba del riel; el `DsMeter` queda `DsSpacing.s8` debajo del encabezado.
- 4.7 / 4.8 — "Día N de 7 · cumplido hoy" o "pendiente hoy" dentro de `DsCard.headerKey`, con el estilo de la descripción de `DsCard`; el borde sigue a `detail.completedToday` (los casos de `style` pasan sin cambios).
- 4.9 — ni la campana ni la hora se ven.
- 4.11 — con N = 7, "Inaugurado" sin ícono, "100%" y la barra llena.
- Lector — el `DsMeter` se anuncia como un solo nodo con el porcentaje como valor y sin el nombre del estado como etiqueta.
- Diseño — `habit_card.dart` usa `dayProgressLabel`, `stageLabel` y `percentLabel`, sin literales; no usa `buildingTypeLabel`, `reminderLabel`, `detail.purpose`, `detail.reminder`, `LucideIcons`, `AppTextStyles`, `Align`, `Row`, `Column`, `Icon`, `Container`, `DecoratedBox` ni `BoxDecoration` (lectura del código y búsqueda); sigue sin importar `flutter_riverpod` ni ningún provider; `lib/domain/` y `lib/game/habit/habit_detail.dart` sin cambios; los casos de `checkbox` (salvo la lectura de ubicación de arriba) y de `style` pasan sin cambios; los de `habit_drawer_test.dart` (con el cambio de 2.5), `city_app_test.dart`, `bottom_panel_test.dart` y `building_badge_test.dart` pasan; `tester.takeException()` es `null`; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-28 — Firma real de `ds_ui`: la app consume `ds_ui` por git con el pin `8feee55` (no por ruta; no hay `pubspec_overrides.yaml`), así que se leyó esa copia (caché de pub). `DsCard` arma el encabezado como `Row`: `leading`, título y descripción en un `Expanded` y `trailing` al final, `spacing.16`, centrados en vertical; la descripción toma 14/20/400 `text.muted`. `DsMeter` acepta `label` nulo y, con `showValue`, dibuja la fila con un `Expanded` vacío y el valor al final. `DsBadge` acepta `icon` nulo. No hay hueco del spec.
- 2026-12-28 — Test: en `test/ui/habit_card_test.dart`, `header and purpose` pasa a `header` y `footer and border` a `day and border`. Se borraron los 6 casos que lista la tarea: "the purpose has the body style in text.default" (el motivo ya no se muestra), "location: the same gap below the purpose or the header" (ya no hay motivo entre el encabezado y la barra), "4.9: one bell and the reminder time in 24 h", "4.9: day on the left, bell and time on the right, one row", "order: the footer is below the meter" y "style: 14/20/400 text.muted, bell of size.16 in text.subtle" (el día ya no está en el pie y la campana y la hora no se muestran). Se agregaron 3: el estilo del día (de la descripción de `DsCard`), el `DsMeter` a `DsSpacing.s8` del encabezado con motivo y sin motivo, y 4.9 sin campana ni hora (08:00 y 21:30). Cambiaron 4.1, 4.2, 4.3, 4.4, 4.11, la ubicación del chip, el anuncio de la barra, 4.7, 4.8 y la lectura de ubicación de la casilla (el día en lugar de "Edificio residencial").
- 2026-12-28 — Tests de otros archivos: en el caso 2.5 de T19 (`habit_drawer_test.dart`), `find.text(purpose90)` pasa a `findsNothing` y `expect(cardWith.height, greaterThan(cardWithout.height))` pasa a `expect(cardWith.height, cardWithout.height)` (la tarea dice que la diferencia ahora es 0; con `greaterThan` el caso no podía pasar); la comparación de los altos del cajón y el margen de abajo siguen igual. En `city_app_test.dart` solo se corrigió el comentario "the tallest drawer" de T22; ningún chequeo cambió.
- 2026-12-28 — Rojo confirmado: fallan 12 casos por lo esperado: "Edificio residencial" sigue a la vista (4.1); el motivo se ve (4.2) y la tarjeta mide 200 con motivo y 172 sin él (4.3); no hay `DsBadge` dentro de `DsCard.headerKey` (4.4); el chip queda a la izquierda del nombre (ubicación); el `DsMeter` está a 36 del encabezado y no a 8; el `DsMeter` se anuncia con la etiqueta "Estructura"; el día no está dentro de `DsCard.headerKey` (4.7, 4.8 y la ubicación de la casilla); la campana está en la tarjeta (4.9); y el motivo de 90 caracteres se ve en el cajón (2.5 de T19). El caso nuevo del estilo del día ya pasaba (el pie usaba el mismo 14/20/400 `text.muted`), como corresponde: es guarda del estilo que ahora pone `DsCard`.
- 2026-12-28 — Implementación: `description` es el texto del día sin estilo propio, `trailing` es `DsBadge` sin `icon`, `child` es el `DsMeter` sin `label` (`showValue: true`, `valueText: percentLabel(...)`) y no hay `footer`. Se sacaron los imports de `ds_tokens`, `lucide_icons_flutter`, `app_text_styles.dart` y `ds_theme.dart`. Se actualizaron el comentario de la clase y el de `dayProgressLabel`. `habit_card.dart` no usa `buildingTypeLabel`, `reminderLabel`, `detail.purpose`, `detail.reminder`, `LucideIcons`, `AppTextStyles`, `Align`, `Row`, `Column`, `Icon`, `Container`, `DecoratedBox` ni `BoxDecoration`, ni importa `flutter_riverpod` (búsqueda); `lib/domain/` y `lib/game/` sin cambios.
- 2026-12-28 — Lector: "Estructura" queda en un nodo propio, con esa sola etiqueta (no se une a otro texto del encabezado); se comprobó con un test descartable y se dejó en el caso `find.bySemanticsLabel(RegExp('Estructura'))`.
- 2026-12-28 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico por hash): ícono `building` en el chip → falla 4.4; el chip como `label` del `DsMeter` (sin `trailing`) → fallan 4.4, la ubicación y el anuncio de la barra; mostrar el motivo arriba del `DsMeter` → fallan 4.2, 4.3, el `spacing.8`, el 2.5 de T19 y 5 casos de T22 en `city_app_test.dart` (el cajón vuelve a ser más alto); pie con la campana y la hora → falla 4.9; "Edificio residencial" como descripción → fallan 4.1, el estilo del día, 4.7, 4.8, la ubicación del chip y de la casilla, y los de T19 y T23 que leen el día.

**Outcome:**

Hecho. La tarjeta queda como la pantalla del diseño: casilla, nombre y, debajo, "Día N de 7 · cumplido/pendiente hoy" en el encabezado de `DsCard`, con el chip del estado (sin ícono) a la derecha; abajo, el `DsMeter` sin etiqueta con el porcentaje arriba a la derecha. No se muestran el tipo de edificio, el motivo, la campana ni la hora, y la tarjeta no tiene pie (el botón llega en T28). En `test/ui/habit_card_test.dart` se borraron 6 casos y se agregaron 3; se adaptaron el 2.5 de T19 en `habit_drawer_test.dart` y un comentario de T22 en `city_app_test.dart`. `flutter analyze` sin issues; 898 tests pasan (901 − 6 + 3). `buildingTypeLabel` y `reminderLabel` (en `habit_detail_texts.dart`) quedan sin uso en `lib/`; `reminderLabel` solo lo usa su test y `buildingTypeLabel` no lo usa nada. No se borraron: lo decide el usuario.

## T28 — `HabitCard`: botón "Ver en el mapa" deshabilitado

**Requisitos:** 4.12 (agregado el 2026-12-28 por decisión del usuario)
**Depende de:** T27 (la tarjeta nueva, sin `footer`; hecha), T18 (`DsButton` deshabilitado y cómo se prueba), T13 (los casos 6.2 y 6.3 de la tarjeta), T16, T19–T21 y T26 (los tests de `habit_drawer_test.dart` cuyos finders de "Construir nuevo hábito" hay que adaptar)

**Descripción:**

`HabitCard` pasa a tener `footer: DsButton(variant: DsButtonVariant.ghost, size: DsButtonSize.sm, onPressed: null, child: const Text(viewOnMapLabel))`, sin `icon` (design.md, `HabitCard`; `context/decisions.md`, 2026-12-28). Es la única parte que falta: después de T27 `habit_card.dart` arma `leading`, `title`, `description`, `trailing` y `child`, y no tiene `footer`. Se actualiza el comentario de la clase (hoy dice que debajo del encabezado solo está el `DsMeter`). Se agrega `const viewOnMapLabel = 'Ver en el mapa'` a `habit_detail_texts.dart`, con su comentario (texto decidido por el usuario; no está en el `Content System`; `context/decisions.md`, 2026-12-28). "Ver en el mapa" no tiene comportamiento: `HabitCard` no recibe un callback nuevo.

Firma real (`ds_ui` por git, pin `8feee55`, leída de la caché de pub al planificar): `DsCard` pone el `footer` en un `Align(key: DsCard.footerKey, alignment: AlignmentDirectional.centerEnd)` al final de su columna (`spacing.8`, `CrossAxisAlignment.stretch`), así que el botón queda `spacing.8` debajo del `DsMeter`, con su propio ancho y a la derecha; no se agrega `Align` ni `Row`. `DsButton` `sm` mide `size.32` de alto (`tapTargetSize: shrinkWrap`) y, con `onPressed: null`, envuelve el `TextButton` en `Opacity(DsOpacity.o40)` y no tiene acción de toque; la guía de zona táctil solo mide nodos con acción `tap`, así que el botón no cuenta. No se espera hueco del spec.

Con el botón, la tarjeta crece `spacing.8` + `size.32` (40) y el cajón desplegado con ella. Sigue más bajo que antes de T27 con el motivo largo de T22 (encabezado, motivo de 2 o más líneas, barra y pie), así que los casos de T22 en `city_app_test.dart` deberían pasar; si alguno falla por el alto, es un hueco del spec: se frena y se pregunta al usuario.

Con el botón, el cajón desplegado tiene dos `DsButton`. En `test/ui/habit_drawer_test.dart` hay 20 apariciones de `find.byType(DsButton)`. Se agrega un helper del archivo que encuentra el botón del cajón, `find.ancestor(of: find.text('Construir nuevo hábito'), matching: find.byType(DsButton))`, y pasan a él las 13 que esperan un botón: las de las líneas 153, 156, 161, 166, 187, 202, 225, 342, 480, 803, 1138 y 1247 (`findsOneWidget`, `inDrawer(...)`, `find.descendant(of: ...)`, `tester.widget<DsButton>` y `getRect`), y el helper `button()` del grupo `title row` (línea 611, que se usa 6 veces), que pasa a devolver el helper nuevo. Las 7 `find.byType(DsButton)` sueltas con `findsNothing` (líneas 119, 182, 191, 822, 1183, 1278 y 1290: plegado, sin tarjeta) quedan como están: siguen valiendo y dicen más (ningún botón). Ningún caso cambia qué comprueba. Los números de línea son de después de T27; si se corrieron, vale la regla, no el número.

**Test:** en `test/ui/habit_card_test.dart`, grupo nuevo `view on map`, con `pumpCard` y `_detail` sin cambios; en `test/ui/habit_detail_texts_test.dart`, un caso de `viewOnMapLabel`. El botón se busca con `find.descendant(of: _card, matching: find.byType(DsButton))`; el aspecto deshabilitado, con los `Opacity` ancestros del texto, como el 3.1 de T18. Los casos de semántica usan `tester.ensureSemantics()` con `handle.dispose()` al final y `_visible` (el filtro `!isMergedIntoParent`), como el grupo `checkbox`. Rojo: el test no compila porque `viewOnMapLabel` no existe; con la constante agregada y sin el `footer`, fallan los casos de la tarjeta porque no hay `DsButton` en ella.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.12 (botón) — un solo `DsButton` en la tarjeta, con `'Ver en el mapa'` una vez dentro de él; `tester.widget<DsButton>` tiene `variant == DsButtonVariant.ghost`, `size == DsButtonSize.sm`, `onPressed == null` e `icon == null`; ningún `Icon` dentro del botón; entre los `Opacity` ancestros del texto hay uno con `DsOpacity.o40`; `viewOnMapLabel == 'Ver en el mapa'`.
- 4.12 (ubicación, con `tester.getRect`) — el `DsButton` está dentro de `DsCard.footerKey`; su borde de arriba queda `DsSpacing.s8` debajo del borde de abajo del `DsMeter` (debajo de la barra) y su borde derecho coincide con el borde derecho del `DsMeter` (a la derecha); su alto es `DsSize.s32` y su ancho es menor que la mitad del `DsMeter` (no se estira).
- 4.12 (no hace nada) — con un `onToggle` que cuenta llamadas: `await tester.tap(find.text('Ver en el mapa'), warnIfMissed: false)` y `await tester.pump()` no lanzan (`tester.takeException()` es `null`), `onToggle` no se llamó y la tarjeta sigue igual (el valor de la casilla y el texto del día no cambian). Que tampoco cambie el hábito, ni aparezca un aviso, ni se pliegue el cajón está asegurado porque el botón no tiene callback (lectura del código; el cajón no le pasa nada a la tarjeta por él).
- 4.12 (lector) — `tester.getSemantics(find.bySemanticsLabel('Ver en el mapa'))` cumple `isSemantics(label: 'Ver en el mapa', isButton: true, hasEnabledState: true, isEnabled: false, hasTapAction: false)`; `_visible((d) => d.label == 'Ver en el mapa')` encuentra uno solo.
- Cajón — en `test/ui/habit_drawer_test.dart` las 13 apariciones de arriba pasan al helper del botón del cajón y las 7 `findsNothing` quedan igual; cada caso comprueba lo mismo que antes. Caso nuevo en el grupo `card`: desplegado, dentro de la `HabitCard` del cajón hay un `DsButton` con "Ver en el mapa", y en el cajón hay dos `DsButton` (el de "Construir nuevo hábito" fuera de la tarjeta y arriba de ella; los casos de 3.1 de T18 y T19 siguen pasando).
- Zona táctil — siguen pasando sin cambios el caso 6.3 de T13 (`habit_card_test.dart`) y el 6.3 de T16 (`habit_drawer_test.dart`) con `meetsGuideline(iOSTapTargetGuideline)`, y el de 6.2 de T13 que cuenta un solo nodo visible con acción `tap` en la tarjeta (el botón deshabilitado no tiene acción). Si alguno falla por el botón, es un hueco del spec: se frena y se pregunta al usuario; no se agranda el botón a mano.
- Diseño — el botón es `DsButton` de `ds_ui`, sin `TextButton`, `ElevatedButton`, `ButtonStyle`, `Opacity`, `Align`, `Row`, `Container`, `DecoratedBox` ni `BoxDecoration` hechos a mano (búsqueda, sin test); `habit_card.dart` usa `viewOnMapLabel`, sin el literal, y no le pasa un `onPressed` distinto de `null` (lectura del código); sigue sin importar `flutter_riverpod` ni ningún provider; los demás casos de `habit_card_test.dart` (incluidos 4.3 sin `Text` vacíos y los de ubicación del chip y del `DsMeter`) pasan sin cambios; los de `city_app_test.dart` (T22, T23), `bottom_panel_test.dart` y `building_badge_test.dart` pasan sin cambios; `tester.takeException()` es `null`; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-28 — Firma real de `ds_ui` (pin `8feee55`, caché de pub): `DsButton` tiene `onPressed` (requerido, nulo lo deshabilita), `child`, `variant`, `size` e `icon`; `sm` mide `size.32` con `tapTargetSize: shrinkWrap`, y deshabilitado se envuelve en `Opacity(DsOpacity.o40)`. `DsCard` pone el `footer` en `Align(key: DsCard.footerKey, alignment: AlignmentDirectional.centerEnd)` al final de su columna (`spacing.8`). Coincide con lo planificado; no hay hueco del spec.
- 2026-12-28 — Test: en `test/ui/habit_card_test.dart`, grupo nuevo `view on map` con 4 casos: el botón (`ghost`, `sm`, `onPressed` y `icon` nulos, sin `Icon`, `DsOpacity.o40`, `viewOnMapLabel`), la ubicación (dentro de `DsCard.footerKey`, `DsSpacing.s8` debajo del `DsMeter`, borde derecho en el del `DsMeter`, alto `DsSize.s32`, ancho menor que la mitad del `DsMeter`; con motivo y sin motivo), el toque que no hace nada y el anuncio como botón deshabilitado. En `test/ui/habit_detail_texts_test.dart`, grupo `viewOnMapLabel` con un caso. En `test/ui/habit_drawer_test.dart`, el helper de archivo `buildNewHabitButton()` (`find.ancestor` del texto "Construir nuevo hábito" con tipo `DsButton`); pasaron a él las 12 apariciones de las líneas listadas y el helper `button()` del grupo `title row`; las 7 `findsNothing` quedaron igual. Caso nuevo en `card`: dentro de la `HabitCard` del cajón hay un `DsButton` con "Ver en el mapa", hay dos `DsButton` en el cajón y el de "Construir nuevo hábito" está fuera de la tarjeta y arriba de ella.
- 2026-12-28 — Rojo confirmado en dos fases. Primera: `habit_card_test.dart` y `habit_detail_texts_test.dart` no compilan porque `viewOnMapLabel` no existe; en `habit_drawer_test.dart` falla solo el caso nuevo de `card` (no hay botón "Ver en el mapa"), y los 13 finders adaptados pasan (con un solo botón, el helper encuentra el mismo). Segunda, con la constante y sin el `footer`: fallan los 4 casos de `view on map` (no hay `DsButton` en la tarjeta) y el caso nuevo del cajón.
- 2026-12-28 — Implementación: `footer: const DsButton(variant: DsButtonVariant.ghost, size: DsButtonSize.sm, onPressed: null, child: Text(viewOnMapLabel))`, sin `icon`, y `viewOnMapLabel` en `habit_detail_texts.dart` con su comentario. El `footer` va antes del `child` en la llamada porque el lint `sort_child_properties_last` pide `child` al final; el orden en pantalla lo pone `DsCard`. Se actualizó el comentario de la clase. Sin `Align`, `Row`, `Opacity` ni estilos a mano; sin `flutter_riverpod`. T22 y T23 de `city_app_test.dart` pasan sin cambios (el cajón crece 40 y no choca con nada): no hubo hueco del spec.
- 2026-12-28 — Prueba del test (mutaciones, revertidas y archivo verificado idéntico por hash): botón habilitado (`onPressed` con una función vacía) → fallan el botón y el anuncio de 4.12, el 6.2 de T13 (dos nodos con `tap` en la tarjeta), el 6.3 de T13 y el 6.3 de T16 en el cajón (un botón habilitado de 32 de alto no cumple la guía de zona táctil); con ícono → falla el caso del botón; `primary` → falla el caso del botón; `md` → fallan el caso del botón y la ubicación (alto 36); sin `footer` → fallan los 4 casos de `view on map` y el caso nuevo del cajón.

**Outcome:**

Hecho. La tarjeta tiene abajo a la derecha, `spacing.8` debajo de la barra, el `DsButton` "Ver en el mapa" (Ghost, `sm`, sin ícono), deshabilitado y sin acción, que el lector anuncia como botón deshabilitado. Se agregaron 6 casos (4 en `habit_card_test.dart`, 1 en `habit_detail_texts_test.dart` y 1 en `habit_drawer_test.dart`) y se adaptaron los finders de "Construir nuevo hábito" en `habit_drawer_test.dart` sin cambiar qué comprueban. `flutter analyze` sin issues; 904 tests pasan (898 + 6). En `context/design-system.md`, las filas de la tarjeta y de "Ver en el mapa" dejan de decir "falta T27" y "pendiente: T28"; siguen en "pendiente" hasta el cierre de T24.

## T24 — Verificación en el A55

**Requisitos:** 7.1, 7.2 (y el hallazgo a revisar de `context/decisions.md`, 2026-12-22: "la animación de obra puede quedar en parte detrás del cajón (se revisa en el A55)")
**Depende de:** T1–T23 y T25–T28 (con ellas T13 y P1–P6)

**Descripción:**

Tarea sin test automático (requirements.md, Requirement 7; design.md, Estrategia de testing, "Integración: verificación manual en el A55"). Cubre lo que los tests no pueden ver: el cajón en el teléfono real, comparado con la pantalla del diseño, y cómo convive con la animación de obra del mapa. Los pasos los hace el usuario, que no es desarrollador: quien ejecuta la tarea los guía **de a uno**, en palabras simples (qué tocar y qué mirar), espera la respuesta antes del siguiente, anota cada respuesta en el Decision log y resume en el Outcome. Como en T30 de `docs/specs/2026-12-17-building-stages/tasks.md`.

Antes de empezar (lo hace quien guía, no el usuario):

- **No se pierde el hábito real.** No se borran los datos de la app. Si hace falta cambiar los días del hábito (ver el paso 1), primero se copia el archivo guardado (`shared_prefs/FlutterSharedPreferences.xml`, con `adb shell run-as`, a un archivo del scratchpad, fuera del repo) y al final se restaura con la app cerrada (`am force-stop`), como en el Decision log de T30 de building-stages.
- **App al día.** `flutter run` en el A55 con la rama de la feature (debug alcanza: no se miden fps). Confirmar que se instaló la versión nueva (el cajón aparece abajo); en T30 de building-stages una vez quedó instalado un APK viejo.
- **Ningún cambio en `lib/`, `test/` ni `android/`** durante la prueba.

Pasos (entre paréntesis, el criterio; al usuario se le dice solo qué hacer y qué mirar):

1. **Punto de partida.** Abrir la app. Abajo de la pantalla se ve el cajón plegado: una rayita arriba, "Ver mis edificios" a la izquierda y "1 edificio" a la derecha. Preguntar al usuario cuántos días lleva su hábito y si hoy ya lo cumplió. Si hoy ya está cumplido, la prueba lo destilda y lo vuelve a tildar (queda igual que antes). Si el edificio ya está inaugurado (7 días, casilla gris que no responde), con ese hábito no se puede sumar un día: quien guía copia el archivo guardado (ver "Antes de empezar") y le carga al hábito 3 días hasta ayer, y lo restaura en el paso 6.
2. **Desplegar (7.1).** Tocar "Ver mis edificios". El cajón sube deslizándose (o de golpe, si el teléfono tiene "Quitar animaciones" encendido: se anota cómo está) y muestra el botón "Construir nuevo hábito" y la tarjeta del hábito. El usuario lee en voz alta el chip, el porcentaje y el texto de abajo a la izquierda ("Día N de 7 · …"); se anotan. Si hoy ya estaba cumplido, tocar ahora la casilla grande de la tarjeta para destildarla, comprobar que el texto pasa a "pendiente hoy", y anotar de nuevo los valores.
3. **Tildar desde la tarjeta (7.1 y hallazgo de `decisions.md`).** Tocar la casilla grande de la tarjeta y **no tocar nada más** durante unos 5 segundos. El usuario mira y responde:
   - ¿El cajón sigue abierto? (tiene que seguir abierto).
   - ¿La tarjeta muestra un día más? El texto de abajo pasa a "Día N+1 de 7 · cumplido hoy", el chip y el porcentaje cambian al estado siguiente, la barra crece y el borde de la tarjeta se pone verde.
   - ¿Se ve el edificio y la animación de obra (camión, polvo, rebote) por encima del cajón, o el cajón la tapa toda o en parte? ¿Se ve la casilla del badge (la etiqueta con el nombre debajo del edificio), tildada? Si algo queda tapado, el usuario dice si le molesta. La respuesta se anota en el Decision log; no hace fallar la tarea (`decisions.md` ya acepta que la animación quede en parte detrás del cajón). Si al usuario le molesta, va al Outcome como decisión pendiente para él, sin cambiar código en esta tarea.
4. **Plegar y mirar el mapa (7.1).** Tocar "Ver mis edificios" otra vez. El cajón baja. En el mapa, el edificio está en el estado nuevo (el del chip del paso 3) y la casilla del badge está tildada. Si el edificio quedó fuera de la pantalla, el usuario arrastra el mapa con un dedo para encontrarlo.
5. **Comparar con la pantalla del diseño (7.2).** Desplegar de nuevo y poner al lado la imagen `sources/screenshots/Home - drawer desplegado@2x.png` (quien guía se la muestra o se la manda al teléfono). El usuario confirma, de arriba hacia abajo, que están en el mismo orden y con el mismo estilo (cambiado el 2026-12-28 por T27 y T28: la tarjeta sigue la pantalla): rayita; "Ver mis edificios" y "1 edificio" en la misma fila; botón naranja ancho con "+" y "Construir nuevo hábito", atenuado; tarjeta con la casilla grande a la izquierda, el nombre y debajo "Día N de 7 · cumplido hoy / pendiente hoy", y a la derecha el chip con el nombre del estado, sin ícono; el porcentaje a la derecha, arriba de la barra; la barra; y abajo a la derecha "Ver en el mapa", atenuado. Tocar "Construir nuevo hábito" y "Ver en el mapa" no hace nada (3.2, 4.12). Diferencias que **no** son fallas (fuera de alcance): no está el botón flotante "+ Crear hábito" y hay una sola tarjeta. Cualquier otra diferencia (también textos distintos de la pantalla, como "Construir nuevo hábito" o "Día N de 7") se anota en el Decision log y se le pregunta al usuario si es una falla.
6. **Cierre (lo hace quien guía).** Si en el paso 1 se cambiaron los días, restaurar el archivo guardado con la app cerrada y abrirla: el hábito vuelve a como estaba. Si se usó el hábito real y antes de la prueba hoy no estaba cumplido, preguntar al usuario si quiere dejarlo tildado (lo hizo en el paso 3) o destildarlo. `git status` sin cambios en `lib/`, `test/` ni `android/`. `flutter analyze && flutter test`.

Al cerrar la tarea, si todo lo de arriba pasó, se actualiza `context/` (commits `docs(context): ...` propios, separados del de `tasks.md`; `progress.md` también se commitea):

- `context/design-system.md`, "Adopción de ds_ui": las siete filas de esta feature (con "Botón «Ver en el mapa» (deshabilitado)", agregada el 2026-12-28) —"Cajón «Ver mis edificios»", "Botón «Construir nuevo hábito» (deshabilitado)", "Tarjeta del hábito, con borde de estado", "Casilla grande de la tarjeta", "Chip de estado del edificio, con ícono" y "Barra de progreso de la tarjeta"— pasan a "conectado (fecha)"; en cada una, la columna "Widget de `ds_ui`" lleva el nombre real del widget usado (el que quedó en los Decision log de T10–T21), "Archivo" pierde "(todavía no existe)", y en la tarjeta y el chip "Componente del DS" lleva el nombre que les dio el DS (P5, P6). No se tocan "Ventana inferior del formulario de hábito" ni "Etiquetas y error al guardar del formulario": son de otra feature y siguen pendientes. Si la fila "Detalle del hábito" del inventario todavía dice "Tarjeta y chip: componentes a definir en el DS", se reemplaza por los nombres del DS.
- `context/decisions.md`: en la fila del 2026-12-22 "La casilla de la tarjeta cumple el día igual que la del badge y no pliega el cajón", el "(se revisa en el A55)" se reemplaza por el resultado del paso 3 (por ejemplo "revisado en el A55: no molesta"); si al usuario le molestó, queda como decisión pendiente.
- `context/spec.md`, sección 8 "Features": fila nueva "Detalle del hábito (cajón «Ver mis edificios»)" con el link `[docs/specs/2026-12-22-habit-detail/](../docs/specs/2026-12-22-habit-detail/) (hecha <fecha>)`, después de "Estados 1 a 7 del edificio y animación de avance".
- `context/progress.md`: la feature en "Hecho recientemente", "Estado actual" y "Próximo paso al retomar" al día, y en "Pendientes" lo que haya quedado del paso 3 o del 5.

**Criterios de aceptación (trazados desde requirements.md):**

- 7.1 — en los pasos 3 y 4 el usuario confirma en el A55: después de tildar la casilla de la tarjeta, el cajón sigue desplegado; la tarjeta muestra un día más ("Día N+1 de 7 · cumplido hoy", chip, porcentaje y barra del estado siguiente, borde verde); y, al plegarlo, el edificio del mapa está en ese estado nuevo con la casilla del badge tildada.
- 7.2 — en el paso 5 el usuario confirma que el cajón desplegado coincide en orden y estilo con `sources/screenshots/Home - drawer desplegado@2x.png`, salvo lo fuera de alcance ("+ Crear hábito" y varias tarjetas), con la tarjeta de T27 y "Ver en el mapa" deshabilitado (T28, 4.12); cualquier otra diferencia queda en el Decision log con la respuesta del usuario.
- Hallazgo de `decisions.md` (2026-12-22) — en el paso 3 queda anotado en el Decision log si el cajón desplegado tapa la animación de obra o el badge, y si al usuario le molesta; si le molesta, figura en el Outcome como decisión pendiente para el usuario (no hace fallar la tarea).
- Cierre — el hábito real queda como estaba (o como el usuario eligió en el paso 6), sin datos borrados; `git status` sin cambios en `lib/`, `test/` ni `android/`; `flutter analyze && flutter test` sin issues ni fallas; `context/design-system.md` (siete filas y, si hacía falta, el inventario), `context/decisions.md`, `context/spec.md` y `context/progress.md` actualizados como dice la Descripción, en commits `docs(context): ...`.

**Decision log:**

- 2026-12-28 — Antes de empezar: copia del archivo guardado en el scratchpad (hábito real "leer", 1 día, hoy cumplido). `flutter run` en debug en el A55; app instalada a las 11:07.
- 2026-12-28 — Paso 1: el cajón plegado se ve como se espera (rayita, "Ver mis edificios", "1 edificio").
- 2026-12-28 — Paso 2: el despliegue se desliza bien. **Hallazgo del usuario:** al plegar, el contenido desaparece de golpe y después baja la cabeza del cajón; pide que el plegado sea el mismo movimiento que el despliegue, al revés. Causa: `HabitDrawer` le saca el contenido a `DsDrawer` en el mismo frame en que pasa a plegado, y el `AnimatedSize` achica un cajón ya vacío. Se abre T26 y se aclara 2.6 en requirements.md.
- 2026-12-28 — Paso 2: **Hallazgo del usuario:** la tarjeta tiene que quedar como la pantalla del diseño (`sources/screenshots/Home - drawer desplegado@2x.png`), no como la armó el spec. Cambio de spec en curso (brainstorming). T24 se frena hasta tener T26 y el cambio de la tarjeta; se retoma desde el paso 1.

- 2026-12-28 — Se retoma desde el paso 1 con T26, T27 y T28 hechas. Nueva copia del archivo guardado (hábito "leer", 1 día, hoy cumplido); APK debug instalado con `flutter build apk --debug` y `adb install` (sin `flutter run` en segundo plano, por falta de memoria en la máquina).
- 2026-12-28 — Paso 1: cajón plegado como se espera.
- 2026-12-28 — Paso 2: despliega deslizándose. Hoy estaba cumplido: el usuario destildó la casilla de la tarjeta y se vio "Día 0 de 7 · pendiente hoy", "Parcela marcada" y "0%" (el usuario leyó "Excavación" al principio; la captura mostraba "Parcela marcada", lo correcto con 0 días). El texto del día ocupa dos renglones porque el chip le quita ancho.
- 2026-12-28 — Paso 3 (7.1): al tildar desde la tarjeta el cajón sigue abierto; la tarjeta pasa a "Día 1 de 7 · cumplido hoy", "Excavación", "14%", la barra crece y el borde se pone verde. Hallazgo de `decisions.md` revisado: la animación de obra se ve y el cajón no la tapa.
- 2026-12-28 — Paso 4 (7.1): al plegar, el edificio está en "Excavación" y el badge tildado.
- 2026-12-28 — Paso 5 (7.2): el usuario confirma que el cajón desplegado coincide con `Home - drawer desplegado@2x.png` en orden y estilo, salvo lo esperado (textos del Content System y del MVP, botones deshabilitados, una sola tarjeta, sin cartel de ciudad). El texto del día en dos renglones no es falla (decisión del usuario). El toque de "Construir nuevo hábito" no se probó a mano; lo cubren los tests de T18.
- 2026-12-28 — Paso 6: el hábito quedó igual que antes (el archivo guardado coincide byte a byte con la copia; no hizo falta restaurar). Sin cambios en `lib/`, `test/` ni `android/`; `flutter analyze` sin issues y 904 tests pasan (última corrida, sin cambios de código después).

**Outcome:**

Hecho. En el A55 el cajón se despliega y se pliega deslizándose (el plegado es el despliegue al revés, T26), la casilla de la tarjeta cumple y destilda el día sin plegar el cajón, el mapa queda en la etapa nueva con el badge tildado, y la tarjeta coincide con la pantalla del diseño (T27, T28). La animación de obra no queda tapada por el cajón. Feature completa.
