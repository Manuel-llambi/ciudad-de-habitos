# Tareas — Formulario y guardado local del hábito

**Estado:** Aprobado (2026-12-09) para T1–T20 y T23. T21 y T24–T28 (estilo): A0–A7 resueltos por el usuario el 2026-12-09 con valores del DS escritos a mano en `lib/ui/` (un paquete de tokens en Dart los reemplaza más adelante).
**Fecha:** 2026-12-09
**Requisitos:** ./requirements.md
**Diseño:** ./design.md

## Resumen de tareas

Cada tarea es un ciclo TDD (test que falla → implementación → test que pasa). Verificación de cada tarea: `flutter analyze && flutter test`. Los tests viven en `test/`, espejando `lib/` (`test/domain/`, `test/data/`, `test/game/`, `test/ui/`). `lib/domain/` es Dart puro; `lib/data/` es la única capa que importa `shared_preferences`; los providers de hábito viven en `lib/game/habit/` (la escena es dueña del estado y la interfaz lo lee, como `plotSelectionProvider`). `shared_preferences` (`^2.5.6`), `flutter_riverpod`, `flame_riverpod` y `characters` ya están en `pubspec.yaml`; el plan original sumaba `flutter_localizations` del SDK para el selector en español, pero T23 usó los delegados de `material_ui` sin dependencia nueva (ver su Decision log); la única dependencia nueva es `lucide_icons_flutter` (íconos del DS, T25–T27; decisión del 2026-12-09). Los widgets importan `package:material_ui/material_ui.dart` (convención de `lib/ui/`). Los tests de widgets usan `testTextTheme` (`test/ui/test_text_theme.dart`) y no montan `Scaffold`. Los tests de escena usan `pumpCityGame` y `containerOf` de `test/game/city_game_harness.dart`; los de la app, `pumpCityApp` de `test/ui/city_app_test.dart`. El repositorio falso en memoria que crea T6 (`test/game/habit/fake_habit_repository.dart`) lo reutilizan T8, T10, T11, T16–T19.

Las tareas de comportamiento de la interfaz (T12–T19) usan solo tokens existentes (`AppColors`, `AppShapes`, roles del tema) y no fijan estilos nuevos. El estilo de la pantalla aprobada (`screens/habit-form.png`, adaptada al DS adoptado el 2026-12-09) se reparte en T21 (velo), T24 (`Drawer` y título), T25 (etiquetas y campos), T26 (franja de duración), T27 (mensaje de error) y T28 (botones), con los tokens semánticos de `context/design-system.md`. La pantalla de duración futura (`screens/habit-form-duration-future.png`) queda fuera de alcance.

**Pendientes para el estilo del formulario** — **resueltos** por el usuario el 2026-12-09 (`context/design-system.md`, Formulario de hábito, "Fuera del DS" e Íconos; `context/decisions.md`). Fuente de los valores: `Prueba-DS-AI`, `packages/react/src/*/*.module.css` y `packages/tokens/tokens/`.

- **A0 — Alcance de tokens.** Resuelto: las tareas de estilo **agregan** solo los tokens del DS que usan, con los nombres del DS en camelCase (colores en `AppColors`, por ejemplo `surfaceOverlay`; medidas en `AppShapes`, por ejemplo `radius12`, `spacing16`, `size44`, `shadowXl`, `opacity40`), sin renombrar ni borrar los anteriores y sin tocar `PlotCard`. Cada token nuevo lleva su test de valor en `app_theme_test.dart`.
- **A1 — Tipografía.** Resuelto: estilos de texto propios del formulario en `AppTextStyles` (extensión del tema, `ThemeExtension`), sin cambiar los roles del `TextTheme` compartidos con `PlotCard`. Cada estilo se arma con su peso (`GoogleFonts.nunito(fontWeight: …)`, nunca negrita sintética con `copyWith`; decisión del 2026-12-08); con un `textTheme` dado (tests), se arma con su familia, sin GoogleFonts. Estilos: título del `Drawer` 20/28/700; etiqueta de `Field` 14/20/700; cuerpo (texto escrito y ejemplo) 14/20/400; cuerpo en negrita 14/20/700 ("7 días"); botón `lg` 16/24/700; error 12/16/400. Los widgets solo cambian el color.
- **A2 — Velo.** Resuelto: `color.bg.backdrop` = `Color(0x80181A1C)` (el alfa va en el color; sin constante de opacidad aparte). Solo pinta: no absorbe toques (T21).
- **A3 — `Input`.** Resuelto: alto 44 (la regla DR5 del DS, zona táctil mínima `size.44`, gana sobre el `size.36` del `Input` en el teléfono), padding horizontal `spacing.12`, `radius.12`, fondo `bg.default`. Para qué: padding `spacing.8` vertical y `spacing.12` horizontal, alto mínimo `size.80`. Separación ícono–texto `spacing.8`.
- **A4 — Grosores.** Resuelto: borde del `Input` `border-width.1` en `border.default`; foco `border-width.2` en `border.focus`, sin mover el contenido; "Volver" con borde `border-width.1` en `border.default`, fondo `bg.default` y texto `text.default`.
- **A5 — `Button` deshabilitado.** Resuelto: todo el botón con `opacity.40` (0,4), sin colores propios.
- **A6 — Grab handle.** Resuelto: 40×4 (reemplaza el 44×5), `border.strong` (`#B5AA9C`), totalmente redondeado (`radius.full`).
- **A7 — Íconos y medidas.** Resuelto: Lucide con el paquete `lucide_icons_flutter` (dependencia nueva). Campana y reloj del campo de hora de 16 en `text.subtle`; calendario de la franja de 20 en `brand.default`; `CircleX` de 16 para el error. `Drawer`: padding 12 arriba y 24 a los lados y abajo, separación 16 entre bloques y entre campos, 6 entre etiqueta e `Input`, 12 entre los dos botones. Franja de duración (métricas del `Toast`): `brand.subtle`, sin borde ni sombra, `radius.8`, padding 16, separación 12 ícono–texto. Error al guardar: estilo `Field.Error` (fila con separación 6, ícono y texto en `danger.text` `#A42E1C`), arriba de los botones; reemplaza el `text.default` + ícono `danger.default` de design.md.

| ID | Tarea | Requisitos | Estado |
|----|-------|------------|--------|
| T1 | `ReminderTime`: `==`, `hashCode` y `toString` | 9.1 (soporte) | [x] Hecha |
| T2 | `Habit.restore` y `HabitField.completedDates` | 8.4, 9.1, 9.4 | [x] Hecha |
| T3 | `HabitJsonCodec`: `encode` y `decode` de ida y vuelta | 9.1, 9.2, 9.3 | [x] Hecha |
| T4 | `HabitJsonCodec.decode`: datos dañados dan `null` | 8.4, 9.4 | [x] Hecha |
| T5 | `HabitRepository`, `HabitStorageException` y `SharedPrefsHabitRepository` | 6.4, 7.1, 8.3, 8.4 | [x] Hecha |
| T6 | Providers de hábito y `HabitStore.create`: guardar antes de publicar | 6.3, 6.4, 7.1, 7.2, 7.3, 8.1 | [x] Hecha |
| T7 | `PlotSelection.back()` | 1.3, 1.4 | [x] Hecha |
| T8 | `PlotSelection` se apaga con hábito creado | 6.5, 6.8, 8.2 | [x] Hecha |
| T9 | `centeredOnPlot`: cámara centrada en la parcela | 6.6, 8.1 | [x] Hecha |
| T10 | `CityGame.onLoad` con hábito inicial: sin elementos en la parcela y cámara centrada | 8.1, 8.2 | [x] Hecha |
| T11 | `CityGame.centerOnPlot` y `HabitSiteComponent`: limpiar y centrar al crear | 6.5, 6.6, 7.2 | [x] Hecha |
| T12 | `HabitFormSheet`: contenido inicial | 1.1, 2.1, 3.1, 4.1, 5.1, 6.1 | [x] Hecha |
| T13 | `HabitFormSheet`: límites sin contador y "Empezar obra" habilitado | 2.3, 3.3, 6.1, 6.2 | [x] Hecha |
| T14 | `HabitFormSheet`: selector de hora | 4.2, 4.3 | [x] Hecha |
| T15 | `HabitFormSheet`: desplazamiento sobre el teclado | 1.5 | [x] Hecha |
| T16 | `HabitFormSheet`: "Empezar obra" crea el hábito y "Volver" regresa | 1.3, 3.4, 6.3, 6.7 | [x] Hecha |
| T17 | `HabitFormSheet`: error al guardar y reintento | 7.1, 7.3 | [x] Hecha |
| T18 | `BottomPanel`: tarjeta, formulario o nada | 1.1, 1.2, 6.5, 6.8, 8.2, 8.3 | [x] Hecha |
| T19 | `CityApp` con `BottomPanel`: flujo completo | 1.1, 1.3, 6.5, 6.6, 6.8, 7.2, 8.1, 8.2, 8.3 | [x] Hecha |
| T20 | `main`: cargar el hábito antes de `runApp` | 6.4 (soporte), 8.1, 8.2, 8.3 (cableado) | [x] Hecha |
| T23 | `CityApp`: idioma español para Material (selector y hora en 24 h) | 4.4, 4.5 | [x] Hecha |
| T21 | Estilo: velo detrás del formulario | 1.1 (estilo) | [x] Hecha |
| T24 | Estilo: `Drawer` del formulario y título | 1.1 (estilo) | [x] Hecha |
| T25 | Estilo: etiquetas, campos de texto y campo de hora (`Field` e `Input` del DS) | 2.1, 3.1, 4.1 (estilo) | [x] Hecha |
| T26 | Estilo: franja de duración | 5.1 (estilo) | [x] Hecha |
| T27 | Estilo: mensaje de error al guardar | 7.1 (estilo) | [x] Hecha |
| T28 | Estilo: botones "Volver" y "Empezar obra" (`Button` `lg` del DS) | 1.1 (estilo) | [x] Hecha |
| T22 | Verificación manual en el A55 | 1.5, 4.2, 4.3, 4.4, 4.5, 6.6, 8.1 | [x] Hecha |

### Cobertura de requisitos

| Criterio | Tarea |
|----------|-------|
| 1.1 | T12 (título y botones), T18 (formulario con `ConfirmedPlot`), T19 (al tocar "Construir acá"), T21 (velo), T24 (`Drawer` y título), T28 (botones) |
| 1.2 | T18 |
| 1.3 | T7 (regla), T16 (botón "Volver"), T19 (vuelve "Parcela lista" con sus botones) |
| 1.4 | T7 |
| 1.5 | T15, T22 (teclado real) |
| 2.1 | T12, T25 (estilo) |
| 2.3 | T13 |
| 3.1 | T12, T25 (estilo) |
| 3.3 | T13 |
| 3.4 | T16 |
| 4.1 | T12, T25 (estilo) |
| 4.2, 4.3 | T14, T22 (selector real) |
| 4.4 | T23, T22 |
| 4.5 | T23, T22 (selector real en español) |
| 5.1 | T12, T26 (estilo) |
| 6.1 | T12 (inicial), T13 (solo espacios) |
| 6.2 | T13 |
| 6.3 | T6 (estado), T16 (desde el formulario) |
| 6.4 | T5 (escritura), T6 (orden guardar → publicar), T20 (repositorio real cableado en `main`) |
| 6.5 | T8 (fantasma oculto vía `NoPlot`), T11 (árboles retirados), T18 (formulario oculto), T19 (flujo completo) |
| 6.6 | T9 (matemática), T11 (al crear), T19 (flujo), T22 (en el dispositivo) |
| 6.7 | T16 |
| 6.8 | T8 (regla), T18 (sin bienvenida), T19 (flujo) |
| 7.1 | T5 (excepción), T6 (estado intacto), T17 (mensaje y botón), T27 (estilo del mensaje) |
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

- 2026-12-09 — El grupo nuevo arma las horas en tiempo de ejecución con un helper `t(hour, minute)` en vez de `const` — **Justificación:** `ReminderTime` no tiene constructor `const`, pero así queda explícito que se comparan dos objetos distintos y el test no pasa por identidad.
- 2026-12-09 — Se verificó con una mutación (`==` que compara solo `hour`): falla "a different hour or minute is not equal"; se restauró — **Justificación:** confirmar que la igualdad mira los dos campos.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/domain/reminder_time_test.dart`, grupo `equality and toString` (3 tests: iguales con el mismo `hashCode` y un `Set` de un elemento, distintos por hora o por minuto, `toString` con dos dígitos). Los 3 tests previos pasan sin cambios. Suite: 226 tests; `flutter analyze` sin issues.
- **Notas:** ninguna.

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

- 2026-12-09 — `create` pasó a delegar en `restore` con `completedDates: const {}`; los chequeos de largo de nombre y para qué quedan una sola vez en `habit.dart`, dentro de `restore` (revisado al cerrar la tarea) — **Justificación:** criterio "sin duplicar" del diseño.
- 2026-12-09 — Se verificó con una mutación (`>=` en vez de `>` en el chequeo de `goalDays`): falla "accepts exactly the goal of seven days"; se restauró — **Justificación:** confirmar que el borde de 7 días está fijado.
- 2026-12-09 — `dart format` reacomodó un `expect` previo de `habit_test.dart`; se devolvió a su forma original — **Justificación:** los tests previos quedan sin cambios.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/domain/habit_test.dart`, grupo `Habit.restore` (5 tests: datos y estado con 3 días, borde de 7 días, 8 días rechazados con `HabitField.completedDates`, validaciones de nombre y para qué, recorte de espacios). Suite: 231 tests; `flutter analyze` sin issues.
- **Notas:** ninguna.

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

- 2026-12-09 — En el test, los `Set<CalendarDate>` se arman en tiempo de ejecución (sin `const`), con las fechas por defecto dentro del helper `restoreWith` — **Justificación:** `CalendarDate` sobreescribe `==`, y Dart no permite esos objetos en un `Set` constante (error de compilación).
- 2026-12-09 — `decode` queda con lectura directa (`as`) y un parser de fechas mínimo (`split('-')` + `int.parse`) — **Justificación:** esta tarea es solo el camino feliz; la validación de forma y de fechas es T4.
- 2026-12-09 — Se verificó con dos mutaciones (sin `..sort()` en `encode`; `x` e `y` invertidos en `encode`): la primera hace fallar "completedDates are sorted", la segunda los tres tests de ida y vuelta; se restauró — **Justificación:** confirmar que el orden determinista y cada campo están fijados.
- 2026-12-09 — Se borró `lib/data/.gitkeep` — **Justificación:** `habit_json_codec.dart` es el primer archivo de `lib/data/`.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/data/habit_json_codec_test.dart`, grupos `round trip` (4 tests: ida y vuelta, sin días, JSON de ejemplo de design.md, tildes y emojis con para qué vacío) y `saved format` (2 tests: claves exactas sin estado del edificio, fechas ordenadas). Suite: 237 tests; `flutter analyze` sin issues.
- **Notas:** `habit_json_codec.dart` importa solo `dart:convert` y `lib/domain/`.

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

- 2026-12-09 — `decode` valida la forma con un patrón de mapa de Dart 3 (`if (json case {'v': version, 'name': String name, …})`) y solo atrapa `FormatException` (de `jsonDecode`) e `InvalidHabitException` (de `ReminderTime` o `Habit.restore`); no hay `as` que pueda lanzar `TypeError` — **Justificación:** sugerencia de la tarea; cualquier forma inesperada cae en `return null` sin excepciones.
- 2026-12-09 — El parser de fechas exige `^\d{4}-\d{2}-\d{2}$` y compara el `DateTime` armado con los números leídos — **Justificación:** `DateTime(2026, 2, 30)` se normaliza a `2026-03-02`; así una fecha inexistente es dato dañado.
- 2026-12-09 — Los casos de campos y de dominio se escriben como tablas (`Map` de nombre → edición) recorridas en un solo test, con `reason:` por caso — **Justificación:** un caso por fila sin repetir el armado; el `reason` dice cuál falló.
- 2026-12-09 — Se verificó con dos mutaciones (sin comparar el largo de la lista con el del `Set`; sin el chequeo de normalización de la fecha): la primera hace fallar "more than seven dates or repeated dates", la segunda "invalid dates"; se restauró — **Justificación:** confirmar que los repetidos y las fechas normalizadas están fijados.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/data/habit_json_codec_test.dart`, grupo `damaged data` (7 tests: control sin cambios, JSON inválido, versión, 8 campos faltantes o de tipo incorrecto, 4 rechazos del dominio, 3 fechas inválidas, 8 fechas y repetidas). Los tests de T3 pasan sin cambios. Suite: 244 tests; `flutter analyze` sin issues.
- **Notas:** ninguna.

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

- 2026-12-09 — `HabitStorageException` lleva un `reason` (como `InvalidHabitException`) y `toString` `'HabitStorageException: <reason>'`; cuando `setString` lanza, el `reason` incluye el error original, pero la excepción que sale es siempre la propia — **Justificación:** `toString` legible para depurar sin filtrar el tipo de la excepción de la plataforma.
- 2026-12-09 — `load` lee con `_prefs.get(key)` y solo decodifica si el valor es `String` — **Justificación:** `getString` hace `as String?` y lanzaría `TypeError` con otro tipo guardado.
- 2026-12-09 — Se verificó con dos mutaciones (`getString` en `load`; ignorar el `false` de `setString`): la primera hace fallar "a value of another type loads null without throwing", la segunda "throws HabitStorageException when setString returns false"; se restauró — **Justificación:** confirmar que las dos guardas están fijadas.
- 2026-12-09 — Capas: `rg shared_preferences lib` solo encuentra `lib/data/shared_prefs_habit_repository.dart`; `habit_repository.dart` importa solo `habit.dart` — **Justificación:** criterio de capas, revisado sin test.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/data/shared_prefs_habit_repository_test.dart` (8 tests: `load` sin nada, lectura de la clave `'habit'`, dato dañado que se conserva, valor de otro tipo; `save` que escribe y se vuelve a leer, reemplazo, `false` y excepción de `setString` como `HabitStorageException`). Suite: 252 tests; `flutter analyze` sin issues.
- **Notas:** ninguna.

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

- 2026-12-09 — El `setUp` arma un contenedor con el falso y la semilla fija 42; el test de estado inicial con hábito y el de la semilla por defecto arman su propio `ProviderContainer.test` — **Justificación:** cada caso solo sobreescribe lo que necesita.
- 2026-12-09 — Se verificó con una mutación (publicar el estado antes de `save`): fallan "publishes only after the save finishes" y "a failed save rethrows and keeps the state"; se restauró — **Justificación:** confirmar que el orden guardar → publicar está fijado.
- 2026-12-09 — Capas: `habit_providers.dart` importa solo `dart:math`, `flutter_riverpod` y `lib/domain/` (revisado con `rg`) — **Justificación:** criterio de capas, sin test.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/habit/habit_providers_test.dart` (7 tests: estado inicial nulo, estado inicial con hábito sin guardar, `create` con datos recortados y semilla, orden guardar → publicar con `pending`, fallo que no publica, reintento, semilla por defecto en `[0, 2^31)`). Nuevo falso reutilizable en `test/game/habit/fake_habit_repository.dart`. Suite: 259 tests; `flutter analyze` sin issues.
- **Notas:** ninguna.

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

- 2026-12-09 — Los casos de 1.3 / 1.4 se separaron en dos tests ("reopens the choice with the same plot" y "after going back, another plot can be chosen") — **Justificación:** cada uno parte de un contenedor limpio del `setUp`.
- 2026-12-09 — Se verificó con dos mutaciones (`back` que pasa a `NoPlot` desde `ConfirmedPlot`; `back` que actúa como `cancel` en cualquier otro estado): la primera hace fallar "reopens the choice with the same plot", la segunda "does nothing while choosing, valid or not"; se restauró — **Justificación:** confirmar que la parcela se conserva y que `back` mira el estado.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/plot/plot_selection_test.dart`, grupo `back` (4 tests: vuelve a elegir la misma parcela y se puede reconfirmar, se puede elegir otra, sin parcela no cambia, eligiendo válida o inválida no cambia). Los 11 tests previos pasan sin cambios. Suite: 263 tests; `flutter analyze` sin issues.
- **Notas:** ninguna.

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

- 2026-12-09 — El caso de 8.2 / 6.8 solo sobreescribe `initialHabitProvider` (sin repositorio) — **Justificación:** `HabitStore.build` solo lee `initialHabitProvider`, así que no hace falta el falso; los tests previos con el contenedor sin overrides tampoco lo necesitan.
- 2026-12-09 — Se verificó con dos mutaciones (`ref.read` en vez de `ref.watch` en `build`; `select` sin mirar el hábito): la primera hace fallar "creating the habit clears the confirmed plot" (queda `ConfirmedPlot`), la segunda ese mismo test y "a saved habit starts with no plot and ignores select"; se restauró — **Justificación:** confirmar que la reconstrucción por `watch` y la guarda de `select` están fijadas.
- 2026-12-09 — Capas: `plot_selection.dart` importa `../habit/habit_providers.dart` y nada de `lib/ui/` (revisado con `rg`) — **Justificación:** criterio de capas, sin test.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/plot/plot_selection_test.dart`, grupo `with a habit` (3 tests: hábito inicial con `NoPlot` y `select` ignorado, crear el hábito apaga `ConfirmedPlot` y bloquea nuevas selecciones, un guardado fallido conserva `ConfirmedPlot`). Los tests previos (incluido `back`) y los de `ghost_plot_component_test.dart` pasan sin cambios. Suite: 266 tests; `flutter analyze` sin issues.
- **Notas:** ninguna.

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

- 2026-12-09 — El zoom se compara con `equals` y cada caso usa un zoom distinto (1,7; 0,5; 2,5; `MapConfig.initialZoom` = 1) — **Justificación:** criterio "zoom intacto"; los cuatro casos quedan en tres tests (las dos esquinas válidas juntas).
- 2026-12-09 — Se verificó con dos mutaciones (sin `clampToMap`; zoom fijo en `MapConfig.initialZoom`): la primera hace fallar "keeps the center inside the map", la segunda los otros dos tests (el de límite usa justo `initialZoom` y pasa, como era de esperar); se restauró — **Justificación:** confirmar que el recorte y el zoom recibido están fijados.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/iso/camera_math_test.dart`, grupo `centeredOnPlot` (3 tests: parcela central con zoom 1,7, esquinas válidas con 0,5 y 2,5, parcela fuera del mapa recortada al límite). Los tests previos pasan sin cambios. Suite: 269 tests; `flutter analyze` sin issues.
- **Notas:** `camera_math.dart` sigue sin imports de Flutter ni Flame (suma `../../domain/plot.dart`).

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

- 2026-12-09 — `pumpCityGame` suma `{List<Override> overrides = const []}` y lo pasa al `ProviderScope`; `Override` se importa con `package:flutter_riverpod/misc.dart` `show Override` — **Justificación:** lo pide la tarea; las llamadas existentes sin argumentos no cambian.
- 2026-12-09 — `decorIn` subió del grupo `clearPlot` al nivel superior del archivo (fuera de `main`) — **Justificación:** reutilizarlo en el grupo nuevo; el cuerpo de los tests de `clearPlot` no cambia.
- 2026-12-09 — La cámara inicial se aplica con `_apply` en los dos casos (sin hábito, `CameraView` con el centro del mapa; con hábito, `centeredOnPlot`) — **Justificación:** un solo camino para fijar la cámara; sin hábito el resultado es el mismo de antes (`(0, 256)`, zoom 1).
- 2026-12-09 — El test de 8.2 (toque sin parcela) ya pasaba antes de cambiar `onLoad` — **Justificación:** la regla vive en `PlotSelection` (T8); el test queda como guarda de que el override llega a la escena. Los dos tests de 8.1 fallaron primero (45 elementos y cámara en `(0, 256)`).

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/city_game_test.dart`, grupo `with a saved habit` (3 tests: elementos sin los de la parcela en el mismo orden, cámara en `(288, 272)` con zoom inicial, toque que no muestra parcela y fantasma oculto). Los tests previos de `city_game_test.dart`, `ghost_plot_component_test.dart` y `city_app_test.dart` pasan sin cambios. Suite: 272 tests; `flutter analyze` sin issues.
- **Notas:** `city_game.dart` no importa nada de `lib/ui/`.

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

- 2026-12-09 — `HabitSiteComponent` usa `HasGameReference<CityGame>` junto a `RiverpodComponentMixin` para llamar a `game.clearPlot` y `game.centerOnPlot` — **Justificación:** acceso tipado al juego sin pasarlo por constructor.
- 2026-12-09 — El test de 6.6 compara el zoom con `closeTo(1.7, 1e-6)` en vez de igualdad exacta — **Justificación:** el `viewfinder` de Flame guarda el zoom como `float` de 32 bits (`1.7000000476837158`); el criterio (zoom 1,7 intacto, no `MapConfig.initialZoom`) se mantiene.
- 2026-12-09 — `isVectorCloseTo` se copió en `habit_site_component_test.dart` — **Justificación:** está definido dentro de `city_game_test.dart` y no en un archivo compartido; no se movió para no tocar ese archivo en esta tarea.
- 2026-12-09 — Mutación esperada: registrar el listener después de `super.onMount()` hace fallar 6.5 y 6.6 (el listener nunca se copia al juego). Otra mutación, `centerOnPlot` con `MapConfig.initialZoom`, hace fallar 6.6. Se restauró — **Justificación:** confirmar el orden de registro y el zoom actual.
- 2026-12-09 — Ningún test previo cuenta los hijos del `world`; no hubo que ajustar nada — **Justificación:** criterio "sin regresiones".

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/plot/habit_site_component_test.dart` (4 tests: un solo `HabitSiteComponent` en el `world`, crear el hábito retira los elementos de la parcela y oculta el fantasma, centra la cámara con el zoom intacto, un guardado fallido deja los 45 elementos y la cámara en `(0, 256)`). Suite: 276 tests; `flutter analyze` sin issues.
- **Notas:** ninguna.

## T12 — `HabitFormSheet`: contenido inicial

**Requisitos:** 1.1, 2.1, 3.1, 4.1, 5.1, 6.1
**Depende de:** ninguno

**Descripción:**

Crear `lib/ui/habit_form_sheet.dart` con `HabitFormSheet extends ConsumerStatefulWidget` (design.md, HabitFormSheet) que muestra, en orden y con los roles del tema (`titleMedium`, `bodyMedium`, `labelLarge`) y tokens existentes: título "Nuevo hábito"; etiqueta "¿Qué hábito querés construir?"; `TextField` de una línea con ejemplo "Leer 20 minutos"; etiqueta "¿Para qué?", con el mismo estilo que las demás (design.md, Pantallas 7; decisión del 2026-12-09); `TextField` de varias líneas (`minLines: 3`) con ejemplo "Para dormir mejor"; etiqueta "Recordatorio" y el campo de hora (no editable como texto) que muestra el texto fijo `Text('21:00')`, sin `TimeOfDay` ni `TimeOfDay.format(context)` (el selector llega en T14 paso 1 y la hora guardada en estado, con su formato vía `TimeOfDay.format(context)`, en T14 paso 2, cada uno con su rojo real; el formato de 24 h en español de 4.4 lo prueba T23 dentro de `CityApp`); franja "Duración: **7 días**" sin interacción; botones "Volver" y "Empezar obra", este último deshabilitado. Los campos se crean **sin `maxLength`**: los límites (24 y 90) y el ocultamiento del contador que Flutter agrega con `maxLength` (`buildCounter` que devuelve `null`) los suma T13, para que sus tests de 2.3 y 3.3 fallen primero (decisión del usuario, 2026-12-09). Sin `maxLength`, Flutter no muestra contador, así que T12 no prueba su ausencia. Las acciones y el comportamiento son T13–T17; el estilo nuevo (velo, borde de foco, relleno, botón de contorno, franja) y las medidas del DS (`Input` de 36 px, `Button` Outline/Primary `lg` de 44 px, sin sombra; design.md, Pantallas) son T21: acá no se fijan colores ni medidas.

Tests en `test/ui/habit_form_sheet_test.dart`, con un helper `pumpForm(tester, {List<Override> overrides = const [], bool use24h = true})` (`Override` de `package:flutter_riverpod/misc.dart`; T12 no usa overrides, los suman T16–T17) que monta `ProviderScope(overrides: overrides)` → `MaterialApp(theme: buildAppTheme(textTheme: testTextTheme), builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: use24h), child: child!), home: Material(child: HabitFormSheet()))`, sin `Scaffold`. El `MediaQuery` va en `builder` (y no envolviendo `home`) para que también alcance a los diálogos que abre T14 con `showTimePicker`; `MediaQuery` no tiene un parámetro `alwaysUse24HourFormat` propio, se pasa por `MediaQueryData`. `use24h` queda con `true` por defecto y ningún test lo pasa en `false`: sin `localizationsDelegates`, `pumpForm` usa el inglés de EE. UU., donde 24 h hace que `TimeOfDay.format` dé "21:00"/"07:30" como espera T14; el caso del dispositivo en 12 h (4.4: igual se ve en 24 h) solo tiene un rojo real con el español de `CityApp` y lo prueba T23. T12 no depende del parámetro (muestra el texto fijo).

Ciclo TDD: el test rojo es cualquiera de los de abajo (el archivo `lib/ui/habit_form_sheet.dart` no existe todavía); la implementación mínima es el árbol de widgets estático, sin controladores ni estado más allá de lo que exige `ConsumerStatefulWidget`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — se ven "Nuevo hábito", un botón "Volver" y un botón "Empezar obra" (`ButtonStyleButton` ancestros de cada texto).
- 2.1 — se ven "¿Qué hábito querés construir?" y el ejemplo "Leer 20 minutos" como `hintText` del primer `TextField` (`find.byType(TextField).at(0)`), cuyo texto está vacío; ese campo es de una línea (`maxLines == 1`).
- 3.1 — se ve la etiqueta "¿Para qué?" (`find.text('¿Para qué?')`, coincidencia exacta, `findsOneWidget`), y el segundo `TextField` (`.at(1)`) tiene `hintText` "Para dormir mejor", texto vacío y `minLines == 3` (varias líneas). Falla si los ejemplos están en los campos cambiados o si el para qué es de una línea.
- 4.1 — se ven "Recordatorio" y "21:00"; hay exactamente dos `TextField` en el formulario (el de hora no es un campo de texto).
- 5.1 — se ve "Duración: 7 días" (`find.text(..., findRichText: true)` si el número va en negrita con un `TextSpan`) y la franja no contiene `EditableText` ni widgets que respondan a toques (`InkWell`, `GestureDetector`, `ButtonStyleButton`).
- 6.1 (inicial) — "Empezar obra" está deshabilitado (`onPressed == null` en su `ButtonStyleButton` ancestro) con el nombre vacío; "Volver" está habilitado (`onPressed != null`, aunque su acción la complete T16).
- Diseño (sin límites todavía) — ningún `TextField` del formulario tiene `maxLength` ni `buildCounter` (revisión al cerrar la tarea, sin test: un test de ausencia lo tendría que borrar T13).
- Diseño (hora fija) — el campo de hora es un `Text('21:00')` literal: `habit_form_sheet.dart` no usa `TimeOfDay`, `TimeOfDay.format` ni `showTimePicker` (revisión al cerrar la tarea, sin test: los suma T14 y sus pasos 1 y 2 deben fallar primero sobre este código).
- Diseño (sin estilo nuevo, capas) — `habit_form_sheet.dart` importa `package:material_ui/material_ui.dart`, `flutter_riverpod` y nada de `lib/data/`; no define colores ni medidas fuera de `AppColors`, `AppShapes` y los roles del tema (revisión, sin test). Los tests previos de `test/ui/` pasan; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-09 — La franja de duración es un `Text('Duración: 7 días')` simple, sin `TextSpan` en negrita — **Justificación:** la negrita de "7 días" es un estilo nuevo y le corresponde a T26; el test usa `findRichText: true` igual, así que sigue valiendo cuando T26 agregue el `TextSpan`.
- 2026-12-09 — El test de 5.1 busca `EditableText`, `InkWell`, `GestureDetector` y `ButtonStyleButton` como ancestros de la franja **dentro de** `HabitFormSheet` (y como descendientes) — **Justificación:** `MaterialApp` pone sus propios detectores por encima del formulario; lo que importa es que la franja no esté envuelta en nada tocable del formulario.
- 2026-12-09 — Botones con `OutlinedButton` ("Volver", `onPressed` vacío hasta T16) y `FilledButton` ("Empezar obra", `onPressed: null`), sin estilo propio; textos con `titleMedium` y `bodyMedium` en `AppColors.ink` — **Justificación:** tareas de comportamiento sin estilo nuevo; el aspecto del DS llega en T24–T28.
- 2026-12-09 — `pumpForm` y los helpers `buttonOf`, `buttonWidget` y `textFieldAt` quedan en `habit_form_sheet_test.dart` — **Justificación:** los reutilizan T13–T17.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/habit_form_sheet_test.dart`, grupo `initial content` (6 tests: título y botones, campo de nombre, campo de para qué, hora 21:00 sin campo de texto, duración sin interacción, "Empezar obra" deshabilitado y "Volver" habilitado). Suite: 282 tests; `flutter analyze` sin issues.
- **Notas:** revisión al cerrar: sin `maxLength` ni `buildCounter`, la hora es el literal `'21:00'` (sin `TimeOfDay` ni `showTimePicker`) y el archivo no importa nada de `lib/data/`.

## T13 — `HabitFormSheet`: límites sin contador y "Empezar obra" habilitado

**Requisitos:** 2.3, 3.3, 6.1, 6.2
**Depende de:** T12

**Descripción:**

Límites (design.md, HabitFormSheet): el `TextField` del nombre suma `maxLength: Habit.maxNameLength` (24) y el del para qué `maxLength: Habit.maxPurposeLength` (90), importando las constantes de `lib/domain/habit.dart` en vez de repetir los números. En Flutter, `maxLength` agrega un `LengthLimitingTextInputFormatter` que cuenta caracteres visibles (`characters.length`), igual que el dominio. Como `maxLength` también hace que Flutter muestre un contador ("0/24", "0/90"), los dos campos suman `buildCounter` que devuelve `null` (sin contador visible, design.md). T12 dejó los campos sin `maxLength` ni `buildCounter` (decisión del usuario, 2026-12-09): todo eso es código nuevo de esta tarea.

Habilitado: "Empezar obra" se habilita cuando `name.trim()` no está vacío (design.md, HabitFormSheet; el `&& !saving` lo suma T16). `HabitFormSheet` pasa a tener un `TextEditingController` para el nombre (creado en `initState`, liberado en `dispose`) y reconstruye al cambiar el texto (`onChanged` o listener del controlador con `setState`). El `onPressed` habilitado apunta a un método `_start` vacío que completa T16 (crear el hábito); en esta tarea no hace nada.

Ciclo TDD, en este orden (cada paso tiene su rojo real sobre el código que dejó T12):

1. Rojo 2.3: con T12 el nombre acepta 25 letras. Verde: `maxLength: Habit.maxNameLength`.
2. Rojo 3.3: con T12 el para qué acepta 91. Verde: `maxLength: Habit.maxPurposeLength`.
3. Rojo "sin contador": después de los pasos 1 y 2, Flutter muestra "0/24" y "0/90". Verde: `buildCounter` que devuelve `null` en los dos campos. Este test se escribe **después** de agregar `maxLength`; antes pasaría sin probar nada.
4. Rojo 6.2: con T12 el botón está siempre deshabilitado. Verde: controlador del nombre + regla `name.trim().isNotEmpty`.

Los casos de emojis de 2.3 y el de solo espacios de 6.1 se escriben junto a los pasos 1 y 4 y pasan ahí mismo: no son rojos propios, sino guardas (fallan si el límite cuenta `text.length` o si la regla usa `isNotEmpty` sin `trim()`).

Tests en `test/ui/habit_form_sheet_test.dart`, grupo `typing`, con `pumpForm` de T12 y `tester.enterText` (pasa por los `inputFormatters`, incluido el de `maxLength`; la plataforma de test por defecto es Android, donde `maxLengthEnforcement` es `enforced`). El texto del campo se lee de `tester.widget<EditableText>(...).controller.text` sobre el `EditableText` descendiente de cada `TextField` (`find.byType(TextField).at(0)` para el nombre, `.at(1)` para el para qué). El estado del botón se lee del `ButtonStyleButton` ancestro de "Empezar obra" (`onPressed == null` es deshabilitado), como en T12.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.3 — con el nombre en `'a' * 24`, `enterText` de `'a' * 24 + 'b'` deja el campo en `'a' * 24`; `enterText` de 25 letras desde vacío deja las primeras 24. Falla sin `maxLength` en el nombre (con el código de T12 quedan las 25).
- 2.3 (visibles) — 23 letras + `'📚'` quedan enteras (24 visibles, 25 unidades UTF-16); 23 letras + `'👨‍👩‍👧'` (emoji compuesto, 8 unidades UTF-16) también. Guarda: falla si el límite cuenta `text.length` (cortaría el emoji).
- 3.3 — con el para qué en `'a' * 90`, `enterText` de `'a' * 90 + 'b'` deja `'a' * 90`. Falla sin `maxLength` en el para qué (con el código de T12 quedan las 91).
- Diseño (límites del dominio) — los `maxLength` usan `Habit.maxNameLength` y `Habit.maxPurposeLength`, no literales `24`/`90` (revisión al cerrar la tarea, sin test).
- Diseño (sin contador) — con los dos campos vacíos y otra vez con los dos en su límite (24 y 90), `find.textContaining(RegExp(r'\d+/\d+'))` no encuentra nada. Falla con `maxLength` sin `buildCounter` (Flutter muestra "0/24" y "0/90", y "24/24" y "90/90" en el límite).
- 6.1 — con el nombre `'   '`, "Empezar obra" sigue deshabilitado; con el nombre vacío y el para qué `'Para dormir'`, también (la regla mira solo el nombre). Guarda: falla si se usa `name.isNotEmpty` sin `trim()` o si mira cualquier campo.
- 6.2 — con `' a '`, se habilita; al volver a `''`, se deshabilita (el botón sigue al texto en los dos sentidos). Con `' ' + 'a' * 22 + ' '` (24 visibles con espacios alrededor, caso borde de design.md) el campo lo acepta entero y el botón se habilita. Falla con el código de T12 (botón siempre deshabilitado) o si el botón no se reconstruye al escribir.
- Diseño (sin regresiones, capas) — los tests de T12 pasan sin cambios (siguen viendo dos `TextField`, los ejemplos y el botón deshabilitado con el nombre vacío); `habit_form_sheet.dart` sigue sin importar nada de `lib/data/`; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-09 — Rojos reales en el orden pedido: 2.3 (quedaban las 25 letras), 3.3 (quedaban las 91), sin contador (Flutter mostraba "0/24" y "0/90" después de agregar `maxLength`) y 6.2 (botón siempre deshabilitado). Los casos de emojis y de solo espacios pasaron en su paso, como guardas.
- 2026-12-09 — `buildCounter` es una función de nivel superior `_noCounter` que devuelve `null` — **Justificación:** se puede pasar a un `TextField` `const` (el del para qué) y la comparten los dos campos.
- 2026-12-09 — El botón se reconstruye con un listener del controlador del nombre que llama a `setState` — **Justificación:** cubre cualquier cambio del texto (incluido `enterText`) sin depender de `onChanged`.
- 2026-12-09 — Helper `fieldText(tester, index)` en el test, que lee `controller.text` del `EditableText` del campo — **Justificación:** lo reutilizan T16 y T17.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/habit_form_sheet_test.dart`, grupo `typing` (6 tests: nombre cortado en 24, emojis cuentan como un carácter, para qué cortado en 90, sin contador vacío ni en el límite, nombre en blanco deshabilita, nombre con texto habilita en los dos sentidos y acepta 24 con espacios alrededor). Suite: 288 tests; `flutter analyze` sin issues.
- **Notas:** revisión al cerrar: los límites usan `Habit.maxNameLength` y `Habit.maxPurposeLength`; `_start` está vacío hasta T16.

## T14 — `HabitFormSheet`: selector de hora

**Requisitos:** 4.2, 4.3
**Depende de:** T12

**Descripción:**

`HabitFormSheet` guarda la hora elegida en un campo del `State` (`TimeOfDay`, inicial `TimeOfDay(hour: 21, minute: 0)`). El campo de hora de T12 (texto fijo "21:00") se vuelve tocable (`InkWell` o `GestureDetector` alrededor del campo, sin volverlo `TextField`): al tocarlo, `await showTimePicker(context: context, initialTime: <hora elegida>)` con el modo por defecto (el reloj nativo de Material, 4.2); si devuelve una hora y el widget sigue montado, `setState` con la nueva; si devuelve `null` (cancelar), no cambia. La hora se muestra con `TimeOfDay.format(context)` (design.md, HabitFormSheet). T16 lee esta hora para armar `ReminderTime(hour, minute)`.

Fuera de esta tarea: el formato de 24 h aunque el dispositivo esté en 12 h (4.4) y el idioma del selector (4.5). Los dos salen del español de Material que configura `CityApp` (design.md, CityApp: idioma: `material_es.arb` usa `H:mm` y `alwaysUse24HourFormat` solo puede forzar 24 h), así que solo se pueden probar con un rojo real dentro de `CityApp`: los prueba T23. `pumpForm` monta `MaterialApp` sin `localizationsDelegates` (inglés de EE. UU., `DefaultMaterialLocalizations`), donde un test de 12 h esperaría "9:00 PM", lo contrario de lo que pide 4.4; por eso T14 no prueba nada con `use24h: false`.

Ciclo TDD, en este orden (cada paso tiene su rojo real sobre el código del paso anterior; sin pruebas de mutación, decisión del usuario, 2026-12-09). Supone que T12 dejó la hora como texto fijo `'21:00'`:

1. Rojo 4.2: con T12, tocar el campo no abre nada. Verde: `InkWell` + `showTimePicker` con `initialTime: const TimeOfDay(hour: 21, minute: 0)`, ignorando el resultado.
2. Rojo 4.3 (confirmar): después de elegir 7:30 y confirmar, el campo sigue en "21:00" y el diálogo reabre con 21:00. Verde: campo `TimeOfDay` en el `State`, `initialTime` desde ese campo, `setState` solo si el resultado no es `null` y el widget sigue montado, y el texto del campo con `TimeOfDay.format(context)` (la forma que fija design.md; con `pumpForm` en 24 h da "21:00" y "07:30"). El caso de cancelar se escribe junto a este paso y pasa ahí mismo: no es rojo propio, sino guarda (falla si el campo toma la hora escrita aunque se cancele o si un `null` lo rompe).

Tests en `test/ui/habit_form_sheet_test.dart`, grupo `reminder`, con `pumpForm` de T12 (con su `use24h: true` por defecto). El campo se toca con `tester.tap(find.text('21:00'))` (o la hora visible) + `pumpAndSettle`. El diálogo se encuentra con `find.byType(TimePickerDialog)` y su hora inicial se lee de `tester.widget<TimePickerDialog>(...).initialTime`. Para elegir una hora: tocar `find.byIcon(Icons.keyboard_outlined)` (botón del diálogo que pasa a modo de entrada en Material 3), escribir hora y minuto con `enterText` sobre los `TextField` descendientes de `TimePickerDialog` (`find.descendant(of: find.byType(TimePickerDialog), matching: find.byType(TextField))`, `.at(0)` hora y `.at(1)` minuto; no confundir con los dos `TextField` del formulario) y confirmar o cancelar tocando el texto de `MaterialLocalizations.of(tester.element(find.byType(TimePickerDialog))).okButtonLabel` o `.cancelButtonLabel`. Se buscan por `MaterialLocalizations` y no por "OK"/"Cancel" literales para que los tests no dependan del idioma. Con `DefaultMaterialLocalizations` y 24 h, los textos esperados son "21:00" y "07:30" (dos dígitos en la hora); el "7:30" de 4.4 es el formato español y lo prueba T23.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.2 — con `pumpForm`, tocar el campo de hora abre exactamente un `TimePickerDialog` con `initialTime == const TimeOfDay(hour: 21, minute: 0)` y en modo reloj (no aparecen los `TextField` de hora y minuto hasta tocar el ícono de teclado). Falla si el campo no responde al toque o abre con otra hora.
- 4.3 (confirmar) — elegir 7:30 en modo de entrada y confirmar cierra el diálogo y el campo muestra "07:30" (y ya no "21:00"); al volver a tocar el campo, el diálogo abre con `initialTime == const TimeOfDay(hour: 7, minute: 30)`. Falla si el campo no guarda la hora o si `initialTime` queda fijo en 21:00.
- 4.3 (cancelar) — abrir el selector, escribir 7:30 en modo de entrada y cancelar cierra el diálogo y el campo sigue mostrando "21:00"; al volver a tocar, abre con `initialTime` 21:00. Falla si el campo toma la hora escrita aunque se cancele, o si un `null` lo rompe.
- Diseño (formato) — el texto del campo sale de `TimeOfDay.format(context)` y no de un formateo propio (revisión al cerrar la tarea, sin test: el rojo que lo distingue es el de 4.4 en T23, con el español).
- Diseño (campo de hora) — sigue habiendo exactamente dos `TextField` en el formulario fuera del diálogo (el campo de hora no se volvió de texto); los tests de T12 y T13 pasan sin cambios; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-09 — Rojos reales en el orden pedido: 4.2 (tocar "21:00" no abría ningún `TimePickerDialog`) y 4.3 confirmar (el campo seguía en "21:00" en vez de "07:30"). El caso de cancelar pasó en el paso 2, como guarda.
- 2026-12-09 — El campo de hora es un `InkWell` alrededor del `Text` con `_reminder.format(context)`, sin borde ni íconos — **Justificación:** el aspecto del campo (campana, reloj, borde del `Input`) es T25.
- 2026-12-09 — Helpers `openPicker`, `typeTime`, `confirmPicker` y `cancelPicker` en el test; los botones del diálogo se buscan con `MaterialLocalizations` — **Justificación:** los reutilizan T16 y T17, y no dependen del idioma.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/habit_form_sheet_test.dart`, grupo `reminder` (3 tests: abre el reloj en 21:00, confirmar 7:30 muestra "07:30" y reabre en 7:30, cancelar deja "21:00"). Suite: 291 tests; `flutter analyze` sin issues.
- **Notas:** revisión al cerrar: el texto sale de `TimeOfDay.format(context)`, sin formateo propio; siguen dos `TextField` en el formulario.

## T15 — `HabitFormSheet`: desplazamiento sobre el teclado

**Requisitos:** 1.5
**Depende de:** T12

**Descripción:**

El contenido de `HabitFormSheet` va dentro de un `SingleChildScrollView` con `padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom)` (design.md, HabitFormSheet). `CityApp` no tiene `Scaffold` (el panel de abajo es un `Align(alignment: Alignment.bottomCenter)` dentro de un `Stack`), así que nada más reacciona al teclado: ese `padding` es lo único que sube el formulario.

Tests en `test/ui/habit_form_sheet_test.dart`, grupo `keyboard`. `pumpForm` (T12) suma un parámetro con nombre `bool atBottom = false` que, si es verdadero, monta `Material(child: Align(alignment: Alignment.bottomCenter, child: HabitFormSheet()))`, igual que lo pondrá `BottomPanel` en `CityApp`; con el valor por defecto el montaje de T12 no cambia. La pantalla se fija como en `city_game_harness.dart`: `tester.view.physicalSize = Size(400, alto)` y `tester.view.devicePixelRatio = 1` (con el `devicePixelRatio` de 3 por defecto, un `viewInsets` de 300 físicos serían 100 lógicos), con `addTearDown(tester.view.reset)` (también restablece `viewInsets`). El teclado se simula con `tester.view.viewInsets = const FakeViewPadding(bottom: 300)` antes de `pumpForm`. El botón se mide con `tester.getRect` sobre el `ButtonStyleButton` ancestro de "Empezar obra", como en T12.

Ciclo TDD, en este orden (cada paso tiene su rojo real sobre el código del paso anterior; sin pruebas de mutación, decisión del usuario, 2026-12-09):

1. Rojo 1.5 (desplaza): en una pantalla de 400 × 200, sin teclado, el formulario no entra; con T12 (sin nada desplazable) hay overflow y arrastrar no mueve nada. Verde: envolver el contenido en `SingleChildScrollView`, todavía sin `padding`. La pantalla es tan baja para que el rojo no dependa del alto exacto del formulario.
2. Rojo 1.5 (sube): en 400 × 800 con el teclado de 300, el formulario (ya desplazable, pero sin `padding`) entra en la pantalla y queda pegado abajo, con "Empezar obra" detrás del teclado. Verde: el `padding` inferior con `MediaQuery.viewInsetsOf(context).bottom`. El caso de 400 × 500 con el teclado (formulario más alto que lo visible) se escribe junto a este paso y pasa ahí mismo: es guarda, no rojo propio.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.5 (desplaza) — con `pumpForm(tester, atBottom: true)` en 400 × 200 sin teclado, `tester.takeException()` es `null` después de montar (sin overflow) y un `tester.drag(find.text('Nuevo hábito'), const Offset(0, -100))` + `pumpAndSettle` deja "Nuevo hábito" más arriba que antes (`getTopLeft(...).dy` menor). Falla con el código de T12 (overflow y el título no se mueve).
- 1.5 (sube) — con `atBottom: true` en 400 × 800 y el teclado de 300, después de `tester.ensureVisible(<botón "Empezar obra">)` + `pumpAndSettle`, el borde inferior del botón es `<= 500` (arriba del teclado) y `takeException()` es `null`. Falla con el `SingleChildScrollView` sin `padding` del paso 1 (el botón queda cerca de `y = 800`).
- 1.5 (sube y desplaza) — con `atBottom: true` en 400 × 500 y el teclado de 300 (solo 200 visibles), sin overflow, y después de `ensureVisible` del botón su borde inferior es `<= 200`. Guarda: fija que con el teclado el formulario sigue siendo desplazable hasta el botón (falla, por ejemplo, si se usa `MediaQuery.paddingOf` en vez de `viewInsetsOf`, o si el `padding` desactiva el desplazamiento).
- Diseño (sin teclado) — `pumpForm` sin `atBottom` monta igual que en T12; los tests de T12, T13 y T14 pasan sin cambios; `habit_form_sheet.dart` sigue sin importar nada de `lib/data/`; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-09 — Rojos reales: paso 1, overflow de 130 px en 400 × 200; paso 2, el botón quedaba con borde inferior en 800 (detrás del teclado). El caso de 400 × 500 con teclado se escribió junto al paso 2 y también estaba rojo con el `SingleChildScrollView` sin `padding` (borde en 500); pasó con el `padding`, como guarda.
- 2026-12-09 — Helper `setScreen(tester, alto, keyboard: …)` en el test, que fija 400 × alto, `devicePixelRatio = 1` y `viewInsets` con `addTearDown(tester.view.reset)` — **Justificación:** los tres tests del grupo repiten esa preparación.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/habit_form_sheet_test.dart`, grupo `keyboard` (3 tests: se desplaza si no entra, sube sobre el teclado, con teclado sigue desplazable hasta el botón). Suite: 294 tests; `flutter analyze` sin issues.
- **Notas:** ninguna.

## T16 — `HabitFormSheet`: "Empezar obra" crea el hábito y "Volver" regresa

**Requisitos:** 1.3, 3.4, 6.3, 6.7
**Depende de:** T6, T7, T13, T14

**Descripción:**

Parte del código que dejan T12–T14: "Volver" con un `onPressed` vacío (T12), el controlador del nombre y el método `_start` vacío al que apunta "Empezar obra" cuando el nombre no está vacío (T13), y la hora elegida como `TimeOfDay` en el `State` (T14).

"Empezar obra" (`_start`): suma un `TextEditingController` para el para qué (creado en `initState`, liberado en `dispose`; hasta ahora solo el nombre tenía controlador). La parcela sale de `ref.read(plotSelectionProvider)`, que con el formulario visible es siempre `ConfirmedPlot` (lo garantiza `BottomPanel`, T18): se toma con `as ConfirmedPlot`, sin rama defensiva (no tendría rojo). Llama a `ref.read(habitStoreProvider.notifier).create(name: <texto del nombre>, purpose: <texto del para qué>, reminder: ReminderTime(hora.hour, hora.minute), plot: plot)` con los textos tal cual: el recorte de espacios ya lo hace `Habit.create` (T2/T6), el formulario no lo repite. Guardando (6.7): un `bool saving` en el `State`; `_start` hace `setState(() => saving = true)` antes de llamar a `create`, y la regla del botón pasa a `name.trim().isNotEmpty && !saving` (design.md, HabitFormSheet). "Volver": `ref.read(plotSelectionProvider.notifier).back()` (T7).

Fuera de esta tarea: volver a `saving = false` y el mensaje de error cuando `create` lanza `HabitStorageException` son T17 (su rojo es que el botón no se rehabilita). En el camino feliz `_start` no hace `setState` después del `await`: al publicarse el hábito, `BottomPanel` desmonta el formulario (T18/T19), y un `saving = false` ahí no tendría rojo. Por eso tampoco hace falta chequear `mounted` en esta tarea.

Ciclo TDD, en este orden (cada paso tiene su rojo real sobre el código del paso anterior; sin pruebas de mutación, decisión del usuario, 2026-12-09):

1. Rojo 1.3: con T12, tocar "Volver" no cambia la selección (sigue `ConfirmedPlot(Plot(4, 7))`). Verde: `onPressed` de "Volver" llama a `back()`.
2. Rojo 6.3: con T13, `_start` está vacío y tocar "Empezar obra" no guarda nada (`fake.saved == null`). Verde: controlador del para qué y `_start` que llama a `create` con la parcela confirmada y la hora elegida. El caso de 3.4 se escribe junto a este paso y pasa ahí mismo: es guarda, no rojo propio (falla si el formulario fija el para qué, la parcela o la hora en vez de leerlos).
3. Rojo 6.7: con el paso 2, mientras el `save` del falso está pendiente el botón sigue habilitado y un segundo toque llama otra vez a `save` (`saveCount == 2`). Verde: `saving` y la regla `&& !saving`.

Tests en `test/ui/habit_form_sheet_test.dart`, grupo `actions`, con `pumpForm(tester, overrides: [habitRepositoryProvider.overrideWithValue(fake), habitSeedProvider.overrideWithValue(() => 42)])` (parámetro de T12) y `FakeHabitRepository` (T6), uno nuevo por test. El contenedor se obtiene con `ProviderScope.containerOf(tester.element(find.byType(HabitFormSheet)))` y, antes de interactuar, la selección se lleva a `ConfirmedPlot` con `select` + `confirm` sobre él. Los textos se escriben con `tester.enterText` sobre `find.byType(TextField).at(0)` (nombre) y `.at(1)` (para qué), y la hora se elige con la técnica de T14 (modo de entrada, "07:30" con `pumpForm` en 24 h). El estado del botón se lee del `ButtonStyleButton` ancestro de "Empezar obra", como en T12–T13. Como `Habit` no tiene `==`, el hábito se compara campo por campo.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.3 — con la selección en `ConfirmedPlot(Plot(4, 7))`, tocar "Volver" + `pump` deja `plotSelectionProvider` en `ChoosingPlot(Plot(4, 7))`, `fake.saveCount == 0` y `habitStoreProvider` en `null`. Falla con el `onPressed` vacío de T12 (sigue `ConfirmedPlot`).
- 6.3 — con la selección en `ConfirmedPlot(Plot(4, 7))`, nombre `'  Leer  '`, para qué `'  Para dormir  '` y 7:30 elegida, tocar "Empezar obra" + `pump` deja `fake.saveCount == 1` y en `fake.saved` un hábito con nombre `'Leer'`, para qué `'Para dormir'`, `reminder == ReminderTime(7, 30)`, `plot == Plot(4, 7)`, `seed == 42` y `completedDates` vacío; `habitStoreProvider` es ese mismo hábito (`same(fake.saved)`). Falla con el `_start` vacío de T13 (`fake.saved == null`).
- 3.4 — con la selección en `ConfirmedPlot(Plot(10, 2))`, nombre `'Leer'`, para qué sin tocar y la hora sin cambiar, tocar "Empezar obra" + `pump` crea un hábito con para qué `''`, `plot == Plot(10, 2)` y `reminder == ReminderTime(21, 0)`. Guarda: falla si el formulario fija el para qué, la parcela o la hora del caso 6.3 en vez de leerlos.
- 6.7 — con la selección confirmada, nombre `'Leer'` y `fake.pending = Completer()`, tocar "Empezar obra" + `pump` deja el botón deshabilitado (`onPressed == null`) y `saveCount == 1`; un segundo toque + `pump` deja `saveCount == 1`; al completar `pending` + `pump`, `saveCount` sigue en 1 y `habitStoreProvider` no es `null`. Falla con el código del paso 2 (botón habilitado y `saveCount == 2`).
- Diseño (sin `setState` tras el éxito) — `_start` no llama a `setState` después del `await` de `create` (revisión al cerrar la tarea, sin test; el camino de error lo suma T17).
- Diseño (sin regresiones, capas) — los tests de T12–T15 pasan sin cambios (con el nombre vacío "Empezar obra" sigue deshabilitado; sin overrides, `pumpForm` no lee `habitRepositoryProvider` hasta tocar "Empezar obra"); `habit_form_sheet.dart` importa `lib/game/` (providers de hábito y de selección) y `lib/domain/`, nada de `lib/data/`; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-09 — Rojos reales en el orden pedido: 1.3 (seguía `ConfirmedPlot`), 6.3 (`saveCount == 0`; 3.4 también falló ahí porque `fake.saved` era `null`, y pasó con el mismo verde, como guarda) y 6.7 (el botón seguía habilitado durante el guardado).
- 2026-12-09 — Helper `pumpFormOnPlot(tester, fake, plot: …)` en el test: monta con el falso y la semilla 42, y lleva la selección a `ConfirmedPlot` — **Justificación:** lo repiten los tests de `actions` y los de T17.
- 2026-12-09 — `ReminderTime` se construye sin `const` en los tests — **Justificación:** su constructor no es `const` (valida hora y minuto).
- 2026-12-09 — `_start` es `Future<void>` con `setState(() => _saving = true)` antes del `await create(...)` y nada después — **Justificación:** criterio de diseño "sin `setState` tras el éxito"; el error lo maneja T17.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/habit_form_sheet_test.dart`, grupo `actions` (4 tests: "Volver" vuelve a elegir la misma parcela, "Empezar obra" guarda y publica el hábito con los datos recortados, para qué y hora sin tocar, botón deshabilitado mientras guarda). Suite: 298 tests; `flutter analyze` sin issues.
- **Notas:** revisión al cerrar: `habit_form_sheet.dart` importa `lib/domain/` y `lib/game/`, nada de `lib/data/`.

## T17 — `HabitFormSheet`: error al guardar y reintento

**Requisitos:** 7.1, 7.3
**Depende de:** T16 (`_start`, `saving` y la regla `&& !saving`; la hora elegida es de T14)

**Descripción:**

Parte del `_start` de T16: `setState(() => saving = true)` y `await create(...)` sin `try`, así que hoy un `HabitStorageException` se escapa del `onPressed` y `saving` queda en `true` para siempre (botón deshabilitado). Esta tarea envuelve el `await` en `try { … } on HabitStorageException { … }` (solo esa excepción, design.md, HabitFormSheet): en el `catch`, `if (!mounted) return;` y después `setState(() { saving = false; error = true; })`. Con `error == true`, el formulario muestra el texto "No se pudo guardar. Probá de nuevo." arriba de los botones (design.md, Interfaz, Estados), con un rol del tema y sin color propio: el color del mensaje es estilo nuevo y lo fija T27 (7.1 estilo). Los datos no se tocan: los controladores y la hora no se limpian. El camino feliz no cambia (sigue sin `setState` después del `await`, T16).

Tests en `test/ui/habit_form_sheet_test.dart`, grupo `save error`, con el mismo montaje del grupo `actions` de T16 (`pumpForm` con el falso y la semilla 42, selección llevada a `ConfirmedPlot(Plot(4, 7))`, textos con `enterText`, hora con la técnica de T14, botón leído del `ButtonStyleButton` ancestro). El fallo se provoca con `fake.failNext = true`; para el paso 3, con `fake.pending = Completer()` completado después con `pending.completeError(<una HabitStorageException>)` (el falso de T6 espera `pending.future` dentro de `save`, así que ese error sale de `save` sin que `saved` cambie).

Ciclo TDD, en este orden (cada paso tiene su rojo real sobre el código del paso anterior; sin pruebas de mutación, decisión del usuario, 2026-12-09):

1. Rojo 7.1 (botón): con T16, después del guardado fallido el test falla por la `HabitStorageException` que se escapa del `onPressed` y, sin ella, "Empezar obra" seguiría deshabilitado (`saving` en `true`). Verde: `try`/`on HabitStorageException` con `setState(() => saving = false)`. El caso de 7.3 (reintento) y el de datos intactos se escriben junto a este paso y pasan ahí mismo: son guardas, no rojos propios.
2. Rojo 7.1 (mensaje): con el paso 1, el botón se rehabilita pero no hay mensaje. Verde: campo `error`, `error = true` en el `catch` y el `Text` arriba de los botones cuando `error`. El caso "sin error antes de tocar" se escribe junto a este paso y pasa ahí mismo: es guarda (falla si el mensaje se muestra siempre).
3. Rojo (desmontado): con el paso 2, si el formulario se desmonta mientras el guardado está pendiente y después falla, el `setState` del `catch` corre sobre un `State` ya liberado y Flutter lanza `setState() called after dispose()`. Verde: `if (!mounted) return;` antes del `setState`. En la app pasa si se toca "Volver" durante el guardado (`BottomPanel`, T18, desmonta el formulario); acá se desmonta con `tester.pumpWidget(const SizedBox())`.

**Criterios de aceptación (trazados desde requirements.md):**

- 7.1 (botón y estado) — con nombre `'Leer'`, `fake.failNext = true`, tocar "Empezar obra" + `pump`: `tester.takeException()` es `null`, "Empezar obra" está habilitado (`onPressed != null`), `habitStoreProvider` es `null`, `fake.saved` es `null` y `fake.saveCount == 1`. Falla con el código de T16 (la excepción se escapa y el botón queda deshabilitado).
- 7.1 (datos intactos) — en el mismo recorrido, con nombre `'Leer'`, para qué `'Para dormir'` y 7:30 elegida antes de tocar, después del fallo los campos siguen en `'Leer'` y `'Para dormir'` (`controller.text` del `EditableText` de cada `TextField`) y el campo de hora sigue mostrando "07:30". Guarda: falla si el `catch` limpia los controladores o vuelve la hora a 21:00.
- 7.1 (mensaje) — después del fallo se ve exactamente un "No se pudo guardar. Probá de nuevo." y su borde inferior (`tester.getRect(...).bottom`) es `<=` al borde superior del `ButtonStyleButton` de "Volver" (arriba de los botones). Falla con el código del paso 1 (sin mensaje) o si el texto se pone debajo de los botones.
- 7.1 (sin error) — recién montado, y con el nombre escrito antes de tocar "Empezar obra", el mensaje no está. Guarda: falla si el mensaje no depende de `error`.
- 7.3 — después del fallo (`failNext` ya volvió a `false`), tocar otra vez "Empezar obra" + `pump` deja `fake.saveCount == 2`, en `fake.saved` un hábito con nombre `'Leer'`, para qué `'Para dormir'`, `reminder == ReminderTime(7, 30)`, `plot == Plot(4, 7)` y `seed == 42`, y `habitStoreProvider` es ese mismo hábito (`same(fake.saved)`). Guarda: falla si el reintento pierde algún dato o si el botón no se rehabilitó.
- Diseño (desmontado) — con nombre `'Leer'` y `fake.pending = Completer()`, tocar "Empezar obra" + `pump`, desmontar con `tester.pumpWidget(const SizedBox())`, completar `pending` con una `HabitStorageException` y `pump`: `tester.takeException()` es `null` y el test no termina con un error asíncrono. Falla con el código del paso 2 (`setState() called after dispose()`).
- Diseño (solo `HabitStorageException`) — el `catch` es `on HabitStorageException`, no un `catch` general (revisión al cerrar la tarea, sin test: otro error es un defecto y debe verse).
- Diseño (sin estilo nuevo, sin regresiones, capas) — el mensaje no fija color ni medidas propias (lo hace T27); los tests de T12–T16 pasan sin cambios (el grupo `actions` de T16 no ve el mensaje porque el falso no falla); `habit_form_sheet.dart` sigue sin importar nada de `lib/data/` (importa `HabitStorageException` de `lib/domain/`); `flutter analyze` sin issues.

**Decision log:**

- 2026-12-09 — Rojos reales en el orden pedido: paso 1, la `HabitStorageException` se escapaba del `onPressed` (los tres tests del paso fallaron por eso; datos intactos y reintento pasaron con el mismo verde, como guardas); paso 2, no había mensaje; paso 3, `setState() called after dispose()` al fallar el guardado con el formulario desmontado.
- 2026-12-09 — El mensaje usa `textTheme.bodyMedium` sin `copyWith` de color — **Justificación:** sin color propio; el color del mensaje (y el ícono de alerta) es estilo. El criterio de diseño de esta tarea nombra T21, pero en la tabla de tareas el mensaje de error es T27; el comentario del código apunta a T27.
- 2026-12-09 — Helper `failOnce` dentro del grupo `save error`: escribe 'Leer', 'Para dormir', elige 7:30, pone `failNext` y toca "Empezar obra" — **Justificación:** el recorrido se repite en cuatro tests.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/habit_form_sheet_test.dart`, grupo `save error` (6 tests: el botón se rehabilita sin excepción ni hábito, los datos quedan intactos, el reintento crea el hábito, el mensaje aparece arriba de los botones, sin mensaje antes del fallo, un fallo con el formulario desmontado no lanza). Suite: 304 tests; `flutter analyze` sin issues.
- **Notas:** revisión al cerrar: el `catch` es `on HabitStorageException`; el camino feliz sigue sin `setState` después del `await`.

## T18 — `BottomPanel`: tarjeta, formulario o nada

**Requisitos:** 1.1, 1.2, 6.5, 6.8, 8.2, 8.3
**Depende de:** T6 (`habitStoreProvider`, `initialHabitProvider` y `FakeHabitRepository`), T12 (`HabitFormSheet`)

**Descripción:**

Crear `lib/ui/bottom_panel.dart` con `BottomPanel extends ConsumerWidget` (design.md, BottomPanel), que decide con `ref.watch` (no `ref.read`) sobre `habitStoreProvider` y `plotSelectionProvider`: con hábito, `const SizedBox.shrink()`; sin hábito y con `ConfirmedPlot`, el `HabitFormSheet`; si no, `const PlotCard()`. `PlotCard` no cambia (con `ConfirmedPlot` ya devuelve `SizedBox.shrink`, pero `BottomPanel` no lo monta en ese caso). Importa `lib/game/` (providers de hábito y de selección), `plot_card.dart`, `habit_form_sheet.dart` y `package:material_ui/material_ui.dart`; nada de `lib/data/`.

Material: `CityApp` no tiene `Scaffold` ni `Material` sobre el panel (`Align(alignment: Alignment.bottomCenter)` dentro de un `Stack`), y los `TextField` de `HabitFormSheet` necesitan un `Material` ancestro (en T12–T17 lo pone `pumpForm`). `BottomPanel` envuelve el formulario en `Material(type: MaterialType.transparency, child: HabitFormSheet())`, igual que `PlotCard` envuelve su tarjeta: no pinta nada ni absorbe toques fuera del formulario. Si T21 mueve ese `Material` adentro del sheet, lo anota y estos tests siguen pasando.

Tests en `test/ui/bottom_panel_test.dart`, con un helper `pumpPanel(tester, container)` que monta, igual que `pumpPlotCard` de `plot_card_test.dart`, `UncontrolledProviderScope(container: container, child: MaterialApp(theme: buildAppTheme(textTheme: testTextTheme), home: const Align(alignment: Alignment.bottomCenter, child: BottomPanel())))` + `pump`: el mismo lugar que le da `CityApp`, **sin** `Material` ni `Scaffold` arriba (es lo que obliga al `Material` del formulario). El contenedor es `ProviderContainer.test(overrides: [...])` por test: sin overrides para los casos sin hábito; `initialHabitProvider.overrideWithValue(habit)` con `habit = Habit.create(name: 'Leer', reminder: ReminderTime(21, 0), plot: const Plot(12, 3), seed: 1)` (como en T10); `habitRepositoryProvider.overrideWithValue(fake)` y `habitSeedProvider.overrideWithValue(() => 42)` con `FakeHabitRepository` (T6) para el caso de `create`. La bienvenida y "Parcela lista" se buscan por texto (`'Elegí una parcela para construir tu hábito'`, `'Parcela lista'`); el formulario, con `find.byType(HabitFormSheet)` y "Nuevo hábito".

Ciclo TDD, en este orden (cada paso tiene su rojo real sobre el código del paso anterior; sin pruebas de mutación, decisión del usuario, 2026-12-09):

1. Rojo 8.3: `lib/ui/bottom_panel.dart` no existe (el test no compila). Verde: `BottomPanel` que devuelve siempre `const PlotCard()`. El caso de `ChoosingPlot` (1.2) se escribe junto a este paso y pasa ahí mismo: es guarda.
2. Rojo 1.1: con el paso 1, al confirmar la parcela no aparece nada (`PlotCard` se oculta con `ConfirmedPlot`). Verde: `ref.watch(plotSelectionProvider)` y, con `ConfirmedPlot`, el `HabitFormSheet` dentro del `Material` transparente (sin él, el mismo test falla con "No Material widget found" de `TextField`).
3. Rojo 8.2: con el paso 2, un hábito inicial con la selección en `NoPlot` muestra la bienvenida. Verde: `ref.watch(habitStoreProvider)` primero y, si no es `null`, `SizedBox.shrink()`. El caso 6.5 (crear con el formulario visible) se escribe junto a este paso y pasa ahí mismo: es guarda.

**Criterios de aceptación (trazados desde requirements.md):**

- 8.3 — sin hábito y con `NoPlot`, se ve un `PlotCard` con la bienvenida y no hay `HabitFormSheet`. Falla con el archivo inexistente (paso 1).
- 1.2 — sin hábito y con `ChoosingPlot(Plot(4, 7))` (seleccionada antes de montar), se ve "Parcela lista" con "Construir acá" y no hay `HabitFormSheet`. Guarda del paso 1: falla si el formulario aparece antes de confirmar.
- 1.1 — sin hábito, montado con `ChoosingPlot(Plot(4, 7))`, `confirm()` sobre el contenedor + `pump` deja exactamente un `HabitFormSheet` con "Nuevo hábito", "Volver" y "Empezar obra", ningún texto de `PlotCard` (ni bienvenida ni "Parcela lista") y `tester.takeException()` en `null`. Falla con el código del paso 1 (no aparece nada), si `BottomPanel` lee la selección con `ref.read` (no se reconstruye al confirmar) o si falta el `Material` (excepción de `TextField`).
- 8.2 / 6.8 — con `initialHabitProvider` sobreescrito y la selección en `NoPlot`, no hay `PlotCard` (`find.byType(PlotCard)`) ni `HabitFormSheet`, ni la bienvenida. Falla con el código del paso 2 (muestra la bienvenida porque mira solo la selección).
- 6.5 / 6.8 — con el falso, `select(Plot(4, 7))` + `confirm()` y el formulario visible, `await container.read(habitStoreProvider.notifier).create(name: 'Leer', purpose: '', reminder: ReminderTime(21, 0), plot: Plot(4, 7))` + `pump` deja sin `HabitFormSheet`, sin `PlotCard` y sin la bienvenida. Guarda del paso 3: falla si `BottomPanel` no mira el hábito (con T8 la selección pasa a `NoPlot` y se vería la bienvenida).
- Diseño (sin regresiones, capas) — `plot_card.dart` no cambia y los tests de `plot_card_test.dart` y de `habit_form_sheet_test.dart` pasan sin cambios; `bottom_panel.dart` no importa nada de `lib/data/`; `CityApp` todavía no usa `BottomPanel` (es T19); `flutter analyze` sin issues.

**Decision log:**

- 2026-12-09 — Rojos reales en el orden pedido: paso 1, el archivo no existía (no compilaba); paso 2, no aparecía el formulario al confirmar. Se comprobó además que con el `HabitFormSheet` sin el `Material` transparente el mismo test falla con "No Material widget found". Paso 3, con hábito inicial se veía el `PlotCard`.
- 2026-12-09 — El caso 6.5 / 6.8 también estaba rojo antes del paso 3 (con T8 la selección vuelve a `NoPlot` y se veía la bienvenida) y pasó con el mismo verde, como guarda.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/bottom_panel_test.dart` (5 tests: bienvenida sin hábito ni parcela, "Parcela lista" sin formulario mientras se elige, el formulario reemplaza a la tarjeta al confirmar, con hábito no se ve nada, al crear el hábito desaparece el formulario). Suite: 309 tests; `flutter analyze` sin issues.
- **Notas:** `plot_card.dart` no cambió; `CityApp` todavía monta `PlotCard` (T19).

## T19 — `CityApp` con `BottomPanel`: flujo completo

**Requisitos:** 1.1, 1.3, 6.5, 6.6, 6.8, 7.2, 8.1, 8.2, 8.3
**Depende de:** T11 (`HabitSiteComponent` en la escena; trae T8–T10), T16, T17, T18

**Descripción:**

En `lib/ui/city_app.dart`, el `Align(alignment: Alignment.bottomCenter)` del `Stack` muestra `const BottomPanel()` en vez de `const PlotCard()` (design.md, BottomPanel); el import de `plot_card.dart` pasa a `bottom_panel.dart` y se actualiza el comentario de la clase. Es el único cambio de `lib/`: la escena (T10–T11), el panel (T18) y el formulario (T12–T17) ya están probados por separado; esta tarea prueba que el cableado los junta en la app real.

Harness: `pumpCityApp` (`test/ui/city_app_test.dart`) suma un parámetro con nombre opcional `List<Override> overrides = const []` (`Override` de `package:flutter_riverpod/misc.dart`, como en T10) que pasa a `ProviderScope(overrides: overrides, child: const CityApp(textTheme: testTextTheme))`. Las llamadas sin argumentos siguen igual. T23 lo reutiliza.

Tests en `test/ui/city_app_test.dart`, grupo nuevo `habit form`, con `FakeHabitRepository` (T6, `../game/habit/fake_habit_repository.dart`), uno nuevo por test, por `overrides: [habitRepositoryProvider.overrideWithValue(fake)]`. Técnicas:

- Solo `pump()`, nunca `pumpAndSettle`: el bucle de Flame programa un frame tras otro y `pumpAndSettle` no termina (los tests de escena existentes usan solo `pump`).
- Crear el hábito: `tester.enterText(find.byType(TextField).at(0), 'Leer')` + `pump`, `tester.ensureVisible` del `ButtonStyleButton` ancestro de "Empezar obra" + `pump`, `tap` + dos `pump()` (el primero publica el hábito y reconstruye; el segundo deja que el bucle de Flame procese el `removeFromParent` de `clearPlot`). Si hace falta otro `pump`, se anota en el Decision log.
- Elementos de la parcela: `game.world.children.whereType<DecorComponent>()` y `touchesPlot(c.decor, plot)` de `lib/game/scatter/plot_clearing.dart`. Cámara: `game.camera.viewfinder.position` con `isVectorCloseTo` (como en `city_game_test.dart`) y `zoom`.
- La parcela `Plot(12, 3)` se selecciona con `containerOf(tester).read(plotSelectionProvider.notifier).select(const Plot(12, 3))` + `pump`: con la cámara inicial su centro (`(288, 272)`) queda fuera de la pantalla de 400 de ancho, así que no se puede tocar y el movimiento de cámara se nota. Tiene elementos encima (lo fija el test de `clearPlot` existente).

Test existente `tap, confirm, then further taps change nothing`: después de "Construir acá" sigue sin contenido de `PlotCard` (`_cardContent()` no encuentra nada) y ahora además debe verse el formulario ("Nuevo hábito"). El toque de 5.3 en `Offset(200, 400)` puede caer sobre el formulario y pasar sin probar nada; se mueve a `Offset(200, 250)`, que con la cámara inicial cae dentro del mapa, con una precondición `tester.getRect(find.byType(HabitFormSheet)).top > 250` (si el formulario de prueba resulta más alto, se elige un punto más arriba dentro del mapa y se anota). El cambio se anota en el Decision log.

Ciclo TDD, un solo paso (sin pruebas de mutación, decisión del usuario, 2026-12-09): el rojo son los tests de 1.1 y de 8.1 / 8.2, escritos juntos contra el `CityApp` actual, que fallan por la misma causa (`CityApp` monta `PlotCard`): el de 1.1 porque al confirmar `PlotCard` se oculta y no aparece "Nuevo hábito"; el de 8.2 porque con hábito inicial la selección es `NoPlot` (T8) y `PlotCard` muestra la bienvenida. El cambio al test existente también falla ahí (espera el formulario). Verde: `BottomPanel` en el `Align`. Los demás criterios son guardas de integración que pasan con ese mismo cambio (sus piezas ya tienen rojo propio en T7, T10, T11, T16–T18): fallan si el cableado no junta la escena, el panel y el formulario sobre el mismo `ProviderScope`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — sin overrides, `tapAt(Offset(129.6, 352))` + `pump`, tocar "Construir acá" + `pump`: hay exactamente un `HabitFormSheet` con "Nuevo hábito", "Volver" y "Empezar obra", no está "Parcela lista" ni la bienvenida y `tester.takeException()` es `null`. Falla con el `CityApp` actual (no aparece nada al confirmar).
- 1.1 (toques fuera del formulario) — en el mismo recorrido, con el formulario abierto, `tester.dragFrom(const Offset(200, 250), const Offset(-100, 0))` + `pump` mueve la cámara (`position` es `isNot(isVectorCloseTo(0, 256))`, como en `a drag moves the camera and selects nothing` de `city_game_test.dart`) y la selección sigue `ConfirmedPlot(Plot(4, 7))`. Guarda: falla si el `Material` del formulario (T18) u otro widget del panel absorbe los gestos fuera del formulario.
- 1.3 — desde el formulario abierto, tocar "Volver" + `pump`: no hay `HabitFormSheet`, se ven "Parcela lista", "Construir acá" y "Cancelar", la selección es `ChoosingPlot(Plot(4, 7))` y el `GhostPlotComponent` está visible en `Plot(4, 7)`. Guarda.
- 6.5 / 6.6 — con el falso, `Plot(12, 3)` seleccionada por el contenedor, tocar "Construir acá" + `pump` y crear el hábito con `'Leer'`: `fake.saved` no es `null`, no hay `HabitFormSheet`, `PlotCard` (contenido) ni bienvenida, ningún `DecorComponent` toca `Plot(12, 3)`, el fantasma tiene `isVisible == false` y la cámara está en `isVectorCloseTo(288, 272)` con `zoom == MapConfig.initialZoom`. Guarda.
- 6.8 — en el mismo test, después, `tapAt(Offset(200, 400))` + `pump`: la selección sigue `NoPlot`, el fantasma oculto y no hay bienvenida, "Parcela lista" ni formulario. Guarda.
- 7.2 — con el falso y `fake.failNext = true`, el mismo recorrido hasta tocar "Empezar obra" (dos `pump`): sigue el `HabitFormSheet` con "No se pudo guardar. Probá de nuevo.", `habitStoreProvider` es `null`, la selección sigue `ConfirmedPlot(Plot(12, 3))`, hay 45 `DecorComponent` y la cámara sigue en `isVectorCloseTo(0, 256)`. Guarda.
- 8.1 / 8.2 — con `overrides: [initialHabitProvider.overrideWithValue(habit)]` y `habit = Habit.create(name: 'Leer', reminder: ReminderTime(21, 0), plot: const Plot(12, 3), seed: 1)` (como en T10 y T18): justo después de `pumpCityApp` no hay bienvenida, `PlotCard` (contenido) ni formulario, ningún `DecorComponent` toca `Plot(12, 3)` y la cámara está en `isVectorCloseTo(288, 272)`; después de `tapAt(Offset(200, 400))` + `pump`, la selección sigue `NoPlot` y no aparece "Parcela lista". Falla con el `CityApp` actual (se ve la bienvenida).
- 8.3 — sin overrides, `opens with the welcome card and no plot` y los demás tests previos de `city_app_test.dart` (salvo el ajuste descrito del de 5.3) pasan sin cambios.
- Diseño (sin regresiones, capas) — `city_app.dart` ya no importa `plot_card.dart` y no importa nada de `lib/data/`; los tests de `bottom_panel_test.dart`, `habit_form_sheet_test.dart`, `plot_card_test.dart` y de `test/game/` pasan sin cambios; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-09 — Rojo real con el `CityApp` anterior: fallaron los cinco tests nuevos (sin formulario al confirmar, o la bienvenida visible con hábito inicial) y el test existente ajustado (no se veía "Nuevo hábito"). Verde: `BottomPanel` en el `Align`; único cambio en `lib/`.
- 2026-12-09 — Test existente `tap, confirm, then further taps change nothing`: suma `find.text('Nuevo hábito')` después de confirmar, y el toque de 5.3 pasa de `Offset(200, 400)` a `Offset(200, 250)` con la precondición `getRect(HabitFormSheet).top > 250` — **Justificación:** el formulario ocupa la parte de abajo y el toque en `y = 400` podía caer sobre él; la precondición se cumple con el formulario sin estilo actual.
- 2026-12-09 — Dos `pump()` después de tocar "Empezar obra" alcanzaron (no hizo falta un tercero).
- 2026-12-09 — `isVectorCloseTo` se copió otra vez en `city_app_test.dart`, junto a los helpers `_buttonOf`, `_decorOf` y `_gameOf` — **Justificación:** sigue sin haber un archivo compartido de matchers de `Vector2`; no se tocaron los archivos de `test/game/`.
- 2026-12-09 — El 7.2 pone `failNext = true` antes de montar en vez de justo antes de tocar — **Justificación:** el falso solo se usa al tocar "Empezar obra", así que es equivalente y simplifica el helper `createOnPlot` compartido con 6.5.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/city_app_test.dart`, grupo `habit form` (5 tests: confirmar abre el formulario y los arrastres por encima mueven la cámara, "Volver" trae la tarjeta y el fantasma, crear limpia y centra y después los toques no eligen nada, un guardado fallido deja el formulario y la escena, un hábito guardado arranca limpio y centrado sin tarjeta), más el ajuste del test de 5.3. Suite: 314 tests; `flutter analyze` sin issues.
- **Notas:** `city_app.dart` ya no importa `plot_card.dart`.

## T20 — `main`: cargar el hábito antes de `runApp`

**Requisitos:** 8.1, 8.2, 8.3 (cableado; 6.4 como soporte: lo creado se guarda en el almacenamiento real)
**Depende de:** T5 (`SharedPrefsHabitRepository`; trae T3 para `HabitJsonCodec`), T6 (providers), T19 (sin `BottomPanel` en `CityApp`, la bienvenida se ve aunque haya hábito y el test de 8.2 no puede pasar)

**Descripción:**

`lib/main.dart` pasa a `Future<void> main() async` según design.md (main): `WidgetsFlutterBinding.ensureInitialized()`, `SharedPrefsHabitRepository(await SharedPreferences.getInstance())` y `ProviderScope(overrides: [habitRepositoryProvider.overrideWithValue(repo), initialHabitProvider.overrideWithValue(repo.load())], child: const CityApp())`. `CityApp` sigue sin `textTheme` (Nunito en producción).

Tests en `test/main_test.dart` (espeja `lib/main.dart`), que llaman al `main` real (`import 'package:ciudad_de_habitos/main.dart' as app;`) sin red: `setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false)`, como el grupo `default text theme` de `app_theme_test.dart`. Así `google_fonts` no descarga nada: el intento de carga de Nunito falla por dentro (solo un `debugPrint`) y el texto se dibuja con la fuente de reserva. Verificado por el planner el 2026-12-09 con una prueba descartable: llamar al `main` actual dentro de `testWidgets` con eso y `SharedPreferences.setMockInitialValues({})` monta la app, carga el juego y muestra la bienvenida sin excepciones ni red.

Helper local `pumpMain(tester, Map<String, Object> saved)`: `SharedPreferences.setMockInitialValues(saved)` (reinicia también la instancia que guarda `getInstance`), pantalla de 400 × 800 con `devicePixelRatio = 1` y `addTearDown(tester.view.reset)` (como `pumpCityApp`), `await app.main()`, `pump()`, y después lo mismo que `pumpCityApp`: tomar el `CityGame` del `RiverpodAwareGameWidget`, `await tester.runAsync(() => game.loaded)` y dos `pump()`. Devuelve el juego. El contenedor se lee con `containerOf` de `test/game/city_game_harness.dart`. Solo `pump()`, nunca `pumpAndSettle` (bucle de Flame). El hábito guardado se arma con `HabitJsonCodec.encode(Habit.create(name: 'Leer', reminder: ReminderTime(21, 0), plot: const Plot(12, 3), seed: 1))` bajo la clave `SharedPrefsHabitRepository.key` (`Plot(12, 3)` tiene elementos encima, como en T10 y T19).

Ciclo TDD, un solo paso (sin pruebas de mutación, decisión del usuario, 2026-12-09): el rojo son los tests de 8.1 / 8.2 y de 6.4 (soporte), escritos juntos contra el `main` actual (síncrono, `ProviderScope` sin overrides), que fallan por la misma causa: el de 8.1 / 8.2 porque `initialHabitProvider` queda en `null` y se ve la bienvenida con los 45 elementos; el de 6.4 porque `create` lee `habitRepositoryProvider` sin sobreescribir y lanza `UnimplementedError`. Verde: el `main` de design.md. El de 8.3 es una guarda que ya pasa con el `main` actual (sin hábito guardado, el arranque es el de siempre).

Lo único que no se puede probar en `flutter test` es `WidgetsFlutterBinding.ensureInitialized()`: en los tests el binding ya existe, así que quitarlo no hace fallar nada. Sin él, en el dispositivo `SharedPreferences.getInstance()` antes de `runApp` falla al usar el canal de plataforma; se verifica en T22 (pasos 1 y 6: la app arranca en el A55 sin y con hábito guardado).

**Criterios de aceptación (trazados desde requirements.md):**

- 8.1 / 8.2 — con el hábito guardado en `Plot(12, 3)`, justo después de `pumpMain`: no está la bienvenida ("Elegí una parcela para construir tu hábito"), ni "Parcela lista", ni `HabitFormSheet`; `containerOf(tester).read(habitStoreProvider)` no es `null`, con nombre `'Leer'` y `plot == Plot(12, 3)`; ningún `DecorComponent` toca `Plot(12, 3)` (`touchesPlot`) y la cámara está en `isVectorCloseTo(288, 272)`; `tester.takeException()` es `null`. Falla con el `main` actual (bienvenida visible, 45 elementos, cámara en `(0, 256)`).
- 6.4 (soporte, repositorio cableado) — sin hábito guardado, `await containerOf(tester).read(habitStoreProvider.notifier).create(name: 'Leer', purpose: '', reminder: ReminderTime(21, 0), plot: const Plot(12, 3))` + `pump()` termina sin lanzar y `HabitJsonCodec.decode((await SharedPreferences.getInstance()).getString('habit')!)` es un hábito con nombre `'Leer'` y `plot == Plot(12, 3)`. Falla con el `main` actual (`UnimplementedError`) y si `main` sobreescribe el repositorio con otro que no sea el de `SharedPreferences`.
- 8.3 — con `pumpMain(tester, {})`: se ve la bienvenida, hay 45 `DecorComponent`, la cámara está en `isVectorCloseTo(0, 256)`, `habitStoreProvider` es `null` y `tester.takeException()` es `null`. Guarda: falla si `main` inventa un hábito o rompe el arranque sin datos.
- Dispositivo — `ensureInitialized` y el arranque real con y sin hábito guardado se comprueban en T22 (pasos 1 y 6).
- Diseño (capas) — `main.dart` es el único archivo fuera de `lib/data/` que importa `shared_preferences` (búsqueda en `lib/`, sin test); `flutter analyze` sin issues y `flutter test` pasa completo, sin pedidos de red.

**Decision log:**

- 2026-12-09 — Con el `main` síncrono, `await app.main()` no compila (`void`), lo que daría un rojo de compilación y no el de comportamiento. Para ver el rojo real, el helper llamó temporalmente `await Future.sync(app.main)`: fallaron 8.1 / 8.2 (bienvenida visible) y 6.4 (`UnimplementedError: overridden in main`), y 8.3 pasó como guarda. Después se volvió a `await app.main()` junto con el `main` nuevo — **Justificación:** respetar el ciclo pedido (rojo de comportamiento) sin dejar un rodeo en el test final.
- 2026-12-09 — `isVectorCloseTo` se copió en `test/main_test.dart` — **Justificación:** igual que en T11 y T19, no hay archivo compartido.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/main_test.dart` (3 tests: un hábito guardado arranca limpio, centrado y sin tarjeta; lo creado queda escrito en `SharedPreferences`; sin nada guardado arranca como la primera vez). Suite: 317 tests; `flutter analyze` sin issues.
- **Notas:** búsqueda en `lib/`: solo `main.dart` y `lib/data/shared_prefs_habit_repository.dart` importan `shared_preferences`. `WidgetsFlutterBinding.ensureInitialized()` queda para T22 (pasos 1 y 6).

## T23 — `CityApp`: idioma español para Material (selector y hora en 24 h)

**Requisitos:** 4.4, 4.5
**Depende de:** T19 (el formulario, con su campo de hora de T14, aparece dentro de `CityApp` recién con `BottomPanel`)

**Descripción:**

En `pubspec.yaml`, sumar `flutter_localizations: {sdk: flutter}` en `dependencies` (y `flutter pub get`). Es compatible con lo que ya hay: el `flutter_localizations` de Flutter 3.50.2 pide `intl: ^0.20.3`, igual que el `pubspec.yaml`. En `lib/ui/city_app.dart`, el `MaterialApp` suma `locale: const Locale('es')`, `supportedLocales: const [Locale('es')]` y `localizationsDelegates: GlobalMaterialLocalizations.delegates` (import de `package:flutter_localizations/flutter_localizations.dart`), según design.md (CityApp: idioma). Con eso salen en español los textos del selector (4.5) y la hora del campo en 24 h `H:mm` aunque el dispositivo esté en 12 h (4.4): `material_es.arb` define `timeOfDayFormat: "H:mm"` y `alwaysUse24HourFormat` solo puede forzar 24 h. `HabitFormSheet` no cambia: ya formatea con `TimeOfDay.format(context)` (T14). (Nota: al ejecutarla no se sumó `flutter_localizations`; se usaron los delegados de `material_ui`, ver Decision log.) El idioma se configura **solo en `CityApp`**: `pumpForm` (T12) no cambia, así los textos esperados de T14 ("21:00", "07:30", formato de `DefaultMaterialLocalizations` en 24 h) siguen valiendo y sus tests no se tocan.

Tests en `test/ui/city_app_test.dart`, grupo nuevo `language`, recorriendo el formulario real: `pumpCityApp()` sin overrides (estos tests no guardan nada; el test de 1.1 de T19 recorre lo mismo sin overrides), `tapAt(Offset(129.6, 352))` + `pump`, tocar "Construir acá" + `pump`.

Solo `pump()` y `pump(Duration)`, nunca `pumpAndSettle` (igual que T19): el bucle de Flame programa un frame tras otro y `pumpAndSettle` no termina. Cada apertura o cierre del diálogo (tocar el campo de hora, "ACEPTAR" o "Cancelar") va seguido de `pump()` + `pump(const Duration(milliseconds: 500))`, que alcanza de sobra para la transición del diálogo; cambiar al modo de entrada (`Icons.keyboard_outlined`) y cada `enterText` van seguidos de `pump()`. Si hace falta más tiempo u otro `pump`, se anota en el Decision log.

Para abrir el selector, el campo de hora se busca con el texto que da `const TimeOfDay(hour: 21, minute: 0).format(tester.element(find.byType(HabitFormSheet)))`, no con un literal, se lleva a la vista con `tester.ensureVisible` + `pump` (como "Empezar obra" en T19) y se toca: antes de esta tarea (inglés y 12 h en el test) el campo muestra "9:00 PM" y después (español) "21:00", y el test de 4.5 tiene que llegar al selector en los dos casos para que su rojo sea el idioma y no un `Finder` vacío. Las expectativas de 4.4 sobre lo que muestra el campo sí son literales ("21:00", "7:30"): son justamente lo que se prueba.

En el test de 4.4, el dispositivo se pone en 12 h con `tester.platformDispatcher.alwaysUse24HourFormatTestValue = false` y `addTearDown(tester.platformDispatcher.clearAlwaysUse24HourFormatTestValue)`, antes de `pumpCityApp`. Para elegir 7:30 se usa la técnica de T14: tocar `find.byIcon(Icons.keyboard_outlined)`, `enterText` de `'7'` y `'30'` en los `TextField` descendientes de `TimePickerDialog` (`.at(0)` hora, `.at(1)` minuto) y confirmar tocando "ACEPTAR" (con los `pump` de arriba). En español el modo de entrada es de 24 h y no tiene selector AM/PM, así que `'7'` es 7:00 de la mañana.

Ciclo TDD, un solo paso: rojo real con el `CityApp` que deja T19 (sin `localizationsDelegates`, Material usa `DefaultMaterialLocalizations` en inglés de EE. UU.). Los dos tests de abajo se escriben juntos y fallan por la misma causa: el de 4.5 porque el selector muestra "Cancel", "OK" y "Select time"; el de 4.4 porque el campo muestra "9:00 PM" en vez de "21:00" (falla en la primera expectativa). Verde: la dependencia y las tres propiedades de `MaterialApp`. Sin pruebas de mutación (decisión del usuario, 2026-12-09).

Nota del planner (textos reales, verificados en `flutter_localizations/lib/src/l10n/material_es.arb` y `material/time_picker.dart` del SDK): `cancelButtonLabel` es "Cancelar", `okButtonLabel` es "ACEPTAR" (en mayúsculas en el propio `.arb`, y `TimePickerDialog` lo muestra tal cual) y `timePickerDialHelpText` es "Seleccionar hora" (en Material 3 se muestra tal cual). Son los mismos que nombra 4.5 como ejemplo.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.4 (al entrar) — con `alwaysUse24HourFormatTestValue = false`, al aparecer el formulario dentro de `CityApp` el campo de hora muestra exactamente "21:00" (`find.text('21:00')` encuentra uno) y no hay ningún texto con "PM" ni "AM" (`find.textContaining('PM')` y `find.textContaining('AM')` no encuentran nada). Falla con el `CityApp` de T19 (muestra "9:00 PM").
- 4.4 (hora elegida) — en el mismo test, elegir 7:30 en modo de entrada y confirmar con "ACEPTAR" cierra el diálogo y el campo muestra exactamente "7:30"; no hay "07:30", ni "21:00", ni textos con "AM" o "PM". Fija el formato español `H:mm` (sin cero adelante) contra el `HH:mm` de `DefaultMaterialLocalizations` y contra el formato de 12 h del dispositivo.
- 4.5 — con el `TimePickerDialog` abierto desde el campo de hora del formulario dentro de `CityApp`, hay exactamente un "Cancelar", un "ACEPTAR" y un "Seleccionar hora" descendientes de `TimePickerDialog`, y ningún "Cancel", "OK" ni "Select time". Falla con el `CityApp` de T19 (inglés por defecto).
- 4.5 (cerrar) — tocar "Cancelar" cierra el diálogo (`find.byType(TimePickerDialog)` no encuentra nada) y el formulario sigue visible ("Nuevo hábito"). Fija que el botón en español es el botón real del selector y no un texto suelto.
- Diseño (configuración) — `Localizations.localeOf(tester.element(find.byType(HabitFormSheet)))` es `const Locale('es')`. Falla si se agregan los delegados sin fijar `locale` y el dispositivo de test (inglés) gana.
- Diseño (solo en `CityApp`) — `pumpForm` de `test/ui/habit_form_sheet_test.dart` no cambia y los tests de T14 pasan sin tocarlos; `flutter_localizations` se importa solo en `lib/ui/city_app.dart` (búsqueda en `lib/`, sin test); `habit_form_sheet.dart` no cambia en esta tarea.
- Diseño (sin regresiones) — los tests previos de `city_app_test.dart` (incluidos los de T19) pasan sin cambios: ninguno espera textos de Material en inglés. `flutter analyze` sin issues y `flutter test` pasa completo.

**Decision log:**

- 2026-12-09 — Rojo real con el `CityApp` de T19: 4.5 encontró el `TimePickerDialog` pero no "Cancelar"; 4.4 no encontró "21:00" (el campo mostraba "9:00 PM").
- 2026-12-09 — **Desvío:** no se agregó `flutter_localizations` a `pubspec.yaml` ni se importa. Se usa `GlobalMaterialLocalizations.delegates` de `package:material_ui/material_ui.dart` — **Justificación:** la app usa `material_ui` (la biblioteca Material separada del SDK), que exporta su propio `GlobalMaterialLocalizations`. Importar también `flutter_localizations` da un error de compilación por nombre duplicado, y con sus delegados (probado con un prefijo de import, cambio descartado) los tests de 4.4 y 4.5 siguen en rojo: localizan `package:flutter/material`, no los widgets de `material_ui`, y el selector sigue en inglés. `material_ui` ya depende de `flutter_localizations` por dentro. El criterio "`flutter_localizations` se importa solo en `city_app.dart`" queda sin objeto: ningún archivo de `lib/` lo importa.
- 2026-12-09 — `addTearDown` usa `clearAlwaysUse24HourTestValue` — **Justificación:** es el nombre real del método en `TestPlatformDispatcher` de este SDK; el `clearAlwaysUse24HourFormatTestValue` de la descripción no existe.
- 2026-12-09 — Los `pump()` y `pump(500 ms)` de la descripción alcanzaron; no hizo falta más tiempo.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/city_app_test.dart`, grupo `language` (2 tests: el selector en español con "Cancelar", "ACEPTAR" y "Seleccionar hora", locale `es` y "Cancelar" cierra el diálogo; con el dispositivo en 12 h el campo muestra "21:00" y, después de elegir 7:30, "7:30"). Suite: 319 tests; `flutter analyze` sin issues.
- **Notas:** `pumpForm` y `habit_form_sheet.dart` no cambiaron; los tests de T14 siguen igual. Sin dependencias nuevas.

## T21 — Estilo: velo detrás del formulario

**Requisitos:** 1.1 (estilo)
**Depende de:** T18 (`BottomPanel`), T19 (guarda de 1.1 "toques fuera del formulario", que esta tarea no puede romper). A0 y A2 resueltos (ver "Pendientes para el estilo del formulario" en el Resumen).

**Descripción:**

design.md, Pantallas, elemento 1 (velo oscuro sobre el mapa). Color: `color.bg.backdrop` = `Color(0x80181A1C)` (A2: el alfa del 50 % ya va en el color). Lo pinta `BottomPanel` solo cuando muestra el formulario (propuesta del planner; design.md no dice quién lo pinta): con `ConfirmedPlot` y sin hábito devuelve un `SizedBox.expand` con un `Stack` de dos capas, `Positioned.fill(IgnorePointer(child: ColoredBox(...)))` debajo y el formulario abajo (`Align(alignment: Alignment.bottomCenter)`) encima. `SizedBox.expand` funciona dentro del `Align` de `CityApp` porque `Align` da restricciones flojas hasta el tamaño del `Stack`. Con `NoPlot`, `ChoosingPlot` o con hábito, `BottomPanel` devuelve lo mismo que antes (sin velo).

**Comportamiento de toque:** ni requirements.md ni design.md piden que el velo bloquee el mapa o cierre el formulario, y T19 fija que con el formulario abierto arrastrar fuera de él mueve la cámara. Por eso el velo solo pinta y no absorbe toques. Si el DS o el usuario deciden otra cosa, es un cambio de spec (requirements.md, design.md y la guarda de T19), no de esta tarea.

Token que agrega (A0: sin renombrar ni borrar los existentes): `AppColors.bgBackdrop` (`0x80181A1C`), con su test de valor en `app_theme_test.dart` (mismo patrón que los colores existentes).

Ciclo TDD, un paso: rojo, con el formulario visible no hay ningún `ColoredBox` con el color del velo (y `bgBackdrop` no existe: no compila). Verde: el token y las dos capas.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 (velo) — en `test/ui/bottom_panel_test.dart`, grupo `style`, con `pumpPanel` (T18), sin hábito y después de `confirm()` + `pump`: hay un `ColoredBox` con color `AppColors.bgBackdrop`, su `tester.getRect` ocupa toda la pantalla de prueba (`Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio`), es descendiente de un `IgnorePointer` con `ignoring: true`, y el `HabitFormSheet` está por encima en el árbol de pintado (después en el `Stack`) con su borde inferior en el borde inferior de la pantalla. Con `NoPlot`, con `ChoosingPlot` y con hábito inicial no hay `ColoredBox` con ese color. Falla con el `BottomPanel` de T18.
- 1.1 (toques) — la guarda de T19 (`tester.dragFrom(const Offset(200, 250), ...)` con el formulario abierto mueve la cámara y la selección sigue `ConfirmedPlot`) pasa sin cambios. Falla si el velo absorbe gestos.
- Tokens — `app_theme_test.dart` fija `AppColors.bgBackdrop == Color(0x80181A1C)`. Los tokens existentes y sus tests no cambian.
- Diseño (sin regresiones) — `bottom_panel.dart` no tiene colores ni opacidades literales; los tests de T18 y T19 pasan sin cambios; `flutter analyze` sin issues y `flutter test` pasa completo.

**Decision log:**

- 2026-12-09 — Rojo real: con el `BottomPanel` de T18 no había ningún `ColoredBox` con `AppColors.bgBackdrop` (el token se agregó antes para que el rojo fuera de comportamiento y no de compilación). Los casos sin formulario y con hábito pasaron desde el principio, como guardas.
- 2026-12-09 — El `Material` transparente se queda alrededor del `HabitFormSheet`, dentro del `Align` de la capa superior — **Justificación:** sigue pintando nada y sin absorber toques; los tests de T18 pasan sin cambios.
- 2026-12-09 — Sin constante de opacidad: el alfa del 50 % va en `bgBackdrop` (A2) — **Justificación:** decisión del usuario.
- 2026-12-09 — El orden de pintado se prueba con el índice de la capa del `Stack` que contiene cada widget — **Justificación:** en un `Stack`, el hijo posterior se pinta encima.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/bottom_panel_test.dart`, grupo `style` (3 tests: velo en toda la pantalla, dentro de `IgnorePointer` y debajo del formulario pegado abajo; sin velo sin formulario; sin velo con hábito) y `app_theme_test.dart` (`bgBackdrop`). La guarda de arrastre de T19 pasa sin cambios. Suite: 323 tests; `flutter analyze` sin issues.
- **Notas:** ninguna.

## T24 — Estilo: `Drawer` del formulario y título

**Requisitos:** 1.1 (estilo)
**Depende de:** T12 (`HabitFormSheet`), T18 (`Material` transparente en `BottomPanel`), T19 (posición del formulario en la guarda de 5.3). A0, A1, A6 y A7 resueltos.

**Descripción:**

design.md, Pantallas, elementos 2–4, con el `Drawer` del DS (`context/design-system.md`, Formulario de hábito): fondo `color.surface.overlay` (`#FFF8EE`), borde `border-width.1` en `color.border.subtle` (`#FFF1DD`), `radius.24` en las esquinas superiores, `shadow.xl` (`0 20px 24px -4px rgba(24,26,28,0.12)`, `0 8px 8px -4px rgba(24,26,28,0.04)`: dos `BoxShadow`), padding `spacing.12` arriba y `spacing.24` a los lados y abajo (el de abajo se suma al alto del teclado de T15), separación `spacing.16` entre los bloques del `Drawer`, grab handle de 40×4 en `color.border.strong` (`#B5AA9C`), totalmente redondeado, centrado arriba (A6), y el título "Nuevo hábito" con `AppTextStyles.drawerTitle` (20/28/700, A1) en `color.text.default` (`#1A1511`).

La sombra de dos capas no se puede expresar con la elevación de `Material`, así que la decoración es un `DecoratedBox` (`BoxDecoration` con color, borde, radio y `boxShadow`). El `Material(type: MaterialType.transparency)` de `BottomPanel` (T18) se queda donde está; si el ejecutor lo mueve adentro del sheet, lo anota en el Decision log y los tests de T18 siguen pasando.

Tokens que agrega (A0): `AppColors.surfaceOverlay` (`0xFFFFF8EE`), `AppColors.borderSubtle` (`0xFFFFF1DD`), `AppColors.borderStrong` (`0xFFB5AA9C`), `AppColors.textDefault` (`0xFF1A1511`), `AppShapes.radius24` (24), `AppShapes.radiusFull` (9999), `AppShapes.borderWidth1` (1), `AppShapes.spacing12`, `spacing16`, `spacing24`, `AppShapes.size4` y `size40` (handle), `AppShapes.shadowXl` (lista de las dos `BoxShadow`: `Color(0x1F181A1C)`, offset (0, 20), blur 24, spread −4; `Color(0x0A181A1C)`, offset (0, 8), blur 8, spread −4) y `AppTextStyles` (A1) en `buildAppTheme`, con los seis estilos de A1. Cada uno con su test de valor en `app_theme_test.dart`.

Ciclo TDD, un paso: rojo, el formulario de T12 no tiene decoración, ni handle, y el título no tiene el estilo ni el color del DS. Verde: la decoración, el handle, el padding y el estilo del título.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 (sheet) — en `test/ui/habit_form_sheet_test.dart`, grupo `style` (con `pumpForm`): el `DecoratedBox` más externo de `HabitFormSheet` tiene `BoxDecoration` con `color == AppColors.surfaceOverlay`, `borderRadius == BorderRadius.vertical(top: Radius.circular(24))`, borde de 1 en `AppColors.borderSubtle` y `boxShadow` igual a `AppShapes.shadowXl`. Falla con el formulario de T12.
- 1.1 (handle) — hay un handle de `Size(40, 4)` (`tester.getSize`) con color `AppColors.borderStrong` y radio `radiusFull`, centrado en x respecto del sheet, a 12 del borde superior del sheet y 16 por encima del título.
- 1.1 (título) — el `TextStyle` efectivo de "Nuevo hábito" tiene el tamaño, alto de línea y peso de `drawerTitle` (20, 28/20, 700) y color `AppColors.textDefault`; el tamaño y el peso salen de `AppTextStyles`, no de `copyWith` (decisión del 2026-12-08). Su borde izquierdo está a 24 del borde izquierdo del sheet.
- Tokens — `app_theme_test.dart` fija cada valor nuevo contra el literal del DS de arriba; con `buildAppTheme()` (Nunito) cada estilo de `AppTextStyles` sale del archivo de su peso (`Nunito_700`, `Nunito_regular`); con un `textTheme` dado, usa su familia. Los tokens existentes, `PlotCard` y sus tests no cambian.
- Diseño (sin regresiones) — sin colores, radios ni sombras literales en `habit_form_sheet.dart`; los tests de T12–T19 y T23 pasan sin cambios (incluida la precondición de T19 `getRect(HabitFormSheet).top > 250`; si el sheet más alto la rompe, se elige otro punto del mapa como dice T19 y se anota); `flutter analyze` sin issues y `flutter test` pasa completo.

**Decision log:**

- 2026-12-09 — Rojo real después de agregar los tokens y `AppTextStyles` (cuyos tests fallaban por compilación): el sheet no tenía `DecoratedBox`, no había handle y el título medía 17 (rol `titleMedium`) en vez de 20.
- 2026-12-09 — `AppTextStyles` es una `ThemeExtension` en `lib/ui/app_text_styles.dart` que `buildAppTheme` agrega siempre: sin `textTheme` usa `GoogleFonts.nunito(fontWeight: …)` por peso; con un `textTheme` dado (tests y `CityApp` de los tests) usa la familia de su `bodyMedium`, sin GoogleFonts — **Justificación:** A1 (estilos propios del formulario sin tocar los roles de `PlotCard`) y ningún test tuvo que cambiar sus helpers de montaje (`pumpForm`, `pumpPanel`, `pumpCityApp`).
- 2026-12-09 — Las etiquetas, la franja y el mensaje de error siguen con `bodyMedium` y los botones sin estilo hasta T25–T28; el `Column` del `Drawer` ya separa todos sus hijos con `spacing16` — **Justificación:** cada tarea de estilo tiene su propio rojo; T25 agrupa etiqueta y campo con 6 entre ellos.
- 2026-12-09 — El `Material` transparente sigue en `BottomPanel`; el padding inferior del `Drawer` (24) se suma al alto del teclado en el mismo `padding` del `SingleChildScrollView` — **Justificación:** los tests de T15 y T18 pasan sin cambios.
- 2026-12-09 — La precondición de T19 `getRect(HabitFormSheet).top > 250` sigue cumpliéndose; no hizo falta mover el punto del mapa.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/habit_form_sheet_test.dart`, grupo `style` (3 tests: decoración del `Drawer`, handle de 40×4 centrado a 12 del borde y 16 sobre el título, estilo y posición del título); `app_theme_test.dart` (4 colores, medidas y `shadowXl` de `AppShapes`, estilos de `AppTextStyles` con Nunito por peso y con la familia del `textTheme` dado). Suite: 333 tests; `flutter analyze` sin issues.
- **Notas:** ninguna.

## T25 — Estilo: etiquetas, campos de texto y campo de hora (`Field` e `Input` del DS)

**Requisitos:** 2.1, 3.1, 4.1 (estilo)
**Depende de:** T13 (`maxLength` y contador oculto), T14 (campo de hora con selector), T24 (`textDefault`, `borderWidth1`, `AppTextStyles`). A0, A1, A3, A4 y A7 resueltos.

**Descripción:**

design.md, Pantallas, elementos 5–10, con `Field` e `Input` del DS (`context/design-system.md`, Formulario de hábito):

- Etiquetas "¿Qué hábito querés construir?", "¿Para qué?" y "Recordatorio": `AppTextStyles.fieldLabel` (14/20/700), color `color.text.default`, a `spacing.6` de su campo; `spacing.16` entre un campo y la etiqueta siguiente. "¿Para qué?" sin "(opcional)" (ya lo deja así T12).
- Los dos `TextField`: `InputDecoration` con `filled: true`, `fillColor` `color.bg.default` (`#FFFFFF`), `OutlineInputBorder` de `radius.12` con borde `border-width.1` en `color.border.default` (`#EADFCB`) en `enabledBorder`, y `border-width.2` en `color.border.focus` (`#D67016`) en `focusedBorder`, sin mover el contenido; ejemplo (`hintStyle`) con el estilo de cuerpo en `color.text.subtle` (`#7A6F63`); texto escrito con `AppTextStyles.body` (14/20/400) en `color.text.default`. El de una línea mide 44 de alto (A3), con padding horizontal `spacing.12`. El de varias líneas sigue con `minLines: 3`, padding `spacing.8` vertical y `spacing.12` horizontal, y alto mínimo `size.80`.
- Campo de hora: mismo marco que el `Input` (fondo, borde y radio; 44 de alto, padding horizontal `spacing.12`), con campana (`LucideIcons.bell`) antes de la hora y reloj (`LucideIcons.clock`) al final, los dos de `size.16` en `color.text.subtle`, a `spacing.8` del texto. La hora con el estilo de cuerpo en `text.default`. Sigue sin ser `TextField`; tocarlo sigue abriendo el selector (T14) y toda el área de 44 responde al toque.

Dependencia nueva: `lucide_icons_flutter` (`flutter pub add lucide_icons_flutter`; decisión del 2026-12-09).

Tokens que agrega (A0): `AppColors.bgDefault` (`0xFFFFFFFF`), `AppColors.borderDefault` (`0xFFEADFCB`), `AppColors.borderFocus` (`0xFFD67016`), `AppColors.textSubtle` (`0xFF7A6F63`), `AppShapes.radius12` (12), `AppShapes.borderWidth2` (2), `AppShapes.spacing6` y `spacing8`, `AppShapes.size16`, `size44` y `size80`. Cada uno con su test de valor.

Ciclo TDD, un paso: rojo, el `TextField` por defecto no mide 44, no tiene relleno ni los bordes del DS, las etiquetas no tienen el estilo de `Field.Label` y el campo de hora no tiene marco ni íconos. Verde: decoración compartida (un único `InputDecoration` base y un marco del mismo token para el campo de hora).

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 / 3.1 / 4.1 (etiquetas) — las tres etiquetas tienen el mismo `TextStyle` efectivo: tamaño 14, alto de línea 20/14, peso 700 (de `fieldLabel`, sin `copyWith` de peso o tamaño) y color `AppColors.textDefault`; cada una está a 6 por encima de su campo; ningún texto contiene "opcional". Falla con el formulario de T12.
- 2.1 (campo de una línea) — el primer `TextField` mide 44 de alto (`tester.getSize`); su `InputDecoration` tiene `filled`, `fillColor == AppColors.bgDefault`, `enabledBorder` `OutlineInputBorder` con radio 12, grosor 1 y color `AppColors.borderDefault`, `focusedBorder` con radio 12, grosor 2 y color `AppColors.borderFocus`, y `hintStyle` en `AppColors.textSubtle`; el texto escrito tiene el estilo de cuerpo en `AppColors.textDefault`. Con foco, el campo sigue midiendo 44 y el `EditableText` no se mueve. Falla con el `TextField` por defecto.
- 3.1 (campo de varias líneas) — el segundo `TextField` sigue con `minLines == 3`, tiene los mismos `fillColor`, `enabledBorder` y `focusedBorder` que el primero, padding de 8 vertical y 12 horizontal, y mide al menos 80 de alto.
- 4.1 (campo de hora) — el `Material` que pinta el marco del campo de hora tiene color `AppColors.bgDefault` y forma `RoundedRectangleBorder` de radio 12 con borde de 1 en `AppColors.borderDefault`, y mide 44 de alto; la campana está a la izquierda de "21:00" y el reloj a la derecha (comparación de `getCenter().dx`), los dos de tamaño 16 y color `AppColors.textSubtle`; sigue habiendo exactamente dos `TextField` y los tests de T14 pasan sin cambios.
- Zona táctil (A3) — el área que responde al toque del campo de hora (`InkWell`) mide 44 de alto.
- Tokens y diseño — `app_theme_test.dart` fija cada valor nuevo contra su literal; sin colores, radios ni medidas literales en `habit_form_sheet.dart`; los tests de T12–T19 y T23 pasan sin cambios; `flutter analyze` sin issues y `flutter test` pasa completo.

**Decision log:**

- 2026-12-10 — Rojo real después de agregar los tokens (sus tests fallaban por compilación): las etiquetas tenían el `bodyMedium` del tema (alto de línea 1,43 en vez de 20/14), el nombre medía 48 en vez de 44, el para qué no tenía padding propio y el campo de hora no tenía marco ni íconos.
- 2026-12-10 — Dependencia `lucide_icons_flutter: ^4.0.5` agregada con `flutter pub add`; se importa `package:lucide_icons_flutter/lucide_icons.dart` (`LucideIcons.bell`, `LucideIcons.clock`).
- 2026-12-10 — Una función `_inputDecoration` compartida (`isDense` con padding 12/12 da 44 exactos en el nombre; el para qué usa 8/12 y `constraints` con `minHeight` 80) y dos widgets privados: `_Field` (etiqueta a 6 del campo) y `_TimeField` (`Material` con la forma del `Input` y un `InkWell` de 44 adentro, así el efecto del toque se ve sobre el fondo blanco) — **Justificación:** un solo lugar para el aspecto del `Input`, como pide la tarea.
- 2026-12-10 — El borde de foco de 2 no mueve el contenido: el test compara el rectángulo del `EditableText` antes y después del foco y pasó con la primera implementación.
- 2026-12-10 — La franja de duración sigue con el `bodyMedium` del tema hasta T26.
- 2026-12-10 — La primera corrida de la suite completa se cortó con "Connection closed before test suite loaded" en `plot_placement_test.dart` y quedó colgada; se repitió y pasó completa. Es un fallo del ejecutor de tests en Windows, no del código.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/habit_form_sheet_test.dart`, grupo `style` → `fields` (4 tests: estilo y separaciones de las etiquetas, nombre de 44 con bordes, relleno, ejemplo y foco sin mover el contenido, para qué con la misma decoración y al menos 80, campo de hora con marco, íconos y área táctil de 44); `app_theme_test.dart` (4 colores y 7 medidas nuevas). Suite: 342 tests; `flutter analyze` sin issues.
- **Notas:** ninguna.

## T26 — Estilo: franja de duración

**Requisitos:** 5.1 (estilo)
**Depende de:** T12 (franja sin interacción), T24 (`textDefault`, `AppTextStyles`). A0, A1 y A7 resueltos.

**Descripción:**

design.md, Pantallas, elemento 11, con las métricas del `Toast` del DS (A7, "Fuera del DS"): fondo `color.brand.subtle` (`#FFE8DA`), sin borde ni sombra, `radius.8`, padding `spacing.16`; ícono de calendario (`LucideIcons.calendar`) de `size.20` en `color.brand.default` (`#FF8A2B`) a la izquierda, a `spacing.12` del texto; "Duración: **7 días**" en `color.text.default`, "Duración: " con `AppTextStyles.body` y "7 días" con `AppTextStyles.bodyStrong` (14/20/700, A1: la negrita no sale de `copyWith`, decisión del 2026-12-08). Sigue sin elementos que respondan a toques (criterio de T12).

Nota de contraste: `brand.default` sobre `brand.subtle` da cerca de 2:1; vale para un ícono decorativo junto a texto que dice lo mismo, no para información que dependa solo del ícono.

Tokens que agrega (A0): `AppColors.brandSubtle` (`0xFFFFE8DA`), `AppColors.brandDefault` (`0xFFFF8A2B`), `AppShapes.radius8` (8) y `AppShapes.size20` (20). Cada uno con su test de valor.

Ciclo TDD, un paso: rojo, la franja de T12 no tiene fondo ni ícono. Verde: la franja.

**Criterios de aceptación (trazados desde requirements.md):**

- 5.1 (franja) — el contenedor de la franja tiene `BoxDecoration` con `color == AppColors.brandSubtle`, radio 8, sin borde ni `boxShadow`, y padding 16 (el ícono está a 16 del borde izquierdo y superior de la franja); hay un ícono `LucideIcons.calendar` de tamaño 20 con `color == AppColors.brandDefault` a la izquierda del texto, a 12; "Duración: " y "7 días" están en `AppColors.textDefault`, "7 días" con peso 700 de `bodyStrong` y "Duración: " con peso 400 de `body`. Sigue sin `InkWell`, `GestureDetector` ni botones dentro de la franja. Falla con la franja de T12.
- Tokens y diseño — `app_theme_test.dart` fija los valores nuevos; sin literales en `habit_form_sheet.dart`; los tests de T12–T19 y T23 pasan sin cambios; `flutter analyze` sin issues y `flutter test` pasa completo.

**Decision log:**

- 2026-12-10 — Rojo real después de agregar los tokens: la franja era un `Text` suelto con el `bodyMedium` del tema, sin `DecoratedBox` con `brandSubtle` ni ícono.
- 2026-12-10 — Widget privado `_DurationStrip` (`DecoratedBox` + `Padding` 16 + `Row` con `spacing` 12) que recibe los dos estilos ya con `textDefault`; el texto es un `Text.rich` con dos `TextSpan` (`body` y `bodyStrong`, sin `copyWith` de peso, A1). Se quitó la variable `strip` del `build`.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/habit_form_sheet_test.dart`, grupo `style` (1 test: fondo, radio, sin borde ni sombra, ícono de calendario 20 en `brandDefault` a 16 del borde y a 12 del texto, pesos y color de los dos tramos del texto); `app_theme_test.dart` (2 colores y 2 medidas nuevas). Suite: 346 tests; `flutter analyze` sin issues.
- **Notas:** ninguna.

## T27 — Estilo: mensaje de error al guardar

**Requisitos:** 7.1 (estilo)
**Depende de:** T17 (mensaje y `fake.failNext`), T24 (`AppTextStyles`), T25 (`size16`, `spacing6`). A0, A1 y A7 resueltos.

**Descripción:**

Estilo `Field.Error` del DS (decisión del usuario, 2026-12-09; reemplaza el `text.default` + ícono `danger.default` que decía design.md, Interfaz, estado Error, ya actualizado): fila con separación `spacing.6`, ícono `LucideIcons.circleX` de `size.16` y el texto "No se pudo guardar. Probá de nuevo." con `AppTextStyles.error` (12/16/400), los dos en `color.danger.text` (`#A42E1C`, 6,67:1 sobre `surface.overlay`). El mensaje sigue arriba de los botones (T17).

Tokens que agrega (A0): `AppColors.dangerText` (`0xFFA42E1C`), con su test de valor.

Ciclo TDD, un paso: rojo, el mensaje de T17 no tiene ícono ni el estilo de error. Verde: `Row` con ícono y texto.

**Criterios de aceptación (trazados desde requirements.md):**

- 7.1 (estilo del mensaje) — con `fake.failNext = true` y "Empezar obra" tocado (como en T17): el texto tiene color `AppColors.dangerText` y el tamaño, alto de línea y peso de `AppTextStyles.error` (12, 16/12, 400); en la misma `Row`, a su izquierda y a 6, hay un ícono `LucideIcons.circleX` de tamaño 16 con `color == AppColors.dangerText`. Falla con el mensaje de T17 (sin ícono, con el estilo de cuerpo del tema).
- Tokens y diseño — `app_theme_test.dart` fija el valor nuevo; los tests de T17 pasan sin cambios (el texto sigue siendo el mismo y sigue arriba de los botones); `flutter analyze` sin issues y `flutter test` pasa completo.

**Decision log:**

- 2026-12-10 — Rojo real: con el widget de T17 (un `Text` suelto con `bodyMedium`), el test "the error has the DS field error look" falla; con la `Row` pasa.
- 2026-12-10 — El texto va dentro de un `Expanded` para que un mensaje largo haga salto de línea en vez de desbordar la fila. Se quitó la variable `textTheme` del `build`, que ya no usaba nadie.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/habit_form_sheet_test.dart`, grupo `save error` (1 test: color `dangerText`, 12/16/400 de `AppTextStyles.error`, ícono `circleX` de 16 en `dangerText` a 6 a la izquierda del texto); `app_theme_test.dart` (1 color nuevo). Los tests de T17 pasan sin cambios. Suite: 348 tests; `flutter analyze` sin issues.
- **Notas:** ninguna.

## T28 — Estilo: botones "Volver" y "Empezar obra" (`Button` `lg` del DS)

**Requisitos:** 1.1 (estilo)
**Depende de:** T16 (acciones de los botones), T17 (rehabilitado tras error), T24 (`textDefault`, `spacing12`), T25 (`bgDefault`, `borderDefault`, `size44`). A0, A1, A4 y A5 resueltos.

**Descripción:**

design.md, Pantallas, elementos 12–13, y "Botones de parcela" de `context/design-system.md` (patrón de dos botones del mismo ancho separados `spacing.12`). Los dos son `Button` `lg` del DS: alto `size.44`, padding horizontal `spacing.20`, píldora (`radius.full`, `StadiumBorder`), sin sombra (elevación 0 y sin `BoxShadow`), texto con `AppTextStyles.button` (16/24/700). La zona táctil es el propio botón de 44 (`MaterialTapTargetSize.shrinkWrap`, sin el relleno a 48 de Material).

- "Volver" (izquierda), variante Outline: fondo `color.bg.default`, borde `border-width.1` en `color.border.default`, texto `color.text.default`.
- "Empezar obra" (derecha), variante Primary: fondo `color.brand.default`, texto `color.brand.on` (`#2B2520`; nunca blanco). Deshabilitado (nombre vacío o guardando): todo el botón con `opacity.40` y los mismos colores (A5).

No se copia el estilo de "Construir acá" de `plot_card.dart` (radio 14, alto 48 y sombra cálida): es del estilo anterior y su migración es aparte (A0).

Tokens que agrega (A0): `AppColors.brandOn` (`0xFF2B2520`), `AppShapes.spacing20` (20) y `AppShapes.opacity40` (0,4). Cada uno con su test de valor.

Ciclo TDD, un paso: rojo, los botones de T12 tienen la altura por defecto de Material 3 (40) y "Volver" no tiene el fondo ni el borde del DS. Verde: `ButtonStyle` de los dos y la opacidad del deshabilitado. Si algún caso ya pasa con el código previo (por ejemplo, la forma por defecto de Material 3 ya es píldora), es guarda y se anota en el Decision log.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 ("Volver") — el `Material` que pinta su `ButtonStyleButton` (técnica de `plot_card_test.dart`) tiene `color == AppColors.bgDefault`, forma `StadiumBorder` con lado `AppColors.borderDefault` de grosor 1, elevación 0, y `textStyle` con color `AppColors.textDefault` y el tamaño, alto de línea y peso de `AppTextStyles.button`; `tester.getSize` del botón da alto 44. Falla con el botón de T12.
- 1.1 ("Empezar obra", habilitado con nombre `'Leer'`) — `color == AppColors.brandDefault`, `textStyle.color == AppColors.brandOn`, `StadiumBorder`, elevación 0, alto 44, sin `Opacity` menor que 1 encima, y ningún `DecoratedBox` ancestro del botón dentro del formulario tiene `boxShadow` salvo el del propio `Drawer`. Deshabilitado (nombre vacío): el mismo `color` y `textStyle.color`, y un `Opacity` ancestro con `opacity == AppShapes.opacity40`. Falla con el botón de T12 o si se copia la sombra de "Construir acá".
- 1.1 (disposición) — los dos botones miden lo mismo de ancho, el espacio entre ellos es 12 (`getRect`) y el texto de cada uno tiene 20 de padding horizontal mínimo (`ButtonStyle.padding`).
- Tokens y diseño — `app_theme_test.dart` fija los valores nuevos; sin colores, radios ni medidas literales en `habit_form_sheet.dart`; los tests de T12–T19 y T23 (incluidos habilitado/deshabilitado de T13, T16 y T17) pasan sin cambios; `flutter analyze` sin issues y `flutter test` pasa completo.

**Decision log:**

- 2026-12-10 — Rojo real después de agregar los tokens (sus tests fallaban por compilación): "Volver" pintaba un `Material` transparente, sin `bgDefault` ni borde; el texto de "Empezar obra" medía 15 en vez de 16; deshabilitado, Material lo pintaba gris (`#2B2520` al 12 %) en vez de `brandDefault`; y no había separación entre los botones (0 en vez de 12).
- 2026-12-10 — Guardas que ya pasaban con el código de T12: el fondo y el color del texto de "Empezar obra" habilitado (el `primary` del tema ya es `#FF8A2B` y su texto sale en `#2B2520`), la forma de píldora y la elevación 0 de Material 3, los anchos iguales (los dos `Expanded`) y la ausencia de sombras propias.
- 2026-12-10 — Una función `_buttonStyle` compartida (`ButtonStyle` con `WidgetStatePropertyAll` para fondo, texto, forma `StadiumBorder`, elevación 0, padding horizontal `spacing20`, `minimumSize` `Size.square(size44)` y `MaterialTapTargetSize.shrinkWrap`); el texto es `AppTextStyles.button` con solo el color cambiado. Los colores fijos en todos los estados evitan el gris de Material en el deshabilitado — **Justificación:** A5 (opacidad sin colores propios) y un solo lugar para el `Button` `lg`.
- 2026-12-10 — El `minimumSize` es 44×44 (zona táctil mínima de DR5 en los dos ejes) y no un alto fijo, para que un texto agrandado por accesibilidad no se recorte.
- 2026-12-10 — El `Opacity` de "Empezar obra" queda siempre en el árbol (1 o `opacity40`), así el botón no se vuelve a crear al habilitarse o deshabilitarse.
- 2026-12-10 — Mutación: sin el `Opacity` (opacidad fija en 1) y sin el borde de "Volver", fallaron los tests del deshabilitado ("keeps its colors at 40 %") y de "Volver" ("is a DS outline button"); se restauró el código.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/habit_form_sheet_test.dart`, grupo `style` → `buttons` (4 tests: "Volver" Outline con fondo, borde, elevación, estilo de texto y alto 44; "Empezar obra" habilitado Primary con alto 44, sin opacidad ni sombra propia; deshabilitado con los mismos colores y `opacity40`; anchos iguales, separación 12 y padding horizontal 20); `app_theme_test.dart` (1 color y 2 medidas nuevas). Los tests de T12–T19 y T23 pasan sin cambios. Suite: 354 tests; `flutter analyze` sin issues.
- **Notas:** ninguna.

## T22 — Verificación manual en el A55

**Requisitos:** 1.5, 4.2, 4.3, 4.4, 4.5, 6.6, 8.1
**Depende de:** T1–T21, T23–T28

**Descripción:**

Tarea sin test automático (design.md, Estrategia de testing, Manual en el A55). Cubre lo que los tests no pueden medir en el dispositivo real: teclado, selector de hora nativo, persistencia entre aperturas reales y ausencia de parpadeo. Los pasos los hace el usuario; quien ejecuta la tarea los guía de a uno y anota la respuesta.

1. **Arranque limpio (`flutter run` en el Samsung A55).** Si ya hay un hábito guardado de pruebas anteriores, borrar los datos de la app (Ajustes → Aplicaciones → Ciudad de Hábitos → Almacenamiento → Borrar datos). Ver la bienvenida y los árboles completos.
2. **Formulario.** Tocar una parcela válida → "Construir acá" → ver el formulario y compararlo con `screens/habit-form.png`. Tocar "Volver" y comprobar que vuelve "Parcela lista" con la misma parcela; volver a "Construir acá".
3. **Teclado.** Tocar el nombre y después el para qué: con el teclado abierto, los campos y "Empezar obra" se pueden alcanzar desplazando, nada queda tapado sin remedio.
4. **Hora (con el A55 en 12 h).** Antes de este paso, poner el teléfono en formato de 12 horas (Ajustes → Administración general → Fecha y hora → desactivar "Usar formato de 24 horas") y anotar cómo estaba para dejarlo igual al final. Con el formulario abierto, el campo de hora muestra "21:00", no "9:00 PM". Tocar el campo: se abre el selector nativo en 21:00, con sus textos en español ("Seleccionar hora", "Cancelar", "ACEPTAR"), aunque el teléfono esté en otro idioma. Tocar "Cancelar": el campo sigue en "21:00". Volver a abrir, elegir 7:30 y tocar "ACEPTAR": el campo muestra "7:30" (no "07:30", ni "AM"/"PM"). Al terminar, devolver el ajuste de 12/24 h a como estaba.
5. **Crear.** Escribir un nombre con un emoji, tocar "Empezar obra": el formulario desaparece, los árboles de la parcela ya no están, la cámara queda centrada en la parcela con el mismo zoom y tocar el terreno no hace nada.
6. **Reabrir.** Cerrar la app del todo (quitarla de recientes) y abrirla desde el ícono: la escena arranca sin árboles en la parcela y centrada en ella, sin que se vean árboles que después desaparecen ni un salto de cámara; sin bienvenida ni formulario.
7. **Cierre.** `flutter analyze && flutter test`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.5 — en el paso 3, el usuario confirma que el formulario sube sobre el teclado y que todo se puede alcanzar desplazando.
- 4.2 — en el paso 4, tocar el campo abre el selector nativo con la hora elegida (21:00).
- 4.3 — en el paso 4, "Cancelar" deja "21:00" y elegir 7:30 con "ACEPTAR" deja "7:30" en el campo.
- 4.4 — en el paso 4, con el A55 en 12 h, el campo muestra "21:00" y después "7:30" (24 h `H:mm`, sin cero adelante ni "AM"/"PM").
- 4.5 — en el paso 4, el usuario confirma que el selector muestra "Seleccionar hora", "Cancelar" y "ACEPTAR", y ningún texto en inglés ("Cancel", "OK", "Select time").
- Arranque (de T20) — los pasos 1 y 6 cubren `WidgetsFlutterBinding.ensureInitialized()`: la app arranca en el A55 sin hábito guardado y con hábito guardado, sin errores de `SharedPreferences` antes de `runApp`.
- 6.6 — en el paso 5, la parcela queda en el centro de la pantalla y el zoom no cambia.
- 8.1 — en el paso 6, la parcela arranca limpia y centrada, sin parpadeo de árboles ni salto de cámara al abrir, y sin bienvenida ni formulario (el hábito sobrevivió al cierre real).
- Fidelidad — el usuario confirma que el formulario se corresponde con `screens/habit-form.png` (después de T21 y T24–T28).
- Cierre — `flutter analyze && flutter test` pasa, y T22 no deja cambios en `lib/`, `test/` ni `android/`.

**Decision log:**

- 2026-12-10: app data was cleared with `adb shell pm clear` instead of the Settings path in step 1; same effect.
- 2026-12-10: tapping the terrain after reopening does not show a plot. This is expected (6.8, 8.2), not a failure.

**Outcome:**

- 2026-12-10: the user ran all steps on the Samsung A55 (debug) and every one passed.
  - Step 1: clean start with full trees and the welcome card, and no `SharedPreferences` errors.
  - Step 2: the form matches `screens/habit-form.png`, and "Volver" keeps the plot.
  - Step 3 (1.5): with the keyboard open, both fields and "Empezar obra" can be reached by scrolling.
  - Step 4 (4.2–4.5): with the phone in 12 h, the field shows "21:00", the native picker is in Spanish, "Cancelar" keeps "21:00", and 7:30 + "ACEPTAR" shows "7:30".
  - Step 5 (6.5, 6.6, 6.8): trees removed, camera centered with the same zoom, and the terrain ignores taps.
  - Step 6 (8.1, 8.2): reopening from the icon starts clean and centered, with no tree flicker or camera jump, and no welcome card or form.
- Step 7: `flutter analyze` reports no issues and all 354 tests pass. No changes in `lib/`, `test/` or `android/`.
