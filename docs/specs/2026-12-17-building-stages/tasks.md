# Tareas — Estados 1 a 7 del edificio y animación de avance

**Estado:** Borrador
**Fecha:** 2026-12-17
**Requisitos:** ./requirements.md
**Diseño:** ./design.md

## Resumen de tareas

Cada tarea es un ciclo TDD (test que falla → implementación → test que pasa). Verificación de cada tarea: `flutter analyze && flutter test`. Los tests viven en `test/`, espejando `lib/` (`test/game/building/`, `test/game/building/stages/`, `test/game/motion/`, `test/game/plot/`, `test/ui/`). No hay dependencias nuevas en `pubspec.yaml` (Flame 1.38.2, `flame_riverpod` y `flutter_riverpod` ya están; `fake_async` ya está en `dev_dependencies`).

Punto de partida del código (2026-12-17):

- El dominio no cambia: `BuildingStage` (8 valores, de `plotMarked` a `inaugurated`) y `Habit.stage` ya existen en `lib/domain/`.
- `BuildingComponent` (`lib/game/building/building_component.dart`) recibe `stage` obligatorio, graba una sola `Picture` con `paintPlotMarked` en `onLoad` y la dibuja en `render`; ignora `stage`. Su prioridad es `depthPriority` del centro de la parcela (test existente en `test/game/building/building_component_test.dart`).
- `paintPlotMarked`, `plotMarkedStakes` y los helpers privados `_fill`, `_polygon`, `_tile` viven en `lib/game/building/building_painters.dart` (tests en `test/game/building/building_painters_test.dart`, con su `SpyCanvas` que registra método, paint y bounds).
- `HabitSiteComponent` (`lib/game/plot/habit_site_component.dart`) solo reacciona a `previous == null && habit != null` (limpia la parcela, centra la cámara y agrega el edificio); con hábito guardado al montar agrega el edificio. No escucha tildar ni destildar.
- `SceneColors` (`lib/game/terrain/scene_colors.dart`) no tiene todavía `soil`, `soilStripe`, `soilDark`, `pit` ni ningún material del edificio (pared, techo, hormigón, acero, grúa, obrero, camión, polvo, confeti, …). Cada tarea agrega los que usa primero.
- `SeededRandom` (`lib/game/scatter/seeded_random.dart`) ya existe (mulberry32, `nextDouble`).
- No existe nada de "reducir movimiento". `CityApp` (`lib/ui/city_app.dart`) arma un `Stack` con `RiverpodAwareGameWidget`, `BuildingBadgeLayer`, `BottomPanel` y `ToastHost`.
- `FlameGame.pauseWhenBackgrounded` es `true` por defecto en Flame 1.38.2 (`flame_game.dart:317`).
- Tests de escena: `pumpCityGame` y `containerOf` (`test/game/city_game_harness.dart`), `FakeHabitRepository` (`test/game/habit/fake_habit_repository.dart`, con `failNext` y `pending`); tests de app: `pumpCityApp` (`test/ui/city_app_test.dart`).
- Tests existentes que esta feature cambia a propósito: `building_painters_test.dart` (se mueve con `paintPlotMarked`, T5), `building_component_test.dart` (el edificio pasa a contenedor, T13), `habit_site_component_test.dart` (`expectOneBuildingOnPlot` espera `plotMarked` justo después de crear, T26) y `city_app_test.dart` (líneas ~424 y ~454, T26).

Las curvas de cada tramo de las secuencias (aceleración del camión, forma del rebote, crecimiento del polvo) las elige la implementación y quedan en el Decision log de la tarea que las fija (design.md, `sequenceFrame`).

| ID | Tarea | Requisitos | Estado |
|----|-------|------------|--------|
| T1 | `transitionFor`: clasificación de cada cambio de estado | 1.4, 2.1, 3.1, 3.4, 4.1, 5.1, 7.4 (soporte) | [ ] Pendiente |
| T2 | `sequenceFrame` `full`: avance, inicio e inauguración | 2.1, 2.2, 2.3, 2.5, 3.1, 3.4, 3.5 (soporte), 5.2, 5.3, 6.4 (soporte) | [ ] Pendiente |
| T3 | `sequenceFrame` `full`: corrección | 4.1, 4.2, 4.3 (soporte) | [ ] Pendiente |
| T4 | `sequenceFrame` `reduced`: fundido de 0,3 s e inauguración de 1,65 s | 8.1, 8.3, 3.5 (soporte), 3.4 (soporte) | [ ] Pendiente |
| T5 | `paintPlotMarked` a `stages/`, `stage_shapes.dart`, `paintStage` y `stageTopHeight` | 1.1, 1.3 | [ ] Pendiente |
| T6 | Estado 1: `paintExcavation` | 1.1, 1.3 | [ ] Pendiente |
| T7 | Estado 2: `paintFoundations` | 1.1, 1.3 | [ ] Pendiente |
| T8 | Estado 3: `paintStructure` | 1.1, 1.3 | [ ] Pendiente |
| T9 | Estado 4: `paintLowerFloors` | 1.1, 1.3 | [ ] Pendiente |
| T10 | Estado 5: `paintUpperFloors` | 1.1, 1.3 | [ ] Pendiente |
| T11 | Estado 6: `paintRoofAndGlass` | 1.1, 1.3 | [ ] Pendiente |
| T12 | Estado 7: `paintInaugurated` | 1.1, 1.3 | [ ] Pendiente |
| T13 | `BuildingComponent` contenedor: `StagePictureComponent` y `showStage` | 1.1, 1.3, 1.5, 2.3 (soporte), 5.2 (soporte) | [ ] Pendiente |
| T14 | `BuildingComponent.setBounce`: escala desde la base | 2.1, 2.5 (soporte) | [ ] Pendiente |
| T15 | `CraneComponent`: grúa en los estados 3 a 5 y `setBoomAngle` | 6.3, 6.4 (soporte), 1.3 | [ ] Pendiente |
| T16 | `WorkersComponent`: obreros en los estados 0 a 6 con pose a / b | 6.1, 6.2, 6.5 | [ ] Pendiente |
| T17 | `reduceMotionProvider` y obreros quietos en la pose a | 8.2 | [ ] Pendiente |
| T18 | `TruckComponent`: camión desde la derecha, por el pasto | 2.6, 2.1 (soporte: caja) | [ ] Pendiente |
| T19 | `DustCloudComponent`: polvo con semilla que tapa el alto mayor | 2.4 | [ ] Pendiente |
| T20 | `ConfettiComponent`: piezas que caen 1,5 s y se quitan solas | 3.1 (soporte), 3.5, 8.3 (soporte) | [ ] Pendiente |
| T21 | `ConstructionSequence`: avance completo | 2.1, 2.2, 2.3, 2.5, 6.3 (soporte), 6.4, 7.3 (soporte), 9.2 (soporte) | [ ] Pendiente |
| T22 | `ConstructionSequence`: corrección sin camión | 4.1, 4.2, 4.3 | [ ] Pendiente |
| T23 | `ConstructionSequence`: confeti solo en la inauguración | 3.1, 3.4, 3.5 | [ ] Pendiente |
| T24 | `ConstructionSequence.finishNow` | 7.1, 7.3 | [ ] Pendiente |
| T25 | `HabitSiteComponent`: hábito guardado sin secuencia y cada cambio con su secuencia | 1.2, 1.4, 2.1, 3.3, 4.1, 7.2 | [ ] Pendiente |
| T26 | `HabitSiteComponent`: inicio de obra al crear el hábito | 5.1, 5.2, 5.3 | [ ] Pendiente |
| T27 | `HabitSiteComponent`: toques encimados, guardado fallido y confeti repetido | 3.2, 7.1, 7.2, 7.3, 7.4 | [ ] Pendiente |
| T28 | `HabitSiteComponent`: secuencia `reduced` con "reducir movimiento" | 8.1, 8.3, 3.5 (reducida) | [ ] Pendiente |
| T29 | `ReduceMotionSync` en `CityApp` | 8.1, 8.2 (soporte) | [ ] Pendiente |
| T30 | Verificación manual en el A55 | 9.1, 9.2 (en el dispositivo: 1.1, 1.2, 2.1–2.6, 3.1–3.3, 4.1, 5.1, 6.1–6.4, 7.1, 7.4, 8.1–8.3) | [ ] Pendiente |

### Cobertura de requisitos

| Criterio | Tarea |
|----------|-------|
| 1.1 | T5–T12 (cada estado con su dibujo), T13 (`showStage` dibuja el estado pedido), T30 (los 8 estados en el teléfono) |
| 1.2 | T25 (hábito guardado: edificio en su estado, sin secuencia, camión, polvo ni confeti), T30 |
| 1.3 | T5–T12 (`stageTopHeight <= 128` y todo el dibujo dentro del encuadre, anclado en el centro del rombo), T13 (misma posición para cualquier estado), T15 (la grúa tampoco supera 128) |
| 1.4 | T1 (mismo estado → `null`), T25 (un hábito nuevo con los mismos días no crea secuencia ni cambia el edificio) |
| 1.5 | T13 (la prioridad del contenedor no cambia con el estado; árbol delante y detrás) |
| 2.1 | T1, T2, T14, T18 (soporte: caja), T21, T25, T30 |
| 2.2 | T2 (`stageSwapped` falso antes de 1,1 s), T21 (el edificio sigue en N a 1,09 s) |
| 2.3 | T2, T13 (soporte), T21 (N+1 desde 1,11 s) |
| 2.4 | T19 (la nube del pico cubre la parcela y `max(stageTopHeight(from), stageTopHeight(to))`), T30 |
| 2.5 | T2 (`done` a 1,9 s, escala 1), T14, T21 (sin camión ni polvo y escala 1 al terminar) |
| 2.6 | T18 (entra y sale por la derecha, fuera del rombo de la parcela), T30 |
| 3.1 | T2 (`confettiStarted` desde 1,3 s solo en `inauguration`), T20, T23, T30 |
| 3.2 | T27 (7 → 6 → 7 el mismo día: confeti de nuevo), T30 |
| 3.3 | T25 (hábito guardado con 7 días: sin confeti), T30 |
| 3.4 | T1 (solo `roofAndGlass → inaugurated` es `inauguration`), T2 (`confettiStarted` siempre falso en `advance` y `start`), T4 (soporte: tampoco con `reduced`), T23 |
| 3.5 | T2 (`done` de la inauguración a 2,8 s), T4 (soporte: `done` de la inauguración reducida a 1,65 s), T20 (se quita a los 1,5 s), T23 (la secuencia sigue montada hasta 2,8 s y después se quita), T28 (con `reduced`, montada hasta 1,65 s) |
| 4.1 | T1, T3, T22, T25, T30 |
| 4.2 | T3 (`truckProgress` siempre `null`, sin confeti), T22 |
| 4.3 | T3 (`done` a 0,6 s), T22 |
| 5.1 | T1 (`null → plotMarked` es `start`), T26, T30 |
| 5.2 | T2 (soporte: mismo cuadro que el avance), T13 (soporte: contenedor sin estado no dibuja), T26 |
| 5.3 | T2, T26 |
| 6.1 | T16, T30 |
| 6.2 | T16 |
| 6.3 | T15, T21 (soporte: en 5→6 la grúa se va con el cambio, debajo del polvo), T30 |
| 6.4 | T2 (soporte: `boomAngle` en 1,3–1,9 s), T15 (soporte: `setBoomAngle` rota la pluma; sin grúa no hace nada), T21 (la pluma gira en 2→3 y 3→4; en 5→6 la grúa ya no está cuando llega el giro), T30 |
| 6.5 | T16 (posiciones iguales en ambas poses y a lo largo del tiempo) |
| 7.1 | T24, T27 |
| 7.2 | T25 (salto: `showStage` directo), T27 |
| 7.3 | T21 (soporte: la secuencia quita sus piezas), T24, T27 (como máximo un camión y una nube) |
| 7.4 | T1 (soporte), T27, T30 |
| 8.1 | T4, T28, T29 (soporte), T30 |
| 8.2 | T17, T29 (soporte), T30 |
| 8.3 | T4 (soporte: confeti reducido desde 0,15 s), T20 (soporte: 12 piezas), T28, T30 |
| 9.1 | T30 |
| 9.2 | T21 (soporte: el tiempo de la secuencia sale solo de `dt`), T30 |

## T1 — `transitionFor`: clasificación de cada cambio de estado

**Requisitos:** 1.4, 2.1, 3.1, 3.4, 4.1, 5.1, 7.4 (soporte: el avance y la corrección que produce un guardado fallido)
**Depende de:** ninguno

**Descripción:**

Crear `lib/game/building/stage_transition.dart` (Dart puro, sin imports de Flame ni Flutter) con `enum StageTransition { start, advance, inauguration, correction, jump }` y `StageTransition? transitionFor(BuildingStage? from, BuildingStage? to)` (design.md, `transitionFor`). Reglas: `null → plotMarked` es `start`; `N → N+1` es `advance` salvo `roofAndGlass → inaugurated`, que es `inauguration`; `N → N−1` es `correction`; cualquier otro cambio entre dos estados es `jump`; mismo estado o `to == null` es `null`. Tests en `test/game/building/stage_transition_test.dart`, recorriendo la tabla completa de `[null, ...BuildingStage.values]` × `[null, ...BuildingStage.values]` contra un resultado esperado escrito a mano por fila (no recalculado con la misma fórmula).

**Criterios de aceptación (trazados desde requirements.md):**

- 5.1 — `transitionFor(null, plotMarked) == start`; `transitionFor(null, excavation)` (o cualquier otro estado desde `null`) es `jump`.
- 2.1 — para N de `plotMarked` a `upperFloors`, `transitionFor(N, N+1) == advance`.
- 3.1 / 3.4 — `transitionFor(roofAndGlass, inaugurated) == inauguration`, y es el único par que da `inauguration`.
- 4.1 — para N de `excavation` a `inaugurated`, `transitionFor(N, N−1) == correction` (incluye `inaugurated → roofAndGlass`).
- 1.4 — `transitionFor(N, N) == null` para los 8 estados y `transitionFor(null, null) == null`; `transitionFor(N, null) == null` para todo N.
- 7.4 (soporte) — el par de un guardado fallido al tildar se clasifica en ambos sentidos: `transitionFor(structure, lowerFloors) == advance` y `transitionFor(lowerFloors, structure) == correction`.
- Diseño (saltos) — cualquier par de estados con diferencia de índice mayor a 1 es `jump` (ej. `plotMarked → structure`, `inaugurated → plotMarked`).
- Diseño (capas) — `stage_transition.dart` no importa Flame ni Flutter (revisión); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T2 — `sequenceFrame` `full`: avance, inicio e inauguración

**Requisitos:** 2.1, 2.2, 2.3, 2.5, 3.1, 3.4, 3.5 (soporte: la inauguración dura 2,8 s), 5.2, 5.3, 6.4 (soporte: ángulo de la pluma)
**Depende de:** T1

**Descripción:**

Crear `lib/game/building/sequence_timeline.dart` (Dart puro) con `enum SequenceStyle { full, reduced }`, `enum DustPhase { none, rising, peak, fading }`, la clase inmutable `SequenceFrame` con los campos de design.md (`truckProgress`, `truckBedTilt`, `dustPhase`, `dustSpread`, `dustOpacity`, `stageSwapped`, `bounceY`, `bounceX`, `boomAngle`, `confettiStarted`, `done`) e igualdad por valor (`operator ==` y `hashCode` sobre todos los campos; los criterios "el cuadro es el mismo" de T2–T4 comparan cuadros con `==`), `Duration sequenceLength(StageTransition kind, SequenceStyle style)` y `SequenceFrame sequenceFrame(StageTransition kind, SequenceStyle style, double t)` (`t` en segundos). Esta tarea implementa solo `style: full` para `advance`, `start` e `inauguration`, que comparten la línea de tiempo de 1,9 s de "Secuencias de cambio de estado" (`context/design-system.md`): 0–0,5 s el camión llega (`truckProgress` 0 → 1); 0,5–0,9 s frena, levanta la caja (`truckBedTilt` 0 → 18) y nace el polvo (`rising`, opacidad 0,95); 0,9–1,3 s `peak` (opacidad 0,94), con `stageSwapped` desde 1,1 s; 1,3–1,9 s `fading` (opacidad 0,32 → 0), rebote (`bounceY` hasta 1,05 y `bounceX` hasta 1,012, volviendo a 1), `boomAngle` 0 → 12 → 0 y el camión se va (`truckProgress` 1 → 0); desde 1,9 s todo queda en reposo (`truckProgress == null`, `dustPhase == none`, escalas 1, pluma 0) y `done` es verdadero en `advance` y `start`. `confettiStarted` es verdadero desde 1,3 s solo en `inauguration`, que dura 2,8 s (design.md, `sequenceFrame`: 1,3 s + 1,5 s de confeti): entre 1,9 s y 2,8 s el cuadro está en reposo con `confettiStarted` verdadero y `done` falso, y `done` llega a 2,8 s. `boomAngle` no depende de los estados: la pluma gira solo si hay grúa al llegar el giro, y eso lo resuelve el edificio (en `upperFloors → roofAndGlass` la grúa se va con `showStage` a 1,1 s, antes del giro; T15/T21). Para `correction`, `jump` y `reduced` la función puede lanzar `UnimplementedError` hasta T3/T4. Tests en `test/game/building/sequence_timeline_test.dart`, grupo `full advance`.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 — `sequenceLength(advance, full)` y `(start, full)` valen 1,9 s; `(inauguration, full)` vale 2,8 s. A 1,9 s `done` es verdadero en `advance` y `start`, y falso a 1,89 s.
- 2.1 (camión) — muestreando cada 10 ms: `truckProgress` vale 0 a 0 s, no baja en 0–0,9 s (llega y frena; la curva queda en el Decision log), vale 1 en todo [0,9; 1,3] (estacionado, con `truckBedTilt == 18` a 0,9 s), y baja en forma monótona de 1 hacia 0 en 1,3–1,9 s (el camión se va); `truckBedTilt` está siempre en [0, 18] y vale 0 antes de 0,5 s.
- 2.2 / 5.2 — `stageSwapped` es falso a 0 s, 0,5 s, 0,9 s y 1,09 s en `advance`, `start` e `inauguration`.
- 2.3 / 5.3 — `stageSwapped` es verdadero a 1,11 s, 1,3 s, 1,5 s y 1,9 s en los tres tipos.
- 2.1 (polvo) — con tramos semiabiertos: `dustPhase` es `none` en [0; 0,5), `rising` en [0,5; 0,9) con `dustOpacity` 0,95, `peak` en [0,9; 1,3) con `dustOpacity` 0,94 y `fading` en [1,3; 1,9) con opacidad 0,32 (±0,01) a 1,3 s que no sube y llega a 0 a 1,9 s (design-system, "Nube de polvo"); `dustSpread` está siempre en [0, 1].
- 2.1 (rebote) — el máximo de `bounceY` muestreado cada 10 ms es 1,05 (±0,001) y cae dentro de 1,3–1,9 s; el de `bounceX` es 1,012; fuera de 1,3–1,9 s ambos valen 1.
- 2.5 — en los tres tipos, desde 1,9 s `truckProgress == null`, `dustPhase == none`, `bounceX == bounceY == 1` y `boomAngle == 0`; en `advance` y `start` el cuadro es el mismo para cualquier `t` mayor a 1,9 s.
- 6.4 (soporte) — el máximo de `boomAngle` es 12 y ocurre dentro de 1,3–1,9 s; vale 0 a 1,3 s y a 1,9 s.
- 3.1 / 3.4 — `confettiStarted` es falso antes de 1,3 s y verdadero desde 1,3 s en `inauguration`; siempre falso en `advance` y `start`.
- 3.5 (soporte) — en `inauguration`, `done` es falso a 1,9 s y a 2,79 s y verdadero a 2,8 s; para `t` mayor a 2,8 s el cuadro es el mismo.
- Diseño (igualdad) — dos `SequenceFrame` construidos con los mismos valores son `==` y tienen el mismo `hashCode`; si difieren en un solo campo (probado con `truckProgress` `null` contra 0, con `dustPhase` y con `done`) no son `==`.
- Diseño (capas) — `sequence_timeline.dart` no importa Flame ni Flutter; `flutter analyze` sin issues; los tests previos pasan. Las curvas elegidas quedan en el Decision log.

**Decision log:**

**Outcome:**

## T3 — `sequenceFrame` `full`: corrección

**Requisitos:** 4.1, 4.2, 4.3 (los tres como soporte: la línea de tiempo que consume `ConstructionSequence`; el comportamiento en la escena lo verifica T22)
**Depende de:** T2

**Descripción:**

Completar `sequenceFrame` y `sequenceLength` para `correction` con `style: full` (design.md, `sequenceFrame`; design-system, "Secuencias de cambio de estado", fila Corrección): 0,6 s sin camión; el polvo nace en 0 s y crece hasta el pico (`rising` → `peak`), `stageSwapped` desde 0,3 s (dentro del pico), y después el polvo se disipa (`fading`) mientras el edificio rebota con las mismas escalas máximas que el avance (alto ×1,05, ancho ×1,012); sin giro de pluma (la fila Corrección no lo nombra y el giro es solo del avance, design.md); `done` a 0,6 s y reposo desde ahí. Los límites de cada tramo dentro de los 0,6 s y las curvas los elige la implementación y quedan en el Decision log. Definir también `jump` (no se anima: `sequenceLength(jump, full) == Duration.zero` y cuadro en reposo con `stageSwapped` y `done` verdaderos desde `t = 0`), así la función queda total para `full` y ya no lanza `UnimplementedError` (T2) para ningún tipo con ese estilo. Tests en `test/game/building/sequence_timeline_test.dart`, grupos `full correction` y `full jump`.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.1 (largo y cambio) — `sequenceLength(correction, full) == 600 ms`; `stageSwapped` falso a 0 s y 0,29 s y verdadero a 0,31 s, 0,45 s y 0,6 s; a 0,3 s `dustPhase == peak`.
- 4.1 (polvo) — muestreando cada 10 ms en [0; 0,6): `dustPhase` nunca es `none`, recorre `rising`, `peak` y `fading` en ese orden sin volver atrás; `dustOpacity` está en [0; 0,95] y `dustSpread` en [0; 1].
- 4.1 (rebote al disiparse) — muestreando cada 10 ms: `bounceX == bounceY == 1` en todo cuadro con `dustPhase` distinto de `fading`; el máximo de `bounceY` es 1,05 (±0,001) y el de `bounceX` 1,012 (±0,001), ambos en cuadros `fading` posteriores a 0,3 s.
- 4.1 / 4.2 — `boomAngle == 0` y `truckBedTilt == 0` en todo cuadro muestreado.
- 4.2 — `truckProgress` es `null` y `confettiStarted` falso en todo cuadro muestreado cada 10 ms de 0 a 1 s.
- 4.3 — `done` falso a 0,59 s y verdadero a 0,6 s; desde 0,6 s `dustPhase == none`, `dustOpacity == 0`, `bounceX == bounceY == 1`, `stageSwapped` verdadero, y el cuadro es el mismo para cualquier `t` mayor a 0,6 s.
- Diseño (salto) — `sequenceLength(jump, full) == Duration.zero`; `sequenceFrame(jump, full, 0)` tiene `done` y `stageSwapped` verdaderos, `truckProgress == null`, `dustPhase == none`, escalas 1, pluma 0 y `confettiStarted` falso.
- Diseño (total) — `sequenceFrame(kind, full, t)` no lanza para ningún valor de `StageTransition` (t en 0, 0,3, 1 y 3 s); los tests de T2 siguen pasando sin cambios; `flutter analyze` sin issues.

**Decision log:**

**Outcome:**

## T4 — `sequenceFrame` `reduced`: fundido de 0,3 s e inauguración de 1,65 s

**Requisitos:** 8.1 (soporte: la versión reducida como datos), 8.3 (soporte: el confeti reducido arranca a 0,15 s), 3.5 (soporte: la inauguración reducida dura hasta que termina el confeti), 3.4 (soporte: sin confeti fuera de la inauguración reducida)
**Depende de:** T3

**Descripción:**

Completar `sequenceFrame` y `sequenceLength` para `style: reduced` (design.md, `sequenceFrame`; design-system, "Secuencias de cambio de estado", fila Reducir movimiento; decisions.md, 2026-12-17): sin camión, sin rebote y sin giro de pluma; un fundido de polvo de 0,3 s con `stageSwapped` desde 0,15 s, igual para `start`, `advance`, `inauguration` y `correction`. El fundido no usa `rising` (en `DustCloudComponent` son los círculos junto a las ruedas del camión, que acá no hay): el cuadro a 0,15 s es `peak`, así el cambio de estado queda debajo de una nube que tapa la parcela, y la opacidad sube de 0 hasta su máximo a 0,15 s y baja hasta 0 a 0,3 s (la curva y el reparto `peak` / `fading` quedan en el Decision log). `start`, `advance` y `correction` duran 0,3 s. `inauguration` dura 1,65 s: `confettiStarted` es verdadero desde 0,15 s (el confeti cae 1,5 s; la cantidad de piezas la decide `ConfettiComponent`, T20), entre 0,3 s y 1,65 s el cuadro está en reposo (sin polvo) con `confettiStarted` verdadero y `done` falso, y `done` llega a 1,65 s, así la secuencia sigue montada hasta que termina el confeti. `jump` queda igual que en `full` (largo cero, cuadro en reposo con `stageSwapped` y `done` desde `t = 0`). Con esta tarea `sequenceFrame` y `sequenceLength` quedan totales para todo tipo y estilo. Tests en `test/game/building/sequence_timeline_test.dart`, grupo `reduced`.

**Criterios de aceptación (trazados desde requirements.md):**

- 8.1 (sin movimiento) — para `start`, `advance`, `inauguration` y `correction`, muestreando cada 10 ms de 0 a su largo: `truckProgress` siempre `null`, `truckBedTilt == 0`, `bounceX == bounceY == 1` y `boomAngle == 0`.
- 8.1 (cambio) — en los cuatro tipos, `stageSwapped` falso a 0 s y 0,14 s y verdadero a 0,16 s, 0,3 s y al final.
- 8.1 (fundido) — en los cuatro tipos, muestreando cada 10 ms: en [0; 0,3) `dustPhase` nunca es `none` ni `rising`, y a 0,15 s es `peak`; `dustOpacity` está en [0; 0,95], no baja en [0; 0,15], no sube en [0,15; 0,3] y su máximo es mayor a 0; `dustSpread` está en [0; 1]; desde 0,3 s `dustPhase == none` y `dustOpacity == 0`.
- 8.1 (largo) — `sequenceLength(kind, reduced) == 300 ms` para `start`, `advance` y `correction`, con `done` falso a 0,29 s y verdadero a 0,3 s, y el cuadro es el mismo para cualquier `t` mayor a 0,3 s.
- 8.3 / 3.5 (soporte) — `sequenceLength(inauguration, reduced) == 1650 ms`; `confettiStarted` falso a 0,14 s y verdadero a 0,15 s, 0,3 s, 1 s y 1,65 s; en [0,3; 1,65) el cuadro está en reposo (`dustPhase == none`, escalas 1) con `done` falso (probado a 0,3 s y a 1,64 s); `done` verdadero a 1,65 s y el cuadro es el mismo para cualquier `t` mayor a 1,65 s.
- 3.4 (soporte) — `confettiStarted` siempre falso en `start`, `advance` y `correction` con `reduced`.
- Diseño (salto) — `sequenceLength(jump, reduced) == Duration.zero`; `sequenceFrame(jump, reduced, 0)` es igual a `sequenceFrame(jump, full, 0)`.
- Diseño (total) — `sequenceFrame(kind, style, t)` no lanza para ningún `StageTransition` × `SequenceStyle` (t en 0, 0,15, 1 y 3 s); los tests de T2 y T3 siguen pasando sin cambios; `flutter analyze` sin issues.

**Decision log:**

**Outcome:**

## T5 — `paintPlotMarked` a `stages/`, `stage_shapes.dart`, `paintStage` y `stageTopHeight`

**Requisitos:** 1.1, 1.3
**Depende de:** ninguno

**Descripción:**

Mover `paintPlotMarked` y `plotMarkedStakes` (con sus constantes y helpers privados del estado 0) de `lib/game/building/building_painters.dart` a `lib/game/building/stages/paint_plot_marked.dart`, y los helpers genéricos `_fill`, `_polygon`, `_tile` a `lib/game/building/stages/stage_shapes.dart` como funciones públicas (`fill`, `polygon`, `tile`), sin cambiar su comportamiento (design.md, `paintStage` y `stageTopHeight`; decisión "`paintPlotMarked` se mueve a `stages/`"). Borrar `building_painters.dart` y mover `test/game/building/building_painters_test.dart` a `test/game/building/stages/paint_plot_marked_test.dart` sin cambiar sus expectativas; `Shape`, `SpyCanvas` (con método, paint y bounds) y los helpers `argb`, `rectContains` e `insideDiamond` pasan a `test/game/building/stages/spy_canvas.dart`, compartido por T6–T12 (el `SpyCanvas` de `building_component_test.dart`, que guarda `Picture`, es otro y no se toca). Crear `lib/game/building/stages/paint_stage.dart` con `void paintStage(Canvas canvas, BuildingStage stage)` y `double stageTopHeight(BuildingStage stage)`: en esta tarea solo `plotMarked` (`paintStage` delega en `paintPlotMarked`; `stageTopHeight` devuelve el alto del estado 0); los demás estados lanzan `UnimplementedError` hasta su tarea (T6–T12), sin test que lo fije, porque cada tarea siguiente lo reemplaza. Definición que heredan T6–T12: el "alto real" de un estado es `-minTop` redondeado hacia arriba, con `minTop` el menor `bounds.top` de todas las llamadas de dibujo registradas por el `SpyCanvas` (origen en el centro del rombo, y hacia abajo positiva). `BuildingComponent.onLoad` pasa a llamar `paintStage(canvas, BuildingStage.plotMarked)` y sigue ignorando su campo `stage` (así ningún hábito guardado con otro estado llega a un `UnimplementedError`; el contenedor por estado llega en T13). Tests nuevos en `test/game/building/stages/paint_stage_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — `paintStage(spy, plotMarked)` registra exactamente la misma secuencia de llamadas (método, color y bounds, en el mismo orden) que `paintPlotMarked(spy)` sobre otro `SpyCanvas`.
- 1.3 (altura) — `stageTopHeight(plotMarked)` es igual al alto real del dibujo según la definición de arriba (calculado en el test desde los bounds, no copiado como constante) y es `<= 128`.
- 1.3 (anclaje y encuadre) — el test movido "stays inside the framing box" (x en [−64, 64], `top >= −128`, `bottom <= 34`) sigue pasando sin cambios, ahora contra `paintPlotMarked` en `stages/`.
- Sin regresiones — todos los tests movidos de `building_painters_test.dart` pasan sin cambiar expectativas; `building_painters.dart` y `building_painters_test.dart` ya no existen y `rg building_painters lib test` no encuentra nada; los tests de `building_component_test.dart` (posición en el centro del rombo, `depth`, `picture` grabada una vez y liberada al quitar) pasan sin cambios.
- Diseño — `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T6 — Estado 1: `paintExcavation`

**Requisitos:** 1.1, 1.3
**Depende de:** T5

**Descripción:**

Crear `lib/game/building/stages/paint_excavation.dart` con `void paintExcavation(Canvas canvas)`, el estado 1 "Excavación" de "Estados del edificio" (design-system): parcela de tierra, pozo y cerco de obra, con origen en el centro del rombo. Orden de dibujo: plataforma, lote de tierra (`soil` con franjas `soilStripe`), pozo (fondo `pit`, paredes `#B98F5F` / `#9E7647`), montículos `soilDark` y cerco (material Cerco de obra: luz `neutral.50`, sombra `#EBD9BE`, remate `primary.500` con cara sombra `#D9701A`) a lo largo de los cuatro lados del lote, por dentro del rombo, como en `sources/screenshots/Etapas de obra@2x.png`. Sin obreros (son `WorkersComponent`, T16).

Piezas compartidas en `lib/game/building/stages/stage_shapes.dart` (las reutilizan los estados 1 a 7):

- `paintPlotPlatform(Canvas)`: se extrae de `paint_plot_marked.dart` (hoy `_paintPlatform` privado tras T5) sin cambiar coordenadas ni colores; `paintPlotMarked` pasa a usarla.
- `paintStripedLot(Canvas, Color base, Color stripe)`: el rombo del lote con franjas alternadas de 0,25 tile, extraído de `_paintLot` del estado 0 (que pasa a llamarla con `lotGrass` / `lotGrassStripe`); el estado 1 la llama con `soil` / `soilStripe`.
- `paintFence(Canvas)`: el cerco. El alto de los paneles lo elige la implementación y queda en el Decision log.

Tokens nuevos en `SceneColors`: `soil` `#E6CDA4`, `soilStripe` `#DEC297`, `soilDark` `#C9A06C`, `pit` `#A57C54`, `pitWallLight` `#B98F5F`, `pitWallShadow` `#9E7647`, `fenceShadow` `#EBD9BE` y `fenceCapShadow` `#D9701A`. La luz del cerco (`neutral.50`, `#FFF8EE`) y su remate (`primary.500`, `#FF8A2B`) reutilizan `SceneColors.cream` y `SceneColors.orange`, que ya tienen esos valores. Conectar `excavation` en `paintStage` y `stageTopHeight` (los estados 2 a 7 siguen lanzando `UnimplementedError`). Tests en `test/game/building/stages/paint_excavation_test.dart` y `test/game/building/stages/stage_shapes_test.dart`, con el `SpyCanvas` compartido de T5.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 (despacho) — `paintStage(spy, excavation)` registra exactamente la misma secuencia de llamadas (método, color y bounds) que `paintExcavation(spy)` sobre otro `SpyCanvas`.
- 1.1 (lote de tierra) — hay una llamada en `soil` con bounds (−64, −32, 64, 32) (el rombo entero) y al menos una en `soilStripe`; no se usan `lotGrass`, `lotGrassStripe` ni `trunk` (sin pasto, estacas ni cartel del estado 0).
- 1.1 (pozo) — hay al menos una llamada en `pit`, una en `pitWallLight` y una en `pitWallShadow`, todas dibujadas después del lote y con las cuatro esquinas de sus bounds dentro del rombo de la parcela (`insideDiamond`); hay al menos una llamada en `soilDark` (montículos), también dentro del rombo.
- 1.1 (cerco) — `paintFence` usa solo `cream`, `fenceShadow`, `orange` y `fenceCapShadow`; rodea el lote por los cuatro lados: la unión de sus bounds llega a `x <= −56` y a `x >= 56`, el mayor `bottom` es `>= 24` (lados delanteros) y alguna llamada tiene `bottom <= −16` (lados traseros); todas sus llamadas quedan con `x` en [−64, 64]. `paintExcavation` incluye la secuencia de llamadas de `paintFence` y la dibuja después del pozo.
- 1.1 (`Picture`) — `paintExcavation` grabado con `PictureRecorder` produce una `Picture` sin errores.
- 1.3 (anclaje) — las llamadas en `plotSideLight` y `plotSideShadow` de `paintExcavation` tienen los mismos bounds que las de `paintPlotMarked`; `paint_plot_marked_test.dart` sigue pasando sin cambiar expectativas tras extraer `paintPlotPlatform` y `paintStripedLot`.
- 1.3 (encuadre y altura) — todos los bounds de `paintExcavation` quedan con `x` en [−64, 64], `top >= −128` y `bottom <= 34`; `stageTopHeight(excavation)` es igual al alto real según la definición de T5 (calculado desde los bounds en el test) y es `<= 128`; `stageTopHeight(plotMarked)` no cambia.
- Diseño (tokens) — cada token nuevo de `SceneColors` vale el hex de design-system listado arriba (test con literales, como `ground_layer_test.dart`).
- Diseño — fill only (ningún `Paint` con `style == stroke`); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T7 — Estado 2: `paintFoundations`

**Requisitos:** 1.1, 1.3
**Depende de:** T6

**Descripción:**

Crear `lib/game/building/stages/paint_foundations.dart` con `void paintFoundations(Canvas canvas)`, el estado 2 "Cimientos" de "Estados del edificio" (design-system): platea de hormigón con hierros de armadura y cerco, sobre la parcela de tierra, con origen en el centro del rombo, como en `sources/screenshots/Etapas de obra@2x.png` (el pozo del estado 1 ya no se ve: la platea lo tapa). Orden de dibujo: `paintPlotPlatform`, `paintStripedLot(canvas, SceneColors.soil, SceneColors.soilStripe)`, platea, hierros y `paintFence` (las tres piezas de `stage_shapes.dart` que define T6, reutilizadas sin copiar código). Sin obreros (T16).

- **Huella del edificio** (la reutilizan T8–T12): en `stage_shapes.dart`, constantes `footprintMin = 0.2` y `footprintMax = 1.5` en las coordenadas `(u, v)` de `tile` (parcela de 0 a 2 por eje): 1,3 × 1,3 tiles con 0,2 tile de margen atrás y 0,5 adelante en ambos ejes ("Base y altura"). En pantalla sus esquinas son `tile(0.2, 0.2) = (0, −25,6)` (atrás), `tile(1.5, 0.2) = (41,6, −4,8)` (derecha), `tile(1.5, 1.5) = (0, 16)` (adelante) y `tile(0.2, 1.5) = (−41,6, −4,8)` (izquierda).
- **Platea:** prisma bajo apoyado en el suelo sobre la huella, con la cara de arriba en el tono medio (`concrete`), la cara izquierda en luz (`concreteLight`) y la derecha en sombra (`concreteShadow`) (design-system, materiales: luz a la izquierda, sombra a la derecha). El espesor lo elige la implementación y queda en el Decision log.
- **Hierros:** varillas verticales en `rebar` que salen de la cara de arriba de la platea (cantidad, reparto y alto en el Decision log).

Tokens nuevos en `SceneColors`: `concreteLight` `#E9DFD0`, `concrete` `#D3C9BA`, `concreteShadow` `#B9AF9F` (material Hormigón; T9 los reutiliza para la losa) y `rebar` `#B65A2A` (material Armadura). Conectar `foundations` en `paintStage` y `stageTopHeight` (los estados 3 a 7 siguen lanzando `UnimplementedError`). Tests en `test/game/building/stages/paint_foundations_test.dart` y, para las constantes de la huella, en `test/game/building/stages/stage_shapes_test.dart`, con el `SpyCanvas` compartido de T5.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 (despacho) — `paintStage(spy, foundations)` registra exactamente la misma secuencia de llamadas (método, color y bounds) que `paintFoundations(spy)` sobre otro `SpyCanvas`.
- 1.1 (lote de tierra) — hay una llamada en `soil` con bounds (−64, −32, 64, 32) y al menos una en `soilStripe`; no se usan `lotGrass`, `lotGrassStripe`, `trunk`, `pit`, `pitWallLight` ni `pitWallShadow` (sin pasto, estacas ni pozo).
- 1.1 (huella) — `tile(footprintMin, footprintMin)`, `tile(footprintMax, footprintMin)`, `tile(footprintMax, footprintMax)` y `tile(footprintMin, footprintMax)` valen las cuatro esquinas listadas arriba (±0,01).
- 1.1 (platea) — hay al menos una llamada en cada uno de `concreteLight`, `concrete` y `concreteShadow`, dibujadas después del lote; la unión de sus bounds tiene `left` −41,6 y `right` 41,6 (±0,01) y `bottom` 16 (±0,01) (la platea ocupa exactamente la huella y apoya en el suelo); la llamada en `concrete` (cara de arriba) mide 83,2 × 41,6 (±0,01), el rombo de la huella.
- 1.1 (hierros) — hay al menos 4 llamadas en `rebar`, todas dibujadas después de la cara de arriba de la platea; el pie de cada una (centro en x, `bottom`) queda dentro del rombo de esa cara (calculado en el test desde los bounds de la llamada en `concrete`) y su `top` queda por encima del `top` de esa cara (sobresalen de la platea).
- 1.1 (cerco) — `paintFoundations` incluye la secuencia de llamadas de `paintFence` y es lo último que dibuja (después de los hierros).
- 1.1 (`Picture`) — `paintFoundations` grabado con `PictureRecorder` produce una `Picture` sin errores.
- 1.3 (anclaje) — las llamadas en `plotSideLight` y `plotSideShadow` tienen los mismos bounds que las de `paintPlotMarked`.
- 1.3 (encuadre y altura) — todos los bounds quedan con `x` en [−64, 64], `top >= −128` y `bottom <= 34`; `stageTopHeight(foundations)` es igual al alto real según la definición de T5 (calculado desde los bounds en el test) y es `<= 128`; `stageTopHeight(plotMarked)` y `stageTopHeight(excavation)` no cambian.
- Diseño (tokens) — `concreteLight`, `concrete`, `concreteShadow` y `rebar` valen los hex listados arriba (test con literales, como `ground_layer_test.dart`).
- Diseño — fill only (ningún `Paint` con `style == stroke`); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T8 — Estado 3: `paintStructure`

**Requisitos:** 1.1, 1.3
**Depende de:** T7

**Descripción:**

Crear `lib/game/building/stages/paint_structure.dart` con `void paintStructure(Canvas canvas)`, el estado 3 "Estructura" de "Estados del edificio" (design-system): columnas y vigas de acero en 2 niveles sobre la platea de hormigón, y cerco, con origen en el centro del rombo, como en `sources/screenshots/Etapas de obra@2x.png` (los hierros del estado 2 ya no se ven). Orden de dibujo: `paintPlotPlatform`, `paintStripedLot(canvas, SceneColors.soil, SceneColors.soilStripe)`, platea, estructura de acero y `paintFence`. Sin grúa (es `CraneComponent`, T15) ni obreros (T16).

- **Platea:** la misma de T7, sin copiar código: si en T7 quedó privada en `paint_foundations.dart`, se extrae a `stage_shapes.dart` como `paintFoundationSlab(Canvas)` (sin cambiar coordenadas ni colores) y `paintFoundations` pasa a usarla.
- **Estructura:** columnas verticales y vigas horizontales en el material Acero (luz en la cara izquierda, medio arriba, sombra en la cara derecha), dentro de la huella (`footprintMin` / `footprintMax` de `stage_shapes.dart`, T7), en 2 niveles de 16 px (alto de piso de "Base y altura"): las columnas suben 32 px desde la cara de arriba de la platea y hay vigas a 16 px y a 32 px. La grilla de columnas (en la referencia, 3 × 3), su grosor y el de las vigas los elige la implementación y quedan en el Decision log. Se dibuja de atrás hacia adelante (por `u + v` de `tile`) para que las piezas delanteras tapen a las traseras.

Tokens nuevos en `SceneColors` (mismo esquema de nombres que Hormigón): `steelLight` `#B7C2CA`, `steel` `#9AA7B1` (`steel.500`) y `steelShadow` `#7F8E9A` (material Acero; T15 no los usa, y la caja del camión de T18 debe reutilizarlos porque es el mismo material). Conectar `structure` en `paintStage` y `stageTopHeight` (los estados 4 a 7 siguen lanzando `UnimplementedError`). Tests en `test/game/building/stages/paint_structure_test.dart` con el `SpyCanvas` compartido de T5.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 (despacho) — `paintStage(spy, structure)` registra exactamente la misma secuencia de llamadas (método, color y bounds) que `paintStructure(spy)` sobre otro `SpyCanvas`.
- 1.1 (paleta) — todas las llamadas usan solo `plotSideLight`, `plotSideShadow`, `soil`, `soilStripe`, `concreteLight`, `concrete`, `concreteShadow`, `steelLight`, `steel`, `steelShadow`, `cream`, `fenceShadow`, `orange` y `fenceCapShadow`: sin pasto, estacas, pozo ni hierros (`rebar`), y ningún color de la Grúa (`#FFD45E`, `#FFC83D`, `#E0A820`, `#8A7F73`, `#554C43`, comprobados como literales).
- 1.1 (lote y platea) — hay una llamada en `soil` con bounds (−64, −32, 64, 32); la subsecuencia de llamadas en `concreteLight` / `concrete` / `concreteShadow` es idéntica (color, bounds y orden) a la de `paintFoundations`, y va después del lote.
- 1.1 (acero) — hay al menos una llamada en cada uno de `steelLight`, `steel` y `steelShadow`, todas después de la platea; la unión de sus bounds queda con `x` en [−41,6; 41,6] (dentro de la huella) y su `top` es `<=` el `top` de la llamada en `concrete` menos 28 (las columnas traseras suben 2 niveles de 16 px sobre la platea; los 4 px de margen cubren el retranqueo de las columnas respecto de la esquina trasera de la huella, que queda en el Decision log).
- 1.1 (cerco) — `paintStructure` incluye la secuencia de llamadas de `paintFence` y es lo último que dibuja.
- 1.1 (`Picture`) — `paintStructure` grabado con `PictureRecorder` produce una `Picture` sin errores.
- 1.3 (anclaje) — las llamadas en `plotSideLight` y `plotSideShadow` tienen los mismos bounds que las de `paintPlotMarked`.
- 1.3 (encuadre y altura) — todos los bounds quedan con `x` en [−64, 64], `top >= −128` y `bottom <= 34`; `stageTopHeight(structure)` es igual al alto real según la definición de T5 (calculado desde los bounds en el test), es `<= 128` y es mayor que `stageTopHeight(foundations)`; los altos de los estados 0 a 2 no cambian.
- Sin regresiones — si se extrajo `paintFoundationSlab`, `paint_foundations_test.dart` sigue pasando sin cambiar expectativas.
- Diseño (tokens) — `steelLight`, `steel` y `steelShadow` valen los hex listados arriba (test con literales, como `ground_layer_test.dart`).
- Diseño — fill only (ningún `Paint` con `style == stroke`); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T9 — Estado 4: `paintLowerFloors`

**Requisitos:** 1.1, 1.3
**Depende de:** T8

**Descripción:**

Crear `lib/game/building/stages/paint_lower_floors.dart` con `void paintLowerFloors(Canvas canvas)`, el estado 4 "Pisos bajos" de "Estados del edificio" (design-system): tres pisos con ventanas sin vidrio, losa con columnas del piso siguiente, andamios y cerco, sobre la parcela de tierra y la platea, con origen en el centro del rombo, como la etapa "Tercer piso" de `sources/screenshots/Etapas de obra@2x.png` (la estructura de 2 niveles del estado 3 ya no se ve: la tapan las paredes). Orden de dibujo: `paintPlotPlatform`, `paintStripedLot(canvas, SceneColors.soil, SceneColors.soilStripe)`, `paintFoundationSlab` (T8), paredes, ventanas, losa, columnas del piso siguiente, andamio y `paintFence`. Sin grúa (T15) ni obreros (T16).

Piezas nuevas en `lib/game/building/stages/stage_shapes.dart` (las reutilizan T10 y T11; se parametrizan por cantidad de pisos para que T10 no duplique código):

- `paintWalls(Canvas, int floors)`: las dos caras delanteras de la huella (`footprintMin` / `footprintMax`, T7) apoyadas sobre la cara de arriba de la platea, de `floors × 16` px de alto ("Base y altura"): cara izquierda en `wallLight`, derecha en `wallShadow`; zócalo en la base de cada cara (`plinthLight` / `plinthShadow`) de `8 × 64 / 112` px (≈ 4,57; los 8 px del lienzo escalados, "Base y altura"); y líneas de piso (`wallLineLight` en la cara izquierda, `wallLineShadow` en la derecha) a cada múltiplo de 16 px entre pisos (con 3 pisos, a 16 y 32 px). El grosor de las líneas lo elige la implementación (Decision log). La cara de arriba de la pared no se dibuja: la tapa la losa.
- `paintOpenWindows(Canvas, int floors)`: ventanas sin vidrio, al menos una por piso en cada cara (`windowOpenLight` en la izquierda, `windowOpenShadow` en la derecha); cantidad por piso y tamaño en el Decision log. Va aparte de `paintWalls` porque el estado 6 (T11) reemplaza estas ventanas por vidrios sobre las mismas paredes.
- `paintScaffold(Canvas, int floors)`: andamio delante de las dos caras delanteras, en el margen delantero de la huella (por dentro del rombo de la parcela): postes y cruces en `scaffoldPole`, y un tablón por piso con cara de arriba en `orange` (`primary.500`) y canto en `scaffoldPlankShadow`. Reparto de postes y alto sobre la pared en el Decision log.
- **Losa:** la misma platea de T7/T8, sin copiar código: `paintFoundationSlab` gana un parámetro opcional `lift` (px hacia arriba, 0 por defecto) que traslada el prisma entero; con `lift = 0` su salida no cambia. La losa es `paintFoundationSlab(canvas, lift: espesor + 48)`, apoyada sobre el borde de arriba de la pared (el espesor es el de la platea, fijado en el Decision log de T7).
- **Columnas del piso siguiente:** columnas de acero (`steelLight` / `steel` / `steelShadow`, T8) que salen de la cara de arriba de la losa, con el mismo dibujo de columna que el estado 3: si en T8 quedó privado en `paint_structure.dart`, se extrae a `stage_shapes.dart` (sin cambiar la salida de `paintStructure`). Grilla y alto (como mucho 16 px, un piso) en el Decision log.

Tokens nuevos en `SceneColors`: `wallLight` `#FFE3C7`, `wallShadow` `#F0C195`, `wallLineLight` `#F1D0AC`, `wallLineShadow` `#DDAD7E` (material Pared), `plinthLight` `#E8A66A`, `plinthShadow` `#D18C52` (Zócalo), `windowOpenLight` `#5A4638`, `windowOpenShadow` `#4A382C` (Ventana sin vidrio), `scaffoldPlankShadow` `#C8630F` y `scaffoldPole` `#7A6F63` (`neutral.700`) (Andamio). La luz de los tablones (`primary.500`) reutiliza `SceneColors.orange`; hormigón y acero reutilizan los tokens de T7 y T8, sin tokens nuevos. Conectar `lowerFloors` en `paintStage` y `stageTopHeight` (los estados 5 a 7 siguen lanzando `UnimplementedError`). Tests en `test/game/building/stages/paint_lower_floors_test.dart` y, para las piezas compartidas, en `test/game/building/stages/stage_shapes_test.dart`, con el `SpyCanvas` compartido de T5.

En los criterios, `s` es el espesor de la platea, calculado en el test como `16 − bottom` de la primera llamada en `concrete` (la cara de arriba de la platea; T7 fija que la platea apoya en el suelo con `bottom` 16).

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 (despacho) — `paintStage(spy, lowerFloors)` registra exactamente la misma secuencia de llamadas (método, color y bounds) que `paintLowerFloors(spy)` sobre otro `SpyCanvas`.
- 1.1 (paleta) — todas las llamadas usan solo `plotSideLight`, `plotSideShadow`, `soil`, `soilStripe`, `concreteLight`, `concrete`, `concreteShadow`, `wallLight`, `wallShadow`, `wallLineLight`, `wallLineShadow`, `plinthLight`, `plinthShadow`, `windowOpenLight`, `windowOpenShadow`, `steelLight`, `steel`, `steelShadow`, `orange`, `scaffoldPlankShadow`, `scaffoldPole`, `cream`, `fenceShadow` y `fenceCapShadow`: sin pasto, pozo ni hierros, ningún color de Vidrio (`#8EC5D6`, `#7BB0C2`, `#C9E7EF`) ni de la Grúa (`#FFD45E`, `#FFC83D`, `#E0A820`, `#8A7F73`, `#554C43`), comprobados como literales.
- 1.1 (lote y platea) — hay una llamada en `soil` con bounds (−64, −32, 64, 32); las primeras llamadas en `concreteLight` / `concrete` / `concreteShadow` son idénticas (color, bounds y orden) a la subsecuencia de hormigón de `paintFoundations`.
- 1.1 (3 pisos) — las llamadas en `wallLight` y `wallShadow` van después de la platea; la de `wallLight` tiene bounds `left` −41,6, `right` 0, `bottom` 16 − s y `top` −4,8 − s − 48 (±0,01), y la de `wallShadow` `left` 0, `right` 41,6 y los mismos `bottom` y `top` (48 px de pared sobre la platea, dentro de la huella).
- 1.1 (zócalo y líneas de piso) — hay una llamada en `plinthLight` y una en `plinthShadow`, después de las paredes, cada una con el mismo `left`/`right` que su cara, `bottom` 16 − s y alto (`bottom − top`) 20,8 + 4,57 (±0,01); hay al menos 2 llamadas en `wallLineLight` (cara izquierda, `left` −41,6 y `right` 0) y 2 en `wallLineShadow` (`left` 0 y `right` 41,6), cuyos `bottom` en cada tono difieren entre sí en 16 (±0,01) y quedan entre 16 − s − 48 y 16 − s.
- 1.1 (ventanas) — hay al menos 3 llamadas en `windowOpenLight`, todas con bounds dentro de los de la llamada en `wallLight`, y al menos 3 en `windowOpenShadow`, dentro de los de `wallShadow`; todas se dibujan después de las líneas de piso y del zócalo.
- 1.1 (losa) — después de las ventanas hay una segunda subsecuencia de llamadas en `concreteLight` / `concrete` / `concreteShadow` igual a la de la platea (mismos colores, orden y tamaños) con cada bounds trasladado (0, −(s + 48)) (±0,01). `paintFoundationSlab(spy)` sin `lift` registra lo mismo que antes de esta tarea (`paint_foundations_test.dart` y `paint_structure_test.dart` pasan sin cambiar expectativas).
- 1.1 (columnas del piso siguiente) — hay al menos 4 llamadas en tonos de Acero, todas después de la losa; el pie de cada una (centro en x, `bottom`) queda dentro del rombo de la cara de arriba de la losa (calculado desde los bounds de su llamada en `concrete`), su `top` queda por encima de ese pie y su alto (`bottom − top`) es como mucho 20 (un piso de 16 px más hasta 4 px del pie inclinado de la columna en pantalla).
- 1.1 (andamio) — `paintLowerFloors` incluye la secuencia de llamadas de `paintScaffold(canvas, 3)`, después de las columnas y antes del cerco; `paintScaffold` usa solo `orange`, `scaffoldPlankShadow` y `scaffoldPole`, hay al menos 3 llamadas en `orange` (un tablón por piso), tiene llamadas con centro en `x < 0` y con centro en `x > 0` (las dos caras delanteras), el mayor `bottom` de sus llamadas es mayor que 16 − s (está delante de la pared) y `<= 32` (no sale del rombo de la parcela por delante), y la unión de sus bounds queda con `x` en (−64, 64).
- 1.1 (cerco) — `paintLowerFloors` incluye la secuencia de llamadas de `paintFence` y es lo último que dibuja.
- 1.1 (piezas por pisos) — `paintWalls(spy, 5)` da paredes con `top` −4,8 − s − 80 y al menos 4 líneas de piso por tono; `paintOpenWindows(spy, 5)` da al menos 5 ventanas por tono; `paintScaffold(spy, 5)` al menos 5 tablones (lo que reutiliza T10).
- 1.1 (`Picture`) — `paintLowerFloors` grabado con `PictureRecorder` produce una `Picture` sin errores.
- 1.3 (anclaje) — las llamadas en `plotSideLight` y `plotSideShadow` tienen los mismos bounds que las de `paintPlotMarked`.
- 1.3 (encuadre y altura) — todos los bounds quedan con `x` en [−64, 64], `top >= −128` y `bottom <= 34`; `stageTopHeight(lowerFloors)` es igual al alto real según la definición de T5 (calculado desde los bounds en el test), es `<= 128` y es mayor que `stageTopHeight(structure)`; los altos de los estados 0 a 3 no cambian.
- Diseño (tokens) — los diez tokens nuevos valen los hex listados arriba (test con literales, como `ground_layer_test.dart`).
- Diseño — fill only (ningún `Paint` con `style == stroke`); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T10 — Estado 5: `paintUpperFloors`

**Requisitos:** 1.1, 1.3
**Depende de:** T9

**Descripción:**

Crear `lib/game/building/stages/paint_upper_floors.dart` con `void paintUpperFloors(Canvas canvas)`, el estado 5 "Pisos altos" de "Estados del edificio" (design-system: "Cinco pisos, mismos elementos de obra"): cinco pisos (80 px de pared, "Base y altura") con ventanas sin vidrio, losa con columnas encima, andamios y cerco, sobre la parcela de tierra y la platea, con origen en el centro del rombo, como la etapa "Quinto piso" de `sources/screenshots/Etapas de obra@2x.png`. Mismo orden de dibujo que T9: `paintPlotPlatform`, `paintStripedLot(canvas, SceneColors.soil, SceneColors.soilStripe)`, `paintFoundationSlab(canvas)`, `paintWalls(canvas, 5)`, `paintOpenWindows(canvas, 5)`, losa `paintFoundationSlab(canvas, lift: s + 80)`, columnas sobre la losa, `paintScaffold(canvas, 5)` y `paintFence`. Sin grúa (T15) ni obreros (T16).

Sin duplicar código de pisos: la secuencia de T9 desde las paredes hasta el andamio se extrae a `stage_shapes.dart` como `paintFloorsInProgress(Canvas, int floors)` (paredes, ventanas, losa con `lift: s + floors × 16`, columnas y andamio de `floors` pisos), y `paintLowerFloors` pasa a llamarla con 3 sin cambiar su salida; `paintUpperFloors` la llama con 5. Las columnas son el mismo dibujo y la misma grilla que T9 (Decision log de T9), solo trasladadas: si con ese alto de columna el estado 5 pasara de 128 px, se acortan las columnas en ambos estados y se anota en el Decision log (las expectativas de T9 admiten hasta 20 px). Sin tokens nuevos: todo reutiliza los de T6–T9. Conectar `upperFloors` en `paintStage` y `stageTopHeight` (los estados 6 y 7 siguen lanzando `UnimplementedError`). Tests en `test/game/building/stages/paint_upper_floors_test.dart` con el `SpyCanvas` compartido de T5.

En los criterios, `s` es el espesor de la platea, calculado en el test como en T9 (`16 − bottom` de la primera llamada en `concrete`).

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 (despacho) — `paintStage(spy, upperFloors)` registra exactamente la misma secuencia de llamadas (método, color y bounds) que `paintUpperFloors(spy)` sobre otro `SpyCanvas`.
- 1.1 (paleta) — todas las llamadas usan solo los 24 colores permitidos en la paleta de T9 (mismo conjunto, test con la misma lista): sin pasto, pozo ni hierros, ningún color de Vidrio (`#8EC5D6`, `#7BB0C2`, `#C9E7EF`) ni de la Grúa (`#FFD45E`, `#FFC83D`, `#E0A820`, `#8A7F73`, `#554C43`), comprobados como literales.
- 1.1 (lote y platea) — hay una llamada en `soil` con bounds (−64, −32, 64, 32); las primeras llamadas en `concreteLight` / `concrete` / `concreteShadow` son idénticas (color, bounds y orden) a la subsecuencia de hormigón de `paintFoundations`.
- 1.1 (5 pisos) — las llamadas en `wallLight` y `wallShadow` van después de la platea; la de `wallLight` tiene bounds `left` −41,6, `right` 0, `bottom` 16 − s y `top` −4,8 − s − 80 (±0,01), y la de `wallShadow` `left` 0, `right` 41,6 y los mismos `bottom` y `top` (80 px de pared sobre la platea).
- 1.1 (zócalo y líneas de piso) — una llamada en `plinthLight` y una en `plinthShadow` con los mismos bounds que en `paintLowerFloors` (el zócalo no depende de los pisos); al menos 4 llamadas en `wallLineLight` y 4 en `wallLineShadow`, cuyos `bottom` en cada tono difieren entre sí en 16 (±0,01) y quedan entre 16 − s − 80 y 16 − s.
- 1.1 (ventanas) — al menos 5 llamadas en `windowOpenLight`, todas dentro de los bounds de la llamada en `wallLight`, y al menos 5 en `windowOpenShadow`, dentro de los de `wallShadow`; al menos una ventana de cada tono con `bottom` < 16 − s − 64 (hay ventanas en el quinto piso).
- 1.1 (losa y columnas) — después de las ventanas hay una segunda subsecuencia de hormigón igual a la de la platea (colores, orden y tamaños) con cada bounds trasladado (0, −(s + 80)) (±0,01); las llamadas en tonos de Acero posteriores a la losa son las mismas que las de `paintLowerFloors` (mismo orden, colores y tamaños) con cada bounds trasladado (0, −32) (±0,01).
- 1.1 (andamio) — `paintUpperFloors` incluye la secuencia de llamadas de `paintScaffold(canvas, 5)`, después de las columnas y antes del cerco.
- 1.1 (cerco) — `paintUpperFloors` incluye la secuencia de llamadas de `paintFence` y es lo último que dibuja.
- 1.1 (`Picture`) — `paintUpperFloors` grabado con `PictureRecorder` produce una `Picture` sin errores.
- 1.3 (anclaje) — las llamadas en `plotSideLight` y `plotSideShadow` tienen los mismos bounds que las de `paintPlotMarked`.
- 1.3 (encuadre y altura) — todos los bounds quedan con `x` en [−64, 64], `top >= −128` y `bottom <= 34`; `stageTopHeight(upperFloors)` es igual al alto real según la definición de T5 (calculado desde los bounds en el test), es `<= 128` y es mayor que `stageTopHeight(lowerFloors)`; los altos de los estados 0 a 4 no cambian.
- Sin regresiones — tras extraer `paintFloorsInProgress`, `paint_lower_floors_test.dart` y `stage_shapes_test.dart` pasan sin cambiar expectativas (si hubo que acortar las columnas, sigue dentro del límite de 20 px que fija T9).
- Diseño — fill only (ningún `Paint` con `style == stroke`); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T11 — Estado 6: `paintRoofAndGlass`

**Requisitos:** 1.1, 1.3
**Depende de:** T10

**Descripción:**

Crear `lib/game/building/stages/paint_roof_and_glass.dart`: cinco pisos con vidrios colocados (material Vidrio `#8EC5D6` / `#7BB0C2`, marco `neutral.50` / `#F6E6CF`, reflejo `#C9E7EF`), techo a dos aguas armado a medias (+25 px sobre la pared, cumbrera paralela al eje x; cabios de madera del material Cabios de madera — luz `#E6CDA4` (`soil`), sombra `#C9A06C` (`soilDark`), ya agregados a `SceneColors` en T6 — y tejas del material Techo hasta la mitad), andamios y cerco. Agregar Vidrio y Techo a `SceneColors` (los cabios reutilizan `soil` / `soilDark`, sin tokens nuevos). Conectar en `paintStage` y `stageTopHeight`. Tests en `test/game/building/stages/paint_roof_and_glass_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — usa Vidrio (con marco y reflejo), Techo y los cabios en `soil` / `soilDark`; ningún color de Ventana sin vidrio; el techo cubre solo parte de su superficie (tejas hasta la mitad); graba su `Picture` sin errores.
- 1.3 — bounds dentro del encuadre; `stageTopHeight(roofAndGlass)` coincide con el alto real (80 + hasta 25 px de techo) y es `<= 128`.
- Diseño — fill only; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T12 — Estado 7: `paintInaugurated`

**Requisitos:** 1.1, 1.3
**Depende de:** T11

**Descripción:**

Crear `lib/game/building/stages/paint_inaugurated.dart`: edificio terminado de 5 pisos con vidrios, techo completo (tejas, cumbrera `#E2691A`, cantos `#C8630F`), puerta (`#4A3326`, marco `neutral.50`, vidrio `tertiary.400`, picaporte `yellow.300`), toldo a 4 rayas, chimenea (+8 px sobre la cumbrera, material Chimenea) y bandera (+21 px sobre la cumbrera: `primary.500`, mástil `neutral.1000`, estrella `neutral.50`); parcela con pasto (`lotGrass` y franjas), canteros con flores (colores de Flores), setos (tonos de copa) y farolas (material Farola: poste `#2B231D`, globo `yellow.300` / `#FFC83D` y halo `#FFD45E` al 40 % alrededor del globo, como relleno con alfa, sin contorno). Sin obreros, grúa, andamios ni cerco. Agregar Chimenea, Puerta, Toldo, Bandera y Farola a `SceneColors`. Con este caso `paintStage` y `stageTopHeight` quedan totales (sin `UnimplementedError`). Referencia: `sources/screenshots/Edificio inaugurado@2x.png`. Tests en `test/game/building/stages/paint_inaugurated_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — usa Pared, Vidrio, Techo, Chimenea, Puerta, Toldo, Bandera, Farola (poste, globo y halo con opacidad 0,4) y `lotGrass`; no usa Andamio, Cerco, Ventana sin vidrio ni `soil`; graba su `Picture` sin errores.
- 1.3 — bounds dentro del encuadre; `stageTopHeight(inaugurated)` coincide con el alto real (pared 80 + techo 25 + bandera 21 = 126 px, con la tolerancia que fije el Decision log) y es `<= 128`.
- 1.1 / 1.3 (los 8) — `paintStage` y `stageTopHeight` no lanzan para ningún valor de `BuildingStage`, y `stageTopHeight(stage) <= 128` para todos (test que recorre `BuildingStage.values`).
- Diseño — fill only; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T13 — `BuildingComponent` contenedor: `StagePictureComponent` y `showStage`

**Requisitos:** 1.1, 1.3, 1.5, 2.3 (soporte: el cambio de estado que pide la secuencia), 5.2 (soporte: contenedor sin estado)
**Depende de:** T12

**Descripción:**

Convertir `BuildingComponent` en contenedor (design.md, `BuildingComponent` (modificado)): constructor `BuildingComponent({required Plot plot, BuildingStage? stage})`, getter `stage` (nullable) y `void showStage(BuildingStage? stage)`. Ya no dibuja: agrega un hijo `StagePictureComponent` (`lib/game/building/stage_picture_component.dart`) que guarda en un mapa la `Picture` de cada estado (grabada con `paintStage` la primera vez que se muestra) y dibuja la del estado actual; con `stage == null` no dibuja nada. `onRemove` libera todas las `Picture` del mapa. La posición y la prioridad del contenedor no cambian. En esta tarea no hay grúa ni obreros (T15, T16). Actualizar `test/game/building/building_component_test.dart` (el `picture` pasa al hijo).

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — con `stage: structure`, el hijo dibuja la `Picture` de `structure` (comparada contra los bounds o un spy de `paintStage`); `showStage(lowerFloors)` cambia la `Picture` dibujada en el siguiente `render`.
- 1.1 (caché) — mostrar `structure`, luego `lowerFloors`, luego `structure` otra vez reutiliza la primera `Picture` de `structure` (`identical`); cada estado se graba una sola vez.
- 1.3 — `position` es la misma (centro del rombo) con cualquier estado y tras `showStage`.
- 1.5 — `priority` es `depthPriority` del centro de la parcela para todos los estados y no cambia con `showStage`; se mantienen los tests de árbol delante y detrás.
- 5.2 (soporte) — con `stage: null` el contenedor no dibuja nada; `showStage(plotMarked)` hace que dibuje el estado 0.
- Diseño (memoria) — al quitar el componente, las `Picture` del mapa quedan liberadas (el mapa queda vacío) y `render` no dibuja.
- Sin regresiones — `HabitSiteComponent` sigue creando el edificio con el estado del hábito; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T14 — `BuildingComponent.setBounce`: escala desde la base

**Requisitos:** 2.1 (rebote), 2.5 (soporte: vuelve a tamaño normal)
**Depende de:** T13

**Descripción:**

Agregar `void setBounce(double x, double y)` a `BuildingComponent`: escala el `StagePictureComponent` (no la grúa ni los obreros) con ancla en la base de la parcela (y = 0 del centro del rombo), así el rebote crece hacia arriba sin despegar el edificio del suelo (design-system, "Avance": alto ×1,05, ancho ×1,012, desde la base). Tests en `test/game/building/building_component_test.dart`, grupo `bounce`.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 — tras `setBounce(1.012, 1.05)`, la escala del hijo de la `Picture` es (1,012; 1,05) y un punto de la base (0, 0) queda en el mismo lugar del mundo que sin rebote; un punto a 100 px sobre la base queda a 105 px.
- 2.5 (soporte) — `setBounce(1, 1)` devuelve la escala exacta a 1.
- Diseño — la escala no se aplica a los otros hijos (cuando existan, T15 y T16 lo vuelven a comprobar); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T15 — `CraneComponent`: grúa en los estados 3 a 5 y `setBoomAngle`

**Requisitos:** 6.3, 6.4 (soporte: la pluma rota), 1.3 (la grúa también entra en el encuadre)
**Depende de:** T14

**Descripción:**

Crear `lib/game/building/crane_component.dart`: dibuja la grúa con el material Grúa (`#FFD45E` / `#FFC83D` / `#E0A820`, contrapeso `#8A7F73` / `#554C43`), atrás a la derecha de la obra como en `sources/screenshots/Etapas de obra@2x.png`, con la torre y la pluma como piezas separadas para que la pluma rote alrededor de la torre (design.md, `CraneComponent`). Agregar Grúa a `SceneColors`. En `BuildingComponent`: la grúa es el primer hijo (detrás de la `Picture`), visible solo en `structure`, `lowerFloors` y `upperFloors`; `showStage` la agrega o la quita; `setBoomAngle(double degrees)` la reenvía (sin grúa no hace nada). Tests en `test/game/building/crane_component_test.dart` y en `building_component_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 6.3 — para cada valor de `BuildingStage`, tras `showStage` hay exactamente una `CraneComponent` hija si el estado es `structure`, `lowerFloors` o `upperFloors`, y ninguna en los otros cinco (incluido `null`).
- 6.4 (soporte) — `setBoomAngle(12)` rota la pluma 12° alrededor de su pivote en la torre; la torre no rota; `setBoomAngle(0)` la devuelve a 0. Sin grúa, `setBoomAngle` no lanza.
- 1.3 — los bounds del dibujo de la grúa, con la pluma a 0° y a 12°, quedan dentro de los 128 px sobre la base de la parcela.
- Orden — la grúa se dibuja antes que el `StagePictureComponent` (orden de hijos o prioridad) y `setBounce` no la escala.
- Diseño — fill only; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T16 — `WorkersComponent`: obreros en los estados 0 a 6 con pose a / b

**Requisitos:** 6.1, 6.2, 6.5
**Depende de:** T14

**Descripción:**

Crear `lib/game/building/workers_component.dart` con la función pura `WorkerPose workerPoseAt(double seconds)` (`a` en [0; 0,5), `b` en [0,5; 1), en bucle) y `WorkersComponent`: dos obreros en posiciones fijas delante de la obra, sobre la parcela; pose a de 9×12 px, pose b de 12×18 px (brazo arriba con martillo) con 1 px de salto (design-system, "Elementos de obra animados"; materiales Obrero: casco, chaleco con franja, piel, pantalón, ojos y martillo). Cuenta su propio tiempo en `update(dt)`. Agregar los materiales Obrero a `SceneColors`. En `BuildingComponent`: los obreros son el último hijo (delante de la `Picture`), presentes de `plotMarked` a `roofAndGlass`; `showStage` los agrega o los quita; `setBounce` no los escala. Tests en `test/game/building/workers_component_test.dart` y `building_component_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 6.1 — `workerPoseAt` da `a` en 0, 0,49, 1,0 y 1,49; `b` en 0,5, 0,99 y 1,5. El componente, con `update(0.5)` sucesivos, alterna lo que dibuja entre pose a y pose b (los bounds de la pose b son más altos).
- 6.1 / 6.2 — tras `showStage`, hay exactamente un `WorkersComponent` hijo de `plotMarked` a `roofAndGlass` y ninguno en `inaugurated` ni con `null`.
- 6.1 (ubicación) — los dos obreros quedan dentro del rombo de la parcela y en su mitad delantera (delante de la huella del edificio).
- 6.5 — las posiciones de los obreros (pie de cada figura) son las mismas en pose a, en pose b y después de 10 s de `update`.
- Orden — los obreros se dibujan después del `StagePictureComponent`.
- Diseño — fill only; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T17 — `reduceMotionProvider` y obreros quietos en la pose a

**Requisitos:** 8.2
**Depende de:** T16

**Descripción:**

Crear `lib/game/motion/reduce_motion_provider.dart` con `ReduceMotion extends Notifier<bool>` (`false` por defecto, `void set(bool value)`) y `reduceMotionProvider = NotifierProvider<ReduceMotion, bool>(ReduceMotion.new)` (design.md, `reduceMotionProvider`). `WorkersComponent` escucha el provider (vía `RiverpodComponentMixin` o recibiendo el valor desde el contenedor; la forma queda en el Decision log): con `true` queda en la pose a sin importar el tiempo; al volver a `false`, retoma la alternancia. Tests en `test/game/motion/reduce_motion_provider_test.dart` (`ProviderContainer.test()`) y en `test/game/building/workers_component_test.dart` (con `pumpCityGame` y un hábito guardado, o el mecanismo que elija la implementación).

**Criterios de aceptación (trazados desde requirements.md):**

- Diseño — `reduceMotionProvider` vale `false` al crearse; `set(true)` lo cambia y notifica una vez.
- 8.2 — con el provider en `true`, los obreros dibujan la pose a en 0,5 s, 1,5 s y 10 s de `update`; con `false`, alternan como en T16.
- Diseño (capas) — `lib/game/motion/` no importa nada de `lib/ui/`; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T18 — `TruckComponent`: camión desde la derecha, por el pasto

**Requisitos:** 2.6, 2.1 (soporte: la caja que se levanta)
**Depende de:** ninguno (recibe números; no usa `sequence_timeline.dart`)

**Descripción:**

Crear `lib/game/building/truck_component.dart`: dibuja el camión volcador (huella de 1 × 0,5 tile, unos 48 × 38 px; materiales Camión: cabina con ventanas de Vidrio, caja, ruedas con llanta) según `truckProgress` (0 = fuera de la parcela por la derecha, 1 = estacionado junto a ella) y `truckBedTilt` (la caja gira hasta 18°) (design.md, `TruckComponent`). Recorre una recta fija calculada desde la parcela: el punto de frenado está junto al lado derecho del rombo, fuera de él, sobre el pasto. Interfaz: `TruckComponent({required Plot plot})` y `void apply(double progress, double bedTilt)`. Agregar los materiales Camión a `SceneColors`. Tests en `test/game/building/truck_component_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.6 — con `progress` 0 la huella del camión queda fuera del rombo de la parcela, a su derecha (x del mundo mayor que la esquina derecha del rombo); con `progress` 1 queda junto a la parcela por su lado derecho, sin pisar el rombo; para `progress` intermedios la posición está sobre la recta entre ambos y avanza en forma monótona.
- 2.6 (salida) — el mismo `progress` da la misma posición a la ida y a la vuelta (se va por donde vino).
- 2.1 (caja) — `apply(1, 18)` rota la caja 18° respecto de la cabina; `apply(1, 0)` la deja en 0.
- Diseño — fill only; usa los colores del material Camión; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T19 — `DustCloudComponent`: polvo con semilla que tapa el alto mayor

**Requisitos:** 2.4
**Depende de:** T2, T12

**Descripción:**

Crear `lib/game/building/dust_cloud_component.dart`: círculos de los cuatro tonos del material Polvo (`#FFF8EE`, `#EBD9BE`, `#DEC297`, `#E6CDA4`), sin contorno, con posiciones y tamaños sacados de `SeededRandom` con semilla fija (design.md, `DustCloudComponent`; design-system, "Nube de polvo"). Interfaz: `DustCloudComponent({required Plot plot, required double coverHeight})` y `void apply(DustPhase phase, double spread, double opacity)`. `rising`: 4 a 6 círculos de Ø 11–19 px junto a las ruedas del camión estacionado; `peak`: círculos de Ø 60–68 px en filas apiladas que tapan la parcela y suben hasta `coverHeight`; `fading`: Ø 70–78 px, sube unos 9 px; `none`: no dibuja. Quien la crea pasa `coverHeight = max(stageTopHeight(from), stageTopHeight(to))` (con `from == null` cuenta 0). Agregar Polvo a `SceneColors`. Tests en `test/game/building/dust_cloud_component_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.4 — en `peak`, la unión de los círculos cubre el rombo de la parcela (las 4 esquinas y el centro quedan dentro de algún círculo) y una columna de puntos sobre el centro desde la base hasta `coverHeight` (cada 8 px) también queda cubierta; probado con `coverHeight = stageTopHeight(inaugurated)` y con `stageTopHeight(structure)`.
- 2.4 (alto mayor) — con `from = upperFloors`, `to = roofAndGlass` y con `from = roofAndGlass`, `to = upperFloors`, el alto cubierto es el de `roofAndGlass` (el mayor).
- Determinismo — dos nubes con los mismos parámetros dibujan los mismos círculos (mismos centros, radios y colores).
- Diseño — en `rising` hay de 4 a 6 círculos de Ø 11–19 px; en `none` no dibuja; los diámetros del pico están en 60–68 px; solo usa los cuatro tonos de Polvo; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T20 — `ConfettiComponent`: piezas que caen 1,5 s y se quitan solas

**Requisitos:** 3.1 (soporte: colores), 3.5, 8.3 (soporte: 12 piezas)
**Depende de:** T12

**Descripción:**

Crear `lib/game/building/confetti_component.dart`: `ConfettiComponent({required Plot plot, required int pieces})` con piezas del material Confeti (`primary.500`, `yellow.300`, `green.700`, `red.700` y `#4F8FB0`) que caen desde arriba del edificio (por encima de `stageTopHeight(inaugurated)`) durante 1,5 s y después el componente se quita solo (`removeFromParent`) (design.md, `ConfettiComponent`). Constantes `confettiPieces = 40` y `reducedConfettiPieces = 12`. Posiciones iniciales con `SeededRandom` para que los tests sean deterministas. Agregar Confeti a `SceneColors`. Tests en `test/game/building/confetti_component_test.dart` montando el componente en un `World` con `game.update(dt)` (como los tests de escena existentes).

**Criterios de aceptación (trazados desde requirements.md):**

- 3.1 — todas las piezas usan solo los cinco colores de Confeti; al empezar, todas están por encima del alto del edificio inaugurado y sobre la parcela.
- 3.1 (caída) — a 0,75 s las piezas están más abajo que al empezar.
- 3.5 — a 1,49 s el componente sigue montado; después de 1,5 s ya no está en el mundo.
- 8.3 (soporte) — con `pieces: 40` dibuja 40 piezas y con `pieces: 12` dibuja 12.
- Diseño — fill only; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T21 — `ConstructionSequence`: avance completo

**Requisitos:** 2.1, 2.2, 2.3, 2.5, 6.3 (soporte: la grúa se va debajo del polvo en 5 → 6), 6.4, 7.3 (soporte: la secuencia quita sus piezas), 9.2 (soporte: el tiempo sale solo de `dt`)
**Depende de:** T2, T15, T16, T18, T19

**Descripción:**

Crear `lib/game/building/construction_sequence.dart` con `ConstructionSequence({required BuildingComponent building, required StageTransition kind, required BuildingStage to, required SequenceStyle style})` (design.md, `ConstructionSequence`). En `onMount` agrega al mundo (hermanos del edificio) un `TruckComponent` (si el tipo y el estilo lo usan) con prioridad `building.priority + 1` y un `DustCloudComponent` con prioridad `+ 2` y `coverHeight = max(stageTopHeight(building.stage), stageTopHeight(to))`. En `update(dt)` suma `t` (solo con `dt`; nunca con el reloj del sistema) y aplica `sequenceFrame(kind, style, t)`: camión (`apply`), polvo (`apply`), `building.setBounce`, `building.setBoomAngle`; en el primer cuadro con `stageSwapped` llama `building.showStage(to)`. Con `done`: deja escala 1 y pluma 0, quita camión y polvo y se quita a sí misma. Esta tarea cubre `advance` (`start` es el mismo cuadro; lo ejercita T26). Tests en `test/game/building/construction_sequence_test.dart` con un `FlameGame` y `game.update(dt)` en pasos de 10 ms.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 — con `advance` de `structure` a `lowerFloors`: tras el primer `update` hay exactamente un `TruckComponent` y un `DustCloudComponent` en el mundo, por encima del edificio en prioridad.
- 2.2 — a 1,09 s acumulados `building.stage == structure`.
- 2.3 — a 1,11 s `building.stage == lowerFloors` y `showStage` se llamó una sola vez en toda la secuencia.
- 2.1 (rebote) — dentro de 1,3–1,9 s la escala de la `Picture` llega a (1,012; 1,05) (±0,001) en algún paso.
- 6.4 — en `foundations → structure` (la grúa aparece con el cambio a 1,1 s) y en `structure → lowerFloors`, la pluma alcanza 12° dentro de 1,3–1,9 s y vuelve a 0.
- 6.3 / 6.4 (paso 5 → 6) — en `upperFloors → roofAndGlass` hay `CraneComponent` a 1,09 s y ninguna desde 1,11 s (se va debajo del polvo); la secuencia llega a `done` sin errores aunque `setBoomAngle` se llame sin grúa.
- 2.5 — después de 1,9 s no hay `TruckComponent`, `DustCloudComponent` ni `ConstructionSequence` en el mundo; la escala es exactamente 1 y la pluma 0.
- 9.2 (soporte) — sin `update` (juego en pausa) la secuencia no avanza: tras `game.pauseEngine()` y esperar, `building.stage` y las piezas no cambian; al reanudar sigue desde el mismo `t`.
- Diseño — `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T22 — `ConstructionSequence`: corrección sin camión

**Requisitos:** 4.1, 4.2, 4.3
**Depende de:** T3, T21

**Descripción:**

Hacer que `ConstructionSequence` con `kind: correction` no cree `TruckComponent` (`truckProgress` siempre `null`) y siga la línea de tiempo de 0,6 s de T3 (design.md, `ConstructionSequence`). Tests en `test/game/building/construction_sequence_test.dart`, grupo `correction`.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.1 — con `correction` de `lowerFloors` a `structure`: a 0,29 s `building.stage == lowerFloors`; a 0,31 s es `structure`; el rebote ocurre después del cambio.
- 4.2 — en ningún paso de 10 ms hay un `TruckComponent` ni un `ConfettiComponent` en el mundo.
- 4.3 — después de 0,6 s no hay `DustCloudComponent` ni `ConstructionSequence` en el mundo, la escala es 1 y `building.stage == structure`.
- Diseño — `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T23 — `ConstructionSequence`: confeti solo en la inauguración

**Requisitos:** 3.1, 3.4, 3.5
**Depende de:** T20, T21

**Descripción:**

En `ConstructionSequence`, con el primer cuadro que marca `confettiStarted`, agregar al mundo un `ConfettiComponent` con prioridad `building.priority + 3` y `pieces: confettiPieces` (`reducedConfettiPieces` con `style: reduced`) (design.md, `ConfettiComponent`). El confeti dura 1,5 s desde 1,3 s (termina a 2,8 s); la secuencia de inauguración sigue montada hasta 2,8 s (`done` de T2), así `finishNow` (T24) siempre lo puede quitar (7.1) y nunca queda confeti suelto (design.md, `ConstructionSequence`). Camión y polvo se quitan igual a 1,9 s. Con `style: reduced` el mismo mecanismo, sin código aparte, da confeti desde 0,15 s y secuencia montada hasta 1,65 s (`done` de T4); lo prueba T28. Tests en `test/game/building/construction_sequence_test.dart`, grupo `inauguration`.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.1 — con `inauguration` de `roofAndGlass` a `inaugurated`: a 1,29 s no hay `ConfettiComponent`; a 1,31 s hay exactamente uno, con 40 piezas; el edificio ya está en `inaugurated`.
- 3.4 — con `advance` (cualquier par) y `start` no aparece nunca un `ConfettiComponent` en pasos de 10 ms hasta 3 s.
- 3.5 — a 2,7 s siguen montados el `ConfettiComponent` y la `ConstructionSequence`; después de 2,8 s no hay ninguno de los dos en el mundo.
- 2.5 (sin regresión) — a 1,9 s ya no hay camión ni polvo aunque el confeti siga cayendo.
- Diseño — `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T24 — `ConstructionSequence.finishNow`

**Requisitos:** 7.1, 7.3
**Depende de:** T22, T23

**Descripción:**

Agregar `void finishNow()` a `ConstructionSequence` (design.md, `ConstructionSequence`): llama `building.showStage(to)` (si todavía no cambió), deja escala 1 y pluma 0, quita camión, polvo y confeti y se quita a sí misma, en el mismo frame. Llamarla dos veces o después de terminada no hace nada. Tests en `test/game/building/construction_sequence_test.dart`, grupo `finishNow`.

**Criterios de aceptación (trazados desde requirements.md):**

- 7.1 — `finishNow()` a 0,5 s de un avance `structure → lowerFloors`: `building.stage == lowerFloors`, escala 1, pluma 0; después del siguiente `update` (para que Flame procese las bajas) no hay `TruckComponent`, `DustCloudComponent` ni `ConstructionSequence`.
- 7.1 (confeti) — `finishNow()` a 1,5 s y a 2,2 s de una inauguración (la segunda, con camión y polvo ya quitados): después del siguiente `update` no queda ningún `ConfettiComponent` ni `ConstructionSequence`.
- 7.1 (corrección) — `finishNow()` a 0,1 s de una corrección deja el estado `to`.
- 7.3 (soporte) — `finishNow()` seguido de una secuencia nueva sobre el mismo edificio deja, tras un `update`, exactamente un `TruckComponent` y un `DustCloudComponent`.
- Diseño — `finishNow()` repetido o tras `done` no lanza ni cambia el estado; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T25 — `HabitSiteComponent`: hábito guardado sin secuencia y cada cambio con su secuencia

**Requisitos:** 1.2, 1.4, 2.1, 3.3, 4.1, 7.2 (saltos)
**Depende de:** T1, T24

**Descripción:**

Cambiar el `ref.listen` de `HabitSiteComponent` para que reaccione a **cada** cambio de `habitStoreProvider` (design.md, `HabitSiteComponent` (modificado)), salvo la creación (`previous == null`), que sigue como hoy hasta T26. Con un hábito guardado al montar, agrega `BuildingComponent(stage: habit.stage)` sin secuencia (como hoy). Ante cada cambio con edificio: `transitionFor(building.stage, habit.stage)`; `null` no hace nada; `jump` llama `showStage` directo; el resto llama `finishNow()` a la secuencia en curso (si hay) y agrega `ConstructionSequence(kind, to: habit.stage, style: SequenceStyle.full)` (el estilo `reduced` llega en T28). Tests en `test/game/plot/habit_site_component_test.dart` con `pumpCityGame`, `initialHabitProvider` con días pasados y `HabitStore.toggleToday()` (con `todayProvider`/`clockProvider` fijados para que hoy no sea un día ya cumplido).

**Criterios de aceptación (trazados desde requirements.md):**

- 1.2 / 3.3 — con un hábito guardado con N días (probado con 0, 3 y 7): el edificio aparece en el estado N y no hay `ConstructionSequence`, `TruckComponent`, `DustCloudComponent` ni `ConfettiComponent` en el mundo, ni después de 3 s de `update`.
- 2.1 — con 3 días guardados, `toggleToday()` crea una `ConstructionSequence` de `advance` hacia `lowerFloors`; tras 1,9 s el edificio está en `lowerFloors` y no hay secuencia.
- 4.1 — tras lo anterior, `toggleToday()` otra vez (destildar) crea una corrección; tras 0,6 s el edificio está en `structure` y nunca apareció un camión.
- 1.4 — publicar en el store un hábito **nuevo** (otra instancia, así Riverpod notifica) con los mismos días cumplidos no crea secuencia ni llama `showStage`; y avanzar `todayProvider` al día siguiente (con `clockProvider` falso) tampoco.
- 7.2 (salto) — publicar un hábito con 2 días más (con `state =` directo en el test) cambia el estado al instante, sin secuencia.
- Diseño — fuera de una secuencia, `building.stage == habit.stage` en todos los casos; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T26 — `HabitSiteComponent`: inicio de obra al crear el hábito

**Requisitos:** 5.1, 5.2, 5.3
**Depende de:** T25

**Descripción:**

En la creación (`previous == null && habit != null`), `HabitSiteComponent` primero limpia la parcela y centra la cámara (como hoy), después agrega `BuildingComponent(plot: habit.plot)` **sin estado** y arranca `ConstructionSequence(start, to: plotMarked, style: full)` (design.md, `HabitSiteComponent`). Actualizar los tests que hoy esperan `plotMarked` justo después de crear: `expectOneBuildingOnPlot` en `test/game/plot/habit_site_component_test.dart` y los de `test/ui/city_app_test.dart` (~línea 424, "creating the habit shows building and badge"), que pasan a avanzar 1,9 s antes de comprobar el estado (el de la línea ~454 es hábito guardado y no cambia).

**Criterios de aceptación (trazados desde requirements.md):**

- 5.1 — tras crear el hábito: los árboles de la parcela ya no están, la cámara está centrada en la parcela (tests existentes 6.5 y 6.6 siguen pasando), hay un `BuildingComponent` y una `ConstructionSequence` de tipo `start`, y aparece un `TruckComponent`.
- 5.2 — a 1,09 s de la creación `building.stage == null` y el edificio no dibuja nada.
- 5.3 — después de 1,9 s `building.stage == plotMarked`, no hay secuencia, camión ni polvo, y no salió confeti.
- Sin regresiones — un guardado que falla al crear no agrega edificio ni secuencia (test existente); el badge sigue apareciendo al crear (`city_app_test.dart`); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T27 — `HabitSiteComponent`: toques encimados, guardado fallido y confeti repetido

**Requisitos:** 3.2, 7.1, 7.2, 7.3, 7.4
**Depende de:** T26

**Descripción:**

Tests de integración en `test/game/plot/habit_site_component_test.dart`, grupo `interruptions`, sobre el comportamiento armado en T24–T26 (design.md, Manejo de errores y Flujo de datos, "Falla el guardado"). Si alguno falla, el arreglo va en `HabitSiteComponent` (guardar la secuencia en curso, llamar `finishNow` antes de agregar la nueva). Usa `FakeHabitRepository.failNext` y `pending` para el guardado que falla.

**Criterios de aceptación (trazados desde requirements.md):**

- 7.1 — con 3 días, tildar y, a 0,5 s, destildar: la secuencia de avance termina al instante (el edificio pasa por `lowerFloors`) y arranca una corrección; en ese momento no hay camión.
- 7.3 — tildar, destildar y tildar con 0,2 s entre toques: en ningún paso de 10 ms hay más de un `TruckComponent`, más de un `DustCloudComponent` ni más de una `ConstructionSequence`.
- 7.2 — después de cualquiera de las series anteriores y de que terminen las secuencias, `building.stage == habit.stage`.
- 7.4 — con 3 días y `failNext`, tildar: el store publica 4 días (avance) y al fallar el guardado vuelve a 3; el edificio termina en `structure` tras una corrección, y no queda camión ni polvo.
- 3.2 — con 6 días pasados: tildar (inauguración, confeti); esperar 3 s; destildar (corrección, sin confeti); esperar 1 s; tildar otra vez: aparece de nuevo un `ConfettiComponent`.
- Diseño — `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T28 — `HabitSiteComponent`: secuencia `reduced` con "reducir movimiento"

**Requisitos:** 8.1, 8.3, 3.5 (la inauguración reducida dura 1,65 s)
**Depende de:** T4, T17, T27

**Descripción:**

`HabitSiteComponent` lee `reduceMotionProvider` al arrancar cada secuencia y pasa `SequenceStyle.reduced` o `full` (design.md, `reduceMotionProvider` y `ReduceMotionSync`). Una secuencia ya en curso no cambia de estilo si el provider cambia a mitad. Tests en `test/game/plot/habit_site_component_test.dart`, grupo `reduce motion`, fijando el provider con `containerOf(tester).read(reduceMotionProvider.notifier).set(true)`.

**Criterios de aceptación (trazados desde requirements.md):**

- 8.1 — con el provider en `true` y 3 días, tildar: nunca aparece un `TruckComponent`, la escala del edificio es siempre 1, la pluma queda en 0, y a 0,3 s el edificio está en `lowerFloors` sin secuencia ni polvo. Destildar: lo mismo en 0,3 s hacia `structure`. Crear el hábito: inicio en 0,3 s sin camión.
- 8.3 — con el provider en `true` y 6 días, tildar: a 0,14 s no hay `ConfettiComponent` y a 0,16 s hay exactamente uno, de 12 piezas; nunca aparece un `TruckComponent`.
- 8.3 / 3.5 (duración reducida) — en esa inauguración, a 1,6 s siguen montados el `ConfettiComponent` y la `ConstructionSequence`; después de 1,65 s no hay ninguno de los dos y el edificio está en `inaugurated`.
- 8.1 (sin regresión) — con el provider en `false`, tildar sigue mostrando el camión.
- Diseño — `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T29 — `ReduceMotionSync` en `CityApp`

**Requisitos:** 8.1, 8.2 (soporte: el dato llega del sistema)
**Depende de:** T17

**Descripción:**

Crear `lib/ui/reduce_motion_sync.dart`: `ReduceMotionSync`, `ConsumerStatefulWidget` sin dibujo propio que envuelve a su hijo y en `didChangeDependencies` publica `MediaQuery.disableAnimationsOf(context)` en `reduceMotionProvider` (design.md, `ReduceMotionSync`). En `CityApp`, envolver el `RiverpodAwareGameWidget` (dentro del `MaterialApp`, para tener `MediaQuery`). Tests en `test/ui/reduce_motion_sync_test.dart` (con `MediaQuery(data: MediaQueryData(disableAnimations: ...))` y `ProviderScope`) y uno en `test/ui/city_app_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 8.1 / 8.2 (soporte) — con `disableAnimations: true` el provider vale `true` después del primer `pump`; al cambiar el `MediaQuery` a `false` y volver a `pump`, vale `false`.
- Diseño — `ReduceMotionSync` no agrega nada visible (su hijo se dibuja igual, sin widgets de dibujo propios); en `CityApp` con `tester.platformDispatcher.accessibilityFeaturesTestValue` con `disableAnimations` activo, el provider vale `true`.
- Diseño (capas) — `lib/game/` no importa `reduce_motion_sync.dart`; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

**Outcome:**

## T30 — Verificación manual en el A55

**Requisitos:** 9.1, 9.2 (y, en el dispositivo, lo que los tests no ven: 1.1, 1.2, 2.1–2.6, 3.1–3.3, 4.1, 5.1, 6.1–6.4, 7.1, 7.4, 8.1–8.3)
**Depende de:** T1–T29

**Descripción:**

Tarea sin test automático (requirements.md, Requirement 9; design.md, Estrategia de testing, "Manual en el A55"). Cubre lo que los tests no pueden medir: el aspecto de los 8 estados y de cada secuencia en el teléfono real, los 60 fps, el segundo plano real de Android y "Quitar animaciones" del sistema. Los pasos los hace el usuario; quien ejecuta la tarea los guía de a uno, anota la respuesta de cada paso en el Decision log y resume en el Outcome.

Antes de empezar:

- **Hábito precargado con fechas pasadas (cambio temporal, sin commitear).** En `lib/main.dart`, una constante `const _preloadDays = -1;` y, si es `>= 0` y hay hábito guardado, reemplazar el `initialHabitProvider` por `Habit.restore(...)` del hábito guardado con `_preloadDays` fechas: de ayer hacia atrás (`CalendarDate.fromLocal(DateTime.now())` menos 1, 2, …). Cambiar el valor y hacer hot restart (`R`) para abrir con N días. Se deshace al final con `git checkout -- lib/main.dart`.
- **La prueba ensucia el hábito.** Se empieza y se termina con los datos de la app borrados (Ajustes → Aplicaciones → Ciudad de Hábitos → Almacenamiento → Borrar datos, o `adb shell pm clear com.ciudaddehabitos.ciudad_de_habitos`); si el usuario tiene un hábito real, lo anota para volver a crearlo.
- "Quitar animaciones" en One UI: Ajustes → Accesibilidad → Mejoras de visibilidad → Quitar animaciones. Anotar cómo está antes de empezar.

1. **Inicio de obra (5.1–5.3, 2.6, 6.1).** Borrar los datos, `flutter run --profile`, crear un hábito. Se retiran los árboles, la cámara se centra, el camión entra por la derecha sobre el pasto, el polvo tapa la parcela, aparece la parcela marcada debajo del polvo, rebota y el camión se va. Los obreros alternan pose cada medio segundo sin moverse de lugar.
2. **Avance y corrección (2.1–2.5, 4.1).** Tildar: avance 0 → 1 (excavación). Destildar: corrección corta, sin camión, vuelve a la parcela marcada. Tildar de nuevo.
3. **Los 8 estados al abrir (1.1, 1.2, 6.2, 6.3).** Con el cambio temporal, abrir con 0 a 7 días (hot restart por cada valor): cada estado aparece directamente, sin camión, polvo, rebote ni confeti; grúa solo en 3, 4 y 5; sin obreros en 7; ningún estado se corta arriba ni se sale de la parcela; árboles delante y detrás se ordenan bien.
4. **Avance en cada estado (2.1, 2.4, 6.4).** Con 1 a 5 días precargados, tildar en cada uno: el polvo del pico tapa todo el edificio (también al pasar a los estados altos); con grúa, la pluma gira y vuelve al disiparse el polvo.
5. **Inauguración y fps (3.1, 3.2, 9.1).** Con `showPerfOverlay = true` en `lib/ui/city_app.dart` (cambio temporal) y 6 días precargados, tildar: inauguración con confeti al disiparse el polvo; las barras del overlay de la UI y del raster quedan bajo la línea de 16 ms durante toda la secuencia. Destildar y volver a tildar: el confeti sale de nuevo.
6. **Inaugurado al reabrir (3.3).** Con 7 días guardados (del paso 5) y `_preloadDays = -1`, cerrar la app del todo y abrirla: el edificio inaugurado aparece sin confeti.
7. **Toques rápidos y guardado fallido (7.1, 7.4).** Con 3 días, tocar la casilla varias veces seguidas: nunca hay dos camiones ni dos nubes, y al final el edificio coincide con la casilla. Con el `throw const HabitStorageException('manual test');` temporal en `save` (como en habit-checkbox T16), tildar: avance cortado y corrección, termina en el estado anterior con el aviso de error. Deshacer el `throw`.
8. **Segundo plano (9.2).** Tildar y, en medio del polvo, apretar Inicio; volver desde recientes: la secuencia sigue desde donde quedó y termina en el estado correcto. Repetir apagando la pantalla con el botón lateral.
9. **Quitar animaciones (8.1–8.3).** Activar "Quitar animaciones", volver a la app: los obreros quedan quietos en la pose a; tildar y destildar: fundido de polvo corto, sin camión, sin rebote ni giro de grúa. Con 6 días, tildar: confeti con pocas piezas (unas 12). Desactivar y comprobar que vuelve el camión.
10. **Cierre.** Deshacer los cambios temporales (`git checkout -- lib/main.dart lib/ui/city_app.dart lib/data/shared_prefs_habit_repository.dart`), dejar "Quitar animaciones" como estaba, borrar los datos de la app y volver a crear el hábito real si lo había. `git status` sin cambios en `lib/`, `test/` ni `android/`. `flutter analyze && flutter test`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 / 1.2 / 6.2 / 6.3 — en el paso 3 el usuario confirma los 8 estados abiertos sin secuencia, con grúa y obreros donde corresponde y sin cortes.
- 2.1–2.6 / 5.1–5.3 / 6.1 / 6.4 — en los pasos 1, 2 y 4 el usuario confirma el orden camión → polvo → cambio → rebote → salida, el camión por la derecha sobre el pasto, el polvo tapando todo el alto y la pluma girando.
- 3.1 / 3.2 / 3.3 — confeti al inaugurar y al re-tildar el mismo día (paso 5), sin confeti al reabrir (paso 6).
- 9.1 — en el paso 5, 60 fps (barras bajo 16 ms) durante toda la inauguración en `--profile`.
- 7.1 / 7.4 — en el paso 7, como máximo un camión y una nube, y el estado final correcto también con el guardado fallido.
- 9.2 — en el paso 8, la secuencia retoma y termina bien tras segundo plano y tras apagar la pantalla.
- 8.1 / 8.2 / 8.3 — en el paso 9, la versión reducida completa y la vuelta a la normal al desactivar.
- Cierre — `flutter analyze && flutter test` pasa; no quedan cambios en `lib/`, `test/` ni `android/`; ajustes del A55 y datos como estaban.

**Decision log:**

**Outcome:**
