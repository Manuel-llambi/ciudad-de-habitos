# Tareas — Estados 1 a 7 del edificio y animación de avance

**Estado:** Aprobado (2026-12-21): T31–T37 nuevas y T28 / T30 ajustadas por el cambio "camión desde el borde del mapa" (requirements y design modificados el 2026-12-21). T1–T26 aprobadas (2026-12-17) y hechas.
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

**Cambio del 2026-12-21 (camión desde el borde del mapa).** requirements 2.1–2.10, 3.1, 3.5 y design.md (`truckRouteFor`, `sequenceFrame` con `travel: V`, `TruckComponent` y prioridades, `ConstructionSequence`) cambiaron después de T1–T26. Punto de partida del código para T31–T37 (tras T26 y T28; T28 solo cambia el estilo que `HabitSiteComponent` pasa a `ConstructionSequence`):

- `sequence_timeline.dart`: `sequenceLength(kind, style)` y `sequenceFrame(kind, style, t)` sin `travel`, con la línea de tiempo fija de T2 (camión 0–0,9 s, cambio a 1,1 s, fin a 1,9 s; inauguración 2,8 s).
- `truck_component.dart`: `truckStartUV = (2.3, −0.9)`, `truckParkedUV = (2.3, 0.55)`, `truckUVAt`, una sola vista (`paintTruckBody` / `paintTruckBed`, `truckBedHinge`) y `TruckComponent({required Plot plot})`; no fija su prioridad. `dust_cloud_component.dart` usa `truckParkedUV` para el polvo de las ruedas.
- `construction_sequence.dart`: agrega camión, polvo y confeti con `building.priority + 1`, `+ 2` y `+ 3` (`_bring`); llama `sequenceFrame(kind, style, t)` en `onMount` y en `update`.
- `habit_site_component.dart` (`lib/game/plot/`) no llama a `sequenceFrame` ni a `sequenceLength`: la firma nueva no lo toca.
- Tests atados a los tiempos y prioridades viejos: `sequence_timeline_test.dart` (grupo `full advance`), `truck_component_test.dart` (grupo `path` y la posición del componente), `construction_sequence_test.dart` (con `Plot(7, 7)`: V = 7,05 / 3 ≈ 2,35 s), `habit_site_component_test.dart` (con `Plot(12, 3)`: borde sureste, V = 2,05 / 3 ≈ 0,68 s) y `test/ui/city_app_test.dart` (el bucle del inicio, con `Plot(4, 7)`: borde noroeste, V = 4,05 / 3 = 1,35 s). Cada tarea nueva ajusta los que su cambio rompe.

**Orden de ejecución:** T28 → T31 → T32 → T33 → T34 → T37 → T35 → T36 → T29 → T30. Los IDs nuevos van al final para no renumerar (por eso T37 va antes que T35). T28 va primero (decisión del usuario, 2026-12-21) con la línea de tiempo actual; T32 retemporiza su test de `full` junto con el resto. T29 no depende de nada de T31–T37 ni ellas de T29; queda al final, antes de la verificación manual T30, para no intercalar trabajo de `lib/ui/` en la serie del camión.

**Polvo que sigue al camión (resuelto el 2026-12-21):** el hueco que dejó la primera pasada (el polvo de las ruedas anclado a `truckParkedUV`, el estacionamiento del noreste, y la nube del pico sin cubrir la forma del camión estacionado) lo resolvió el usuario: el polvo sigue al camión (design.md, `DustCloudComponent`, y design-system, "Nube de polvo"). Lo implementa T37; `truckParkedUV` se queda hasta esa tarea, que lo borra.

| ID | Tarea | Requisitos | Estado |
|----|-------|------------|--------|
| T1 | `transitionFor`: clasificación de cada cambio de estado | 1.4, 2.1, 3.1, 3.4, 4.1, 5.1, 7.4 (soporte) | [x] Hecha |
| T2 | `sequenceFrame` `full`: avance, inicio e inauguración | 2.1, 2.2, 2.3, 2.5, 3.1, 3.4, 3.5 (soporte), 5.2, 5.3, 6.4 (soporte) | [x] Hecha |
| T3 | `sequenceFrame` `full`: corrección | 4.1, 4.2, 4.3 (soporte) | [x] Hecha |
| T4 | `sequenceFrame` `reduced`: fundido de 0,3 s e inauguración de 1,65 s | 8.1, 8.3, 3.5 (soporte), 3.4 (soporte) | [x] Hecha |
| T5 | `paintPlotMarked` a `stages/`, `stage_shapes.dart`, `paintStage` y `stageTopHeight` | 1.1, 1.3 | [x] Hecha |
| T6 | Estado 1: `paintExcavation` | 1.1, 1.3 | [x] Hecha |
| T7 | Estado 2: `paintFoundations` | 1.1, 1.3 | [x] Hecha |
| T8 | Estado 3: `paintStructure` | 1.1, 1.3 | [x] Hecha |
| T9 | Estado 4: `paintLowerFloors` | 1.1, 1.3 | [x] Hecha |
| T10 | Estado 5: `paintUpperFloors` | 1.1, 1.3 | [x] Hecha |
| T11 | Estado 6: `paintRoofAndGlass` | 1.1, 1.3 | [x] Hecha |
| T12 | Estado 7: `paintInaugurated` | 1.1, 1.3 | [x] Hecha |
| T13 | `BuildingComponent` contenedor: `StagePictureComponent` y `showStage` | 1.1, 1.3, 1.5, 2.3 (soporte), 5.2 (soporte) | [x] Hecha |
| T14 | `BuildingComponent.setBounce`: escala desde la base | 2.1, 2.5 (soporte) | [x] Hecha |
| T15 | `CraneComponent`: grúa en `structure`, `lowerFloors` y `upperFloors`, `setBoomAngle` y tokens de Grúa | 6.3, 6.4 (soporte), 1.3 | [x] Hecha |
| T16 | `WorkersComponent`: obreros en los estados 0 a 6 con pose a / b | 6.1, 6.2, 6.5, 1.3 (soporte) | [x] Hecha |
| T17 | `reduceMotionProvider` y obreros quietos en la pose a | 8.2 | [x] Hecha |
| T18 | `TruckComponent`: camión desde la derecha, por el pasto | 2.6, 2.1 (soporte: caja) | [x] Hecha |
| T19 | `DustCloudComponent`: polvo con semilla que tapa la parcela, el alto mayor y la grúa | 2.4, 6.3 (soporte), 2.1 (soporte: inicio junto a las ruedas) | [x] Hecha |
| T20 | `ConfettiComponent`: piezas que caen 1,5 s y se quitan solas | 3.1 (soporte), 3.5 (soporte), 8.3 (soporte) | [x] Hecha |
| T21 | `ConstructionSequence`: avance completo | 2.1, 2.2, 2.3, 2.5, 6.3 (soporte), 6.4, 7.3 (soporte), 9.2 (soporte) | [x] Hecha |
| T22 | `ConstructionSequence`: corrección sin camión | 4.1, 4.2, 4.3 | [x] Hecha |
| T23 | `ConstructionSequence`: confeti solo en la inauguración | 3.1, 3.4, 3.5, 2.5 (soporte), 8.3 (soporte) | [x] Hecha |
| T24 | `ConstructionSequence.finishNow` | 7.1, 7.3 | [x] Hecha |
| T25 | `HabitSiteComponent`: hábito guardado sin secuencia y cada cambio con su secuencia | 1.2, 1.4, 2.1, 3.3, 4.1, 7.1, 7.2, 3.2 / 7.3 / 7.4 (regresión) | [x] Hecha |
| T26 | `HabitSiteComponent`: inicio de obra al crear el hábito | 5.1, 5.2, 5.3, 3.4 (soporte) | [x] Hecha |
| T27 | Eliminada: fusionada en T25 (sus casos no tenían fase roja propia) | — | Eliminada |
| T28 | `HabitSiteComponent`: secuencia `reduced` con "reducir movimiento" (antes de T31–T37) | 8.1, 8.3, 3.5 (reducida) | [x] Hecha |
| T29 | `ReduceMotionSync` en `CityApp` (después de T31–T37) | 8.1, 8.2, 8.3 (soporte) | [x] Hecha |
| T30 | Verificación manual en el A55 | 9.1, 9.2 (en el dispositivo: 1.1, 1.2, 1.5, 2.1–2.10, 3.1–3.3, 3.5, 4.1, 4.2, 5.1–5.3, 6.1–6.4, 7.1, 7.3, 7.4, 8.1–8.3) | [x] Hecha |
| T31 | `truckRouteFor`: borde más cercano, carril, aparición, vista y tiempo de viaje | 2.6, 2.7, 2.8, 2.9 (soporte: `view` y `mirrored`), 2.1 (soporte: V) | [x] Hecha |
| T32 | `sequenceFrame` / `sequenceLength` con `travel: V` y `ConstructionSequence` con su ruta | 2.1, 2.2, 2.3, 2.5, 2.7 (soporte: entra y vuelve marcha atrás), 3.1, 3.5, 5.2, 5.3, 6.4 (soporte), 7.1 (regresión) | [x] Hecha |
| T33 | Vista de atrás del camión: `paintTruckBackBody` y `paintTruckBackBed` | 2.9, 2.1 (soporte: la caja) | [x] Hecha |
| T34 | `TruckComponent` con `TruckRoute`: recorrido desde el borde, vista y espejo | 2.6, 2.7, 2.8, 2.9, 2.1 (soporte: la caja en las dos vistas) | [x] Hecha |
| T35 | Prioridades del polvo y el confeti sobre el camión estacionado | 2.4, 3.1 (soporte: el confeti delante) | [x] Hecha |
| T36 | Profundidad del camión en su recorrido | 2.10, 2.7 (soporte: el edificio tapa al camión del carril de atrás), 2.4 (el polvo sobre el camión estacionado) | [x] Hecha |
| T37 | `DustCloudComponent` con `TruckRoute`: polvo de las ruedas y nube del pico sobre el camión estacionado | 2.4, 2.1 (soporte: el polvo nace junto a las ruedas, donde sea que estacione) | [x] Hecha |

### Cobertura de requisitos

| Criterio | Tarea |
|----------|-------|
| 1.1 | T5–T12 (cada estado con su dibujo), T13 (`showStage` dibuja el estado pedido), T30 (los 8 estados en el teléfono) |
| 1.2 | T25 (hábito guardado: edificio en su estado, sin secuencia, camión, polvo ni confeti), T30 |
| 1.3 | T5–T12 (`stageTopHeight <= 136` y todo el dibujo dentro del encuadre, anclado en el centro del rombo), T13 (misma posición para cualquier estado), T15 (la grúa tampoco supera 136), T16 (soporte: los obreros tampoco) |
| 1.4 | T1 (mismo estado → `null`), T25 (un hábito nuevo con los mismos días no crea secuencia ni cambia el edificio, tampoco con una secuencia en curso, que sigue sin cortarse) |
| 1.5 | T13 (la prioridad del contenedor no cambia con el estado; árbol delante y detrás), T30 (cada estado con árboles delante y detrás en el teléfono) |
| 2.1 | T1, T2, T14, T18 (soporte: caja), T19 (soporte: polvo junto a las ruedas), T21, T25, T31 (soporte: V), T32 (la secuencia con el viaje V), T33 (soporte: caja de la vista de atrás), T34 (soporte: caja en las dos vistas), T37 (soporte: el polvo de las ruedas nace junto al camión en `route.parkedUV`), T30 |
| 2.2 | T2 y T21 (con los tiempos viejos), T32 (`stageSwapped` falso a V + 0,59 s; en la escena el edificio sigue en N a V + 0,59 s), T30 |
| 2.3 | T2, T13 (soporte), T21, T32 (N+1 desde V + 0,6 s, en la línea de tiempo y en la escena), T30 |
| 2.4 | T19 (`dustCoverHeight` es el `max` calculado de los dos altos y el pico cubre la parcela y ese alto en cada par de la secuencia), T35 (el polvo en `top + 1`, sobre el camión estacionado en cualquier carril), T36 (con el camión tomando su profundidad, el polvo sigue encima durante el pico), T37 (la nube del pico cubre lo dibujado del camión estacionado en cada lugar donde puede estacionar, con la caja abajo y levantada; corrección y `reduced` sin cambios), T30 |
| 2.5 | T2 y T21 (con los tiempos viejos), T14, T23, T32 (`done` en `max(2V + 0,8; V + 1,4)`; en la escena, sin camión ni polvo y escala 1 al terminar, también con el camión llegando tarde a su borde), T30 |
| 2.6 | T18 (recorrido viejo, reemplazado), T31 (borde más cercano y orden de empate), T34 (el camión sale de `spawnUV` de su ruta), T30 |
| 2.7 | T31 (carril de adelante o de atrás, nunca sobre la parcela, sobre el pasto; siete lugares de estacionamiento alcanzables), T32 (soporte: ida, estacionado y vuelta marcha atrás en la línea de tiempo), T34 (línea recta, misma posición a la ida y a la vuelta), T36 (soporte: el edificio tapa al camión del carril de atrás), T30 |
| 2.8 | T31 (`spawnUV` con la huella entera dentro del mapa y apoyada en el borde), T34 (el camión nace y termina en `spawnUV`), T30 |
| 2.9 | T31 (soporte: `view` y `mirrored` por borde), T33 (dibujo de la vista de atrás), T34 (vista y espejo en la escena), T30 |
| 2.10 | T36 (`priority = depthPriority` de su huella en cada `apply`; un árbol pasa de taparlo a quedar debajo cuando el camión avanza; en la secuencia, detrás del edificio al salir y delante estacionado en el carril de adelante), T30 |
| 3.1 | T2 (con los tiempos viejos), T20 (soporte: colores de Confeti y caída desde arriba del edificio), T23, T32 (`confettiStarted` desde V + 0,8 s solo en `inauguration`), T35 (soporte: el confeti en `top + 2`), T30 |
| 3.2 | T25 (regresión: 7 → 6 → 7 el mismo día, confeti de nuevo), T30 |
| 3.3 | T25 (hábito guardado con 7 días: sin confeti), T30 |
| 3.4 | T1 (solo `roofAndGlass → inaugurated` es `inauguration`), T2 (`confettiStarted` siempre falso en `advance` y `start`), T4 (soporte: tampoco con `reduced`), T23, T26 (soporte: el inicio en la escena) |
| 3.5 | T2 (con los tiempos viejos), T4 (soporte: `done` de la inauguración reducida a 1,65 s), T20 (se quita a los 1,5 s), T23 (con `reduced`, hasta 1,65 s), T32 (`done` de la inauguración en `max(2V + 0,8; V + 2,3)`; en la escena, montada hasta que terminan el confeti y el viaje de vuelta), T28 (con `reduced` desde el provider, montada hasta 1,65 s), T30 |
| 4.1 | T1, T3, T22 (en la escena: cambio a 0,3 s y rebote después), T25, T30 |
| 4.2 | T3 (`truckProgress` siempre `null`, sin confeti), T22 (nunca se crea un `TruckComponent` ni un `ConfettiComponent`), T30 |
| 4.3 | T3 (`done` a 0,6 s), T22 (a 0,6 s no queda polvo ni secuencia y el edificio está en N−1) |
| 5.1 | T1 (`null → plotMarked` es `start`), T26, T30 |
| 5.2 | T2 (soporte: mismo cuadro que el avance), T13 (soporte: contenedor sin estado no dibuja), T26, T32 (el inicio, retemporizado con V), T30 |
| 5.3 | T2, T26, T32, T30 |
| 6.1 | T16, T30 |
| 6.2 | T16, T30 |
| 6.3 | T15, T19 (soporte: el pico tapa la grúa cuando `from` o `to` la tienen), T21 (soporte: en 5→6 la grúa se va con el cambio, debajo del polvo), T30 |
| 6.4 | T2 (soporte: `boomAngle` en 1,3–1,9 s; T32 lo corre a V + 0,8 → V + 1,4), T15 (soporte: `setBoomAngle` rota la pluma; sin grúa no hace nada), T21 (la pluma gira en 2→3 y 3→4; en 5→6 la grúa ya no está cuando llega el giro), T30 |
| 6.5 | T16 (posiciones iguales en ambas poses y a lo largo del tiempo) |
| 7.1 | T24, T25 (en la escena: destildar a 0,5 s termina el avance al instante y arranca la corrección, sin camión), T32 (regresión: `finishNow` con el camión a mitad del viaje de ida y de vuelta), T30 |
| 7.2 | T25 (saltos hacia arriba y abajo con `showStage` directo, también con una secuencia en curso; toque encimado, tres toques seguidos y guardado fallido terminan en `habit.stage`) |
| 7.3 | T21 (soporte: la secuencia quita sus piezas), T24, T25 (regresión: tres toques seguidos, como máximo un camión, una nube y una secuencia en cada paso), T30 |
| 7.4 | T1 (soporte), T25 (regresión: guardado que falla antes del primer `update` y con el avance en curso), T30 |
| 8.1 | T4, T28, T29 (soporte), T30 |
| 8.2 | T17, T29 (soporte), T30 |
| 8.3 | T4 (soporte: confeti reducido desde 0,15 s), T20 (soporte: 12 piezas), T23 (soporte: `reduced` agrega el confeti de 12 piezas), T28, T29 (soporte), T30 |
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

- 2026-12-18 — La tabla esperada se escribe como matriz 9×9 de constantes de una letra (`n`, `s`, `a`, `i`, `c`, `j`) para que cada fila se lea contra el diseño sin recalcular la regla.
- 2026-12-18 — `transitionFor` solo importa `domain/building_stage.dart`: queda Dart puro aunque viva en `lib/game/`.

**Outcome:**

Hecha. `lib/game/building/stage_transition.dart` con `StageTransition` y `transitionFor`; 5 tests en `test/game/building/stage_transition_test.dart` (tabla completa de 81 pares más los casos puntuales). `flutter analyze` sin issues; 484 tests pasan.

## T2 — `sequenceFrame` `full`: avance, inicio e inauguración

**Requisitos:** 2.1, 2.2, 2.3, 2.5, 3.1, 3.4, 3.5 (soporte: la inauguración dura 2,8 s), 5.2, 5.3, 6.4 (soporte: ángulo de la pluma)
**Depende de:** T1

**Descripción:**

Crear `lib/game/building/sequence_timeline.dart` (Dart puro) con `enum SequenceStyle { full, reduced }`, `enum DustPhase { none, rising, peak, fading }`, la clase inmutable `SequenceFrame` con los campos de design.md (`truckProgress`, `truckBedTilt`, `dustPhase`, `dustSpread`, `dustOpacity`, `stageSwapped`, `bounceY`, `bounceX`, `boomAngle`, `confettiStarted`, `done`) e igualdad por valor (`operator ==` y `hashCode` sobre todos los campos; los criterios "el cuadro es el mismo" de T2–T4 comparan cuadros con `==`), `Duration sequenceLength(StageTransition kind, SequenceStyle style)` y `SequenceFrame sequenceFrame(StageTransition kind, SequenceStyle style, double t)` (`t` en segundos). Esta tarea implementa solo `style: full` para `advance`, `start` e `inauguration`, que comparten la línea de tiempo de 1,9 s de "Secuencias de cambio de estado" (`context/design-system.md`): 0–0,5 s el camión llega (`truckProgress` 0 → 1); 0,5–0,9 s frena, levanta la caja (`truckBedTilt` 0 → 18) y nace el polvo (`rising`, opacidad 0,95); 0,9–1,3 s `peak` (opacidad 0,94), con `stageSwapped` desde 1,1 s; 1,3–1,9 s `fading` (opacidad 0,32 → 0), rebote (`bounceY` hasta 1,05 y `bounceX` hasta 1,012, volviendo a 1), `boomAngle` 0 → 12 → 0 y el camión se va (`truckProgress` 1 → 0); desde 1,9 s todo queda en reposo (`truckProgress == null`, `dustPhase == none`, escalas 1, pluma 0) y `done` es verdadero en `advance` y `start`. `confettiStarted` es verdadero desde 1,3 s solo en `inauguration`, que dura 2,8 s (design.md, `sequenceFrame`: 1,3 s + 1,5 s de confeti): entre 1,9 s y 2,8 s el cuadro está en reposo con `confettiStarted` verdadero y `done` falso, y `done` llega a 2,8 s. `boomAngle` no depende de los estados: la línea de tiempo siempre da el giro y el filtro queda fuera de esta función: `ConstructionSequence` pasa `boomAngle` tal cual (T21) y `setBoomAngle` no hace nada sin grúa (T15); como el cambio de estado (1,1 s) llega antes del giro, en `upperFloors → roofAndGlass` la grúa ya se fue con `showStage` cuando empieza a girar. Para `correction`, `jump` y `reduced` la función puede lanzar `UnimplementedError` hasta T3/T4. Tests en `test/game/building/sequence_timeline_test.dart`, grupo `full advance`.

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

- 2026-12-18 — Camión al llegar: `easeOutCubic` de 0 a 1 en 0–0,9 s (arranca rápido y frena hasta estacionar). Al irse: `1 − p²` en 1,3–1,9 s (acelera al salir).
- 2026-12-18 — Caja: lineal 0 → 18° en 0,5–0,9 s, fija en 18° hasta 1,3 s y lineal 18° → 0 al irse.
- 2026-12-18 — Polvo: `dustSpread` es el avance lineal dentro de cada fase; en `fading` la opacidad baja lineal de 0,32 a 0.
- 2026-12-18 — Rebote y pluma: media onda `sin(π·p)` en 1,3–1,9 s (pico a 1,6 s: alto ×1,05, ancho ×1,012, pluma 12°), así empiezan y terminan en reposo sin saltos.
- 2026-12-18 — `SequenceFrame` tiene `toString` para que los fallos de los tests muestren el cuadro completo.

**Outcome:**

Hecha. `lib/game/building/sequence_timeline.dart` con `SequenceStyle`, `DustPhase`, `SequenceFrame` (igualdad por valor), `sequenceLength` y `sequenceFrame` para `full` en `advance`, `start` e `inauguration` (`correction`, `jump` y `reduced` lanzan `UnimplementedError` hasta T3/T4). 11 tests en el grupo `full advance` de `test/game/building/sequence_timeline_test.dart`. `flutter analyze` sin issues; 495 tests pasan.

## T3 — `sequenceFrame` `full`: corrección

**Requisitos:** 4.1, 4.2, 4.3 (los tres como soporte: la línea de tiempo que consume `ConstructionSequence`; el comportamiento en la escena lo verifica T22)
**Depende de:** T2

**Descripción:**

Completar `sequenceFrame` y `sequenceLength` para `correction` con `style: full` (design.md, `sequenceFrame`; design-system, "Secuencias de cambio de estado", fila Corrección): 0,6 s sin camión. La corrección no usa `rising` (en `DustCloudComponent` son los círculos junto a las ruedas del camión estacionado, T19, y acá no hay camión; mismo criterio que el fundido reducido de T4): el polvo nace en 0 s ya como `peak` y "crece hasta el pico" con `dustSpread` creciente dentro de `peak` hasta el cambio de estado a 0,3 s (`stageSwapped` desde 0,3 s, debajo de la nube que tapa la parcela); después de 0,3 s el polvo se disipa (`fading`) mientras el edificio rebota con las mismas escalas máximas que el avance (alto ×1,05, ancho ×1,012); sin giro de pluma (la fila Corrección no lo nombra y el giro es solo del avance, design.md); `done` a 0,6 s y reposo desde ahí. Las curvas de `dustSpread`, `dustOpacity` y del rebote las elige la implementación y quedan en el Decision log. Definir también `jump` (no se anima: `sequenceLength(jump, full) == Duration.zero` y cuadro en reposo con `stageSwapped` y `done` verdaderos desde `t = 0`), así la función queda total para `full` y ya no lanza `UnimplementedError` (T2) para ningún tipo con ese estilo. Tests en `test/game/building/sequence_timeline_test.dart`, grupos `full correction` y `full jump`.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.1 (largo y cambio) — `sequenceLength(correction, full) == 600 ms`; `stageSwapped` falso a 0 s y 0,29 s y verdadero a 0,31 s, 0,45 s y 0,6 s; a 0,3 s `dustPhase == peak`.
- 4.1 (polvo) — muestreando cada 10 ms en [0; 0,6) (con `t = i / 100`, así 0,3 s es exacto): `dustPhase` nunca es `none` ni `rising`; es `peak` en [0; 0,3] y `fading` en (0,3; 0,6); `dustOpacity` está en [0; 0,95] y su máximo es mayor a 0; `dustSpread` está en [0; 1].
- 4.1 (crece hasta el pico) — en [0; 0,3] `dustSpread` no baja y su valor a 0,3 s es mayor que a 0 s.
- 4.1 (rebote al disiparse) — muestreando cada 10 ms: `bounceX == bounceY == 1` en todo cuadro con `dustPhase` distinto de `fading`; el máximo de `bounceY` es 1,05 (±0,001) y el de `bounceX` 1,012 (±0,001), ambos en cuadros `fading` posteriores a 0,3 s.
- 4.1 / 4.2 — `boomAngle == 0` y `truckBedTilt == 0` en todo cuadro muestreado.
- 4.2 — `truckProgress` es `null` y `confettiStarted` falso en todo cuadro muestreado cada 10 ms de 0 a 1 s.
- 4.3 — `done` falso a 0,59 s y verdadero a 0,6 s; desde 0,6 s `dustPhase == none`, `dustOpacity == 0`, `bounceX == bounceY == 1`, `stageSwapped` verdadero, y el cuadro es el mismo para cualquier `t` mayor a 0,6 s.
- Diseño (salto) — `sequenceLength(jump, full) == Duration.zero`; `sequenceFrame(jump, full, 0)` tiene `done` y `stageSwapped` verdaderos, `truckProgress == null`, `dustPhase == none`, escalas 1, pluma 0 y `confettiStarted` falso.
- Diseño (total) — `sequenceFrame(kind, full, t)` no lanza para ningún valor de `StageTransition` (t en 0, 0,3, 1 y 3 s); los tests de T2 siguen pasando sin cambios; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-18 — Polvo de la corrección: en `peak` (0–0,3 s, inclusive) `dustSpread` lineal 0 → 1 y opacidad `0,94 · easeOutCubic(p)`, así aparece rápido sin un salto en el primer cuadro y tapa la parcela a 0,3 s. En `fading` (0,3–0,6 s) la opacidad baja lineal de 0,94 a 0 (continua con el pico; no usa el 0,32 del avance, que sigue a un pico más largo).
- 2026-12-18 — Rebote de la corrección: la misma media onda `sin(π·p)` del avance, en 0,3–0,6 s (pico a 0,45 s).
- 2026-12-18 — `stageSwapped` desde `t >= 0,3`; `jump` devuelve el cuadro en reposo con `done` en cualquier `t`.

**Outcome:**

Hecha. `sequenceFrame` y `sequenceLength` cubren `correction` y `jump` con `full`; solo `reduced` lanza `UnimplementedError` hasta T4. 8 tests nuevos en los grupos `full correction` y `full jump`. `flutter analyze` sin issues; 503 tests pasan.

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

- 2026-12-18 — Fundido reducido: `peak` en [0; 0,15] con opacidad lineal 0 → 0,94 y `fading` en (0,15; 0,3) con opacidad lineal 0,94 → 0; `dustSpread` lineal dentro de cada fase. Lineal porque un fundido de 0,3 s sin movimiento no necesita curva.
- 2026-12-18 — `stageSwapped` y `confettiStarted` (solo en la inauguración) desde `t >= 0,15`; la inauguración reducida termina a 0,15 + 1,5 = 1,65 s.
- 2026-12-18 — `_endOf(kind, style)` concentra los largos con un `switch` sobre el par; se quitó el `UnimplementedError` de T2/T3.

**Outcome:**

Hecha. `sequenceFrame` y `sequenceLength` son totales para todo `StageTransition` × `SequenceStyle`. 8 tests nuevos en el grupo `reduced` (27 en `sequence_timeline_test.dart`). `flutter analyze` sin issues; 511 tests pasan.

## T5 — `paintPlotMarked` a `stages/`, `stage_shapes.dart`, `paintStage` y `stageTopHeight`

**Requisitos:** 1.1, 1.3
**Depende de:** ninguno

**Descripción:**

Mover `paintPlotMarked` y `plotMarkedStakes` (con sus constantes y helpers privados del estado 0) de `lib/game/building/building_painters.dart` a `lib/game/building/stages/paint_plot_marked.dart`, y los helpers genéricos `_fill`, `_polygon`, `_tile` a `lib/game/building/stages/stage_shapes.dart` como funciones públicas (`fill`, `polygon`, `tile`), sin cambiar su comportamiento (design.md, `paintStage` y `stageTopHeight`; decisión "`paintPlotMarked` se mueve a `stages/`"). Borrar `building_painters.dart` y mover `test/game/building/building_painters_test.dart` a `test/game/building/stages/paint_plot_marked_test.dart` sin cambiar sus expectativas; `Shape`, `SpyCanvas` (con método, paint y bounds) y los helpers `argb`, `rectContains` e `insideDiamond` pasan a `test/game/building/stages/spy_canvas.dart`, compartido por T6–T12 (el `SpyCanvas` de `building_component_test.dart`, que guarda `Picture`, es otro y no se toca). Crear `lib/game/building/stages/paint_stage.dart` con `void paintStage(Canvas canvas, BuildingStage stage)` y `double stageTopHeight(BuildingStage stage)`: en esta tarea solo `plotMarked` (`paintStage` delega en `paintPlotMarked`; `stageTopHeight` devuelve el alto del estado 0); los demás estados lanzan `UnimplementedError` hasta su tarea (T6–T12), sin test que lo fije, porque cada tarea siguiente lo reemplaza. Definición que heredan T6–T12: el "alto real" de un estado es `-minTop` redondeado hacia arriba, con `minTop` el menor `bounds.top` de todas las llamadas de dibujo registradas por el `SpyCanvas` (origen en el centro del rombo, y hacia abajo positiva). `BuildingComponent.onLoad` pasa a llamar `paintStage(canvas, BuildingStage.plotMarked)` y sigue ignorando su campo `stage` (así ningún hábito guardado con otro estado llega a un `UnimplementedError`; el contenedor por estado llega en T13). Tests nuevos en `test/game/building/stages/paint_stage_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — `paintStage(spy, plotMarked)` registra exactamente la misma secuencia de llamadas (método, color y bounds, en el mismo orden) que `paintPlotMarked(spy)` sobre otro `SpyCanvas`.
- 1.3 (altura) — `stageTopHeight(plotMarked)` es igual al alto real del dibujo según la definición de arriba (calculado en el test desde los bounds, no copiado como constante) y es `<= 136`.
- 1.3 (anclaje y encuadre) — el test movido "stays inside the framing box" (x en [−64, 64], `top >= −128`, `bottom <= 34`) sigue pasando sin cambios, ahora contra `paintPlotMarked` en `stages/` (su `−128` es más estricto que el encuadre de 136 px y el estado 0 lo cumple; el límite de 136 lo fija el criterio de altura de arriba).
- Sin regresiones — todos los tests movidos de `building_painters_test.dart` pasan sin cambiar expectativas; `building_painters.dart` y `building_painters_test.dart` ya no existen y `rg building_painters lib test` no encuentra nada; los tests de `building_component_test.dart` (posición en el centro del rombo, `depth`, `picture` grabada una vez y liberada al quitar) pasan sin cambios.
- Diseño — `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-18 — `stageTopHeight(plotMarked) == 34`: lo fija el poste de atrás (base en y = −24, 10 px de alto) con su banderín. El primer valor, puesto a ojo, falló contra el alto medido; por eso el test lo calcula desde los bounds.
- 2026-12-18 — `realTopHeight(SpyCanvas)` vive en `test/game/building/stages/spy_canvas.dart` junto al `SpyCanvas`, para que T6–T12 midan el alto real con la misma definición.
- 2026-12-18 — Los archivos se movieron con `git mv` para conservar el historial. `dart format` reformateó también `sequence_timeline*.dart` (T2–T4 no estaban formateados); va en un commit `style:` aparte.

**Outcome:**

Hecha. `lib/game/building/stages/` con `paint_plot_marked.dart` (movido), `stage_shapes.dart` (`fill`, `polygon`, `tile`) y `paint_stage.dart` (`paintStage`, `stageTopHeight`; solo `plotMarked`). `building_painters.dart` ya no existe; `BuildingComponent` llama a `paintStage(canvas, plotMarked)`. Tests: `stages/paint_plot_marked_test.dart` (movido sin cambiar expectativas), `stages/spy_canvas.dart` (compartido) y `stages/paint_stage_test.dart` (2 tests nuevos). `flutter analyze` sin issues; 513 tests pasan.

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
- 1.1 (pozo) — hay al menos una llamada en `pit`, una en `pitWallLight` y una en `pitWallShadow`, todas dibujadas después del lote y con todo su contorno dentro del rombo de la parcela (`outlineInsideDiamond` del `SpyCanvas` compartido: el contorno muestreado cada 1 px; como el rombo es convexo, equivale a que todos los vértices estén dentro); hay al menos una llamada en `soilDark` (montículos), también dentro del rombo. *(Corregido el 2026-12-18 con aprobación del usuario: antes pedía las cuatro esquinas de los bounds, imposible para un pozo de más de 1 tile; ver Decision log.)*
- 1.1 (cerco) — `paintFence` usa solo `cream`, `fenceShadow`, `orange` y `fenceCapShadow`; rodea el lote por los cuatro lados: la unión de sus bounds llega a `x <= −56` y a `x >= 56`, el mayor `bottom` es `>= 24` (lados delanteros) y alguna llamada tiene `bottom <= −16` (lados traseros); todas sus llamadas quedan con `x` en [−64, 64]. `paintExcavation` incluye la secuencia de llamadas de `paintFence` y la dibuja después del pozo.
- 1.1 (`Picture`) — `paintExcavation` grabado con `PictureRecorder` produce una `Picture` sin errores.
- 1.3 (anclaje) — las llamadas en `plotSideLight` y `plotSideShadow` de `paintExcavation` tienen los mismos bounds que las de `paintPlotMarked`; `paint_plot_marked_test.dart` sigue pasando sin cambiar expectativas tras extraer `paintPlotPlatform` y `paintStripedLot`.
- 1.3 (encuadre y altura) — todos los bounds de `paintExcavation` quedan con `x` en [−64, 64], `top >= −136` y `bottom <= 34`; `stageTopHeight(excavation)` es igual al alto real según la definición de T5 (calculado desde los bounds en el test) y es `<= 136`; `stageTopHeight(plotMarked)` no cambia.
- Diseño (tokens) — cada token nuevo de `SceneColors` vale el hex de design-system listado arriba (test con literales, como `ground_layer_test.dart`).
- Diseño — fill only (ningún `Paint` con `style == stroke`); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-18 — Criterio "pozo dentro del rombo" corregido (aprobado por el usuario): las esquinas del rectángulo que encierra un rombo interior quedan fuera del rombo de la parcela salvo que mida menos de 1 tile, más chico que el pozo de la referencia. El `SpyCanvas` guarda ahora el contorno de cada llamada (`Shape.outline`) y `outlineInsideDiamond` lo recorre cada 1 px. T7–T12 usan el mismo chequeo cuando su criterio dice "dentro del rombo".
- 2026-12-18 — Pozo: boca de 0,3 a 1,65 tile en u y v, 8 px de profundidad (0,25 tile en u y v). Las dos paredes de atrás y el fondo visible son tres polígonos que llenan la boca exacta, sin recortes. La pared de `u = 0,3` mira abajo a la derecha (sombra) y la de `v = 0,3`, abajo a la izquierda (luz).
- 2026-12-18 — Cerco: a 0,12 tile del borde, 5 paneles por lado con 0,04 tile de separación, paneles de 5 px más remate de 1,5 px (6,5 px en total, menos que los 10 px de las estacas del estado 0). Primero los lados de atrás y después los de adelante. Caras que miran abajo a la izquierda: `cream` / `orange`; caras que miran abajo a la derecha: `fenceShadow` / `fenceCapShadow`.
- 2026-12-18 — Montículos: dos óvalos de 8×4 px en `soilDark` sobre el borde de atrás del pozo. En la franja delantera los tapaba el cerco (se vio al renderizar a PNG; los tests no lo detectan).
- 2026-12-18 — `stageTopHeight(excavation) == 35`: el remate del panel de la esquina de atrás (y = −28,16 − 6,5).

**Outcome:**

Hecha. `stages/paint_excavation.dart`; `paintPlotPlatform`, `paintStripedLot` y `paintFence` en `stages/stage_shapes.dart` (el estado 0 usa las dos primeras sin cambiar su dibujo); 8 tokens nuevos en `SceneColors`; `excavation` conectado en `paintStage` y `stageTopHeight`. Tests: `paint_excavation_test.dart` (8) y `stage_shapes_test.dart` (3). Renderizado a PNG y comparado con `Etapas de obra@2x.png`. `flutter analyze` sin issues; 524 tests pasan.

## T7 — Estado 2: `paintFoundations`

**Requisitos:** 1.1, 1.3
**Depende de:** T6

**Descripción:**

Crear `lib/game/building/stages/paint_foundations.dart` con `void paintFoundations(Canvas canvas)`, el estado 2 "Cimientos" de "Estados del edificio" (design-system): platea de hormigón con hierros de armadura y cerco, sobre la parcela de tierra, con origen en el centro del rombo, como en `sources/screenshots/Etapas de obra@2x.png` (el pozo del estado 1 ya no se ve: la platea lo tapa). Orden de dibujo: `paintPlotPlatform`, `paintStripedLot(canvas, SceneColors.soil, SceneColors.soilStripe)`, platea, hierros y `paintFence` (las tres piezas de `stage_shapes.dart` que define T6, reutilizadas sin copiar código). Sin obreros (T16).

- **Huella del edificio** (la reutilizan T8–T12): en `stage_shapes.dart`, constantes `footprintMin = 0.2` y `footprintMax = 1.5` en las coordenadas `(u, v)` de `tile` (parcela de 0 a 2 por eje): 1,3 × 1,3 tiles con 0,2 tile de margen atrás y 0,5 adelante en ambos ejes ("Base y altura"). En pantalla sus esquinas son `tile(0.2, 0.2) = (0, −25,6)` (atrás), `tile(1.5, 0.2) = (41,6, −4,8)` (derecha), `tile(1.5, 1.5) = (0, 16)` (adelante) y `tile(0.2, 1.5) = (−41,6, −4,8)` (izquierda).
- **Platea:** prisma bajo apoyado en el suelo sobre la huella, con la cara de arriba en el tono medio (`concrete`), la cara izquierda en luz (`concreteLight`) y la derecha en sombra (`concreteShadow`) (design-system, materiales: luz a la izquierda, sombra a la derecha). El espesor `s` lo elige la implementación y queda en el Decision log, con `s <= 5,2` px: T9–T12 apilan todo sobre la platea, y la bandera de T12 (tope a 130,8 + s px sobre el centro del rombo si se apoya en el centro de la cumbrera) solo entra en los 136 px del encuadre con ese espesor.
- **Hierros:** varillas verticales en `rebar` que salen de la cara de arriba de la platea (cantidad, reparto y alto en el Decision log).

Tokens nuevos en `SceneColors`: `concreteLight` `#E9DFD0`, `concrete` `#D3C9BA`, `concreteShadow` `#B9AF9F` (material Hormigón; T9 los reutiliza para la losa) y `rebar` `#B65A2A` (material Armadura). Conectar `foundations` en `paintStage` y `stageTopHeight` (los estados 3 a 7 siguen lanzando `UnimplementedError`). Tests en `test/game/building/stages/paint_foundations_test.dart` y, para las constantes de la huella, en `test/game/building/stages/stage_shapes_test.dart`, con el `SpyCanvas` compartido de T5.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 (despacho) — `paintStage(spy, foundations)` registra exactamente la misma secuencia de llamadas (método, color y bounds) que `paintFoundations(spy)` sobre otro `SpyCanvas`.
- 1.1 (lote de tierra) — hay una llamada en `soil` con bounds (−64, −32, 64, 32) y al menos una en `soilStripe`; no se usan `lotGrass`, `lotGrassStripe`, `trunk`, `pit`, `pitWallLight` ni `pitWallShadow` (sin pasto, estacas ni pozo).
- 1.1 (huella) — `tile(footprintMin, footprintMin)`, `tile(footprintMax, footprintMin)`, `tile(footprintMax, footprintMax)` y `tile(footprintMin, footprintMax)` valen las cuatro esquinas listadas arriba (±0,01).
- 1.1 (platea) — hay al menos una llamada en cada uno de `concreteLight`, `concrete` y `concreteShadow`, dibujadas después del lote; la unión de sus bounds tiene `left` −41,6 y `right` 41,6 (±0,01) y `bottom` 16 (±0,01) (la platea ocupa exactamente la huella y apoya en el suelo); la llamada en `concrete` (cara de arriba) mide 83,2 × 41,6 (±0,01), el rombo de la huella.
- 1.1 (hierros) — hay al menos 4 llamadas en `rebar`, todas dibujadas después de la cara de arriba de la platea; el pie de cada una (centro en x, `bottom`) queda dentro del rombo de esa cara (calculado en el test desde los bounds de la llamada en `concrete`) y sube al menos 4 px sobre su propio pie (sobresale de la platea). *(Corregido el 2026-12-18: antes pedía su `top` por encima del `top` de toda la cara, que obligaba a los hierros de adelante a medir más de 33 px; ver Decision log.)*
- 1.1 (cerco) — `paintFoundations` dibuja la secuencia de `paintFenceBack` justo después del lote (antes de la platea) y la de `paintFenceFront` como lo último. *(Corregido el 2026-12-18 en T8: el cerco se parte en `paintFenceBack`, dibujado justo después del lote, y `paintFenceFront`, lo último; ver Decision log de T8.)*
- 1.1 (`Picture`) — `paintFoundations` grabado con `PictureRecorder` produce una `Picture` sin errores.
- 1.3 (anclaje) — las llamadas en `plotSideLight` y `plotSideShadow` tienen los mismos bounds que las de `paintPlotMarked`.
- 1.3 (encuadre y altura) — todos los bounds quedan con `x` en [−64, 64], `top >= −136` y `bottom <= 34`; `stageTopHeight(foundations)` es igual al alto real según la definición de T5 (calculado desde los bounds en el test) y es `<= 136`; `stageTopHeight(plotMarked)` y `stageTopHeight(excavation)` no cambian.
- Diseño (tokens) — `concreteLight`, `concrete`, `concreteShadow` y `rebar` valen los hex listados arriba (test con literales, como `ground_layer_test.dart`).
- Diseño — fill only (ningún `Paint` con `style == stroke`); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-18 — Platea de 4 px de espesor (`slabThickness`, público para que T9–T12 apilen sobre ella), dentro del máximo de 5,2 px.
- 2026-12-18 — Hierros: grilla de 3 × 3 en `u, v ∈ {0,45; 0,85; 1,25}`, 1 px de ancho y 6 px de alto, dibujados de atrás hacia adelante.
- 2026-12-18 — Criterio de los hierros corregido (mismo tipo de corrección que T6, aprobada por el usuario): "su `top` por encima del `top` de la cara" se cambió por "al menos 4 px sobre su propio pie", que es lo que significa "sobresale de la platea".
- 2026-12-18 — `expectSameCalls` pasó de `paint_excavation_test.dart` a `spy_canvas.dart`, compartido por T6–T12.
- 2026-12-18 — `stageTopHeight(foundations) == 35`: lo más alto sigue siendo el cerco; el hierro de atrás llega a 27,6 px.

**Outcome:**

Hecha. `stages/paint_foundations.dart`; `footprintMin` / `footprintMax` en `stage_shapes.dart`; tokens `concreteLight`, `concrete`, `concreteShadow` y `rebar`; `foundations` conectado en `paintStage` y `stageTopHeight`. Tests: `paint_foundations_test.dart` (9) y la huella en `stage_shapes_test.dart`. Renderizado a PNG y comparado con la referencia. `flutter analyze` sin issues; 534 tests pasan.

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
- 1.1 (cerco) — `paintStructure` dibuja la secuencia de `paintFenceBack` justo después del lote (antes de la platea) y la de `paintFenceFront` como lo último. *(Corregido el 2026-12-18 en T8: el cerco se parte en `paintFenceBack`, dibujado justo después del lote, y `paintFenceFront`, lo último; ver Decision log de T8.)*
- 1.1 (`Picture`) — `paintStructure` grabado con `PictureRecorder` produce una `Picture` sin errores.
- 1.3 (anclaje) — las llamadas en `plotSideLight` y `plotSideShadow` tienen los mismos bounds que las de `paintPlotMarked`.
- 1.3 (encuadre y altura) — todos los bounds quedan con `x` en [−64, 64], `top >= −136` y `bottom <= 34`; `stageTopHeight(structure)` es igual al alto real según la definición de T5 (calculado desde los bounds en el test), es `<= 136` y es mayor que `stageTopHeight(foundations)`; los altos de los estados 0 a 2 no cambian.
- Sin regresiones — si se extrajo `paintFoundationSlab`, `paint_foundations_test.dart` sigue pasando sin cambiar expectativas.
- Diseño (tokens) — `steelLight`, `steel` y `steelShadow` valen los hex listados arriba (test con literales, como `ground_layer_test.dart`).
- Diseño — fill only (ningún `Paint` con `style == stroke`); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-18 — `isoBox(u0, u1, v0, v1, z0, z1, light, top, shadow)` en `stage_shapes.dart`: dibuja las tres caras visibles de un prisma (izquierda en luz, derecha en sombra, arriba en el tono medio). La platea (`paintFoundationSlab`, extraída de T7 junto con `slabThickness`) y todo el acero la usan; T9–T12 también.
- 2026-12-18 — Estructura (`paintSteelFrame(canvas, levels:)`, pública para que T9/T10 la reutilicen en las columnas del piso siguiente si hace falta): grilla de 3 × 3 columnas en `u, v ∈ {0,28; 0,815; 1,35}` (0,08 tile hacia adentro de la huella), sección de 0,07 tile (≈ 4,5 px); vigas de 2,5 px de alto con el tope a 16 y 32 px, cortadas en tramos entre columnas para que ninguna caja cruce a otra. Orden del pintor: por `u + v` del centro de cada caja y después por altura.
- 2026-12-18 — Cerco partido (corrige T7 y T8; T9–T12 lo heredan): con `paintFence` al final, los lados de atrás quedaban dibujados encima de la estructura (se vio en el render; en T7 pisaban 1,4 px la esquina de la platea). `paintFenceBack` va después del lote y `paintFenceFront` al final; `paintFence` queda como atrás + adelante para la excavación, donde el pozo está a nivel del suelo.
- 2026-12-18 — `stageTopHeight(structure) == 60`: el tope de la columna de atrás (y = −23,04 − 4 − 32 = −59,04).

**Outcome:**

Hecha. `stages/paint_structure.dart` (`paintStructure`, `paintSteelFrame`, `floorHeight`); `isoBox`, `paintFoundationSlab`, `slabThickness`, `paintFenceBack` y `paintFenceFront` en `stage_shapes.dart`; tokens `steelLight`, `steel` y `steelShadow`; `structure` conectado en `paintStage` y `stageTopHeight`. Tests: `paint_structure_test.dart` (9) y los de cerco de `stage_shapes_test.dart` y `paint_foundations_test.dart`. Renderizado a PNG y comparado con la referencia. `flutter analyze` sin issues; 544 tests pasan.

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
- 1.1 (columnas del piso siguiente) — hay al menos 4 llamadas en tonos de Acero, todas después de la losa; el pie de cada cara vertical (`steelLight` / `steelShadow`; centro en x, `bottom`) queda dentro del rombo de la cara de arriba de la losa (calculado desde los bounds de su llamada en `concrete`) y su `top` queda por encima de ese pie; la cara de arriba de cada columna (`steel`) queda por encima de la losa; cada llamada mide como mucho 20 de alto (`bottom − top`) (un piso de 16 px más hasta 4 px del pie inclinado de la columna en pantalla).
- 1.1 (andamio) — `paintLowerFloors` incluye la secuencia de llamadas de `paintScaffold(canvas, 3)`, después de las columnas y antes del cerco; `paintScaffold` usa solo `orange`, `scaffoldPlankShadow` y `scaffoldPole`, hay al menos 3 llamadas en `orange` (un tablón por piso), tiene llamadas con centro en `x < 0` y con centro en `x > 0` (las dos caras delanteras), el mayor `bottom` de sus llamadas es mayor que 16 − s (está delante de la pared) y `<= 32` (no sale del rombo de la parcela por delante), y la unión de sus bounds queda con `x` en (−64, 64).
- 1.1 (cerco) — `paintLowerFloors` dibuja la secuencia de `paintFenceBack` justo después del lote y la de `paintFenceFront` como lo último (el andamio va justo antes). *(Corregido el 2026-12-18 según el cerco partido de T8.)*
- 1.1 (piezas por pisos) — `paintWalls(spy, 5)` da paredes con `top` −4,8 − s − 80 y al menos 4 líneas de piso por tono; `paintOpenWindows(spy, 5)` da al menos 5 ventanas por tono; `paintScaffold(spy, 5)` al menos 5 tablones (lo que reutiliza T10).
- 1.1 (`Picture`) — `paintLowerFloors` grabado con `PictureRecorder` produce una `Picture` sin errores.
- 1.3 (anclaje) — las llamadas en `plotSideLight` y `plotSideShadow` tienen los mismos bounds que las de `paintPlotMarked`.
- 1.3 (encuadre y altura) — todos los bounds quedan con `x` en [−64, 64], `top >= −136` y `bottom <= 34`; `stageTopHeight(lowerFloors)` es igual al alto real según la definición de T5 (calculado desde los bounds en el test), es `<= 136` y es mayor que `stageTopHeight(structure)`; los altos de los estados 0 a 3 no cambian.
- Diseño (tokens) — los diez tokens nuevos valen los hex listados arriba (test con literales, como `ground_layer_test.dart`).
- Diseño — fill only (ningún `Paint` con `style == stroke`); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-18 — Criterio de las columnas del piso siguiente corregido (mismo tipo que T6/T7): la cara de arriba de una columna está en el aire y su `bottom` queda fuera del rombo de la losa en las columnas de atrás salvo que midan menos de 5 px. El pie se chequea en las caras verticales; la cara de arriba solo tiene que quedar por encima de la losa.
- 2026-12-18 — Cerco: `paintFenceBack` después del lote y `paintFenceFront` al final (T8), con el andamio justo antes del cerco delantero.
- 2026-12-18 — `paintFloorsUnderConstruction(canvas, floors)` en `paint_lower_floors.dart` arma todo el estado (T10 la llama con 5). Orden: plataforma, lote, cerco de atrás, platea, `paintWalls`, `paintOpenWindows`, losa (`paintFoundationSlab(lift: s + floors · 16)`), `paintSteelColumns`, `paintScaffold`, cerco de adelante.
- 2026-12-18 — Paredes: zócalo de `8 · 64 / 112` px; líneas de piso de 1 px centradas en cada múltiplo de 16 px. Ventanas: tres por piso y cara (tramos de `t` 0,14–0,34, 0,43–0,63 y 0,72–0,92), de 4,5 a 12,5 px sobre la línea del piso.
- 2026-12-18 — Columnas del piso siguiente: misma grilla de 3 × 3 y sección que la estructura (`columnAt`, `steelSide` y `floorHeight` pasaron a `stage_shapes.dart`, sin cambiar la salida de `paintStructure`), 12 px de alto sobre la losa.
- 2026-12-18 — Andamio: a 0,12 tile por delante de cada cara, postes de 1 px en `t` 0, 0,5 y 1 desde el suelo hasta 4 px sobre la pared, una cruz de 0,8 px por tramo y piso, y un tablón por piso (cara de arriba de la pared a la línea del andamio, canto de 1,5 px).
- 2026-12-18 — Los tests de las piezas por cantidad de pisos (`paintWalls`, `paintOpenWindows` y `paintScaffold` con 5) quedaron en `paint_lower_floors_test.dart`, junto a sus criterios.
- 2026-12-18 — `stageTopHeight(lowerFloors) == 92`: la columna de atrás sobre la losa (−23,04 − 56 − 12 = −91,04).

**Outcome:**

Hecha. `stages/paint_lower_floors.dart` (`paintLowerFloors`, `paintFloorsUnderConstruction`); `paintWalls`, `paintOpenWindows`, `paintScaffold`, `paintSteelColumns` y `paintFoundationSlab(lift:)` en `stage_shapes.dart`; diez tokens nuevos en `SceneColors`; `lowerFloors` conectado en `paintStage` y `stageTopHeight`. 15 tests en `paint_lower_floors_test.dart`. Renderizado a PNG y comparado con "Tercer piso" de la referencia. `flutter analyze` sin issues; 559 tests pasan.

## T10 — Estado 5: `paintUpperFloors`

**Requisitos:** 1.1, 1.3
**Depende de:** T9

**Descripción:**

Crear `lib/game/building/stages/paint_upper_floors.dart` con `void paintUpperFloors(Canvas canvas)`, el estado 5 "Pisos altos" de "Estados del edificio" (design-system: "Cinco pisos, mismos elementos de obra"): cinco pisos (80 px de pared, "Base y altura") con ventanas sin vidrio, losa con columnas encima, andamios y cerco, sobre la parcela de tierra y la platea, con origen en el centro del rombo, como la etapa "Quinto piso" de `sources/screenshots/Etapas de obra@2x.png`. Mismo orden de dibujo que T9: `paintPlotPlatform`, `paintStripedLot(canvas, SceneColors.soil, SceneColors.soilStripe)`, `paintFoundationSlab(canvas)`, `paintWalls(canvas, 5)`, `paintOpenWindows(canvas, 5)`, losa `paintFoundationSlab(canvas, lift: s + 80)`, columnas sobre la losa, `paintScaffold(canvas, 5)` y `paintFence`. Sin grúa (T15) ni obreros (T16).

Sin duplicar código de pisos: la secuencia de T9 desde las paredes hasta el andamio se extrae a `stage_shapes.dart` como `paintFloorsInProgress(Canvas, int floors)` (paredes, ventanas, losa con `lift: s + floors × 16`, columnas y andamio de `floors` pisos), y `paintLowerFloors` pasa a llamarla con 3 sin cambiar su salida; `paintUpperFloors` la llama con 5. Las columnas son el mismo dibujo y la misma grilla que T9 (Decision log de T9), solo trasladadas: si con ese alto de columna el estado 5 pasara de 136 px, se acortan las columnas en ambos estados y se anota en el Decision log (las expectativas de T9 admiten hasta 20 px). Sin tokens nuevos: todo reutiliza los de T6–T9. Conectar `upperFloors` en `paintStage` y `stageTopHeight` (los estados 6 y 7 siguen lanzando `UnimplementedError`). Tests en `test/game/building/stages/paint_upper_floors_test.dart` con el `SpyCanvas` compartido de T5.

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
- 1.1 (cerco) — `paintUpperFloors` dibuja la secuencia de `paintFenceBack` justo después del lote y la de `paintFenceFront` como lo último. *(Corregido el 2026-12-18 según el cerco partido de T8.)*
- 1.1 (`Picture`) — `paintUpperFloors` grabado con `PictureRecorder` produce una `Picture` sin errores.
- 1.3 (anclaje) — las llamadas en `plotSideLight` y `plotSideShadow` tienen los mismos bounds que las de `paintPlotMarked`.
- 1.3 (encuadre y altura) — todos los bounds quedan con `x` en [−64, 64], `top >= −136` y `bottom <= 34`; `stageTopHeight(upperFloors)` es igual al alto real según la definición de T5 (calculado desde los bounds en el test), es `<= 136` y es mayor que `stageTopHeight(lowerFloors)`; los altos de los estados 0 a 4 no cambian.
- Sin regresiones — tras extraer `paintFloorsInProgress`, `paint_lower_floors_test.dart` y `stage_shapes_test.dart` pasan sin cambiar expectativas (si hubo que acortar las columnas, sigue dentro del límite de 20 px que fija T9).
- Diseño — fill only (ningún `Paint` con `style == stroke`); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-18 — `paintFloorsInProgress(canvas, floors)` en `stage_shapes.dart` (paredes, ventanas, losa, columnas y andamio) reemplaza a `paintFloorsUnderConstruction` de T9; `nextFloorColumnHeight` se mudó con ella. `paintLowerFloors` y `paintUpperFloors` arman plataforma, lote, cerco de atrás, platea, pisos y cerco de adelante; la salida del estado 4 no cambió.
- 2026-12-18 — Columnas sin acortar: con 12 px el estado 5 llega a 124 px (−23,04 − 88 − 12 = −123,04), dentro de los 136.
- 2026-12-18 — `stageTopHeight(upperFloors) == 124`.

**Outcome:**

Hecha. `stages/paint_upper_floors.dart`; `paintFloorsInProgress` en `stage_shapes.dart`; `upperFloors` conectado en `paintStage` y `stageTopHeight`. 11 tests en `paint_upper_floors_test.dart`. Renderizado a PNG y comparado con "Quinto piso" de la referencia. `flutter analyze` sin issues; 570 tests pasan.

## T11 — Estado 6: `paintRoofAndGlass`

**Requisitos:** 1.1, 1.3
**Depende de:** T10

**Descripción:**

Crear `lib/game/building/stages/paint_roof_and_glass.dart` con `void paintRoofAndGlass(Canvas canvas)`, el estado 6 "Techo y vidrios" de "Estados del edificio" (design-system): cinco pisos con vidrios colocados, techo a dos aguas armado a medias (cabios de madera y tejas hasta la mitad), andamios y cerco, sobre la parcela de tierra y la platea, con origen en el centro del rombo, como la etapa "Techado" de `sources/screenshots/Etapas de obra@2x.png`. Sin losa arriba ni columnas de acero (el techo apoya directo sobre el borde de arriba de la pared), sin grúa (T15) ni obreros (T16). Orden de dibujo: `paintPlotPlatform`, `paintStripedLot(canvas, SceneColors.soil, SceneColors.soilStripe)`, `paintFoundationSlab(canvas)`, `paintWalls(canvas, 5)`, `paintGlassWindows(canvas, 5)`, hastial, faldón delantero (cabios y después tejas), `paintScaffold(canvas, 5)` y `paintFence`. Las piezas de T6–T9 se reutilizan sin copiar código.

- **`paintGlassWindows(Canvas, int floors)`** (nueva en `stage_shapes.dart`; la reutiliza T12): reemplaza a `paintOpenWindows` sobre las mismas paredes. Cada ventana es un marco que ocupa exactamente el hueco de la ventana sin vidrio correspondiente (`cream` en la cara izquierda, `glassFrameShadow` en la derecha), el vidrio dentro del marco (`glassLight` en la izquierda, `glassShadow` en la derecha) y un reflejo `glassReflection` dentro del vidrio. Sin duplicar geometría: `paintOpenWindows` y `paintGlassWindows` leen la misma lista de huecos (un helper privado de `stage_shapes.dart`, extraído sin cambiar la salida de `paintOpenWindows`). El margen del marco y la forma del reflejo en el Decision log.
- **Techo a dos aguas** ("Base y altura": +25 px sobre la pared, cumbrera paralela al eje x, es decir a `u` de `tile`). Con `s` el espesor de la platea y la pared terminando a s + 80 px sobre el suelo, la cumbrera va de `tile(0.2, 0.85)` a `tile(1.5, 0.85)` (el centro de la huella en `v`) elevada s + 105: en pantalla (−20,8; −120,2 − s) atrás y (20,8; −99,4 − s) adelante. Se ven dos piezas, sin alero (nada sobresale de la huella):
  - **Hastial** (cara derecha, `u = 1.5`): triángulo en `wallShadow` con vértices (0; −64 − s), (41,6; −84,8 − s) y (20,8; −99,4 − s).
  - **Faldón delantero** (`v` de 0,85 a 1,5): cuadrilátero con vértices (−41,6; −84,8 − s), (0; −64 − s), (20,8; −99,4 − s) y (−20,8; −120,2 − s). Los cabios ocupan el faldón entero, del alero a la cumbrera (vigas en `soil` sobre el fondo en `soilDark`; cantidad y ancho en el Decision log). Las tejas (`orange`, con hileras `roofTileRow`) cubren solo la mitad de abajo, del alero hasta la mitad de la altura del techo (s + 92,5 px, en `v = 1.175`): en pantalla, el borde de arriba de las tejas va de (−31,2; −102,5 − s) a (10,4; −81,7 − s). El faldón trasero queda oculto y no se dibuja.

Tokens nuevos en `SceneColors`: Vidrio — `glassLight` `#8EC5D6` (`tertiary.400`), `glassShadow` `#7BB0C2`, `glassFrameShadow` `#F6E6CF` y `glassReflection` `#C9E7EF` (el marco luz, `neutral.50`, reutiliza `SceneColors.cream`); Techo, el material completo en un solo lugar (T12 lo usa entero) — `roofShadow` `#D9701A` y `roofEdge` `#C8630F` como alias de `fenceCapShadow` y `scaffoldPlankShadow` (`static const roofShadow = fenceCapShadow;`, mismo valor, sin repetir el literal), `roofTileRow` `#E9741A` al 45 % (`Color(0x73E9741A)`) y `roofRidge` `#E2691A` (la luz, `primary.500`, reutiliza `SceneColors.orange`). Cabios de madera: sin tokens nuevos, reutilizan `soil` `#E6CDA4` y `soilDark` `#C9A06C` de T6. Conectar `roofAndGlass` en `paintStage` y `stageTopHeight` (el estado 7 sigue lanzando `UnimplementedError`). Tests en `test/game/building/stages/paint_roof_and_glass_test.dart` y, para `paintGlassWindows`, en `test/game/building/stages/stage_shapes_test.dart`, con el `SpyCanvas` compartido de T5.

En los criterios, `s` es el espesor de la platea, calculado en el test como en T9 (`16 − bottom` de la primera llamada en `concrete`). "Llamadas del techo" son las que van entre la última de `paintGlassWindows` y la primera de `paintScaffold`, salvo el hastial.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 (despacho) — `paintStage(spy, roofAndGlass)` registra exactamente la misma secuencia de llamadas (método, color y bounds) que `paintRoofAndGlass(spy)` sobre otro `SpyCanvas`.
- 1.1 (paleta) — todas las llamadas usan solo `plotSideLight`, `plotSideShadow`, `soil`, `soilStripe`, `soilDark`, `concreteLight`, `concrete`, `concreteShadow`, `wallLight`, `wallShadow`, `wallLineLight`, `wallLineShadow`, `plinthLight`, `plinthShadow`, `cream`, `glassFrameShadow`, `glassLight`, `glassShadow`, `glassReflection`, `orange`, `roofTileRow`, `scaffoldPlankShadow`, `scaffoldPole`, `fenceShadow` y `fenceCapShadow`: sin pasto, pozo, hierros, acero ni Ventana sin vidrio (`#5A4638`, `#4A382C`), y ningún color de la Grúa (`#FFD45E`, `#FFC83D`, `#E0A820`, `#8A7F73`, `#554C43`), comprobados como literales.
- 1.1 (lote, platea y paredes) — hay una llamada en `soil` con bounds (−64, −32, 64, 32); las llamadas en `concreteLight` / `concrete` / `concreteShadow` son exactamente la subsecuencia de hormigón de `paintFoundations` (sin losa arriba); `paintRoofAndGlass` incluye la secuencia de llamadas de `paintWalls(canvas, 5)` después de la platea.
- 1.1 (vidrios) — `paintRoofAndGlass` incluye la secuencia de `paintGlassWindows(canvas, 5)` justo después de la de `paintWalls`. En `stage_shapes_test.dart`: las llamadas de `paintGlassWindows(spy, 5)` en `cream` tienen, en el mismo orden, los mismos bounds que las de `paintOpenWindows(spy2, 5)` en `windowOpenLight`, y las de `glassFrameShadow` los de `windowOpenShadow` (±0,01); cada llamada en `glassLight` / `glassShadow` queda dentro de los bounds de un marco de su cara, y hay al menos una llamada en `glassReflection`, dentro de los bounds de un vidrio. `paint_lower_floors_test.dart`, `paint_upper_floors_test.dart` y los tests de `paintOpenWindows` pasan sin cambiar expectativas.
- 1.1 (hastial) — después de `paintGlassWindows` hay una llamada en `wallShadow` con bounds `left` 0, `right` 41,6, `top` −99,4 − s y `bottom` −64 − s (±0,01).
- 1.1 (faldón y cumbrera) — la unión de los bounds de las llamadas del techo tiene `left` −41,6, `right` 20,8, `top` −120,2 − s y `bottom` −64 − s (±0,01) (la cumbrera a +25 px sobre la pared, sin alero).
- 1.1 (cabios) — entre las llamadas del techo hay al menos una en `soilDark` y al menos 3 en `soil`, todas dibujadas antes de la primera teja; la unión de sus bounds tiene `top` −120,2 − s (±0,01) (los cabios llegan a la cumbrera).
- 1.1 (tejas hasta la mitad) — entre las llamadas del techo hay al menos una en `orange` y al menos una en `roofTileRow`; la unión de sus bounds tiene `left` −41,6 y `bottom` −64 − s (arrancan en el alero) y ninguna tiene `top` menor que −102,5 − s (±0,01) (no pasan de la mitad); no hay llamadas en `roofRidge` (sin cumbrera terminada).
- 1.1 (andamio y cerco) — `paintRoofAndGlass` incluye la secuencia de `paintScaffold(canvas, 5)` después del techo, la de `paintFenceBack` justo después del lote y la de `paintFenceFront` como lo último que dibuja. *(Corregido el 2026-12-18 según el cerco partido de T8.)*
- 1.1 (`Picture`) — `paintRoofAndGlass` grabado con `PictureRecorder` produce una `Picture` sin errores.
- 1.3 (anclaje) — las llamadas en `plotSideLight` y `plotSideShadow` tienen los mismos bounds que las de `paintPlotMarked`.
- 1.3 (encuadre y altura) — todos los bounds quedan con `x` en [−64, 64], `top >= −136` y `bottom <= 34`; el menor `top` de todo el dibujo es −120,2 − s (±0,01) (lo más alto es la punta trasera de la cumbrera; andamio y cerco quedan por debajo); `stageTopHeight(roofAndGlass)` es igual al alto real según la definición de T5 (calculado desde los bounds en el test) y es `<= 136`; los altos de los estados 0 a 5 no cambian.
- Diseño (tokens) — `glassLight`, `glassShadow`, `glassFrameShadow`, `glassReflection`, `roofShadow`, `roofEdge`, `roofTileRow` (alfa 0x73) y `roofRidge` valen los hex listados arriba (test con literales, como `ground_layer_test.dart`).
- Diseño — fill only (ningún `Paint` con `style == stroke`); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-18 — Huecos compartidos: `_windowHoles(floors)` en `stage_shapes.dart` da cada hueco (cara, tramo de `t`, alto); `paintOpenWindows` y `paintGlassWindows` lo recorren. La salida de `paintOpenWindows` no cambió (los tests de T9/T10 pasan igual).
- 2026-12-18 — Vidrios: marco del tamaño exacto del hueco, vidrio con 1 px de margen (en `t`, 1 / 41,6 del ancho de la cara) y reflejo en el 35 % izquierdo del vidrio, de la mitad hacia arriba (45 % del alto del vidrio hacia arriba).
- 2026-12-18 — Techo: `roofPoint(u, f)` recorre el faldón delantero del alero (`f = 0`) a la cumbrera (`f = 1`); `paintGable` y `roofPoint` son públicos para que T12 arme el techo terminado. Cabios: 8 vigas de 0,05 tile en `soil` sobre el faldón entero en `soilDark`. Tejas: `orange` de `f = 0` a 0,5, con 4 hileras `roofTileRow` de 0,03 en `f` = 0,1, 0,2, 0,3 y 0,4.
- 2026-12-18 — Cerco partido de T8; andamio después del techo, así los tablones del último piso quedan delante del alero.
- 2026-12-18 — Un helper de test, `indexOfRun`, ubica cada subsecuencia (`paintGlassWindows`, `paintScaffold`) dentro de las llamadas del estado para delimitar "las llamadas del techo".
- 2026-12-18 — `stageTopHeight(roofAndGlass) == 125`: la punta trasera de la cumbrera (−120,2 − 4 = −124,2).

**Outcome:**

Hecha. `stages/paint_roof_and_glass.dart` (`paintRoofAndGlass`, `paintGable`, `roofPoint`, `roofHeight`, `ridgeV`); `paintGlassWindows` y los huecos compartidos en `stage_shapes.dart`; tokens de Vidrio y Techo (`roofShadow` y `roofEdge` como alias); `roofAndGlass` conectado en `paintStage` y `stageTopHeight`. Tests: `paint_roof_and_glass_test.dart` (12) y el grupo `paintGlassWindows` de `stage_shapes_test.dart` (2). Renderizado a PNG y comparado con "Techado" de la referencia. `flutter analyze` sin issues; 584 tests pasan.

## T12 — Estado 7: `paintInaugurated`

**Requisitos:** 1.1, 1.3
**Depende de:** T11

**Descripción:**

Crear `lib/game/building/stages/paint_inaugurated.dart` con `void paintInaugurated(Canvas canvas)`, el estado 7 "Inaugurado" de "Estados del edificio" (design-system): edificio terminado de 5 pisos con vidrios, techo completo, puerta, toldo, chimenea y bandera; parcela con pasto, canteros con flores, setos y farolas, con origen en el centro del rombo, como en `sources/screenshots/Edificio inaugurado@2x.png` (sin las calles ni los autos de la referencia: fuera de alcance). Sin cerco, andamio, grúa (T15) ni obreros (T16); el confeti es `ConfettiComponent` (T20), no va en la `Picture`. Orden de dibujo: `paintPlotPlatform`, `paintStripedLot(canvas, SceneColors.lotGrass, SceneColors.lotGrassStripe)`, `paintFoundationSlab(canvas)` (la platea queda como base del edificio, así las paredes apoyan igual que en los estados 4 a 6), `paintWalls(canvas, 5)`, `paintGlassWindows(canvas, 5)`, puerta, toldo, hastial, faldón delantero completo, chimenea, bandera y, al final, el jardín (canteros, setos y farolas). Las piezas de T6–T11 se reutilizan sin copiar código: si el hastial y los vértices del faldón quedaron privados en `paint_roof_and_glass.dart`, se extraen a `stage_shapes.dart` sin cambiar la salida de `paintRoofAndGlass`.

Con `s` el espesor de la platea (como en T9) y la geometría del techo de T11 (cumbrera de (−20,8; −120,2 − s) atrás a (20,8; −99,4 − s) adelante, es decir `y = −109,8 − s + 0,5·x`):

- **Puerta** (material Puerta): en la planta baja de la cara izquierda (luz), apoyada en el borde de abajo de la pared, de como mucho un piso (16 px) de alto: hoja `door` `#4A3326`, marco `cream` (`neutral.50`) que la contiene, vidrio `glassLight` (`tertiary.400`) y picaporte `yellow` (`yellow.300`), ambos dentro de la hoja. Ninguna ventana se superpone con la puerta: si la puerta ocupa el hueco de una ventana de planta baja, `paintGlassWindows` gana un parámetro opcional para omitir esa ventana que, sin usar, no cambia su salida. Posición y medidas en el Decision log.
- **Toldo** (material Toldo, 4 rayas): sobre la puerta, cara a la vista con 4 rayas alternadas `orange` / `cream` y canto en sombra (`awningOrangeShadow` / `awningCreamShadow`). Medidas en el Decision log.
- **Hastial:** el mismo triángulo `wallShadow` de T11 (pared terminada, no cambia).
- **Faldón delantero completo** (material Techo, los cinco tokens de T11): el cuadrilátero de T11 entero cubierto de tejas `orange` (del alero a la cumbrera, no hasta la mitad), con hileras `roofTileRow`, la cumbrera en `roofRidge` a lo largo del borde de arriba, y los cantos en `roofEdge` y `roofShadow` (reparto entre canto del hastial y canto del alero en el Decision log). Sin cabios a la vista (`soil` / `soilDark` no aparecen en el techo) y sin alero: el techo no sobresale de la huella.
- **Chimenea** (material Chimenea): prisma centrado sobre un punto de la cumbrera, con caras `chimneyLight` / `chimneyShadow`, tapa `chimneyCap` 8 px por encima de la cumbrera ("Base y altura") y remate `cream` sobre la tapa. Punto de la cumbrera (en la referencia, hacia atrás), sección y alto del remate en el Decision log, dentro de los 136 px.
- **Bandera** (material Bandera): mástil `flagPole` (`neutral.1000`) vertical apoyado en un punto de la cumbrera, paño `orange` y estrella `cream` dentro del paño; el tope del mástil (lo más alto de la bandera) queda 21 px sobre ese punto. El mástil va del centro de la cumbrera hacia adelante (x de su centro `>= 0`): en el centro (`tile(0.85, 0.85)`) el tope queda en −(130,8 + s), y en la punta trasera quedaría en −(141,2 + s), fuera de los 136 px. Se elige el punto más centrado que entre en 136 con el `s` de T7 (Decision log).
- **Jardín**, dibujado después del edificio y siempre en el margen delantero de la parcela (para que el edificio nunca lo tape): el punto donde cada pieza toca el suelo, en coordenadas `(u, v)` de `tile` (en el test, `u = ((y + 32)/16 + x/32)/2` y `v = ((y + 32)/16 − x/32)/2`), cumple `u >= 1.5` o `v >= 1.5`, con `u` y `v` en [0, 2].
  - **Canteros con flores:** tierra en `soilDark` (la tierra de T6; la DS no define otro material para el cantero) con flores en los colores de Flores: `orange` (`primary.500`), `yellow` (`yellow.300`), `coral` (`red.700`) y `cream` (`neutral.50`). Cantidad y reparto en el Decision log.
  - **Setos:** con los tonos de copa `treeLight` / `tree` / `treeShadow`, de círculos solapados como los arbustos del terreno.
  - **Farolas** (material Farola), al menos dos: poste `lampPost` `#2B231D`, globo `yellow` (`yellow.300`) arriba del poste y halo `lampHalo` (`#FFD45E` al 40 %, relleno con alfa, sin contorno) alrededor del globo, dibujado antes que el globo. Alto y ubicación en el Decision log, dentro del encuadre.

Tokens nuevos en `SceneColors`: Chimenea — `chimneyLight` `#C8693A` (`brick.600`), `chimneyShadow` `#A85430`, `chimneyCap` `#8E4527` (el remate `neutral.50` reutiliza `cream`); Puerta — `door` `#4A3326`; Toldo — `awningOrangeShadow` `#D9701A` y `awningCreamShadow` `#EBD9BE` como alias de `fenceCapShadow` y `fenceShadow` (mismo valor, sin repetir el literal; la luz reutiliza `orange` y `cream`); Bandera — `flagPole` `#2B2520` (`neutral.1000`, el mismo `ink` de la interfaz; paño `orange`, estrella `cream`); Farola — `lampPost` `#2B231D` y `lampHalo` `Color(0x66FFD45E)` (el globo reutiliza `yellow`). Flores, setos y pasto reutilizan tokens existentes (`orange`, `yellow`, `coral`, `cream`, `treeLight`, `tree`, `treeShadow`, `lotGrass`, `lotGrassStripe`). Conectar `inaugurated` en `paintStage` y `stageTopHeight`: con este caso quedan totales y no queda ningún `UnimplementedError` en `lib/game/building/stages/`. Tests en `test/game/building/stages/paint_inaugurated_test.dart` y en `paint_stage_test.dart` (el recorrido de los 8 estados), con el `SpyCanvas` compartido de T5.

En los criterios, `s` es el espesor de la platea, calculado en el test como en T9 (`16 − bottom` de la primera llamada en `concrete`). "Llamadas del techo" son las que van entre la del hastial y la primera de la chimenea.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 (despacho) — `paintStage(spy, inaugurated)` registra exactamente la misma secuencia de llamadas (método, color y bounds) que `paintInaugurated(spy)` sobre otro `SpyCanvas`.
- 1.1 (paleta) — todas las llamadas usan solo `plotSideLight`, `plotSideShadow`, `lotGrass`, `lotGrassStripe`, `concreteLight`, `concrete`, `concreteShadow`, `wallLight`, `wallShadow`, `wallLineLight`, `wallLineShadow`, `plinthLight`, `plinthShadow`, `cream`, `glassFrameShadow`, `glassLight`, `glassShadow`, `glassReflection`, `door`, `yellow`, `orange`, `awningOrangeShadow`, `awningCreamShadow`, `roofTileRow`, `roofRidge`, `roofEdge`, `roofShadow`, `chimneyLight`, `chimneyShadow`, `chimneyCap`, `flagPole`, `soilDark`, `coral`, `treeLight`, `tree`, `treeShadow`, `lampPost` y `lampHalo`: sin tierra en el lote (`soil`, `soilStripe`), pozo, hierros, acero, Ventana sin vidrio (`#5A4638`, `#4A382C`), poste de andamio (`scaffoldPole`) ni colores propios de la Grúa (`#FFD45E` opaco, `#E0A820`, `#8A7F73`, `#554C43`), comprobados como literales.
- 1.1 (sin obra) — la secuencia de llamadas de `paintFence` y la de `paintScaffold(canvas, 5)` no aparecen como subsecuencia contigua en `paintInaugurated` (los colores de Cerco y Andamio coinciden con los de Toldo y Techo, así que se comprueba por secuencia y no por color).
- 1.1 (lote, platea y paredes) — hay una llamada en `lotGrass` con bounds (−64, −32, 64, 32) y al menos una en `lotGrassStripe`; las llamadas en `concreteLight` / `concrete` / `concreteShadow` son exactamente la subsecuencia de hormigón de `paintFoundations`; `paintInaugurated` incluye la secuencia de `paintWalls(canvas, 5)` después de la platea.
- 1.1 (vidrios) — después de las paredes va la secuencia de `paintGlassWindows(canvas, 5)` (o la de la variante que omite la ventana de la puerta; sin el parámetro, `paintGlassWindows` registra lo mismo que antes y `stage_shapes_test.dart` y `paint_roof_and_glass_test.dart` pasan sin cambiar expectativas).
- 1.1 (puerta) — hay una llamada en `door`, después de las ventanas, con bounds dentro de los de la llamada en `wallLight` y alto (`bottom − top`) `<= 16 + 0,5 × ancho` (un piso más la inclinación de la cara); su `bottom` es 16 − s + 0,5 × `right` (±0,01) (apoya en el borde de abajo de la cara izquierda); hay una llamada en `cream` cuyos bounds contienen los de la puerta (marco), y una en `glassLight` y una en `yellow` dentro de los bounds de la puerta; ningún marco ni vidrio de `paintGlassWindows` se superpone con los bounds de la puerta.
- 1.1 (toldo) — después de la puerta hay exactamente 4 llamadas seguidas que alternan `orange` y `cream` (las rayas) y al menos una en `awningOrangeShadow` o `awningCreamShadow`; la unión de los bounds del toldo cubre el rango en x de la puerta y su `top` es menor que el `top` de la puerta.
- 1.1 (hastial) — después del toldo hay una llamada en `wallShadow` con bounds `left` 0, `right` 41,6, `top` −99,4 − s y `bottom` −64 − s (±0,01), igual que en `paintRoofAndGlass`.
- 1.1 (techo completo) — la unión de los bounds de las llamadas del techo tiene `left` −41,6, `top` −120,2 − s y `bottom` −64 − s (±0,01) y `right <= 41,6`; la unión de las llamadas en `orange` del techo tiene `left` −41,6, `top` −120,2 − s y `bottom` −64 − s (±0,01) (tejas del alero a la cumbrera); hay al menos 3 en `roofTileRow`, todas después de la primera en `orange`; la unión de las llamadas en `roofRidge` tiene `left` −20,8, `right` 20,8 y `top` −120,2 − s (±0,01) (la cumbrera entera); hay al menos una en `roofEdge` y una en `roofShadow`; no hay llamadas en `soil` ni `soilDark` entre las del techo (sin cabios).
- 1.1 (chimenea) — después del techo hay al menos una llamada en cada uno de `chimneyLight`, `chimneyShadow` y `chimneyCap` y una en `cream` (remate); la unión de sus bounds queda con `x` en [−41,6; 41,6]; la llamada en `chimneyCap` (cara de arriba) tiene su centro en (`cx`, −109,8 − s + 0,5·`cx` − 8) (±0,5) con `cx` en [−20,8; 20,8] (la chimenea está centrada sobre un punto de la cumbrera y su tapa queda 8 px más arriba), y la llamada en `cream` (remate) va después de la tapa y dentro de sus bounds en x.
- 1.1 (bandera) — después de la chimenea hay una llamada en `flagPole` (mástil) con centro en x `cx >= 0` (±0,01), `bottom` −109,8 − s + 0,5·`cx` (±0,5) (apoya en la cumbrera) y `top` igual a ese `bottom` − 21 (±0,5); hay una llamada en `orange` (paño) y una en `cream` (estrella) dentro del paño; el paño sale del mástil hacia la derecha (`left` del paño igual al `right` del mástil, ±0,5) y su `top >=` el `top` del mástil.
- 1.1 (jardín) — todas las llamadas posteriores a la bandera son del jardín, usan solo `soilDark`, `orange`, `yellow`, `coral`, `cream`, `treeLight`, `tree`, `treeShadow`, `lampPost` y `lampHalo`, y el pie (centro en x, `bottom`) de cada llamada en `soilDark`, `treeShadow` y `lampPost` (las que tocan el suelo) cumple `u >= 1.5` o `v >= 1.5`, con `u` y `v` en [0, 2] (fórmulas de la Descripción); hay al menos una llamada en `soilDark` (cantero) y llamadas de flores en al menos 3 de los 4 colores de Flores, cada una dentro de los bounds de alguna llamada en `soilDark`; hay al menos una llamada en cada uno de `treeLight`, `tree` y `treeShadow` (setos).
- 1.1 (farolas) — hay al menos 2 llamadas en `lampHalo`, cada una con alfa 0x66, dibujada justo antes de una llamada en `yellow` (globo) cuyos bounds quedan dentro de los del halo y con el mismo centro (±0,5); por cada globo hay una llamada en `lampPost` (poste) con el mismo centro en x (±0,5), `top` `<=` el centro en y del globo (el poste llega al globo) y dibujada antes que el halo.
- 1.1 (`Picture`) — `paintInaugurated` grabado con `PictureRecorder` produce una `Picture` sin errores.
- 1.3 (anclaje) — las llamadas en `plotSideLight` y `plotSideShadow` tienen los mismos bounds que las de `paintPlotMarked`.
- 1.3 (encuadre y altura) — todos los bounds quedan con `x` en [−64, 64], `top >= −136` y `bottom <= 34`; `stageTopHeight(inaugurated)` es igual al alto real según la definición de T5 (calculado desde los bounds en el test), es `<= 136` y es mayor que `stageTopHeight(roofAndGlass)` (la bandera supera la punta trasera de la cumbrera); los altos de los estados 0 a 6 no cambian.
- 1.1 / 1.3 (los 8) — en `paint_stage_test.dart`, un test que recorre `BuildingStage.values`: `paintStage` y `stageTopHeight` no lanzan para ningún valor y `stageTopHeight(stage) <= 136` para todos; `rg UnimplementedError lib/game/building/stages` no encuentra nada.
- Diseño (tokens) — `chimneyLight`, `chimneyShadow`, `chimneyCap`, `door`, `awningOrangeShadow`, `awningCreamShadow`, `flagPole`, `lampPost` y `lampHalo` (alfa 0x66) valen los hex listados arriba (test con literales, como `ground_layer_test.dart`).
- Diseño — fill only (ningún `Paint` con `style == stroke`); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-18 — Puerta: en el hueco de la ventana del medio de la planta baja de la cara izquierda (`paintGlassWindows(..., omitLeft: {(0, 1)})`; sin el parámetro la salida no cambia). Hoja de `t` 0,44 a 0,62 y 12 px de alto desde el pie de la pared; marco `cream` 0,03 más ancho y 13 px de alto; vidrio arriba (7–10,5 px) y picaporte a la derecha (4–5,5 px).
- 2026-12-18 — Toldo: 0,04 de `t` más ancho que la puerta a cada lado, desde 15 px sobre el pie de la pared, sale 0,12 tile hacia `+v` y baja 4 px; 4 rayas `orange` / `cream` y un canto de 1,2 px por raya en la sombra de su color.
- 2026-12-18 — Techo completo: tejas `orange` en todo el faldón, 5 hileras `roofTileRow` (f = 0,15 … 0,75), cumbrera `roofRidge` de 1,5 px exactamente sobre la línea de la cumbrera (de −20,8 a 20,8), canto del alero en `roofEdge` (f de 0 a 0,05) y canto del hastial en `roofShadow` (los últimos 0,03 de `u`), todo dentro del faldón: sin alero.
- 2026-12-18 — Chimenea: centrada en `u = 0,52` de la cumbrera (x ≈ −10,6, hacia atrás como en la referencia), sección de 0,14 tile; la base toca el faldón en su cara delantera y la tapa queda 8 px sobre la cumbrera; remate `cream` 0,025 tile más chico y 1,2 px más arriba.
- 2026-12-18 — Bandera en el centro de la cumbrera (`tile(0,85; 0,85)`, x = 0): tope del mástil en −134,8, el único punto que entra en 136 con la platea de 4 px. Mástil de 1,2 px, paño de 11 × 7 px con cola en V y estrella de 5 puntas de radio 2,2.
- 2026-12-18 — Jardín: dos canteros `soilDark` de 2,5 px de alto en `v` 1,62–1,82, a cada lado de la puerta, con una flor de cada color; tres setos en `u = 1,72` (`v` 0,5, 0,85 y 1,2) de tres círculos; dos farolas de 24 px en las esquinas del margen delantero (`(0,3; 1,82)` y `(1,82; 0,3)`), con halo de radio 5 y globo de radio 2.
- 2026-12-18 — `paintStage` y `stageTopHeight` quedan exhaustivos sin rama por defecto: un estado nuevo sin dibujo es un error de compilación. Sin `UnimplementedError` en `stages/`.
- 2026-12-18 — En el test de paleta, `roofShadow` no se repite: es el mismo `const` que `awningOrangeShadow` (alias de `fenceCapShadow`) y el analizador rechaza el duplicado en el set.
- 2026-12-18 — `stageTopHeight(inaugurated) == 135`.

**Outcome:**

Hecha. `stages/paint_inaugurated.dart`; `leftWallPoint` y `omitLeft` en `stage_shapes.dart`; tokens de Chimenea, Puerta, Toldo (alias), Bandera y Farola. `indexOfRun` y `callsOf` pasaron a `spy_canvas.dart`. Tests: `paint_inaugurated_test.dart` (17) y el recorrido de los 8 estados en `paint_stage_test.dart`. Los 8 estados renderizados juntos y comparados con "Etapas de obra" y "Edificio inaugurado". `flutter analyze` sin issues; 602 tests pasan.

## T13 — `BuildingComponent` contenedor: `StagePictureComponent` y `showStage`

**Requisitos:** 1.1, 1.3, 1.5, 2.3 (soporte: el cambio de estado que pide la secuencia), 5.2 (soporte: contenedor sin estado)
**Depende de:** T12

**Descripción:**

Convertir `BuildingComponent` en contenedor (design.md, `BuildingComponent` (modificado)): constructor `BuildingComponent({required Plot plot, BuildingStage? stage})`, getter `stage` (nullable) y `void showStage(BuildingStage? stage)`. Ya no dibuja ni graba nada (se quitan su `render`, su `onLoad` con `paintStage(canvas, plotMarked)` de T5, su `picture` y su `onRemove`): su único hijo en esta tarea es un `StagePictureComponent` (`lib/game/building/stage_picture_component.dart`), creado en el constructor con el estado inicial y agregado en `onLoad`, así `stage` y `showStage` funcionan también antes de montar. `stage` y `showStage` delegan en el hijo, que es la única fuente del estado actual. El hijo queda en `position` (0, 0) del contenedor, así su origen es el centro del rombo (el anclaje de los painters, T5); se expone como `@visibleForTesting StagePictureComponent get stagePicture` (lo usan T14–T16).

`StagePictureComponent({BuildingStage? stage, StagePainter painter = paintStage})`, con `typedef StagePainter = void Function(Canvas, BuildingStage)` (el `painter` inyectable es la costura de los tests; en la escena siempre es `paintStage`): getter `stage`, `void show(BuildingStage? stage)` y un mapa `BuildingStage → Picture`. En `render`, si `stage != null` y el mapa no tiene su `Picture`, la graba con `painter` (una sola vez por estado; nunca para un estado que no llegó a dibujarse) y dibuja la del estado actual con `drawPicture`; con `stage == null` no hace ninguna llamada al canvas. `onRemove` libera (`dispose`) todas las `Picture` del mapa y lo vacía; para los tests expone `@visibleForTesting Map<BuildingStage, Picture> get pictures` (vista no modificable). En esta tarea no hay grúa ni obreros (T15, T16).

Tests en `test/game/building/stage_picture_component_test.dart` (nuevo, con un `painter` espía que registra los estados pedidos y un `SpyCanvas` que guarda las `Picture` de `drawPicture`, como el de `building_component_test.dart`) y en `test/game/building/building_component_test.dart`, donde los tres tests de `picture` ("draws nothing before loading", "records its picture once…", "disposes its picture on remove") se reemplazan por los de abajo; los de posición y profundidad se mantienen (el de posición pasa a comprobar también `stage` nullable).

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 (`StagePictureComponent`) — con `stage: structure` y el `painter` espía, el primer `render` llama al painter exactamente una vez, con `structure`, y hace un `drawPicture` con la `Picture` de `pictures[structure]` (`identical`); tras `show(lowerFloors)` el siguiente `render` llama al painter con `lowerFloors` y dibuja `pictures[lowerFloors]`, distinta de la de `structure`. Antes del primer `render` el painter no se llamó.
- 1.1 (caché) — renderizar `structure`, `lowerFloors` y `structure` otra vez (tres `render` cada uno) llama al painter una sola vez por estado (dos llamadas en total) y el tercer tramo dibuja la misma `Picture` (`identical`) que el primero; `show(upperFloors)` seguido de `show(roofAndGlass)` sin `render` en el medio no graba `upperFloors`.
- 1.1 (contenedor) — `BuildingComponent(stage: structure)` tiene `stage == structure` y `stagePicture.stage == structure` antes de montar; `showStage(lowerFloors)` cambia ambos a `lowerFloors`; tras montarlo en un `FlameGame` (`game.ensureAdd`), su único hijo es el `stagePicture`, con `position` (0, 0); con el `paintStage` real, renderizar los 8 valores de `BuildingStage` con `showStage` no lanza.
- 1.3 — `position` del contenedor es (−32, 240) (el centro del rombo de `Plot(6, 7)`, como el test existente) con `stage: null`, con `stage: inaugurated` y después de `showStage` a cada estado.
- 1.5 — `priority` es 15000 (`depthPriority` del centro de la parcela) con cualquier estado inicial y no cambia tras `showStage`; el test existente de árbol delante (`(8, 8)`) y detrás (`(6, 7)`) sigue pasando.
- 5.2 (soporte) — con `stage: null` (contenedor y hijo) `render` no hace ninguna llamada al canvas y el painter nunca se llama; `showStage(plotMarked)` hace que el siguiente `render` grabe y dibuje el estado 0; `showStage(null)` vuelve a no dibujar nada.
- Diseño (memoria) — tras renderizar `structure` y `lowerFloors`, quitar el componente (`onRemove`) deja ambas `Picture` con `debugDisposed` verdadero y `pictures` vacío.
- Sin regresiones — `HabitSiteComponent` sigue sin cambios y crea el edificio con `stage: habit.stage`; los tests de `habit_site_component_test.dart` (`building.stage == plotMarked` tras crear) y `city_app_test.dart` pasan sin cambiar expectativas; `rg "\.picture\b" test/game/building/building_component_test.dart` no encuentra nada; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-18 — `StagePictureComponent` graba con `putIfAbsent` en `render`: un estado que nunca se dibujó no se graba. El constructor usa parámetros con nombre privados de Dart 3.14 (`{this._stage, this._painter = paintStage}`; quien llama escribe `stage:` y `painter:`), por el lint `prefer_initializing_formals`.
- 2026-12-18 — Sin `flame_test` en el proyecto: el test de montaje usa un `GameWidget` con un `FlameGame` vacío y espera el alta con `tester.runAsync(game.ready)`, como el harness de escena.
- 2026-12-18 — El edificio ya muestra el estado del hábito: `HabitSiteComponent` (sin cambios) lo crea con `stage: habit.stage`, así que un hábito guardado con días cumplidos se ve en su etapa al abrir la app.

**Outcome:**

Hecha. `lib/game/building/stage_picture_component.dart` (`StagePainter`, `StagePictureComponent`); `BuildingComponent` es contenedor con `stage`, `showStage` y `stagePicture`. Tests: `stage_picture_component_test.dart` (4) y `building_component_test.dart` (los tres de `picture` reemplazados por 3 nuevos). `flutter analyze` sin issues; 606 tests pasan.

## T14 — `BuildingComponent.setBounce`: escala desde la base

**Requisitos:** 2.1 (rebote), 2.5 (soporte: vuelve a tamaño normal)
**Depende de:** T13

**Descripción:**

Agregar `void setBounce(double x, double y)` a `BuildingComponent` (design.md, `BuildingComponent` (modificado): "scale of the stage picture, from the base"): asigna `stagePicture.scale = Vector2(x, y)` y nada más. El contenedor no se escala: así la grúa y los obreros, que serán hermanos del `stagePicture` (T15, T16), quedan fuera del rebote sin código extra. El pivote de la escala es el origen del `stagePicture` (`position` (0, 0) y ancla `topLeft`, T13), es decir el centro del rombo de la parcela, el mismo anclaje de todos los estados (1.3): todo lo que está por encima crece hacia arriba y el centro del rombo no se mueve (design-system, "Secuencias de cambio de estado", Avance: alto ×1,05, ancho ×1,012, desde la base). La escala vive en el `stagePicture`, que `showStage` no reemplaza (T13: un solo hijo que cambia de estado con `show`), así un cambio de estado no la pisa; volverla a 1 es tarea de quien la puso (`ConstructionSequence` al terminar o en `finishNow`, T21 y T24). Tests en `test/game/building/building_component_test.dart`, grupo `bounce`, con el edificio montado en un `FlameGame` (`game.ensureAdd`) en `Plot(6, 7)` (posición (−32, 240), como los tests existentes) y usando `stagePicture` (T13) y `absolutePositionOf` para pasar puntos del dibujo a coordenadas del mundo.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 (escala) — tras `setBounce(1.012, 1.05)`, `stagePicture.scale` es (1,012; 1,05).
- 2.1 (desde la base) — con `setBounce(1.012, 1.05)`: `stagePicture.absolutePositionOf(Vector2(0, 0))` es (−32, 240), igual que sin rebote (el centro del rombo no se mueve); `absolutePositionOf(Vector2(0, −100))` es (−32, 135) (100 px sobre la base pasan a 105) y `absolutePositionOf(Vector2(50, −100))` es (18,6; 135) (el ancho crece ×1,012) (±0,001).
- 2.1 (solo la `Picture`) — tras `setBounce(1.012, 1.05)`, el contenedor sigue con `scale` (1, 1), `position` (−32, 240) y `priority` 15000.
- 2.1 (sobrevive al cambio de estado) — con `stage: structure`, `setBounce(1.012, 1.05)` y después `showStage(lowerFloors)`: `stagePicture` es el mismo objeto (`identical`) y su `scale` sigue siendo (1,012; 1,05) (en la corrección el rebote llega después del cambio, T3; en el avance también, T2).
- 2.5 (soporte) — `setBounce(1, 1)` después de `setBounce(1.012, 1.05)` deja `stagePicture.scale` exactamente en (1, 1) (`==`, sin tolerancia) y `absolutePositionOf(Vector2(0, −100))` vuelve a (−32, 140).
- Diseño — `flutter analyze` sin issues; los tests previos pasan (los de T13 sin cambiar expectativas).

**Decision log:**

- 2026-12-18 — `setBounce` asigna `stagePicture.scale` y nada más; el pivote es el origen del `stagePicture` (centro del rombo). Sin `flame_test`, los tests montan con `mountBuilding` (un `GameWidget` con `FlameGame` vacío y `tester.runAsync(game.ready)`), extraído del test de montaje de T13, en lugar de `game.ensureAdd`.

**Outcome:**

Hecha. `BuildingComponent.setBounce(x, y)`. 4 tests en el grupo `bounce` de `building_component_test.dart`. `flutter analyze` sin issues; 610 tests pasan.

## T15 — `CraneComponent`: grúa en `structure`, `lowerFloors` y `upperFloors`, `setBoomAngle` y tokens de Grúa

**Requisitos:** 6.3, 6.4 (soporte: la pluma rota alrededor de la torre; el giro en la secuencia lo verifica T21), 1.3 (la grúa también entra en el encuadre de 136 px, "Base y altura")
**Depende de:** T14

**Descripción:**

Crear `lib/game/building/crane_component.dart` con la grúa del material Grúa, atrás a la derecha de la obra como en `sources/screenshots/Etapas de obra@2x.png` (torre vertical con la pluma arriba, que sale hacia la izquierda por encima de la obra, y la contrapluma con el contrapeso hacia la derecha) (design.md, `CraneComponent`; design-system, "Elementos de obra animados", Grúa). Formas simples con los tonos del material, sin arte final. Todas las coordenadas tienen origen en el centro del rombo de la parcela (el anclaje de los painters, T5) y `y` hacia abajo positiva:

- **Painters puros** (testeables con el `SpyCanvas` de T5): `void paintCraneTower(Canvas canvas)` dibuja la torre (cara izquierda `craneLight`, cara derecha `craneShadow`, frente o tapa en `crane`) apoyada en el suelo; `void paintCraneJib(Canvas canvas)` dibuja pluma, contrapluma y contrapeso (`counterweightLight` / `counterweightShadow`) con origen en el pivote; `const Offset craneJibPivot` es el pivote (arriba de la torre), en coordenadas del rombo. Gancho y cable son opcionales y, si se dibujan, usan solo colores del material Grúa (el lienzo los muestra en un tono oscuro que la DS no define).
- **Ubicación:** el pie de la torre (centro en x, `bottom` de su dibujo) queda dentro del rombo de la parcela, en el margen trasero de la huella (`v < footprintMin`, T7) y a la derecha de la esquina derecha de la huella (x > 41,6), así las paredes de los estados 4 y 5 no tapan la torre. Punto exacto (por ejemplo `tile(1.6, 0.1)` = (48; −4,8)), alto de la torre, largo de pluma y contrapluma, y sentido del giro (con `angle` de Flame positivo, horario, una pluma hacia la izquierda sube la punta) quedan en el Decision log, elegidos para que la grúa entre en el encuadre a 0° y a 12°. Como la grúa va detrás de la `Picture`, en `upperFloors` las columnas pueden tapar parte de la pluma; se acepta (placeholder).
- **Componente:** `CraneComponent extends PositionComponent`, en `position` (0, 0) del contenedor; dibuja la torre en su `render` y tiene un hijo `@visibleForTesting PositionComponent get jib` en `position` `craneJibPivot` que dibuja `paintCraneJib`. `void setBoomAngle(double degrees)` asigna `jib.angle = degrees × π / 180` y nada más; la torre no rota.

En `BuildingComponent` (T13/T14), `void setBoomAngle(double degrees)` (design.md): la grúa es hija del contenedor, hermana del `stagePicture` y dibujada antes que él (prioridad menor, por ejemplo −1, porque se agrega después que el `stagePicture`); está solo en `structure`, `lowerFloors` y `upperFloors`. `showStage` la agrega al entrar a esos estados, la quita al salir y, entre dos estados con grúa, conserva la misma instancia (sin reinicio visible en 3→4 y 4→5); el constructor la crea si el estado inicial la tiene y `onLoad` la agrega, igual que el `stagePicture`. `setBoomAngle` la reenvía; sin grúa no hace nada. Se expone `@visibleForTesting CraneComponent? get crane`. `setBounce` (T14) sigue escalando solo el `stagePicture`. La regla de qué estados tienen grúa vive en una función pura `bool stageHasCrane(BuildingStage? stage)` en `crane_component.dart` (la usan `showStage` y la nube de polvo de T19), y el mismo archivo expone `const Rect craneExtent`: un rectángulo en coordenadas del rombo que contiene la grúa entera a 0° y a 12°, para que la nube de T19 la tape en el pico (valores en el Decision log).

Tokens nuevos en `SceneColors` (material Grúa entero con nombre, como Techo en T11): `craneLight` `#FFD45E`, `crane` `#FFC83D` como alias de `yellow` (`static const crane = yellow;`, mismo valor `yellow.300`, sin repetir el literal), `craneShadow` `#E0A820`, `counterweightLight` `#8A7F73` y `counterweightShadow` `#554C43`. Tests en `test/game/building/crane_component_test.dart` (painters con el `SpyCanvas` compartido de T5 y componente montado en un `FlameGame`) y en `building_component_test.dart`, grupo `crane`, con el edificio montado (`game.ensureAdd`) y `game.update(0)` después de cada `showStage` para que se apliquen las altas y bajas de hijos.

En los criterios, "bounds de la pluma a α°" son las cuatro esquinas de cada bounds de `paintCraneJib` rotadas α° (en el sentido del `angle` de Flame) alrededor del origen y trasladadas por `craneJibPivot`, calculadas en el test; "bounds de la grúa a α°" son los de `paintCraneTower` más los de la pluma a α°. Las fórmulas de `(u, v)` son las de T12.

**Criterios de aceptación (trazados desde requirements.md):**

- 6.3 (estados) — con el edificio montado, para cada valor de `BuildingStage` y `null`, tras `showStage` y `game.update(0)` hay exactamente una `CraneComponent` entre los hijos del contenedor y `crane` no es `null` si el estado es `structure`, `lowerFloors` o `upperFloors`; en los otros cinco y con `null` no hay ninguna y `crane` es `null`. Lo mismo al montar un `BuildingComponent(stage: lowerFloors)` (grúa desde el inicio) y uno con `stage: roofAndGlass` (sin grúa).
- 6.3 (misma grúa) — `showStage(structure)`, `setBoomAngle(12)` y después `showStage(lowerFloors)` y `showStage(upperFloors)`: `crane` es el mismo objeto (`identical`) en los tres y `jib.angle` sigue en 12° (la secuencia la devuelve a 0, T21); `showStage(roofAndGlass)` la quita y un `showStage(upperFloors)` posterior crea una nueva con `jib.angle == 0`.
- 6.4 (soporte: giro) — tras `setBoomAngle(12)`, `crane.jib.angle` es 12 × π / 180 (±1e−9), `crane.angle` es 0 (la torre no rota) y `jib.absolutePositionOf(Vector2.zero())` es igual que con la pluma a 0° (rota alrededor del pivote); `setBoomAngle(0)` deja `jib.angle == 0` exactamente. `BuildingComponent.setBoomAngle(12)` hace lo mismo sobre su `crane`; sin grúa (`plotMarked`, `roofAndGlass`, `null`) no lanza y no agrega hijos.
- 6.3 (ubicación) — el pie de la torre (centro en x y `bottom` de la unión de los bounds de `paintCraneTower`) cumple `insideDiamond`, tiene x > 41,6 y `v < 0.2`; `craneJibPivot` está en la punta de la torre: su x dentro del rango en x de la torre y su y entre el `top` de la torre − 0,01 y ese `top` + 8.
- 1.3 (encuadre) — los bounds de la grúa a 0° y a 12° quedan con `top >= −136`, `bottom <= 34` y x en [−64, 64].
- 6.3 (regla y extensión, soporte de T19) — `stageHasCrane` es verdadero para `structure`, `lowerFloors` y `upperFloors` y falso para los otros cinco estados y `null`; `craneExtent` contiene (`rectContains`, ±0,01) cada bounds de la grúa a 0° y a 12° y queda con `top >= −136`, `bottom <= 34` y x en [−64, 64].
- Orden y rebote — con `structure`, en los hijos del contenedor ordenados como los recorre Flame, la grúa va antes que el `stagePicture`; tras `setBounce(1.012, 1.05)`, `crane.scale` es (1, 1) y `crane.absolutePositionOf(Vector2(0, −100))` no cambia.
- Diseño (paleta) — `paintCraneTower` y `paintCraneJib` usan solo `craneLight`, `crane`, `craneShadow`, `counterweightLight` y `counterweightShadow`, con al menos una llamada en `craneLight` y una en `craneShadow` en la torre y al menos una en `counterweightLight` o `counterweightShadow` en la pluma; ningún `Paint` con `style == stroke` (fill only).
- Diseño (tokens) — `craneLight`, `crane`, `craneShadow`, `counterweightLight` y `counterweightShadow` valen los hex listados arriba (test con literales, como `ground_layer_test.dart`) y `SceneColors.crane == SceneColors.yellow`.
- Sin regresiones — los tests de T13 y T14 pasan sin cambiar expectativas salvo el de T13 "su único hijo es el `stagePicture`", que pasa a comprobarse con un estado sin grúa; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-18 — Ubicación: pie de la torre en `tile(1.6, 0.1)` = (48; −4,8), torre de 6 px de ancho (cara izquierda `craneLight`, derecha `craneShadow`) con tapa `crane` en y −120..−118. Pivote `craneJibPivot` = (48, −116).
- 2026-12-18 — Pluma de 80 px hacia la izquierda (3 px de grueso, mitad de arriba `craneLight` y mitad de abajo `craneShadow`), contrapluma de 13 px en `crane` y contrapeso en x 6..13 (`counterweightLight` / `counterweightShadow`). Sin gancho ni cable.
- 2026-12-18 — Sentido: `angle` de Flame positivo (horario) sube la punta izquierda; a 12° la punta queda en y ≈ −133, dentro del encuadre de 136 px. `craneExtent` = `Rect.fromLTRB(-34, -135.5, 62.5, -3)`.
- 2026-12-18 — La grúa entra con `priority` −1, así queda antes del `stagePicture` aunque se agregue después; `showStage` la agrega o la quita solo si el contenedor ya está cargado (antes de montar, `onLoad` la agrega). En lugar de `game.update(0)`, los tests esperan las altas y bajas con `tester.runAsync(game.ready)`, igual que en T13 y T14.
- 2026-12-18 — Revisión visual de `structure`, `lowerFloors` y `upperFloors` a 0° y a 12°: la torre va atrás a la derecha de la obra, la pluma pasa por encima y en `upperFloors` las columnas tapan parte de la pluma (lo acepta la tarea).

**Outcome:**

Hecha. `lib/game/building/crane_component.dart` (`stageHasCrane`, `craneJibPivot`, `craneExtent`, `paintCraneTower`, `paintCraneJib`, `CraneComponent` con `jib` y `setBoomAngle`); `BuildingComponent` con `crane` y `setBoomAngle`; 5 tokens de Grúa en `SceneColors`. Tests: `crane_component_test.dart` (7) y el grupo `crane` de `building_component_test.dart` (5). `flutter analyze` sin issues; 622 tests pasan.

## T16 — `WorkersComponent`: obreros en los estados 0 a 6 con pose a / b

**Requisitos:** 6.1, 6.2, 6.5, 1.3 (soporte: los obreros también entran en el encuadre)
**Depende de:** T15 (orden de hijos del contenedor y tokens de Grúa que reutiliza el casco)

**Descripción:**

Crear `lib/game/building/workers_component.dart` con los obreros del material Obrero (design.md, `CraneComponent`, `WorkersComponent`; design-system, "Elementos de obra animados", Obrero: figura de 9×12 px con casco, chaleco con franja, piel y pantalón; pose b de 12×18 px, mismo cuerpo con el brazo arriba y martillo, con 1 px de salto; alternan cada 0,5 s y no caminan). Formas simples con los tonos del material, sin arte final. Coordenadas con origen en el centro del rombo de la parcela (el anclaje de los painters, T5) e `y` hacia abajo positiva; las fórmulas de `(u, v)` son las de T12.

- **Pose pura:** `enum WorkerPose { a, b }` y `WorkerPose workerPoseAt(double seconds)`: `a` si `seconds % 1 < 0.5`, si no `b` (en bucle).
- **Painter puro** (testeable con el `SpyCanvas` de T5, que no registra `translate`, por eso recibe el pie): `void paintWorker(Canvas canvas, Offset feet, WorkerPose pose)`. `feet` es el centro del borde de abajo de la figura en la pose a. Pose a: dibujo de 9 × 12 px con `bottom` en `feet.dy`, centrado en `feet.dx`. Pose b: dibujo de 12 × 18 px (el brazo y el martillo agregan alto y ancho hacia un costado) con todo el dibujo subido 1 px (`bottom` en `feet.dy − 1`); el cuerpo (casco, chaleco, piel de la cara y pantalón) es el de la pose a trasladado (0, −1). Casco en `workerHelmetLight` / `workerHelmet` / `workerHelmetShadow`, chaleco en `orange` / `workerVestShadow` con franja `cream`, piel en `workerSkinLight` / `workerSkinShadow`, pantalón en `workerPants` / `workerPantsShadow`, ojos (y en la pose b el martillo) en `workerInk`. Reparto exacto de piezas y lado del brazo en el Decision log.
- **Ubicación:** `const List<Offset> workerFeet` con dos pies fijos en el margen delantero de la parcela, delante de la huella del edificio (cada pie cumple `u >= 1.5` o `v >= 1.5`, con `u` y `v` en [0, 2], como el jardín de T12), separados para que las dos figuras en pose b no se superpongan. Puntos exactos en el Decision log (por ejemplo, uno a cada lado del frente). Que en el estado 0 queden cerca de las estacas o el cartel se acepta (placeholder; los obreros siempre van delante de la `Picture`).
- **Componente:** `WorkersComponent extends PositionComponent`, en `position` (0, 0) del contenedor. Suma `dt` a su tiempo propio en `update(dt)`, expone `WorkerPose get pose => workerPoseAt(tiempo)` y en `render` llama `paintWorker(canvas, feet, pose)` para cada pie de `workerFeet` (dibujo directo: son unas pocas formas por frame). No lee `reduceMotionProvider` (T17).

En `BuildingComponent` (T13–T15): los obreros son hijos del contenedor, hermanos del `stagePicture` y de la grúa, con prioridad mayor que la del `stagePicture` (por ejemplo 1, contra el 0 del `stagePicture` y el −1 de la grúa), así se dibujan delante de la obra. Están de `plotMarked` a `roofAndGlass`: `showStage` los agrega al entrar a esos estados, los quita al pasar a `inaugurated` o `null` y, entre dos estados con obreros, conserva la misma instancia (el bucle no se reinicia en cada avance); el constructor los crea si el estado inicial los tiene y `onLoad` los agrega, igual que la grúa. Se expone `@visibleForTesting WorkersComponent? get workers`. `setBounce` (T14) sigue escalando solo el `stagePicture`.

Tokens nuevos en `SceneColors` (material Obrero entero con nombre, sin repetir ningún literal; la luz del chaleco y la franja reutilizan `orange` y `cream`, como Techo y Toldo en T11–T12):

- Casco: `workerHelmetLight = craneLight` (`#FFD45E`), `workerHelmet = crane` (`#FFC83D`, `yellow.300`) y `workerHelmetShadow = craneShadow` (`#E0A820`), alias de T15.
- Chaleco: `workerVestShadow = fenceCapShadow` (`#D9701A`, T6).
- Piel: `workerSkinLight` `#F0B98D` y `workerSkinShadow` `#D99A6C` (nuevos).
- Pantalón: `workerPants = scaffoldPole` (`#7A6F63`, `neutral.700`, T9) y `workerPantsShadow` `#5E554B` (nuevo; las ruedas del camión de T18 lo reutilizan como alias).
- Ojos y martillo: `workerInk = lampPost` (`#2B231D`, T12).

Se eligen alias con nombre de material en vez de renombrar `scaffoldPole` a un token genérico: así T9 y sus tests no cambian, y cada material sigue leyéndose por su nombre (mismo criterio que `roofShadow = fenceCapShadow` en T11). Tests en `test/game/building/workers_component_test.dart` (pose, painter con el `SpyCanvas` compartido de T5 y componente montado en un `FlameGame`) y en `building_component_test.dart`, grupo `workers`, con el edificio montado (`game.ensureAdd`) y `game.update(0)` después de cada `showStage`.

En los criterios, "la figura" de un pie es la unión de los bounds de las llamadas de `paintWorker` para ese pie y esa pose.

**Criterios de aceptación (trazados desde requirements.md):**

- 6.1 (pose pura) — `workerPoseAt` da `a` en 0, 0,49, 1,0, 1,49 y 10,0; `b` en 0,5, 0,99, 1,5 y 10,5.
- 6.1 (pose a) — `paintWorker(spy, feet, a)` con `feet` (10, 20): la figura mide 9 × 12 (±0,01), su `bottom` es 20 y su centro en x es 10 (±0,01); hay al menos una llamada en un tono de casco, una en `orange` o `workerVestShadow`, una en `cream` (franja), una en `workerSkinLight` o `workerSkinShadow`, una en `workerPants` o `workerPantsShadow` y una en `workerInk` (ojos).
- 6.1 (pose b) — `paintWorker(spy, feet, b)` con el mismo `feet`: la figura mide 12 × 18 (±0,01) y su `bottom` es 19 (1 px de salto); las llamadas de la pose b en tonos de casco y de pantalón son, en el mismo orden, las de la pose a con cada bounds trasladado (0, −1) (±0,01) (mismo cuerpo); hay al menos una llamada en `workerInk` cuyo `top` es menor que el `top` del casco (el martillo arriba).
- 6.1 (componente) — montado en un `FlameGame`, `pose` es `a` al inicio; tras `update(0.5)` es `b` y la figura de cada pie, renderizada con el `SpyCanvas`, mide 18 de alto; tras otro `update(0.5)` vuelve a `a` y mide 12.
- 6.1 / 6.2 (estados) — con el edificio montado, para cada valor de `BuildingStage` y `null`, tras `showStage` y `game.update(0)` hay exactamente un `WorkersComponent` entre los hijos del contenedor y `workers` no es `null` de `plotMarked` a `roofAndGlass`; en `inaugurated` y con `null` no hay ninguno y `workers` es `null`. Lo mismo al montar un `BuildingComponent(stage: excavation)` (con obreros desde el inicio) y uno con `stage: inaugurated` (sin obreros).
- 6.1 (mismo bucle) — con `BuildingComponent(stage: structure)` montado, `game.update(0.3)`, `showStage(lowerFloors)` y `game.update(0.3)`: `workers` es el mismo objeto (`identical`) y su `pose` es `b` (0,6 s acumulados, sin reinicio); `showStage(inaugurated)` lo quita y un `showStage(roofAndGlass)` posterior crea uno nuevo con `pose` `a`.
- 6.1 (ubicación) — `workerFeet` tiene 2 pies; cada uno cumple `u >= 1.5` o `v >= 1.5`, con `u` y `v` en [0, 2] (delante de la huella, dentro del rombo); las figuras en pose b de los dos pies no se superponen.
- 6.5 — tras 10 s de `update` (en pasos de 0,1), `workers.position` sigue en (0, 0), `workerFeet` es el mismo, y el centro en x del pantalón de cada figura es igual en pose a y en pose b (±0,01): el salto es solo vertical, de 1 px, y nadie camina.
- 1.3 (encuadre) — las figuras en ambas poses, en los dos pies, quedan con x en [−64, 64], `top >= −136` y `bottom <= 34`.
- Orden y rebote — con `structure`, en los hijos del contenedor ordenados como los recorre Flame, el orden es grúa, `stagePicture`, obreros; con `plotMarked`, `stagePicture` y después obreros. Tras `setBounce(1.012, 1.05)`, `workers.scale` es (1, 1) y `workers.absolutePositionOf(Vector2(0, −100))` no cambia.
- Diseño (paleta) — `paintWorker` en ambas poses usa solo `workerHelmetLight`, `workerHelmet`, `workerHelmetShadow`, `orange`, `workerVestShadow`, `cream`, `workerSkinLight`, `workerSkinShadow`, `workerPants`, `workerPantsShadow` y `workerInk`; ningún `Paint` con `style == stroke` (fill only).
- Diseño (tokens) — los nueve tokens valen los hex listados arriba (test con literales, como `ground_layer_test.dart`); `workerHelmetLight == craneLight`, `workerHelmet == crane`, `workerHelmetShadow == craneShadow`, `workerVestShadow == fenceCapShadow`, `workerPants == scaffoldPole` y `workerInk == lampPost`; en `lib/game/terrain/scene_colors.dart`, `rg -c` de cada literal `0xFFFFD45E`, `0xFFFFC83D`, `0xFFE0A820`, `0xFFD9701A`, `0xFF7A6F63` y `0xFF2B231D` da 1 (sin duplicar literales).
- Sin regresiones — los tests de T13–T15 pasan sin cambiar expectativas salvo el de T13 "su único hijo es el `stagePicture`" (en T15 pasó a un estado sin grúa), que pasa a comprobarse con `inaugurated`, el único estado sin grúa ni obreros; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-19 — Pose a (coordenadas desde el pie, `x` −4,5..4,5, `y` −12..0): casco con domo `workerHelmetLight` (−3,5..1) y `workerHelmetShadow` (1..3,5) en `y` −12..−10 y ala `workerHelmet` de 9 px en −10..−9; cara `workerSkinLight` 5 px en −9..−6,5 con dos ojos `workerInk` de 1 × 1; chaleco `orange` a la izquierda y `workerVestShadow` a la derecha en −6,5..−3, con franja `cream` de 7 × 0,8 en −5..−4,2; pantalón: cadera `workerPants` en −3..−2, pierna izquierda `workerPants` y derecha `workerPantsShadow`; manos a los costados (izquierda `workerSkinLight`, derecha `workerSkinShadow`), que con el ala dan los 9 px de ancho.
- 2026-12-19 — Pose b: el mismo cuerpo (casco, cara, ojos, chaleco, pantalón y mano izquierda) subido 1 px, en el mismo orden. Brazo levantado del lado derecho (el de sombra): manga `workerVestShadow` (3,5..5), mano `workerSkinShadow` arriba, mango `workerInk` y cabeza del martillo `workerInk` de 6 × 2 (1,5..7,5) sobre el casco. Figura de 12 × 18: `x` −4,5..7,5, `y` −19..−1.
- 2026-12-19 — `workerFeet` = (24, 12) = `tile(1.75, 1.0)` y (−24, 12) = `tile(1.0, 1.75)`: uno a cada lado de la esquina delantera de la huella, por dentro del cerco (u o v = 1,88). Separados 48 px; en la pose b las figuras van de −28,5 a −16,5 y de 19,5 a 31,5, sin superponerse.
- 2026-12-19 — La regla de qué estados tienen obreros vive en `bool stageHasWorkers(BuildingStage? stage)` en `workers_component.dart`, como `stageHasCrane`. Los obreros entran con `priority` 1 (grúa −1, `stagePicture` 0).
- 2026-12-19 — Como en T15, en lugar de `game.update(0)` los tests esperan las altas y bajas con `tester.runAsync(game.ready)`; el tiempo de los obreros avanza con `game.update(dt)`. El test de literales lee `scene_colors.dart` y cuenta las líneas con cada literal (equivale a `rg -c`).

**Outcome:**

Hecha. `lib/game/building/workers_component.dart` (`stageHasWorkers`, `WorkerPose`, `workerPoseAt`, `workerFeet`, `paintWorker`, `WorkersComponent` con `pose`); `BuildingComponent` con `workers`; 9 tokens de Obrero en `SceneColors` (6 alias y 3 nuevos). Tests: `workers_component_test.dart` (11) y el grupo `workers` de `building_component_test.dart` (5); el test de T13 "su único hijo es el `stagePicture`" pasa a `inaugurated`. `flutter analyze` sin issues; 638 tests pasan.

## T17 — `reduceMotionProvider` y obreros quietos en la pose a

**Requisitos:** 8.2
**Depende de:** T16 (`WorkersComponent`, su `pose` y el manejo de obreros en `showStage`)

**Descripción:**

Crear `lib/game/motion/reduce_motion_provider.dart` con `ReduceMotion extends Notifier<bool>` (`build` devuelve `false`, `void set(bool value) => state = value`) y `reduceMotionProvider = NotifierProvider<ReduceMotion, bool>(ReduceMotion.new)` (design.md, `reduceMotionProvider`), con el mismo patrón que `cameraViewProvider`.

El valor llega a los obreros **por parámetro, no por `RiverpodComponentMixin`**: ese mixin hace `findGame()! as RiverpodGameMixin` en `onMount` (`flame_riverpod` 5.5.5, `consumer.dart:85`), así que un `WorkersComponent` o `BuildingComponent` con el mixin no se podría montar en el `FlameGame` simple que usan los tests de T13–T16. La cadena es:

- **`WorkersComponent`:** campo `bool reduceMotion` (por defecto `false`). `pose` pasa a ser `reduceMotion ? WorkerPose.a : workerPoseAt(tiempo)`; `render` ya dibuja con `pose` (T16), así que no cambia. El tiempo propio se sigue sumando aunque `reduceMotion` sea `true`: al volver a `false`, la pose es la que corresponde al tiempo acumulado (no se reinicia el bucle). Sigue sin leer providers.
- **`BuildingComponent`:** campo `bool reduceMotion` (por defecto `false`) con setter que lo guarda y lo copia al `workers` actual si hay; `showStage`, el constructor y cualquier otro punto que cree un `WorkersComponent` (T16) le pasan el valor guardado, así un obrero creado después (por ejemplo, `null → plotMarked` en T26, o `inaugurated → roofAndGlass`) nace con el valor vigente.
- **`HabitSiteComponent`** (ya tiene `RiverpodComponentMixin`): guarda en un campo privado el `BuildingComponent` que agrega (`_addBuilding`, que T25 y T26 reutilizan), le pone `reduceMotion = ref.read(reduceMotionProvider)` al crearlo, y registra en `onMount`, antes de `super.onMount()` (como el `listen` existente), `addToGameWidgetBuild(() => ref.listen(reduceMotionProvider, (_, value) => _building?.reduceMotion = value))`.

Tests en `test/game/motion/reduce_motion_provider_test.dart` (`ProviderContainer.test()`), en `test/game/building/workers_component_test.dart` y `building_component_test.dart` (grupo `reduce motion`, con `FlameGame` simple y `game.update`, como T16), y en `test/game/plot/habit_site_component_test.dart` (grupo `reduce motion`, con `pumpCityGame`, `initialHabitProvider.overrideWithValue` con un hábito guardado de 3 días y `containerOf(tester).read(reduceMotionProvider.notifier).set(...)`; para el caso "ya activo al montar", un override de `reduceMotionProvider` que arranca en `true`, forma exacta en el Decision log).

**Criterios de aceptación (trazados desde requirements.md):**

- Diseño (provider) — `reduceMotionProvider` vale `false` al crearse; `set(true)` lo cambia a `true` y notifica exactamente una vez a un `container.listen`; un segundo `set(true)` no vuelve a notificar.
- 8.2 (obreros) — un `WorkersComponent` montado con `reduceMotion = true` tiene `pose == a` tras `update` acumulados de 0,5 s, 1,5 s y 10,5 s, y la figura de cada pie renderizada con el `SpyCanvas` mide 12 de alto (pose a) en esos tres momentos; con `reduceMotion = false` sigue alternando como en T16 (`b` a 0,5 s).
- 8.2 (retoma) — con `reduceMotion = true` y `update(0.5)`, `pose` es `a`; al poner `reduceMotion = false` (sin más `update`), `pose` es `b` (0,5 s acumulados, el bucle no se reinició); y al volver a `true`, `a` otra vez.
- 8.2 (contenedor) — con `BuildingComponent(stage: structure)` montado, `reduceMotion = true` deja `workers!.reduceMotion` en `true`; `showStage(inaugurated)` y después `showStage(roofAndGlass)` crean un obrero nuevo que nace con `reduceMotion == true`; lo mismo para `BuildingComponent()` sin estado con `reduceMotion = true` y luego `showStage(plotMarked)`. Con `reduceMotion = false` en el contenedor, el obrero nuevo nace en `false`.
- 8.2 (escena) — con `pumpCityGame` y un hábito guardado de 3 días: `set(true)`, `tester.pump()` y `game.update(0.5)` → los obreros del edificio están en la pose a; `set(false)`, `tester.pump()` → `workers!.reduceMotion` es `false` y vuelven a alternar (la `pose` antes y después de un `game.update(0.5)` adicional es distinta). Con el provider en `true` desde antes de montar, el edificio del hábito guardado nace con `reduceMotion == true` y sus obreros quedan en la pose a tras `game.update(0.5)`.
- Diseño (capas) — `lib/game/motion/` no importa nada de `lib/ui/`; `WorkersComponent` y `BuildingComponent` no importan `flame_riverpod` ni `reduce_motion_provider.dart`; `flutter analyze` sin issues; los tests previos pasan (incluidos los de T13–T16 sin cambiar expectativas, porque `reduceMotion` arranca en `false`).

**Decision log:**

- 2026-12-19 — Override "ya activo al montar": `reduceMotionProvider.overrideWith(_ReduceMotionOn.new)`, con `class _ReduceMotionOn extends ReduceMotion { bool build() => true; }` en el test. Un `Notifier` no deja fijar el estado antes de `build`, así que la subclase es la forma más corta de que arranque en `true`.
- 2026-12-19 — En `BuildingComponent`, `_newWorkers` sigue siendo estático (lo usa la lista de inicialización del constructor) y recibe `{bool reduceMotion = false}`; el constructor no lo pasa porque el campo arranca en `false`, y `showStage` le pasa el valor guardado. El setter `reduceMotion` guarda el valor y lo copia al `workers` actual.
- 2026-12-19 — El hábito guardado de 3 días de los tests de escena es `Habit.restore` con los días 1 a 3 de diciembre de 2026 (estado `structure`, con obreros). El edificio se busca como el único `BuildingComponent` del mundo, tras un `tester.pump()` extra para que se monte.

**Outcome:**

Hecha. `lib/game/motion/reduce_motion_provider.dart` (`ReduceMotion`, `reduceMotionProvider`); `WorkersComponent.reduceMotion` (pose a fija, el tiempo sigue corriendo); `BuildingComponent.reduceMotion` (llega a los obreros actuales y a los nuevos); `HabitSiteComponent` guarda `_building`, le pone el valor al crearlo y escucha el provider. Tests: `reduce_motion_provider_test.dart` (2), grupo `reduce motion` en `workers_component_test.dart` (3), `building_component_test.dart` (3) y `habit_site_component_test.dart` (2). `flutter analyze` sin issues; la suite completa pasa.

## T18 — `TruckComponent`: camión desde la derecha, por el pasto

**Requisitos:** 2.6, 2.1 (soporte: la caja que se levanta)
**Depende de:** T5 (`SpyCanvas` compartido y `tile`), T8 (`steelLight` / `steel` / `steelShadow`), T11 (`glassLight` / `glassShadow`), T16 (`workerPants` / `workerPantsShadow`; `fenceCapShadow` llega con T6, antes). No usa `sequence_timeline.dart`: recibe números.

**Descripción:**

Crear `lib/game/building/truck_component.dart` con el camión volcador (design.md, `TruckComponent`; design-system, "Elementos de obra animados", Camión volcador: huella de 1 × 0,5 tile, unos 48 × 38 px, cabina, caja y ruedas; lámina `sources/screenshots/Elementos de obra animados@2x.png`, donde el camión va con la cabina hacia abajo a la izquierda y la caja detrás). Formas simples con los tonos del material, sin arte final. Mismo patrón que la grúa de T15 (painters puros + componente con un hijo que rota):

- **Recorrido puro:** coordenadas `(u, v)` de `tile` relativas a la parcela (de 0 a 2 por eje, como T7–T16). `const Offset truckStartUV` (`progress` 0) y `const Offset truckParkedUV` (`progress` 1) son el centro de la huella; `Offset truckUVAt(double progress)` interpola en línea recta entre ambos (`progress` en [0, 1]; la curva de aceleración no vive acá sino en `sequenceFrame`, T2). La huella mide 0,5 tile en `u` y 1 tile en `v` (el largo va a lo largo del recorrido): el camión anda por una recta de `u` constante, a la derecha del lado delantero-derecho del rombo (`u = 2`), sobre el pasto, sin camino. Valores de partida, los de la lámina: `truckParkedUV = (2.3, 0.55)` y `truckStartUV = (2.3, −0.9)`; los definitivos quedan en el Decision log y deben cumplir los criterios de abajo. Limitación aceptada (requirements 2.6; `decisions.md` 2026-12-17): en parcelas pegadas al borde del mapa el recorrido puede salir del terreno; no se corrige acá (los criterios solo exigen quedar dentro del mapa con `Plot(7, 7)`). Llega avanzando (de `v` menor a mayor) y se va marcha atrás por la misma recta: la secuencia baja `progress` de 1 a 0 (T2), así que la salida usa la misma función.
- **Painters puros** (testeables con el `SpyCanvas` de T5), con origen en el centro de la huella en el suelo e `y` hacia abajo positiva: `void paintTruckBody(Canvas canvas)` dibuja ruedas con llanta, chasis y cabina con ventanas; `void paintTruckBed(Canvas canvas)` dibuja la caja con origen en la bisagra; `const Offset truckBedHinge` es la bisagra (el extremo trasero de la caja, el más lejano a la cabina), en coordenadas de la huella. Sombra de contacto opcional; si se dibuja, con `SceneColors.contactShadow`.
- **Componente:** `TruckComponent extends PositionComponent` con la interfaz de design.md: `TruckComponent({required Plot plot})` y `void apply(double progress, double bedTilt)`. `position` = centro del rombo de la parcela en el mundo (el mismo que `BuildingComponent`) + la proyección de `truckUVAt(progress)` (`x = (u − v) × 32`, `y = (u + v) × 16 − 32`, relativo al centro del rombo); nace con `apply(0, 0)`. Dibuja `paintTruckBody` en su `render` y tiene un hijo `@visibleForTesting PositionComponent get bed` en `position` `truckBedHinge` que dibuja `paintTruckBed`; `apply` asigna `bed.angle` = `bedTilt` × π / 180 con el signo que levanta el extremo delantero de la caja (el de la cabina), elegido en el Decision log. La cabina no rota. No fija su prioridad ni lee providers: la prioridad (`building.priority + 1`) y el alta/baja los pone `ConstructionSequence` (T21).

Tokens nuevos en `SceneColors`, todos alias con nombre del material Camión (sin ningún literal nuevo, como Obrero en T16):

- Cabina: `truckCab = orange` (`#FF8A2B`, `primary.500`) y `truckCabShadow = fenceCapShadow` (`#D9701A`, T6); ventanas `truckGlass = glassLight` (`#8EC5D6`) y `truckGlassShadow = glassShadow` (`#7BB0C2`) (T11).
- Caja (mismo material que el Acero, T8): `truckBedLight = steelLight` (`#B7C2CA`), `truckBed = steel` (`#9AA7B1`) y `truckBedShadow = steelShadow` (`#7F8E9A`).
- Ruedas: `truckWheel = workerPants` (`#7A6F63`, `neutral.700`) y `truckWheelShadow = workerPantsShadow` (`#5E554B`) (T16); llanta `truckRim = cream` (`#FFF8EE`, `neutral.50`).

Tests en `test/game/building/truck_component_test.dart`: recorrido y painters con el `SpyCanvas` compartido de T5; componente montado en un `FlameGame` con `game.ensureAdd`, con `Plot(7, 7)`.

En los criterios, "huella a `progress` p" son las 4 esquinas `(u, v)` del rectángulo de 0,5 × 1 tile centrado en `truckUVAt(p)`; "el rombo" es `u` y `v` en [0, 2]; "bounds de la caja a α°" son las 4 esquinas de cada bounds de `paintTruckBed` rotadas α° (en el sentido del `angle` de Flame) alrededor del origen y trasladadas por `truckBedHinge`, calculadas en el test, como la pluma de T15.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.6 (llegada desde la derecha) — la huella a `progress` 0 queda entera fuera del rombo (cada esquina con `u > 2` o `v < 0`) y entera a la derecha de su esquina derecha: la `x` proyectada de cada esquina es mayor que 64.
- 2.6 (frenado junto a la parcela) — la huella a `progress` 1 no pisa el rombo (cada esquina con `u >= 2`), está pegada a él (el menor `u` de la huella es como mucho 2,25) y su `v` queda dentro de [0, 2] (junto al lado derecho, no pasado de la esquina delantera).
- 2.6 (recta, sobre el pasto) — muestreando `progress` cada 0,05: `truckUVAt` tiene la misma `u` en todas las muestras, su `v` crece en forma estrictamente monótona, ninguna huella pisa el rombo, y con `Plot(7, 7)` todas las huellas quedan dentro del mapa (`plot.x + u` y `plot.y + v` de cada esquina en [0, 16]).
- 2.6 (componente y salida) — montado con `Plot(7, 7)`: tras `apply(p, 0)` con p en 0, 0,5 y 1, `position` es el centro del rombo de la parcela (`tileToWorld(Point(8, 8))`) más la proyección de `truckUVAt(p)` (±1e−9); `apply(0.4, 0)` después de `apply(1, 18)` da la misma `position` que `apply(0.4, 0)` desde el inicio (se va por donde vino). Recién creado, la `position` es la de `progress` 0.
- 2.1 (caja) — tras `apply(1, 18)`, `bed.angle` es 18 × π / 180 en valor absoluto (±1e−9) y `angle` del componente es 0 (la cabina no rota); `apply(1, 0)` deja `bed.angle == 0` exactamente. Con los bounds de la caja a 18°, la esquina más lejana a la bisagra queda más arriba (`y` menor) que la misma esquina a 0° (sube el extremo de la cabina) y la bisagra no se mueve.
- Diseño (tamaño) — la unión de los bounds de `paintTruckBody` y de la caja a 0° mide de 44 a 52 de ancho y de 34 a 42 de alto ("unos 48 × 38 px").
- Diseño (paleta) — `paintTruckBody` usa solo `truckCab`, `truckCabShadow`, `truckGlass`, `truckGlassShadow`, `truckWheel`, `truckWheelShadow`, `truckRim` y, si hay sombra de contacto, `contactShadow`, con al menos una llamada en cada uno de `truckCab`, `truckCabShadow`, `truckGlass` o `truckGlassShadow`, `truckWheel` o `truckWheelShadow`, y `truckRim`; `paintTruckBed` usa solo `truckBedLight`, `truckBed` y `truckBedShadow`, con al menos una llamada en `truckBedLight` y una en `truckBedShadow`; ningún `Paint` con `style == stroke` (fill only).
- Diseño (tokens) — `truckCab == orange`, `truckCabShadow == fenceCapShadow`, `truckGlass == glassLight`, `truckGlassShadow == glassShadow`, `truckBedLight == steelLight`, `truckBed == steel`, `truckBedShadow == steelShadow`, `truckWheel == workerPants`, `truckWheelShadow == workerPantsShadow` y `truckRim == cream`, y valen los hex listados arriba (test con literales, como `ground_layer_test.dart`); en `lib/game/terrain/scene_colors.dart`, `rg -c` de cada literal `0xFFFF8A2B`, `0xFFD9701A`, `0xFF8EC5D6`, `0xFF7BB0C2`, `0xFFB7C2CA`, `0xFF9AA7B1`, `0xFF7F8E9A`, `0xFF7A6F63` y `0xFF5E554B` da 1 (sin duplicar literales).
- Sin regresiones — `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-19 — Recorrido: se quedan los valores de la lámina, `truckStartUV = (2.3, −0.9)` y `truckParkedUV = (2.3, 0.55)`, con `truckUVAt` como `Offset.lerp` lineal. A `progress` 0 la esquina de la huella con menor `x` proyectada queda en x = 78,4 (> 64); a `progress` 1 la huella va de `u` 2,05 a 2,55 y de `v` 0,05 a 1,05. Con `Plot(7, 7)` el recorrido queda entre los tiles 5,6 y 9,55, dentro del mapa.
- 2026-12-19 — Forma (coordenadas `(du, dv)` desde el centro de la huella y alto `h` sobre el suelo): la cabina mira a +`v` (abajo a la izquierda) y ocupa `dv` 0,15..0,5 con `h` 3..18 (frente `truckCab`, costado `truckCabShadow`, techo `truckCab`, parabrisas `truckGlass` en el frente y ventana `truckGlassShadow` en el costado); chasis `truckWheelShadow` en el costado bajo la caja (`h` 3..6); dos ruedas `truckWheel` de Ø 7 con llanta `truckRim` de Ø 3 en el costado visible, apoyadas en el suelo. Caja en `dv` −0,5..0,1 con `h` 6..18: costado `truckBedShadow`, borde de arriba `truckBedLight` y fondo `truckBed`. Sin sombra de contacto. Medida total con la caja baja: 48 × 39,1 px.
- 2026-12-19 — Bisagra `truckBedHinge` = (16, −14), el centro del borde de abajo de la parte trasera de la caja (`dv` −0,5, `h` 6). Signo: `bed.angle = +bedTilt × π / 180`; el `angle` positivo de Flame (horario) sube el extremo de la caja que apunta abajo a la izquierda, el de la cabina. Se comprobó que con el signo contrario el test "el extremo de la cabina sube" falla.
- 2026-12-19 — Como en T15 y T16, en lugar de `game.ensureAdd` los tests montan el camión con `GameWidget` y esperan las altas con `tester.runAsync(game.ready)`. El test del extremo de la caja rota las esquinas con el `bed.angle` real del componente, así el signo elegido es el que se prueba. El test de literales lee `scene_colors.dart` y cuenta las líneas con cada literal (equivale a `rg -c`).

**Outcome:**

Hecha. `lib/game/building/truck_component.dart` (`truckStartUV`, `truckParkedUV`, `truckUVAt`, `truckBedHinge`, `paintTruckBody`, `paintTruckBed`, `TruckComponent` con `bed` y `apply`); 10 tokens de Camión en `SceneColors`, todos alias. Tests: `truck_component_test.dart` (10). `flutter analyze` sin issues; 650 tests pasan.

## T19 — `DustCloudComponent`: polvo con semilla que tapa la parcela, el alto mayor y la grúa

**Requisitos:** 2.4, 6.3 (soporte: en el pico la nube también tapa la grúa, así en 5 → 6 se va debajo del polvo y en 2 → 3 aparece debajo), 2.1 (soporte: el polvo nace junto a las ruedas del camión estacionado)
**Depende de:** T2 (`DustPhase`), T12 (`stageTopHeight` total), T15 (`stageHasCrane`, `craneExtent`), T18 (`truckParkedUV` y la huella del camión; `soil`, `soilStripe` y `fenceShadow` llegan con T6, antes)

**Descripción:**

Crear `lib/game/building/dust_cloud_component.dart` con la nube de polvo (design.md, `DustCloudComponent`; design-system, "Nube de polvo"): círculos de los cuatro tonos del material Polvo, sin contorno, con posiciones, tamaños y tonos sacados de `SeededRandom` con semilla fija. Coordenadas con origen en el centro del rombo de la parcela (el anclaje de los painters, T5) e `y` hacia abajo positiva; las fórmulas de `(u, v)` son las de T12.

- **Qué tapa (puro):** `double dustCoverHeight(BuildingStage? from, BuildingStage to)` = `max(stageTopHeight(from), stageTopHeight(to))`, con `from == null` contando 0 (sin suponer qué estado es más alto: `upperFloors` puede superar a `roofAndGlass` por las columnas); `bool dustCoversCrane(BuildingStage? from, BuildingStage to)` = `stageHasCrane(from) || stageHasCrane(to)` (T15).
- **Círculos (puro):** `class DustCircle { Offset center; double radius; Color color; }` (inmutable, igualdad por valor) y `List<DustCircle> dustCircles(DustPhase phase, double spread, {required double coverHeight, required bool coverCrane})`:
  - `rising`: 4 a 6 círculos de Ø 11–19 px junto a las ruedas del camión estacionado (huella de T18 a `progress` 1, centrada en `truckParkedUV`); `spread` puede hacerlos crecer dentro de ese rango.
  - `peak`: círculos de Ø 60–68 px en filas apiladas desde el suelo que tapan la **zona a cubrir** (definida en los criterios): la parcela, todo el alto `coverHeight` y, con `coverCrane`, `craneExtent`.
  - `fading`: los mismos círculos del pico (mismo orden y tono), con Ø 70–78 px y el centro subiendo unos 9 px a medida que `spread` va de 0 a 1.
  - `none`: lista vacía.
  Semilla, reparto de filas y curvas de crecimiento y subida en el Decision log.
- **Componente:** `DustCloudComponent({required Plot plot, required BuildingStage? from, required BuildingStage to})` calcula `coverHeight` y `coverCrane` con las funciones de arriba (expuestos como `@visibleForTesting`); `position` = centro del rombo de la parcela en el mundo (el mismo que `BuildingComponent` y `TruckComponent`); nace en `none`. `void apply(DustPhase phase, double spread, double opacity)` guarda el cuadro; `render` dibuja con `drawCircle` cada círculo de `dustCircles` en su tono con alfa `opacity`; con `none` u `opacity == 0` no dibuja. No fija su prioridad ni lee providers: la prioridad (`building.priority + 2`) y el alta/baja los pone `ConstructionSequence` (T21).

Tokens nuevos en `SceneColors`, todos alias con nombre del material Polvo (sin ningún literal nuevo): luz `dustLight = cream` (`#FFF8EE`, `neutral.50`) y `dustLightAlt = fenceShadow` (`#EBD9BE`, T6); sombra `dustShadow = soilStripe` (`#DEC297`) y `dustShadowAlt = soil` (`#E6CDA4`) (T6). Tests en `test/game/building/dust_cloud_component_test.dart`: funciones puras y componente montado en un `FlameGame` con `game.ensureAdd`, con `Plot(7, 7)`, renderizado con el `SpyCanvas` compartido de T5 (si todavía no registra `drawCircle`, se le agrega con bounds `Rect.fromCircle`, sin cambiar lo que ya registra).

En los criterios, "zona a cubrir" con `coverHeight` H y `coverCrane` c son: los puntos de una grilla cada 8 px con x en [−64, 64] e y en [−H, 32] (más la fila y = −H exacta) que cumplen `insideDiamond` o tienen y <= 0 (la parcela y todo lo que se levanta sobre ella, cerco incluido); las 4 esquinas y el centro del rombo; y, si c, los puntos de una grilla cada 8 px sobre `craneExtent` (bordes incluidos). Un punto está "cubierto" si está a distancia <= `radius` del centro de algún círculo. "Pares de la secuencia" son `(null, plotMarked)` y, para cada estado N, `(N, N+1)` y `(N+1, N)`.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.4 (alto mayor) — para cada par de la secuencia, `dustCoverHeight(from, to)` es igual a `max` de `stageTopHeight` de los dos (0 para `null`), calculado en el test; en particular `dustCoverHeight(upperFloors, roofAndGlass) == dustCoverHeight(roofAndGlass, upperFloors)` y es el mayor de los dos altos, sea cual sea.
- 2.4 (pico tapa) — para cada par de la secuencia, con `coverHeight = dustCoverHeight` y `coverCrane = dustCoversCrane` del par, `dustCircles(peak, s, ...)` cubre toda la zona a cubrir con `s` en 0, 0,5 y 1.
- 6.3 (soporte: grúa) — `dustCoversCrane` es verdadero para `(foundations, structure)`, `(structure, lowerFloors)`, `(lowerFloors, upperFloors)`, `(upperFloors, roofAndGlass)` y sus inversos, y falso para `(null, plotMarked)`, `(roofAndGlass, inaugurated)` y `(excavation, foundations)`; en esos pares verdaderos el pico cubre cada esquina de cada bounds de la grúa a 0° (bounds de `paintCraneTower` y `paintCraneJib` como en T15, calculados en el test con el `SpyCanvas`).
- 2.4 (componente) — montado con `Plot(7, 7)`, `from: upperFloors`, `to: roofAndGlass`: `position` es `tileToWorld(Point(8, 8))`, `coverHeight == dustCoverHeight(upperFloors, roofAndGlass)` y `coverCrane` verdadero; tras `apply(peak, 0.5, 0.94)` el render registra una llamada `drawCircle` por círculo de `dustCircles(peak, 0.5, ...)`, con los mismos centros, radios y tonos (±0,01) y alfa `round(0.94 × 255)` (±1).
- 2.1 (soporte: inicio junto a las ruedas) — `dustCircles(rising, s, ...)` con `s` en 0, 0,5 y 1 tiene de 4 a 6 círculos, la misma cantidad en los tres, con Ø en [11, 19]; el `(u, v)` del centro de cada uno queda dentro de la huella del camión a `progress` 1 (0,5 × 1 tile centrada en `truckParkedUV`, T18) agrandada 0,25 tile por lado.
- Diseño (disiparse) — `dustCircles(fading, s, ...)` tiene la misma cantidad, orden y tonos que el pico con los mismos parámetros, con Ø en [70, 78] para `s` en 0, 0,5 y 1; la `y` de cada centro no crece al aumentar `s` (la nube nunca baja), y entre `s` 0 y 1 cada centro sube de 7 a 11 px sin moverse en x (±0,01).
- Diseño (pico) — todos los Ø del pico están en [60, 68], con los cuatro tonos presentes; con `none` la lista está vacía y el componente no dibuja nada; con `opacity` 0 tampoco.
- Determinismo — dos llamadas a `dustCircles` con los mismos argumentos dan listas `==`; dos componentes con los mismos `plot`, `from`, `to` y el mismo `apply` registran las mismas llamadas.
- Diseño (paleta y tokens) — todo círculo usa uno de `dustLight`, `dustLightAlt`, `dustShadow` y `dustShadowAlt` (comparando RGB, sin alfa); ningún `Paint` con `style == stroke` (fill only); `dustLight == cream`, `dustLightAlt == fenceShadow`, `dustShadow == soilStripe` y `dustShadowAlt == soil` y valen los hex listados arriba (test con literales); en `lib/game/terrain/scene_colors.dart`, `rg -c` de `0xFFEBD9BE`, `0xFFDEC297` y `0xFFE6CDA4` da 1 (sin duplicar literales).
- Sin regresiones — `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-20 — Semillas: `_cloudSeed` 19 para la nube del pico y `_wheelSeed` 7 para el polvo de las ruedas, separadas para que cambiar una no mueva la otra. La semilla decide por círculo el corrimiento, el tamaño base, cuánto sube y el tono; `spread` solo escala y sube esos mismos círculos, así el pico y la disipación comparten cantidad, orden y tonos.
- 2026-12-20 — Filas del pico: cuatro columnas en x −48, −16, 16 y 48; la fila del suelo en y −4, la más alta 16 px por debajo del borde de arriba de la zona y las del medio repartidas parejo con 40 px de separación como máximo; más dos círculos en y 16 (x ±16) para la esquina delantera del rombo. Corrimiento de hasta ±3 px en x y ±2 px en y: el punto más lejano a un centro queda a lo sumo a hypot(19, 22) = 29,1 px, menos que el radio mínimo (30). Son 10 círculos en los estados bajos sin grúa y 18 con grúa.
- 2026-12-20 — Con grúa la zona llega a `max(coverHeight, 135,5)` (el borde de arriba de `craneExtent`), así que en `foundations` ↔ `structure` la nube es más alta que el edificio. Es lo que pide el criterio 6.3.
- 2026-12-20 — Tonos: cada fila mezcla los cuatro con la semilla, así siempre están todos. Se dibuja de arriba hacia abajo: las filas de adelante tapan a las de atrás.
- 2026-12-20 — Crecimiento lineal: Ø = mínimo de la fase (11, 60 o 70) + hasta 4 px según la semilla + 4 px × `spread`. Subida al disiparse: entre 7,5 y 10,5 px por círculo, con `spread × (2 − spread)` (rápida al principio y lenta al final). Entre el final del pico y el inicio de la disipación el Ø salta 6 px, por los rangos del design-system (60–68 y 70–78).
- 2026-12-20 — Polvo de las ruedas: 5 círculos sobre el costado visible del camión, en `u` = 2,6 ± 0,1 y `v` cada 0,25 tile alrededor de 0,55 (± 0,05).
- 2026-12-20 — Rendimiento: el componente arma cada reparto con semilla una sola vez; `apply` calcula los círculos del cuadro y `render` solo los dibuja, con un `Paint` por tono.
- 2026-12-20 — El `SpyCanvas` ahora registra `drawCircle` con bounds `Rect.fromCircle`. Como en T18, los tests montan con `GameWidget` y `tester.runAsync(game.ready)` en lugar de `game.ensureAdd`.
- 2026-12-20 — Revisión visual del pico en `upperFloors` → `roofAndGlass`: se lee como una nube y tapa parcela, edificio y grúa; donde hay un solo círculo queda una silueta muy tenue, por la opacidad 0,94.

**Outcome:**

Hecha. `lib/game/building/dust_cloud_component.dart` (`dustCoverHeight`, `dustCoversCrane`, `DustCircle`, `dustCircles`, `DustCloudComponent` con `apply`); 4 tokens de Polvo en `SceneColors`, todos alias. Tests: `dust_cloud_component_test.dart` (15). `flutter analyze` sin issues; 665 tests pasan.

## T20 — `ConfettiComponent`: piezas que caen 1,5 s y se quitan solas

**Requisitos:** 3.1 (soporte: colores del material Confeti y caída desde arriba del edificio), 3.5 (soporte: el confeti se quita solo a los 1,5 s; la secuencia montada hasta 2,8 s la prueba T23), 8.3 (soporte: 12 piezas)
**Depende de:** T5 (`SpyCanvas` compartido), T12 (`stageTopHeight(inaugurated)` total)

**Descripción:**

Crear `lib/game/building/confetti_component.dart` (design.md, `ConfettiComponent`; design-system, "Confeti"). Coordenadas con origen en el centro del rombo de la parcela (el anclaje de los painters, T5) e `y` hacia abajo positiva; `H = stageTopHeight(inaugurated)`.

- **Constantes:** `confettiPieces = 40`, `reducedConfettiPieces = 12` (las usa T23) y `confettiDuration = 1.5` (segundos).
- **Piezas (puro):** `class ConfettiPiece { Offset start; Color color; ... }` (inmutable, igualdad por valor; tamaño, deriva y giro, si los hay, también como campos) y `List<ConfettiPiece> confettiLayout(int count)`: `count` piezas con posición inicial, tamaño y deriva sacados de `SeededRandom` con semilla fija; el color de la pieza i es `confettiColors[i % 5]` (así con 12 piezas también salen los cinco). Inicio con x en [−64, 64] e y en [−H − 48, −H) (sobre la parcela, por encima del edificio inaugurado, dentro de lo que la cámara encuadra).
- **Caída (puro):** `Offset confettiPieceAt(ConfettiPiece piece, double t)` con `t` en segundos desde que arrancó el confeti (se acota a [0, 1,5]): `y` crece en forma estrictamente monótona y a 1,5 s la pieza bajó entre `H` y `H + 82` px (llega a la altura del suelo sin pasar el borde de abajo del encuadre, `y <= 34`); `x` puede oscilar pero queda en [−64, 64]. Semilla, tamaño de las piezas, curva de caída y deriva en el Decision log.
- **Componente:** `ConfettiComponent({required Plot plot, required int pieces})`, con `plot` y `pieces` guardados como campos públicos `final` (T23 lee `pieces` para comprobar 40 o 12); `position` = centro del rombo de la parcela en el mundo (el mismo que `BuildingComponent`, `TruckComponent` y `DustCloudComponent`). Cuenta su propio tiempo solo con `dt` en `update` (nunca con el reloj del sistema) y, cuando el acumulado llega a `confettiDuration`, llama `removeFromParent()`. `render` dibuja cada pieza de `confettiLayout(pieces)` en `confettiPieceAt(piece, t)` con una sola llamada `drawRect` o `drawPath`, en coordenadas ya calculadas (sin `translate`, `rotate` ni `save`/`restore`: el `SpyCanvas` registra bounds sin transformar; si la pieza gira, se dibuja como `Path` ya rotado), relleno opaco, sin contorno. No fija su prioridad ni lee providers: la prioridad (`building.priority + 3`), el alta y la baja anticipada (al llegar la secuencia a `done` o con `finishNow`) los pone `ConstructionSequence` (T23, T24); quitarlo antes de 1,5 s no debe dar error.

Tokens nuevos en `SceneColors`, alias con nombre del material Confeti y una sola lista: `confettiOrange = orange` (`primary.500`), `confettiYellow = yellow` (`yellow.300`), `confettiGreen = plotValid` (`green.700`, `#2A7F47`), `confettiRed = coral` (`red.700`, `#D6452F`) y `confettiBlue` `#4F8FB0` (único literal nuevo: el design-system no le da primitivo); `static const confettiColors = [confettiOrange, confettiYellow, confettiGreen, confettiRed, confettiBlue]`. Tests en `test/game/building/confetti_component_test.dart`: funciones puras y componente montado en un `FlameGame` con `game.ensureAdd` y `Plot(7, 7)`, avanzado con `game.update(dt)` (como los tests de escena existentes) y renderizado con el `SpyCanvas` compartido de T5.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.1 (colores) — con `count` 40 y 12, el color de cada pieza es uno de `confettiColors` y los cinco aparecen; el render del componente usa solo esos cinco colores (comparando ARGB) y ningún `Paint` con `style == stroke` (fill only).
- 3.1 (desde arriba del edificio) — con `count` 40 y 12, todo `start` tiene x en [−64, 64] e y en [−H − 48, −H), con `H = stageTopHeight(inaugurated)` leído en el test (no copiado como constante).
- 3.1 (caída) — para cada pieza, `confettiPieceAt` muestreado en t = 0; 0,375; 0,75; 1,125 y 1,5 tiene `y` estrictamente creciente y x en [−64, 64]; a t = 0 es `start`; a t = 1,5 bajó entre `H` y `H + 82` respecto de `start` y su `y <= 34`; `confettiPieceAt(p, 2)` es igual a `confettiPieceAt(p, 1.5)`.
- 3.1 (componente) — montado con `Plot(7, 7)` y `pieces: 40`: `position` es `tileToWorld(Point(8, 8))`; tras `game.update(0.75)` el render registra una llamada de dibujo por pieza, cuyo centro de bounds es `confettiPieceAt(piece, 0.75)` de la pieza correspondiente de `confettiLayout(40)` (±0,5).
- 3.5 (soporte) — tras `game.update(1.49)` el componente sigue montado; tras un `game.update(0.02)` más y un `game.update(0)` (que procesa la baja) ya no está en el mundo. Quitado con `removeFromParent()` a 0,5 s, los `game.update` siguientes no dan error; y tras quitarse solo (pasado 1,5 s y procesada la baja), un `removeFromParent()` más no lanza (lo usan la limpieza de `done` de T23 y `finishNow` de T24).
- 8.3 (soporte) — montado con `pieces: 40` el render registra 40 llamadas de dibujo y con `pieces: 12`, 12; `confettiPieces == 40` y `reducedConfettiPieces == 12`.
- Determinismo — dos llamadas a `confettiLayout(n)` dan listas `==`; dos componentes con los mismos `plot` y `pieces` y los mismos `update` registran las mismas llamadas.
- Diseño (tokens) — `confettiOrange == orange`, `confettiYellow == yellow`, `confettiGreen == plotValid`, `confettiRed == coral` y `confettiBlue == Color(0xFF4F8FB0)` (test con literales, como `ground_layer_test.dart`); `confettiColors` tiene esos cinco en ese orden; el diff de esta tarea en `lib/game/terrain/scene_colors.dart` agrega un solo literal de color, `0xFF4F8FB0` (`rg -c 0xFF4F8FB0` da 1).
- Sin regresiones — `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-20 — Semilla `_seed` 20, una sola para todo el reparto. Las piezas se sacan en orden, así las 12 del confeti reducido son las primeras 12 de las 40.
- 2026-12-20 — Piezas: rectángulos de 4,5–6,5 × 2,5–4 px que arrancan con un ángulo al azar y giran hasta 270° para cualquiera de los dos lados durante la caída.
- 2026-12-20 — Caída: cada pieza termina en la mitad delantera del rombo de la parcela (`y` entre 0 y el borde del rombo en su x final), así el confeti cae delante del edificio y no queda fuera de la parcela. `drop` es la distancia de `start` a ese punto: siempre entre H y H + 80.
- 2026-12-20 — Curva: con p = t / 1,5, baja `drop × p × (1 − k + k × p)`, con `k` (`pickUp`) entre −0,6 y 0,8 según la pieza: unas aceleran y otras frenan. Con `k` entre −1 y 1 la `y` siempre crece. Con un rango más angosto (0,1 a 0,7) las piezas bajaban juntas como una franja.
- 2026-12-20 — Deriva: hasta ±10 px de corrimiento parejo más un vaivén de hasta ±6 px con 2 a 4 medias oscilaciones, entero para que termine en 0. La x inicial se sortea dejando lugar para las dos cosas, así nunca sale de [−64, 64] y no hace falta acotarla.
- 2026-12-20 — Rendimiento: el reparto se arma una sola vez por componente; `render` usa un `Paint` por color y un único `Path` que se reinicia en cada pieza (ya rotado, sin transformar el canvas).
- 2026-12-20 — Como en T18 y T19, los tests montan con `GameWidget` y `tester.runAsync(game.ready)` en lugar de `game.ensureAdd`, y además pausan el motor: solo `game.update(dt)` suma tiempo.
- 2026-12-20 — Revisión visual a 0; 0,4; 0,8; 1,2 y 1,5 s con 40 y 12 piezas sobre el edificio inaugurado: se lee como confeti. Las piezas naranjas se pierden un poco sobre el techo, del mismo color. Todas llegan al suelo a la vez y desaparecen de golpe a los 1,5 s, como pide el contrato (relleno opaco).

**Outcome:**

Hecha. `lib/game/building/confetti_component.dart` (`confettiPieces`, `reducedConfettiPieces`, `confettiDuration`, `ConfettiPiece`, `confettiLayout`, `confettiPieceAt`, `ConfettiComponent`); 5 tokens de Confeti y la lista `confettiColors` en `SceneColors`, con `#4F8FB0` como único literal nuevo. Tests: `confetti_component_test.dart` (15). `flutter analyze` sin issues; 680 tests pasan.

## T21 — `ConstructionSequence`: avance completo

**Requisitos:** 2.1, 2.2, 2.3, 2.5, 6.3 (soporte: la grúa se va debajo del polvo en 5 → 6 y el polvo la tapa), 6.4, 7.3 (soporte: la secuencia quita sus piezas), 9.2 (soporte: el tiempo sale solo de `dt`)
**Depende de:** T2 (`sequenceFrame`, `SequenceStyle`), T14 (`setBounce`), T15 (`setBoomAngle`, `crane`), T18 (`TruckComponent`), T19 (`DustCloudComponent`)

**Descripción:**

Crear `lib/game/building/construction_sequence.dart` con `ConstructionSequence extends Component` y la interfaz de design.md: `ConstructionSequence({required BuildingComponent building, required StageTransition kind, required BuildingStage to, required SequenceStyle style})` (`finishNow` llega en T24). `kind` y `to` se guardan como campos públicos `final` (`final StageTransition kind; final BuildingStage to;`): `HabitSiteComponent` lee `to` para calcular el estado de partida de cada cambio y los tests de T25–T26 leen `kind` y `to`. Esta tarea cubre `advance` con `style: full` (`start` usa el mismo cuadro; lo ejercita T26; la corrección, T22; el confeti, T23). Lo que hace:

- **Constructor:** guarda `from = building.stage` (el estado antes del cambio; `null` en el inicio de obra). Se lee acá y no en `onMount`, así quien la crea justo después de un `finishNow` (T25) ya ve el estado final de la secuencia anterior.
- **`onMount`:** agrega al mismo padre que el edificio (`building.parent`, el mundo; el edificio tiene que estar montado) un `TruckComponent(plot: building.plot)` (T18) con prioridad `building.priority + 1` y un `DustCloudComponent(plot: building.plot, from: from, to: to)` (T19) con prioridad `building.priority + 2` (`plot` es el campo que `BuildingComponent` ya tiene). En esta tarea el camión se agrega siempre: la regla de cuándo no hay camión la introduce T22 con su propio test rojo.
- **`update(dt)`:** suma `t += dt` (solo con `dt`; nada de `DateTime`, `Stopwatch` ni reloj del sistema) y aplica `frame = sequenceFrame(kind, style, t)`: `truck.apply(frame.truckProgress!, frame.truckBedTilt)` si `truckProgress != null`; `dust.apply(frame.dustPhase, frame.dustSpread, frame.dustOpacity)`; `building.setBounce(frame.bounceX, frame.bounceY)`; `building.setBoomAngle(frame.boomAngle)`. La pluma gira solo cuando el estado nuevo tiene grúa sin filtro propio: el cambio de estado (1,1 s) llega antes del giro (1,3–1,9 s, T2), así a esa altura el edificio ya muestra `to` y tiene grúa solo si `to` la tiene, y `setBoomAngle` no hace nada sin grúa (T15). Un filtro con `stageHasCrane(to)` acá no tendría ningún test que lo haga fallar, por eso no se escribe. En el primer cuadro con `stageSwapped` llama `building.showStage(to)`, una sola vez.
- **`done`:** en ese mismo `update`, `setBounce(1, 1)`, `setBoomAngle(0)`, quita camión y polvo (`removeFromParent`) y se quita a sí misma.

Tests en `test/game/building/construction_sequence_test.dart`, grupo `advance`, con un `FlameGame`: el edificio en `Plot(7, 7)` se monta primero (`game.world.ensureAdd`), después la secuencia en el mundo, y se avanza con `game.update(0.01)` (pasos de 10 ms; el tiempo acumulado se cuenta en el test). Para contar las llamadas a `showStage` el test usa una subclase espía de `BuildingComponent` que cuenta y llama a `super` (la reutilizan T22–T24). "Hijos del mundo" son `game.world.children` tras un `game.update(0)` que procesa altas y bajas.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 (piezas) — con `advance` de `structure` a `lowerFloors`, tras el primer `update`: en el mundo hay exactamente un `TruckComponent` con `priority == building.priority + 1` y un `DustCloudComponent` con `priority == building.priority + 2`; el polvo tiene `coverHeight == dustCoverHeight(structure, lowerFloors)` y `coverCrane` verdadero (T19).
- 2.1 (camión y polvo siguen el cuadro) — a 0,5 s y a 1,0 s acumulados (`t` contado en el test), `truck.position` y `truck.bed.angle` son iguales (±0,01) a los de un `TruckComponent` de control en el mismo `plot` tras `apply` con `truckProgress` y `truckBedTilt` de `sequenceFrame(advance, full, t)`, y a 1,0 s la `position` es la de `apply(1, 0)` del control (estacionado); renderizar el polvo con el `SpyCanvas` de T5 no registra ningún `drawCircle` a 0,3 s (`none`) y registra al menos uno a 1,0 s (`peak`).
- 2.2 — a 1,09 s `building.stage == structure` y `showStage` no se llamó.
- 2.3 — a 1,11 s `building.stage == lowerFloors`; contando hasta el final de la secuencia, `showStage` se llamó exactamente una vez, con `lowerFloors`.
- 2.1 (rebote) — el máximo de `building.stagePicture.scale` entre los pasos de 1,3–1,9 s es (1,012; 1,05) (±0,001), y antes de 1,3 s la escala es (1, 1).
- 6.4 (giro) — en `foundations → structure` (la grúa nace con el cambio a 1,1 s) y en `structure → lowerFloors`: el máximo de `building.crane!.jib.angle` entre los pasos de 1,3–1,9 s es 12° (±0,1°) y en el último paso antes de `done` es menor que ese máximo (vuelve hacia 0).
- 6.3 / 6.4 (paso 5 → 6) — en `upperFloors → roofAndGlass`: el polvo tiene `coverCrane` verdadero; a 1,09 s `building.crane` no es `null` y su `jib.angle == 0`; desde 1,11 s `building.crane` es `null` y no hay `CraneComponent` en el edificio; la secuencia llega a `done` sin lanzar.
- 2.5 — tras el paso que cruza 1,9 s y un `game.update(0)`, en el mundo no hay `TruckComponent`, `DustCloudComponent` ni `ConstructionSequence`; `building.stage == lowerFloors`, `building.stagePicture.scale == Vector2(1, 1)` exactamente y `building.crane!.jib.angle == 0` exactamente.
- 9.2 (soporte: tiempo solo de `dt`) — con la secuencia a 0,5 s, diez `game.update(0)` y una espera real (`await Future<void>.delayed(const Duration(milliseconds: 50))`) no cambian `building.stage`, `truck.position` ni `building.stagePicture.scale`; dos secuencias iguales en dos `FlameGame` separados (mismo `Plot(7, 7)`), una avanzada en pasos de 10 ms y otra en pasos de 50 ms, tienen la misma `truck.position` a 0,4 s (±0,01) y el mismo `building.stage` a 1,2 s; `rg "DateTime|Stopwatch" lib/game/building/construction_sequence.dart` no encuentra nada.
- Diseño — una `ConstructionSequence(kind: advance, to: lowerFloors, ...)` expone `kind == advance` y `to == lowerFloors` desde fuera de la clase (campos públicos `final`); `rg "BuildingStage\.|stageHasCrane" lib/game/building/construction_sequence.dart` no encuentra nada (la regla de la grúa vive en `BuildingComponent`, T15); `construction_sequence.dart` no importa `flame_riverpod` ni providers; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-20 — `building`, `from` y `style` también quedan como campos públicos `final`, igual que `kind` y `to`: los parámetros con nombre se asignan directo y no hace falta repetirlos como privados.
- 2026-12-20 — Orden dentro de `update`: primero el cambio de estado y después rebote y pluma, así `setBoomAngle` ya encuentra la grúa del estado nuevo, o ninguna.
- 2026-12-20 — La limpieza de `done` vive en `_finish()`. Su `setBounce(1, 1)` y `setBoomAngle(0)` repiten lo que ya aplicó el cuadro final (que viene en reposo): se dejan porque los pide el contrato, pero quitar solo esas dos líneas no hace fallar ningún test. Si el edificio queda de verdad fuera de reposo, el test de 2.5 falla.
- 2026-12-20 — Los tests suman su `t` paso a paso igual que la secuencia: los dos cruzan 1,3 s y 1,9 s en el mismo paso, sin depender del redondeo de sumar 0,01. Los demás momentos se prueban 10 ms antes y después del umbral.
- 2026-12-20 — Como en T18 a T20, los tests montan con `GameWidget` y `tester.runAsync(game.ready)` en lugar de `ensureAdd`, con el motor pausado. La espía `SpyBuilding` guarda la lista de estados pedidos a `showStage`; `mountSequence` y `Scene` quedan fuera del grupo `advance` para T22–T24.
- 2026-12-20 — Revisión visual de `upperFloors → roofAndGlass` a 0,3; 0,8; 1,0; 1,2; 1,5 y 1,9 s: el camión va delante del edificio y el polvo delante de los dos; a 1,0 y 1,2 s el polvo tapa el edificio y la grúa, y solo se adivinan con 0,94 de opacidad.

**Outcome:**

Hecha. `lib/game/building/construction_sequence.dart` (`ConstructionSequence`). Tests: `construction_sequence_test.dart` (12, grupo `advance`). `flutter analyze` sin issues; 692 tests pasan.

## T22 — `ConstructionSequence`: corrección sin camión

**Requisitos:** 4.1, 4.2, 4.3
**Depende de:** T3 (línea de tiempo de la corrección), T21

**Descripción:**

Hacer que `ConstructionSequence` (T21) corra la corrección con `style: full` (design.md, `ConstructionSequence`; design-system, "Secuencias de cambio de estado", fila Corrección). Con el código de T21 la corrección falla: `onMount` agrega siempre un `TruckComponent`, y la corrección no tiene camión (4.2). El cambio: en `onMount`, agregar el camión solo si `sequenceFrame(kind, style, 0).truckProgress != null`. La regla sale de la línea de tiempo, sin listar tipos ni estilos: en la corrección (T3) y con `reduced` (T4) `truckProgress` es siempre `null`, así T28 no necesita otra condición. Lo demás (cambio de estado a 0,3 s, rebote al disiparse, limpieza a 0,6 s) ya lo da el bucle de T21 leyendo el cuadro de T3; sus criterios confirman que la corrección completa funciona en la escena. Tests en `test/game/building/construction_sequence_test.dart`, grupo `correction`, con el mismo armado y la misma subclase espía de T21. El test rojo de esta tarea es el de 4.2.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.2 — con `correction` de `lowerFloors` a `structure`: tras el primer `update` hay exactamente un `DustCloudComponent` con `priority == building.priority + 2` y `coverCrane` verdadero, y en ningún paso de 10 ms hasta el final hay un `TruckComponent` ni un `ConfettiComponent` en el mundo.
- 4.1 — en esa corrección: a 0,29 s `building.stage == lowerFloors` y `showStage` no se llamó; a 0,31 s es `structure`; contando hasta el final, `showStage` se llamó exactamente una vez, con `structure`; `building.stagePicture.scale` es (1, 1) en todos los pasos hasta 0,3 s y su máximo entre 0,31 s y 0,6 s es (1,012; 1,05) (±0,001); `building.crane!.jib.angle == 0` en todos los pasos.
- 4.3 — tras el paso que cruza 0,6 s y un `game.update(0)`, en el mundo no hay `DustCloudComponent` ni `ConstructionSequence`; `building.stage == structure`, `building.stagePicture.scale == Vector2(1, 1)` exactamente y `building.crane!.jib.angle == 0` exactamente.
- Sin regresiones — los tests del grupo `advance` de T21 pasan sin cambiar expectativas (el avance sigue teniendo camión).
- Diseño — `rg "StageTransition\." lib/game/building/construction_sequence.dart` no encuentra nada (la regla del camión sale de `truckProgress`, sin listar tipos); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-20 — `_truck` es nulo cuando el primer cuadro de la línea de tiempo no trae camión. La decisión se toma una sola vez; `onMount`, `update` y la limpieza solo preguntan si hay camión.
- 2026-12-20 — El test rojo fue solo el de 4.2, como preveía la tarea; los de 4.1 y 4.3 ya pasaban con el bucle de T21 y quedan como confirmación en la escena.
- 2026-12-20 — La escala hasta 0,3 s se compara con 1e-9 de tolerancia: al sumar pasos de 10 ms, el de 0,3 s puede quedar un error de redondeo después del umbral.

**Outcome:**

Hecha. `ConstructionSequence` agrega el camión solo si la línea de tiempo lo trae. Tests: grupo `correction` en `construction_sequence_test.dart` (4). `flutter analyze` sin issues; 696 tests pasan.

## T23 — `ConstructionSequence`: confeti solo en la inauguración

**Requisitos:** 3.1, 3.4, 3.5, 2.5 (soporte: en la inauguración camión y polvo se van a 1,9 s aunque la secuencia siga), 8.3 (soporte: 12 piezas con `reduced`)
**Depende de:** T4 (`done` de la inauguración reducida a 1,65 s), T20, T21, T22 (sin camión cuando `truckProgress` es `null`)

**Descripción:**

Hacer que `ConstructionSequence` (T21–T22) corra la inauguración (design.md, `ConstructionSequence` y `ConfettiComponent`). Con el código de T22 la inauguración falla de dos formas: nunca sale confeti, y camión y polvo se quitan solo en `done`, que en la inauguración llega a 2,8 s (T2), mientras que el cuadro deja de tenerlos a 1,9 s. Tres cambios, todos leyendo el cuadro, sin listar tipos ni estilos:

- **Confeti:** en el primer cuadro con `confettiStarted`, agregar al padre del edificio un `ConfettiComponent(plot: building.plot, pieces: ...)` con prioridad `building.priority + 3`, una sola vez; `pieces` es `confettiPieces` con `style: full` y `reducedConfettiPieces` con `reduced` (T20). El confeti cuenta su propio 1,5 s y se quita solo (T20).
- **Camión y polvo antes de `done`:** en el primer cuadro con `truckProgress == null`, quitar el camión (si hay); en el primer cuadro con `stageSwapped` y `dustPhase == none`, quitar el polvo. Las referencias quedan en `null` al quitarlos, así la limpieza de `done` (T21) y `finishNow` (T24) no los quitan dos veces. En `advance`, `start` y `correction` esos cuadros coinciden con `done`, así T21 y T22 no cambian.
- **`done`:** además de lo de T21, quitar el confeti si sigue montado (en la inauguración `done` y el fin del confeti caen a 2,8 s; quitar un componente que ya se quitó solo no lanza, T20). La secuencia sigue montada hasta 2,8 s, así `finishNow` (T24) siempre puede quitar el confeti (7.1) y nunca queda confeti suelto.

Con `style: reduced` el mismo mecanismo da confeti de 12 piezas desde 0,15 s, polvo quitado a 0,3 s y secuencia montada hasta 1,65 s (`done` de T4); se prueba acá a nivel componente, y T28 lo prueba integrado con `reduceMotionProvider`. Tests en `test/game/building/construction_sequence_test.dart`, grupo `inauguration`, con el armado de T21 (pasos de `game.update(0.01)`, "hijos del mundo" tras un `game.update(0)`); para `start`, el edificio se monta sin estado (`BuildingComponent(plot: Plot(7, 7))`, T13). El test rojo es el de 3.1.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.1 — con `inauguration` de `roofAndGlass` a `inaugurated` y `full`: a 1,29 s no hay `ConfettiComponent` en el mundo; a 1,31 s hay exactamente uno, con `pieces == confettiPieces` y `priority == building.priority + 3`, y `building.stage == inaugurated`; en ningún paso hasta el final hay más de uno.
- 2.5 (camión y polvo a 1,9 s) — en esa inauguración: a 1,89 s siguen el `TruckComponent` y el `DustCloudComponent`; tras el paso que cruza 1,9 s ya no hay ninguno de los dos, y siguen montados el `ConfettiComponent` y la `ConstructionSequence`; `building.stagePicture.scale == Vector2(1, 1)` exactamente desde ese paso.
- 3.5 — en esa inauguración, a 2,79 s siguen montados el `ConfettiComponent` y la `ConstructionSequence`; tras el paso que cruza 2,8 s no hay `ConfettiComponent`, `ConstructionSequence`, `TruckComponent` ni `DustCloudComponent` en el mundo y `building.stage == inaugurated`.
- 3.4 — con `advance` en cada uno de los 6 pares `N → N+1` desde `plotMarked` hasta `upperFloors → roofAndGlass`, y con `start` (edificio sin estado, `to: plotMarked`), ambos con `full`: en ningún paso de 10 ms hasta 3 s hay un `ConfettiComponent` en el mundo.
- 8.3 / 3.5 (soporte, `reduced`) — `ConstructionSequence(inauguration, to: inaugurated, style: reduced)` sobre un edificio en `roofAndGlass`: nunca hay `TruckComponent`; a 0,14 s no hay `ConfettiComponent` y a 0,16 s hay exactamente uno, con `pieces == reducedConfettiPieces`; tras el paso que cruza 0,3 s no hay `DustCloudComponent`; a 1,64 s siguen el confeti y la secuencia y tras el paso que cruza 1,65 s no queda ninguno de los dos.
- Sin regresiones — los grupos `advance` (T21) y `correction` (T22) pasan sin cambiar expectativas.
- Diseño — `rg "StageTransition\." lib/game/building/construction_sequence.dart` no encuentra nada (cuándo sale el confeti y cuándo se van camión y polvo sale del cuadro, sin listar tipos); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-20 — Camión, polvo y confeti son referencias nulas: se llenan al entrar cada pieza (`_bring`, que fija la capa y la agrega al mundo) y vuelven a `null` al quitarla. Reemplaza el `late final` nulo de T22; la regla del camión es la misma.
- 2026-12-20 — El polvo se quita con `stageSwapped` y `dustPhase == none`: sin la primera condición se iría en el primer cuadro, porque mientras llega el camión tampoco hay polvo.
- 2026-12-20 — El confeti cuenta su tiempo desde el cuadro siguiente al que lo agrega, así que suele quitarlo la limpieza de `done` y no él mismo. Si se saca esa línea, falla el test de 3.5.
- 2026-12-20 — Test extra, fuera de los criterios: un solo cuadro de 5 s (un tirón del teléfono) termina en el estado final y no deja piezas sueltas.

**Outcome:**

Hecha. `ConstructionSequence` lanza el confeti con `confettiStarted` y quita camión y polvo apenas el cuadro deja de tenerlos. Tests: grupo `inauguration` en `construction_sequence_test.dart` (6). `flutter analyze` sin issues; 702 tests pasan.

## T24 — `ConstructionSequence.finishNow`

**Requisitos:** 7.1, 7.3
**Depende de:** T21, T22 (su criterio de corrección), T23

**Descripción:**

Agregar `void finishNow()` a `ConstructionSequence` (T21–T23; design.md, `ConstructionSequence`). Todo pasa sincrónicamente dentro de la llamada (sin esperar un `update`), así quien crea la secuencia siguiente justo después (T25) lee en su constructor `from = building.stage` ya en el estado final:

- **Estado final:** si todavía no hubo cuadro con `stageSwapped`, llama `building.showStage(to)` (y marca el cambio como hecho, así nunca se llama dos veces); `building.setBounce(1, 1)` y `building.setBoomAngle(0)`.
- **Piezas:** quita (`removeFromParent`) camión, polvo y confeti solo si su referencia no es `null` y la pone en `null` (T23 ya deja en `null` camión y polvo quitados antes de `done`; el confeti que se quitó solo a 1,5 s se quita sin error, T20). Después se quita a sí misma.
- **Terminada:** guarda una marca `finished`. Con la marca puesta, `finishNow` no hace nada (segunda llamada, o tras `done`, que también la pone), `update` no aplica más cuadros (así el `update` en que Flame procesa la baja no vuelve a tocar escala, pluma ni `showStage`) y `onMount` no agrega camión ni polvo y, si la secuencia sigue en el árbol, se quita (cubre `finishNow` sobre una secuencia agregada al mundo pero todavía no montada: dos cambios del store antes de un `update`, como el guardado fallido de 7.4 que T25 prueba como regresión).

Tests en `test/game/building/construction_sequence_test.dart`, grupo `finishNow`, con el armado y la subclase espía de `showStage` de T21 (pasos de `game.update(0.01)`; "hijos del mundo" tras un `game.update(0)`). El test rojo es el primero de 7.1.

**Criterios de aceptación (trazados desde requirements.md):**

- 7.1 (antes del cambio) — `finishNow()` a 0,5 s de un avance `structure → lowerFloors`: inmediatamente después, sin `update`, `building.stage == lowerFloors` y `showStage` se llamó exactamente una vez; tras un `game.update(0)` no hay `TruckComponent`, `DustCloudComponent` ni `ConstructionSequence` en el mundo.
- 7.1 (en el rebote y el giro) — `finishNow()` a 1,5 s de un avance `structure → lowerFloors` (con escala y pluma fuera de reposo, verificado en el test antes de llamar): inmediatamente después `building.stagePicture.scale == Vector2(1, 1)` y `building.crane!.jib.angle == 0` exactamente; tras un `game.update(0.3)` (que cae en la ventana del rebote) siguen así, `showStage` sigue con una sola llamada y en el mundo no hay camión, polvo ni secuencia.
- 7.1 (confeti) — en una inauguración `roofAndGlass → inaugurated` con `full`: `finishNow()` a 1,5 s (camión, polvo y confeti montados) y, en otro test, a 2,2 s (camión y polvo ya quitados por T23): `building.stage == inaugurated`, no lanza, y tras un `game.update(0)` no hay `ConfettiComponent`, `TruckComponent`, `DustCloudComponent` ni `ConstructionSequence` en el mundo.
- 7.1 (corrección) — `finishNow()` a 0,1 s de una corrección `lowerFloors → structure`: `building.stage == structure` sin `update`; tras un `game.update(0)` no hay `DustCloudComponent` ni `ConstructionSequence`.
- 7.1 (sin montar) — una secuencia de avance `structure → lowerFloors` agregada al mundo sin ningún `update` y `finishNow()` enseguida: `building.stage == lowerFloors`; tras un `game.update(0.01)` y un `game.update(0)` no hay `TruckComponent`, `DustCloudComponent` ni `ConstructionSequence` en el mundo.
- 7.3 (soporte) — `finishNow()` a 0,5 s de un avance `structure → lowerFloors` seguido enseguida (sin `update` entre medio) de una `ConstructionSequence(advance, to: upperFloors, full)` nueva sobre el mismo edificio, agregada al mundo: tras un `game.update(0.01)` y un `game.update(0)` hay exactamente un `TruckComponent` y un `DustCloudComponent` en el mundo, con `coverHeight == dustCoverHeight(lowerFloors, upperFloors)` (la nueva parte del estado final de la anterior).
- Diseño (idempotente) — `finishNow()` llamado dos veces seguidas, o después de que la secuencia llegó a `done` (tras 1,9 s de un avance), no lanza, no cambia `building.stage` ni llama `showStage` de nuevo; `flutter analyze` sin issues; los grupos `advance`, `correction` e `inauguration` (T21–T23) pasan sin cambiar expectativas.

**Decision log:**

- 2026-12-20 — `_finished` lo pone `_finish()`, así `done` y `finishNow` dejan la misma marca. `finishNow` hace el cambio de estado pendiente y llama a la misma limpieza que `done`.
- 2026-12-20 — Test extra: `finishNow` seguido de un `update` directo no vuelve a tocar escala, pluma ni `showStage`. Es el caso en que otro componente termina la secuencia antes en el mismo tick: el motor la actualiza una vez más antes de sacarla del árbol. Sin ese test, quitar la guarda de `update` no hacía fallar nada.
- 2026-12-20 — La guarda de `onMount` (se quita sola si ya terminó) queda porque la pide el contrato, pero hoy ningún test llega a ella: en Flame 1.38.2, quitar un componente que todavía no se montó cancela su alta (`_removeChild` → `dequeueAdd`), así que `onMount` nunca corre. Solo se alcanzaría si la secuencia tuviera un `onLoad` asíncrono. El test "sin montar" del criterio pasa por la cancelación del alta.
- 2026-12-20 — La guarda de `finishNow` también sobrevive a la mutación: una segunda llamada sin ella no cambia nada observable (`_swapped` ya está y las piezas ya son `null`). Se deja para que la segunda llamada no vuelva a fijar escala y pluma.

**Outcome:**

Hecha. `ConstructionSequence.finishNow` deja el edificio en `to` y en reposo y quita todas las piezas en el acto; `update` y `onMount` no hacen nada después. Tests: grupo `finishNow` en `construction_sequence_test.dart` (9). `flutter analyze` sin issues; 712 tests pasan.

## T25 — `HabitSiteComponent`: hábito guardado sin secuencia y cada cambio con su secuencia

**Requisitos:** 1.2, 1.4, 2.1, 3.3, 4.1, 7.1 (toque encimado en la escena), 7.2 (saltos y toque encimado); regresión sin fase roja propia: 3.2 (confeti repetido), 7.3 (toques seguidos), 7.4 (guardado fallido)
**Depende de:** T1 (`transitionFor`), T17 (campo `_building` y `ref.listen(reduceMotionProvider, ...)` en `HabitSiteComponent`), T24 (`finishNow` sincrónico; con él, T21–T23)

**Descripción:**

Reescribir el `ref.listen(habitStoreProvider, ...)` de `HabitSiteComponent` para que reaccione a **cada** cambio del store (design.md, `HabitSiteComponent` (modificado); Manejo de errores). La creación (`previous == null && habit != null`) sigue como hoy (limpia la parcela, centra la cámara, `_addBuilding` con `stage: habit.stage`) hasta T26. Con un hábito guardado al montar, `_addBuilding(saved)` como hoy, sin secuencia (1.2).

- **Lo que se conserva de T17:** el campo `_building` que asigna `_addBuilding` es el único edificio (ningún cambio crea otro) y el `addToGameWidgetBuild(() => ref.listen(reduceMotionProvider, ...))` sigue registrado tal cual. Los dos `addToGameWidgetBuild` van antes de `super.onMount()`.
- **Campo nuevo:** `ConstructionSequence? _sequence`, la última secuencia agregada.
- **Cada cambio con edificio** (`habit != null`, `_building != null`, sin ser la creación): el estado de partida es `current = _sequence?.to ?? _building!.stage` (si la secuencia ya terminó sola, su `to` es igual a `building.stage`, T21; si está en curso, es el estado al que va a llegar). `kind = transitionFor(current, habit.stage)`:
  - `null` → no hace nada: ni `finishNow` ni secuencia nueva (1.4; una secuencia en curso hacia ese mismo estado sigue).
  - cualquier otro → `_sequence?.finishNow()` (sincrónico, T24: el edificio queda en el `to` de la anterior) y `_sequence = null`; después, si `jump`, `_building!.showStage(habit.stage)`; si no, `_sequence = ConstructionSequence(building: _building!, kind: kind, to: habit.stage, style: SequenceStyle.full)` agregada a `game.world` (el padre del edificio). El estilo `reduced` llega en T28.

Por qué `current` sale de la secuencia y no de `building.stage` (diseño literal): con una secuencia de avance en curso antes del cambio a 1,1 s, `building.stage` todavía es N; un hábito republicado con los mismos días (N+1) daría `advance` otra vez y cortaría la animación (1.4), y un destildar o un guardado fallido que vuelve a N daría `null` y la secuencia terminaría igual en N+1 (7.2, 7.4). Desde el `to` de la secuencia los dos casos salen bien.

Regresión (absorbe la antigua T27, que no tenía un test que pudiera fallar primero): con el listener de arriba ya salen bien el guardado fallido (7.4: el store publica 4 días y vuelve a 3, que es un segundo cambio con el avance en curso, o agregado y todavía sin montar si falla antes de un `update`, caso "sin montar" de T24), los toques seguidos (7.3: cada toque es un cambio más con `finishNow`) y el confeti repetido (3.2: 7 → 6 → 7 son una corrección y una inauguración nuevas, T23). Estos tests se escriben después de que pase el rojo de esta tarea y deben pasar sin tocar el código; si alguno falla, el arreglo va en esta misma rama de cambios. El guardado fallido se arma con `FakeHabitRepository.failNext` (falla antes del primer `update`) y con `pending = Completer<void>()` y `completeError(const HabitStorageException('test'))` (falla con el avance corriendo); el `Future` de `toggleToday()` termina con `HabitStorageException` (lo relanza el store) y el test lo espera con `expectLater(future, throwsA(isA<HabitStorageException>()))`.

Tests en `test/game/plot/habit_site_component_test.dart`, grupo `stage changes`, con `pumpCityGame` y overrides de `habitRepositoryProvider` (`FakeHabitRepository`), `initialHabitProvider` (`Habit.restore` con N fechas de ayer hacia atrás respecto de un `now` fijo) y `clockProvider.overrideWithValue(() => now)` (así hoy no es un día cumplido y `toggleToday()` tilda). Tras montar, un `tester.pump()` (el edificio se monta un cuadro después, como el test 1.3 existente). Tras cada cambio del store, `game.update(0)` (procesa el alta) y después pasos de `game.update(0.01)`, con el tiempo contado en el test. Los saltos y las republicaciones se hacen con `container.read(habitStoreProvider.notifier).state = ...` (setter `@visibleForTesting`, Riverpod 3.5.0; `Habit` no redefine `==`, así otra instancia siempre notifica). "En el mundo" = `game.world.children` tras un `game.update(0)`. El test rojo es el de 2.1: con el listener actual, que solo reacciona a la creación (`previous == null && habit != null`), tildar no crea ninguna `ConstructionSequence`. Los de 1.2 / 3.3 y 1.4 (sin secuencia) ya pasan hoy y quedan como guardas de lo que la rama nueva no debe romper.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.2 / 3.3 — con un hábito guardado de N días, N en 0, 3 y 7: el edificio está en `stageFor(N)` (`plotMarked`, `structure`, `inaugurated`) y en el mundo no hay `ConstructionSequence`, `TruckComponent`, `DustCloudComponent` ni `ConfettiComponent`, ni al montar ni después de 3 s en pasos de 10 ms.
- 2.1 — con 3 días, `toggleToday()`: en el mundo hay exactamente una `ConstructionSequence` con `kind == advance` y `to == lowerFloors` y un `TruckComponent`; tras el paso que cruza 1,9 s, el edificio (la misma instancia de antes) está en `lowerFloors` y no queda secuencia, camión ni polvo.
- 4.1 — a continuación, `toggleToday()` otra vez (destildar): una `ConstructionSequence` con `kind == correction` y `to == structure`; en ningún paso hasta 0,6 s hay `TruckComponent`; tras el paso que cruza 0,6 s el edificio está en `structure` y no queda secuencia.
- 1.4 (sin secuencia) — con 3 días, publicar otra instancia de `Habit.restore` con las mismas fechas: el edificio sigue siendo la misma instancia, en `structure`, y no aparece `ConstructionSequence` ni `TruckComponent`, ni tras 1 s de pasos.
- 1.4 (con secuencia en curso) — con 3 días, `toggleToday()` y, a 0,5 s, publicar otra instancia con las mismas 4 fechas: la `ConstructionSequence` del mundo es la misma instancia de antes (no se terminó ni se reemplazó), `building.stage` sigue en `structure` a 0,5 s y a 1,09 s, y la secuencia termina normal (en `lowerFloors` tras el paso que cruza 1,9 s).
- 7.1 / 7.2 (toque encimado) — con 3 días, `toggleToday()` y, a 0,5 s, `toggleToday()` (destildar): inmediatamente después, sin `update`, `building.stage == lowerFloors` (`finishNow` de la anterior); tras `game.update(0)` hay exactamente una `ConstructionSequence`, con `kind == correction` y `to == structure`, y ningún `TruckComponent`; tras 0,6 s más el edificio está en `structure == habit.stage` y no queda secuencia.
- 7.2 (salto) — con 3 días, publicar un hábito con 5 fechas: `building.stage == upperFloors` inmediatamente, sin `update`, y en el mundo no hay `ConstructionSequence`; publicar después uno con 3 fechas: `structure` al instante, sin secuencia. Con una secuencia de avance en curso (`toggleToday()` desde 3 días, a 0,5 s), publicar uno con 6 fechas: `building.stage == roofAndGlass` al instante, tras `game.update(0)` no hay secuencia, camión ni polvo, y sigue en `roofAndGlass` tras 2 s de pasos.
- 7.3 (regresión) — con 3 días, `toggleToday()`, a 0,2 s `toggleToday()` (destildar) y a 0,4 s `toggleToday()` (tildar): en ningún paso de 10 ms hay en el mundo más de un `TruckComponent`, más de un `DustCloudComponent` ni más de una `ConstructionSequence`; cuando termina la última secuencia, `building.stage == lowerFloors == habit.stage`.
- 7.4 (regresión, falla antes del primer `update`) — con 3 días y `failNext = true`, `toggleToday()` y esperar su `Future` (termina con `HabitStorageException`) sin `update` entre medio: el store volvió a 3 días y `building.stage == lowerFloors` (el avance terminó con `finishNow` sin haberse montado); tras un `game.update(0.01)` y un `game.update(0)` hay exactamente una `ConstructionSequence`, con `kind == correction` y `to == structure`; en ningún paso hasta 0,6 s hay `TruckComponent`; tras el paso que cruza 0,6 s el edificio está en `structure` y no queda secuencia ni polvo.
- 7.4 (regresión, falla con el avance en curso) — con 3 días y `pending = Completer<void>()`, `toggleToday()`; a 0,5 s, `pending.completeError(const HabitStorageException('test'))` y esperar el `Future` (termina con `HabitStorageException`): sin `update` entre medio, `building.stage == lowerFloors`; tras `game.update(0)` hay exactamente una `ConstructionSequence` (`correction`, `to == structure`) y ningún `TruckComponent`; tras 0,6 s más el edificio está en `structure == habit.stage` y no queda secuencia, camión ni polvo.
- 3.2 (regresión) — con 6 días pasados, `toggleToday()` (inauguración): tras el paso que cruza 1,3 s hay un `ConfettiComponent`; tras 3 s no queda confeti ni secuencia y el edificio está en `inaugurated`. `toggleToday()` (destildar, corrección): en ningún paso hasta 1 s hay `ConfettiComponent` y el edificio termina en `roofAndGlass`. `toggleToday()` otra vez: tras el paso que cruza 1,3 s hay de nuevo exactamente un `ConfettiComponent` y, tras 3 s, `building.stage == inaugurated == habit.stage`.
- Diseño — en todos los criterios anteriores, cuando no hay secuencia en el mundo, `building.stage == habit.stage` y hay exactamente un `BuildingComponent`; los tests del grupo `reduce motion` de T17 y los existentes del archivo (incluido `expectOneBuildingOnPlot` tras crear, que cambia recién en T26) pasan sin cambiar expectativas; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-20 — Cada cambio que no es la creación va a `_playChange(habit)`, con la guarda `habit != null && _building != null`. La rama de creación quedó igual (la cambia T26) y el estilo es siempre `full` (T28).
- 2026-12-20 — Los tests usan un ayudante `_Site` con un reloj `t` que se reinicia en cada cambio del store y suma los mismos pasos de 0,01 que la secuencia, así los dos cruzan cada umbral en el mismo paso. Los "inmediatamente, sin `update`" se miran sobre la referencia guardada del edificio: el ayudante `inWorld` hace un `game.update(0)`.
- 2026-12-20 — Los tests de regresión (7.3, los dos de 7.4 y 3.2) pasaron sin tocar el código.
- 2026-12-20 — Mutaciones probadas, todas detectadas: `current` desde `building.stage` (fallan 1.4 en curso, 7.1/7.2 y los dos de 7.4), sin `finishNow` (7.1/7.2, salto en curso, 7.3 y los dos de 7.4), `finishNow` también con transición `null` (1.4 en curso), salto animado (los dos de salto) y un edificio nuevo por cambio (todos los de cambio).
- 2026-12-20 — Sin `_sequence = null` tras `finishNow` no fallaba ningún test: tras un salto quedaba la secuencia vieja ya terminada y el cambio siguiente partía de su `to`. Se agregó al test "salto con avance en curso" un tilde final (6 días + hoy) que tiene que dar `inauguration`; con la mutación da `jump`.

**Outcome:**

Hecha. `HabitSiteComponent` reacciona a cada cambio del store: parte de `_sequence?.to ?? building.stage`, no hace nada si no hay transición, termina la secuencia en curso con `finishNow`, muestra los saltos al instante y arranca una `ConstructionSequence` `full` para el resto, siempre sobre el mismo edificio. Tests: grupo `stage changes` en `habit_site_component_test.dart` (14). `flutter analyze` sin issues; 726 tests pasan.

## T26 — `HabitSiteComponent`: inicio de obra al crear el hábito

**Requisitos:** 5.1, 5.2, 5.3, 3.4 (soporte: el inicio no lanza confeti en la escena)
**Depende de:** T13 (`BuildingComponent` sin estado no dibuja), T17 (`_addBuilding` con `reduceMotion`), T23 (con `start`, camión y polvo se van en `done`, sin confeti), T25 (campos `_building` y `_sequence`; con él, T21 y sus campos públicos `kind` y `to`)

**Descripción:**

Cambiar la rama de creación (`previous == null && habit != null`) del `ref.listen(habitStoreProvider, ...)` de `HabitSiteComponent` (design.md, `HabitSiteComponent` (modificado): "En `start` primero retira los árboles y centra la cámara y agrega el edificio vacío"). Hoy (tras T25) agrega el edificio ya en `habit.stage`; con eso el test rojo de 5.2 falla, porque el edificio nace en `plotMarked`. El cambio:

- `_addBuilding` pasa a recibir `(Plot plot, BuildingStage? stage)` y conserva lo de T17 (asigna `_building` y le pone `reduceMotion = ref.read(reduceMotionProvider)`); el montaje con hábito guardado lo llama con `(saved.plot, saved.stage)`, sin cambios de comportamiento.
- En la creación, en este orden: `clearPlot` y `centerOnPlot` (como hoy); `_addBuilding(habit.plot, null)` (edificio **sin estado**); y `_sequence = ConstructionSequence(building: _building!, kind: StageTransition.start, to: habit.stage, style: SequenceStyle.full)` agregada a `game.world` **después** del edificio (un hábito recién creado tiene 0 días, así `habit.stage == plotMarked` y `transitionFor(null, plotMarked) == start`, T1). El estilo `reduced` llega en T28.
- Las ramas de cambio de T25 no se tocan: un cambio posterior parte de `_sequence?.to ?? _building!.stage`, así tildar durante el inicio en curso parte de `plotMarked`.

Tests en `test/game/plot/habit_site_component_test.dart`, grupo `start` (nuevo), con el `pumpGame` y el `createHabit` existentes; tras `createHabit` y `tester.pump()`, `game.update(0)` (procesa las altas) y después pasos de `game.update(0.01)`, con el tiempo contado en el test. "En el mundo" = `game.world.children` tras un `game.update(0)`. El test rojo es el de 5.2.

Tests existentes que hoy esperan `plotMarked` justo después de crear y pasan a avanzar el inicio completo (`game.update(0)` y pasos de `game.update(0.01)` hasta cruzar 1,9 s) antes de sus expectativas, que no cambian:

- `habit_site_component_test.dart`, "1.2 creating the habit adds one building on its plot": avanza antes de `expectOneBuildingOnPlot`. El helper no cambia y "1.3 a saved habit shows its building on mount" tampoco (hábito guardado: `plotMarked` al montar, sin secuencia).
- `test/ui/city_app_test.dart`, "1.2 / 2.2: creating the habit shows building and badge" (~línea 410): avanza con el `game` que devuelve `pumpCityApp` después de `createWithTaps` y antes de `building.stage == plotMarked`. "1.3 / 4.2: a saved habit opens with building and badge" no cambia.

**Criterios de aceptación (trazados desde requirements.md):**

- 5.1 — tras crear el hábito y el primer `game.update(0)`: no hay `DecorComponent` que toque la parcela, la cámara está centrada en ella (los tests 6.5 y 6.6 siguen pasando sin cambios), y en el mundo hay exactamente un `BuildingComponent` (en `habit.plot`), exactamente una `ConstructionSequence` con `kind == start` y `to == plotMarked`, y tras el primer paso de 10 ms exactamente un `TruckComponent` y un `DustCloudComponent`; `tester.takeException()` es `null`.
- 5.2 — inmediatamente tras crear (sin `update`) y a 0,5 s y 1,09 s: `building.stage == null`, `building.stagePicture.stage == null`, `building.crane == null` y `building.workers == null` (con `stage == null` el edificio no hace ninguna llamada al canvas, T13).
- 5.3 — a 1,11 s `building.stage == plotMarked`; tras el paso que cruza 1,9 s y un `game.update(0)`: el edificio es la misma instancia del primer cuadro, `building.stage == plotMarked == habit.stage`, `building.workers != null`, hay exactamente un `BuildingComponent` y en el mundo no hay `ConstructionSequence`, `TruckComponent` ni `DustCloudComponent`.
- 3.4 (soporte) — en ningún paso de 10 ms desde la creación hasta 3 s hay un `ConfettiComponent` en el mundo.
- Sin regresiones — "7.2 a failed save adds no building" y "7.2 a failed save leaves the scene as it was" pasan sin cambios y además, tras un `game.update(0)`, no hay `ConstructionSequence` ni `TruckComponent` en el mundo; los dos tests de creación de la lista de arriba pasan con sus expectativas originales (incluido el badge en `city_app_test.dart`); los grupos `stage changes` (T25) y `reduce motion` (T17) pasan sin cambiar expectativas; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-20 — El grupo `start` reutiliza el ayudante `_Site` de T25 (reloj `t` desde la creación). El "inmediatamente, sin `update`" de 5.2 se mira tras el `tester.pump()` que monta el edificio y antes de cualquier `game.update` del test: el edificio carga en un `onLoad` asíncrono y no está en el mundo antes de ese cuadro.
- 2026-12-20 — Se agregó un test que no pide ningún criterio pero sí la descripción: tildar a 0,5 s del inicio termina el inicio con `finishNow` (`plotMarked` al instante) y arranca un `advance` hacia `excavation`. Es el único que detecta no guardar el inicio en `_sequence`.
- 2026-12-20 — Agregar la secuencia antes que el edificio no fallaba ningún test: Flame 1.38.2 asigna el `parent` en `add`, así la secuencia encuentra `building.parent` igual. Lo que cambia es el montaje: con el orden correcto la secuencia espera detrás del edificio que carga, y al revés se monta antes que él. 5.1 ahora mira, tras crear y un `game.update(0)` sin `pump`, que no haya más secuencias que edificios en el mundo.
- 2026-12-20 — Mutaciones probadas, todas detectadas: edificio nacido en `habit.stage` (5.2), secuencia antes del edificio (5.1), inicio sin guardar en `_sequence` (tildar a mitad del inicio) y un guardado fallido que publica y revierte el hábito (los dos 7.2; con la variante que quita el edificio al revertir, la secuencia huérfana revienta en `onMount`). Las líneas nuevas de los 7.2 no se pudieron aislar como las únicas que fallan: cualquier secuencia en un guardado fallido rompe antes una expectativa existente o el montaje.

**Outcome:**

Hecha. Al crear el hábito, `HabitSiteComponent` limpia la parcela, centra la cámara, agrega el edificio vacío (`_addBuilding(Plot, BuildingStage?)` con `null`) y después la `ConstructionSequence` `start` hacia `plotMarked`, guardada en `_sequence`; un cambio posterior parte de ella. Tests: grupo `start` en `habit_site_component_test.dart` (5); "1.2 creating the habit adds one building on its plot" y "1.2 / 2.2: creating the habit shows building and badge" avanzan el inicio completo antes de sus expectativas, y los dos "7.2 a failed save" miran además que no haya secuencia ni camión. `flutter analyze` sin issues; 731 tests pasan.

## T27 — Eliminada (fusionada en T25)

Se quitó al iterarla: ninguno de sus casos podía fallar primero. Con el listener de T25 (`current = _sequence?.to ?? _building!.stage`, `finishNow` y secuencia nueva en cada cambio) y `finishNow` de T24 ya salen bien el toque encimado (7.1, que T25 ya prueba), los toques seguidos (7.3), el guardado fallido (7.4) y el confeti repetido (3.2); el "arreglo" que proponía (guardar la secuencia y llamar `finishNow`) es lo que implementa T25. Sus casos pasaron a T25 como criterios de regresión. El ID no se reutiliza para no renumerar el resto.

## T28 — `HabitSiteComponent`: secuencia `reduced` con "reducir movimiento"

**Requisitos:** 8.1, 8.3, 3.5 (la inauguración reducida dura 1,65 s, en la escena)
**Depende de:** T17 (`reduceMotionProvider` y su lectura en `HabitSiteComponent`), T23 (con `reduced`, `ConstructionSequence` ya da: sin camión por T22, confeti de 12 piezas y `done` a 1,65 s por T4), T25 (rama de cambios, hoy con `SequenceStyle.full` fijo), T26 (rama de creación, hoy con `SequenceStyle.full` fijo)

**Descripción:**

Se ejecuta antes de T31–T37 (decisión del usuario, 2026-12-21), con la línea de tiempo actual de `sequence_timeline.dart` (la de T2: camión 0–0,9 s, cambio de estado a 1,1 s, fin del avance a 1,9 s; sin `travel` ni `truck_route.dart`). `HabitSiteComponent` no llama a `sequenceFrame` ni a `sequenceLength` (lo hace `ConstructionSequence`), así que el cambio del camión no toca el código de esta tarea; con `reduced` la línea de tiempo tampoco usará `travel` (T32). Lo único atado a los tiempos de `full` es el test del criterio "estilo fijado al arrancar"; T32 lo retemporiza a V junto con el resto de `habit_site_component_test.dart`.

Conectar `reduceMotionProvider` con el estilo de cada secuencia (design.md, `reduceMotionProvider` y `ReduceMotionSync`: "La secuencia lee el provider al arrancar"). En los dos únicos puntos de `HabitSiteComponent` que crean una `ConstructionSequence` — la rama de cambios (T25) y la creación (T26) — reemplazar `style: SequenceStyle.full` por `ref.read(reduceMotionProvider) ? SequenceStyle.reduced : SequenceStyle.full`, leído al crear la secuencia. Nada más cambia: los saltos siguen con `showStage` directo, el estado de partida sigue siendo `_sequence?.to ?? _building!.stage` y `finishNow` igual; `ConstructionSequence` ya resuelve `reduced` por sí sola (T22–T23). Como el estilo se fija en el constructor, una secuencia en curso no cambia de estilo si el provider cambia a mitad. El test rojo es el de 8.1 (avance): con el código de T25 aparece el camión.

Tests en `test/game/plot/habit_site_component_test.dart`, grupo `reduce motion` (existe desde T17). Para tildar y destildar, el armado de T25 (`pumpCityGame`, `FakeHabitRepository`, `initialHabitProvider` con N fechas de ayer hacia atrás, `clockProvider` fijo, un `tester.pump()` tras montar, `game.update(0)` tras cada cambio del store y pasos de `game.update(0.01)` con el tiempo contado en el test); para crear, el armado de T26 (`pumpGame` y `createHabit`). El provider se fija con `containerOf(tester).read(reduceMotionProvider.notifier).set(...)` antes del cambio del store. "En el mundo" = `game.world.children` tras un `game.update(0)`.

**Criterios de aceptación (trazados desde requirements.md):**

- 8.1 (avance) — con el provider en `true` y 3 días, `toggleToday()`: en el mundo hay exactamente una `ConstructionSequence` con `kind == advance` y `to == lowerFloors`; en ningún paso de 10 ms hasta 0,5 s hay un `TruckComponent`; en todos esos pasos `building.stagePicture.scale == Vector2(1, 1)` y `building.crane!.jib.angle == 0`; a 0,14 s `building.stage == structure` y a 0,16 s `lowerFloors`; tras el paso que cruza 0,3 s no hay `ConstructionSequence` ni `DustCloudComponent` y `building.stage == lowerFloors == habit.stage`.
- 8.1 (corrección) — a continuación, `toggleToday()` (destildar): una `ConstructionSequence` con `kind == correction` y `to == structure`; ningún `TruckComponent` y la escala en (1, 1) en todos los pasos; tras el paso que cruza 0,3 s (la corrección `full` seguiría hasta 0,6 s) no hay `ConstructionSequence` ni `DustCloudComponent` y el edificio está en `structure`.
- 8.1 (inicio) — con el provider en `true`, crear el hábito: una `ConstructionSequence` con `kind == start` y `to == plotMarked`; en ningún paso hasta 0,5 s hay un `TruckComponent`; a 0,14 s `building.stage == null` y a 0,16 s `plotMarked`, con `building.workers!.reduceMotion == true`; tras el paso que cruza 0,3 s no hay `ConstructionSequence` ni `DustCloudComponent`.
- 8.3 — con el provider en `true` y 6 días, `toggleToday()`: una `ConstructionSequence` con `kind == inauguration`; en ningún paso hasta 2 s hay un `TruckComponent`; a 0,14 s no hay `ConfettiComponent` y a 0,16 s hay exactamente uno, con `pieces == reducedConfettiPieces`.
- 8.3 / 3.5 (duración reducida) — en esa inauguración, a 1,64 s siguen montados el `ConfettiComponent` y la `ConstructionSequence`; tras el paso que cruza 1,65 s no hay ninguno de los dos y `building.stage == inaugurated == habit.stage`.
- Diseño (estilo fijado al arrancar) — con los tiempos actuales de la línea de tiempo `full`: con el provider en `false` y 3 días, `toggleToday()` y, a 0,2 s, `set(true)`: el `TruckComponent` sigue en el mundo, a 1,09 s `building.stage == structure`, a 1,11 s `lowerFloors`, y tras el paso que cruza `sequenceLength(StageTransition.advance, SequenceStyle.full)` (leído en el test, no el literal 1,9) no queda secuencia ni camión. A la inversa, con el provider en `true`, `toggleToday()` y a 0,1 s `set(false)`: nunca aparece un `TruckComponent` y tras el paso que cruza 0,3 s no queda secuencia.
- 8.1 (sin regresión) — con el provider en `false` (por defecto), los grupos `stage changes` (T25, el avance sigue con camión) y `start` (T26) tal como están hoy (línea de tiempo de T2), y los tests de T17 del grupo `reduce motion`, pasan sin cambiar expectativas; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-21 — La expresión `ref.read(reduceMotionProvider) ? SequenceStyle.reduced : SequenceStyle.full` quedó en un método privado `_style()` que usan los dos puntos (creación y `_playChange`), para no repetirla. Se lee al crear cada secuencia, como pide la tarea.
- 2026-12-21 — Para que el grupo `reduce motion` use el armado de T25, `now`, `habitWith` y el `pumpSaved(tester, days)` del grupo `stage changes` subieron al nivel de `main`; el último se llama ahora `pumpSite` (el grupo `reduce motion` ya tenía su propio `pumpSaved`). Los tests de `stage changes` no cambiaron de expectativas, solo el nombre del ayudante.
- 2026-12-21 — Rojo: con el código de T25–T26 fallaron 6 de los 7 tests nuevos por la razón esperada (aparece el `TruckComponent` de la secuencia `full`, o la secuencia o el confeti siguen montados después del fin reducido). "Encenderlo a mitad del avance mantiene el `full`" pasaba desde antes: con el estilo fijo en `full` es lo que ya ocurre, y queda como guarda.
- 2026-12-21 — Mutaciones probadas, las dos detectadas: `full` fijo en la creación (falla "8.1 crear el hábito con inicio reducido") y `full` fijo en `_playChange` (fallan 5: avance, corrección, los dos de 8.3 y "apagarlo a mitad del avance mantiene el `reduced`"). "Encenderlo a mitad" no lo rompe ninguna mutación de `HabitSiteComponent`: el estilo lo fija el constructor de `ConstructionSequence` (T21).

**Outcome:**

Hecha. `HabitSiteComponent` crea cada `ConstructionSequence` (inicio y cambios) con `SequenceStyle.reduced` si `reduceMotionProvider` está en `true` al arrancarla, y `full` si no; una secuencia en curso conserva su estilo. Tests: 7 nuevos en el grupo `reduce motion` de `habit_site_component_test.dart` (avance, corrección, inicio, confeti reducido, duración de 1,65 s y estilo fijado al arrancar en los dos sentidos). `flutter analyze` sin issues; 726 tests pasan.

## T29 — `ReduceMotionSync` en `CityApp`

**Requisitos:** 8.1, 8.2, 8.3 (soporte las tres: "reducir movimiento activo en el sistema" llega a `reduceMotionProvider`)
**Depende de:** T17 (`reduceMotionProvider` con `set(bool)`); por orden de ejecución, después de T31–T37 y T28 (no usa nada de ellas)

**Descripción:**

Crear `lib/ui/reduce_motion_sync.dart` con `ReduceMotionSync`, `ConsumerStatefulWidget` con `final Widget child` (design.md, `reduceMotionProvider` y `ReduceMotionSync`), con los mismos imports que el resto de `lib/ui/`: `flutter_riverpod` y `material_ui` (que reexporta `package:flutter/widgets.dart`; en `lib/` no se importa `package:flutter/...` directo). `build` devuelve `widget.child` tal cual: no dibuja nada propio. En `didChangeDependencies` lee `MediaQuery.disableAnimationsOf(context)` (se suscribe solo a ese dato del `MediaQuery`) y lo publica en `reduceMotionProvider` con `ref.read(reduceMotionProvider.notifier).set(value)`, **diferido a `WidgetsBinding.instance.addPostFrameCallback`** (con `if (!mounted) return;` dentro). El diferido es obligatorio: flutter_riverpod 3.5.0 no deja modificar un provider dentro de `didChangeDependencies` (lanza "Tried to modify a provider while the widget tree was building.", `provider_scope.dart`); el callback corre al final del mismo cuadro, así que el valor está publicado al terminar el `pump` que lo leyó. Un `set` con el mismo valor no notifica (T17).

En `CityApp`, envolver solo el `RiverpodAwareGameWidget` del `Stack`: `ReduceMotionSync(child: RiverpodAwareGameWidget(key: _gameKey, game: _game))`. Queda debajo del `ProviderScope` y del `MaterialApp` (que viene de `material_ui`). El `MediaQuery` no lo arma el `MaterialApp` (material_ui 1.12.0, `app.dart`: "MaterialApp never introduces its own MediaQuery; the View widget takes care of that"), sino el `View` raíz con `MediaQuery.fromView`, que toma `disableAnimations` de `platformDispatcher.accessibilityFeatures` y se reconstruye cuando cambia; por eso el `FakeAccessibilityFeatures` del test llega a `ReduceMotionSync`. El resto del `Stack` (`BuildingBadgeLayer` con la insignia `DsCheckboxChip` desde PR #15, `BottomPanel`, `ToastHost`) no se toca: `ReduceMotionSync` solo envuelve la escena.

El test rojo es el primero de `test/ui/reduce_motion_sync_test.dart` (el archivo de `lib/ui/` todavía no existe). Armado: `ProviderScope(child: MediaQuery(data: MediaQueryData(disableAnimations: ...), child: ReduceMotionSync(child: const SizedBox(key: ...))))`, con el `MediaQuery` cambiado reconstruyendo el árbol con otro valor; el container se toma con `ProviderScope.containerOf(tester.element(find.byType(ReduceMotionSync)))`. El de `test/ui/city_app_test.dart` usa `pumpCityApp`, `containerOf(tester)` y `tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true)` antes de montar, con `addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue)`.

**Criterios de aceptación (trazados desde requirements.md):**

- 8.1 / 8.2 / 8.3 (soporte, publicación) — con `disableAnimations: true`, al terminar el primer `tester.pumpWidget` (sin `pump` extra), `reduceMotionProvider` vale `true` y `tester.takeException()` es `null` (una publicación sincrónica en `didChangeDependencies` haría fallar este punto); al reconstruir con `disableAnimations: false` (otro `pumpWidget` con el mismo árbol), vale `false`; al volver a `true`, `true` otra vez; ningún paso deja excepción.
- Diseño (sin dibujo propio) — el elemento de `ReduceMotionSync` tiene un solo hijo (`visitChildren`) y el `widget` de ese hijo es `identical` al `SizedBox` pasado como `child`; `find.descendant(of: find.byType(ReduceMotionSync), matching: find.byType(SizedBox))` encuentra exactamente uno.
- Diseño (en `CityApp`) — con `FakeAccessibilityFeatures(disableAnimations: true)` y `pumpCityApp`, `containerOf(tester).read(reduceMotionProvider)` es `true` y hay exactamente un `ReduceMotionSync`, ancestro del `RiverpodAwareGameWidget<CityGame>`; sin el valor de prueba (por defecto), el provider es `false`. Los tests existentes de `city_app_test.dart` (incluidos "the city scene fills the whole screen" y los de la insignia `DsCheckboxChip`) pasan sin cambiar expectativas.
- Diseño (capas) — `lib/game/` no importa nada de `lib/ui/` (en particular `reduce_motion_sync.dart`); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-21 — `ReduceMotionSync` lee `MediaQuery.disableAnimationsOf(context)` en `didChangeDependencies`, guarda el valor en una variable local y lo publica con `WidgetsBinding.instance.addPostFrameCallback` (`if (!mounted) return;` y después `ref.read(reduceMotionProvider.notifier).set(value)`). `build` devuelve `widget.child`. En `CityApp` el primer hijo del `Stack` pasa a ser `ReduceMotionSync(child: RiverpodAwareGameWidget(key: _gameKey, game: _game))`; el comentario de `CityApp` lo menciona.
- 2026-12-21 — Tests: `test/ui/reduce_motion_sync_test.dart` con "8.1 publishes the system setting at the end of the frame" (`true` → `false` → `true` con tres `pumpWidget`, sin `pump` extra, `takeException` nulo en cada paso) y "draws nothing of its own: its only child is the given one". En `city_app_test.dart`, grupo `reduce motion`: "8.1 the system setting reaches the provider" (con `FakeAccessibilityFeatures(disableAnimations: true)`) y "stays off when the system does not ask for it".
- 2026-12-21 — Desvío: el test existente "the badge layer sits between the game and the panel, the toast on top" pedía `stack.children[0]` de tipo `RiverpodAwareGameWidget<CityGame>`, algo que envolver la escena vuelve imposible (la tarea no lo había previsto). Ahora pide un `ReduceMotionSync` cuyo `child` es el `RiverpodAwareGameWidget<CityGame>`: la escena sigue siendo la capa de abajo. Los demás tests de `city_app_test.dart` (incluidos "the city scene fills the whole screen" y los de la insignia `DsCheckboxChip`) pasan sin cambios.
- 2026-12-21 — Rojo: primero no compiló (sin `lib/ui/reduce_motion_sync.dart`); con un stub que solo devolvía `child` fallaron los dos tests de publicación (provider en `false` en vez de `true`, en el widget suelto y en `CityApp`). El de "sin dibujo propio" pasó con el stub, como corresponde.
- 2026-12-21 — Mutaciones probadas, una por vez y restauradas: `set` sincrónico en `didChangeDependencies`, sin el diferido (los 30 tests de los dos archivos fallan con "Tried to modify a provider while the widget tree was building."); publicar solo la primera vez (1: 8.1 del widget, no sigue el cambio); leer `platformDispatcher.accessibilityFeatures` en vez del `MediaQuery` (1: 8.1 del widget); `build` envolviendo el hijo en un `SizedBox` (1: sin dibujo propio); en `CityApp`, el `ReduceMotionSync` envolviendo otro hijo y la escena sin envolver (2: 8.1 de `CityApp` y el orden de capas); envolviendo todo el `Stack` (1: el orden de capas). Sobrevive leer y publicar en `build` en vez de `didChangeDependencies`: es equivalente, porque `build` también se vuelve a correr cuando cambia ese dato del `MediaQuery`; se deja en `didChangeDependencies` como pide el diseño.

**Outcome:**

Hecha. `ReduceMotionSync` (`lib/ui/reduce_motion_sync.dart`) lee "reducir movimiento" del sistema con `MediaQuery.disableAnimationsOf` y lo publica en `reduceMotionProvider` al final del mismo cuadro, sin excepciones, y lo vuelve a publicar cuando cambia; no dibuja nada propio. En `CityApp` envuelve solo la escena (`RiverpodAwareGameWidget`); con el sistema en "reducir movimiento" el provider queda en `true` al montar, y en `false` por defecto. `lib/game/` no importa nada de `lib/ui/`. Tests: 4 nuevos (2 en `reduce_motion_sync_test.dart`, 2 en `city_app_test.dart`) y uno existente ajustado al envoltorio (ver Decision log). `flutter analyze` sin issues; 762 tests pasan.

## T30 — Verificación manual en el A55

**Requisitos:** 9.1, 9.2 (y, en el dispositivo, lo que los tests no ven: 1.1, 1.2, 1.5, 2.1–2.10, 3.1–3.3, 3.5, 4.1, 4.2, 5.1–5.3, 6.1–6.4, 7.1, 7.3, 7.4, 8.1–8.3)
**Depende de:** T1–T26, T28, T29, T31–T37 (T27 fue eliminada)

**Descripción:**

Tarea sin test automático (requirements.md, Requirement 9; design.md, Estrategia de testing, "Manual en el A55"). Cubre lo que los tests no pueden medir: el aspecto de los 8 estados y de cada secuencia en el teléfono real, los 60 fps, el segundo plano real de Android y "Quitar animaciones" del sistema. Los pasos los hace el usuario; quien ejecuta la tarea los guía de a uno, anota la respuesta de cada paso en el Decision log y resume en el Outcome.

Antes de empezar:

- **Hábito precargado con fechas pasadas (cambio temporal, sin commitear).** En `lib/main.dart`, una constante `const _preloadDays = -1;` y, si es `>= 0` y hay hábito guardado, reemplazar el `initialHabitProvider` por `Habit.restore(...)` del hábito guardado con `_preloadDays` fechas: de ayer hacia atrás (`CalendarDate.fromLocal(DateTime.now())` menos 1, 2, …). Cambiar el valor y volver a lanzar `flutter run --profile` para abrir con N días (en `--profile` no hay hot reload ni hot restart; los pasos 1–4 y 6–10 se pueden hacer con `flutter run` en debug y `R` si el usuario lo prefiere, pero el paso 5 va siempre en `--profile`). Se deshace al final con `git checkout -- lib/main.dart`.
- **La prueba ensucia el hábito.** Se empieza y se termina con los datos de la app borrados (Ajustes → Aplicaciones → Ciudad de Hábitos → Almacenamiento → Borrar datos, o `adb shell pm clear com.ciudaddehabitos.ciudad_de_habitos`); si el usuario tiene un hábito real, lo anota para volver a crearlo.
- "Quitar animaciones" en One UI: Ajustes → Accesibilidad → Mejoras de visibilidad → Quitar animaciones. Anotar cómo está antes de empezar.
- **Zoom para ver el borde.** Al crear el hábito la cámara se centra en la parcela sin cambiar el zoom (`centeredOnPlot`), y con el zoom inicial (1) el borde por el que entra el camión queda fuera de la pantalla en las parcelas lejos del borde (en la del centro, el punto de aparición queda unos 280 px a la derecha del centro de la pantalla, más que la mitad del ancho del A55). En los pasos 1 y 10, alejar el zoom con dos dedos hasta el mínimo antes de crear el hábito o tildar, para ver el camión desde que aparece hasta que desaparece.
- **Elegir la parcela.** Cualquier parcela entera dentro del mapa se puede elegir: los árboles no la invalidan (se retiran al crear el hábito; `isPlotValid` solo mira el mapa). Las parcelas se describen por su posición: el borde que gana depende de la distancia exacta, así que si la parcela elegida queda un tile corrida de la que pide el paso (sobre todo en el centro y en las esquinas), el camión puede entrar por otro borde o usar otro carril; en ese caso se borran los datos y se repite, no es una falla.

1. **Inicio de obra (5.1–5.3, 2.1, 2.6–2.10, 6.1).** Borrar los datos, `flutter run --profile`, alejar el zoom y crear un hábito en la parcela del centro exacto del mapa (a la misma distancia de las cuatro puntas del mapa; los bordes se prueban en el paso 10). Se retiran los árboles, la cámara se centra, el camión aparece entero en el borde de arriba a la derecha (noreste: en el centro exacto los cuatro bordes empatan y gana ese; si la parcela quedó corrida y entra por otro borde, se repite), se ve de frente con la cabina adelante, viene en línea recta por el pasto, junto al lado de adelante derecho de la parcela y sin pisarla, pasa delante o detrás de los árboles según cuál esté más cerca de la cámara, frena junto a la parcela y levanta la caja; el polvo nace junto a las ruedas, del lado que se ve, y en el pico tapa la parcela y el camión estacionado, aparece la parcela marcada debajo del polvo, rebota y el camión vuelve marcha atrás por el mismo carril hasta desaparecer entero en el borde. Toda la secuencia dura unos 5,5 s (2V + 0,8 con V = 7,05 / 3 ≈ 2,35 s; el usuario dice si se siente larga; se anota en el Decision log, no hace fallar la tarea). Los obreros alternan pose cada medio segundo sin moverse de lugar.
2. **Avance, corrección y rebote del suelo (2.1–2.5, 4.1, 4.2).** Tildar: avance 0 → 1 (excavación). Destildar: corrección corta, sin camión ni confeti, vuelve a la parcela marcada y no queda polvo. Tildar de nuevo. En los rebotes de este paso (estados casi todo suelo) mirar el suelo de la parcela: como el rebote escala el dibujo del estado entero desde el centro del rombo (T14), el suelo también se estira apenas (la mitad delantera del rombo baja un 5 % de su distancia al centro y se ensancha un 1,2 %). El usuario dice si se nota como un salto de la parcela; la respuesta se anota en el Decision log como hallazgo a decidir aparte, no hace fallar la tarea.
3. **Los 8 estados al abrir (1.1, 1.2, 1.5, 6.2, 6.3).** Con el cambio temporal, abrir con 0 a 7 días (relanzando la app por cada valor): cada estado aparece directamente, sin camión, polvo, rebote ni confeti; grúa solo en 3, 4 y 5; sin obreros en 7; ningún estado se corta arriba ni se sale de la parcela; árboles delante y detrás se ordenan bien.
4. **Avance en cada estado (2.1, 2.4, 6.4).** Con 1 a 5 días precargados, tildar en cada uno: el polvo del pico tapa todo el edificio (también al pasar a los estados altos) y el camión estacionado; con grúa, la pluma gira y vuelve al disiparse el polvo.
5. **Inauguración y fps (3.1, 3.2, 3.5, 9.1).** Con `showPerfOverlay = true` en `lib/ui/city_app.dart` (cambio temporal) y 6 días precargados (en la parcela del centro del paso 1, la de viaje más largo), tildar: inauguración con confeti al disiparse el polvo; el confeti cae y desaparece, y la secuencia termina cuando además el camión desapareció en el borde (en el centro el camión vuelve después de que cae el confeti); las barras del overlay de la UI y del raster quedan bajo la línea de 16 ms durante toda la secuencia. Destildar y volver a tildar: el confeti sale de nuevo.
6. **Inaugurado al reabrir (3.3).** Con 7 días guardados (del paso 5) y `_preloadDays = -1`, cerrar la app del todo y abrirla: el edificio inaugurado aparece sin confeti.
7. **Toques rápidos y guardado fallido (7.1, 7.3, 7.4).** Con 3 días, tocar la casilla varias veces seguidas: cada toque corta la secuencia anterior al instante y arranca la nueva, nunca hay dos camiones ni dos nubes a la vez, y al final el edificio coincide con la casilla. Con el `throw const HabitStorageException('manual test');` temporal al principio de `SharedPrefsHabitRepository.save` (`lib/data/shared_prefs_habit_repository.dart`, como en habit-checkbox T16), tildar: avance cortado y corrección, termina en el estado anterior con el aviso de error. Deshacer el `throw`.
8. **Segundo plano (9.2).** Tildar y, en medio del polvo, apretar Inicio; volver desde recientes: la secuencia sigue desde donde quedó y termina en el estado correcto. Repetir apagando la pantalla con el botón lateral.
9. **Quitar animaciones (8.1–8.3).** Activar "Quitar animaciones", volver a la app: los obreros quedan quietos en la pose a; tildar y destildar: fundido de polvo corto, sin camión, sin rebote ni giro de grúa. Con 6 días, tildar: confeti con pocas piezas (unas 12). Desactivar y comprobar que vuelve el camión.
10. **Los otros seis lugares de estacionamiento (2.6–2.10; `decisions.md` 2026-12-21, que reemplaza la limitación del 2026-12-17).** El paso 1 ya probó el séptimo (noreste, carril de adelante). Para cada parcela, borrar los datos, alejar el zoom, crear el hábito ahí (el inicio ya trae el camión) y tildar una vez. Entre paréntesis, la parcela de referencia de `truckRouteFor` (T31) para quien guía; al usuario se le describe por su posición:
    - (a) **Noreste, carril de atrás** — la parcela metida en la punta derecha del mapa, tocando los bordes de arriba a la derecha y de abajo a la derecha (`Plot(14, 0)`): de frente, sin espejo, viaje casi nulo (0,05 tile); estaciona del lado de atrás de la parcela y el edificio lo tapa en parte.
    - (b) **Noroeste, carril de adelante** — a unos 3 tiles del borde de arriba a la izquierda, en el medio de ese borde (`Plot(3, 7)`): de frente, espejado, viaje de alrededor de 1 s.
    - (c) **Noroeste, carril de atrás** — la parcela metida en la punta izquierda, tocando los bordes de arriba a la izquierda y de abajo a la izquierda (`Plot(0, 14)`; en esa punta empatan noroeste y suroeste y gana noroeste): de frente, espejado, viaje casi nulo; el edificio lo tapa en parte.
    - (d) **Sureste, carril de adelante** — a unos 2 tiles del borde de abajo a la derecha, en el medio de ese borde (`Plot(12, 7)`): de atrás (la caja adelante, la cabina al fondo), espejado, viaje de alrededor de 0,7 s.
    - (e) **Sureste, carril de atrás** — la parcela metida en la punta de abajo, tocando los bordes de abajo a la derecha y de abajo a la izquierda (`Plot(14, 14)`): de atrás, espejado, viaje casi nulo; el edificio lo tapa en parte.
    - (f) **Suroeste, carril de adelante** — a unos 2 tiles del borde de abajo a la izquierda, en el medio de ese borde (`Plot(7, 12)`): de atrás, sin espejo, viaje de alrededor de 0,7 s. Después, con `_preloadDays = 6` y relanzando, tildar: inauguración en esta parcela.

    En todos: el camión aparece y desaparece entero dentro del mapa, apoyado en el borde, nunca pisa la parcela, se ordena bien con árboles y edificio, el polvo nace junto a sus ruedas del lado que se ve (T37), la nube del pico lo tapa estacionado, y la secuencia termina sin camión ni polvo con el edificio en el estado 1 (en la inauguración de (f), en el 7). Si una parcela quedó un tile corrida y el camión entra por otro borde o carril que el pedido, se repite con la parcela bien puesta.

    **Vuelta hacia la cámara (hallazgo de T36, se anota, no hace fallar la tarea).** En (d) y (f) el camión vuelve marcha atrás hacia la cámara y, mientras el polvo se disipa (de V + 0,8 a V + 1,4, más o menos entre 1,5 y 2,1 s desde el inicio), su profundidad pasa la del polvo y se dibuja por encima del polvo que se disipa y, en la inauguración de (f), por encima del confeti. Es el orden en profundidad correcto (2.10) y 2.4 solo pide que el polvo lo tape en el pico, pero el usuario mira ese momento y dice si se ve raro; la respuesta va al Decision log y, si se ve raro, al Outcome como decisión pendiente para el usuario.
11. **Cierre.** Deshacer los cambios temporales (`git checkout -- lib/main.dart lib/ui/city_app.dart lib/data/shared_prefs_habit_repository.dart`), dejar "Quitar animaciones" como estaba, borrar los datos de la app y volver a crear el hábito real si lo había. `git status` sin cambios en `lib/`, `test/` ni `android/`. `flutter analyze && flutter test`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 / 1.2 / 1.5 / 6.2 / 6.3 — en el paso 3 el usuario confirma los 8 estados abiertos sin secuencia, con grúa y obreros donde corresponde, sin cortes y bien ordenados con los árboles de delante y de detrás.
- 2.1–2.5 / 5.1–5.3 / 6.1 / 6.4 — en los pasos 1, 2 y 4 el usuario confirma el orden viaje desde el borde → caja → polvo → cambio → rebote → vuelta marcha atrás, el polvo tapando todo el alto y el camión estacionado, y la pluma girando; la duración del paso 1 (unos 5,5 s en el centro) y si se siente larga quedan anotadas.
- 2.6–2.10 — en los pasos 1 y 10 el usuario confirma, para los siete lugares de estacionamiento (centro y (a)–(f)), el borde por el que entra, la vista (de frente o de atrás, con o sin espejo), el carril sin pisar la parcela (el de atrás en las tres puntas, tapado en parte por el edificio), que aparece y desaparece entero en el borde, el orden en profundidad con árboles y edificio, y que el polvo de las ruedas nace junto al camión y la nube del pico lo tapa estacionado.
- 2.10 / 2.4 (vuelta hacia la cámara, hallazgo de T36) — en (d) y (f) del paso 10 queda anotado en el Decision log si el camión que vuelve por encima del polvo que se disipa y del confeti se ve raro; si se ve raro, figura en el Outcome como decisión pendiente para el usuario (no hace fallar la tarea).
- 4.1 / 4.2 — en el paso 2, la corrección vuelve al estado anterior con polvo y rebote, sin camión ni confeti.
- 2.1 (rebote del suelo, hallazgo de T14) — en el paso 2 queda anotado en el Decision log si el estiramiento del suelo de la parcela se nota o no; si se nota, figura en el Outcome como decisión pendiente para el usuario.
- 3.1 / 3.2 / 3.3 / 3.5 — confeti al inaugurar y al re-tildar el mismo día, que cae y desaparece antes de que termine la secuencia con el camión ya ido (paso 5), sin confeti al reabrir (paso 6).
- 9.1 — en el paso 5, 60 fps (barras bajo 16 ms) durante toda la inauguración en `--profile`.
- 7.1 / 7.3 / 7.4 — en el paso 7, cada toque corta la secuencia anterior, nunca hay más de un camión y una nube a la vez, y el estado final es correcto también con el guardado fallido.
- 9.2 — en el paso 8, la secuencia retoma y termina bien tras segundo plano y tras apagar la pantalla.
- 8.1 / 8.2 / 8.3 — en el paso 9, la versión reducida completa y la vuelta a la normal al desactivar.
- Cierre — `flutter analyze && flutter test` pasa; no quedan cambios en `lib/`, `test/` ni `android/`; ajustes del A55 y datos como estaban.

**Decision log:**

- 2026-12-21 — Desvío en la preparación: en lugar del cambio temporal `_preloadDays` en `lib/main.dart` (que pedía recompilar por cada valor), los días y la parcela se cargaron escribiendo el hábito guardado en `shared_prefs/FlutterSharedPreferences.xml` con `adb shell run-as` (script fuera del repo, en el scratchpad), con la app cerrada (`am force-stop`) y relanzándola. Mismo efecto (`repo.load()` al abrir, `decorOutsidePlot` retira los árboles de la parcela) sin tocar `lib/`. En el paso 10 la parcela se movió así en vez de borrar datos y crear el hábito: se probó el avance 0 → 1 (misma ruta y mismo camión que el inicio), no la secuencia de inicio en cada lugar.
- Paso 1 — Inicio de obra confirmado: camión desde el borde noreste, de frente, por el pasto, polvo, rebote y vuelta marcha atrás hasta el borde. La parcela elegida quedó en `Plot(6, 4)` (no el centro exacto): también noreste, V = 4,05 / 3 = 1,35 s, unos 3,5 s en total. El usuario no la sintió larga. La secuencia del centro exacto (`Plot(7, 7)`, unos 5,5 s) se vio en el paso 5.
- Paso 2 — Avance, corrección y re-tildado bien. Hallazgo de T14 (estiramiento del suelo en el rebote): el usuario dice que no se nota. Se cierra sin cambios.
- Paso 3 — Los 8 estados (0 a 7 días) al abrir, sin secuencia, con grúa solo en 3–5, sin obreros en 7, sin cortes y bien ordenados con los árboles. Con 7 días no sale confeti (cubre también el paso 6).
- Paso 4 — Avances 1→2 a 5→6: el polvo del pico tapa todo el edificio y el camión; la pluma gira en los pasos con grúa y la grúa se va debajo del polvo en 5→6.
- Paso 5 — En `--profile` con `showPerfOverlay = true` (temporal) y 6 días en `Plot(7, 7)`: inauguración con confeti al disiparse el polvo, el camión vuelve después de que cae el confeti; barras del overlay bajo la línea de 16 ms durante toda la secuencia; el confeti sale de nuevo al destildar y volver a tildar. El primer `flutter build apk --profile` falló de forma pasajera (probable falta de memoria) y `adb install` instaló un APK viejo del 2026-12-16; se detectó por la fecha del archivo, se recompiló (salió bien) y se reinstaló antes de probar.
- Paso 6 — Cubierto en el paso 3 (7 días al abrir, sin confeti).
- Paso 7 — Toques rápidos: cada toque corta la secuencia anterior, nunca dos camiones ni dos nubes, estado final según la casilla. Guardado fallido (con el `throw` temporal): avance cortado, corrección y estado anterior con el aviso, como pide 7.4. **Pedido del usuario:** cuando no se puede guardar no debería aparecer el polvo. Es un cambio de spec (7.4 pide avance y corrección); queda como decisión pendiente, para un brainstorming aparte.
- Paso 8 — Segundo plano con Inicio y con la pantalla apagada en medio del polvo: la secuencia sigue y termina en el estado correcto.
- Paso 9 — "Quitar animaciones": obreros quietos, fundido de 0,3 s sin camión, rebote ni pluma; con 6 días, confeti reducido; al desactivarlo vuelven el camión y el martilleo.
- Paso 10 — Los seis lugares restantes, con `Plot(14, 0)`, `(3, 7)`, `(0, 14)`, `(12, 7)`, `(14, 14)` y `(7, 12)` (más la inauguración en `(7, 12)`): borde, vista, espejo, carril (el de atrás en las tres puntas, tapado en parte por el edificio), aparición y desaparición en el borde, orden en profundidad y polvo de ruedas como se esperaba. Hallazgo de T36 (el camión que vuelve hacia la cámara se dibuja sobre el polvo que se disipa y sobre el confeti): el usuario dice que se ve natural. Se cierra sin cambios.
- Paso 11 — Cambios temporales deshechos (`git checkout -- lib/ui/city_app.dart lib/data/shared_prefs_habit_repository.dart`), app debug reinstalada con los datos borrados, "Quitar animaciones" desactivado como al empezar. `git status` sin cambios en `lib/`, `test/` ni `android/`. `flutter analyze` sin problemas y `flutter test -j 2` con 762 tests en verde.

**Outcome:**

Hecha. Todos los criterios se confirmaron en el Samsung A55, incluidos 60 fps en la inauguración más larga (9.1) y el segundo plano real (9.2). Los dos hallazgos a mirar (estiramiento del suelo, T14; camión sobre el polvo y el confeti al volver, T36) se cierran sin cambios: no se notan o se ven naturales. Queda una decisión pendiente para el usuario, fuera de esta feature: que el guardado fallido no muestre polvo (hoy 7.4 pide avance y corrección), para un brainstorming aparte. El hábito real ("leer") se borró con la prueba y el usuario lo vuelve a crear.

## T31 — `truckRouteFor`: borde más cercano, carril, aparición, vista y tiempo de viaje

**Requisitos:** 2.6, 2.7, 2.8, 2.9 (soporte: qué vista y si va espejada; el dibujo lo verifican T33 y T34), 2.1 (soporte: V, el tiempo de viaje que consume la línea de tiempo en T32)
**Depende de:** ninguno (usa `Plot` y `MapConfig`, que ya existen)

**Descripción:**

Crear `lib/game/building/truck_route.dart` (Dart puro: `dart:ui` solo por `Offset`, como `truck_component.dart`; sin Flame ni Flutter) con `const truckSpeed = 3.0`, `enum MapEdge { northEast, northWest, southEast, southWest }`, `enum TruckView { front, back }`, la clase inmutable `TruckRoute` (`edge`, `spawnUV`, `parkedUV`, `view`, `mirrored`, getters `length` y `travelTime`) con igualdad por valor y `toString`, y `TruckRoute truckRouteFor(Plot plot)` (design.md, `truckRouteFor`). Coordenadas `(u, v)` relativas a la esquina de la parcela, de 0 a 2 por eje; en el mapa, `x = plot.x + u` e `y = plot.y + v` (mapa de 0 a `MapConfig.size` = 16 por eje; parcelas válidas con `x` e `y` de 0 a 14). Reglas, todas de design.md:

- **Borde:** noreste `y = 0`, noroeste `x = 0`, sureste `x = 16`, suroeste `y = 16`; distancias `plot.y`, `plot.x`, `14 − plot.x` y `14 − plot.y`. Gana la menor; en un empate, el primero en el orden noreste, noroeste, sureste, suroeste (2.6).
- **Carril, estacionamiento, vista y espejo** (tabla de design.md):

| Borde | Avanza hacia | Carril de adelante | Carril de atrás | Estaciona en | Vista |
|---|---|---|---|---|---|
| Noreste | `+v` | `u = 2,3` | `u = −0,3` | `v = 0,55` | `front` |
| Noroeste | `+u` | `v = 2,3` | `v = −0,3` | `u = 0,55` | `front`, espejada |
| Sureste | `−u` | `v = 2,3` | `v = −0,3` | `u = 1,45` | `back`, espejada |
| Suroeste | `−v` | `u = 2,3` | `u = −0,3` | `v = 1,45` | `back` |

- **Huella:** rectángulo de 1 tile a lo largo del avance y 0,5 tile de ancho, centrado en el punto (en noreste y suroeste, 0,5 en `u` y 1 en `v`; en noroeste y sureste, 1 en `u` y 0,5 en `v`). El carril de adelante se usa si la huella centrada en él queda entera dentro del mapa; si no, el de atrás (2.7). Con las 225 parcelas válidas salen siete lugares de estacionamiento (borde × carril): el carril de atrás del suroeste nunca gana, porque pide `x = 14` y ahí gana el sureste (design.md, `DustCloudComponent`). La regla no lo excluye a mano: sale de la elección de borde.
- **Aparición (2.8):** sobre el carril, con el centro de la huella a 0,5 tile del borde: noreste `v = 0,5 − plot.y`, noroeste `u = 0,5 − plot.x`, sureste `u = 15,5 − plot.x`, suroeste `v = 15,5 − plot.y`.
- `length` = distancia entre `spawnUV` y `parkedUV`; `travelTime = length / truckSpeed` (V).

"Recorrido" en los criterios: las huellas centradas en `Offset.lerp(spawnUV, parkedUV, p)` con `p` cada 0,05 de 0 a 1 (la misma interpolación lineal que usa el camión en T34; la curva de velocidad vive en la línea de tiempo, T32). `truck_component.dart` no cambia en esta tarea. Tests en `test/game/building/truck_route_test.dart`; el test rojo es el de la tabla de bordes.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.6 (borde, escrito a mano) — `truckRouteFor(p).edge` vale: `Plot(7, 7)` noreste (empate de los cuatro), `Plot(5, 3)` noreste, `Plot(0, 0)` noreste (empate con noroeste), `Plot(14, 0)` noreste (empate con sureste), `Plot(0, 5)` noroeste, `Plot(3, 10)` noroeste, `Plot(0, 14)` noroeste (empate con suroeste), `Plot(14, 5)` sureste, `Plot(12, 3)` sureste, `Plot(14, 14)` sureste (empate con suroeste), `Plot(5, 14)` suroeste y `Plot(9, 12)` suroeste.
- 2.6 (todas las parcelas) — para las 225 parcelas válidas, la distancia al borde elegido es la menor de las cuatro y, si hay empate, el elegido es el primero de los empatados en el orden noreste, noroeste, sureste, suroeste.
- 2.7 / 2.8 (valores, escritos a mano, ±1e−9) — `Plot(7, 7)`: `spawnUV (2,3; −6,5)`, `parkedUV (2,3; 0,55)`, `length` 7,05; `Plot(5, 3)`: `spawnUV (2,3; −2,5)`, `length` 3,05 (el ejemplo de design.md); `Plot(12, 3)`: `spawnUV (3,5; 2,3)`, `parkedUV (1,45; 2,3)`, `length` 2,05; `Plot(3, 10)`: `spawnUV (−2,5; 2,3)`, `parkedUV (0,55; 2,3)`; `Plot(9, 12)`: `spawnUV (2,3; 3,5)`, `parkedUV (2,3; 1,45)`; `Plot(14, 0)`: `spawnUV (−0,3; 0,5)`, `parkedUV (−0,3; 0,55)`, `length` 0,05 (carril de atrás); `Plot(0, 14)`: `parkedUV (0,55; −0,3)`; `Plot(14, 14)`: `spawnUV (1,5; −0,3)`, `parkedUV (1,45; −0,3)`.
- 2.7 (recta por un carril, sin pisar la parcela) — para las 225 parcelas: `spawnUV` y `parkedUV` comparten la coordenada del carril (`u` en noreste y suroeste, `v` en noroeste y sureste), que vale 2,3 o −0,3; la otra coordenada de `parkedUV` es la de la tabla; ninguna huella del recorrido se superpone con el rombo (`u` y `v` en el abierto (0, 2)); la huella estacionada queda a 0,05 tile del lado de la parcela paralelo al carril.
- 2.7 (carril de atrás solo si hace falta) — para las 225 parcelas, se usa el carril de atrás si y solo si la huella en el carril de adelante sale del mapa; en particular, carril de atrás en `Plot(14, 0)`, `Plot(0, 14)` y `Plot(14, 14)`, y de adelante en toda parcela con `x` e `y` hasta 13.
- 2.7 (siete lugares alcanzables) — el conjunto de pares (`edge`, carril) de las 225 parcelas tiene exactamente siete elementos: noreste, noroeste y sureste con los dos carriles, y suroeste solo con el de adelante (`u = 2,3`); ninguna parcela da suroeste con carril de atrás.
- 2.8 (dentro del mapa y apoyado en el borde) — para las 225 parcelas, las cuatro esquinas de cada huella del recorrido quedan con `plot.x + u` y `plot.y + v` en [0, 16]; la huella en `spawnUV` toca el borde elegido (su lado más cercano a ese borde está exactamente sobre él, ±1e−9).
- 2.9 (soporte) — `view` es `front` en noreste y noroeste y `back` en sureste y suroeste; `mirrored` es verdadero solo en noroeste y sureste (probado en las parcelas de la tabla escrita a mano).
- 2.1 (soporte: V) — `truckSpeed == 3`; para las 225 parcelas `length == (spawnUV − parkedUV).distance` y `travelTime == length / 3` (±1e−12); `truckRouteFor(Plot(7, 7)).travelTime` es 2,35 (±1e−9); en una parcela pegada a su borde más cercano (`Plot(0, 5)`, `Plot(14, 5)`, `Plot(5, 14)`, `Plot(0, 0)`) `length` es 0,05.
- Diseño — dos llamadas con la misma parcela dan rutas `==`; `rg "package:flame|package:flutter" lib/game/building/truck_route.dart` no encuentra nada; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-21 — El borde se elige recorriendo `MapEdge.values` (declarado en el orden de empate) y quedándose con el primero de distancia estrictamente menor; así el orden de empate sale del enum y no de una lista aparte. Las distancias usan `MapConfig.size − MapConfig.plotSize` (14) en vez del literal.
- 2026-12-21 — El carril de adelante se prueba con la huella centrada en él (`laneOrigin + 2,3 ± 0,25` dentro de [0, 16]); la aparición usa la mitad del largo de la huella (0,5) contra el borde. Los valores de la tabla (2,3, −0,3, 0,55, 1,45) quedan como literales/constantes privadas, uno por borde en un `switch`.
- 2026-12-21 — Rojo: el archivo de test no compiló porque `truck_route.dart` no existía (todos los tests a la vez, incluido el de la tabla de bordes). Además hubo que pasar la tabla de bordes de un `const` mapa a una lista de records: `Plot` redefine `==` y no puede ser clave de un mapa `const`.
- 2026-12-21 — Los tests de las 225 parcelas calculan la distancia al borde, el ajuste del carril de adelante, la huella y el recorrido (cada 0,05 con `Offset.lerp`) por su cuenta, sin reusar el código de `truck_route.dart`. El test "Dart puro" lee el archivo y busca `package:flame` y `package:flutter`.
- 2026-12-21 — Mutaciones probadas, todas detectadas: orden de empate (`<` por `<=`: fallan 5 tests, entre ellos la tabla de bordes); distancia al suroeste con `plot.x` (5); siempre el carril de adelante (4); aparición del noreste sin el 0,5 (3) y del sureste a 1 tile del borde (3); estacionamiento del noreste en 0,6 (3); noroeste sin espejo (1) y suroeste de frente (1), los dos en el de vista y espejo; `travelTime` con `length * truckSpeed` (1).

**Outcome:**

Hecha. `lib/game/building/truck_route.dart` (Dart puro, `dart:ui` solo por `Offset`) con `truckSpeed = 3`, `MapEdge`, `TruckView`, `TruckRoute` inmutable con igualdad por valor y `toString`, y `truckRouteFor(Plot)`: borde más cercano con empate noreste, noroeste, sureste, suroeste; carril de adelante salvo que la huella salga del mapa; aparición apoyada en el borde; estacionamiento, vista y espejo según la tabla de design.md; V = largo / 3. Tests: 10 nuevos en `test/game/building/truck_route_test.dart` (tabla de bordes escrita a mano, las 225 parcelas para borde, carril, recorrido sin pisar la parcela, siete lugares, dentro del mapa y apoyado en el borde, vista y espejo, largo y V, igualdad y Dart puro). `truck_component.dart` no cambió. `flutter analyze` sin issues; 736 tests pasan.

## T32 — `sequenceFrame` / `sequenceLength` con `travel: V` y `ConstructionSequence` con su ruta

**Requisitos:** 2.1, 2.2, 2.3, 2.5, 2.7 (soporte: ida, estacionado y vuelta marcha atrás como datos de la línea de tiempo), 3.1, 3.5, 5.2, 5.3 (el inicio comparte la línea de tiempo), 6.4 (soporte: el giro de la pluma corrido a V + 0,8), 7.1 (regresión: `finishNow` con el camión en viaje)
**Depende de:** T31 (`truckRouteFor` y `travelTime`); modifica lo de T2–T4 y retemporiza tests de T21–T26 y T28

**Descripción:**

Cambiar la línea de tiempo de `lib/game/building/sequence_timeline.dart` a la de design.md (`sequenceFrame`), con el viaje del camión como parámetro:

```dart
Duration sequenceLength(StageTransition kind, SequenceStyle style, {required double travel});
SequenceFrame sequenceFrame(StageTransition kind, SequenceStyle style, double t, {required double travel});
```

Con `V = travel`, para `advance`, `start` e `inauguration` con `full`: 0 → V el camión viaja de `spawnUV` a `parkedUV` (`truckProgress` de 0 a 1, exactamente 1 a V, frenando en los últimos `min(0,3 s; V)`); V → V + 0,4 estacionado, la caja sube de 0° a 18° y el polvo nace (`rising`); V + 0,4 → V + 0,8 polvo en el pico, `stageSwapped` desde V + 0,6; V + 0,8 → V + 1,4 el polvo se disipa, el edificio rebota, la pluma gira y la caja baja; V + 0,8 → 2V + 0,8 el camión vuelve marcha atrás arrancando despacio (`truckProgress` de 1 a 0) y desde 2V + 0,8 es `null`; el confeti arranca a V + 0,8 solo en `inauguration`. `done` llega a `max(2V + 0,8; V + 1,4)` en avance e inicio y a `max(2V + 0,8; V + 2,3)` en la inauguración. Es la línea de tiempo de T2 con todo lo que pasaba desde 0,5 s corrido V − 0,5 s (0,5 → V, 1,1 → V + 0,6, 1,3 → V + 0,8, 1,9 → V + 1,4, 2,8 → V + 2,3), más el viaje de ida y de vuelta de largo V. La corrección, `jump` y `reduced` no cambian y no usan `travel`. Actualizar el comentario de `truckProgress` ("0 = en `spawnUV`, el borde del mapa"). Las curvas del frenado y del arranque de la vuelta quedan en el Decision log; no pueden cambiar que `truckProgress` sea 1 exactamente a V.

Para que compile, `ConstructionSequence` calcula en su constructor `final TruckRoute route = truckRouteFor(building.plot)` (campo público: los tests leen `route.travelTime`) y pasa `travel: route.travelTime` en sus dos llamadas a `sequenceFrame` (`onMount` y `update`). El camión sigue siendo `TruckComponent(plot: building.plot)` con el recorrido viejo hasta T34.

No se parte en dos: la firma con `travel` obligatorio rompe la compilación de `construction_sequence.dart`, y la línea de tiempo nueva rompe los tests de escena de T21–T26 en el mismo cambio; una mitad sin la otra no deja la suite en verde.

**Tests que esta tarea retemporiza** (sus expectativas sobre qué pasa no cambian, solo cuándo; los umbrales salen de V leído en el test con `truckRouteFor(plot).travelTime` o `sequence.route.travelTime`, nunca como literal). Los instantes "a mitad del avance" que solo piden caer antes del cambio de estado (`playTo(0.2)`, `playTo(0.5)`, el 0,4 s de "9.2 the frame rate…") se quedan como están: con cualquier V siguen antes de V + 0,6.

- `test/game/building/sequence_timeline_test.dart`: el grupo `full advance` se reescribe contra la línea de tiempo nueva (criterios de abajo); los grupos `full correction`, `full jump` (incluido "full is total for every kind") y `reduced` solo agregan `travel:`.
- `test/game/building/construction_sequence_test.dart` (`Plot(7, 7)`, V ≈ 2,35 s), uno por uno:
  - grupo `advance`: "2.1 the truck follows the timeline" agrega `travel: V` a su `sequenceFrame` y muestrea a 0,5 s y a V (estacionado a V en lugar de 1,0 s); "2.1 the dust follows the timeline", `none` a 0,3 s y dibujado a V + 0,5; "2.2 / 2.3 swaps the stage once", 1,09 / 1,11 / 2,5 s → V + 0,59 / V + 0,61 / V + 1,4; "2.1 the building bounces…" y "6.4 the jib swings…", la ventana 1,3–1,9 s → V + 0,8 a V + 1,4 (y 1,29 → V + 0,79); "6.3 / 6.4 the crane leaves under the dust", 1,09 / 1,105 / 1,9 → V + 0,59 / V + 0,605 / V + 1,4; "2.5 leaves only the finished building at 1.9 s", 1,89 → el fin − 0,01 y el bucle hasta el paso que cruza `sequenceLength(advance, full, travel: V)`; "9.2 the frame rate does not change it", 1,2 s → V + 0,7 (con 1,2 s el edificio todavía no cambió);
  - grupo `inauguration`: "3.1 one burst of confetti…" a V + 0,79 / V + 0,81 y su bucle hasta el largo de la inauguración en lugar de 3 s; "2.5 the truck and the dust leave at 1.9 s" se parte: el polvo se va tras V + 1,4 con camión, confeti y secuencia todavía montados, y el camión tras 2V + 0,8; "3.5 ends … at 2.8 s" → tras `sequenceLength(inauguration, full, travel: V)`; "3.5 one very long frame" usa un paso más largo que ese largo; "3.4 no other change has confetti", hasta el largo de cada secuencia en lugar de 3 s; "8.3 reduced…" sin cambios;
  - grupo `finishNow`: "7.1 before the swap" (0,5 s) queda, ahora con el camión en el viaje de ida; "7.1 in the bounce and the swing" y "7.1 a frame already on its way", 1,5 s → V + 1,0; "7.1 takes the confetti away", 1,5 / 2,2 s → V + 0,9 / V + 1,5 (en los dos con el camión volviendo, así que la expectativa del camión pasa a `hasLength(1)` en ambos; el polvo ya se quitó en el segundo); "7.1 before it is even mounted" y "calling it again, or after the end", el `playTo(2)` que dice "la primera ya terminó" → tras el paso que cruza `sequenceLength(advance, full, travel: V)` (con 2 s la primera secuencia seguiría montada); "7.1 ends a correction" y "7.3 the next sequence…" sin cambios;
  - grupo `correction` sin cambios.
- `test/game/plot/habit_site_component_test.dart` (`Plot(12, 3)`, borde sureste, V = 2,05 / 3 ≈ 0,68 s): los `playPast(1.9)` (→ tras `sequenceLength` del tipo), `playTo(1.09)` / `playTo(1.11)` (→ V + 0,59 / V + 0,61), `playPast(1.3)` (→ V + 0,8), los `playTo(3)` (→ el largo de la secuencia) y el bucle "up to the step that crosses 1.9 s" del inicio (~línea 158), con sus equivalentes en V. En el grupo `reduce motion`, el test de T28 "estilo fijado al arrancar" (parte `full`): `playTo(1.09)` / `playTo(1.11)` → V + 0,59 / V + 0,61 y el paso que cruza `sequenceLength(StageTransition.advance, SequenceStyle.full)` → `sequenceLength(..., travel: V)`; el `set(true)` a 0,2 s queda (cae antes de V + 0,6 con cualquier V). Los demás tests de T28 usan `reduced` y no cambian.
- `test/ui/city_app_test.dart`: el bucle del inicio "up to the step that crosses 1.9 s" (~línea 423, parcela `Plot(4, 7)`, borde noroeste, V = 4,05 / 3 = 1,35 s) avanza hasta `sequenceLength(start, full, travel: V)`.

El test rojo es el primero del grupo `full advance` (los largos con `travel`).

**Criterios de aceptación (trazados desde requirements.md):**

En los criterios puros, "cada V" es V en {0,05 / 3 (casi nulo, parcela pegada a su borde); 2,05 / 3; 1; 7,05 / 3 (centro del mapa)}, y "el fin" es el `done` esperado de cada tipo.

- 2.1 / 2.5 (largos) — para cada V: `sequenceLength(advance | start, full, travel: V)` es `max(2V + 0,8; V + 1,4)` y `(inauguration, full, travel: V)` es `max(2V + 0,8; V + 2,3)` (en ms redondeados); `done` es falso 10 ms antes del fin y verdadero en el fin; desde el fin el cuadro es el mismo (`==`) para cualquier `t` mayor.
- 2.1 / 2.7 (ida y frenado) — para cada V: `truckProgress` vale 0 a 0 s, crece en forma estricta en (0, V), vale 1 exactamente a V y en todo [V; V + 0,8]; en los últimos `min(0,3; V)` antes de V, muestreando en 100 pasos iguales, el avance entre muestras seguidas no crece (frena); `truckBedTilt == 0` en [0; V].
- 2.1 (caja) — para cada V: `truckBedTilt` crece de 0 a 18 en [V; V + 0,4], vale 18 en [V + 0,4; V + 0,8], no crece en [V + 0,8; V + 1,4] y vale 0 desde V + 1,4; siempre en [0; 18].
- 2.7 (vuelta marcha atrás) — para cada V: `truckProgress` vale 1 a V + 0,8, no crece en [V + 0,8; 2V + 0,8), es menor a 0,05 a 2V + 0,8 − V / 100 y es `null` desde 2V + 0,8 hasta el fin; lo que baja en el primer cuarto de [V + 0,8; 2V + 0,8] es menor que lo que baja en el último cuarto (arranca despacio).
- 2.2 / 5.2 — para cada V y en los tres tipos, `stageSwapped` es falso a 0 s, V, V + 0,4 y V + 0,59. 2.3 / 5.3 — verdadero a V + 0,6, V + 0,61, V + 0,8, V + 1,4 y en el fin.
- 2.1 (polvo) — para cada V: `dustPhase` es `none` en [0; V), `rising` en [V; V + 0,4) con opacidad 0,95, `peak` en [V + 0,4; V + 0,8) con opacidad 0,94 y `fading` en [V + 0,8; V + 1,4) con opacidad 0,32 (±0,01) a V + 0,8 que no sube; desde V + 1,4, `none` con opacidad 0; `dustSpread` siempre en [0; 1].
- 2.1 (rebote) / 6.4 (soporte) — para cada V: los máximos de `bounceY` (1,05 ±0,001), `bounceX` (1,012 ±0,001) y `boomAngle` (12 ±0,1) caen dentro de [V + 0,8; V + 1,4]; fuera de esa ventana las escalas valen 1 y la pluma 0.
- 2.5 (reposo mientras vuelve el camión) — para V = 7,05 / 3, entre V + 1,4 y 2V + 0,8: `dustPhase == none`, escalas 1, pluma 0, `stageSwapped` verdadero, `truckProgress` no nulo y `done` falso; para V = 0,05 / 3, `truckProgress` es `null` desde 2V + 0,8 mientras el rebote todavía corre.
- 3.1 / 3.4 — para cada V, `confettiStarted` es falso a V + 0,79 y verdadero desde V + 0,8 en `inauguration`; siempre falso en `advance` y `start`.
- 3.5 — en la inauguración, con V = 7,05 / 3 el fin es 2V + 0,8 (el camión vuelve después de que cae el confeti) y con V = 2,05 / 3 es V + 2,3.
- Diseño (sin `travel`) — para `correction`, `jump` y los cinco tipos con `reduced`: `sequenceLength` y los cuadros muestreados cada 10 ms hasta 2 s son iguales (`==`) con `travel` 0, 1 y 7,05 / 3; los tests de los grupos `full correction`, `full jump` y `reduced` pasan sin otro cambio que agregar `travel:`.
- Escena — `ConstructionSequence(...).route == truckRouteFor(building.plot)`; en el avance `structure → lowerFloors` sobre `Plot(7, 7)`: a V + 0,59 s `building.stage == structure` sin llamadas a `showStage`, a V + 0,61 s `lowerFloors`; a V (el paso que lo cruza) la `position` del camión es la de un `TruckComponent` de control tras `apply(1, 0)` (±0,01); tras el paso que cruza `sequenceLength(advance, full, travel: V)` y un `game.update(0)` solo queda el edificio, en reposo.
- 7.1 (regresión) — `finishNow()` a 0,5 s (camión en la ida) y a V + 1,0 s (camión volviendo): `building.stage == lowerFloors` al instante y, tras un `game.update(0)`, en el mundo no hay camión, polvo ni secuencia.
- Retemporizados — todos los tests de la lista de arriba pasan cambiando solo sus tiempos (y, en "7.1 takes the confetti away", la expectativa del camión que la lista indica); ningún umbral de fase del avance, el inicio o la inauguración (llegada, cambio de estado, ventana del rebote y la pluma, confeti, salida del polvo y del camión, fin) queda escrito como segundos absolutos en esos archivos: sale de V; solo quedan literales los instantes "a mitad del avance" anteriores a V + 0,6 que la lista nombra.
- Diseño — `sequence_timeline.dart` no importa Flame ni Flutter; `flutter analyze` sin issues; los tests previos pasan. Las curvas elegidas quedan en el Decision log.

**Decision log:**

- 2026-12-21 — Curva de la ida (`_trip`): velocidad constante y después desaceleración constante hasta frenar en cero en los últimos `b = min(0,3 s; V)`. La velocidad de crucero es `1 / (V − b / 2)`, así el recorrido entero se cubre exactamente en V (velocidad media 3 tiles/s, la de `travelTime`); desde `t >= V` devuelve 1 literal, sin depender del redondeo. Con V menor a 0,3 s todo el viaje es frenado (`2x − x²`).
- 2026-12-21 — Curva de la vuelta: la ida reproducida al revés (`_trip(V − (t − (V + 0,8)), V)`). Como la ida termina con velocidad cero, la vuelta arranca despacio y acelera; además pasa por las mismas posiciones que la ida. A `V + 0,8` exacto da 1 (la cuenta `t − leave` es 0) y desde `2V + 0,8` es `null`.
- 2026-12-21 — El resto de las curvas no cambia respecto de T2, solo se corren: la caja sube lineal en [V; V + 0,4] y baja lineal en [V + 0,8; V + 1,4]; el rebote y la pluma son `sin(π·p)` en [V + 0,8; V + 1,4] y valen exactamente 1 y 0 fuera de esa ventana; la opacidad del polvo al disiparse es `0,32·(1 − p)`. La caja no depende de que el camión esté: con V casi nulo el camión ya se fue mientras la caja "baja", pero sin camión nadie la dibuja.
- 2026-12-21 — Los umbrales se escriben como `travel + constante` (`_bedUpAfter`, `_swapAfter`, `_leaveAfter`, `_bounceEndAfter`, `_confettiEndAfter = _leaveAfter + _confettiFall`) y el fin como `max(2·travel + 0,8; travel + 1,4 | 2,3)`, con la misma forma que en los tests, para que los cortes exactos (`done` en el fin, `stageSwapped` a V + 0,6) no dependan de un redondeo distinto. `_endOf` recibe `travel`; la corrección, el salto y `reduced` lo ignoran.
- 2026-12-21 — `ConstructionSequence.route` se calcula en el inicializador del constructor (`truckRouteFor(building.plot)`), así los tests lo leen sin montar la escena; `onMount` pide el cuadro en 0 con `travel: route.travelTime` en una variable local (`first`) para que el formateador no parta la condición.
- 2026-12-21 — Rojo: primero no compiló (sin parámetro `travel`); con `travel` agregado pero ignorado, fallaron los 11 tests del grupo `full advance` que dependen de V (el primero, los largos: esperaba 1,417 s con V = 0,05 / 3 y daba 1,9 s). El test "the truck-less kinds do not use the travel" ya pasaba, como corresponde.
- 2026-12-21 — Diferencias con la lista de retemporizados (las expectativas de la lista no se podían cumplir solo moviendo tiempos con `Plot(7, 7)`, donde el camión vuelve después de todo lo demás): en `construction_sequence_test.dart`, "2.5 leaves only the finished building" a `fin − 0,01` espera el polvo **ya quitado** (se va a V + 1,4) en vez de montado; "6.3 / 6.4 the crane leaves under the dust" recorre hasta el fin de la secuencia en vez de hasta V + 1,4, porque al final comprueba que la secuencia ya no está; "3.5 ends … at 2.8 s" pasa a "3.5 ends once the confetti and the truck are done" y a `fin − 0,01` espera el **camión** montado en lugar del confeti (el confeti ya cayó a V + 2,3 y el que alarga la secuencia es el camión). En `habit_site_component_test.dart` los `playTo(3)` de la inauguración y del inicio pasan a `playPast(largo)`: con `Plot(12, 3)` el largo de la inauguración es 2,983 s y `playTo` se detiene medio paso antes, sin cruzar el fin. Se agregaron, además: `sequence.route == truckRouteFor(plot)` en "tells its kind…" y, en "7.1 in the bounce and the swing" (V + 1,0), que el camión está volviendo y que `building.stage == lowerFloors` al instante de `finishNow`.
- 2026-12-21 — Mutaciones probadas, una por vez, todas detectadas (tests de `sequence_timeline_test.dart` y `construction_sequence_test.dart`): llegada tarde (ida en 1,1·V: 2 tests); crucero `1 / V` sin contar el frenado (2); sin frenado, ida lineal (al principio solo la detectaba el test de la vuelta; se agregó al de la ida que el último paso del frenado sea menos de la mitad del primero: 2); cambio de estado a V + 0,5 (3) y a V + 0,7 (4); rebote desde V + 0,9 (1); ventana del rebote hasta V + 1,5 (6); fin de la vuelta a 2V + 1,0 (2); vuelta lineal, sin arranque lento (1); fin del avance solo V + 1,4 (4); fin de la inauguración solo V + 2,3 (4) y solo 2V + 0,8 (5); confeti a V + 0,7 (2); `reduced` usando `travel` (6); largo de la corrección usando `travel` (2); `ConstructionSequence` pasando `travel: 1.0` fijo en `update` (14).

**Outcome:**

Hecha. `sequenceLength` y `sequenceFrame` piden `travel:` (V). En avance, inicio e inauguración con `full`: ida de 0 a V con frenado en los últimos `min(0,3; V)`, caja y polvo `rising` en [V; V + 0,4], pico hasta V + 0,8 con el cambio de estado a V + 0,6, polvo que se disipa, rebote, pluma y caja que baja en [V + 0,8; V + 1,4], vuelta marcha atrás arrancando despacio de V + 0,8 a 2V + 0,8, confeti desde V + 0,8 en la inauguración y `done` en `max(2V + 0,8; V + 1,4)` (o `V + 2,3` en la inauguración). La corrección, el salto y `reduced` no cambian y no usan `travel`. `ConstructionSequence` tiene `route = truckRouteFor(building.plot)` y pasa `travel: route.travelTime`; el camión sigue siendo `TruckComponent(plot:)` con el recorrido viejo hasta T34. Tests: el grupo `full advance` de `sequence_timeline_test.dart` reescrito con V en {0,05 / 3; 2,05 / 3; 1; 7,05 / 3} (13 tests, 2 más que antes, entre ellos el de los tipos sin camión); los demás grupos solo agregan `travel:`; retemporizados `construction_sequence_test.dart`, `habit_site_component_test.dart` (incluido el test `full` de T28) y `city_app_test.dart`, con los umbrales sacados de V (ver Decision log por las tres expectativas que cambiaron). `flutter analyze` sin issues; 738 tests pasan.

## T33 — Vista de atrás del camión: `paintTruckBackBody` y `paintTruckBackBed`

**Requisitos:** 2.9 (desde un borde de abajo se ve de atrás, con la caja adelante y la cabina al fondo), 2.1 (soporte: la caja de esa vista se levanta sobre su bisagra)
**Depende de:** T18 (vista de frente, tokens de Camión y forma de medir la caja rotada)

**Descripción:**

Agregar a `lib/game/building/truck_component.dart` la vista de atrás del camión (design.md, `TruckComponent`; design-system, "Elementos de obra animados", Camión volcador: "de atrás (la caja adelante, la cabina al fondo, los mismos materiales y medidas, sin colores nuevos)"). Painters puros, testeables con el `SpyCanvas` de T5, con origen en el centro de la huella en el suelo e `y` hacia abajo positiva, como los de T18:

- `void paintTruckBackBody(Canvas canvas)`: ruedas con llanta, chasis y cabina vistas desde atrás. Sin espejo, el camión va hacia `−v` (arriba a la derecha en pantalla, como en el suroeste): la cabina queda en el extremo `−v` de la huella (al fondo) y la caja en el `+v` (hacia la cámara). Las caras visibles son las de `+u` (el costado) y `+v` (atrás).
- `void paintTruckBackBed(Canvas canvas)`: la caja, con la compuerta trasera (cara `+v`) visible, con origen en `truckBackBedHinge`.
- `const Offset truckBackBedHinge`: la bisagra, en el extremo `+v` de la caja (el más cercano a la cámara, opuesto a la cabina), en coordenadas de la huella, como `truckBedHinge`.

Reusa los helpers y las medidas privadas de la vista de frente (`_p`, `_halfU`, `_floor`, `_bedBottom`, `_top`, …): misma huella (0,5 × 1 tile) y medidas, solo los tokens de Camión de T18 (sin tokens ni literales de color nuevos). `paintTruckBody`, `paintTruckBed`, `truckBedHinge` y `TruckComponent` no cambian; el espejo y el componente llegan en T34. Como el extremo de la cabina queda a la derecha de la bisagra (`x` mayor), el ángulo que lo levanta es el antihorario en pantalla (negativo en Flame, al revés que en la vista de frente); formas, bisagra y ese signo quedan en el Decision log (T34 lo usa para `bed.angle`).

Tests en `test/game/building/truck_component_test.dart`, grupo nuevo `back view painters`. Los helpers `bedBounds` y `bedCorners` del archivo pasan a recibir el painter de la caja y su bisagra (`paintTruckBed` / `truckBedHinge` en los tests de T18, `paintTruckBackBed` / `truckBackBedHinge` en los nuevos), sin cambiar lo que calculan; "la caja de atrás a α°" en los criterios es lo que dan esos helpers con la vista de atrás. El test rojo es el de 2.9 (cabina al fondo).

**Criterios de aceptación (trazados desde requirements.md):**

- 2.9 (cabina al fondo) — el centro de la unión de los bounds de las llamadas en `truckCab` y `truckCabShadow` de `paintTruckBackBody` tiene `x` mayor e `y` menor que el centro de la unión de los bounds de la caja de atrás a 0° (la cabina queda arriba a la derecha, al fondo; la caja hacia la cámara). En la vista de frente pasa lo contrario (control: el mismo cálculo con `paintTruckBody` y `bedBounds` de frente da `x` menor e `y` mayor).
- 2.9 (bisagra hacia la cámara) — `truckBackBedHinge` tiene `x` menor e `y` mayor que el centro de la unión de los bounds de la caja de atrás a 0° (está en el extremo `+v`, lejos de la cabina).
- 2.9 (mismas medidas) — la unión de los bounds de `paintTruckBackBody` y de la caja de atrás a 0° mide de 44 a 52 de ancho y de 34 a 42 de alto; el mayor `bottom` de las llamadas en `truckWheel` / `truckWheelShadow` de `paintTruckBackBody` es el mismo que en `paintTruckBody` (±1: las ruedas apoyan en el suelo igual).
- 2.1 (caja) — con el ángulo del signo elegido en el Decision log y valor absoluto 18°, en `bedCorners` de la vista de atrás la esquina más lejana a `truckBackBedHinge` (el extremo de la cabina) queda más arriba (`y` menor) que la misma esquina a 0°; con el signo contrario queda más abajo (el signo no es indistinto).
- Diseño (paleta) — `paintTruckBackBody` usa solo `truckCab`, `truckCabShadow`, `truckGlass`, `truckGlassShadow`, `truckWheel`, `truckWheelShadow` y `truckRim`, con al menos una llamada en `truckCab` o `truckCabShadow`, una en `truckWheel` o `truckWheelShadow` y una en `truckRim`; `paintTruckBackBed` usa solo `truckBedLight`, `truckBed` y `truckBedShadow`, con al menos una en `truckBedLight` y una en `truckBedShadow`; ningún `Paint` con `style == stroke`; el diff de esta tarea no toca `lib/game/terrain/scene_colors.dart` y `rg "Color\(0x" lib/game/building/truck_component.dart` no encuentra nada.
- Diseño (`Picture`) — `paintTruckBackBody` y `paintTruckBackBed` (esta última con el canvas trasladado a `truckBackBedHinge` y rotado 0° y ±18°) grabados con `PictureRecorder` producen una `Picture` sin errores.
- Sin regresiones — los tests de T18 (painters de frente, tokens, literales, componente) pasan sin cambiar expectativas (solo la firma de `bedBounds` / `bedCorners`); `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-21 — Formas: la vista de atrás es la de frente dada vuelta sobre la misma huella (0,5 × 1 tile) y las mismas alturas (`_floor`, `_bedBottom`, `_top`). La cabina ocupa `v` de −0,5 a −0,15 (`_backCabFront = −_cabRear`) y la caja de −0,1 a 0,5 (`_backBedEnd = −_bedFront`). Cuerpo, en este orden: pared trasera de la cabina (cara `+v`, `truckCab`) con su luneta (`truckGlass`, la misma medida que el parabrisas), costado (`truckCabShadow`), techo (`truckCab`), ventanilla del costado cerca del frente (`v` de −0,43 a −0,22, `truckGlassShadow`), chasis bajo la caja en el costado y su cara trasera, el paragolpes (los dos en `truckWheelShadow`), y ruedas con llanta en `dv` −0,32 y 0,3 (las de frente espejadas). Caja: costado (`truckBedShadow`), compuerta trasera (cara `+v`, `truckBed`), borde de arriba (`truckBedLight`) y el interior (`truckBed`, `v` de −0,05 a 0,45). La compuerta va en `truckBed` y no en `truckBedLight` para que no se funda con el borde; queda separada del interior, del mismo tono, por la franja clara del borde.
- 2026-12-21 — Bisagra: `truckBackBedHinge = _p(0, 0,5, 6) = Offset(−16, 2)`, en el extremo `+v` de la caja (la compuerta, el más cercano a la cámara) y a la altura del piso de la caja, como `truckBedHinge` en la vista de frente.
- 2026-12-21 — Signo: el extremo de la cabina queda a la derecha de la bisagra, así que lo levanta un ángulo **negativo** (antihorario en pantalla): sin espejo, `bed.angle = −bedTilt × π / 180`, al revés que en la vista de frente. Es el signo que usa T34.
- 2026-12-21 — Con la caja a 18°, el extremo de la compuerta baja un poco por debajo del chasis: es la misma aproximación de la vista de frente (la caja gira en el plano de la pantalla), no se corrige acá.
- 2026-12-21 — Tests: `bedBounds` y `bedCorners` reciben el painter y la bisagra; se agregaron los helpers `union`, `unionIn` (unión de los bounds de las llamadas en ciertos colores) y `spyOf`. El test de paleta comprueba además que `truck_component.dart` no tiene `Color(0x`. Se quitó el import `package:flutter/widgets.dart` del test, que `flutter analyze` marcó como innecesario tras el cambio.
- 2026-12-21 — Rojo: primero no compiló (sin `paintTruckBackBody`, `paintTruckBackBed` ni `truckBackBedHinge`); con stubs que dibujaban la vista de frente fallaron los tres tests que distinguen las vistas: el de 2.9 (cabina al fondo: `x` del centro de la cabina −10,4, se esperaba mayor a 6,4), el de la bisagra y el del signo.
- 2026-12-21 — Mutaciones probadas, una por vez, todas detectadas: cabina en el extremo `+v` (2 tests: cabina al fondo y medidas); bisagra en el extremo de la cabina, `Offset(16, −14)` (2: bisagra y signo); signo invertido en el test (1); `rebar` o `contactShadow` en el cuerpo (1 cada una; `contactShadow` se permite en la vista de frente pero no en esta); `orange` en la caja (1); literal `Color(0xFF9AA7B1)` en la caja (1); un `Paint` con `style = stroke` (1); caja sin `truckBedLight` (1).
- 2026-12-21 — Verificación visual: se renderizaron las dos vistas, sin y con espejo, con la caja a 0° y a 18° (±18° según la vista). La de atrás se lee como un volcador visto desde atrás: la caja con su compuerta adelante, abajo a la izquierda, y la cabina naranja al fondo, arriba a la derecha, con su costado y ventanilla; al levantar la caja sube el extremo de la cabina.

**Outcome:**

Hecha. `truck_component.dart` agrega `truckBackBedHinge` (`Offset(−16, 2)`, en la compuerta), `paintTruckBackBody` (ruedas con llanta, chasis con paragolpes y cabina al fondo, en el extremo `−v`, con caras visibles `+u` y `+v`) y `paintTruckBackBed` (costado, compuerta, borde y fondo de la caja, con origen en la bisagra), con las mismas medidas y solo los tokens de Camión de T18. Sin espejo, la caja de atrás se levanta con ángulo negativo (Decision log). `paintTruckBody`, `paintTruckBed`, `truckBedHinge`, `TruckComponent` y `scene_colors.dart` no cambian. Tests: grupo nuevo `back view painters` en `truck_component_test.dart` (6 tests: cabina al fondo con el control de frente, bisagra hacia la cámara, medidas y ruedas en el suelo, signo de la caja, paleta, `Picture`); `bedBounds` / `bedCorners` reciben painter y bisagra. `flutter analyze` sin issues; 744 tests pasan.

## T34 — `TruckComponent` con `TruckRoute`: recorrido desde el borde, vista y espejo

**Requisitos:** 2.6, 2.7, 2.8, 2.9, 2.1 (soporte: la caja sube del lado de la cabina en las dos vistas, con y sin espejo)
**Depende de:** T31 (`TruckRoute`), T32 (`ConstructionSequence.route`), T33 (painters de la vista de atrás)

**Descripción:**

`TruckComponent` pasa a recorrer la ruta de su parcela (design.md, `TruckComponent`): `TruckComponent({required Plot plot, required TruckRoute route})` (`plot` da el centro del rombo, como hoy; `route` el recorrido y la vista). `apply(progress, bedTilt)` ubica la huella en `Offset.lerp(route.spawnUV, route.parkedUV, progress)`: `position` = centro del rombo de la parcela en el mundo + `tile(u, v)` de ese punto; nace con `apply(0, 0)`, en `spawnUV`. Dibuja la vista de la ruta: `front` con `paintTruckBody` / `paintTruckBed` y la caja en `truckBedHinge` (T18); `back` con `paintTruckBackBody` / `paintTruckBackBed` y la caja en `truckBackBedHinge` (T33); `bed.angle` toma el signo que levanta el extremo de la cabina en cada vista, medido en el dibujo sin espejo: positivo (horario) en `front`, como en T18, y negativo (antihorario en pantalla) en `back`, el que registró T33 en su Decision log. Con `route.mirrored` todo el dibujo, caja incluida, se espeja en horizontal alrededor de `position` (design.md: `canvas.scale(-1, 1)`; cómo alcanza al hijo de la caja, por ejemplo con la escala del componente, queda en el Decision log, junto con el signo de `bed.angle` que resulta en las vistas espejadas). El espejo invierte el sentido de giro que se ve, así que en las vistas espejadas el sentido de la caja se verifica sobre lo dibujado, no sobre el signo de `bed.angle`. Se borran `truckStartUV` y `truckUVAt` (la ruta los reemplaza); `truckParkedUV` se queda porque todavía lo usa el polvo de las ruedas; lo borra T37, que pasa el polvo a `route.parkedUV`. `ConstructionSequence` crea el camión con `TruckComponent(plot: building.plot, route: route)`.

Tests en `test/game/building/truck_component_test.dart`: el grupo `path` se borra (lo cubre T31 para todas las parcelas), con los helpers que solo él usa (`footprintAt`, `projectedX`, `stepsOnPlot`); `mountTruck` y `expectedPosition` pasan a recibir la parcela y a usar `truckRouteFor`; el grupo `component` se reescribe con una parcela por combinación de vista y espejo: `Plot(7, 7)` (noreste, de frente), `Plot(3, 10)` (noroeste, de frente espejada), `Plot(12, 3)` (sureste, de atrás espejada) y `Plot(9, 12)` (suroeste, de atrás). Las posiciones en pantalla se miden sobre lo dibujado, con el espejo incluido (por ejemplo `absolutePositionOf` de los hijos, o el `SpyCanvas` extendido para aplicar `save` / `restore` / `translate` / `scale` / `rotate` sin cambiar lo que ya registra; queda en el Decision log). El armado de `construction_sequence_test.dart` (`mountSequence` y `SpyBuilding`) gana un parámetro `plot`, `Plot(7, 7)` por defecto (lo usan también T35 y T36), y el `TruckComponent` de control del test de escena de T32 (hoy `TruckComponent(plot: plot)`) pasa a recibir `route: sequence.route`, sin cambiar lo que espera. El test rojo es el de 2.6 / 2.8.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.6 / 2.8 (aparece en su borde) — en las cuatro parcelas, recién creado, `position` es el centro del rombo (`tileToWorld(Point(plot.x + 1, plot.y + 1))`) más `tile` de `route.spawnUV` (±1e−9).
- 2.7 (recta, ida y vuelta por el mismo carril) — en las cuatro parcelas, tras `apply(p, 0)` con `p` en 0, 0,25, 0,5 y 1, `position` es el centro del rombo más `tile` de `Offset.lerp(spawnUV, parkedUV, p)` (±1e−9); `apply(0.4, 0)` después de `apply(1, 18)` da la misma `position` que `apply(0.4, 0)` desde el inicio.
- 2.9 (vista) — en `Plot(7, 7)` y `Plot(3, 10)` el cuerpo dibuja la secuencia de llamadas de `paintTruckBody` y la caja la de `paintTruckBed`; en `Plot(12, 3)` y `Plot(9, 12)`, las de `paintTruckBackBody` y `paintTruckBackBed` (mismos métodos y colores en el mismo orden).
- 2.9 (espejo) — en `Plot(3, 10)` y `Plot(12, 3)`, cada punto dibujado (cuerpo y caja, con la caja a 0° y a 18°) es el espejo horizontal, alrededor de `position.x`, del mismo punto de un camión con la misma vista, la misma `position` y sin espejo (±1e−6); en `Plot(7, 7)` y `Plot(9, 12)` no hay espejo.
- 2.1 (caja, signo sin espejo) — tras `apply(1, 18)`: en `Plot(7, 7)` (de frente) `bed.angle == 18 × π / 180` y en `Plot(9, 12)` (de atrás) `bed.angle == −18 × π / 180` (±1e−9, el signo de T33); en `Plot(3, 10)` y `Plot(12, 3)` (espejadas) el valor absoluto es 18 × π / 180 con el signo del Decision log. En las cuatro, el `angle` del componente es 0 y `apply(1, 0)` deja `bed.angle == 0` exactamente.
- 2.1 (caja, sobre lo dibujado) — en las cuatro parcelas, midiendo los puntos dibujados con el espejo incluido (como en 2.9 espejo): tras `apply(1, 18)`, la esquina de la caja más lejana a la bisagra (el extremo de la cabina) queda más arriba en pantalla (`y` menor) que tras `apply(1, 0)`, y la bisagra dibujada no se mueve (±1e−6); con `bed.angle` forzado al signo contrario y el mismo valor absoluto, esa esquina queda más abajo (`y` mayor) que a 0° (el signo no es indistinto, tampoco en las espejadas).
- Escena — en un avance `structure → lowerFloors` sobre `Plot(12, 3)` (`mountSequence` con `plot`): el camión del mundo tiene `route == sequence.route`; tras el primer `game.update(0.01)` su `position` es la de un `TruckComponent` de control con la misma ruta tras `apply` con `truckProgress` y `truckBedTilt` de `sequenceFrame(advance, full, 0.01, travel: V)` (±0,01); en el paso que cruza V, la de `apply(1, 0)` del control (estacionado).
- Diseño — `rg "truckStartUV|truckUVAt" lib test` no encuentra nada; los tests de T18 de painters, tokens y literales y los de `dust_cloud_component_test.dart` pasan sin cambiar expectativas; los grupos de `construction_sequence_test.dart` (tal como quedaron tras T32) pasan; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-21 — Espejo: con `route.mirrored` el componente nace con `scale = (−1, 1)` (en el constructor de `PositionComponent`). Flame aplica esa escala al canvas antes de `render` y de dibujar a los hijos, así el cuerpo y la caja se espejan juntos alrededor de `position` (equivale al `canvas.scale(-1, 1)` de design.md sin repetirlo en dos `render`). El `angle` del componente queda en 0.
- 2026-12-21 — Signo de `bed.angle`: depende solo de la vista, `+bedTilt` en `front` (T18) y `−bedTilt` en `back` (T33), también en las espejadas: `Plot(3, 10)` (de frente espejada) da `+18°` y `Plot(12, 3)` (de atrás espejada) `−18°`. El espejo da vuelta el dibujo de la caja ya levantada, que sigue levantada del lado de la cabina; en pantalla el giro se ve al revés, por eso el test de 2.1 lo mide sobre lo dibujado. `apply(…, 0)` deja `bed.angle` en 0 (en la vista de atrás es `−0.0`, que es `== 0`).
- 2026-12-21 — La caja es un `_BedComponent(view)` que toma la bisagra de su vista (`truckBedHinge` o `truckBackBedHinge`) y su painter; el cuerpo elige `paintTruckBody` o `paintTruckBackBody` con un `switch` sobre `route.view`. Se borraron `truckStartUV` y `truckUVAt`; `truckParkedUV` queda para el polvo (T37).
- 2026-12-21 — Medición de lo dibujado: las esquinas de los bounds de cada llamada (`SpyCanvas` sobre `truck.render` y `truck.bed.render`) pasadas por `absolutePositionOf` del camión o de la caja, que incluye el espejo, la bisagra y el ángulo. No hizo falta extender `SpyCanvas`. Desvío: Flame 1.38 usa `Vector2` y `Matrix4` de 32 bits, así que dos caminos al mismo punto difieren hasta ~1,5e−5 px cerca de x = 300; el ±1e−6 del criterio de espejo no se puede cumplir y se usa `drawnTolerance = 1e−3` px (un espejo o un ángulo mal puesto mueven los puntos píxeles enteros). La bisagra quieta sí pasa con ±1e−6.
- 2026-12-21 — Tests: en `truck_component_test.dart` se borraron el grupo `path` y `footprintAt`, `projectedX` y `stepsOnPlot`; `mountTruck(tester, plot, {route})` y `expectedPosition(plot, p)` usan `truckRouteFor`. El grupo `component` quedó con 8 tests: las cuatro parcelas cubren las cuatro combinaciones (control de T31), aparición en `spawnUV`, recta e ida y vuelta, vista (con la bisagra de cada vista), espejo (contra un camión con `unmirrored(route)`, a 0° y 18°), sin espejo en `Plot(7, 7)` y `Plot(9, 12)`, signo de `bed.angle` y la caja que sube sobre lo dibujado (con el signo forzado al revés como control). En `construction_sequence_test.dart`, `SpyBuilding` y `mountSequence` ganan `plot` (`Plot(7, 7)` por defecto), el control del test de T32 recibe `route: scene.sequence.route` y se agregó el test de escena sobre `Plot(12, 3)`.
- 2026-12-21 — Rojo: primero no compiló (sin `route` en `TruckComponent`); con un stub que solo guardaba `route` fallaron 6 tests del grupo `component`, entre ellos el de 2.6 / 2.8 (en `Plot(7, 7)`, `x` 102,4 en vez de 281,6: el camión seguía naciendo en `truckStartUV`).
- 2026-12-21 — Mutaciones probadas, una por vez, todas detectadas y restauradas: recorrido desde `Offset(2.3, −0.9)` en vez de `spawnUV` (2 tests: aparición y recta); cuerpo de frente en la vista de atrás (1: vista); caja de frente en la vista de atrás (2: vista y caja sobre lo dibujado); sin espejo (1: espejo); signo positivo en la vista de atrás sin espejo (2: signo y caja sobre lo dibujado); signo invertido en las espejadas (3: signo, espejo y caja sobre lo dibujado); la secuencia crea el camión con la ruta de `Plot(7, 7)` (1: escena sobre `Plot(12, 3)`).

**Outcome:**

Hecha. `TruckComponent({plot, route})` recorre la recta de `route.spawnUV` a `route.parkedUV` con `apply(progress, bedTilt)` y nace en `spawnUV`; dibuja la vista de la ruta (`front` con `paintTruckBody` / `paintTruckBed` en `truckBedHinge`, `back` con `paintTruckBackBody` / `paintTruckBackBed` en `truckBackBedHinge`) y, con `mirrored`, se espeja con `scale = (−1, 1)`, caja incluida. `bed.angle` es `+bedTilt` de frente y `−bedTilt` de atrás, con o sin espejo (Decision log). Se borraron `truckStartUV` y `truckUVAt`; `truckParkedUV` sigue para el polvo. `ConstructionSequence` crea `TruckComponent(plot: building.plot, route: route)`. Tests: grupo `path` borrado, grupo `component` reescrito sobre `Plot(7, 7)`, `Plot(3, 10)`, `Plot(12, 3)` y `Plot(9, 12)` (8 tests), y en `construction_sequence_test.dart` `mountSequence` / `SpyBuilding` con `plot`, el control del test de T32 con `route` y un test de escena sobre `Plot(12, 3)`. `rg "truckStartUV|truckUVAt" lib test` no encuentra nada; `flutter analyze` sin issues; 747 tests pasan.

## T35 — Prioridades del polvo y el confeti sobre el camión estacionado

**Requisitos:** 2.4 (el polvo tapa al camión estacionado y al edificio, sea cual sea el carril), 3.1 (soporte: el confeti va por encima de los dos)
**Depende de:** T31 (`parkedUV`), T32 (`ConstructionSequence.route`), T34 (armado de tests con `plot`)

**Descripción:**

Cambiar las capas que pone `ConstructionSequence` (design.md, `TruckComponent`, `DustCloudComponent`, `ConfettiComponent`: "Prioridades"): con `top = max(building.priority, depthPriority(Point(plot.x + route.parkedUV.dx, plot.y + route.parkedUV.dy)))` (`depthPriority` de `lib/game/scatter/scatter.dart`, la misma regla del edificio y la decoración), el polvo va en `top + 1` y el confeti en `top + 2`, en lugar de `building.priority + 2` y `+ 3`. Vale para todo tipo (la corrección no tiene camión, pero el polvo usa la misma regla). El camión sigue en `building.priority + 1` hasta T36; esta tarea va antes para que, cuando el camión tome su profundidad, el polvo ya esté por encima. Tests en `test/game/building/construction_sequence_test.dart`: se actualizan las expectativas de prioridad del polvo (grupos `advance` y `correction`) y del confeti (grupo `inauguration`), calculando `top` en el test con la fórmula y `truckRouteFor(plot).parkedUV`, más un literal por parcela como ancla (así un error compartido entre test e implementación, por ejemplo olvidar sumar `plot.x` / `plot.y`, no pasa). La expectativa del camión (`truck.priority == building.priority + 1`, T21) no cambia. El test rojo es el del polvo en `Plot(7, 7)`: el estacionamiento (9,3; 7,55) tiene profundidad 16 850, mayor que la del edificio (16 000), y hoy el polvo queda en 16 002.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.4 (carril de adelante) — en un avance sobre `Plot(7, 7)` (noreste, estaciona en (9,3; 7,55) del mapa) y sobre `Plot(12, 3)` (sureste, en (13,45; 5,3)): `dust.priority == depthPriority(estacionamiento en el mapa) + 1` (16 851 y 18 751), mayor que `building.priority` (16 000 y 17 000) y que la profundidad del estacionamiento.
- 2.4 (carril de atrás) — en un avance sobre `Plot(14, 0)` (noreste, carril `u = −0,3`, estaciona en (13,7; 0,55)): la profundidad del estacionamiento (14 250) es menor que `building.priority` (16 000), así `top == building.priority` y `dust.priority == building.priority + 1` (16 001).
- 3.1 (soporte) — en una inauguración `roofAndGlass → inaugurated` sobre `Plot(7, 7)`, con `full` y con `reduced`: `confetti.priority == top + 2` (16 852).
- Regresión de 4.2 (la corrección usa la misma regla) — en la corrección `lowerFloors → structure` sobre `Plot(7, 7)`: `dust.priority == top + 1` (16 851) y nunca hay camión.
- Sin regresiones — `truck.priority == building.priority + 1` sigue igual (lo cambia T36); los demás tests de `construction_sequence_test.dart` y de `habit_site_component_test.dart` pasan sin cambiar expectativas; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-21 — `ConstructionSequence` gana un getter privado `_top` = `max(building.priority, depthPriority(Point(plot.x + route.parkedUV.dx, plot.y + route.parkedUV.dy)))`, con `depthPriority` de `lib/game/scatter/scatter.dart`. Se calcula siempre con `route` (que la secuencia arma desde el constructor), así la corrección, sin camión, usa la misma regla. `_bring(piece, priority)` pasa a recibir la prioridad final en vez de un "paso delante del edificio": el camión con `building.priority + 1` (sin cambios hasta T36), el polvo con `_top + 1` y el confeti con `_top + 2`.
- 2026-12-21 — Tests en `construction_sequence_test.dart`: un helper `topOf(building)` con la misma fórmula y `truckRouteFor(plot).parkedUV`, siempre acompañado de un literal como ancla. "2.1 brings one truck and one dust cloud" pasa a esperar el polvo en `topOf + 1` y 16 851 (y el edificio en 16 000); el camión sigue en `building.priority + 1`. Nuevo "2.4 the dust goes over the parked truck, on either lane": `Plot(7, 7)` (edificio 16 000, estacionamiento 16 850, polvo 16 851), `Plot(12, 3)` (17 000, 18 750, 18 751) y `Plot(14, 0)` (carril de atrás: 16 000, 14 250, 16 001), con el polvo mayor que el edificio y que el estacionamiento y el camión en `building.priority + 1`. Corrección: polvo en `topOf + 1` y 16 851. Inauguración: confeti en `topOf + 2` y 16 852 con `full` y, agregado al test 8.3, con `reduced`. Las anclas escritas a mano coinciden con la aritmética de `double` (ningún `floor` cae un número abajo).
- 2026-12-21 — Rojo: 5 tests fallaron por la razón esperada (las anclas del edificio y del estacionamiento ya pasaban): el polvo en 16 002 en vez de 16 851 (2.1, 2.4 y la corrección) y el confeti en 16 003 en vez de 16 852 (`full` y `reduced`).
- 2026-12-21 — Mutaciones probadas, una por vez, todas detectadas y restauradas: sin sumar el origen de la parcela (5 tests: 2.1, 2.4, corrección y los dos de confeti); solo el edificio (5, los mismos); solo el estacionamiento (1: 2.4, por el carril de atrás de `Plot(14, 0)`); `+1` / `+2` intercambiados (5); confeti en `top + 1` (2: los dos de confeti).

**Outcome:**

Hecha. `ConstructionSequence` pone el polvo en `top + 1` y el confeti en `top + 2`, con `top` la mayor entre la prioridad del edificio y la profundidad del camión estacionado en el mapa (`depthPriority` de `route.parkedUV` más el origen de la parcela); la corrección usa la misma regla. El camión sigue en `building.priority + 1` hasta T36. En `Plot(7, 7)` el polvo queda en 16 851 y el confeti en 16 852; en `Plot(12, 3)` el polvo en 18 751; en el carril de atrás (`Plot(14, 0)`) en 16 001. `flutter analyze` sin issues; 753 tests pasan.

## T36 — Profundidad del camión en su recorrido

**Requisitos:** 2.10, 2.7 (soporte: en el carril de atrás el edificio tapa al camión), 2.4 (con la profundidad nueva, el polvo sigue por encima del camión estacionado)
**Depende de:** T34 (`TruckComponent` con ruta), T35 (polvo en `top + 1`)

**Descripción:**

`TruckComponent.apply` fija además `priority = depthPriority(Point(plot.x + uv.dx, plot.y + uv.dy))` (`depthPriority` de `lib/game/scatter/scatter.dart`, la misma regla del edificio y de `DecorComponent`), con `uv` el centro de la huella en ese `progress`, el mismo `Offset.lerp(route.spawnUV, route.parkedUV, progress)` que ya usa para `position` (design.md, "Profundidad (2.10)"); como nace con `apply(0, 0)` (T34), arranca con la profundidad de `spawnUV`. Con el camión montado, Flame encola el cambio de prioridad y reordena a los hijos del mundo en el siguiente ciclo del juego (`Component.priority` → `enqueuePriorityChange`, Flame 1.38.2): por eso los criterios miran el orden tras un `game.update`. `ConstructionSequence` deja de asignarle prioridad al camión (hoy `_bring(..., 1)` la pisa con `building.priority + 1`; T35 la deja así): lo agrega con la suya; polvo y confeti siguen con `top + 1` y `top + 2` (T35). Se actualiza el comentario de `TruckComponent` ("the sequence sets its priority" → la toma de su huella en cada `apply`).

Tests en `test/game/building/truck_component_test.dart` (regla y árboles, con el armado de T34) y `test/game/building/construction_sequence_test.dart` (en la secuencia, con `mountSequence` y su `plot` de T34; la expectativa `truck.priority == priority + 1` de "2.1 brings one truck and one dust cloud, in front" (T21) se reemplaza por la del camión de control de abajo, y el nombre del test deja de decir que el camión va adelante: al arrancar en `Plot(7, 7)` está detrás del edificio). Los árboles son `DecorComponent(Decor(DecorKind.roundTree, Point(x, y)), pictures)` con `DecorPictures()` (como en `building_component_test.dart`, grupo `depth`), agregados al mundo del test. "Camión de control" en un instante: un `TruckComponent(plot: plot, route: sequence.route)` aparte tras `apply(frame.truckProgress!, frame.truckBedTilt)` con `frame = sequenceFrame(advance, full, scene.t, travel: V)` (el tiempo acumulado del `Scene`, como el control de T32 / T34). El test rojo es el de la regla en el componente.

Valores de referencia (calculados con la misma aritmética de `double`): en `Plot(7, 7)` (noreste, carril `u = 2,3`) el centro de la huella pasa por (9,3; 0,5) del mapa en `spawnUV` → 9 800, (9,3; 4,025) a `progress` 0,5 → 13 325 y (9,3; 7,55) estacionado → 16 850, con el edificio en 16 000; en `Plot(14, 0)` (carril de atrás `u = −0,3`) estaciona en (13,7; 0,55) → 14 250, con el edificio en 16 000.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.10 (regla) — en las cuatro parcelas de T34 (`Plot(7, 7)`, `Plot(3, 10)`, `Plot(12, 3)`, `Plot(9, 12)`), recién creado y tras `apply(p, 0)` con `p` en 0, 0,5 y 1 (y `apply(0.5, 0)` después de `apply(1, 18)`, la vuelta): `truck.priority == depthPriority(Point(plot.x + uv.dx, plot.y + uv.dy))` con `uv = Offset.lerp(route.spawnUV, route.parkedUV, p)`; en `Plot(7, 7)`, además, como anclas escritas a mano, 9 800, 13 325 y 16 850 para `p` 0, 0,5 y 1.
- 2.10 (árboles, el orden cambia al moverse) — en un mundo con el camión de `Plot(7, 7)` recién creado y tres árboles: lejano en (4, 4) (8 000), intermedio en (6, 5) (11 000) y cercano en (9, 8) (17 000). Tras `game.update(0)`, el orden en `game.world.children` es lejano, camión, intermedio, cercano; tras `apply(0.5, 0)` y otro `game.update(0)`, es lejano, intermedio, camión, cercano (el intermedio pasa de dibujarse encima del camión a dibujarse debajo; el cercano siempre encima, el lejano siempre debajo).
- 2.10 (en la secuencia) — en avances sobre `Plot(7, 7)` y `Plot(12, 3)` (sureste, donde la vuelta sube la profundidad): en cada paso de 10 ms desde el primero hasta el último en que hay camión, `truck.priority` es la del camión de control de ese instante; en `Plot(7, 7)` vale menos que `building.priority` en el primer paso (sale de atrás) y más en el paso que cruza V (estacionado en el carril de adelante, tapa al edificio), así que no es constante.
- 2.7 (soporte: carril de atrás) — en un avance sobre `Plot(14, 0)`, en el paso que cruza V (estacionado): `truck.priority == 14250 < building.priority` (16 000; el edificio lo tapa en parte); en todos los pasos con camión `truck.priority < building.priority`.
- 2.4 — en avances sobre `Plot(7, 7)`, `Plot(12, 3)` y `Plot(14, 0)`, en todos los pasos de 10 ms del pico [V + 0,4; V + 0,8): `dust.priority` es mayor que `truck.priority` y que `building.priority`.
- Diseño — en `construction_sequence.dart` el camión se agrega sin tocar su `priority` (solo polvo y confeti la reciben de la secuencia); los tests de T35 (prioridad del polvo y el confeti) y los grupos `correction`, `inauguration` y `finishNow` pasan sin cambiar expectativas; los tests de T34 de `truck_component_test.dart` pasan sin cambiar expectativas; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-21 — `TruckComponent.apply` fija, después de `position`, `priority = depthPriority(Point(plot.x + uv.dx, plot.y + uv.dy))` con el mismo `uv = Offset.lerp(route.spawnUV, route.parkedUV, progress)`; como el constructor llama a `apply(0, 0)`, nace con la profundidad de `spawnUV`. `ConstructionSequence` agrega el camión con `building.parent!.add(...)` sin tocar su `priority` (ya no pasa por `_bring`); polvo y confeti siguen con `_bring(..., _top + 1 / + 2)`. Se actualizó el comentario de `TruckComponent` (toma la profundidad de su huella en cada `apply`; la secuencia lo agrega y lo quita) y el de `apply`.
- 2026-12-21 — Tests en `truck_component_test.dart`: "2.10 takes the depth of its footprint at each apply" (las cuatro parcelas de T34, recién creado, `apply(p, 0)` con `p` 0 / 0,5 / 1 y `apply(0.5, 0)` tras `apply(1, 18)`; anclas 9 800, 13 325 y 16 850 en `Plot(7, 7)`) y "2.10 a tree goes from over the truck to under it" (mundo con el motor en pausa, árboles en (4, 4), (6, 5) y (9, 8) agregados desordenados junto al camión; tras `game.update(0)`: lejano, camión, intermedio, cercano; tras `apply(0.5, 0)` y otro `game.update(0)`: lejano, intermedio, camión, cercano). En `construction_sequence_test.dart`, helpers `mountAdvanceOn(tester, plot)`, `controlTruck(scene)` (camión aparte con el cuadro de `advance` / `full` en `scene.t`) y `playTheTruck(scene, onStep)` (pasos de 10 ms desde el primero hasta que el camión se va, marcando el paso que cruza V). Nuevos: "2.10 the truck takes the depth of each place on its way" (`Plot(7, 7)` y `Plot(12, 3)`: igual al de control en cada paso; en `Plot(7, 7)` menor que el edificio en el primer paso y mayor al cruzar V), "2.7 on the back lane the building covers the truck" (`Plot(14, 0)`: 14 250 al cruzar V y menor que 16 000 en todos los pasos) y "2.4 the dust stays over the truck in the peak" (las tres parcelas, cada paso de [V + 0,4; V + 0,8)).
- 2026-12-21 — El test de T21 pasa a llamarse "2.1 brings one truck and one dust cloud" (sin "in front"): el camión es igual al de control y menor que el edificio en el primer paso. Además, recién montada la secuencia y antes de cualquier cuadro, el camión vale 9 800 (profundidad de `spawnUV`): sin esto, la mutación "la secuencia le pone `building.priority + 1` al agregarlo" sobrevivía, porque el primer `apply` del `update` la pisa antes de cualquier observación. En el test de T35 "2.4 the dust goes over the parked truck, on either lane" se quitó la línea `truck.priority == building + 1` ("keeps its layer until it takes its own depth"), que T36 vuelve falsa; las expectativas del polvo no cambian.
- 2026-12-21 — Rojo: 6 tests fallaron por la razón esperada: en el componente, prioridad 0 en vez de 9 800 y el orden de los árboles sin el camión en su lugar; en la secuencia, el camión en 16 001 (`building.priority + 1`) en vez del de control (0,01 s), en vez de menor que 16 000 en el carril de atrás, y el polvo del carril de atrás (16 001) no mayor que el camión (16 001) en el pico.
- 2026-12-21 — Mutaciones probadas, una por vez, todas detectadas y restauradas: sin `priority` en `apply` (5 tests); prioridad solo desde `spawnUV` (5); solo desde `parkedUV` (4); sin el origen de la parcela (5); la secuencia pisando la prioridad al agregarlo (1: el chequeo antes del primer cuadro de "2.1 brings one truck and one dust cloud"); la secuencia pisándola después de cada `apply` (4: 2.1, 2.10, 2.7 y 2.4 de la secuencia).

**Outcome:**

Hecha. El camión toma en cada `apply` la profundidad del centro de su huella en el mapa (`depthPriority`, la regla del edificio y la decoración), así Flame lo reordena con los árboles y el edificio mientras avanza; `ConstructionSequence` ya no le asigna prioridad. En `Plot(7, 7)` pasa por 9 800 al nacer, 13 325 a mitad de camino y 16 850 estacionado (sale de atrás del edificio, 16 000, y estacionado en el carril de adelante lo tapa); en el carril de atrás (`Plot(14, 0)`) estaciona en 14 250 y el edificio lo tapa; el polvo del pico sigue por encima del camión y del edificio en las tres parcelas. `flutter analyze` sin issues; 758 tests pasan.

## T37 — `DustCloudComponent` con `TruckRoute`: polvo de las ruedas y nube del pico sobre el camión estacionado

**Requisitos:** 2.4 (la nube del pico tapa al camión estacionado en cualquiera de los lugares donde puede estacionar, además de la parcela y el alto mayor), 2.1 (soporte: el polvo nace junto a las ruedas del camión estacionado, donde sea que estacione)
**Depende de:** T19 (`dustCircles`, `DustCloudComponent`, "zona a cubrir" y la forma de medir cobertura), T31 (`TruckRoute`, `parkedUV`, `truckRouteFor`), T32 (`ConstructionSequence.route`), T34 (`TruckComponent` con ruta, para medir lo dibujado del camión estacionado; `mountSequence` con `plot`; `truckParkedUV` todavía en pie)

**Descripción:**

El polvo sigue al camión (design.md, `DustCloudComponent`; design-system, "Nube de polvo"). En `lib/game/building/dust_cloud_component.dart`:

- `dustCircles(phase, spread, {required double coverHeight, required bool coverCrane, TruckRoute? route})`: `route` es el recorrido del camión de la secuencia, `null` cuando no hay camión (corrección y `reduced`).
- **`rising`:** el polvo de las ruedas (hoy `_wheelPuffs`, 5 círculos en `truckParkedUV.dx + 0,3 ± 0,1` y `truckParkedUV.dy + (i − 2) · 0,25 ± 0,05`) pasa a salir de `route.parkedUV`, a lo largo del eje largo de la huella (`v` en noreste y suroeste, `u` en noroeste y sureste) y sobre su costado visible, el de la coordenada perpendicular mayor (hacia la cámara: `+u` si el camión avanza por `v`, `+v` si avanza por `u`; con `tile(u, v)` = `((u − v) · 32, (u + v − 2) · 16)`, subir `u` o `v` baja en pantalla, hacia la cámara, y son las caras `+u` / `+v` que T33 dibuja como visibles). Es la regla de hoy generalizada: en el noreste da el mismo `u + 0,3` alrededor de `parkedUV`, en los dos carriles (en el de atrás, `u = −0,3`, el costado visible es el que mira a la parcela). Con `route == null` la lista es vacía (ninguna secuencia sin camión tiene `rising`, T3 / T4).
- **`peak` y `fading`:** con `route`, los círculos de hoy (misma semilla `_cloudSeed`, mismo orden, mismas posiciones) y después círculos que cubren lo dibujado del camión estacionado en `route.parkedUV` (su vista, su espejo y la caja de 0° a 18°), con una semilla propia para no mover la nube; mismos diámetros por fase que el resto. `fading` usa los mismos círculos que el pico. Con `route == null`, exactamente la lista de hoy.
- `DustCloudComponent({required Plot plot, required BuildingStage? from, required BuildingStage to, TruckRoute? route})` guarda `route` (`@visibleForTesting`), arma sus listas con ella y sigue con `position` en el centro del rombo.
- `ConstructionSequence` le pasa `route` solo cuando trae camión (la misma condición con la que crea el `TruckComponent`) y `null` en la corrección y con `reduced`.
- Se borra `truckParkedUV` de `truck_component.dart` (T34 lo dejó solo para el polvo).

Reparto, semilla y cantidad de los círculos del camión quedan en el Decision log. Tests en `test/game/building/dust_cloud_component_test.dart` (el test `rising` de T19 se reescribe contra la ruta) y `test/game/building/construction_sequence_test.dart` (escena). El test rojo es el del polvo de las ruedas en `Plot(12, 3)` (sureste, estaciona en `(1,45; 2,3)`): hoy nace junto a `(2,3; 0,55)`.

En los criterios:

- "Los siete lugares" son las rutas de `truckRouteFor` en `Plot(7, 7)` (noreste, adelante), `Plot(14, 0)` (noreste, atrás), `Plot(3, 10)` (noroeste, adelante), `Plot(0, 14)` (noroeste, atrás), `Plot(12, 3)` (sureste, adelante), `Plot(14, 14)` (sureste, atrás) y `Plot(9, 12)` (suroeste, adelante): los siete pares (borde, carril) alcanzables de design.md, que T31 prueba que son todos. No se prueba una ruta armada a mano para el suroeste con carril de atrás: ninguna parcela la produce, `ConstructionSequence` nunca se la pasa al polvo, y no ejercita nada que los siete no cubran (la regla del costado depende solo del eje de avance, que comparte con el noreste en los dos carriles, y la vista de atrás sin espejo ya la mide `Plot(9, 12)`).
- "Zona del camión" de una ruta: con un `TruckComponent(plot, route)` tras `apply(1, 0)` y, aparte, tras `apply(1, 18)`, renderizado con el `SpyCanvas` (espejo incluido, como lo mide T34), la unión de los bounds de todas sus llamadas, llevada a coordenadas con origen en el centro del rombo (el origen del polvo: se resta el centro del rombo de la parcela del componente); los puntos de una grilla cada 8 px dentro de ese rectángulo, bordes incluidos, más sus 4 esquinas. "Cubierto" y "pares de la secuencia" como en T19.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 (soporte: junto a las ruedas) — para cada uno de los siete lugares, `dustCircles(rising, s, ..., route: r)` con `s` en 0, 0,5 y 1 tiene de 4 a 6 círculos, la misma cantidad en los tres, con Ø en [11, 19]; el `(u, v)` del centro de cada uno (la inversa de `tile`, como en T19) queda dentro de la huella estacionada (0,5 de ancho por 1 de largo, orientada según el borde, centrada en `r.parkedUV`) agrandada 0,25 tile por lado, y su coordenada perpendicular al avance (`u` en noreste y suroeste, `v` en noroeste y sureste) es mayor que la de `r.parkedUV` (costado visible, hacia la cámara).
- 2.4 (el pico tapa al camión) — para cada uno de los siete lugares y cada par de la secuencia, `dustCircles(peak, s, coverHeight: dustCoverHeight(par), coverCrane: dustCoversCrane(par), route: r)` con `s` en 0, 0,5 y 1 cubre toda la zona del camión de `r` y toda la zona a cubrir de T19.
- 2.4 (la nube no se mueve) — en esas mismas llamadas, los primeros círculos son exactamente (`==`) la lista con `route: null`, en el mismo orden; con `fading` y `s` cada 0,1, la cantidad, el orden y los tonos son los del pico con la misma ruta.
- Sin camión, sin cambios (regresión de 4.2 / 8.1) — con `route: null`, `rising` da una lista vacía; los demás tests de `dust_cloud_component_test.dart` de T19 (alto mayor, pico tapa, grúa, disipación, componente) pasan sin cambiar expectativas.
- 2.4 / 2.1 (componente) — montado con `Plot(12, 3)`, `from: structure`, `to: lowerFloors` y `route: truckRouteFor(Plot(12, 3))`: tras `apply(rising, 0.5, 0.95)` y, aparte, tras `apply(peak, 0.5, 0.94)`, el render registra una llamada `drawCircle` por círculo de `dustCircles` de esa fase con la misma ruta, con los mismos centros, radios y tonos (±0,01).
- Escena — con `mountSequence`: en un avance `structure → lowerFloors` sobre `Plot(12, 3)`, `dust.route == sequence.route`; en la corrección `lowerFloors → structure` sobre `Plot(7, 7)` y en un avance con `reduced`, `dust.route == null`.
- Diseño — `rg "truckParkedUV" lib test` no encuentra nada; los tests de `truck_component_test.dart` y `construction_sequence_test.dart` (tal como quedaron tras T34) pasan sin cambiar expectativas; `flutter analyze` sin issues; los tests previos pasan.

**Decision log:**

- 2026-12-21 — Polvo de las ruedas: `_wheelPuffs(route)` sale de `route.parkedUV` con la misma semilla (`_wheelSeed`) y el mismo orden de sorteo que antes (primero el costado, `0,3 ± 0,1`, después el largo, `(i − 2) · 0,25 ± 0,05`, después el tamaño). El eje se elige con un `switch` sobre `route.edge`: en noreste y suroeste el costado es `+u` y el largo `v`; en noroeste y sureste, al revés (`+v` y `u`). Así en `Plot(7, 7)` los cinco círculos quedan exactamente donde estaban con `truckParkedUV`. Con `route == null` la lista es vacía.
- 2026-12-21 — Círculos del camión (`_truckPuffs`): se agregan al final de `_cloudPuffs` solo con ruta, con semilla propia `_truckSeed = 23`, así los círculos de hoy siguen siendo un prefijo exacto. Cubren una caja fija alrededor de `tile(parkedUV)`: 24 px a cada lado en `x` y de 12 px abajo a 12 + 32 px arriba en `y`. La huella de 0,5 × 1 tile ocupa la misma caja de 48 × 24 px en pantalla en cualquiera de los dos ejes, así que sirve para las dos vistas, con y sin espejo; los 32 px son el alto del punto más alto de la caja levantada a 18° (≈ 31,7 px), con margen. La caja se reparte en una grilla de celdas de a lo sumo 24 × 46 px con un círculo en el centro de cada una (`_rowPuffs`, mismo jitter y mismos tonos barajados que el resto): el punto más lejano queda a hypot(12 + 3, 23 + 2) = 29,2 px, bajo el radio mínimo del pico (30). Hoy da 2 columnas × 2 filas: 4 círculos más.
- 2026-12-21 — `fading` usa los mismos puffs que el pico (los de `_cloudPuffs` con la ruta), así cantidad, orden y tonos coinciden; `DustCloudComponent` los arma una vez con su `route` (`@visibleForTesting`). `ConstructionSequence` calcula `hasTruck` desde el primer frame (la misma condición que crea el camión) y pasa `route: hasTruck ? route : null`. Se borró `truckParkedUV` de `truck_component.dart`.
- 2026-12-21 — Tests: en `dust_cloud_component_test.dart`, `circlesOf` gana `route`, `mountDust` gana `plot` y `route`, y se agregan `parkingPlots` (los siete lugares), `alongV` y `truckZone` (un `TruckComponent` montado tras `apply(1, 0)` y `apply(1, 18)`, las esquinas de los bounds de cuerpo y caja pasadas por `absolutePositionOf`, como en T34, menos el centro del rombo; grilla cada 8 px más las 4 esquinas). Nuevos: el pico tapa al camión en los siete lugares × todos los pares × `s` 0 / 0,5 / 1; prefijo exacto con `route: null` y `fading` con la cantidad, el orden y los tonos del pico; `rising` sin camión vacío; el componente sobre `Plot(12, 3)` con ruta (rising y pico). El test `rising` de T19 se reescribió contra la ruta. Desvío: el test de paleta de T19 montaba el polvo sin ruta y su `rising` habría quedado vacío (`isNotEmpty` fallaba); se monta con `route: truckRouteFor(Plot(7, 7))`, sin cambiar expectativas. En `construction_sequence_test.dart`, un test de escena: avance sobre `Plot(12, 3)` con `dust.route == sequence.route`, y corrección sobre `Plot(7, 7)` y avance `reduced` con `dust.route == null`.
- 2026-12-21 — Rojo: primero no compiló (sin `route` en `dustCircles` ni en `DustCloudComponent`); con un stub que solo aceptaba y guardaba `route` fallaron 5 tests: el de las ruedas (el bucle corta en el primer lugar que falla, `Plot(14, 0)`: costado a 2,80 tiles en vez de ≤ 0,5, porque el polvo seguía en `(2,3; 0,55)`; en `Plot(12, 3)` el costado da ≈ −1,75), el del pico sobre el camión (ya en `Plot(7, 7)` la nube de hoy deja puntos del camión sin tapar), el del prefijo (sin círculos de más), `rising` sin camión vacío y la escena (`dust.route` null en `Plot(12, 3)`).
- 2026-12-21 — Mutaciones probadas, una por vez, todas detectadas y restauradas: el eje de las ruedas ignora el borde (1 test: ruedas); costado `−0,3` (1: ruedas); sin círculos del camión (2: pico sobre el camión y prefijo); círculos del camión antes que la nube (1: prefijo); caja sin los 32 px de alto (1: pico sobre el camión); ruedas sin camión con la ruta de `Plot(7, 7)` (1: `rising` sin camión); `fading` sin la ruta (1: prefijo / `fading`); el componente arma la nube sin ruta (1: componente sobre `Plot(12, 3)`); la secuencia pasa siempre la ruta (1: escena); la secuencia nunca la pasa (1: escena).
- 2026-12-21 — Revisión visual (render descartable con los componentes reales, borrado después): `Plot(7, 7)`, `Plot(12, 3)`, `Plot(14, 14)` y `Plot(3, 10)` con el edificio en `lowerFloors`, el camión estacionado con la caja a 18° y el pico a `s = 0` (círculos más chicos): el camión queda tapado entero en los cuatro, también con la opacidad real 0,94.

**Outcome:**

Hecha. `dustCircles(..., {TruckRoute? route})` y `DustCloudComponent({..., TruckRoute? route})`: con ruta, el polvo de las ruedas nace en el costado visible del camión estacionado en `route.parkedUV` (`+u` en noreste y suroeste, `+v` en noroeste y sureste; en `Plot(7, 7)` igual que antes) y el pico (y `fading`) suma, después de la nube de hoy y con semilla propia, 4 círculos sobre la caja del camión estacionado (las dos vistas, el espejo y la caja de 0° a 18°); sin ruta (corrección y `reduced`) `rising` es vacío y la nube no cambia. `ConstructionSequence` pasa la ruta solo cuando hay camión. Se borró `truckParkedUV`; `rg "truckParkedUV" lib test` no encuentra nada. `flutter analyze` sin issues; 752 tests pasan.
