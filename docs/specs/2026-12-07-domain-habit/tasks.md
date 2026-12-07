# Tareas — Dominio: hábito, función de construcción y reglas de día

**Estado:** Aprobado (2026-12-07)
**Fecha:** 2026-12-07
**Requisitos:** ./requirements.md
**Diseño:** ./design.md

## Resumen de tareas

Cada tarea es un ciclo TDD (test que falla → implementación → test que pasa). Verificación de cada tarea: `flutter analyze && flutter test`. Los tests viven en `test/domain/`, espejando `lib/domain/`, con un test con nombre propio por criterio.

| ID | Tarea | Requisitos | Estado |
|----|-------|------------|--------|
| T1 | `CalendarDate`: fecha local sin hora, igualdad por valor y `addDays` | 7.1, 7.2, 7.3, 7.4 | [x] Hecho |
| T2 | `BuildingStage` y `stageFor` | 2.1, 2.2, 2.3 | [x] Hecho |
| T3 | `ReminderTime` validada y excepciones de validación (`HabitField`, `InvalidHabitException`) | 1.6 | [x] Hecho |
| T4 | `Plot` y `Habit.create` con recorte de nombre y motivo | 1.1, 1.2 | [x] Hecho |
| T5 | Validación de largo de nombre y motivo en grafemas (agrega `characters`) | 1.3, 1.4, 1.5 | [x] Hecho |
| T6 | `Habit.complete` para días nuevos y repetidos, y `stage` derivada | 2.4, 3.1, 3.2, 3.3, 5.1 | [x] Hecho |
| T7 | `Habit.uncomplete` del día de hoy | 4.1, 4.2 | [x] Hecho |
| T8 | Hábito completado: `isCompleted` y `HabitAlreadyCompletedException` | 6.1, 6.2, 6.3, 6.4 | [x] Hecho |

### Cobertura de requisitos

| Criterio | Tarea |
|----------|-------|
| 1.1, 1.2 | T4 |
| 1.3, 1.4, 1.5 | T5 |
| 1.6 | T3 |
| 2.1, 2.2, 2.3 | T2 |
| 2.4 | T6 |
| 3.1, 3.2, 3.3 | T6 |
| 4.1, 4.2 | T7 |
| 5.1 | T6 |
| 6.1, 6.2, 6.3, 6.4 | T8 |
| 7.1, 7.2, 7.3, 7.4 | T1 |

## T1 — `CalendarDate`: fecha local sin hora, igualdad por valor y `addDays`

**Requisitos:** 7.1, 7.2, 7.3, 7.4
**Depende de:** ninguno

**Descripción:**

Crear `lib/domain/calendar_date.dart` con la clase `CalendarDate` según design.md (componente CalendarDate): constructor `const CalendarDate(year, month, day)`, `factory CalendarDate.fromLocal(DateTime moment)` que usa `moment.toLocal()`, `addDays(int days)` implementado con `DateTime(year, month, day + days)`, `==` y `hashCode` por valor y `toString` como `YYYY-MM-DD`. El constructor no valida fechas imposibles (decisión del diseño). Dart puro: sin imports de Flutter ni Flame. Es la primera tarea de la feature: crea `test/domain/` (hoy solo existe `test/widget_test.dart`) y reemplaza el `.gitkeep` de `lib/domain/` como primer archivo real. Tests en `test/domain/calendar_date_test.dart`, construyendo los momentos con `DateTime(...)` local (nunca `DateTime.utc`, para no depender de la zona horaria de la máquina).

**Criterios de aceptación (trazados desde requirements.md):**

- 7.1 — `CalendarDate.fromLocal(DateTime(2026, 12, 7, 0, 0))` y `CalendarDate.fromLocal(DateTime(2026, 12, 7, 23, 59))` son `==` entre sí y `==` a `CalendarDate(2026, 12, 7)`.
- 7.2 — `CalendarDate.fromLocal(DateTime(2026, 12, 7, 23, 59))` y `CalendarDate.fromLocal(DateTime(2026, 12, 8, 0, 0))` no son `==`; la segunda es `CalendarDate(2026, 12, 8)`.
- 7.3 — `CalendarDate(2026, 1, 31).addDays(1) == CalendarDate(2026, 2, 1)` y `CalendarDate(2026, 12, 31).addDays(1) == CalendarDate(2027, 1, 1)`.
- 7.4 — `CalendarDate(2026, 12, 7)` y otra instancia `CalendarDate(2026, 12, 7)` (no `const`, para no comparar la misma instancia canonicalizada; por ejemplo, armándola con un año en una variable `final` para que `flutter analyze` no sugiera `const`) son `==`, tienen el mismo `hashCode` y un `Set` con ambas tiene un solo elemento.
- Diseño (sin requisito propio) — `CalendarDate(2026, 1, 5).toString() == '2026-01-05'` (año, mes y día con ceros a la izquierda). Se testea para que el `toString` del diseño no quede escrito sin un test que lo pida.

**Decision log:**

- 2026-12-07 — `addDays` delega en `DateTime(year, month, day + days)` en vez de sumar días a mano — **Justificación:** `DateTime` ya normaliza desbordes de mes y año; menos código propio que mantener.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/domain/calendar_date_test.dart` (5 tests: 7.1, 7.2, 7.3, 7.4 y `toString`)
- **Notas:** se eliminó `lib/domain/.gitkeep`. El riesgo de cambio de horario a medianoche señalado en la planificación no se verificó en un dispositivo; los tests usan días sin cambio de horario.

## T2 — `BuildingStage` y `stageFor`

**Requisitos:** 2.1, 2.2, 2.3
**Depende de:** ninguno

**Descripción:**

Crear `lib/domain/building_stage.dart` con el enum `BuildingStage` (`plotMarked`, `excavation`, `foundations`, `structure`, `lowerFloors`, `upperFloors`, `roofAndGlass`, `inaugurated`, en ese orden) y la función `stageFor(int completedDays)`, que satura en `inaugurated` y lanza `ArgumentError` con valores negativos (design.md, componente BuildingStage y stageFor; tabla de Manejo de errores). Dart puro: sin imports de Flutter ni Flame. No depende de `CalendarDate` ni de `Habit`; el getter `Habit.stage` que la usa se agrega en T6 (2.4). Tests en `test/domain/building_stage_test.dart`, un test con nombre propio por criterio (2.1, 2.2, 2.3).

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 — `stageFor(0)` a `stageFor(7)` devuelven, en orden, `plotMarked`, `excavation`, `foundations`, `structure`, `lowerFloors`, `upperFloors`, `roofAndGlass`, `inaugurated`.
- 2.2 — `stageFor(8)` y un valor mayor (por ejemplo `stageFor(100)`) devuelven `inaugurated`.
- 2.3 — `stageFor(-1)` lanza `ArgumentError` (matcher `throwsArgumentError`); el test falla si la implementación satura hacia abajo y devuelve `plotMarked`.

**Decision log:**

- 2026-12-07 — El índice de cada valor del enum es la cantidad de días que lo alcanza, y `stageFor` busca por índice — **Justificación:** el orden del enum ya es la tabla del spec; no hace falta un `switch` de 8 casos.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/domain/building_stage_test.dart` (3 tests: 2.1, 2.2, 2.3)
- **Notas:** ninguna.

## T3 — `ReminderTime` validada y excepciones de validación

**Requisitos:** 1.6
**Depende de:** ninguno

**Descripción:**

Crear `lib/domain/habit_exceptions.dart` con `enum HabitField { name, purpose, reminder }` e `InvalidHabitException(field, reason)` que implementa `Exception` (design.md, Excepciones); se fusiona acá porque son solo datos y esta es la primera tarea que los usa (`name` y `purpose` se ejercitan recién en T5). `HabitAlreadyCompletedException` no se agrega acá: la agrega T8, que es la primera tarea que la usa. Crear `lib/domain/reminder_time.dart` con `ReminderTime(hour, minute)`, que lanza `InvalidHabitException(HabitField.reminder, …)` si `hour` está fuera de 0–23 o `minute` fuera de 0–59 (design.md, ReminderTime; tabla de Manejo de errores). Dart puro: sin imports de Flutter ni Flame. Tests en `test/domain/reminder_time_test.dart`, un test con nombre propio para el rechazo y otro para la aceptación; los rechazos se verifican con `throwsA(isA<InvalidHabitException>().having((e) => e.field, 'field', HabitField.reminder))`, no solo por tipo.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.6 (rechazo) — `ReminderTime(24, 0)`, `ReminderTime(-1, 0)` y `ReminderTime(10, 60)` lanzan `InvalidHabitException` con `field == HabitField.reminder`.
- 1.6 (aceptación) — `ReminderTime(0, 0)` y `ReminderTime(23, 59)` se crean sin lanzar y exponen esos `hour` y `minute`.
- Diseño (sin requisito propio) — `ReminderTime(10, -1)` lanza `InvalidHabitException` con `field == HabitField.reminder`. Se testea para que el límite inferior de `minute` (0–59 en el diseño) no quede sin un test que lo pida.

**Decision log:**

- 2026-12-07 — `InvalidHabitException` sobrescribe `toString` con el campo y el motivo — **Justificación:** el mensaje de un test que falla o de un crash se entiende sin depurar.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/domain/reminder_time_test.dart` (3 tests: 1.6 rechazo, 1.6 aceptación, minuto negativo)
- **Notas:** `ReminderTime` no tiene `==`, por decisión del diseño; la feature de guardado local probablemente lo necesite.

## T4 — `Plot` y `Habit.create` con recorte de nombre y motivo

**Requisitos:** 1.1, 1.2
**Depende de:** T1, T3

**Descripción:**

Crear `lib/domain/plot.dart` con `const Plot(x, y)`, `==` y `hashCode` por valor (design.md, Plot); se fusiona acá porque es solo datos y esta es la primera tarea que lo usa. Crear `lib/domain/habit.dart` con la clase inmutable `Habit` (design.md, Habit): `Habit.create({name, purpose = '', reminder, plot, seed})` que recorta `name` y `purpose`, los campos `final` `name`, `purpose`, `reminder`, `plot`, `seed`, `completedDates` (`Set<CalendarDate>` no modificable, vacío al crear) y el getter `completedCount`. Las constantes `goalDays`, `maxNameLength` y `maxPurposeLength` se declaran en la tarea que primero las usa (T5 y T8). Sin validación de largo todavía (T5); `stage`, `isCompleted`, `isCompletedOn`, `complete` y `uncomplete` tampoco (T6–T8). Dart puro: sin imports de Flutter ni Flame. Tests de `Habit` en `test/domain/habit_test.dart` y de `Plot` en `test/domain/plot_test.dart` (espejando `lib/domain/`).

`ReminderTime` no define `==` en el diseño, así que los tests comparan `reminder.hour` y `reminder.minute` por separado; no se agrega `==` a `ReminderTime` (no lo pide el diseño). Como `flutter_lints` activa `prefer_const_constructors`, los `Plot` escritos en el test van a ser `const` y canonicalizados: la igualdad por valor de `Plot` se prueba aparte con instancias no `const`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — `Habit.create(name: 'Leer', reminder: ReminderTime(21, 30), plot: Plot(3, 4), seed: 42)` (motivo por defecto vacío) tiene `name == 'Leer'`, `purpose == ''`, `reminder.hour == 21` y `reminder.minute == 30`, `plot == Plot(3, 4)`, `seed == 42`, `completedDates` vacío y `completedCount == 0`.
- 1.2 — con `name: '  Leer  '` el nombre guardado es `'Leer'`; con `purpose: '  Para dormir mejor  '` el motivo guardado es `'Para dormir mejor'`.
- Diseño (sin requisito propio, `plot_test.dart`) — dos instancias `Plot(3, 4)` no `const` (por ejemplo, con `x` en una variable `final`) son `==` y tienen el mismo `hashCode`; `Plot(3, 4)` y `Plot(4, 3)` no son `==`. Sin esto, el `plot == Plot(3, 4)` de 1.1 pasa por identidad de constantes aunque falte el `==`.
- Diseño (sin requisito propio) — `completedDates` de un hábito recién creado es no modificable: `habit.completedDates.add(CalendarDate(2026, 12, 7))` lanza `UnsupportedError` (matcher `throwsUnsupportedError`). Protege el invariante de inmutabilidad del que dependen `complete` y `uncomplete` (3.3).

**Decision log:**

- 2026-12-07 — Se crea ya el constructor privado `Habit._`, que envuelve `completedDates` con `Set.unmodifiable` — **Justificación:** `Habit.create` es la única entrada pública, y T6/T7 lo reusan para devolver hábitos nuevos.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/domain/plot_test.dart` (2 tests) y `test/domain/habit_test.dart` (3 tests: 1.1, 1.2, inmutabilidad de `completedDates`)
- **Notas:** ninguna.

## T5 — Validación de largo de nombre y motivo en grafemas

**Requisitos:** 1.3, 1.4, 1.5
**Depende de:** T4

**Descripción:**

Agregar `characters` como dependencia directa en `pubspec.yaml` con `flutter pub add characters` (decisión de diseño de contar el largo en grafemas). Hoy ya está en `pubspec.lock` como `transitive` (la trae Flutter); `flutter pub add` toma la versión compatible con el SDK y la pasa a `direct main` en el lock. Ser dependencia directa no es decorativo: `flutter_lints` incluye `depend_on_referenced_packages`, así que importar `package:characters/characters.dart` sin declararla hace fallar `flutter analyze`. Se versionan juntos `pubspec.yaml` y `pubspec.lock` (el lock está en git). `characters` es Dart puro, así que `lib/domain/` sigue sin imports de Flutter ni Flame.

En `Habit` declarar `static const maxNameLength = 24` y `static const maxPurposeLength = 90` y hacer que `Habit.create`, después del recorte, lance `InvalidHabitException(HabitField.name, …)` si el nombre queda vacío o supera `maxNameLength` grafemas, e `InvalidHabitException(HabitField.purpose, …)` si el motivo supera `maxPurposeLength` grafemas (design.md, Habit; Modelos de datos, invariantes; tabla de Manejo de errores). El largo se mide con `.characters.length`, no con `String.length` ni `runes.length`. El motivo vacío sigue siendo válido (0 a 90; ya lo cubre 1.1 en T4).

Tests en `test/domain/habit_test.dart`, un test con nombre propio por criterio. Los rechazos se verifican por campo, igual que en T3: `throwsA(isA<InvalidHabitException>().having((e) => e.field, 'field', HabitField.name))` (o `HabitField.purpose`), no solo por tipo. Los textos de largo exacto se arman con `'a' * n` para que el largo sea evidente en el test.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.3 — `name: ''` y `name: '   '` lanzan `InvalidHabitException` con `field == HabitField.name`.
- 1.4 (rechazo) — `name: 'a' * 25` lanza `InvalidHabitException` con `field == HabitField.name`.
- 1.4 (aceptación) — `name: 'a' * 24` se crea sin lanzar y `name.characters.length == 24`.
- 1.4 (borde con recorte) — `name: '  ${'a' * 24}  '` se acepta, porque el largo se mide después del recorte; falla si se mide antes de recortar.
- 1.4 (caso borde del diseño, emoji) — `name: '${'a' * 23}👨‍👩‍👧'` (24 grafemas; el emoji de familia con ZWJ son 5 code points y 8 unidades UTF-16) se acepta. Falla si el largo se cuenta con `String.length` (31) o con `runes.length` (28).
- 1.5 (rechazo) — `purpose: 'a' * 91` lanza `InvalidHabitException` con `field == HabitField.purpose`.
- 1.5 (aceptación) — `purpose: 'a' * 90` se crea sin lanzar.
- Dependencia — `pubspec.yaml` declara `characters` en `dependencies` y `pubspec.lock` la marca `direct main`; `flutter analyze` pasa sin `depend_on_referenced_packages`.

**Decision log:**

- 2026-12-07 — Se verificó el test del emoji con una mutación: al contar con `String.length` el test falla; se restauró `.characters.length` — **Justificación:** confirmar que el test protege la decisión de diseño y no pasa por casualidad.
- 2026-12-07 — `characters: ^1.4.1` (versión elegida por `flutter pub add`) — **Justificación:** compatible con el SDK actual.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/domain/habit_test.dart`, grupo de validación de largo (7 tests: 1.3, 1.4 rechazo, 1.4 aceptación, 1.4 recorte, 1.4 emoji, 1.5 rechazo, 1.5 aceptación)
- **Notas:** `pubspec.yaml` y `pubspec.lock` actualizados con `characters` como dependencia directa.

## T6 — `Habit.complete` para días nuevos y repetidos, y `stage` derivada

**Requisitos:** 2.4, 3.1, 3.2, 3.3, 5.1
**Depende de:** T1, T2, T4

**Descripción:**

Agregar a `Habit` el método `complete(CalendarDate today)`, el getter `stage` (`stageFor(completedCount)`) y `isCompletedOn(CalendarDate date)` (design.md, Habit; Flujo de datos, Cumplir, pasos 1 y 3; Frenar sin retroceder). Si `today` ya está en `completedDates` devuelve `this`; si no, devuelve un `Habit` nuevo con `today` agregado, sin modificar el original. El `Habit` nuevo se arma con un constructor privado (`Habit._`, el mismo que use `Habit.create`; si T4 no lo dejó, se agrega acá): copia `name`, `purpose`, `reminder`, `plot` y `seed`, y recibe un `completedDates` nuevo envuelto en `Set.unmodifiable` (el invariante de T4 vale también para los hábitos derivados). La regla de hábito completado (paso 2) queda para T8. `stage` e `isCompletedOn` se fusionan acá porque son derivados de una línea que solo se pueden ejercitar con días cumplidos, y esta es la primera tarea que los produce.

No hay forma pública de crear un `Habit` con fechas cumplidas (reconstruirlo es de la feature de guardado), así que los tests arman los hábitos con `Habit.create(...)` seguido de llamadas a `complete`, con fechas `dia1 = CalendarDate(2026, 12, 7)` y `dia1.addDays(n)`. Tests en `test/domain/habit_test.dart`, un test con nombre propio por criterio.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.1 — cumplir un hábito recién creado con `today` devuelve un hábito con `completedCount == 1` e `isCompletedOn(today) == true`; cumplir ese resultado con `today.addDays(1)` da `completedCount == 2` (falla si `complete` reemplaza el conjunto en vez de agregar).
- 3.2 — sobre un hábito ya cumplido con `today`, `complete(today)` deja `completedCount` igual, `isCompletedOn(today)` sigue `true` y el resultado es la misma instancia (matcher `same(habit)`, paso 1 del diseño: devuelve `this`).
- 3.3 — después de `complete(today)`, el hábito original conserva `completedCount == 0` e `isCompletedOn(today) == false`, y el resultado no es la misma instancia (`isNot(same(habit))`).
- 2.4 — para hábitos con N días cumplidos, N = 0, 1 y 3 (armados con `complete` en días distintos), `habit.stage == stageFor(N)`.
- 5.1 — cumplido `dia1` y `dia2`, sin cumplir `dia3`: el `dia4` (`dia1.addDays(3)`) `stage == BuildingStage.foundations`; después de `complete(dia4)`, `stage == BuildingStage.structure` y `completedDates` contiene `dia1`, `dia2` y `dia4` (faltar un día no borra los anteriores).
- Diseño (sin requisito propio) — el hábito devuelto por `complete` con un día nuevo conserva `name`, `purpose`, `reminder.hour`, `reminder.minute`, `plot` y `seed` del original, y su `completedDates` es no modificable (`add` lanza `UnsupportedError`). Sin esto, un `complete` que pierde datos o deja el conjunto mutable pasa los criterios de arriba.

**Decision log:**

- 2026-12-07 — Ayudante privado `_withCompletedDates` que copia los datos y reemplaza solo las fechas — **Justificación:** `complete` y `uncomplete` (T7) arman el hábito nuevo igual; un solo lugar que copiar.
- 2026-12-07 — Ayudante de test `completedOn([...])` que arma hábitos cumplidos encadenando `complete` — **Justificación:** no hay forma pública de crear un hábito con fechas; se usa solo la API real.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/domain/habit_test.dart`, grupo `Habit.complete` (6 tests: 3.1, 3.2, 3.3, 2.4, 5.1, conservación de datos)
- **Notas:** 5.1 no necesitó código propio: sale de derivar `stage` de `completedCount`.

## T7 — `Habit.uncomplete` del día de hoy

**Requisitos:** 4.1, 4.2
**Depende de:** T6

**Descripción:**

Agregar a `Habit` el método `uncomplete(CalendarDate today)` (design.md, Habit; Flujo de datos, Deshacer). Si `today` no está en `completedDates` devuelve `this` (paso 1); si está, devuelve un `Habit` nuevo sin `today` (paso 2), sin modificar el original. El `Habit` nuevo se arma con el mismo constructor privado `Habit._` que usa `complete` (T6): copia `name`, `purpose`, `reminder`, `plot` y `seed`, y recibe un `completedDates` nuevo (copia sin `today`) envuelto en `Set.unmodifiable`. Solo recibe "hoy", así que nunca borra un día pasado. El caso del séptimo día (6.2) se testea en T8, que es donde existe `isCompleted`.

Los tests arman los hábitos con `Habit.create(...)` seguido de llamadas a `complete`, igual que en T6, con `dia1 = CalendarDate(2026, 12, 7)` y `hoy = dia1.addDays(1)`. Tests en `test/domain/habit_test.dart`, un test con nombre propio por criterio.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.1 — un hábito cumplido `dia1` y `hoy` (`completedCount == 2`), al deshacer con `hoy`, devuelve un hábito con `completedCount == 1`, `isCompletedOn(hoy) == false` e `isCompletedOn(dia1) == true`. Se arma con dos días para que falle si `uncomplete` vacía el conjunto entero en vez de quitar solo `hoy`.
- 4.2 — un hábito cumplido `dia1` pero no `hoy`, al deshacer con `hoy`, no cambia: el resultado es la misma instancia (matcher `same(habit)`, paso 1 del diseño), `completedCount == 1` e `isCompletedOn(dia1) == true`.
- Diseño (sin requisito propio, caso borde "deshacer sin haber tildado") — un hábito recién creado, al deshacer con `hoy`, devuelve la misma instancia (`same(habit)`) con `completedCount == 0`, sin lanzar.
- Diseño (sin requisito propio) — después de `uncomplete(hoy)` del caso 4.1, el hábito original conserva `completedCount == 2` e `isCompletedOn(hoy) == true`; el resultado no es la misma instancia (`isNot(same(habit))`), conserva `name`, `purpose`, `reminder.hour`, `reminder.minute`, `plot` y `seed`, y su `completedDates` es no modificable (`add` lanza `UnsupportedError`). Sin esto, un `uncomplete` que muta el original con `remove` o pierde datos pasa 4.1.

**Decision log:**

- 2026-12-07 — `uncomplete` copia el conjunto y quita `today` sobre la copia, reusando `_withCompletedDates` de T6 — **Justificación:** el conjunto original es no modificable; se mantiene un solo lugar donde se arma el hábito nuevo.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/domain/habit_test.dart`, grupo `Habit.uncomplete` (4 tests: 4.1, 4.2, hábito nuevo, conservación de datos)
- **Notas:** ninguna.

## T8 — Hábito completado: `isCompleted` y `HabitAlreadyCompletedException`

**Requisitos:** 6.1, 6.2, 6.3, 6.4
**Depende de:** T6, T7

**Descripción:**

Agregar `HabitAlreadyCompletedException` con constructor `const` a `lib/domain/habit_exceptions.dart` (design.md, Excepciones); se agrega acá porque es la primera tarea que la usa. En `Habit` declarar `static const goalDays = 7`, agregar el getter `isCompleted` (`completedCount >= goalDays`) e insertar en `complete` el paso 2 del flujo entre los dos que ya dejó T6: primero, si `today` está en `completedDates` devuelve `this` (paso 1, ya existe); después, si `isCompleted` lanza `HabitAlreadyCompletedException` (paso 2, nuevo); si no, devuelve el `Habit` nuevo con `today` agregado (paso 3, ya existe) (design.md, Flujo de datos, Cumplir; tabla de Manejo de errores). `uncomplete` no cambia: 6.2 ya la ejercita tal como quedó en T7. Dart puro: sin imports de Flutter ni Flame.

Los tests arman los hábitos con `Habit.create(...)` seguido de `complete` en días consecutivos, con `dia1 = CalendarDate(2026, 12, 7)` y `dia7 = dia1.addDays(6)` como "hoy" del séptimo día (un helper local en el test, por ejemplo `habitWithDays(n)`, evita repetir la cadena). Tests en `test/domain/habit_test.dart`, un test con nombre propio por criterio.

Orden rojo→verde: 6.1 y 6.2 fallan primero porque `isCompleted` no existe, y 6.3 falla porque el `complete` de T6 agrega un octavo día en vez de lanzar. 6.4 ya pasa con el paso 1 de T6 antes de implementar nada; no es el test rojo del ciclo sino la guarda del orden de los pasos: falla si el chequeo de `isCompleted` se pone antes del de día repetido.

**Criterios de aceptación (trazados desde requirements.md):**

- 6.1 — un hábito con 6 días cumplidos (`dia1` a `dia1.addDays(5)`) tiene `isCompleted == false`; al cumplir `dia7` el resultado tiene `completedCount == 7`, `isCompleted == true` y `stage == BuildingStage.inaugurated`. El chequeo previo con 6 días hace fallar un `isCompleted` con umbral `>= 6`.
- 6.2 — sobre el hábito cuyo séptimo día es `dia7`, `uncomplete(dia7)` devuelve un hábito con `completedCount == 6`, `isCompleted == false` e `isCompletedOn(dia7) == false`.
- 6.3 — sobre el hábito completado (7 días hasta `dia7`), `complete(dia7.addDays(1))` lanza `HabitAlreadyCompletedException` (matcher `throwsA(isA<HabitAlreadyCompletedException>())`); el hábito original sigue con `completedCount == 7`.
- 6.4 — sobre el hábito completado cuyo séptimo día es `dia7`, `complete(dia7)` no lanza y devuelve la misma instancia (matcher `same(habit)`), con `completedCount == 7` e `isCompleted == true`. Falla si el paso 2 (lanzar) se evalúa antes que el paso 1 (día repetido).

**Decision log:**

- 2026-12-07 — Comentario en `complete` explicando que el chequeo de día repetido va antes que el de completado — **Justificación:** el orden es la regla de 6.4 y no es obvio leyendo el código.
- 2026-12-07 — Se verificó 6.4 con una mutación: al invertir el orden de los chequeos el test falla; se restauró — **Justificación:** confirmar que la guarda del orden funciona.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/domain/habit_test.dart`, grupo `completed habit` (4 tests: 6.1, 6.2, 6.3, 6.4)
- **Notas:** la regla de destildar el día 7 el mismo día es solo del MVP (ver requirements.md, Requirement 6).
