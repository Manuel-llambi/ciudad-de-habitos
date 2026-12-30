# Tareas — Obreros que caminan

**Estado:** Aprobado (2026-12-29)
**Fecha:** 2026-12-29
**Requisitos:** ./requirements.md
**Diseño:** ./design.md

## Resumen de tareas

Cada tarea es un ciclo TDD (test que falla → implementación → test que pasa). Verificación de cada tarea: `flutter analyze && flutter test`. Los tests viven en `test/`, espejando `lib/` (`test/game/building/workers/`, `test/game/building/`, `test/game/plot/`).

Estado del código al planificar (2026-12-29, rama `feat/walking-workers`): no hay nada de esta feature. Existe `lib/game/building/workers_component.dart` con `stageHasWorkers`, `WorkerPose { a, b }`, `workerPoseAt`, `workerFeet`, `paintWorker(canvas, feet, pose)` y `WorkersComponent` (reloj propio, `reduceMotion`), probado en `test/game/building/workers_component_test.dart`. `BuildingComponent` (`lib/game/building/building_component.dart`) agrega y quita `WorkersComponent` (prioridad 1) y `CraneComponent` (prioridad −1) en `showStage`, reenvía `reduceMotion` y `setBounce` escala solo `StagePictureComponent`. `HabitSiteComponent` ya publica `reduceMotion` en vivo y llama a `showStage`; `ConstructionSequence` llama a `setBounce(frame.bounceX, frame.bounceY)`. `SceneColors` (`lib/game/terrain/scene_colors.dart`) ya tiene los tonos del obrero (`workerHelmet*`, `workerVestShadow`, `workerSkin*`, `workerPants*`, `workerInk`), `contactShadow`, `cream`, `fenceShadow`, `soilDark`, `steel`, `steelShadow` y `yellow`; faltan los alias nuevos de design.md. `stage_shapes.dart` tiene `slabThickness = 4` y `floorHeight = 16`. Los tests de dibujo usan `SpyCanvas` (`test/game/building/stages/spy_canvas.dart`).

Los cambios de contexto de design.md ("Cambios de contexto previos": `design-system.md`, `spec.md`, `decisions.md`) ya están hechos (commit a22567f); no hace falta tarea de contexto antes del código. Los alias de `SceneColors` son código y van en T11. Al cerrar la feature queda solo la fila de §8 de `context/spec.md` y `progress.md` (T23).

Mientras exista `workers_component.dart` (hasta T19) hay dos `WorkerPose` y dos `paintWorker` en librerías distintas; ningún archivo importa las dos hasta T19, que borra la vieja.

Algunas tareas de integración (T15, T22) y algunos criterios de guarda (5.2, `dt` grande y 6.4 de T20) prueban comportamiento que sale de piezas hechas antes y pueden quedar en verde apenas se escribe el test. En ese caso se prueba el test con una mutación revertida y se anota en el Decision log, como en `docs/specs/2026-12-28-dev-tools/tasks.md`.

En los tests de escena nunca se usa `pumpAndSettle`: Flame pide frames sin parar. Se avanza con `game.update(dt)` / `tester.pump()`.

| ID | Tarea | Requisitos | Estado |
|----|-------|------------|--------|
| T1 | `worker_timeline.dart`: tipos, `WorkerFrame` y etapas con obreros y alto de arriba | 1.1, 1.2, 4.1, 4.2, 5.6 (soporte: qué etapas y a qué alto; la escena se prueba en T16, T19, T21) | [x] Hecho |
| T2 | Obrero A: posición en el recorrido, paradas y bucle | 1.3, 1.4, 1.5, 2.1 | [x] Hecho |
| T3 | Obrero A: mirada y capa | 1.8, 2.4, 3.1, 3.2, 3.3 | [x] Hecho |
| T4 | Obrero A: rebote al caminar | 1.9 | [x] Hecho |
| T5 | Golpes de martillo en las paradas | 2.2, 1.9 (brazo abajo) | [x] Hecho |
| T6 | Chispa y `sparkleLook` | 2.3 | [x] Hecho |
| T7 | Obrero B: media vuelta de atraso | 1.6, 1.7, 2.5 | [x] Hecho |
| T8 | Obrero de arriba 1 | 4.3, 4.5 | [x] Hecho |
| T9 | Obrero de arriba 2 | 4.4, 4.5 | [x] Hecho |
| T10 | `workerStillFrame`: cuadros fijos con reducir movimiento | 6.1, 6.2, 6.3 | [x] Hecho |
| T11 | Alias de `SceneColors` y `paintWorker` con el brazo abajo | 7.1, 7.2, 1.9, 6.2 | [x] Hecho |
| T12 | `paintWorker` con el brazo arriba y el martillo | 7.1, 2.2 (soporte) | [x] Hecho |
| T13 | `paintWorker`: espejo y rebote | 7.3, 1.9 | [x] Hecho |
| T14 | `paintSparkle` | 2.3, 7.1 (color) | [x] Hecho |
| T15 | Encuadre: los obreros entran en 136 px de alto y ±92 de ancho | 4.1, 7.2 (soporte; encuadre de `design-system.md`) | [x] Hecho |
| T16 | `WorkerLayerComponent`: qué obreros dibuja cada capa | 1.1, 1.2, 3.1, 3.2, 3.3, 4.1, 4.2, 4.5, 6.1–6.3 (soporte) | [x] Hecho |
| T17 | `WorkerLayerComponent`: dónde y cómo dibuja cada obrero | 1.8, 1.9, 2.3, 4.1, 7.3 (en escena) | [x] Hecho |
| T18 | `WorkerLayerComponent`: figuras grabadas una vez y liberadas | 8.1 (soporte), 1.9, 7.3 (en escena, con figuras grabadas) | [x] Hecho |
| T19 | `BuildingComponent`: las dos capas reemplazan a `WorkersComponent` | 1.1, 1.2, 3.1, 3.2, 4.1, 4.2, 6.4 | [x] Hecho |
| T20 | `BuildingComponent`: reloj de los obreros | 1.7, 5.2, 5.5, 6.4 (reloj) | [x] Hecho |
| T21 | `BuildingComponent`: obreros de arriba en los cambios de etapa y con el rebote | 5.3, 5.4, 5.5, 5.6, 5.1 (soporte: rebote) | [x] Hecho |
| T22 | `HabitSiteComponent`: los obreros siguen durante las secuencias de obra | 5.1, 5.2, 5.3, 5.4 (de punta a punta) | [x] Hecho |
| T23 | Verificación en el A55 y cierre de la feature | 1.2, 1.3 (pregunta abierta), 1.7–1.9, 2.1–2.4, 3.1–3.3, 4.1, 4.3–4.5, 5.1–5.6, 6.1–6.4, 7.1, 7.2, 8.1 (manual) | [x] Hecho |

### Cobertura de requisitos

| Criterio | Tareas |
|----------|--------|
| 1.1 | T1, T16, T19 |
| 1.2 | T1, T16, T19, T20, T23 |
| 1.3 | T2, T23 |
| 1.4 | T2 |
| 1.5 | T2, T7 |
| 1.6 | T7 |
| 1.7 | T7, T20, T23 |
| 1.8 | T3, T17, T23 |
| 1.9 | T4, T5, T11, T13, T17, T18, T23 |
| 2.1 | T2, T23 |
| 2.2 | T5, T12, T23 |
| 2.3 | T6, T14, T17, T23 |
| 2.4 | T3, T23 |
| 2.5 | T7 |
| 3.1 | T3, T16, T19, T23 |
| 3.2 | T3, T16, T19, T23 |
| 3.3 | T3, T16, T23 |
| 4.1 | T1, T15, T16, T17, T19, T23 |
| 4.2 | T1, T16, T19 |
| 4.3 | T8, T23 |
| 4.4 | T9, T23 |
| 4.5 | T8, T9, T16, T23 |
| 5.1 | T21, T22, T23 |
| 5.2 | T20, T22, T23 |
| 5.3 | T21, T22, T23 |
| 5.4 | T21, T22, T23 |
| 5.5 | T20, T21, T23 |
| 5.6 | T1, T21, T23 |
| 6.1 | T10, T16, T23 |
| 6.2 | T10, T11, T23 |
| 6.3 | T10, T16, T23 |
| 6.4 | T19, T20, T23 |
| 7.1 | T11, T12, T14, T23 |
| 7.2 | T11, T15, T23 |
| 7.3 | T13, T17, T18 |
| 8.1 | T18, T23 |

## T1 — `worker_timeline.dart`: tipos, `WorkerFrame` y etapas con obreros y alto de arriba

**Requisitos:** 1.1, 1.2, 4.1, 4.2, 5.6 (soporte: qué etapas muestran obreros y a qué alto se paran los de arriba; que la escena los muestre se prueba en T16, T19 y T21)
**Depende de:** ninguno

**Descripción:**

Crear la carpeta `lib/game/building/workers/` y en ella `worker_timeline.dart` (Dart puro: solo `dart:ui` para `Offset`, `../../../domain/building_stage.dart` y `../stages/stage_shapes.dart` para `slabThickness` y `floorHeight`; sin `package:flame` ni `package:flutter`, como `truck_route.dart`) con lo de design.md ("Partitura"): `WorkerId { groundA, groundB, roof1, roof2 }`, `WorkerPose { walk, hammerUp, hammerDown }`, `WorkerFacing { left, right }`, `WorkerLayer { back, front }`, `WorkerFrame` (campos `position`, `facing`, `pose`, `bob`, `layer`, `sparkle`; `==`, `hashCode` y `toString` como `SequenceFrame` en `sequence_timeline.dart`), las constantes `workerLoopSeconds = 14.84`, `groundBOffsetSeconds = 7.42`, `roof1CycleSeconds = 7.42`, y las funciones `stageHasGroundWorkers`, `stageHasRoofWorkers` y `roofWorkerHeight` (tabla "Alto donde se paran": 56 / 88 / 84, calculados con `slabThickness` y `floorHeight`, no escritos a mano). `workerFrameAt`, `workerStillFrame` y `sparkleLook` no van acá (T2, T10, T6).

El `WorkerPose` nuevo convive con el viejo de `workers_component.dart` hasta T19: el test nuevo importa solo `worker_timeline.dart`.

Tests en `test/game/building/workers/worker_timeline_test.dart` (carpeta nueva), recorriendo `BuildingStage.values` y `null`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 / 1.2 (soporte) — `stageHasGroundWorkers` es `true` de `plotMarked` a `roofAndGlass` (los 7) y `false` en `inaugurated` y `null`.
- 4.1 / 4.2 (soporte) — `stageHasRoofWorkers` es `true` solo en `lowerFloors`, `upperFloors` y `roofAndGlass`, y `false` en los otros cinco estados y `null`.
- 4.1 / 5.6 (soporte) — `roofWorkerHeight` da 56 (`lowerFloors`), 88 (`upperFloors`), 84 (`roofAndGlass`) y `null` en el resto y en `null`; el test compara también contra `slabThickness + 3·floorHeight + slabThickness`, `slabThickness + 5·floorHeight + slabThickness` y `slabThickness + 5·floorHeight`. Para todo estado, `roofWorkerHeight(stage) != null` si y solo si `stageHasRoofWorkers(stage)`.
- Constantes (las usan T2, T7 y T8, que prueban 1.5, 1.6 y 4.3) — `workerLoopSeconds == 14.84`, `groundBOffsetSeconds == workerLoopSeconds / 2` (media vuelta) y `roof1CycleSeconds * 2 == workerLoopSeconds` (dos ciclos del obrero 1 por bucle).
- `WorkerFrame` con los mismos seis campos es `==` y tiene el mismo `hashCode`; cambiando cualquiera de los seis (uno por vez, incluido `sparkle` de `null` a un número) deja de ser `==`.
- Pureza — el test lee el fuente (`File('lib/game/building/workers/worker_timeline.dart')`) y comprueba que no contiene `package:flame` ni `package:flutter`, como el test "value equality and pure Dart" de `test/game/building/truck_route_test.dart`.

**Estado:** [x] Hecho

**Decision log:**

- `stageHasRoofWorkers(stage)` se define como `roofWorkerHeight(stage) != null`: así la equivalencia "alto no nulo si y solo si hay obreros de arriba" se cumple por construcción y la tabla de estados vive en un solo `switch` (`roofWorkerHeight`). El test igual recorre los 8 estados y `null` contra el conjunto esperado.
- `roofWorkerHeight` devuelve las fórmulas de design.md con `slabThickness` y `floorHeight` (sin números escritos a mano); `stageHasGroundWorkers` es `stage != null && stage != inaugurated`.
- El test de igualdad arma un `WorkerFrame` base y una copia por campo cambiado (seis variantes, incluida `sparkle` de `null` a 0,5); además comprueba que `toString` nombra la clase.
- Rojo: el test falló al compilar porque `worker_timeline.dart` no existía (motivo correcto). En Windows, `flutter test` queda colgado tras un error de compilación; se corre con `timeout`.
- Mutaciones revertidas: (1) sacar `sparkle` del `==` hace fallar "WorkerFrame value equality on its six fields"; (2) sumar una losa al alto de `roofAndGlass` (88 en vez de 84) hace fallar "roof worker height from the slab and floor sizes". Las dos se revirtieron y el test volvió a verde.

**Outcome:**

- `lib/game/building/workers/worker_timeline.dart` (nuevo, Dart puro: `dart:ui`, `building_stage.dart` y `stage_shapes.dart`): `WorkerId`, `WorkerPose`, `WorkerFacing`, `WorkerLayer`, `WorkerFrame` (con `==`, `hashCode` y `toString`), `workerLoopSeconds`, `groundBOffsetSeconds`, `roof1CycleSeconds`, `stageHasGroundWorkers`, `stageHasRoofWorkers` y `roofWorkerHeight`.
- `test/game/building/workers/worker_timeline_test.dart` (nuevo): 6 tests.
- `flutter analyze` sin problemas; `flutter test` con 973 tests en verde.

## T2 — Obrero A: posición en el recorrido, paradas y bucle

**Requisitos:** 1.3, 1.4, 1.5, 2.1
**Depende de:** T1

**Descripción:**

`workerFrameAt(WorkerId.groundA, seconds)` devuelve la `position` del obrero A según la tabla de tramos de design.md ("Recorrido del suelo"): rombo con vértices (0; −41,6), (83,2; 0), (0; 41,6), (−83,2; 0); 36 px/s; paradas de 1,5 s en P1 (mitad del costado trasero derecho), P2 (55 % del delantero derecho) y P3 (45 % del trasero izquierdo); espera en la esquina de arriba de 14,836 a 14,84 s. Los bordes de los tramos se calculan desde `L = 41,6·√5`, 36 px/s y las fracciones 0,5 / 0,55 / 0,45 (no se copian redondeados). Interpolación lineal; intervalos cerrados a la izquierda y abiertos a la derecha. Acepta cualquier `seconds ≥ 0` (envuelve con `% workerLoopSeconds`).

En esta tarea los demás campos quedan fijos (`facing: right`, `pose: walk`, `bob: 0`, `layer: back`, `sparkle: null`); los completan T3–T6. Los tests de T2 miran **solo `position`**: no fijan esos valores provisorios (si no, T3–T6 tendrían que romperlos). Los otros `WorkerId` todavía no se piden (pueden lanzar `UnimplementedError`).

Números y márgenes de los tests:

- Los bordes de tramo calculados (de `L`, 36 px/s y 0,5 / 0,55 / 0,45) son 1,29195 · 2,79195 · 4,08390 · 5,50505 · 7,00505 · 8,16780 · 10,75170 · 11,91446 · 13,41446 · 14,83560 s. Los valores de 3 decimales de design.md (1,292, 5,505, 14,836…) son redondeos y pueden caer hasta 0,5 ms del otro lado del borde, así que **los tests no usan los redondeados como bordes exactos**: calculan los bordes igual que el código (o los toman de constantes que expone `worker_timeline.dart`, `@visibleForTesting` si hace falta) y prueban 1 ms antes y 1 ms después. Los tiempos con "≈" en los criterios son solo orientativos.
- Toda comparación de posiciones usa `closeTo` (1e-6 px) en `dx` y `dy` por separado, nunca `==` de `Offset` ni de `WorkerFrame`: `t + 14,84` envuelto con `%` no da exactamente el mismo `double` (nota de T1; lo mismo vale después para `bob` y `sparkle` en T4–T9).
- Las muestras del bucle se generan como `k / 100` (k = 0…1483), no sumando 0,01 repetidamente.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.3 — en t = 0 A está en (0; −41,6); pasa por (83,2; 0) en el borde calculado ≈ 4,084 s, por (0; 41,6) en ≈ 8,168 s y por (−83,2; 0) en ≈ 10,752 s, en ese orden; muestras de todo el bucle caen sobre el borde del rombo (|x|/83,2 + |y|/41,6 = 1, con `closeTo`).
- 1.4 — entre dos instantes del mismo tramo de caminata, distancia / tiempo = 36 px/s (±1e-6, en cada uno de los 7 tramos, con los dos instantes a más de 1 ms de los bordes).
- 1.5 — la posición en `t` y en `t + 14,84` coincide campo a campo con `closeTo` (muestras de todo el bucle, y también `t + 3·14,84`); desde el final del tramo 7 (≈ 14,8356 s) hasta 14,84 s queda en (0; −41,6) (se prueba en 14,837 y 14,8399).
- 2.1 — la posición no cambia entre 1 ms después del inicio y 1 ms antes del fin de cada parada: P1 (≈ 1,292–2,792 s) en (41,6; −20,8), P2 (≈ 5,505–7,005 s) en (37,44; 22,88) y P3 (≈ 11,914–13,414 s) en (−45,76; −18,72); 1 ms antes del inicio y 1 ms después del fin de cada parada la posición es distinta de la de la parada (se está moviendo). Fuera de las tres paradas y de la espera final, la posición en `t` y en `t + 1 ms` siempre difiere; en el costado delantero izquierdo (de (0; 41,6) a (−83,2; 0)) nunca se detiene.

**Estado:** [x] Hecho

**Decision log:**

- El recorrido se arma una sola vez en una lista privada de tramos (`_Leg`: inicio, duración, desde, hasta; en las paradas desde = hasta). Las paradas P1, P2 y P3 salen de `Offset.lerp` sobre los vértices con 0,5 / 0,55 / 0,45, y la duración de cada caminata es largo / 36 px/s; ningún segundo se escribe a mano. Pasado el último tramo, la posición queda en la esquina de arriba (espera hasta 14,84 s).
- No se exponen constantes de bordes: el test calcula sus propios bordes desde `L = 41,6·√5`, 36 px/s y las fracciones, de forma independiente del código, y además comprueba que coinciden con los valores planificados (1,29195 … 14,83560 s, ±1e-4).
- `workerFrameAt` lanza `UnimplementedError` para `groundB`, `roof1` y `roof2` (T7–T9). Los campos `facing`, `pose`, `bob`, `layer` y `sparkle` quedan provisorios y los tests no los miran.
- Rojo: el test falló al compilar porque `workerFrameAt` no existía (motivo correcto).
- Mutaciones revertidas: (1) velocidad 37 en vez de 36 hace fallar 1.3, 1.4, 1.5 y 2.1; (2) P2 al 50 % en vez del 55 % hace fallar 2.1; (3) sacar el `% workerLoopSeconds` hace fallar 1.5. Las tres se revirtieron y el test volvió a verde.

**Outcome:**

- `lib/game/building/workers/worker_timeline.dart`: `workerFrameAt` (solo `groundA`) con el recorrido del suelo, las tres paradas y el bucle.
- `test/game/building/workers/worker_timeline_test.dart`: 5 tests nuevos (bordes calculados, 1.3, 1.4, 1.5, 2.1); 11 en total en el archivo.
- `flutter analyze` sin problemas; `flutter test` con 978 tests en verde. Por falta de memoria en la máquina (el compilador de Dart se quedó sin memoria y hubo caídas del JIT), la suite se corrió en tres partes con `--concurrency=1` (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 556; `test/ui`: 339).

## T3 — Obrero A: mirada y capa

**Requisitos:** 1.8, 2.4, 3.1, 3.2, 3.3
**Depende de:** T2

**Descripción:**

Completar `facing` y `layer` del obrero A con las columnas "Mira a" y "Capa" de la tabla de tramos de design.md: al caminar mira hacia donde avanza en x (tramos 1, 2, 6, 7 a la derecha; 3, 4, 5 a la izquierda); en P1 y P2 mira a la izquierda (al edificio), en P3 a la derecha; en la espera de la esquina de arriba (de ≈ 14,8356 a 14,84 s) a la derecha. `layer = front` si `t ∈ [esquina derecha; esquina izquierda)` (bordes calculados 4,08390 y 10,75170 s), `back` en el resto. Mismos bordes calculados que T2 (o sus constantes); `pose`, `bob` y `sparkle` siguen provisorios y los tests de T3 no los miran.

Reglas de los tests (las de T2): bordes calculados, nunca los redondeos de 3 decimales de design.md; cada borde se prueba 1 ms antes y 1 ms después; posiciones con `closeTo` (1e-6 px) en `dx` y `dy`, nunca `==` de `Offset` ni de `WorkerFrame`; muestras del bucle como `k / 100` (k = 0…1483).

**Criterios de aceptación (trazados desde requirements.md):**

- 1.8 — en cada uno de los 7 tramos de caminata, para muestras `k / 100` a más de 1 ms de los bordes del tramo, el signo de `x(t + 1 ms) − x(t)` coincide con `facing` (derecha ⇔ x crece). En la espera de la esquina de arriba (14,837 y 14,8399 s) `facing == right`.
- 1.8 / 2.4 (bordes) — en cada uno de los 10 bordes calculados, 1 ms antes y 1 ms después `facing` es el de la fila de la tabla de cada lado (por ejemplo, P1: derecha → izquierda al empezar e izquierda → derecha al terminar; esquina derecha: derecha → izquierda; esquina izquierda: izquierda → derecha).
- 2.4 — en P1, P2 y P3 (1 ms después del inicio, en la mitad y 1 ms antes del fin) el edificio (x = 0) queda del lado al que mira: `facing == left` si la posición tiene `dx > 0` (P1, P2) y `facing == right` si `dx < 0` (P3).
- 3.1 / 3.2 — para todas las muestras `k / 100` del bucle, `layer == front` si y solo si `t ∈ [4,08390; 10,75170)` (bordes calculados): `front` en los tramos 3, P2, 4 y 5; `back` en 6, P3, 7, la espera, 1, P1 y 2.
- 3.3 — 1 ms antes de la esquina derecha `back` y 1 ms después `front`; 1 ms antes de la esquina izquierda `front` y 1 ms después `back`; lo mismo sumando 14,84 y 3·14,84 al tiempo (envuelto). Que el obrero no aparezca en las dos capas a la vez lo prueba T16 en la escena.
- Cuadros clave de design.md (solo tiempos del HTML): 0,6 s camina mirando a la derecha, `back`; 5,9 s detenido en P2 (37,44; 22,88) mirando a la izquierda, `front`; borde calculado de inicio de P3 (11,91446 s) + 1 ms, detenido en P3 (−45,76; −18,72) mirando a la derecha, `back`; 14,3 s camina hacia la esquina de arriba mirando a la derecha, `back`.

**Estado:** [x] Hecho

**Decision log:**

- Cada tramo de `_Leg` guarda también su `facing` y su `layer`. La mirada no se escribe a mano: al caminar sale del signo de `to.dx − from.dx`, y en una parada mira hacia x = 0 (`left` si `dx > 0`, `right` si no). La capa se indica al armar el recorrido (`front` en los tramos 3, P2, 4 y 5; `back` en el resto), así el cambio cae en el borde calculado de cada esquina y cada instante tiene una sola capa. En la espera de la esquina de arriba quedan los valores por defecto: `right` y `back`.
- Los tests reutilizan los bordes calculados de forma independiente (`_edges`, `_walks`, `_stops`) y agregan una tabla de mirada a cada lado de los 10 bordes tomada de design.md, y `_inFront` para la capa (envuelta con `% workerLoopSeconds`). `pose`, `bob` y `sparkle` siguen provisorios y no se miran.
- Rojo: 6 tests nuevos fallaron porque `facing` y `layer` seguían fijos en `right` y `back` (motivo correcto).
- Mutaciones revertidas: (1) tramo 6 en `front` hace fallar 3.1/3.2 y 3.3; (2) todas las paradas mirando a la izquierda hace fallar 2.4, los bordes y los cuadros clave; (3) la espera de la esquina de arriba mirando a la izquierda hace fallar 1.8 y los bordes. Las tres se revirtieron y el test volvió a verde.

**Outcome:**

- `lib/game/building/workers/worker_timeline.dart`: `facing` y `layer` del obrero A según la tabla de tramos.
- `test/game/building/workers/worker_timeline_test.dart`: 6 tests nuevos (1.8, bordes 1.8/2.4, 2.4, 3.1/3.2, 3.3 y cuadros clave); 17 en total en el archivo.
- `flutter analyze` sin problemas; `flutter test` con 984 tests en verde, corrido en tres partes con `--concurrency=1` por falta de memoria (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 562; `test/ui`: 339).

## T4 — Obrero A: rebote al caminar

**Requisitos:** 1.9
**Depende de:** T3

**Descripción:**

Completar `bob` del obrero A con la onda triangular de design.md ("Rebote"): en cada tramo de caminata de duración `d` (entre los bordes calculados de T2) con `n` medios rebotes (columna "Medios rebotes", tramos 1 a 7: 7, 7, 8, 6, 15, 6, 8), `h = d / n`; con `τ` = segundos desde el inicio del tramo y `j = ⌊τ / h⌋`, `tri` sube linealmente de 0 a 1 en los medios pares (`j` par) y baja de 1 a 0 en los impares; `bob = −1,6 · tri`. `bob = 0` en P1, P2, P3 y en la espera de la esquina de arriba (de 14,83560 a 14,84 s). `facing`, `layer` y `position` no cambian; `pose` y `sparkle` siguen provisorios y los tests de T4 no los miran (las paradas se ubican por los bordes calculados, no por `pose`).

Como en la referencia (`gbob`), los tramos con `n` impar (1, 2 y 5) terminan arriba, en −1,6, y el `bob` salta a 0 en el borde siguiente (P1, esquina derecha y esquina izquierda); los de `n` par (3, 4, 6 y 7) terminan en 0. Todos empiezan en 0.

Reglas de los tests (las de T2): bordes calculados (1,29195 · 2,79195 · 4,08390 · 5,50505 · 7,00505 · 8,16780 · 10,75170 · 11,91446 · 13,41446 · 14,83560 s), nunca los redondeos de 3 decimales de design.md; cada borde se prueba 1 ms antes y 1 ms después; `bob` siempre con `closeTo`, nunca `==` de `WorkerFrame`; muestras como `k / 1000` o `k / 100`, nunca sumas acumuladas.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.9 (amplitud) — para todas las muestras `k / 1000` del bucle (k = 0…14839), `bob ∈ [−1,6; 0]` (con margen 1e-9).
- 1.9 (forma) — en cada uno de los 7 tramos, en `t = inicio + j·h` para `j = 1…n − 1` (con `h` calculado desde los bordes), `bob` es −1,6 si `j` es impar y 0 si es par (`closeTo`, 1e-6); en `t = inicio + (j + 0,5)·h` para `j = 0…n − 1`, `bob` es −0,8 (`closeTo`, 1e-6: la onda es lineal en cada medio).
- 1.9 (cantidad de rebotes) — en cada tramo, con muestras `k / 1000` estrictamente dentro del tramo (a más de 1 ms de sus bordes), la cantidad de cambios de sentido de `bob` (de bajar a subir o al revés, ignorando diferencias nulas) es exactamente `n − 1`.
- 1.9 (bordes) — 1 ms después del inicio de cada tramo, `bob ∈ (−1,6 · 0,001 / h − 1e-9; 0]`, es decir, arranca en 0; 1 ms antes del fin, `bob` está a menos de `1,6 · 0,001 / h + 1e-9` de −1,6 en los tramos 1, 2 y 5 y de 0 en los tramos 3, 4, 6 y 7.
- Quieto (invariante de `WorkerFrame`: `bob == 0` si el obrero no se mueve) — `bob` es 0 (`closeTo`, 1e-12) con muestras `k / 1000` dentro de P1, P2 y P3 a más de 1 ms de sus bordes, 1 ms después de cada inicio y 1 ms antes de cada fin de parada, y en la espera de la esquina de arriba en 14,837 y 14,8399 s.

**Estado:** [x] Hecho

**Decision log:**

- La onda vive en una función privada reutilizable, `_bob(tau, duration, halfBobs)`, que recibe los segundos desde el inicio del tramo, la duración y la cantidad de medios rebotes; T8 puede usarla con su propia `d = 1,9` y `n = 11`. La amplitud es la constante privada `_bobHeight = 1,6`.
- Cada `_Leg` guarda también `halfBobs` (7, 7, 8, 6, 15, 6, 8 en los tramos 1 a 7, de la tabla de design.md; 0 en las paradas). `_groundFrame` calcula el `bob` solo si el tramo tiene medios rebotes; en las paradas y en la espera de la esquina de arriba queda en 0. La duración del tramo es la misma de T2, así `h = d / n` sale de los bordes calculados.
- Los tests usan una tabla propia `_halfBobs` y los bordes calculados de forma independiente (`_walks`, `_stops`); las muestras son `k / 1000`. El conteo de rebotes cuenta cambios de signo de la diferencia entre muestras consecutivas, ignorando diferencias nulas.
- Rojo: 3 tests nuevos (forma, cantidad de rebotes y bordes) fallaron porque `bob` seguía fijo en 0 (motivo correcto). Los de amplitud y de quieto pasaban desde el inicio, porque 0 cumple los dos.
- Mutaciones revertidas: (1) `bob` positivo (`+1,6 · tri`) hace fallar amplitud, forma y bordes; (2) paradas con 8 medios rebotes en vez de 0 hace fallar "quieto"; (3) tramo 5 con 14 medios rebotes en vez de 15 hace fallar forma, cantidad de rebotes y bordes. Las tres se revirtieron y el test volvió a verde.

**Outcome:**

- `lib/game/building/workers/worker_timeline.dart`: `bob` del obrero A con la onda triangular (`_bob`) y los medios rebotes de cada tramo.
- `test/game/building/workers/worker_timeline_test.dart`: 5 tests nuevos (amplitud, forma, cantidad de rebotes, bordes y quieto); 22 en total en el archivo.
- `flutter analyze` sin problemas; `flutter test` con 989 tests en verde, corrido en tres partes con `--concurrency=1` por falta de memoria (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 567; `test/ui`: 339).

## T5 — Golpes de martillo en las paradas

**Requisitos:** 2.2, 1.9 (brazo abajo al caminar)
**Depende de:** T4

**Descripción:**

Completar `pose` del obrero A con los golpes de design.md ("Martillo y chispa"; en la referencia, `gpa`/`gpb`), en una función privada que recibe `τ` = segundos desde el inicio de la parada (`0 ≤ τ < 1,5`) para que la reusen los obreros de arriba (T8 con `s = 0` y `3,4` sobre `c`; T9 con `0,90` y `9,02`) y la extienda la chispa (T6): `[0; 0,1)` `hammerDown`; para `k = 0, 1, 2`, `[0,1 + 0,45k; 0,3 + 0,45k)` `hammerUp` y desde `0,3 + 0,45k` `hammerDown` (el último sigue hasta 1,5). Las paradas del obrero A empiezan en los bordes calculados de T2 (`s` = 1,29195 en P1, 5,50505 en P2 y 11,91446 en P3) y terminan en `s + 1,5` (2,79195 · 7,00505 · 13,41446). Al caminar y en la espera de la esquina de arriba (de 14,83560 a 14,84 s), `walk`. `position`, `facing`, `layer` y `bob` no cambian; `sparkle` sigue provisorio y los tests de T5 no lo miran.

Reglas de los tests (las de T2–T4): bordes de parada calculados, nunca los redondeos de 3 decimales de design.md (1,292, 5,505, 11,914…); los cambios de pose dentro de la parada están en `s + 0,1`, `s + 0,3`, `s + 0,55`, `s + 0,75`, `s + 1,0` y `s + 1,2`, calculados con `s` igual que el código, y se prueban 1 ms antes y 1 ms después; posiciones y `bob` con `closeTo`, nunca `==` de `WorkerFrame` ni de `Offset`; muestras `k / 1000` (k = 0…14839), nunca sumas acumuladas. Como en T4, en el inicio de P1 el `bob` salta de −1,6 a 0 justo en `s`: el invariante de abajo se cumple porque `pose` cambia a `hammerDown` en el mismo borde; por eso se prueba también en `t = s` exacto y a ±1e-9 s, donde solo se exige la implicación (si `pose != walk` entonces `bob` es 0), sin fijar de qué lado cae el `double`.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.2 (golpes) — en cada una de las tres paradas, 1 ms antes y 1 ms después de cada cambio la pose es la de la tabla de cada lado: `hammerDown` → `hammerUp` en `s + 0,1`, `s + 0,55` y `s + 1,0`; `hammerUp` → `hammerDown` en `s + 0,3`, `s + 0,75` y `s + 1,2`. Así cada brazo arriba dura 0,2 s, cada brazo abajo entre golpes 0,25 s y la parada empieza con 0,1 s de `hammerDown` y termina con 0,3 s de `hammerDown`.
- 2.2 (cantidad) — con las muestras `k / 1000` dentro de cada parada (`s ≤ t < s + 1,5`), la pose nunca es `walk` y hay exactamente 3 tramos seguidos de `hammerUp` (ni 2 ni 4).
- 2.2 (no se mueve) — en toda muestra `k / 1000` del bucle con `pose != walk`, la posición es la de la parada en la que cae (P1 (41,6; −20,8), P2 (37,44; 22,88) o P3 (−45,76; −18,72), `closeTo` 1e-6 en `dx` y `dy`).
- 2.2 / 1.9 (bordes de parada) — 1 ms antes del inicio de cada parada `walk` y 1 ms después `hammerDown`; 1 ms antes del fin `hammerDown` y 1 ms después `walk`; lo mismo sumando 14,84 y 3·14,84 al tiempo (envuelto).
- 1.9 (brazo abajo al caminar) — en todas las muestras `k / 1000` fuera de las tres paradas la pose es `walk`, también en la espera de la esquina de arriba (14,837 y 14,8399 s); `hammerUp` nunca aparece fuera de una parada. Que `walk` se dibuje sin martillo lo prueba T11.
- Invariante de `WorkerFrame` — en todas las muestras `k / 1000` del bucle, en los cambios de pose ±1 ms y en `t = s`, `s ± 1e-9` de cada parada: si `pose != walk`, `bob` es 0 (`closeTo`, 1e-12).

**Estado:** [x] Hecho

**Decision log:**

- Los golpes viven en una función privada reutilizable, `_strikePose(tau)`, que recibe los segundos desde el inicio de la parada y devuelve `hammerUp` en `[0,1 + 0,45k; 0,3 + 0,45k)` para `k = 0, 1, 2` y `hammerDown` en el resto. Los números salen de constantes privadas (`_strikeCount = 3`, `_firstStrikeSeconds = 0,1`, `_strikeEverySeconds = 0,45`, `_armUpSeconds = 0,2`). T6 puede extenderla para devolver también la chispa, y T8 y T9 llamarla con su propio `τ`.
- `_Leg` expone `isStop` (`from == to`); `_groundFrame` usa `_strikePose` solo en las paradas, así al caminar y en la espera de la esquina de arriba la pose queda en `walk`. Como la pose y el `bob` salen del mismo tramo, en el borde `s` de cada parada los dos cambian juntos y el invariante se cumple de cualquier lado que caiga el `double`.
- Los tests usan una tabla propia `_poseChanges` (segundos desde el inicio de la parada y pose de cada lado) y los inicios de parada calculados de forma independiente (`_stops`).
- Rojo: 3 tests nuevos (golpes, cantidad y bordes de parada) fallaron porque `pose` seguía fija en `walk` (motivo correcto). "No se mueve", "brazo abajo al caminar" y el invariante pasaban desde el inicio, porque con `walk` siempre se cumplen.
- Mutaciones revertidas: (1) aplicar `_strikePose` a todos los tramos (no solo a las paradas) hace fallar "no se mueve", "brazo abajo al caminar", bordes de parada y el invariante; (2) paradas con 8 medios rebotes en vez de 0 hace fallar el invariante (y el "quieto" de T4); (3) cuatro golpes en vez de tres hace fallar la cantidad y los bordes de parada. Las tres se revirtieron y el test volvió a verde.

**Outcome:**

- `lib/game/building/workers/worker_timeline.dart`: `pose` del obrero A con los tres golpes de martillo en cada parada (`_strikePose`) y `walk` al caminar y en la espera.
- `test/game/building/workers/worker_timeline_test.dart`: 6 tests nuevos (golpes, cantidad, no se mueve, bordes de parada, brazo abajo al caminar e invariante); 28 en total en el archivo.
- `flutter analyze` sin problemas; `flutter test` con 995 tests en verde, corrido en tres partes con `--concurrency=1` por falta de memoria (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 573; `test/ui`: 339).

## T6 — Chispa y `sparkleLook`

**Requisitos:** 2.3
**Depende de:** T5

**Descripción:**

Completar `sparkle` del obrero A (design.md, "Martillo y chispa"; en la referencia, `gpop`) extendiendo la función privada de T5 que recibe `τ` = segundos desde el inicio de la parada (`0 ≤ τ < 1,5`): pasa a devolver la pose y la chispa juntas (por ejemplo, un record `({WorkerPose pose, double? sparkle})`), para que T8 y T9 reciban golpes y chispa de la misma función. Para `k = 0, 1, 2`, con la bajada en `b = 0,3 + 0,45k`: si `τ ∈ [b; b + 0,24)`, `sparkle = (τ − b) / 0,24`; si no, `null`. Al caminar y en la espera de la esquina de arriba (de 14,83560 a 14,84 s), `null`. Como 0,24 < 0,25 (brazo abajo entre golpes) y 1,2 + 0,24 < 1,5, la chispa cae siempre dentro de un tramo `hammerDown`. `position`, `facing`, `layer`, `bob` y `pose` no cambian (los tests de T2–T5 siguen en verde).

Agregar en `worker_timeline.dart` la función pública `sparkleLook(double progress)` → `({double scale, double opacity})` (interfaz de design.md; de `gpop`, interpolación lineal sobre `u = progress · 0,24` segundos), para `0 ≤ progress ≤ 1`: si `u < 0,1`, escala `0,5 + 0,8 · u / 0,1` y opacidad 1; si no, escala `1,3 − 0,9 · (u − 0,1) / 0,14` y opacidad `1 − (u − 0,1) / 0,14`. Fuera de `[0; 1]` no se usa (la chispa del cuadro siempre está en `[0; 1)`) y no se prueba.

Reglas de los tests (las de T2–T5): los inicios de parada `s` son los bordes calculados (1,29195 · 5,50505 · 11,91446 s), nunca los redondeos de 3 decimales de design.md; las bajadas `s + 0,3 + 0,45k` y los fines `s + 0,54 + 0,45k` se calculan con `s` igual que el código y se prueban 1 ms antes y 1 ms después; `sparkle` y los valores de `sparkleLook` siempre con `closeTo` (1e-6), nunca `==` de `WorkerFrame` ni de records con `double`; muestras `k / 1000` (k = 0…14839), nunca sumas acumuladas. Las bajadas no caen en la grilla `k / 1000`, así que "nace en 0" se prueba con el valor 1 ms después (no con "≈ 0" en una muestra); en `t = bajada` exacto y a ±1e-9 s, donde el `double` puede caer de cualquier lado, solo se exige la implicación (si `sparkle != null` entonces `pose == hammerDown` y `sparkle` está en `[0; 1e-6]`), sin fijar si hay chispa o no.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.3 (nace en cada bajada) — en cada una de las tres paradas y cada golpe `k = 0, 1, 2`: 1 ms antes de la bajada `sparkle == null` (brazo arriba); 1 ms después, `pose == hammerDown` y `sparkle` es `0,001 / 0,24` (`closeTo`, 1e-6); en `bajada + 0,12`, `sparkle` es 0,5.
- 2.3 (se apaga en menos de 0,3 s) — en cada bajada, 1 ms antes de `bajada + 0,24` `sparkle` es `1 − 0,001 / 0,24` (`closeTo`, 1e-6) y 1 ms después es `null`, con `pose == hammerDown` en los dos instantes (la chispa termina antes del golpe siguiente y del fin de la parada).
- 2.3 (cantidad) — con las muestras `k / 1000` dentro de cada parada (`s ≤ t < s + 1,5`), hay exactamente 3 tramos seguidos de `sparkle != null`; dentro de cada tramo `sparkle` crece estrictamente y está en `[0; 1)`. Fuera de las tres paradas (caminatas y espera de la esquina de arriba, 14,837 y 14,8399 s) `sparkle == null` en todas las muestras.
- 2.3 (bucle) — los valores de los dos primeros criterios se repiten sumando 14,84 y 3·14,84 al tiempo (envuelto, `closeTo`).
- 2.3 (`sparkleLook`) — `sparkleLook(0)` da escala 0,5 y opacidad 1; `sparkleLook(0,05 / 0,24)` da 0,9 y 1; `sparkleLook(0,1 / 0,24)` (pico) da 1,3 y 1; `sparkleLook(0,17 / 0,24)` da 0,85 y 0,5; `sparkleLook(1)` da 0,4 y 0 (todo `closeTo`, 1e-9). Con `progress = k / 1000` (k = 0…1000), la opacidad nunca sube, la escala nunca baja antes del pico ni sube después, y todos los valores están en escala `[0,4; 1,3]` y opacidad `[0; 1]` (margen 1e-9).
- Invariante de `WorkerFrame` (`sparkle != null` solo con `pose == hammerDown`) — se cumple en todas las muestras `k / 1000` del bucle, en cada bajada y cada fin de chispa ±1 ms y en `t = bajada`, `bajada ± 1e-9` (ahí solo la implicación, como arriba).

**Estado:** [x] Hecho

**Decision log:**

- La función privada de T5 pasa a llamarse `_strike(tau)` y devuelve el record `({WorkerPose pose, double? sparkle})`: `hammerUp` sin chispa en `[0,1 + 0,45k; 0,3 + 0,45k)`; `hammerDown` con `sparkle = (τ − b) / 0,24` en `[b; b + 0,24)`, con `b = 0,3 + 0,45k`; `hammerDown` sin chispa en el resto. La bajada `b` se calcula como `up + _armUpSeconds`, así golpe y chispa comparten el mismo borde. Nueva constante privada `_sparkleSeconds = 0,24`. T8 y T9 deben llamar a `_strike` con su propio `τ`.
- `_groundFrame` toma pose y chispa juntas solo en las paradas (`(:pose, :sparkle) = _strike(tau)`); al caminar y en la espera de la esquina de arriba `sparkle` queda en `null`.
- `sparkleLook(progress)` es pública y pura: `u = progress · 0,24`; con `u < 0,1` escala `0,5 + 0,8 · u / 0,1` y opacidad 1; si no, escala `1,3 − 0,9 · f` y opacidad `1 − f`, con `f = (u − 0,1) / 0,14`.
- Los tests usan helpers propios `_sparkleA`, `_sparkleSeconds` y `_downs(s)` (bajadas `s + 0,3 + 0,45k`, calculadas con los inicios de parada independientes de `_stops`).
- Rojo: con `sparkle` todavía en `null` y un `sparkleLook` provisorio que lanzaba `UnimplementedError`, fallaron 5 de los 6 tests nuevos por el motivo correcto (chispa `null` donde se esperaba un número, 0 tramos en vez de 3, y `sparkleLook` sin implementar). El invariante pasaba desde el inicio, porque sin chispa siempre se cumple.
- Mutaciones revertidas: (1) chispa también con el brazo arriba hace fallar el invariante, "nace en cada bajada" y la cantidad; (2) chispa de 0,3 s en vez de 0,24 hace fallar "nace", "se apaga", los dos de `sparkleLook` y también los golpes de T5 (la chispa se superpone con el golpe siguiente); (3) chispa calculada también en las caminatas hace fallar el invariante y la cantidad ("ninguna fuera de las paradas"). Las tres se revirtieron y el test volvió a verde.

**Outcome:**

- `lib/game/building/workers/worker_timeline.dart`: `_strike` devuelve pose y chispa juntas; `sparkle` del obrero A con una chispa de 0,24 s en cada bajada del martillo; nueva función pública `sparkleLook`.
- `test/game/building/workers/worker_timeline_test.dart`: 6 tests nuevos (nace en cada bajada y en bucle, se apaga y en bucle, cantidad, valores clave de `sparkleLook`, forma de `sparkleLook` e invariante); 34 en total en el archivo.
- `flutter analyze` sin problemas; `flutter test` con 1001 tests en verde, corrido en tres partes con `--concurrency=1` por falta de memoria (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 579; `test/ui`: 339).

## T7 — Obrero B: media vuelta de atraso

**Requisitos:** 1.6, 1.7, 2.5
**Depende de:** T6

**Descripción:**

`workerFrameAt(WorkerId.groundB, t)` devuelve `workerFrameAt(WorkerId.groundA, t + groundBOffsetSeconds)` (design.md, "Recorrido del suelo" y "Propiedades"; decisiones del usuario del 2026-12-29 sobre B). No hay tabla propia de B: mirada, capa, rebote, golpes y chispa salen de A (T2–T6), y el envoltorio con `% workerLoopSeconds` ya lo hace A, así que vale para cualquier `t ≥ 0`. `roof1` y `roof2` siguen sin pedirse (T8, T9).

Reglas de los tests (las de T2–T6): bordes calculados (1,29195 · 2,79195 · 4,08390 · 5,50505 · 7,00505 · 8,16780 · 10,75170 · 11,91446 · 13,41446 · 14,83560 s), nunca los redondeos de 3 decimales de design.md o requirements.md; las ventanas de 2.5 se calculan desde esos bordes ± 7,42 (ver abajo); cada borde se prueba 1 ms antes y 1 ms después; muestras `k / 100` o `k / 1000`, nunca sumas acumuladas. Nunca `==` de `WorkerFrame` entre tiempos distintos (con el envoltorio no dan el mismo `double`): "coincide campo a campo" significa `facing`, `pose` y `layer` con `==`; `position` (`dx` y `dy` por separado), `bob` y `sparkle` con `closeTo` (1e-6), y `sparkle` `null` en los dos o número en los dos.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.6 — para todas las muestras `k / 1000` del bucle (k = 0…14839), `B(t)` coincide campo a campo con `A(t + groundBOffsetSeconds)`; y para las muestras con `t ≥ 7,42`, también con `A(t − 7,42)` (B hace lo mismo que A 7,42 s después).
- 1.5 para B — para todas las muestras `k / 100` (k = 0…1483), `B(t)` coincide campo a campo con `B(t + 14,84)` y con `B(t + 3·14,84)`.
- 1.7 (arranque) — `B(0)`: `facing == left`, `layer == front`, `pose == walk`, `sparkle == null`; posición en el costado delantero derecho (tramo 4, de P2 a la esquina de abajo), igual (`closeTo`, 1e-6) a P2 (37,44; 22,88) + (−37,44; 18,72) · d / (0,45·L) con `d = 36 · (7,42 − 7,00505…)` calculado como el código (≈ 14,94 px), y a menos de 0,05 de (24,1; 29,6) en `dx` y `dy` (los valores redondeados de requirements.md y design.md). La distancia de `B(0)` a (0; 41,6) es `0,45·L − d` (≈ 26,92, "unos 27 px").
- 1.7 (llegada a la esquina de abajo) — con `llegada = 8,16780… − 7,42` (borde calculado; ≈ 0,74780 s, a menos de 1 ms de 0,748/0,75), `B(llegada)` está en (0; 41,6) (`closeTo`, 1e-6); 1 ms antes todavía no llegó (distancia > 0) y mira a la izquierda; 1 ms después ya dejó la esquina, sigue mirando a la izquierda y en `front` (tramo 5).
- 2.5 (ventanas) — "detenido" es `pose != walk`. Las paradas de B son las de A corridas 7,42 s: `[s − 7,42; s − 7,42 + 1,5)` envuelto, con `s` los inicios calculados (P1 → [8,71195; 10,21195), P2 → [12,92505; 14,42505), P3 → [4,49446; 5,99446)). Las ventanas en que los dos están detenidos son entonces `[5,50505; 5,99446)` (A en P2, B en P3) y `[12,92505; 13,41446)` (A en P3, B en P2), con los extremos calculados como `s_P2(A)`, `s_P3 − 7,42 + 1,5`, `s_P2 + 7,42` y `s_P3 + 1,5`. El test comprueba que cada extremo está a menos de 1 ms del valor de requirements.md (5,505 · 5,994 · 12,925 · 13,414).
- 2.5 (bordes) — en cada uno de los cuatro extremos, 1 ms dentro de la ventana los dos están detenidos y 1 ms fuera exactamente uno lo está (antes de 5,50505: solo B; después de 5,99446: solo A; antes de 12,92505: solo A; después de 13,41446: solo B). Dentro de cada ventana las posiciones son las de la parada de cada uno (A en P2 (37,44; 22,88) y B en P3 (−45,76; −18,72) en la primera; al revés en la segunda; `closeTo`, 1e-6).
- 2.5 (resto del bucle) — con muestras `k / 1000` (k = 0…14839), toda muestra con los dos detenidos cae dentro de una de las dos ventanas, y toda muestra a más de 1 ms de los extremos y dentro de una ventana tiene a los dos detenidos; hay exactamente dos rachas seguidas de muestras con los dos detenidos, cada una de menos de 500 muestras (< 0,5 s; ≈ 0,489 s); en P1 de A (`[1,29195; 2,79195)`) B nunca está detenido.

**Nota para tareas siguientes:** B en `reduceMotion` (P3, derecha, `back`) no sale de esta función: es `workerStillFrame` (T10).

**Estado:** [x] Hecho

**Decision log:**

- `workerFrameAt(WorkerId.groundB, t)` es `_groundFrame(t + groundBOffsetSeconds)`: una sola línea en el `switch`, sin tabla propia. El envoltorio `% workerLoopSeconds` de `_groundFrame` hace que valga para cualquier `t ≥ 0`. `roof1` y `roof2` siguen lanzando `UnimplementedError` (T8, T9).
- Los tests usan helpers nuevos: `_frameB`, `_expectSameFrame` ("coincide campo a campo": `facing`, `pose` y `layer` con `==`; `dx`, `dy`, `bob` y `sparkle` con `closeTo` 1e-6; `sparkle` `null` en los dos o número en los dos), `_stoppedA`/`_stoppedB` (`pose != walk`) y `_bothStoppedWindows` (extremos calculados como `s_P2`, `s_P3 − 7,42 + 1,5`, `s_P2 + 7,42` y `s_P3 + 1,5` desde `_stops`).
- Rojo: con `groundB` todavía lanzando `UnimplementedError`, fallaron 6 de los 7 tests nuevos por ese motivo. El test "2.5 (ventanas)" pasaba desde el inicio porque solo comprueba la aritmética de los extremos con los inicios de parada de A (no llama a B); queda cubierto por las mutaciones de abajo a través de "2.5 (bordes)" y "2.5 (resto del bucle)".
- Mutaciones revertidas: (1) atraso de 7,43 s en vez de 7,42 hace fallar 1.6, los dos de 1.7 y los dos de 2.5 que llaman a B (1.5 para B sigue en verde, como corresponde: el bucle no depende del atraso); (2) B sin atraso (igual a A) hace fallar los mismos cinco; (3) un atraso que crece en cada vuelta (`7,42 · (1 + t ~/ 14,84)`) hace fallar solo 1.5 para B. Las tres se revirtieron y el archivo volvió a verde.
- Restar 7,42 envuelto da lo mismo que sumarlo (7,42 es media vuelta), así que la mutación "signo cambiado" sería equivalente y no se usó.

**Outcome:**

- `lib/game/building/workers/worker_timeline.dart`: `workerFrameAt` devuelve el cuadro del obrero B como el de A 7,42 s después.
- `test/game/building/workers/worker_timeline_test.dart`: 7 tests nuevos (1.6, 1.5 para B, arranque y llegada a la esquina de abajo de 1.7, y ventanas, bordes y resto del bucle de 2.5); 41 en total en el archivo.
- `flutter analyze` sin problemas; `flutter test` con 1008 tests en verde, corrido en tres partes con `--concurrency=1` por falta de memoria (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 586; `test/ui`: 339).

## T8 — Obrero de arriba 1

**Requisitos:** 4.3, 4.5
**Depende de:** T6

**Descripción:**

`workerFrameAt(WorkerId.roof1, t)` según la tabla del obrero 1 de design.md ("Obreros de arriba"; en la referencia, `t1pos`/`t1face`/`t1bob`/`t1pa`/`t1pb`/`t1pop`), con `c = t % roof1CycleSeconds` calculado así, directo sobre `t` (no `(t % workerLoopSeconds) % roof1CycleSeconds`, que puede diferir en el último bit):

| `c` (s) | Qué hace | Posición | Mira a | `pose` / `sparkle` | `bob` |
|---|---|---|---|---|---|
| [0; 1,5) | martilla en Q1 | Q1 (−4,8; −15,2) | izquierda | función de T5–T6 con `τ = c` | 0 |
| [1,5; 3,4) | camina Q1 → Q2 | lineal de Q1 a Q2 (24; −0,8) | derecha | `walk` / `null` | onda de T4, `d = 1,9`, `n = 11` |
| [3,4; 4,9) | martilla en Q2 | Q2 | derecha | función de T5–T6 con `τ = c − 3,4` | 0 |
| [4,9; 6,8) | camina Q2 → Q1 | lineal de Q2 a Q1 | izquierda | `walk` / `null` | onda de T4, `d = 1,9`, `n = 11` |
| [6,8; 7,42) | espera en Q1 | Q1 | izquierda | `walk` / `null` | 0 |

`layer = front` siempre. La posición es desde el origen de arriba (sin sumar `roofWorkerHeight`; eso lo hace la capa, T17). Golpes y chispa salen de la misma función privada de T5–T6 (que recibe `τ` desde el inicio de la parada) y el rebote de la misma onda de T4 (generalizada a `d` y `n` si hace falta); no se copian. Los bordes de `c` (0 · 1,5 · 3,4 · 4,9 · 6,8 · 7,42) son exactos, no redondeos: los porcentajes del HTML × 14,84 dan 1,5000 (10,1078 %), 3,4000 (22,9111 %), 4,9000 (33,0189 %) y 6,8000 (45,8221 %), y la primera subida de brazo cae en `c = 0,1` (`t1pb` 0,6739 %). En el bucle de 14,84 s el ciclo se repite: bordes en `t` = 0 · 1,5 · 3,4 · 4,9 · 6,8 · 7,42 · 8,92 · 10,82 · 12,32 · 14,22, los del segundo ciclo calculados en el test como `roof1CycleSeconds + b`. Como `n = 11` es impar, cada caminata termina arriba (`bob` → −1,6 al llegar a Q2 y a Q1) y el `bob` salta a 0 en `c = 3,4` (empieza la parada) y en `c = 6,8` (empieza la espera), como `t1bob` (22,9111 % → 22,9117 %). `roof2` sigue sin pedirse (T9).

Reglas de los tests (las de T2–T7, adaptadas): nunca `==` de `WorkerFrame` entre tiempos distintos; "coincide campo a campo" es `facing`, `pose` y `layer` con `==`, `position` (`dx` y `dy` por separado), `bob` y `sparkle` con `closeTo` (1e-6), y `sparkle` `null` en los dos o número en los dos. Cada borde se prueba 1 ms antes y 1 ms después (`t = borde ± 0,001`). A diferencia del suelo, los bordes del obrero 1 (y los cambios de pose y fines de chispa, todos múltiplos de 0,01 s) caen sobre la grilla `k / 1000`, y ahí el `%` puede dejar el `double` de cualquier lado; por eso **las muestras de todo el bucle son `(k + 0,5) / 1000`** (k = 0…14839), a 0,5 ms de cualquier borde, y se clasifican por tramo con `c = t % roof1CycleSeconds`, igual que el código. En un borde exacto (cada uno de los diez bordes de `t` y ± 1e-9 s, sin bajar de 0; por ejemplo en 10,82 o 14,22, donde el `bob` salta de −1,6 a 0) solo se exigen las implicaciones del invariante, sin fijar de qué lado cae.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.3 (martilla en un punto) — en cada una de las cuatro paradas del bucle (`s` = 0, 3,4, 7,42 y 10,82), en todas las muestras de `[s; s + 1,5)` la posición es Q1 (paradas en 0 y 7,42) o Q2 (en 3,4 y 10,82), `closeTo` 1e-6, y `pose != walk`; hay exactamente 3 rachas seguidas de `hammerUp` y 3 de `sparkle != null`. 1 ms antes y 1 ms después de `s + 0,1`, `s + 0,55` y `s + 1,0` la pose pasa de `hammerDown` a `hammerUp`, y en `s + 0,3`, `s + 0,75` y `s + 1,2` de `hammerUp` a `hammerDown` (brazo arriba 0,2 s). En cada bajada `b = s + 0,3 + 0,45k`: 1 ms antes `sparkle == null`; 1 ms después `pose == hammerDown` y `sparkle` es `0,001 / 0,24`; en `b + 0,12` es 0,5; 1 ms antes de `b + 0,24` es `1 − 0,001 / 0,24` y 1 ms después `null` (todo `closeTo`, 1e-6).
- 4.3 (bordes de parada) — 1 ms antes de cada inicio `walk` (en 0 y 7,42 se mira `t = 14,84 − 0,001` y `7,42 − 0,001`: la espera en Q1) y 1 ms después `hammerDown`; 1 ms antes de cada fin (`s + 1,5`) `hammerDown` y 1 ms después `walk`.
- 4.3 (camina al otro punto) — en las cuatro caminatas del bucle (`c ∈ [1,5; 3,4)` y `[4,9; 6,8)`, en los dos ciclos), `pose == walk` y `sparkle == null`; la posición en `c = 1,5 + f · 1,9` (ida) es `Q1 + f · (Q2 − Q1)` y en `c = 4,9 + f · 1,9` (vuelta) es `Q2 + f · (Q1 − Q2)`, para `f` = 0,25, 0,5 y 0,75 (en `f = 0,5`, (9,6; −8) en las dos); entre dos instantes de una misma caminata a más de 1 ms de sus bordes, distancia / tiempo = `|Q2 − Q1| / 1,9` (≈ 16,947 px/s, calculado desde Q1 y Q2), ±1e-6. 1 ms después de 1,5 y de 4,9 la posición está a menos de 0,02 px del punto de salida, y 1 ms antes de 3,4 y de 6,8 a menos de 0,02 px del de llegada.
- 4.3 (espera) — en `c ∈ [6,8; 7,42)` (muestras de los dos ciclos, y 1 ms después de 6,8 y 1 ms antes de 7,42 y de 14,84) la posición es Q1, `facing == left`, `pose == walk`, `sparkle == null` y `bob` es 0 (`closeTo`, 1e-12).
- 4.3 (mirada) — `facing == left` en las paradas en Q1 y en la vuelta; `right` en la ida y en las paradas en Q2 (muestras clasificadas por `c`). En cada caminata, para muestras a más de 1 ms de sus bordes, el signo de `x(t + 1 ms) − x(t)` coincide con `facing` (derecha ⇔ x crece). En los bordes ±1 ms: en 1,5 izquierda → derecha, en 3,4 derecha → derecha, en 4,9 derecha → izquierda, en 6,8 izquierda → izquierda (y lo mismo + 7,42); al pasar de la espera a la parada en Q1 (7,42 y 14,84) izquierda → izquierda.
- 4.3 (rebote) — en cada caminata, con `h = 1,9 / 11`: en `inicio + j·h` (`j = 1…10`) `bob` es −1,6 si `j` es impar y 0 si es par, y en `inicio + (j + 0,5)·h` (`j = 0…10`) es −0,8 (`closeTo`, 1e-6); con las muestras `(k + 0,5) / 1000` a más de 1 ms de los bordes de la caminata hay exactamente 10 cambios de sentido; 1 ms después del inicio `bob ∈ (−1,6 · 0,001 / h − 1e-9; 0]`; 1 ms antes del fin `bob` está a menos de `1,6 · 0,001 / h + 1e-9` de −1,6 (`n` impar: no se exige 0 al terminar la caminata); 1 ms después del fin `bob` es 0 (`closeTo`, 1e-12).
- 4.3 (ciclo de 7,42 s, dos veces por bucle) — para todas las muestras `(k + 0,5) / 1000` con k = 0…7419, `roof1(t)` coincide campo a campo con `roof1(t + 7,42)`; para k = 0…14839, con `roof1(t + 14,84)` y con `roof1(t + 3·14,84)`.
- 4.5 (soporte: capa; que la escena los dibuje delante lo prueba T16) — `layer == front` en todas las muestras del bucle y en todos los bordes ±1 ms.
- Invariantes de `WorkerFrame` — en todas las muestras del bucle, en los bordes ±1 ms y en los bordes exactos (`t` y `t ± 1e-9`): `bob ∈ [−1,6; 0]` (margen 1e-9); si `pose != walk`, `bob` es 0 (`closeTo`, 1e-12); si `sparkle != null`, `pose == hammerDown` y `sparkle ∈ [0; 1)`.

**Estado:** [x] Hecho

**Decision log:**

- El recorrido del obrero 1 reutiliza `_Leg`: cuatro tramos (parada en Q1, ida, parada en Q2, vuelta) en `_roof1Legs` y la espera en Q1 como estado por defecto después del último tramo. El cálculo del cuadro pasa a una función común, `_legFrame(t, legs, waitAt:, waitFacing:, waitLayer:)`, que usan `_groundFrame` (con `t % workerLoopSeconds`) y `_roof1Frame` (con `c = t % roof1CycleSeconds`, directo sobre `t`). Golpes y chispa salen de `_strike` y el rebote de `_bob` con `n = 11`; no se copian.
- `_Leg` guarda ahora `start` y `end` (y `duration` pasa a ser `end − start`), para que los bordes exactos del obrero 1 (3,4 · 4,9 · 6,8) no dependan de una suma en coma flotante: por ejemplo, `3,4 + 1,5` puede no dar exactamente el `double` de 4,9 y dejar un hueco de un bit entre la parada y la vuelta. En el suelo `end` se calcula como antes (`t + duración`), así que A y B no cambian.
- Los tests usan helpers nuevos: `_frame1`, `_halfSamples` (muestras `(k + 0,5) / 1000`), `_c1`, `_roof1Edges` (los diez bordes, los del segundo ciclo como `roof1CycleSeconds + b`), `_roof1EdgesMs`, `_roof1EdgesExact`, `_roof1Stops`, `_roof1Walks`, `_facing1`, `_runs` y `_expectInvariants`.
- Rojo: con `roof1` todavía lanzando `UnimplementedError`, fallaron los 9 tests nuevos por ese motivo.
- Mutaciones revertidas: (1) `n = 12` en vez de 11 hace fallar el test del rebote (la caminata terminaría abajo); (2) la espera mirando a la derecha hace fallar "espera" y "mirada"; (3) el ciclo envuelto con `workerLoopSeconds` en vez de `roof1CycleSeconds` (un solo ciclo por bucle) hace fallar seis tests, entre ellos el de período de 7,42 s. Las tres se revirtieron y el archivo volvió a verde.

**Outcome:**

- `lib/game/building/workers/worker_timeline.dart`: `workerFrameAt(WorkerId.roof1, t)` con el ciclo de 7,42 s entre Q1 y Q2; `_Leg` con `start`/`end`; función común `_legFrame` para el suelo y el obrero 1. `roof2` sigue lanzando `UnimplementedError` (T9).
- `test/game/building/workers/worker_timeline_test.dart`: 9 tests nuevos (martilla en un punto, bordes de parada, caminatas, espera, mirada, rebote, ciclo de 7,42 s, capa e invariantes); 50 en total en el archivo.
- `flutter analyze` sin problemas; `flutter test` con 1017 tests en verde, corrido en tres partes con `--concurrency=1` por falta de memoria (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 595; `test/ui`: 339).

## T9 — Obrero de arriba 2

**Requisitos:** 4.4, 4.5
**Depende de:** T6

**Descripción:**

`workerFrameAt(WorkerId.roof2, t)` según design.md ("Obreros de arriba"; en la referencia, `t2pos`/`t2face`/`t2bob`/`t2pa`/`t2pb`/`t2pop`): siempre en R (−8; 8,8), `facing: right`, `bob: 0`, `layer: front`. Con `t` envuelto con `% workerLoopSeconds` (como A), hay dos paradas de martillar que empiezan en `s = 0,90` y `s = 9,02` y duran 1,5 s (`[0,90; 2,40)` y `[9,02; 10,52)`); dentro de una parada, pose y chispa salen de la misma función privada de T5–T6 con `τ = t − s` (no se copian golpes ni chispa). El resto del tiempo `pose: walk`, `sparkle: null`, quieto en R. La posición es desde el origen de arriba (sin sumar `roofWorkerHeight`; eso lo hace la capa, T17).

Los inicios 0,90 y 9,02 son exactos, no redondeos: la primera subida de brazo de cada parada (`t2pb` 6,7385 % y 61,4555 %) × 14,84 da 1,0000 y 9,1200 s, es decir `s + 0,1`. A diferencia de `roof1`, el obrero 2 **no** tiene período de 7,42 s (9,02 − 0,90 = 8,12): solo se repite cada 14,84 s.

Reglas de los tests (las de T8): nunca `==` de `WorkerFrame` entre tiempos distintos; "coincide campo a campo" es `facing`, `pose` y `layer` con `==`, `position` (`dx` y `dy` por separado), `bob` y `sparkle` con `closeTo` (1e-6), y `sparkle` `null` en los dos o número en los dos. Los inicios y fines de parada, los cambios de pose (`s + 0,1`, `s + 0,3`, `s + 0,55`, `s + 0,75`, `s + 1,0`, `s + 1,2`) y los fines de chispa (`s + 0,54 + 0,45k`) son todos múltiplos de 0,01 s y caen sobre la grilla `k / 1000`, así que **las muestras de todo el bucle son `(k + 0,5) / 1000`** (k = 0…14839), a 0,5 ms de cualquier borde, y se clasifican por parada con `t % workerLoopSeconds` igual que el código. Cada borde se prueba 1 ms antes y 1 ms después (`t = borde ± 0,001`), calculado como `s + offset` igual que el código. En un borde exacto (cada inicio y fin de parada, cada cambio de pose, cada bajada y cada fin de chispa, en `t` y `t ± 1e-9`) solo se exigen las implicaciones del invariante, sin fijar de qué lado cae el `double`.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.4 (siempre en el mismo punto, mirando a la derecha) — en todas las muestras del bucle, en todos los bordes ±1 ms y en los bordes exactos (`t` y `t ± 1e-9`): posición R (−8; 8,8) (`closeTo` 1e-6 en `dx` y `dy`), `facing == right` y `bob` es 0 (`closeTo`, 1e-12).
- 4.4 (dos paradas por bucle) — en las muestras del bucle hay exactamente dos rachas seguidas de `pose != walk`, que empiezan en la primera muestra después de 0,90 y de 9,02 y terminan en la última antes de 2,40 y de 10,52; fuera de `[0,90; 2,40)` y `[9,02; 10,52)` todas las muestras tienen `pose == walk` y `sparkle == null`, también 1 ms después de 0 y 1 ms antes de 14,84.
- 4.4 (bordes de parada) — en cada parada, 1 ms antes de `s` `walk` y 1 ms después `hammerDown`; 1 ms antes de `s + 1,5` `hammerDown` y 1 ms después `walk`.
- 4.4 (3 golpes) — en cada parada, 1 ms antes y 1 ms después de `s + 0,1`, `s + 0,55` y `s + 1,0` la pose pasa de `hammerDown` a `hammerUp`, y en `s + 0,3`, `s + 0,75` y `s + 1,2` de `hammerUp` a `hammerDown` (brazo arriba 0,2 s, abajo 0,25 s); con las muestras de `[s; s + 1,5)` hay exactamente 3 rachas seguidas de `hammerUp` y ninguna muestra es `walk`.
- 4.4 (chispa) — en cada bajada `b = s + 0,3 + 0,45k` (k = 0, 1, 2): 1 ms antes `sparkle == null`; 1 ms después `pose == hammerDown` y `sparkle` es `0,001 / 0,24`; en `b + 0,12` es 0,5; 1 ms antes de `b + 0,24` es `1 − 0,001 / 0,24` y 1 ms después `null` (todo `closeTo`, 1e-6). Con las muestras de `[s; s + 1,5)` hay exactamente 3 rachas seguidas de `sparkle != null`, y dentro de cada racha `sparkle` crece estrictamente y está en `[0; 1)`.
- 4.4 (bucle de 14,84 s) — para todas las muestras (k = 0…14839), `roof2(t)` coincide campo a campo con `roof2(t + 14,84)` y con `roof2(t + 3·14,84)`; y los valores de "bordes de parada", "3 golpes" y "chispa" se repiten sumando 14,84 al tiempo.
- 4.5 (soporte: capa; que la escena lo dibuje delante lo prueba T16) — `layer == front` en todas las muestras, en los bordes ±1 ms y en los bordes exactos.
- Invariantes de `WorkerFrame` — en todas las muestras, en los bordes ±1 ms y en los bordes exactos (`t` y `t ± 1e-9`): si `pose != walk`, `bob` es 0 (`closeTo`, 1e-12); si `sparkle != null`, `pose == hammerDown` y `sparkle ∈ [0; 1)`.

**Estado:** [x] Hecho

**Decision log:**

- El obrero 2 reutiliza `_Leg` y `_legFrame`: `_roof2Legs` tiene solo las dos paradas en R (`_Leg(s, s + _stopSeconds, R, R, right, front, 0)` para `s` = 0,90 y 9,02), y el resto del bucle es el estado por defecto de `_legFrame` (`waitAt: R`, `waitFacing: right`, `waitLayer: front`), que ya da `pose: walk`, `bob: 0` y `sparkle: null`, como pide la descripción. `_legFrame` admite tramos no contiguos porque busca el tramo que contiene `t` y, si no hay ninguno, devuelve la espera. El tiempo se envuelve con `t % workerLoopSeconds`, como A. Golpes y chispa salen de `_strike(t − s)`; no se copian.
- El fin de cada parada se calcula como `s + _stopSeconds`, igual que los tests (`s + 1,5`), en lugar de escribir 2,40 y 10,52 como literales.
- Los tests usan helpers nuevos: `_r`, `_frame2`, `_roof2Starts`, `_inRoof2Stop` (clasifica con `t % workerLoopSeconds`, igual que el código), `_stopEdgeOffsets` (inicio, subidas y bajadas de brazo, fines de chispa y fin de parada), `_roof2Edges` (`s + offset`), `_roof2EdgesMs` y `_roof2EdgesExact`; y reutilizan `_halfSamples`, `_runs`, `_downs`, `_expectInvariants` y `_expectSameFrame`.
- Rojo: con `roof2` todavía lanzando `UnimplementedError`, fallaron los 8 tests nuevos por ese motivo.
- Mutaciones revertidas: (1) la espera mirando a la izquierda hace fallar "siempre en R mirando a la derecha"; (2) el tiempo envuelto con `roof1CycleSeconds` en vez de `workerLoopSeconds` (cuatro paradas por bucle) hace fallar "dos paradas", "bordes de parada", "3 golpes" y "chispa"; (3) la primera parada en 1,00 en vez de 0,90 (confundir el inicio con la primera subida de brazo) hace fallar los mismos cuatro. Las tres se revirtieron y el archivo volvió a verde.

**Outcome:**

- `lib/game/building/workers/worker_timeline.dart`: `workerFrameAt(WorkerId.roof2, t)` siempre en R (−8; 8,8), mirando a la derecha, sin rebote y delante, con dos paradas de martillar de 1,5 s en 0,90 y 9,02 del bucle. Ya no queda ningún `UnimplementedError` en `workerFrameAt`.
- `test/game/building/workers/worker_timeline_test.dart`: 8 tests nuevos (siempre en R mirando a la derecha, dos paradas por bucle, bordes de parada, 3 golpes, chispa, bucle de 14,84 s, capa e invariantes); 58 en total en el archivo.
- `flutter analyze` sin problemas; `flutter test` con 1025 tests en verde, corrido en tres partes con `--concurrency=1` por falta de memoria (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 603; `test/ui`: 339).

## T10 — `workerStillFrame`: cuadros fijos con reducir movimiento

**Requisitos:** 6.1, 6.2, 6.3
**Depende de:** T7, T8, T9

**Descripción:**

Agregar en `worker_timeline.dart` `workerStillFrame(WorkerId id)` (sin parámetro de tiempo: el cuadro no cambia nunca) con la tabla de design.md ("Reducir movimiento"): pose `hammerDown` (brazo abajo; que se dibuje sin martillo lo prueba T11), `bob = 0`, `sparkle = null`; A en P2 (37,44; 22,88) mirando a la izquierda, `front`; B en P3 (−45,76; −18,72) mirando a la derecha, `back`; 1 en Q1 (−4,8; −15,2) mirando a la izquierda, `front`; 2 en R (−8; 8,8) mirando a la derecha, `front`. Las posiciones salen de los mismos puntos que usa `workerFrameAt` (P2 y P3 calculados desde los vértices y las fracciones 0,55 / 0,45; Q1 y R los de T8–T9), no se reescriben los números. Que la escena use estos cuadros con `reduceMotion` lo prueban T16 y T19–T20.

Reglas de los tests (las de T7–T9): el cuadro fijo se compara con `workerFrameAt` en un instante **dentro** de la parada correspondiente, nunca en un borde: `s + 0,05` (brazo abajo, antes del primer `hammerUp` en `s + 0,1` y de la primera chispa en `s + 0,3`, así que el cuadro en movimiento también es `hammerDown`, sin rebote y sin chispa). Los inicios `s` son los calculados igual que el código, nunca los redondeos de 3 decimales: A en P2, `s` = 5,50505; B en su P3, `s` = 11,91446 − `groundBOffsetSeconds` (≈ 4,49446; `B(s + 0,05) = A(11,96446)`, dentro de P3 de A); obrero 1 en Q1, `s` = 0 y `s` = `roof1CycleSeconds`; obrero 2 en R, `s` = 0,90 y 9,02. "Coincide campo a campo" es `facing`, `pose` y `layer` con `==`; `position` (`dx` y `dy` por separado), `bob` y `sparkle` con `closeTo` (1e-6), y `sparkle` `null` en los dos o número en los dos; nunca `==` de `WorkerFrame` ni de `Offset` entre el cuadro fijo y el de `workerFrameAt`. Los valores de la tabla también se comparan con `closeTo` (1e-6), porque P2 y P3 son calculados.

**Criterios de aceptación (trazados desde requirements.md):**

- 6.1 (paradas fijas) — la posición de cada cuadro fijo es la de la tabla (`closeTo`, 1e-6 en `dx` y `dy`): A (37,44; 22,88), B (−45,76; −18,72), 1 (−4,8; −15,2), 2 (−8; 8,8).
- 6.1 (es la parada del movimiento) — `workerStillFrame(id)` coincide campo a campo con `workerFrameAt(id, s + 0,05)` en cada instante de las reglas: A en 5,50505 + 0,05; B en 11,91446 − 7,42 + 0,05; obrero 1 en 0,05 y `roof1CycleSeconds` + 0,05; obrero 2 en 0,95 y 9,07. En esos instantes `workerFrameAt` da `pose == hammerDown` (el test lo comprueba, para que la comparación no pase por casualidad con otra pose).
- 6.2 (quietos, brazo abajo, sin chispa) — los cuatro tienen `pose == hammerDown` (nunca `walk` ni `hammerUp`), `bob == 0` y `sparkle == null`; dos llamadas con el mismo `id` dan cuadros `==` (el cuadro no depende de nada que cambie).
- 6.2 (miran al edificio) — A y B tienen el edificio (x = 0) del lado al que miran: A con `dx > 0` y `facing == left`, B con `dx < 0` y `facing == right`. Los de arriba según la tabla: 1 `left`, 2 `right`.
- 6.3 — A tiene `layer == front` y B `layer == back`; 1 y 2 `front`.

**Estado:** [x] Hecho

**Decision log:**

- T10 se hizo después de T11–T14 por decisión del usuario (se había postergado); no cambia nada de lo hecho en esas tareas.
- `workerStillFrame(id)` arma el cuadro desde el tramo de parada correspondiente (`_stillFrame(_Leg)`): posición `from`, `facing` y `layer` del tramo, con `pose: hammerDown`, `bob: 0` y `sparkle: null`. A usa la parada en P2 y B la de P3 de `_groundLegs` (buscadas con `_groundStop(at)`), el obrero 1 el primer tramo de `_roof1Legs` (Q1) y el obrero 2 el primero de `_roof2Legs` (R). Así posición, mirada y capa son por construcción las mismas que da `workerFrameAt` mientras martilla ahí, sin reescribir números ni una tabla aparte.
- Para eso P1, P2 y P3 pasan de variables locales del armado de `_groundLegs` a constantes privadas de nivel superior (`_p1`, `_p2`, `_p3`), calculadas igual (`Offset.lerp` con 0,5 / 0,55 / 0,45). El recorrido de A y B no cambia.
- Los tests usan un helper nuevo, `_stillStopStarts` (inicios calculados: A `_stops[1].$1`; B `_stops[2].$1 − groundBOffsetSeconds`; obrero 1 0 y `roof1CycleSeconds`; obrero 2 `_roof2Starts`), y reutilizan `_expectSameFrame`, `_stops` y `_roof2Starts`. Nunca se compara con `==` un cuadro fijo contra uno de `workerFrameAt`; el `==` solo se usa entre dos llamadas a `workerStillFrame` con el mismo `id`.
- Rojo: con un `workerStillFrame` provisorio que lanzaba `UnimplementedError`, fallaron los 5 tests nuevos por ese motivo.
- Mutaciones revertidas: (1) B en la parada P1 en vez de P3 hace fallar "posiciones de la tabla", "es la parada del movimiento" y "miran al edificio" (6.3 sigue en verde, como corresponde: P1 también está detrás); (2) `pose: walk` hace fallar "es la parada del movimiento" y "brazo abajo, sin rebote, sin chispa"; (3) capa siempre `front` hace fallar "es la parada del movimiento" y 6.3. Las tres se revirtieron y el archivo volvió a verde.

**Outcome:**

- `lib/game/building/workers/worker_timeline.dart`: nueva función pública `workerStillFrame(WorkerId)`; `_p1`, `_p2`, `_p3` y `_groundStop` a nivel superior; `_stillFrame` privado.
- `test/game/building/workers/worker_timeline_test.dart`: 5 tests nuevos (posiciones de la tabla, es la parada del movimiento, brazo abajo sin rebote ni chispa, miran al edificio, capas); 63 en total en el archivo.
- `flutter analyze` sin problemas; `flutter test` con 1105 tests en verde, corrido en tres partes con `--concurrency=1` por falta de memoria (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 683; `test/ui`: 339).

## T11 — Alias de `SceneColors` y `paintWorker` con el brazo abajo

**Requisitos:** 7.1, 7.2, 1.9, 6.2
**Depende de:** T1

**Descripción:**

1. En `lib/game/terrain/scene_colors.dart`, agregar los alias de design.md ("Cambios de contexto previos", punto 1), apuntando a tokens existentes sin repetir literales: `workerHammerHandle = soilDark`, `workerHammerHead = steel`, `workerHammerHeadShadow = steelShadow`, `workerStripeShadow = fenceShadow`, `workerShadow = contactShadow`, `workerSparkle = yellow`. Actualizar el comentario del bloque del obrero (ojos en `workerPantsShadow`, martillo en los tonos de la tierra oscura y del acero; `workerInk` queda solo para el `paintWorker` viejo y lo borra T19 si queda sin uso).
2. Crear `lib/game/building/workers/paint_worker.dart` con `const workerScale = 1.35` y `paintWorker(Canvas canvas, Offset feet, WorkerFrame frame)` para las poses `walk` y `hammerDown` (el mismo dibujo, la pose "a" de la referencia), mirando a la derecha y sin rebote. Geometría de design.md ("Dibujo"), en unidades base ×`workerScale` desde `feet`, en el orden de la referencia (`gpa` de `sources/animacion/ObrerosCaminando.html`): sombra (óvalo centro (1,4; 0,2), radios 4,4 × 1,5); piernas (−2,6; −3,6) y (0,2; −3,6) 2,4 × 3,6 radio 1, en `workerPants` / `workerPantsShadow`; brazos (−4,7; −6,6) y (2,9; −6,6) 1,8 × 3,4 radio 0,9, en `workerSkinLight` / `workerSkinShadow`; chaleco (−3,2; −7,0) 6,4 × 3,9 radio 1,5 en `orange` con la mitad x ≥ 0 en `workerVestShadow`; franja (−3,2; −5,5) 6,4 × 0,8 en `cream` con la mitad x ≥ 0 en `workerStripeShadow`; cabeza círculo (0; −8,5) r 1,95 en `workerSkinLight` con la mitad x ≥ 0 en `workerSkinShadow`; ojos (−0,8; −8,0) y (0,9; −8,0) r 0,38 en `workerPantsShadow`; casco media elipse 2,85 × 2,65 con base en y = −9,3, en `workerHelmet` con la parte x < −0,9 en `workerHelmetLight` y la parte x > 1,1 en `workerHelmetShadow`; ala (−3,4; −9,6) 6,8 × 0,9 radio 0,45 en `workerHelmetLight` con la mitad x ≥ 0 en `workerHelmetShadow`. Sin martillo. Las mitades en sombra se pueden hacer con `clipRect` (entre `save` / `restore`) o con caminos recortados: los tests no dependen de cuál.

`frame.position` no se usa (los pies los calcula quien llama, T17). En esta tarea `facing: left`, `bob ≠ 0` y `hammerUp` no se piden ni se prueban (T12, T13); los tests de T11 usan siempre `facing: right` y `bob: 0`, así T12–T13 no los rompen.

Tests en `test/game/building/workers/paint_worker_test.dart`, de dos tipos:

- Con `SpyCanvas` (llamadas, colores y bounds), como los tests de dibujo de `test/game/building/stages/`.
- Muestreo de píxeles de la figura rasterizada, como "trunk reaches the crown" de `test/game/terrain/decor_painters_test.dart`: `PictureRecorder` + `Canvas` con `translate` a los pies y `scale(10)` (1 unidad base = 13,5 px), `picture.toImage`, `toByteData(format: ImageByteFormat.rawRgba)`, y se libera imagen y picture. El ayudante ("color del píxel en (x; y) unidades base desde los pies") queda en el archivo para que lo reusen T12 y T13. Los puntos de muestra están a ≥ 0,25 unidades base (más de 3 px de la imagen) de cualquier borde, así que el antialias no los toca; los colores opacos se comparan exactos (RGB y alfa 255).

Los alias se prueban como los del camión y el polvo (`truck_component_test.dart`, "truck tokens are aliases with the design system values" y `dust_cloud_component_test.dart`, "dust tokens do not repeat their literal").

**Criterios de aceptación (trazados desde requirements.md):**

- 7.1 (tokens) — cada alias nuevo es igual al token al que apunta (`expect(SceneColors.workerHammerHandle, SceneColors.soilDark)`, etc.) y al valor de `design-system.md` (`#C9A06C`, `#9AA7B1`, `#7F8E9A`, `#EBD9BE`, `0x212B2520`, `#FFC83D`); cada uno de esos literales aparece en una sola línea de `scene_colors.dart`.
- 7.1 (colores, `SpyCanvas`) — toda llamada con `Paint` es de relleno (`PaintingStyle.fill`) y su color está en el conjunto del obrero sin martillo: `workerShadow`, `workerPants`, `workerPantsShadow`, `workerSkinLight`, `workerSkinShadow`, `orange`, `workerVestShadow`, `cream`, `workerStripeShadow`, `workerHelmetLight`, `workerHelmet`, `workerHelmetShadow`; cada uno de los doce aparece al menos una vez y `workerInk` nunca. La primera llamada con `Paint` es un `drawOval` en `workerShadow` con bounds centrados en pies + (1,4; 0,2)·1,35 de 2·4,4·1,35 × 2·1,5·1,35 px (±0,01).
- 7.1 (cada parte en su lugar y su tono, píxeles) — en estas muestras (unidades base desde los pies, mirando a la derecha) el color es: piernas (−1,4; −1,8) `workerPants` y (1,4; −1,8) `workerPantsShadow`; brazos (−3,8; −4,0) `workerSkinLight` y (3,8; −4,0) `workerSkinShadow`; chaleco (−1,5; −6,2) y (−1,5; −3,8) `orange`, (1,5; −6,2) `workerVestShadow`; franja (−1,5; −5,1) `cream` y (1,5; −5,1) `workerStripeShadow`; cabeza (−1,2; −7,4) `workerSkinLight` y (1,2; −7,4) `workerSkinShadow`; ojos (−0,8; −8,0) y (0,9; −8,0) `workerPantsShadow`; casco (−1,8; −10,0) `workerHelmetLight`, (0; −11,0) `workerHelmet` y (1,8; −10,0) `workerHelmetShadow`; ala (−2,0; −9,15) `workerHelmetLight` y (2,0; −9,15) `workerHelmetShadow`. La pierna derecha tapa a la sombra ((1,4; −0,5) es `workerPantsShadow` opaco: la sombra se dibuja primero). En (4,5; 0,8) hay solo sombra: alfa 0x21 (±2). En (0; −13,0) y en (6,0; −8,0) el píxel es transparente (nada por encima del casco ni a la derecha del brazo).
- 7.2 (medidas, `SpyCanvas`) — la unión de los bounds de las llamadas con `Paint` (`SpyCanvas.shapes`; los `clipRect` no cuentan) salvo la sombra mide 9,4·1,35 × 11,95·1,35 px (≈ 12,69 × 16,13; ±0,05), está centrada en `feet.dx` (±0,01) y su borde de abajo está en `feet.dy` (±0,01). Se prueba en dos pies distintos (por ejemplo (0; 0) y (10; 20)) para ver que todo se mueve con `feet`.
- 1.9 / 6.2 (sin martillo con el brazo abajo) — en `walk` y en `hammerDown` no hay ninguna llamada en `workerHammerHandle`, `workerHammerHead` ni `workerHammerHeadShadow` (los tres son tonos distintos de los del cuerpo, así que la comprobación no pasa por casualidad), y los dos dibujos son iguales (`expectSameCalls`). Cambiar `frame.position` no cambia las llamadas.

**Estado:** [x] Hecho

**Decision log:**

- Los alias siguen el estilo de los del camión y el polvo: constantes que apuntan a otro token de `SceneColors`, sin literales. `scene_colors.dart` no importa `ds_tokens`; los tonos de escena son literales locales con alias, así que se mantuvo ese patrón. `workerStripeShadow` va junto a `workerVestShadow` y el resto después de `workerPantsShadow`; el comentario del bloque del obrero se actualizó (ojos en `workerPantsShadow`, martillo en tierra oscura y acero, `workerInk` solo para el `paintWorker` viejo).
- Las mitades en sombra se dibujan repitiendo la forma entera dentro de un `clipRect` (entre `save` / `restore`), como los `clip-path` de la referencia: `x ≥ 0` para chaleco, franja, cabeza y ala; `x < −0,9` (luz) y `x > 1,1` (sombra) para el casco. El rectángulo de recorte se calcula desde `feet` con los mismos límites que la referencia (de −40 a 20 en y). El casco es un `Path` con `arcTo` de π a 2π sobre la elipse de centro (0; −9,3) y radios 2,85 × 2,65, cerrado por la base.
- La sombra en el piso usa `workerShadow` (`contactShadow`, 13 %), no el `#2B231D` al 15 % de la referencia, según design-system.md.
- Ayudante de píxeles: la clase `WorkerPixels` de `paint_worker_test.dart` rasteriza un `WorkerFrame` en una imagen de 240 × 240 con los pies en (120; 200) y `scale(10)`, libera imagen y picture enseguida y expone `at(x, y)` (ARGB del píxel a (x; y) unidades base de los pies) y `alphaAt(x, y)`. También quedan `workerFrame(pose, {position})` y `spyWorker(frame, {feet})` para T12–T13.
- Rojo: los tests de alias fallaron al compilar por los miembros inexistentes; con `paintWorker` vacío fallaron 13 de los 17 tests de dibujo por ausencia de llamadas o de píxeles. Pasaron enseguida "do not repeat their literal" (los literales ya aparecían una sola vez), "shows no hammer" y "ignores frame.position" (con cero llamadas).
- Mutaciones revertidas: (1) `workerShadow` escrito como literal `Color(0x212B2520)` hace fallar "worker tokens do not repeat their literal"; (2) sumar `frame.position` a los pies hace fallar "ignores frame.position" en las dos poses; (3) la mitad en sombra del ala en `workerHammerHead` hace fallar "shows no hammer", "fills only with the worker colors" y "puts each part in its place and tone" en las dos poses. Todas se revirtieron y el archivo volvió a verde.

**Outcome:**

- `lib/game/terrain/scene_colors.dart`: alias `workerStripeShadow`, `workerHammerHandle`, `workerHammerHead`, `workerHammerHeadShadow`, `workerShadow` y `workerSparkle`, y comentario del bloque del obrero actualizado.
- `lib/game/building/workers/paint_worker.dart` (nuevo): `workerScale = 1.35` y `paintWorker(canvas, feet, frame)` con la pose "a" de la referencia (brazo abajo, sin martillo, mirando a la derecha, sin rebote) para `walk` y `hammerDown`.
- `test/game/building/workers/paint_worker_test.dart` (nuevo): 19 tests (2 de alias; por cada pose con brazo abajo: colores, sombra primero, medidas en dos pies, sin martillo, `position` ignorada, píxeles por parte y sombra/transparencia; y `walk` = `hammerDown`), con los ayudantes `workerFrame`, `spyWorker` y `WorkerPixels` para T12–T13.
- `flutter analyze` sin problemas; `flutter test` con 1044 tests en verde, corrido en tres partes con `--concurrency=1` por falta de memoria (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 622; `test/ui`: 339).

## T12 — `paintWorker` con el brazo arriba y el martillo

**Requisitos:** 7.1, 2.2 (soporte)
**Depende de:** T11

**Descripción:**

1. En `test/game/building/stages/spy_canvas.dart`, `SpyCanvas` pasa a registrar bounds para `drawLine` (hoy quedan en `null` porque sus argumentos son `Offset`, y `realTopHeight` y cualquier unión de `s.bounds!` fallan): el rectángulo entre los dos puntos agrandado `strokeWidth / 2` por lado (exacto con punta redonda: el semicírculo del extremo llega a esa distancia en todas las direcciones), y como `outline` ese mismo rectángulo. Ningún usuario actual de `SpyCanvas` dibuja líneas (el único `drawLine` de `lib/` está en `ghost_plot_component.dart`, cuyo test no usa `SpyCanvas`), así que no cambia ningún test existente. Lo usan después T15 (encuadre) y T17.
2. En `paintWorker`, la pose `hammerUp` según design.md y la pose "b" de la referencia (`sources/animacion/ObrerosCaminando.html`), en este orden: sombra igual que en `walk` (no sube); todo lo demás sube 1,1 unidades base: piernas; brazo izquierdo (el mismo rect redondeado de `walk`); brazo derecho como `drawLine` (3,2; −6,0) → (5,0; −10,6) de 1,8 de ancho, `StrokeCap.round`, en `workerSkinShadow`; mango `drawLine` (5,0; −10,4) → (5,4; −15,0) de 1,1 de ancho, `StrokeCap.round`, en `workerHammerHandle`; cabeza del martillo (3,6; −16,6) 3,6 × 2,0 radio 0,5 en `workerHammerHead` y encima su mitad derecha (5,4; −16,6) 1,8 × 2,0 radio 0,5 en `workerHammerHeadShadow`; después chaleco, franja, cabeza, ojos, casco y ala como en T11. El rect del brazo derecho bajo no se dibuja. Todo en unidades base ×`workerScale` desde `feet` (los anchos de línea también: 1,8·1,35 = 2,43 y 1,1·1,35 = 1,485 px).

Como en T11, las coordenadas se calculan ya subidas y desde `feet` (`SpyCanvas` no sigue `translate`, y el test de T11 en dos pies distintos ya lo exige); `facing: left` y `bob ≠ 0` siguen fuera (T13): los tests usan `facing: right` y `bob: 0`. Tests en `paint_worker_test.dart`, con `SpyCanvas` y con el ayudante de píxeles de T11. En `hammerUp` hay dos llamadas de trazo (las líneas); el criterio de T11 "toda llamada es de relleno" vale solo para `walk` / `hammerDown`.

**Criterios de aceptación (trazados desde requirements.md):**

- `SpyCanvas` — un `drawLine` de (0; 0) a (10; −20) con `strokeWidth` 2 queda con bounds `Rect.fromLTRB(−1, −21, 11, 1)`; `realTopHeight` de un canvas con solo esa línea es 21.
- 7.1 (martillo, `SpyCanvas`) — en `hammerUp` hay exactamente dos `drawLine`, los dos con `PaintingStyle.stroke` y `StrokeCap.round`: uno en `workerSkinShadow` de ancho 2,43 entre pies + (3,2; −7,1)·1,35 y pies + (5,0; −11,7)·1,35, y otro en `workerHammerHandle` de ancho 1,485 entre pies + (5,0; −11,5)·1,35 y pies + (5,4; −16,1)·1,35 (±0,01); y dos rect redondeados, en `workerHammerHead` con bounds pies + (3,6; −17,7)·1,35 de 3,6·1,35 × 2,0·1,35 y en `workerHammerHeadShadow` con bounds pies + (5,4; −17,7)·1,35 de 1,8·1,35 × 2,0·1,35 (±0,01), dibujado después del otro. Los colores usados son los doce de T11 más los tres del martillo, y `workerInk` nunca.
- 7.1 (martillo, píxeles) — en `hammerUp` (unidades base desde los pies): (4,5; −16,7) `workerHammerHead`, (6,3; −16,7) `workerHammerHeadShadow`, (5,2; −13,8) `workerHammerHandle` y (4,1; −9,4) `workerSkinShadow` (el brazo levantado); en (3,8; −5,0) (donde está el brazo derecho bajo en `walk`) el píxel es transparente.
- 7.1 (medidas, `SpyCanvas`) — la unión de los bounds de todas las llamadas con `Paint` salvo la sombra va de pies + (−4,7·1,35; −17,7·1,35) a pies + (7,2·1,35; −1,1·1,35) (≈ x de −6,35 a 9,72 y arriba en −23,9 px; ±0,05): el dibujo llega a 23,9 px sobre los pies, como dice design.md.
- 2.2 (soporte: sube el cuerpo, no la sombra) — la primera llamada con `Paint` es la misma `drawOval` en `workerShadow` que en `walk` (mismos bounds); cada llamada con `Paint` de `walk` salvo la sombra y el brazo derecho aparece en `hammerUp`, en el mismo orden relativo, con el mismo método y color y los bounds desplazados (0; −1,1·1,35 = −1,485) (±0,01). En píxeles, los ojos están en (−0,8; −9,1) y (0,9; −9,1) (`workerPantsShadow`) y en (4,5; 0,8) sigue habiendo solo sombra (alfa 0x21 ±2).
- Orden — el `drawLine` del brazo derecho y los dos rect del martillo van antes de la primera llamada en `orange` (chaleco); en píxeles, (2,8; −7,0), donde el extremo redondeado del brazo se mete bajo el chaleco, es `workerVestShadow`.

**Estado:** [x] Hecho

**Decision log:**

- `SpyCanvas` calcula los bounds de `drawLine` con `Rect.fromPoints(p1, p2).inflate(strokeWidth / 2)` y usa ese rectángulo como `outline`. No existe un archivo de test propio de `SpyCanvas`, así que su test quedó en `paint_worker_test.dart` (grupo `SpyCanvas`), junto a los demás de esta tarea.
- En `paintWorker`, `lift` vale −1,1 en `hammerUp` y 0 en las otras poses; el ayudante `at` lo suma a todas las partes del cuerpo y la sombra del piso se calcula directamente desde `feet`, sin `lift`. El brazo derecho bajo y el bloque brazo levantado + martillo son ramas de un mismo `if`, en el lugar del brazo derecho de T11 (antes del chaleco). Las líneas usan un ayudante privado `_stroke(color, ancho)` (trazo, `StrokeCap.round`, ancho ×`workerScale`); `stage_shapes.dart` solo tiene `fill`.
- Ayudante de píxeles: la imagen de 240 × 240 con los pies en (120; 200) solo alcanzaba ≈ 14,8 unidades base sobre los pies y el martillo llega a 17,7 (el primer rojo fue un `RangeError` al muestrear (4,5; −16,7)). Se agrandó a 320 × 320 con los pies en (160; 280) (≈ 20,7 unidades hacia arriba y ≈ 11,9 a cada lado). Los 19 tests de T11 siguen en verde sin cambios.
- Rojo: con la imagen ya agrandada fallaron los 8 tests nuevos por la razón esperada (bounds `null` en `drawLine`, sin líneas ni martillo, medidas de la pose "a", cuerpo sin subir, píxeles transparentes en el martillo).
- Mutaciones revertidas: (1) calcular la sombra del piso con `at` (sube con el cuerpo) hace fallar "hammerUp lifts the body by 1.1 base units, not the shadow" y el test de píxeles (alfa de la sombra en (4,5; 0,8)); (2) dibujar el chaleco naranja antes de los brazos hace fallar solo "hammerUp draws the arm and the hammer before the vest" (el píxel (2,8; −7,0) sigue en `workerVestShadow` porque la mitad en sombra se dibuja después, y el orden relativo con `walk` se conserva porque la mutación afecta a las dos poses). Ambas se revirtieron y el archivo volvió a verde.

**Outcome:**

- `test/game/building/stages/spy_canvas.dart`: `SpyCanvas` registra bounds y `outline` de `drawLine`.
- `lib/game/building/workers/paint_worker.dart`: pose `hammerUp` (pose "b" de la referencia): cuerpo subido 1,1 unidades base, sombra en el piso, brazo derecho levantado y mango como líneas de punta redonda, cabeza del martillo con su mitad derecha en sombra, todo antes del chaleco.
- `test/game/building/workers/paint_worker_test.dart`: 8 tests nuevos (1 de `SpyCanvas`; en `hammerUp`: brazo y martillo con `SpyCanvas` en dos pies, colores, medidas en dos pies, cuerpo subido sin la sombra, orden antes del chaleco y píxeles del martillo, el brazo, los ojos, la sombra y el hueco del brazo bajo); ayudante `WorkerPixels` agrandado a 320 × 320.
- `flutter analyze` sin problemas; `flutter test` con 1052 tests en verde, corrido en tres partes con `--concurrency=1` (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 630; `test/ui`: 339).

## T13 — `paintWorker`: espejo y rebote

**Requisitos:** 7.3, 1.9
**Depende de:** T12

**Descripción:**

En `paintWorker` (design.md, "Dibujo"), para las tres poses:

- **Espejo (7.3).** Con `frame.facing == left` el dibujo entero (sombra, martillo y recortes incluidos) es el espejo del de mirando a la derecha sobre la vertical de los pies (x = `feet.dx`), como el `scale(−1, 1)` de la referencia. **No se hace con transformaciones del canvas** (`scale`, `translate`, `transform`, `rotate`, `skew`): las coordenadas se calculan ya espejadas desde `feet`, igual que T11–T12 las calculan ya subidas y sin `translate` (por ejemplo, un ayudante privado que convierte un punto en unidades base a píxeles con el signo de la mirada, y otro que refleja los `Rect` / `RRect` / caminos y los `clipRect` de las mitades en sombra). Motivo: `SpyCanvas` no sigue transformaciones, y T15 (encuadre ±92 px) y T17 miden los bounds de las llamadas; con un `scale(−1, 1)` el obrero que mira a la izquierda se mediría sin espejar. Las mitades en sombra quedan del lado espejado (espejo exacto de la referencia, design.md "Decisiones": se espeja entero, sombra incluida).
- **Rebote (1.9).** `frame.bob` (en px de pantalla, no ×`workerScale`: de 0 a −1,6) sube toda la figura y también la sombra, como la referencia: todo se dibuja desde `feet + (0; frame.bob)`. Con `bob = 0` y `facing: right` el dibujo es exactamente el de T11–T12 (sus tests siguen en verde sin cambios).
- `save` / `restore` solo los que ya hacen falta para los recortes de T11–T12, siempre en pares.

T18 graba después la figura mirando a la derecha y sin rebote, y la reproduce con `translate` + `scale(−1, 1)`; el resultado visual es el mismo que el espejo calculado de acá (lo comprueban los píxeles de abajo), así que T18 no depende de cómo espeja `paintWorker`.

Tests en `paint_worker_test.dart`, con `SpyCanvas` (lista completa `calls`, incluidos `clipRect`, `save` y `restore`, no solo `shapes`) y con el ayudante de píxeles de T11. "Bounds reflejados sobre x = `fx`" es `Rect.fromLTRB(2·fx − r, t, 2·fx − l, b)` del rect de mirando a la derecha; las comparaciones de bounds son lado por lado con `closeTo` (1e-9), no `==` de `Rect` (el espejo calculado puede diferir en el último bit). Cada criterio de `SpyCanvas` se prueba en las tres poses y en dos pies distintos ((0; 0) y (10; 20)).

**Criterios de aceptación (trazados desde requirements.md):**

- 7.3 (espejo, `SpyCanvas`) — mirando a la izquierda hay la misma cantidad de llamadas que mirando a la derecha y, llamada por llamada y en el mismo orden: mismo método, mismo color, mismo `style`, `strokeWidth` y `strokeCap` del `Paint` (las dos líneas de `hammerUp` siguen siendo de trazo con punta redonda), y bounds reflejados sobre x = pies.x (también los de los `clipRect`; `save` / `restore` con bounds `null` en los dos). Ejemplos concretos: en `walk` con pies (0; 0) la sombra mirando a la izquierda tiene bounds centrados en (−1,4·1,35; 0,2·1,35); en `hammerUp` la unión de `shapes` salvo la sombra va de x = −7,2·1,35 (≈ −9,72) a x = 4,7·1,35 (≈ 6,35) (±0,05), reflejo del de T12.
- 7.3 (sin transformaciones) — en ninguna combinación de pose, mirada y `bob` (0 y −1,6) hay llamadas `scale`, `translate`, `transform`, `rotate` ni `skew` en `SpyCanvas.calls`. Así T15 y T17 pueden medir el encuadre con los bounds de `SpyCanvas` sin reflejar nada a mano.
- 7.3 (espejo, píxeles) — para cada pose y cada punto de muestra de T11 (en `walk` y `hammerDown`) y de T12 (en `hammerUp`), el píxel en (−x; y) mirando a la izquierda es igual (RGBA exacto; los puntos de solo sombra, alfa 0x21 ±2) al píxel en (x; y) mirando a la derecha, incluidos los transparentes. Ejemplos: mirando a la izquierda, (1,4; −1,8) es `workerPants` y (−1,4; −1,8) `workerPantsShadow`; (1,8; −10,0) `workerHelmetLight`; (−4,5; 0,8) solo sombra; en `hammerUp`, (−4,5; −16,7) `workerHammerHead` y (−6,3; −16,7) `workerHammerHeadShadow`. Esto prueba también que los `clipRect` de las mitades en sombra se reflejaron con el dibujo.
- 1.9 (rebote, `SpyCanvas`) — con `bob = −1,6` y con `bob = −0,8`, en las tres poses y las dos miradas, llamada por llamada: mismo método, color y `Paint`, y bounds iguales a los de `bob = 0` desplazados (0; `bob`) px (no `bob`·1,35), también la sombra (primera llamada con `Paint`, `drawOval` en `workerShadow`) y los `clipRect` (`closeTo`, 1e-9 por lado).
- 1.9 (sin rebote = T11–T12) — con `bob = 0` y `facing: right`, las llamadas son idénticas (`expectSameCalls` sobre `calls`) a las de un cuadro igual con otra `position` (sigue sin usarse) y los tests de T11–T12 pasan sin tocarlos.
- Canvas limpio — en toda combinación de pose, mirada y `bob`, la cantidad de `save` es igual a la de `restore` y, recorriendo `calls` en orden, nunca hay más `restore` que `save` acumulados.

**Estado:** [x] Hecho

**Decision log:**

- En `paintWorker`, `base = feet + (0; frame.bob)` reemplaza a `feet` en todo el dibujo, sombra del piso incluida. El ayudante `right(x, y)` da el punto mirando a la derecha (subido con la pose); `at(x, y)` lo refleja sobre x = `base.dx` cuando `facing == left`, y `facing(Rect)` refleja un rectángulo (`Rect.fromLTRB(2·fx − r, t, 2·fx − l, b)`). Los rect, rect redondeados, el óvalo de la sombra y los `clipRect` se arman mirando a la derecha y pasan por `facing`; los extremos de las líneas y los centros de los círculos usan `at`. El casco es media elipse centrada en x = 0, simétrica, así que solo se refleja su centro. Mirando a la derecha `facing` devuelve el mismo rectángulo, así que el dibujo de T11–T12 no cambia.
- `rightOf` y `leftOf` pasan a ser atajos de un único `clipped(fromX, toX, draw)`, que arma el recorte mirando a la derecha y lo refleja con la figura; sigue habiendo un `save` / `restore` por recorte.
- Tolerancia: los bounds de `drawPath` (el casco) salen de `Path.getBounds()`, que el motor calcula en float32; con `bob` distinto de 0 difieren hasta ≈ 1e-6 del desplazamiento exacto. La comparación lado por lado usa 1e-9 para todas las llamadas salvo `drawPath`, que usa 1e-5 (precisión de float32 a estas magnitudes). Es la única desviación respecto del texto de los criterios.
- Ayudantes de test: `workerFrame` acepta `facing` y `bob` opcionales (por defecto `right` y 0, así los tests de T11–T12 no cambian). Los puntos de muestra de píxeles de T11 y T12 se repiten como listas de coordenadas en el grupo nuevo, sin tocar los tests anteriores.
- Rojo: fallaron 36 de los 42 tests nuevos por la razón esperada (llamadas sin reflejar, bounds sin `bob`, píxeles del lado equivocado). Pasaron enseguida "uses no transforms and balances save" (3) y "without bob facing right ignores frame.position" (3).
- Mutaciones revertidas: (1) un `canvas.translate(0, 0)` al principio hace fallar "uses no transforms" en las tres poses; (2) sumar `frame.position` a `base` hace fallar "ignores frame.position" en las tres poses; (3) quitar el `restore` de `clipped` hace fallar el balance de `save` / `restore` en las tres poses (6 `save` abiertos) y, al acumularse los recortes, los tests de píxeles; (4) no reflejar los `clipRect` hace fallar el espejo con `SpyCanvas` (6) y los de píxeles (4); (5) calcular la sombra desde `feet` en lugar de `base` hace fallar los 24 tests de rebote. Todas se revirtieron y el archivo volvió a verde.
- Corrida de `test/game`: en la primera pasada la VM de Dart se quedó sin memoria al compilar `dust_cloud_component_test.dart` (657 en verde y 15 de ese archivo sin completar); ese archivo corrido solo dio 19 de 19 en verde. No tiene relación con esta tarea.

**Outcome:**

- `lib/game/building/workers/paint_worker.dart`: `paintWorker` dibuja desde `feet + (0; frame.bob)` (sombra incluida) y, mirando a la izquierda, con todas las coordenadas reflejadas sobre la vertical de los pies (sombra, martillo y recortes de las mitades en sombra), sin transformaciones del canvas.
- `test/game/building/workers/paint_worker_test.dart`: `workerFrame` con `facing` y `bob` opcionales; 42 tests nuevos (espejo llamada por llamada en tres poses y dos pies: 6; rebote de −1,6 y −0,8 en tres poses, dos miradas y dos pies: 24; sin transformaciones y `save` / `restore` balanceados: 3; `position` ignorada: 3; sombra a la izquierda y ancho de `hammerUp` espejado: 2; espejo en píxeles por pose: 3; luces y sombras intercambiadas: 1).
- `flutter analyze` sin problemas; `flutter test` con 1094 tests en verde, corrido en tres partes con `--concurrency=1` (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 672; `test/ui`: 339).

## T14 — `paintSparkle`

**Requisitos:** 2.3, 7.1 (color)
**Depende de:** T6, T11

**Descripción:**

Agregar en `paint_worker.dart` (design.md, "Dibujo") la función `paintSparkle(Canvas canvas, Offset center, double progress)` y la constante pública `sparkleOffset = Offset(13, -15)` (centro de la chispa desde los pies mirando a la derecha, en px de pantalla, sin ×`workerScale`; la usan T15 y T17, que espejan la x con la mirada).

- **Forma (de la referencia, `<g transform="translate(13 -15)">` de `sources/animacion/ObrerosCaminando.html`).** Estrella de cuatro puntas de radio `r = 4,2` px centrada en el origen: `M 0,−r`, y cuatro `cubicTo` con puntos de control a 0,18·r y 0,28·r (`C 0,18r,−0,28r 0,28r,−0,18r r,0`, y lo mismo girado 90° hasta cerrar en `0,−r`). Es simétrica respecto de los dos ejes, así que no se espeja: solo se espeja su centro (lo hace quien llama).
- **Animación (2.3).** Con `look = sparkleLook(progress)` (T6): escalada por `look.scale` alrededor de su centro (como el `transform-origin: 50% 50%` de `gpop`) y pintada con `workerSparkle` con alfa `look.opacity` (`withValues(alpha: …)`), relleno.
- **Una sola llamada y sin transformaciones del canvas.** El camino base se arma una sola vez (campo `final` de nivel superior, 8.1) y en cada llamada se dibuja una copia ya escalada y llevada a `center` (por ejemplo `_star.transform(...)` con una matriz de escala + traslación): un único `drawPath`, sin `save`, `restore`, `translate`, `scale` ni `transform` del canvas. Motivo: el mismo que en T13 — `SpyCanvas` no sigue transformaciones y T15 (encuadre) y T17 (posición de la chispa) miden los bounds del camino dibujado.

Tests en `paint_worker_test.dart` con `SpyCanvas`, en dos centros distintos ((0; 0) y (10; 20)).

**Criterios de aceptación (trazados desde requirements.md):**

- 2.3 (una chispa, amarilla) — para `progress` 0, `0,05 / 0,24`, `0,1 / 0,24`, `0,17 / 0,24` y 1: `SpyCanvas.calls` tiene exactamente una llamada, `drawPath`, con `PaintingStyle.fill`; sus RGB son los de `workerSparkle` (`#FFC83D`) y su alfa es `sparkleLook(progress).opacity` (±1/255): 1 en 0 y en el pico, 0,5 en `0,17 / 0,24`, 0 en 1. Ninguna llamada `save`, `restore`, `translate`, `scale`, `transform`, `rotate` ni `skew`.
- 2.3 (crece y se achica, centrada) — los bounds de ese camino son un cuadrado centrado en `center` (±0,01) de lado `2 · 4,2 · sparkleLook(progress).scale` (±0,01): 4,2 px en `progress = 0`, 10,92 px en el pico (`0,1 / 0,24`) y 3,36 px en `progress = 1`.
- 2.3 (cuatro puntas) — en el pico (escala `s = 1,3`), con el contorno registrado (`Shape.outline.contains`): `center` y `center + (±1,0; ±1,0)·s` están adentro, `center + (0; ±3,5)·s` y `center + (±3,5; 0)·s` también (las cuatro puntas), y `center + (±1,6; ±1,6)·s` está afuera (dentro de un rombo con esas puntas, pero fuera de la estrella: las curvas pasan por (±1,25; ±1,25)·s).
- `sparkleOffset` — es `Offset(13, -15)`.

**Estado:** [x] Hecho

**Decision log:**

- La estrella se arma una sola vez en el campo privado de nivel superior `_sparkleStar` (`final`, inicializado por una función), con `moveTo(0, −r)`, cuatro `cubicTo` con puntos de control a 0,18·r y 0,28·r (los mismos de la referencia) y `close`. `paintSparkle` dibuja `_sparkleStar.transform(matriz)` con una matriz 4 × 4 (`Float64List`, orden por columnas) de escala `look.scale` y traslación a `center`, en un único `drawPath` relleno con `fill(SceneColors.workerSparkle.withValues(alpha: look.opacity))`. No hay `save`, `restore` ni transformaciones del canvas.
- El criterio de alfa se prueba en dos tests: uno compara el alfa con `sparkleLook(progress).opacity` en los cinco `progress` y los dos centros, y otro fija los valores concretos (1 en 0 y en el pico, 0,5 en `0,17 / 0,24`, 0 en 1). Los bounds de `Path.getBounds()` vienen en float32; la tolerancia de ±0,01 del criterio alcanza de sobra.
- Rojo: primero falló la compilación (`paintSparkle` y `sparkleOffset` sin definir). Con un esbozo vacío (`paintSparkle` sin dibujar y `sparkleOffset = Offset.zero`) fallaron 5 de los 6 tests por la razón esperada (ninguna llamada, `sparkleOffset` en (0; 0)); pasó enseguida "uses no canvas transforms nor save / restore", porque sin llamadas no hay transformaciones.
- Mutaciones revertidas: (1) un `canvas.translate(0, 0)` antes del `drawPath` hace fallar "uses no canvas transforms nor save / restore" (y los que exigen una sola llamada); (2) reemplazar las curvas por rectas (un rombo con las mismas puntas) hace fallar solo "has four points: the diagonals curve in", porque (±1,6; ±1,6)·s queda adentro del rombo. Ambas se revirtieron y el archivo volvió a verde.

**Outcome:**

- `lib/game/building/workers/paint_worker.dart`: constante pública `sparkleOffset = Offset(13, -15)`, estrella `_sparkleStar` armada una vez y `paintSparkle(canvas, center, progress)`, que dibuja una copia escalada por `sparkleLook` y llevada a `center` en un único `drawPath` amarillo (`workerSparkle`) con el alfa de `sparkleLook`, sin transformaciones del canvas.
- `test/game/building/workers/paint_worker_test.dart`: grupo `paintSparkle` con 6 tests (una llamada `drawPath` rellena con RGB de `workerSparkle` y alfa de `sparkleLook`; alfas concretos; sin transformaciones ni `save` / `restore`; bounds cuadrados centrados de lado `2 · 4,2 · escala`; cuatro puntas con `outline.contains`; `sparkleOffset`), en los centros (0; 0) y (10; 20).
- `flutter analyze` sin problemas; `flutter test` con 1100 tests en verde, corrido en tres partes con `--concurrency=1` (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 678; `test/ui`: 339).

## T15 — Encuadre: los obreros entran en 136 px de alto y ±92 de ancho

**Requisitos:** 4.1, 7.2 (soporte: el encuadre del edificio de `design-system.md`, 136 px, y la propiedad "Encuadre" de design.md, ±92 px)
**Depende de:** T10, T13, T14 (T10 ya requiere T7, T8 y T9: los cuatro obreros y sus cuadros fijos)

**Descripción:**

Test de comprobación del diseño en `test/game/building/workers/paint_worker_test.dart` (design.md, "Propiedades": "con cualquier pose y cuadro, nada pasa de 136 px de alto ni de ±92 px de ancho"). No agrega código de `lib/`.

Para cada estado de 0 a 6, dibuja en un `SpyCanvas` nuevo por instante todos los obreros visibles (`groundA`, `groundB` si `stageHasGroundWorkers(stage)`; `roof1`, `roof2` si `stageHasRoofWorkers(stage)`) con `paintWorker(canvas, pies, frame)`, y si `frame.sparkle != null` la chispa con `paintSparkle(canvas, pies + Offset(±sparkleOffset.dx, sparkleOffset.dy), frame.sparkle!)` (x negativa si mira a la izquierda). Pies: los del suelo en `frame.position`; los de arriba en `frame.position + Offset(0, −roofWorkerHeight(stage)! · 1,05)` (1,05 = el `bounceY` máximo, `_maxBounceY = 0.05` de `sequence_timeline.dart`; el rebote no mueve los obreros en x). Es la misma fórmula que usa la capa en T17; el test la escribe a mano a propósito: medir a través de `WorkerLayerComponent` no sirve porque desde T18 la capa dibuja `drawPicture` con `translate`/`scale` y `SpyCanvas` no sigue transformaciones. T13 y T14 garantizan que `paintWorker` y `paintSparkle` no usan transformaciones, así que los bounds de `SpyCanvas.shapes` (con los de `drawLine` de T12; los `clipRect` no cuentan) son los reales.

Instantes: `workerFrameAt(id, k / 100)` para k = 0…1483 (nunca sumas acumuladas) más, para alcanzar el extremo en x, los bordes calculados de las esquinas derecha e izquierda de A (4,08390 y 10,75170 s, calculados igual que el código, T2–T3) ± 1 ms, y para B esos bordes − `groundBOffsetSeconds` envueltos a [0; 14,84) (11,50390 y 3,33170 s) ± 1 ms; además `workerStillFrame(id)` de cada obrero visible (reducir movimiento).

Extremos calculados con la geometría de T11–T14 (px; `s = workerScale = 1,35`), que el test usa para comprobar que de verdad llegó al peor caso:

- **Ancho.** El extremo es la sombra (óvalo centro 1,4·s, radio 4,4·s: llega a 5,8·s = 7,83 px hacia el lado al que mira; el cuerpo a 4,7·s = 6,345 y el martillo a 7,2·s = 9,72, pero solo en las paradas, lejos de las esquinas). Llegando a la esquina derecha mirando a la derecha: 83,2 + 7,83 = 91,03; llegando a la izquierda mirando a la izquierda (sombra espejada): −91,03. Al doblar cambia la mirada y queda en ±89,545. Chispas y obreros de arriba quedan bien adentro (a lo sumo 24 + 13 + 5,46 = 42,46 px, obrero 1 en Q2). Margen: 0,97 px.
- **Alto** (sobre el centro de la parcela = −`top`). Con el brazo arriba el dibujo llega a 17,7·s = 23,895 px sobre los pies; con chispa (siempre `hammerDown`, sin rebote) a 15 + 4,2·1,3 = 20,46 (medio lado de la estrella en el pico); caminando con rebote a 11,95·s + 1,6 = 17,73. El peor caso es el obrero 1 en Q1 con el brazo arriba: estado 5, 88·1,05 + 15,2 + 23,895 = 131,495; estado 6, 84·1,05 + 15,2 + 23,895 = 127,295; estado 4, 56·1,05 + 15,2 + 23,895 = 97,895. En los estados 0 a 3 el más alto es un obrero del suelo en la esquina de arriba: 41,6 + 16,1325 = 57,7325 (t = 0, `bob = 0`). Margen: 4,5 px.

Puede quedar en verde apenas se escribe (lo prevé el Resumen). Entonces se prueba cada límite con una mutación revertida y se anota en el Decision log: `roofWorkerHeight(upperFloors)` en 100 (alto ≈ 143,5 > 136) y el radio x de la sombra en 5,4 (ancho 83,2 + 6,8·1,35 ≈ 92,38 > 92). Si falla con los números de design.md, no se cambian: se frena y se reporta como hueco del diseño.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.1 (soporte: los de arriba entran en el encuadre) — en todos los estados de 0 a 6 y en todos los instantes y cuadros fijos, el `top` mínimo de la unión de `shapes` es ≥ −136. El alto máximo medido (−`top` mínimo) por estado es, ±0,05: 131,495 (estado 5), 127,295 (estado 6), 97,895 (estado 4) y 57,7325 (estados 0 a 3). Así el test comprueba también que recorrió el peor caso (obrero 1 con el brazo arriba en Q1, subido `roofWorkerHeight · 1,05`).
- 7.2 (soporte: el obrero de 1,35 × la base, con sombra y martillo, entra a lo ancho) — en todos los estados de 0 a 6 y en todos los instantes y cuadros fijos, `left` ≥ −92 y `right` ≤ 92. En cada estado, el `right` máximo medido está en [90,99; 91,04] y el `left` mínimo en [−91,04; −90,99] (el obrero llegando a la esquina derecha mirando a la derecha y a la izquierda mirando a la izquierda, 1 ms antes del borde).
- Medición válida — en todas las combinaciones medidas, `SpyCanvas.calls` no tiene `scale`, `translate`, `transform`, `rotate` ni `skew`, y toda llamada de `shapes` tiene `bounds` no nulo.

**Estado:** [x] Hecho

**Decision log:**

- El grupo nuevo de `paint_worker_test.dart` mide, por estado, la unión de los bounds de `SpyCanvas.shapes` sobre todos los instantes y los cuadros fijos (un `SpyCanvas` nuevo por instante, con todos los obreros visibles y sus chispas). Los pies se escriben a mano: los del suelo en `frame.position`; los de arriba en `frame.position + (0; −roofWorkerHeight(stage)! · 1,05)`. Las validaciones de medición (sin transformaciones, `bounds` no nulo) se hacen dentro del mismo recorrido, sobre cada canvas.
- Los bordes de las esquinas de A se calculan como el código (distancias entre los vértices y las paradas P1 y P2 con `Offset.lerp`, a 36 px/s, más las paradas de 1,5 s); los de B son esos bordes − `groundBOffsetSeconds` envueltos a [0; 14,84). Un test aparte comprueba que dan 4,08390, 10,75170, 11,50390 y 3,33170 (±1e-4).
- Un solo test por estado (7) comprueba alto ≤ 136, alto medido igual al previsto (±0,05), `left` ≥ −92, `right` ≤ 92 y los extremos de ancho en [90,99; 91,04]; así cada estado se recorre una sola vez.
- Medido (igual al cálculo de la Descripción): alto 57,7325 en los estados 0 a 3 (float32 de `Path.getBounds()`: 57,73249…), 97,895 en el 4, 131,495 en el 5 y 127,295 en el 6; ancho de −90,9978 a 90,9978 en todos los estados (el obrero 1 ms antes de la esquina, 0,032 px antes del borde de 91,03). No hay hueco de diseño.
- Quedó en verde apenas se escribió, como prevé el Resumen. Mutaciones revertidas: (1) `roofWorkerHeight(upperFloors)` en 100 hace fallar solo el estado 5 con alto 144,095 > 136 (100 · 1,05 + 15,2 + 23,895; la Descripción estimaba ≈ 143,5); (2) el radio x de la sombra en 5,4 hace fallar los 7 estados con `left` = −92,348 < −92. Ambas se revirtieron y el archivo volvió a verde.

**Outcome:**

- `test/game/building/workers/paint_worker_test.dart`: grupo "framing" con 8 tests (bordes de las esquinas calculados; por cada estado de 0 a 6, encuadre de 136 px de alto y ±92 px de ancho, alto previsto alcanzado y extremos de ancho en [90,99; 91,04], con medición válida). No cambia nada de `lib/`.
- `flutter analyze` sin problemas; `flutter test` con 1113 tests en verde, corrido en tres partes con `--concurrency=1` (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 691; `test/ui`: 339).

## T16 — `WorkerLayerComponent`: qué obreros dibuja cada capa

**Requisitos:** 1.1, 1.2, 3.1, 3.2, 3.3, 4.1, 4.2, 4.5, 6.1–6.3 (a nivel de capa: qué obreros dibuja cada capa y en qué orden. 3.3 "sin aparecer dos veces" se prueba entero acá; el resto es soporte: dónde se dibujan es T17 y que la escena tenga las dos capas, T19)
**Depende de:** T10 (que ya requiere T7, T8 y T9)

**Descripción:**

Crear `lib/game/building/workers/worker_layer_component.dart` con `abstract interface class WorkerCrew` (`workerSeconds`, `stage`, `reduceMotion`, `bounceY`) y `WorkerLayerComponent extends PositionComponent` con `WorkerLayerComponent({required WorkerLayer layer, required WorkerCrew crew})` (design.md, "`WorkerLayerComponent`"), y el getter `@visibleForTesting List<WorkerFrame> get frames` ("los cuadros que esta capa dibuja ahora, en orden de dibujo"):

1. Obreros visibles: `groundA`, `groundB` si `stageHasGroundWorkers(crew.stage)`; `roof1`, `roof2` si `stageHasRoofWorkers(crew.stage)`.
2. Cuadro de cada uno: `workerStillFrame(id)` si `crew.reduceMotion`, si no `workerFrameAt(id, crew.workerSeconds)`.
3. Se descartan los que tienen `layer` distinta de la de esta capa.
4. Se ordenan por la `y` de los pies donde los dibuja T17, de menor a mayor (el de más atrás primero; design.md, "Orden dentro de la capa"): los del suelo `position.dy`; los de arriba `position.dy − roofWorkerHeight(stage)! · crew.bounceY` (la misma fórmula de pies de T15/T17). Conviene que la `y` de los pies salga de un ayudante (por ejemplo `workerFeet(frame, id, stage, bounceY)` privado o `@visibleForTesting`) que T17 reuse para dibujar, así el orden y el dibujo no pueden divergir.

`frames` se calcula en cada llamada leyendo `crew` en ese momento (sin cache ni `update`): así un cambio de `stage`, `workerSeconds` o `reduceMotion` se ve en la llamada siguiente, que es lo que piden 5.3–5.5 y 6.4 (las prueban T19–T21). En esta tarea `render` no dibuja todavía (lo hace T17).

Tests en `test/game/building/workers/worker_layer_component_test.dart` con un `WorkerCrew` falso (clase de test con campos mutables: `workerSeconds`, `stage`, `reduceMotion`, `bounceY = 1`) y **dos** capas (`back` y `front`) que comparten el mismo crew, sin `BuildingComponent` ni juego montado. Reglas de los tests:

- Los tests miran solo `frames`, nunca el dibujo: así siguen valiendo cuando T18 pase a dibujar con `drawPicture` + transformaciones (que `SpyCanvas` no sigue).
- Cada cuadro se identifica comparándolo con `==` contra `workerFrameAt(id, s)` (o `workerStillFrame(id)`) con **el mismo** `s` que tiene el crew: es la misma función con el mismo `double`, así que da el mismo valor exacto (la regla "nunca `==` de `WorkerFrame`" de T2–T10 es para tiempos distintos). "La capa tiene a X" es que exactamente un cuadro de `frames` es `==` al de X.
- Bordes de capa calculados igual que el código (T2–T3), nunca los redondeos de design.md: A cambia a `front` en la esquina derecha (4,08390 s) y a `back` en la izquierda (10,75170 s); B en esos bordes − `groundBOffsetSeconds` envueltos a [0; 14,84): esquina derecha 11,50390 s, izquierda 3,33170 s. Cada borde ± 1 ms. Muestras del bucle `k / 100` (k = 0…1483), nunca sumas acumuladas.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 / 4.2 (soporte) — con cada estado de `plotMarked` a `structure` (0 a 3) y en las muestras `k / 100`, la unión de los `frames` de las dos capas tiene exactamente dos cuadros, uno `==` a `workerFrameAt(groundA, s)` y otro a `workerFrameAt(groundB, s)`; ninguno es de `roof1` ni `roof2`.
- 4.1 (soporte: hay dos de arriba; a qué alto, T17) — con `lowerFloors`, `upperFloors` y `roofAndGlass` (4 a 6) y en las muestras `k / 100`, la unión tiene exactamente cuatro cuadros: A, B, 1 y 2, cada uno una sola vez.
- 1.2 / 4.2 — con `inaugurated` y con `stage == null`, los `frames` de las dos capas están vacíos, con `reduceMotion` `false` y `true` y con cualquier `workerSeconds`.
- 3.1 / 3.2 / 4.5 (soporte) — en todos los estados de 0 a 6 y las muestras `k / 100`, todo cuadro de la capa `back` tiene `layer == back` y todo cuadro de la `front`, `layer == front`; los cuadros de 1 y 2 están siempre en `front` y nunca en `back`. A está en `front` si y solo si `s ∈ [4,08390; 10,75170)`, y B si y solo si `s ∈ [11,50390; 14,84) ∪ [0; 3,33170)`.
- 3.3 (sin aparecer dos veces, a nivel de escena) — en todas las muestras `k / 100`, en cada uno de los cuatro bordes (A: 4,08390 y 10,75170; B: 11,50390 y 3,33170) ± 1 ms, y en la costura del bucle (14,84 − 0,001 y 0,001), cada obrero visible está exactamente en una de las dos capas (ni en las dos ni en ninguna). En los bordes ± 1 ms, del lado de antes y de después la capa es la esperada: A `back` → `front` en la esquina derecha y `front` → `back` en la izquierda; B igual en sus bordes; en la costura A sigue en `back` y B en `front` (no parpadean al envolver). Se prueba con `plotMarked` y con `upperFloors` (con los de arriba presentes).
- 6.1–6.3 (soporte) — con `reduceMotion = true`, en los estados 0 a 6 y con `workerSeconds` 0, 5,9 y 11,95 (los mismos `frames` en los tres, `==`): cada cuadro es `==` a `workerStillFrame(id)` de su obrero; A está en `front`, B en `back` y 1 y 2 en `front`. Al pasar el crew a `reduceMotion = false` (sin otra acción), la llamada siguiente a `frames` da los de `workerFrameAt(id, workerSeconds)`; y al revés.
- En vivo — cambiar `crew.stage` (por ejemplo `structure` → `lowerFloors` → `structure`, y `roofAndGlass` → `inaugurated`) o `crew.workerSeconds` cambia los `frames` en la llamada siguiente, sin `update` ni montar el componente.
- Orden (dos del suelo en la misma capa) — A y B solo comparten capa en `back`, en `[3,33170; 4,08390)` y `[10,75170; 11,50390)`. En `s = 3,4` la capa `back` es `[A, B]` (A más arriba: `y` ≈ −11,0 contra ≈ −1,1) y en `s = 4,0` es `[B, A]` (≈ −10,8 contra ≈ −1,35): el orden depende de la `y`, no del `WorkerId`. En `s = 10,82` y `s = 11,42` (los mismos instantes + 7,42, envueltos) el orden se invierte igual (`[B, A]` y `[A, B]`). Los valores con "≈" son orientativos: el test compara contra las `position.dy` de `workerFrameAt`.
- Orden (los de arriba) — con `lowerFloors`, `bounceY` 1 y 1,05 y `s = 5,9` (A en P2, en `front`), la capa `front` es `[roof1, roof2, A]` (pies de 1 por encima de los de 2, que están en R, −8; 8,8 − 56; A en el suelo). En todos los estados de 0 a 6 y en las muestras `k / 100`, la `y` de pies (con la fórmula de la Descripción) de los `frames` de cada capa nunca baja de un cuadro al siguiente.

**Notas para tareas siguientes:** T17 dibuja `frames` en ese orden con los mismos pies (reusar el ayudante de pies). T18 no debe cambiar `frames`: sus tests siguen en verde sin tocarlos. T19–T21 se apoyan en que `frames` lee `crew` en cada llamada (criterio "En vivo").

**Estado:** [x] Hecho

**Decision log:**

- `frames` y la futura `render` (T17) comparten una sola lista privada, `_workers()`, de registros `(id, frame, feet)` ya filtrada y ordenada; `frames` es esa lista sin `id` ni `feet`. Los pies salen del ayudante privado `_feetOf(id, frame, stage)` (los del suelo en `position`; los de arriba en `position + (0; −roofWorkerHeight(stage)! · crew.bounceY)`), así no choca con `workerFeet` de `workers_component.dart` y el orden y el dibujo no pueden divergir.
- Orden: por `feet.dy` de menor a mayor; en caso de empate exacto (dos obreros que se cruzan a la misma `y`) se desempata por el índice de `WorkerId`, porque `List.sort` de Dart no es estable y así el orden no parpadea. Los criterios de orden no cambian: el desempate solo actúa con `y` iguales.
- `render` no se sobrescribe todavía (la de `PositionComponent` no dibuja nada); la agrega T17.
- Rojo: con un esqueleto que devolvía `frames` vacío fallaron 13 de 16 tests. Pasaron de entrada, como se esperaba, los bordes calculados (4,08390, 10,75170, 11,50390 y 3,33170), "1.2 / 4.2" (capas vacías) y "la `y` de pies nunca baja" (vacío). Mutaciones revertidas: (1) sin ordenar, fallan "En vivo", los dos órdenes explícitos y "la `y` de pies nunca baja"; (2) `stage != null` en vez de `stageHasGroundWorkers`, fallan "1.2 / 4.2" y "En vivo"; (3) sin el alto de los de arriba en los pies, falla "la `y` de pies nunca baja". Las tres se revirtieron y el archivo volvió a verde.
- Hallazgo: ignorar solo `bounceY` (usar 1) no hace fallar ningún test de T16, y es correcto: en la capa `front` los obreros del suelo tienen `y ≥ 0` y los de arriba `y ≤ 8,8 − 56 = −47,2`, así que el rebote (a lo sumo 4,4 px) nunca cambia el orden. Que `bounceY` mueva los pies lo prueban T17 (pies de 1 y 2 con 1 y 1,05) y T21.

**Outcome:**

- `lib/game/building/workers/worker_layer_component.dart`: `WorkerCrew` (`workerSeconds`, `stage`, `reduceMotion`, `bounceY`) y `WorkerLayerComponent({required layer, required crew})` con el getter `@visibleForTesting frames`, calculado en cada llamada sin cache ni `update`.
- `test/game/building/workers/worker_layer_component_test.dart`: 16 tests con un `FakeCrew` mutable y dos capas (`back` y `front`) sin juego montado (bordes calculados; 1.1 / 4.2; 4.1; 1.2 / 4.2; 3.1 / 3.2 / 4.5; 3.3 en el bucle y en los bordes ± 1 ms y la costura, con `plotMarked` y `upperFloors`; 6.1–6.3 cuadros fijos y cambio de `reduceMotion`; En vivo; A y B solo comparten capa detrás en las ventanas previstas; órdenes en 3,4 / 4,0 / 10,82 / 11,42; `[roof1, roof2, A]` con `lowerFloors` en 5,9 y `bounceY` 1 y 1,05; `y` de pies que nunca baja dentro de una capa).
- `flutter analyze` sin problemas; `flutter test` con 1129 tests en verde, corrido en tres partes con `--concurrency=1` (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 707; `test/ui`: 339).

## T17 — `WorkerLayerComponent`: dónde y cómo dibuja cada obrero

**Requisitos:** 1.8, 1.9, 2.3, 4.1, 7.3 (en escena: que la capa dibuje cada cuadro entero, en sus pies y con su chispa; el espejo y el rebote en sí los prueba T13, la chispa T14)
**Depende de:** T13, T14, T16 (T13 ya requiere T11 y T12)

**Descripción:**

`render` de `WorkerLayerComponent` (design.md, "`WorkerLayerComponent`") dibuja cada cuadro de `frames`, en ese orden, con `paintWorker(canvas, pies, frame)`, y si `frame.sparkle != null`, justo después de ese obrero, `paintSparkle(canvas, pies + Offset(±sparkleOffset.dx, sparkleOffset.dy), frame.sparkle!)` (x negativa si mira a la izquierda). Sin obreros visibles no hace ninguna llamada.

- **Pies.** Los del suelo en `frame.position`; los de arriba en `frame.position + Offset(0, −roofWorkerHeight(stage)! · crew.bounceY)` (la fórmula de T15). Salen del **mismo ayudante de pies de T16** que ordena `frames`: como `WorkerFrame` no lleva el `WorkerId`, `frames` y `render` comparten una sola lista privada de pares `(WorkerId, WorkerFrame)` ya filtrada y ordenada (`frames` es esa lista sin los ids), así el orden y el dibujo no pueden divergir. El ayudante no lleva el nombre `workerFeet` público sin prefijo si se exporta (choca con el de `workers_component.dart` hasta que T19 lo borra).
- **Rebote.** La capa no suma `frame.bob` a los pies: lo suma `paintWorker` (T13). La chispa no suma `bob`: solo hay chispa con `hammerDown`, y ahí `bob == 0` (invariante de T5–T6).
- **`bounceY` solo mueve a los de arriba**: los del suelo quedan en `frame.position` con cualquier `bounceY`.
- Sin transformaciones del canvas en `render` (ni `save` / `restore` propios): en esta tarea todo pasa por `paintWorker` y `paintSparkle` en coordenadas de la capa. Las transformaciones llegan en T18.

Tests en `test/game/building/workers/worker_layer_component_test.dart` (el de T16), con el `WorkerCrew` falso de T16, llamando `layer.render(spy)` sin montar el juego. Reglas:

- **Un solo ayudante de comparación**, en el archivo de test: `expectDraws(SpyCanvas spy, List<({Offset feet, WorkerFrame frame})> expected)`, que arma las llamadas esperadas con `callsOf` (`paintWorker(feet, frame)` y, si `frame.sparkle != null`, `paintSparkle(feet + (±13; −15), frame.sparkle!)`) y las compara con **toda** la lista `spy.calls` (incluidos `clipRect`, `save` y `restore`, no solo `shapes`), llamada por llamada: mismo método, mismo color ARGB (la chispa sale del mismo `progress`, así que su alfa coincide exacto) y bounds lado por lado con `closeTo` (1e-9), `null` en los dos o en ninguno. No se usa `expectSameCalls` (compara `Rect` con `==`, y los pies de arriba calculados en el test pueden diferir en el último bit del orden de operaciones del código). Así se prueban a la vez pies, orden, chispa justo después de su obrero y que no haya llamadas de más.
- Los pies esperados se toman siempre de `workerFrameAt(id, s).position` (o `workerStillFrame`), nunca de los números redondeados: (24,1; 29,6) de B en t = 0 es orientativo. Los valores concretos de design.md se comprueban aparte sobre esos pies con `closeTo` (1e-6 si son exactos, como (0; −41,6), R y Q1; nunca `==` de `Offset`).
- La chispa se reconoce como una llamada `drawPath` cuyo **RGB** es el de `workerSparkle` (el alfa varía con `progress`) y que **no está dentro del tramo de llamadas de un obrero**: el tramo de cada obrero es el que se ubica en `spy.calls` con `callsOf(paintWorker(feet, frame))` / `indexOfRun`. El RGB solo no alcanza: `SceneColors.workerHelmet` y `SceneColors.workerSparkle` son el mismo amarillo (#FFC83D) y `paintWorker` rellena el casco con `drawPath`, así que cada obrero dibujado ya trae un `drawPath` en ese RGB dentro de su tramo. Tampoco se cuentan `drawPath` a secas, porque `paintWorker` usa caminos (casco, recortes).
- Los instantes con chispa, espejo o rebote se eligen con una guarda que lo comprueba en el cuadro (`sparkle != null`, `facing == left`, `bob ≤ −0,4`…), así el test no pasa por casualidad con otro cuadro. Inicios de parada calculados igual que el código (T2, T7), nunca los redondeos.

**Criterios de aceptación (trazados desde requirements.md):**

- Suelo — en t = 0 con `plotMarked` (`bounceY` 1): la capa `back` dibuja exactamente a A en `workerFrameAt(groundA, 0).position`, que es (0; −41,6) (`closeTo`, 1e-6), y la `front` exactamente a B en `workerFrameAt(groundB, 0).position` (≈ (24,1; 29,6)); ninguna de las dos tiene chispa (ningún `drawPath` en el RGB de `workerSparkle` fuera del tramo de `paintWorker` de su obrero; el casco, del mismo RGB, queda dentro del tramo). Con `bounceY = 1,05` las llamadas son las mismas (el rebote no mueve a los del suelo).
- 1.8 / 1.9 / 2.3 / 7.3 (todo el bucle, suelo) — con `plotMarked` y en cada muestra `k / 100` (k = 0…1483), cada capa dibuja (`expectDraws`) sus `frames`, en ese orden, cada uno en `frame.position`, con su chispa si la tiene. El test comprueba además que el barrido incluyó cuadros que caminan mirando a la izquierda, cuadros con `bob ≤ −1,0`, cuadros `hammerUp` y cuadros con chispa mirando a cada lado (si no, la cobertura es decorativa).
- Orden (dos en la misma capa) — con `plotMarked`, en `s = 3,4` la capa `back` dibuja `[A, B]` y en `s = 4,0` `[B, A]` (los órdenes de T16): `expectDraws` con esa lista explícita de ids.
- 1.9 (la capa no suma el rebote) — en una muestra donde A camina con `bob ≤ −1,0` (guarda), la primera llamada con `Paint` de su dibujo (la sombra, `drawOval` en `workerShadow`) tiene el centro en `position + (±1,4·1,35; 0,2·1,35 + bob)` (±0,01; signo de x según la mirada): el `bob` está sumado una sola vez.
- 2.3 (chispa del lado al que mira) — con `plotMarked`, en `s = s_P2 + 0,35` (A en P2 mirando a la izquierda, `front`) la capa `front` tiene exactamente una chispa (un solo `drawPath` en el RGB de `workerSparkle` fuera del tramo de `paintWorker` de A; el casco de A queda dentro del tramo y no cuenta), inmediatamente después de la última llamada de ese tramo, con bounds centrados en `position_A + (−13; −15)` (±0,01); en `s = s_P3(B) + 0,35` con `s_P3(B) = 11,91446… − groundBOffsetSeconds` (B en P3 mirando a la derecha, `back`) la capa `back` la tiene centrada en `position_B + (13; −15)`. Guardas: en los dos cuadros `sparkle != null`, `pose == hammerDown` y `bob == 0`.
- 4.1 (alto de los de arriba) — con `upperFloors` en `s = 1,25` (obrero 2 en R martillando con chispa, guarda), con `bounceY = 1` y `1,05`, la capa `front` es `[roof1, roof2, B]` (`expectDraws`; B en el costado delantero izquierdo, en su `position`); los pies del obrero 2 son (−8; −79,2) con `bounceY = 1` y (−8; −83,6) con `1,05` (`closeTo`, 1e-6; R + (0; −88 · bounceY)), y su chispa está centrada en esos pies + (13; −15) (≈ (5; −94,2) y (5; −98,6), ±0,01): la chispa sube con su obrero.
- 4.1 (los tres estados con obreros arriba) — con `lowerFloors`, `upperFloors` y `roofAndGlass`, `bounceY` 1 y 1,05, en `s = 5,9`: la capa `front` dibuja `[roof1, roof2, A]` (orden de T16) con `expectDraws`, los de arriba en `position + (0; −roofWorkerHeight(stage)! · bounceY)` (56, 88 y 84) y A en su `position` con su chispa (A en P2: guarda `sparkle != null`).
- Nada que dibujar — con `inaugurated` y con `stage == null`, con `reduceMotion` `false` y `true`, `render` de las dos capas no hace ninguna llamada (`spy.calls` vacío).
- Sin transformaciones (válido hasta T18) — en todas las llamadas anteriores, `spy.calls` no tiene `translate`, `scale`, `transform`, `rotate` ni `skew`.

**Notas para tareas siguientes:** T18 cambia cómo se dibuja cada obrero (`save` + `translate(pies.x, pies.y + bob)` + `scale(−1, 1)` si mira a la izquierda + `drawPicture` + `restore`), así que reescribe **solo** el ayudante `expectDraws` para esperar esa secuencia por obrero (con `SpyCanvas` ampliado para guardar los argumentos de `translate` y `scale`) y quita el criterio "Sin transformaciones"; los criterios de arriba siguen iguales, porque se expresan como listas de (pies, cuadro). El criterio "1.9 (la capa no suma el rebote)" pasa a mirar el `translate` (`pies.y + bob`, una sola vez) en vez de la sombra. La chispa debe seguir dibujándose con `paintSparkle` **fuera** del bloque transformado (después del `restore`), en coordenadas de la capa: así los criterios de chispa (RGB fuera del tramo del obrero, centro ±0,01) valen sin cambios; en T18 el tramo de cada obrero pasa a ser su bloque `save` … `restore` (el casco queda dentro del `Picture` y no aparece en `spy.calls`).

**Estado:** [x] Hecho

**Decision log:**

- `render` recorre la misma lista privada `_workers()` de T16 (ya filtrada y ordenada, con los pies de `_feetOf`) y, por obrero, llama a `paintWorker(canvas, pies, cuadro)` y, si `frame.sparkle != null`, a `paintSparkle(canvas, pies + (±13; −15), progress)` (x negativa mirando a la izquierda). No suma `bob` (lo suma `paintWorker`), no usa transformaciones del canvas ni `save` / `restore` propios.
- `expectDraws` compara toda la lista `spy.calls` llamada por llamada (método, ARGB y bounds lado por lado). La tolerancia es 1e-9, salvo en `drawPath`, donde es 1e-5: `Path.getBounds()` devuelve float32 (como ya se vio en T13 y T14) y los pies de los obreros de arriba calculados en el test pueden diferir en el último bit de los de la capa. La firma usa el tipo de registro explícito `List<({Offset feet, WorkerFrame frame})>` (un `typedef` privado en una función pública daba el aviso `library_private_types_in_public_api`).
- El criterio "Sin transformaciones (válido hasta T18)" se comprueba en todas las llamadas: el ayudante `_render` de los tests dibuja la capa en un `SpyCanvas` nuevo y verifica que no haya `translate`, `scale`, `transform`, `rotate` ni `skew`. T18 debe quitar esa verificación de `_render` junto con el criterio.
- Hueco de la especificación encontrado y corregido: la regla original reconocía la chispa solo por el RGB de `workerSparkle`, pero `SceneColors.workerHelmet` (`crane`) y `workerSparkle` son el mismo amarillo (#FFC83D) y `paintWorker` rellena el casco con `drawPath`. Con esa regla fallaban "Suelo" (el casco contaba como chispa) y "2.3" (dos llamadas en vez de una). El planner corrigió la regla en T17 y T18: la chispa es un `drawPath` en ese RGB fuera del tramo `callsOf(paintWorker(pies, cuadro))` de cada obrero. Los tests la aplican con `_sparklesOf(spy, obreros)`, que ubica cada tramo con una búsqueda de tramo contiguo con bounds a 1e-5 (como `indexOfRun`, pero tolerante, para los pies de arriba).
- Rojo: sin `render` (la de `PositionComponent` no dibuja) fallaron 7 de los 9 tests nuevos por la razón esperada (ninguna llamada); pasaron de entrada "los inicios de parada" (cálculo del test) y "nada que dibujar" (vacío).
- Mutaciones revertidas: (1) un `canvas.translate(0, 0)` antes de cada obrero hace fallar los 7 tests que dibujan; (2) sumar `frame.bob` a los pies en `render` hace fallar 6 (suelo, todo el bucle, orden, 1.9 y los dos de arriba); no falla "2.3", como se espera, porque sus cuadros tienen `bob == 0`; (3) ignorar `bounceY` (usar 1) en `_feetOf` hace fallar los dos tests de los obreros de arriba (con `bounceY = 1,05`), que es donde T16 no podía detectarlo. Las tres se revirtieron y el archivo volvió a verde.

**Outcome:**

- `lib/game/building/workers/worker_layer_component.dart`: `render` dibuja cada obrero visible de la capa en sus pies, en el orden de `frames`, con su chispa justo después y del lado al que mira, sin transformaciones del canvas.
- `test/game/building/workers/worker_layer_component_test.dart`: ayudantes `expectDraws`, `_render` y `_sparklesOf`, y grupo "render (T17)" con 9 tests (inicios de parada calculados; suelo en t = 0 con `bounceY` 1 y 1,05; todo el bucle con cobertura comprobada; orden en 3,4 y 4,0; 1.9 con la sombra mirando a cada lado; 2.3 chispa del lado al que mira justo después del obrero; alto del obrero 2 y su chispa con `bounceY` 1 y 1,05; los tres estados con obreros arriba; nada que dibujar).
- `flutter analyze` sin problemas; `flutter test` con 1138 tests en verde, corrido en tres partes con `--concurrency=1` (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 716; `test/ui`: 339).

## T18 — `WorkerLayerComponent`: figuras grabadas una vez y liberadas

**Requisitos:** 8.1 (soporte: el dibujo por figura grabada que pide design.md; los 60 fps se miden a mano en T23), 1.9, 7.3 (en escena: que la figura grabada reproducida con `translate` + `scale` se vea igual que `paintWorker` con su espejo y su rebote)
**Depende de:** T17 (que ya requiere T11–T14 y T16)

**Descripción:**

Rendimiento (design.md, "Dibujo", Rendimiento). En `WorkerLayerComponent`:

- **Figuras grabadas.** Un mapa privado `Map<WorkerPose, Picture>` con como mucho dos claves: `WorkerPose.walk` (brazo abajo, la usan `walk` y `hammerDown`, que T11 dibuja igual) y `WorkerPose.hammerUp`. Cada figura se graba la primera vez que un cuadro visible la necesita (no en el constructor ni en `onLoad`: sin obreros visibles no se graba nada), con `PictureRecorder` y `paintWorker(Canvas(recorder), Offset.zero, WorkerFrame(position: Offset.zero, facing: right, pose: <clave>, bob: 0, layer: frame.layer, sparkle: null))`: en el origen, mirando a la derecha y sin rebote. Se expone `@visibleForTesting Map<WorkerPose, Picture> get pictures` (no modificable), como `StagePictureComponent.pictures`.
- **`render`.** Para cada par `(id, frame)` de la lista ordenada de T16–T17, con los mismos pies del ayudante de T16: `save`; `translate(pies.dx, pies.dy + frame.bob)`; `scale(−1, 1)` solo si `frame.facing == left` (con los dos argumentos: `scale(−1)` solo sería escala uniforme −1 y daría vuelta también la y); `drawPicture(pictures[clave])`; `restore`. Después del `restore`, si `frame.sparkle != null`, `paintSparkle(canvas, pies + Offset(±sparkleOffset.dx, sparkleOffset.dy), frame.sparkle!)` en coordenadas de la capa, fuera del bloque transformado (como en T17: la chispa no suma `bob` y su x se espeja a mano). `render` ya no llama a `paintWorker` directamente.
- **`onRemove`.** `dispose` de cada `Picture`, vaciar el mapa y `super.onRemove()`, como `StagePictureComponent`. Si la capa vuelve a dibujar, graba figuras nuevas (nunca usa una liberada).
- **`SpyCanvas`** (`test/game/building/stages/spy_canvas.dart`): `Shape` gana un campo `args` (`List<Object?>`, por defecto `const []`) con los `positionalArguments` de la llamada, para todas las llamadas. Así se leen los argumentos de `translate` y `scale` y el `Picture` de `drawPicture`. Se agrega como parámetro opcional al final del constructor; no cambia ningún uso actual.
- **Tests de T17** (`worker_layer_component_test.dart`), con el mismo significado:
  - Se reescribe **solo** el ayudante `expectDraws`, que pasa a recibir también la capa (`expectDraws(SpyCanvas spy, WorkerLayerComponent layer, List<({Offset feet, WorkerFrame frame})> expected)`; sus llamadas cambian solo en ese argumento). Por obrero espera, en orden: `save`; `translate` con `args` `closeTo` (1e-9) a `(feet.dx, feet.dy + frame.bob)`; `scale` con `args` exactamente `[−1.0, 1.0]` si y solo si mira a la izquierda; `drawPicture` cuyo `args.first` es `identical` a `layer.pictures[clave de frame.pose]`; `restore`; y si `frame.sparkle != null`, las llamadas de `callsOf(paintSparkle(feet + (±13; −15), frame.sparkle!))` comparadas como en T17 (método, ARGB y bounds `closeTo` 1e-9). Se compara contra **toda** `spy.calls`, sin llamadas de más.
  - Se borra el criterio "Sin transformaciones (válido hasta T18)" de T17.
  - "1.9 (la capa no suma el rebote)" pasa a mirar el `translate` de A en vez de la sombra: `args` = `(position.dx, position.dy + bob)` (±1e-9), con la misma guarda `bob ≤ −1,0`; el `bob` está sumado una sola vez (y no está en `position`).
  - Los demás criterios de T17 (suelo, todo el bucle, orden, chispa, alto de los de arriba, los tres estados, nada que dibujar) no cambian de texto: se expresan como listas de (pies, cuadro) y pasan por el nuevo `expectDraws`. La regla de T17 para reconocer la chispa (`drawPath` en el RGB de `workerSparkle` fuera del tramo del obrero) se mantiene, con el tramo de cada obrero ahora igual a su bloque `save` … `restore`; el casco amarillo queda dentro del `Picture` y no aparece en `spy.calls`. Los tests de T16 (`frames`) no se tocan.
  - Se anota en el Decision log de T18 qué tests de T17 cambiaron.
- **Ayudante de píxeles.** El de T11 se mueve de `paint_worker_test.dart` a `test/game/building/workers/worker_pixels.dart` (sin cambiar su comportamiento) y lo importan `paint_worker_test.dart` y `worker_layer_component_test.dart`. Para comparar la capa con `paintWorker` se rasterizan las dos cosas con la misma transformación exterior (los pies del cuadro en el centro de la imagen, `scale(10)`).

**Criterios de aceptación (trazados desde requirements.md):**

- `SpyCanvas` — `translate(3, −4)` queda registrado con `args` `[3.0, −4.0]`, `scale(−1, 1)` con `[−1.0, 1.0]` y `drawPicture(p)` con `args.first` `identical` a `p`; `bounds` y `paint` siguen `null` en las tres. Los tests existentes que usan `SpyCanvas` pasan sin tocarlos.
- 8.1 (soporte: dos figuras, grabadas una vez) — con `upperFloors` (cuatro obreros), `bounceY` 1, renderizando las dos capas en cada muestra `k / 100` (k = 0…1483, más que las 100 pasadas del bucle, golpes incluidos): la capa `front` termina con exactamente dos figuras (`walk` y `hammerUp`: los de arriba martillan en `front`) y la `back` con una o dos; las claves están siempre en {`walk`, `hammerUp`}; cada `Picture` del mapa es `identical` al de la primera vez que apareció esa clave (no se vuelve a grabar), y cada `drawPicture` registrado usa uno de ellos. Cada obrero visible es exactamente un `drawPicture` (cantidad de `drawPicture` = cantidad de `frames`) y `render` no hace ninguna llamada con `Paint` salvo las chispas (RGB de `workerSparkle`).
- 8.1 (soporte: nada se graba sin obreros) — con `inaugurated` y con `stage == null`, después de `render`, `pictures` está vacío.
- 8.1 (soporte: se liberan) — después de grabar las dos figuras, `onRemove()` deja cada `Picture` grabado con `debugDisposed == true` y `pictures` vacío. Un `render` posterior con obreros visibles graba figuras nuevas: ningún `drawPicture` usa un `Picture` liberado (`debugDisposed == false` y no `identical` a los anteriores).
- 1.9 / 7.3 (la figura grabada se ve igual, píxeles) — para cuatro cuadros de A con `plotMarked`, elegidos con guarda: caminando mirando a la izquierda con `bob ≤ −1,0`; caminando mirando a la derecha con `bob ≤ −1,0`; `hammerUp` mirando a la izquierda; `hammerDown` con chispa mirando a la izquierda. La imagen de `layer.render` (con un crew cuyo `workerSeconds` da ese cuadro) y la de `paintWorker(canvas, frame.position, frame)` seguida de su `paintSparkle` (si hay chispa) dan el mismo píxel (RGBA exacto; los puntos de solo sombra, alfa 0x21 ±2) en cada punto de muestra de T11 (y de T12 en `hammerUp`), llevado a píxeles como pies + (±x·1,35; y·1,35 + `bob`) (x negativa mirando a la izquierda), y en el centro de la chispa. Así se prueba que `translate` va antes que `scale`, que el espejo es sobre la vertical de los pies y que el rebote se suma una vez, con la figura de verdad y no solo con los argumentos.
- Los criterios de T17, con los cambios de la Descripción, siguen en verde (pies, orden, espejo, rebote, alto de los de arriba, chispa del lado al que mira y fuera del bloque transformado, nada que dibujar), y los de T16 sin tocarlos.

**Estado:** [x] Hecho

**Decision log:**

- `render` recorre la misma lista `_workers()` de T16–T17 y, por obrero, hace `save`; `translate(pies.dx, pies.dy + bob)`; `scale(−1, 1)` solo si mira a la izquierda; `drawPicture` de la figura de su pose; `restore`; y después, fuera del bloque, la chispa con `paintSparkle` en coordenadas de la capa (sin cambios respecto de T17). Las figuras se graban con `_pictureOf(frame)` mediante `putIfAbsent` sobre el mapa privado `_pictures` (claves `walk`, que usan `walk` y `hammerDown`, y `hammerUp`), en el origen, mirando a la derecha, sin rebote y sin chispa; `pictures` devuelve `Map.unmodifiable`, y `onRemove` libera cada figura, vacía el mapa y llama a `super`, como `StagePictureComponent`.
- `SpyCanvas`: `Shape` gana el parámetro opcional final `args` (por defecto `const []`), que `noSuchMethod` llena con una copia no modificable de `positionalArguments` en todas las llamadas. El test de `SpyCanvas` se agregó al grupo "SpyCanvas" de `paint_worker_test.dart`, donde ya estaba el de `drawLine`.
- Tests de T17 que cambiaron (`worker_layer_component_test.dart`):
  - `expectDraws` recibe la capa y espera, por obrero, `save`, `translate` (1e-9), `scale` `[−1.0, 1.0]` si y solo si mira a la izquierda, `drawPicture` `identical` a `layer.pictures[clave]`, `restore` y las llamadas de la chispa. Para los bounds de la chispa se mantiene la tolerancia de T17: 1e-9, salvo `drawPath`, con 1e-5 (`Path.getBounds()` es float32 y los pies de arriba calculados en el test pueden diferir en el último bit); "comparadas como en T17" se interpretó así.
  - `_render` ya no verifica la ausencia de transformaciones; se borró el criterio "Sin transformaciones".
  - "1.9 (la capa no suma el rebote)" lee los `args` del primer `translate` (A es el primero de su capa por la guarda): `(position.dx, position.dy + bob)` con 1e-9.
  - `_workerRuns` ubica el tramo de cada obrero como el bloque `save` … `restore` cuyo `translate` coincide con sus pies más su `bob` (1e-5); `_sparklesOf` lo usa sin otro cambio. El test de 2.3 usa `_workerRuns` en lugar de `indexOfRun` con el tramo de `paintWorker` para comprobar que la chispa va justo después del bloque. Se quitaron `_sameCall` y `_runStart`, que ya no se usan.
  - Las llamadas a `expectDraws` cambian solo en el argumento de la capa; los textos de los criterios no cambian.
- Ayudante de píxeles: `WorkerPixels` se movió a `test/game/building/workers/worker_pixels.dart` con el mismo comportamiento de `of`, `at` y `alphaAt`, y se le agregaron `ofPainter(paint, feet:)` (rasteriza cualquier dibujo con la misma transformación exterior y los pies dados en el punto de los pies de la imagen) y `atLayer(offset)` (píxel a `offset` px de capa desde los pies). Los puntos de muestra de T11–T12 (`workerArmDownSamples`, `workerArmUpSamples`, `workerShadowOnlySample`) también se movieron allí y los usan los dos archivos de test, para no duplicarlos.
- La prueba de píxeles agrega una guarda: A es el único obrero de su capa en el instante elegido, así la imagen de `layer.render` no incluye a B y se compara solo con `paintWorker` de A. Además exige que más de la mitad de los puntos sean opacos y que el centro de la chispa tenga alfa > 0, para que la comparación no pase con dos imágenes vacías.
- Rojo: con un `pictures` provisorio vacío y el `render` de T17, fallaron 9 tests por la razón esperada (los 7 de T17 que dibujan esperaban `save` y encontraban `drawOval`; "2.3" no encontraba el bloque; "dos figuras" y "se liberan" no encontraban `drawPicture` ni figuras). El test de `SpyCanvas` falló al compilar por falta de `args`. Pasaron de entrada, como se esperaba, las cuatro pruebas de píxeles (el `render` de T17 ya se veía igual que `paintWorker`) y "nada se graba sin obreros" (mapa vacío).
- Mutaciones revertidas: (1) `scale` antes de `translate` hace fallar las tres pruebas de píxeles mirando a la izquierda, además de cuatro tests de T17; (2) `translate` sin `bob` hace fallar las dos pruebas de píxeles con `bob ≤ −1,0` y seis de T17 (incluido "1.9"); (3) volver a grabar la figura en cada `render` hace fallar "dos figuras, grabadas una vez" y cuatro tests de T17 (el `drawPicture` ya no es `identical` al de `pictures` en las capas con dos obreros); (4) `onRemove` sin `dispose` hace fallar "se liberan"; (5) grabar las dos figuras en el constructor hace fallar "nada se graba sin obreros"; (6) dibujar la chispa dentro del bloque, antes del `restore`, hace fallar la prueba de píxeles con chispa y cuatro tests de T17. Las seis se revirtieron y el archivo volvió a verde.

**Outcome:**

- `lib/game/building/workers/worker_layer_component.dart`: cada obrero se dibuja reproduciendo una de dos figuras grabadas una sola vez (brazo abajo y brazo arriba), con `translate` a sus pies más el rebote y `scale(−1, 1)` si mira a la izquierda; la chispa sigue en coordenadas de la capa; `onRemove` libera las figuras.
- `test/game/building/stages/spy_canvas.dart`: `Shape.args` con los argumentos posicionales de cada llamada.
- `test/game/building/workers/worker_pixels.dart` (nuevo): `WorkerPixels` (movido desde `paint_worker_test.dart`, con `ofPainter` y `atLayer`) y los puntos de muestra de T11–T12.
- `test/game/building/workers/paint_worker_test.dart`: importa el ayudante movido; nuevo test de `SpyCanvas` (`translate`, `scale`, `drawPicture`).
- `test/game/building/workers/worker_layer_component_test.dart`: `expectDraws`, `_render`, `_workerRuns` y los tests "1.9" y "2.3" adaptados; grupo "recorded figures (T18)" con 7 tests (dos figuras grabadas una vez; nada se graba sin obreros; se liberan y se graban nuevas; cuatro comparaciones de píxeles con `paintWorker`).
- `flutter analyze` sin problemas; `flutter test` con 1146 tests en verde, corrido en tres partes con `--concurrency=1` (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 724; `test/ui`: 339).

## T19 — `BuildingComponent`: las dos capas reemplazan a `WorkersComponent`

**Requisitos:** 1.1, 1.2, 3.1, 3.2, 4.1, 4.2, 6.4 (en escena: que el edificio tenga las dos capas con sus prioridades y les pase su estado; qué obrero va en qué capa y dónde ya lo prueban T16–T18; el reloj por etapa es T20 y el alto con rebote, T21)
**Depende de:** T18 (que ya requiere T16 y T17)

**Descripción:**

Un solo ciclo TDD aunque toque varios archivos: el test rojo son las pruebas nuevas de `building_component_test.dart` (no compilan sin `backWorkers` / `frontWorkers`), la implementación es el cambio en `building_component.dart`, y lo demás es migración obligada en el mismo ciclo (al sacar `workers` de `BuildingComponent` dejan de compilar los tests de `habit_site_component_test.dart`, y `workers_component.dart` queda sin uso). No se parte: un estado intermedio con las dos implementaciones dibujaría a los obreros dos veces.

1. **`BuildingComponent implements WorkerCrew`** (design.md, "`BuildingComponent` (cambios)"):
   - `@visibleForTesting backWorkers` (`WorkerLayer.back`, prioridad −2) y `frontWorkers` (`WorkerLayer.front`, prioridad 1), con `crew: this`, creadas una sola vez por edificio y agregadas en `onLoad` para todos los estados (también sin etapa y en `inaugurated`). Como `this` no se puede usar en la lista de inicialización del constructor, se crean en campos `late final` (por ejemplo `late final backWorkers = WorkerLayerComponent(layer: WorkerLayer.back, crew: this)..priority = -2;`), que se crean al primer uso; `onLoad` las agrega junto a `stagePicture` y la grúa. `showStage` no las toca.
   - `workerSeconds`: campo privado que empieza en 0. En esta tarea `update(dt)` lo avanza **siempre**: `(_workerSeconds + dt) % workerLoopSeconds` (el freno por etapa lo agrega T20; no se adelanta acá).
   - `reduceMotion`: pasa a ser un campo simple (`@override bool reduceMotion = false;`) que las capas leen en cada render; sale el reenvío a `_workers`. `HabitSiteComponent` no cambia (ya lo asigna al crear el edificio y en vivo).
   - `bounceY`: devuelve 1 (T21 lo guarda en `setBounce`). `setBounce` sigue escalando solo `stagePicture`.
   - Sale `workers`, `_workers`, `_newWorkers`, el import de `workers_component.dart` y su manejo en el constructor, `showStage` y `onLoad`. Actualizar los comentarios de la clase y de `reduceMotion` (hoy hablan de "pose a" y de "workers creados después").
   - Liberar figuras: no hace falta código. Las capas no se quitan nunca por etapa; cuando se quita el edificio entero, Flame llama al `onRemove` de cada capa, que libera sus `Picture` (T18).
2. **Se borran** `lib/game/building/workers_component.dart` y `test/game/building/workers_component_test.dart`, y `SceneColors.workerInk` (`lib/game/terrain/scene_colors.dart`), que queda sin uso en `lib/` (el `paintWorker` nuevo nunca lo usa, T11–T12; no está en `context/design-system.md`). Confirmar con `rg workerInk lib test context` antes de borrarlo. Al borrarlo se ajusta el comentario de `scene_colors.dart` que lo nombra (hoy dice que `[workerInk]` es solo para el `paintWorker` viejo).
   - **`test/game/building/workers/paint_worker_test.dart` (T11–T12) se migra:** usa `SceneColors.workerInk` en dos `expect(used, isNot(contains(argb(SceneColors.workerInk))))` ("7.1 $pose fills only with the worker colors", ~67, y "7.1 hammerUp uses the body colors plus the hammer, no ink", ~276). Se reemplaza por `SceneColors.lampPost` en los dos: `workerInk` es un alias de `lampPost` (mismo color `0xFF2B231D`), así que el test sigue probando lo mismo (el obrero nuevo no usa la tinta del viejo). Ningún otro cambio en ese archivo; se anota en el Decision log.
3. **Cómo se miran los obreros en los tests.** Siempre por `frames` de las dos capas, nunca por llamadas a `paintWorker` (desde T18 la capa dibuja con `drawPicture`). Como `WorkerFrame` no lleva el `WorkerId`, "las capas tienen a X" es que en la unión de `backWorkers.frames` y `frontWorkers.frames` hay exactamente un cuadro `==` a `workerFrameAt(X, b.workerSeconds)` (o `workerStillFrame(X)` con reducir movimiento), leyendo `b.workerSeconds` en ese momento (la regla de `==` de T16). Nunca se supone un valor absoluto del reloj en tests montados: `tester.pump()` y el montaje pueden hacer correr `update`. Nunca `pumpAndSettle`.
4. **Tests reescritos con el mismo significado.**
   - `test/game/building/building_component_test.dart`:
     - "1.1 mounted, its only child is the stage picture at (0, 0)" → hijos `[backWorkers, stagePicture, frontWorkers]` en `inaugurated`, `stagePicture` en (0, 0); el resto del test (render de cada etapa con su `SpyCanvas` local) igual. Se renombra.
     - Grupo `workers`: "6.1 / 6.2 workers from plot marked to roof and glass" → con `showStage` por `null` y los 8 estados, las mismas dos capas (`identical`) siempre entre los hijos y la cantidad de cuadros que piden los criterios; "6.1 / 6.2 workers from the start, or none" → construido con `excavation` tiene A y B, con `inaugurated` no tiene cuadros, y en los dos están las dos capas; "6.1 the same loop goes on between stages" → las mismas capas (`identical`) después de `structure` → `lowerFloors` → `inaugurated` → `roofAndGlass` (que el reloj no se reinicie es T20, 5.2); "6.5 the workers stay in place after 10 s" se borra (la feature lo contradice: ahora caminan); "drawn after the stage and the crane, without bounce" → la prueba de prioridades de abajo, y conserva que `setBounce(1,012, 1,05)` deja `backWorkers.scale` y `frontWorkers.scale` en (1, 1).
     - Grupo `reduce motion`: los tres tests pasan a mirar `frames` (criterio 6.4 de abajo, a nivel de edificio).
     - El test de la grúa "drawn before the stage" no cambia (compara índices, no la lista entera).
   - `test/game/plot/habit_site_component_test.dart`: sale el import de `workers_component.dart`. "8.2 turning it on and off reaches the saved building" (~275), "8.2 already on at mount, the building is born with it" (~295) y la línea `building.workers!.reduceMotion` de "8.1 creating the habit plays the reduced start" (~385) pasan a `building.reduceMotion` y a `frames`; `expectEmpty` (~771) pasa a "las dos capas sin cuadros"; "5.3 the plot is marked when the truck unloads" (~840) pasa a "las capas tienen a A y B". Los nombres de los tests (que citan criterios de otra spec) no cambian.
   - En el Decision log se anota qué tests se reescribieron o borraron y por qué.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.1 / 3.2 — montado con `structure` (tiene grúa), `b.children.toList()` es `[backWorkers, crane, stagePicture, frontWorkers]` y sus prioridades son −2, −1, 0 y 1; con `plotMarked` y con `inaugurated` (sin grúa), `[backWorkers, stagePicture, frontWorkers]`. Después de `setBounce(1,012, 1,05)`, `backWorkers.scale` y `frontWorkers.scale` siguen en (1, 1).
- 1.1 / 4.2 — montado y pasando por `showStage` con cada estado de `plotMarked` a `structure` (0 a 3), la unión de los `frames` de las dos capas tiene exactamente dos cuadros, uno `==` a `workerFrameAt(groundA, b.workerSeconds)` y otro a `workerFrameAt(groundB, b.workerSeconds)`. También construido directamente con `excavation`.
- 4.1 — con `lowerFloors`, `upperFloors` y `roofAndGlass` (4 a 6), la unión tiene exactamente cuatro cuadros: los de `groundA`, `groundB`, `roof1` y `roof2` con `b.workerSeconds`, cada uno una sola vez.
- 1.2 / 4.2 — con `inaugurated` (por `showStage` y construido así) y sin etapa (`showStage(null)` y construido sin etapa), las dos capas están entre los hijos y sus `frames` están vacíos. Las mismas dos capas (`identical` a las del principio) siguen después de `showStage` por `null` y los 8 estados, en ese orden y de vuelta (por ejemplo `roofAndGlass` → `inaugurated` → `roofAndGlass`), y no aparece ningún otro `WorkerLayerComponent` (`children.whereType<WorkerLayerComponent>()` tiene siempre dos).
- Reloj (soporte de 6.4; el freno por etapa es T20) — un `BuildingComponent` recién creado tiene `workerSeconds == 0`; montado con `plotMarked`, `update(0,5)` deja `workerSeconds` en el valor anterior + 0,5 (envuelto, `closeTo` 1e-9) y los `frames` pasan a los de `workerFrameAt(id, workerSeconds)` con el valor nuevo.
- 6.4 (edificio) — con `structure`: `b.reduceMotion = true` → en la llamada siguiente los `frames` de las dos capas son exactamente `workerStillFrame(groundA)` y `workerStillFrame(groundB)` (A en `front`, B en `back`), también después de `update(0,5)`; sigue así después de `showStage(inaugurated)` → `showStage(roofAndGlass)` (ahora con `roof1` y `roof2` fijos); con un edificio sin etapa, `reduceMotion = true` y después `showStage(plotMarked)` da los cuadros fijos; con `reduceMotion = true` y luego `false` antes de `showStage(plotMarked)`, los cuadros son los de `workerFrameAt(id, b.workerSeconds)`.
- 6.4 (en vivo, `HabitSiteComponent`) — con el hábito guardado de 3 días: al poner `true` en `reduceMotionProvider` y hacer `tester.pump()`, `building.reduceMotion` es `true` y, después de `game.update(0,5)`, los `frames` son los de `workerStillFrame`; al poner `false` y `tester.pump()`, `building.reduceMotion` es `false` y, después de `game.update(0,5)`, los `frames` son los de `workerFrameAt(id, building.workerSeconds)` y `workerSeconds` avanzó 0,5 (envuelto). Con la opción activa al montar, `building.reduceMotion` es `true` y los `frames` son los fijos desde el primer frame. Al crear el hábito con la opción activa, en cuanto `building.stage` es `plotMarked`, `building.reduceMotion` es `true` y los `frames` son los fijos.
- Escena sin obreros / con obreros (`HabitSiteComponent`) — mientras el edificio está vacío (`expectEmpty`), las dos capas no tienen cuadros; cuando el camión descarga y queda `plotMarked`, tienen a A y B.
- Limpieza — no existen `lib/game/building/workers_component.dart` ni `test/game/building/workers_component_test.dart`; `rg "workers_component|WorkersComponent|workerPoseAt|stageHasWorkers\b|WorkerPose\.(a|b)\b|workerInk" lib test` no encuentra nada (no se busca `workerFeet` a secas: el ayudante de pies de T16–T18 puede llamarse `_workerFeet`); `flutter analyze` sin issues y `flutter test` en verde.

**Notas para tareas siguientes:** T20 cambia solo `update` (freno con `stageHasGroundWorkers(stage)`); el criterio "Reloj" de esta tarea (con `plotMarked`) sigue valiendo. T21 cambia `bounceY` y `setBounce`; el criterio de que las capas no se escalan sigue valiendo. T22 usa los mismos ayudantes de `frames` en `habit_site_component_test.dart`: conviene dejarlos en el archivo como funciones (por ejemplo `framesOf(building)` y `expectCrew(building, ids)`) para reusarlos.

**Estado:** [x] Hecho

**Decision log:**

- `BuildingComponent implements WorkerCrew`: `backWorkers` (prioridad −2) y `frontWorkers` (prioridad 1) son campos `late final` con `crew: this`, creados una sola vez y agregados en `onLoad` para todos los estados, en el orden `backWorkers`, `stagePicture`, grúa (si hay) y `frontWorkers`; `showStage` solo maneja el dibujo y la grúa. `stage` pasa a llevar `@override` (lo pide la interfaz). `workerSeconds` es un campo privado que empieza en 0 y `update(dt)` lo avanza siempre con `%` (el freno por etapa es de T20). `reduceMotion` es un campo simple; `bounceY` devuelve 1 (lo cambia T21). Se actualizaron los comentarios de la clase y de `reduceMotion`.
- Se borraron `lib/game/building/workers_component.dart`, `test/game/building/workers_component_test.dart` (14 tests del obrero viejo) y `SceneColors.workerInk`, con su mención en el comentario de `scene_colors.dart`. Antes de borrarlo, `rg workerInk lib test context` mostró dos usos en `paint_worker_test.dart` que la tarea original no preveía (hueco de la especificación, corregido en esta sección): en "7.1 $pose fills only with the worker colors" y "7.1 hammerUp uses the body colors plus the hammer, no ink" se reemplazó `SceneColors.workerInk` por `SceneColors.lampPost`, del que era alias (mismo color), así que esos tests prueban lo mismo.
- Ayudantes de test: `framesOf(building)` (los `frames` de las dos capas, primero la de atrás) y `expectCrew(building, ids, {still})` (exactamente un cuadro `==` a `workerFrameAt(id, building.workerSeconds)`, o a `workerStillFrame(id)`, por obrero, leyendo el reloj en el momento), como funciones de archivo en `building_component_test.dart` y en `habit_site_component_test.dart`, para que T22 los reuse.
- Tests reescritos en `building_component_test.dart`: "1.1 mounted, its only child is the stage picture at (0, 0)" pasa a llamarse "1.1 mounted, the stage picture at (0, 0) between the workers" y espera `[backWorkers, stagePicture, frontWorkers]`; "6.1 / 6.2 workers from plot marked to roof and glass" recorre `null`, los 8 estados y `roofAndGlass` → `inaugurated` → `roofAndGlass`, con las mismas dos capas (`identical`), siempre dos `WorkerLayerComponent` y la tripulación de cada estado (ninguno, A y B, o los cuatro); "6.1 / 6.2 workers from the start, or none" construye con `excavation` (A y B), `inaugurated` y sin etapa (capas sin cuadros); "6.1 the same loop goes on between stages" comprueba las mismas capas tras `structure` → `lowerFloors` → `inaugurated` → `roofAndGlass`; "drawn after the stage and the crane, without bounce" pasa a "3.1 / 3.2 the layers go behind and in front, no bounce" (hijos y prioridades −2, −1, 0 y 1 con `structure`, capas sin escalar tras `setBounce`, y `[backWorkers, stagePicture, frontWorkers]` con `plotMarked` e `inaugurated`); los tres tests del grupo `reduce motion` miran `frames`. Se borró "6.5 the workers stay in place after 10 s", que la feature contradice (ahora caminan). Nuevos: "the clock starts at 0" y "the clock moves the workers on" (criterio "Reloj"). El test de la grúa no cambió.
- Tests reescritos en `habit_site_component_test.dart` (sin cambiar sus nombres): los dos "8.2" y la línea de "8.1 creating the habit plays the reduced start" miran `building.reduceMotion` y `expectCrew` (fijos o con el reloj, que avanzó 0,5 envuelto); `expectEmpty` pide las dos capas sin cuadros; "5.3 the plot is marked when the truck unloads" pide A y B.
- Rojo: los tests nuevos de `building_component_test.dart` no compilaron por falta de `backWorkers`, `frontWorkers` y `workerSeconds`, como se esperaba.
- Mutaciones revertidas: (1) `update` sin avanzar el reloj hace fallar "the clock moves the workers on" y "8.2 turning it on and off reaches the saved building"; (2) agregar las capas en `onLoad` solo si hay obreros del suelo hace fallar "1.1 mounted…" y "6.1 / 6.2 workers from the start, or none"; (3) `backWorkers` con prioridad 2 junto con (4) `reduceMotion` ignorado (siempre `false`) hacen fallar 9 tests: "1.1 mounted…", "3.1 / 3.2…" y el orden de capas de los "6.1" por la prioridad, y los tres de `reduce motion` del edificio y los tres de reducir movimiento de `habit_site_component_test.dart` por `reduceMotion`. Todas se revirtieron y los archivos volvieron a verde.

**Outcome:**

- `lib/game/building/building_component.dart`: `BuildingComponent implements WorkerCrew`, con las dos capas siempre presentes (−2 y 1), reloj `workerSeconds`, `reduceMotion` como campo y `bounceY` en 1; sin `WorkersComponent`.
- Borrados: `lib/game/building/workers_component.dart`, `test/game/building/workers_component_test.dart` y `SceneColors.workerInk` (`lib/game/terrain/scene_colors.dart`, con su comentario).
- `test/game/building/building_component_test.dart`: ayudantes `framesOf` y `expectCrew`; tests del grupo `workers` y `reduce motion` reescritos sobre `frames`, uno borrado y dos nuevos del reloj.
- `test/game/plot/habit_site_component_test.dart`: ayudantes `framesOf` y `expectCrew`; cinco lugares migrados a `frames`.
- `test/game/building/workers/paint_worker_test.dart`: `workerInk` → `lampPost` en dos `expect`.
- La búsqueda de limpieza (`rg "workers_component|WorkersComponent|workerPoseAt|stageHasWorkers\b|WorkerPose\.(a|b)\b|workerInk" lib test`) no encuentra nada.
- `flutter analyze` sin problemas; `flutter test` con 1133 tests en verde, corrido en tres partes con `--concurrency=1` (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 711; `test/ui`: 339).

## T20 — `BuildingComponent`: reloj de los obreros

**Requisitos:** 1.7, 5.2, 5.5, 6.4 (reloj: cuándo avanza y que los cambios de etapa no lo reinician; que las capas aparezcan y desaparezcan en el mismo render es T19 y T21, y de punta a punta en la escena, T22)
**Depende de:** T19

**Descripción:**

Solo cambia `update(dt)` de `BuildingComponent` (design.md, "`BuildingComponent` (cambios)"): avanza `_workerSeconds = (_workerSeconds + dt) % workerLoopSeconds` **solo si** `stageHasGroundWorkers(stage)` (design.md, "Manejo de errores": sin etapa y en el estado 7 el reloj no avanza). `showStage` y el setter de `reduceMotion` nunca tocan el reloj; el reloj sigue corriendo con `reduceMotion` activo (como ya hace T19). Se actualiza el comentario de `workerSeconds` al de design.md ("runs only while the stage shows workers; never resets on a stage change").

Tests en `test/game/building/building_component_test.dart`, grupo nuevo `worker clock`, con un `BuildingComponent` **sin montar** y llamando `b.update(dt)` a mano (`showStage` y `frames` funcionan sin montar: ver "1.1 holds its stage in the stage picture, also before mounting" y el criterio "En vivo" de T16). Sin juego no corre ningún `update` por fuera del test, así que acá sí se comparan valores absolutos del reloj (la regla de T19 de leer `b.workerSeconds` en el momento es para tests montados). Los cuadros se identifican con `==` contra `workerFrameAt(id, b.workerSeconds)` (o `workerStillFrame(id)`) con el mismo `double` (regla de T16); los valores redondeados de design.md, como (24,1; 29,6) de B, son orientativos y no se comparan.

Rojo esperado: "sin etapa → `workerSeconds == 0` tras `update(5)`" y "en `inaugurated` no avanza" fallan con el `update` de T19, que avanza siempre. Los criterios 5.2, `dt` grande y 6.4 ya pasan con T19 (son guardas de regresión del freno): se prueban con una mutación revertida (por ejemplo `_workerSeconds = 0` en `showStage` para 5.2, y sacar el `%` para `dt` grande) y se anota en el Decision log.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.7 — un `BuildingComponent` construido sin etapa tiene `workerSeconds == 0` y sigue en 0 tras `update(5)` (también tras `showStage(null)` desde `plotMarked` con el reloj en 0, y `update(5)`). Después de `showStage(plotMarked)`, sin `update`: `backWorkers.frames == [workerFrameAt(groundA, 0)]` y `frontWorkers.frames == [workerFrameAt(groundB, 0)]`; la posición de A es (0; −41,6) (`closeTo`, 1e-6). Tras `update(0,5)`, `workerSeconds == 0,5` y los cuadros pasan a los de `workerFrameAt(id, 0,5)`.
- 5.2 — con `plotMarked` y `update(5,9)` (reloj en 5,9; guarda: A en `front` con `pose != walk`, martillando en P2), `showStage` recorre `excavation`, `foundation`, `structure`, `lowerFloors`, `upperFloors`, `roofAndGlass` y vuelve hasta `plotMarked` (sin `update` entre medio): después de cada `showStage`, `workerSeconds == 5,9` y la unión de los `frames` de las dos capas tiene un cuadro `==` a `workerFrameAt(groundA, 5,9)`.
- 5.5 / 1.2 — con `roofAndGlass` y el reloj en un valor `s` (por ejemplo `update(3)`), `showStage(inaugurated)` y `update(5)`: `workerSeconds == s`. Al volver a `roofAndGlass` (corrección 7 → 6), sin `update`, los `frames` son los de los cuatro obreros en `workerFrameAt(id, s)`; el `update(0,5)` siguiente lleva el reloj a `(s + 0,5) % workerLoopSeconds`.
- `dt` grande — con `plotMarked` y el reloj en `s`, `update(100)` deja `workerSeconds` `closeTo` (1e-9) `(s + 100) % workerLoopSeconds`, dentro de `[0; workerLoopSeconds)`. Lo mismo con `s = 0` (≈ 10,96, orientativo).
- 6.4 (reloj) — con `structure`, reloj en `s` y `reduceMotion = true`: `update(0,5)` lleva el reloj a `(s + 0,5) % workerLoopSeconds` y los `frames` siguen siendo los de `workerStillFrame`. Al poner `reduceMotion = false`, sin `update`, los `frames` son los de `workerFrameAt(id, workerSeconds)` con el reloj avanzado, no con `s`.

**Estado:** [x] Hecho

**Decision log:**

- `update(dt)` avanza `_workerSeconds = (_workerSeconds + dt) % workerLoopSeconds` solo si `stageHasGroundWorkers(stage)`, como en design.md. `showStage` y `reduceMotion` no cambiaron (ninguno toca el reloj). El comentario de `workerSeconds` pasa al texto de design.md ("runs only while the stage shows workers; never resets on a stage change").
- Grupo nuevo `worker clock` en `building_component_test.dart` con `BuildingComponent` sin montar, `b.update(dt)` a mano y valores absolutos del reloj. 7 tests: "1.7 no stage, the clock stays at 0", "1.7 back to no stage, the clock stays at 0", "1.7 the first workers start the loop at 0" (cada capa comparada con `==` contra `[workerFrameAt(groundA, 0)]` atrás y `[workerFrameAt(groundB, 0)]` adelante; A en (0; −41,6) con `closeTo` 1e-6; tras `update(0,5)`, reloj en 0,5 y cuadros en 0,5), "5.2 a stage change does not reset the clock" (con la guarda de A en `front` y `pose != walk` en 5,9), "5.5 / 1.2 inaugurated stops the clock, a correction resumes it", "a large dt wraps the clock into the loop" (con `s = 0` y `s = 3`) y "6.4 the clock runs on with reduce motion" (además comprueba que ningún cuadro es el de A con `s`).
- Rojo: "1.7 no stage…" y "1.7 back to no stage…" fallaron con 5,0 en lugar de 0, y "5.5 / 1.2…" con 8,0 en lugar de 3,0, por el `update` de T19 que avanza siempre, como se esperaba. "1.7 the first workers…", 5.2, `dt` grande y 6.4 pasaron desde el principio (guardas de regresión).
- Mutaciones revertidas: (1) `_workerSeconds = 0` en `showStage` hace fallar "5.2…" y "5.5 / 1.2…"; (2) sacar el `%` de `update` hace fallar "a large dt…"; (3) no avanzar el reloj con `reduceMotion` activo (`&& !reduceMotion` en la condición) hace fallar "6.4 the clock runs on with reduce motion". Todas se revirtieron y el archivo volvió a verde.

**Outcome:**

- `lib/game/building/building_component.dart`: `update` avanza el reloj solo con obreros del suelo; comentario de `workerSeconds` actualizado.
- `test/game/building/building_component_test.dart`: grupo `worker clock` con 7 tests.
- `flutter analyze` sin problemas; `flutter test` con 1140 tests en verde, corrido en tres partes con `--concurrency=1` (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 718; `test/ui`: 339).

## T21 — `BuildingComponent`: obreros de arriba en los cambios de etapa y con el rebote

**Requisitos:** 5.3, 5.4, 5.5, 5.6, 5.1 (soporte: con el edificio rebotando los de arriba siguen la losa y los del suelo no se mueven, design.md "Manejo de errores"; de punta a punta, T22). A nivel de edificio: que los cambios de `showStage` y `setBounce` lleguen a las capas en la llamada siguiente. Qué obrero dibuja cada capa y con qué pies, dado un crew, ya lo prueban T16–T18; el reloj en los cambios de etapa (5.2, 5.5), T20.
**Depende de:** T20

**Descripción:**

Único cambio de código: `setBounce(x, y)` además de escalar `stagePicture` guarda `y` en un campo privado que devuelve `bounceY` (hoy, desde T19, devuelve 1 fijo); empieza en 1. Las capas no se escalan; `showStage` no toca `bounceY`. Actualizar el comentario de `setBounce` (hoy dice que "crane and workers stay as they are": ahora los de arriba siguen la losa con `y`, los del suelo y la grúa no).

Tests en `test/game/building/building_component_test.dart`, grupo nuevo `roof workers`, con el arnés de T20: `BuildingComponent` **sin montar**, `b.update(dt)` a mano y valores absolutos del reloj (sin juego no corre ningún `update` por fuera del test). "El primer render después" del `showStage` es la llamada siguiente a `frames` (o a `render`) de las capas, sin `update` entre medio: las capas leen al crew en cada llamada (criterio "En vivo" de T16). Reglas:

- **Cuadros.** Se identifican con `==` contra `workerFrameAt(id, b.workerSeconds)` (regla de T16); "las capas tienen a X" es que en la unión de `backWorkers.frames` y `frontWorkers.frames` hay exactamente un cuadro `==` al de X. "El mismo `workerSeconds` que los del suelo" (5.3) es que los cuadros de 1 y 2 son `==` a `workerFrameAt(roof*, b.workerSeconds)` con el mismo `double` con que los de A y B son `==` a `workerFrameAt(groundA/groundB, b.workerSeconds)`.
- **Alturas.** Se miran en el dibujo de `frontWorkers.render(spy)` con el `SpyCanvas` de T18 (`args`): la capa hace un `translate` por obrero, en el orden de `frames` (T18), así que el `translate` i-ésimo es el de `frontWorkers.frames[i]`. Su `args` esperado es `(pos.dx, pos.dy − roofWorkerHeight(b.stage)! · b.bounceY + bob)` para los de arriba y `(pos.dx, pos.dy + bob)` para los del suelo, con `pos` y `bob` del cuadro (`workerFrameAt`), comparado con `closeTo` (1e-9). Nunca se comparan los números redondeados de design.md (56, 88, 84, 92,4): los valores de `roofWorkerHeight` ya los fija T1; acá se prueba que el dibujo usa la del estado actual.

Rojo esperado: los criterios de `bounceY` (devuelve 1 desde T19). 5.3–5.6 sin rebote salen de T16–T19 y pueden pasar apenas se escriben: se prueban con una mutación revertida (por ejemplo, que la capa use `roofWorkerHeight(BuildingStage.lowerFloors)` fijo para 5.6, o que guarde los cuadros del primer `frames` para 5.3–5.5) y se anota en el Decision log.

**Criterios de aceptación (trazados desde requirements.md):**

- 5.3 — con `structure` y `update(2)` (guardas: `workerFrameAt(roof1, 2) != workerFrameAt(roof1, 0)` —1 camina Q1 → Q2— y `workerFrameAt(roof2, 2) != workerFrameAt(roof2, 0)` —2 martilla en R—; así el test falla si los de arriba arrancaran con un reloj propio en 0): antes del `showStage` la unión de los `frames` tiene exactamente dos cuadros (A y B) y ninguno `==` a `workerFrameAt(roof1, 2)` ni `workerFrameAt(roof2, 2)`. Después de `showStage(lowerFloors)`, sin `update`, tiene exactamente cuatro: A, B, 1 y 2 en `workerFrameAt(id, 2)`, y 1 y 2 están en `frontWorkers.frames`.
- 5.4 — con `lowerFloors` y el reloj en `s` (por ejemplo `update(2)`), `showStage(structure)` y sin `update`: la unión tiene exactamente A y B en `workerFrameAt(id, s)`; ningún cuadro es de 1 ni de 2, y `frontWorkers.render(spy)` hace tantos `translate` como cuadros tiene `frontWorkers.frames` (ninguno de más).
- 5.5 — con `roofAndGlass` y el reloj en `s` (los cuatro presentes antes del cambio), `showStage(inaugurated)` y sin `update`: `frames` de las dos capas vacíos y `render` de cada capa sobre un `SpyCanvas` nuevo no hace ninguna llamada.
- 5.6 — con el reloj en `s = 2` y `bounceY` 1, recorriendo `lowerFloors` → `upperFloors` → `roofAndGlass` y de vuelta `roofAndGlass` → `upperFloors` → `lowerFloors` (sin `update`): después de cada `showStage`, los `translate` de `frontWorkers.render(spy)` son los de la regla "Alturas" con `roofWorkerHeight` del estado nuevo (así de 5 a 6 bajan de 88 a 84 en ese mismo render) y los cuadros de 1 y 2 siguen siendo `workerFrameAt(roof*, 2)`.
- 5.1 (rebote, soporte) — un `BuildingComponent` recién creado tiene `bounceY == 1`. Con `lowerFloors`, `upperFloors` y `roofAndGlass` y el reloj en `s = 2`: tras `setBounce(1,012, 1,05)`, `b.bounceY == 1,05`, `stagePicture.scale` es (1,012; 1,05), `backWorkers.scale` y `frontWorkers.scale` siguen en (1, 1), los `translate` de `frontWorkers.render` siguen la regla "Alturas" con `bounceY` 1,05 (los de arriba suben `roofWorkerHeight · 0,05`) y los de A y B, en las dos capas, tienen los mismos `args` que con `bounceY` 1 (los del suelo no se mueven). Tras `setBounce(1, 1)`, `bounceY == 1` y los `translate` vuelven a los de `bounceY` 1. Los `frames` no cambian con el rebote (mismos cuadros `==` antes, durante y después).

**Notas para tareas siguientes:** T22 prueba 5.1–5.4 de punta a punta con `HabitSiteComponent` montado (reloj leído en el momento, regla de T19); no repite las alturas.

**Estado:** [x] Hecho

**Decision log:**

- `setBounce(x, y)` escala `stagePicture` como antes y además guarda `y` en el campo privado `_bounceY` (empieza en 1), que devuelve `bounceY`. `showStage` no lo toca y las capas no se escalan. Se actualizaron los comentarios de `bounceY` y de `setBounce` (los de arriba siguen la losa con `y`; los del suelo y la grúa no). No cambió `WorkerLayerComponent`.
- Grupo nuevo `roof workers` en `building_component_test.dart`, con el arnés de T20 (`BuildingComponent` sin montar, `b.update(dt)` a mano y valores absolutos del reloj). Para leer los `args` de `translate` se importa `test/game/building/stages/spy_canvas.dart` con prefijo `stages`, porque el archivo ya tiene su propio `SpyCanvas` (basado en `Invocation`, sin `args`). Ayudantes locales: `translatesOf(layer)` (los `translate` de `layer.render` en orden), `idOf(frame, s)` (el obrero cuyo cuadro en `s` es `==` a `frame`) y `expectHeights(b)` (regla "Alturas": el `translate` i-ésimo de `frontWorkers` contra `frontWorkers.frames[i]`, `closeTo` 1e-9, con `roofWorkerHeight(b.stage)! · b.bounceY` para los de arriba y sin alto para los del suelo).
- 6 tests: "5.3 the roof workers join on the ground workers clock" (con las guardas de 1 y 2 distintos en 0 y en 2; `expectCrew` con un solo `b.workerSeconds` para los cuatro), "5.4 the roof workers leave in the next render", "5.5 inaugurated draws no workers in the next render" (cada capa sin cuadros y sin llamadas sobre un `SpyCanvas` nuevo), "5.6 the roof workers stand on the current stage height" (`lowerFloors` → `upperFloors` → `roofAndGlass` → `upperFloors` → `lowerFloors`), "5.1 (support) a new building does not bounce" y "5.1 (support) the roof workers follow the bounce, not the ground ones" (en los estados 4 a 6: `bounceY == 1,05`, `stagePicture.scale` (1,012; 1,05), capas en (1, 1), mismos `frames`, los de arriba suben `roofWorkerHeight · 0,05`, A y B con los mismos `args` en las dos capas, y todo vuelve a lo de reposo tras `setBounce(1, 1)`).
- Rojo: solo falló "5.1 (support) the roof workers follow the bounce…", con `bounceY` 1,0 en lugar de 1,05, como se esperaba. "5.1 (support) a new building does not bounce" y 5.3–5.6 pasaron desde el principio (salen de T16–T19).
- Mutaciones revertidas en `worker_layer_component.dart`: (1) alto fijo `roofWorkerHeight(BuildingStage.lowerFloors)` en los pies de los de arriba hace fallar "5.6…" y "5.1 (support) the roof workers follow the bounce…"; (2) guardar la lista de obreros del primer cálculo (cache en `_workers()`) hace fallar 5.3, 5.4, 5.5, 5.6 y "5.1 (support) the roof workers follow the bounce…". Las dos se revirtieron y el archivo volvió a verde.

**Outcome:**

- `lib/game/building/building_component.dart`: `bounceY` devuelve el `y` guardado por `setBounce` (empieza en 1); comentarios de `bounceY` y `setBounce` actualizados.
- `test/game/building/building_component_test.dart`: grupo `roof workers` con 6 tests y los ayudantes `translatesOf`, `idOf` y `expectHeights`.
- `flutter analyze` sin problemas; `flutter test` con 1146 tests en verde, corrido en tres partes con `--concurrency=1` (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 724; `test/ui`: 339).

## T22 — `HabitSiteComponent`: los obreros siguen durante las secuencias de obra

**Requisitos:** 5.1, 5.2, 5.3, 5.4 (de punta a punta, con `HabitSiteComponent` montado y `ConstructionSequence` real; a nivel de edificio ya los prueban T20 y T21, y las alturas y el rebote de los de arriba son solo de T21)
**Depende de:** T21

**Descripción:**

Solo tests: un grupo nuevo `walking workers` en `test/game/plot/habit_site_component_test.dart`, con el arnés que ya existe (`pumpSite(tester, days)`, `_Site.toggle`, `playTo`, `playPast`, `eachStep`, `lengthOf`, `travel`). Cada paso es `game.update(0,01)`; nunca `pumpAndSettle`. No se cambia código de `lib/` salvo que un test muestre un hueco (en ese caso se anota en el Decision log y se avisa: sería un hueco de T19–T21).

Reglas (las de T19, en escena montada):

- **Reloj leído en el momento.** Nunca se supone un valor absoluto de `building.workerSeconds`: el montaje y `tester.pump()` pueden haber corrido `update`. Se guarda el valor antes de cada paso (`prev`) y después del paso se compara `building.workerSeconds` con `closeTo((prev + 0,01) % workerLoopSeconds, 1e-9)`. Los `game.update(0)` que hace `inWorld` (y por lo tanto `site.building`) no mueven el reloj.
- **Cuadros.** Ayudantes en el archivo (los de T19 si ya existen, por ejemplo `framesOf(building)` = unión de `backWorkers.frames` y `frontWorkers.frames`, y `expectCrew(building, ids)`; si no existen, se crean acá): "el edificio tiene a `ids`" es que la unión tiene exactamente `ids.length` cuadros y, para cada `id`, exactamente uno `==` a `workerFrameAt(id, building.workerSeconds)`, leyendo `building.workerSeconds` en ese momento. Nunca se miran llamadas a `paintWorker` ni se comparan alturas (`roofWorkerHeight`, `bounceY` en los `translate`): eso es de T21.
- **Fases de la secuencia.** Que la prueba pasó de verdad por el camión, el polvo y el rebote se comprueba en los mismos pasos: `site.inWorld<TruckComponent>()` y `site.inWorld<DustCloudComponent>()` no vacíos en algún paso, y `building.bounceY != 1` en algún paso (T21). Al terminar, `ConstructionSequence._finish` llama a `setBounce(1, 1)`, así que después de la secuencia `bounceY == 1`.

Rojo esperado: ninguno seguro; sale de T19–T21 y puede quedar en verde apenas se escribe. Cada criterio se prueba con una mutación revertida y se anota en el Decision log: por ejemplo, `_workerSeconds = 0` en `showStage` (falla 5.2), sacar el avance del reloj en `update` (falla 5.1), y que `WorkerLayerComponent` guarde la lista de obreros del primer `frames` (falla 5.3 y 5.4).

**Criterios de aceptación (trazados desde requirements.md):**

- 5.1 — con un hábito de 0 días (`plotMarked`), al tildar (avance 0 → 1, con camión) y jugando con `playPast(lengthOf(StageTransition.advance))`: después de cada paso, `workerSeconds` es `(prev + 0,01) % workerLoopSeconds` (`closeTo` 1e-9) y el edificio tiene a `groundA` y `groundB` (regla "Cuadros"); a lo largo de la secuencia hubo pasos con camión, con polvo y con `bounceY != 1`, y se vieron al menos dos cuadros distintos de `groundA` (guarda: los obreros no se quedaron en un cuadro). Después de la secuencia, sin `ConstructionSequence` en el mundo, `bounceY == 1` y un paso más sigue cumpliendo las dos reglas.
- 5.2 — en esa misma secuencia, en el único paso después del cual `building.stage` pasa de `plotMarked` a `excavation` (alrededor de `travel + 0,6`): `workerSeconds` es `(prev + 0,01) % workerLoopSeconds` con el `prev` del paso anterior al cambio, no 0 ni 0,01, y el edificio tiene a `groundA` y `groundB` en ese valor.
- 5.3 — con un hábito de 3 días (`structure`), al tildar (avance 3 → 4) y jugando toda la secuencia: en cada paso después del cual `building.stage` sigue en `structure`, el edificio tiene exactamente a `groundA` y `groundB` (ningún cuadro de `roof1` ni `roof2`); en el primer paso después del cual es `lowerFloors`, y en todos los siguientes, tiene a `groundA`, `groundB`, `roof1` y `roof2` con el mismo `building.workerSeconds`, y `roof1` y `roof2` están en `frontWorkers.frames`. En ese paso el reloj cumple la regla de 5.2 (no se reinicia).
- 5.4 / 5.2 (al destildar) — después de esa secuencia, al destildar (corrección 4 → 3, sin camión) y jugando con `playPast(0,6)`: mientras `building.stage` es `lowerFloors`, el edificio tiene a los cuatro; en el primer paso después del cual es `structure` y en los siguientes, solo a `groundA` y `groundB`; en todos los pasos, también el del cambio, el reloj cumple `(prev + 0,01) % workerLoopSeconds`.

**Estado:** [x] Hecho

**Decision log:**

- Solo tests; no cambió código de `lib/` (ningún test mostró un hueco de T19–T21).
- Grupo nuevo `walking workers` en `habit_site_component_test.dart`, con el arnés existente (`pumpSite`, `_Site.toggle`, `playPast`, `eachStep`, `lengthOf`, `travel`) y los ayudantes `framesOf` / `expectCrew` de T19, sin cambios. Ayudante local nuevo: `expectOneStepFrom(building, prev)` (`closeTo((prev + 0,01) % workerLoopSeconds, 1e-9)`). El `prev` se lee antes de cada paso y se actualiza al final de cada `eachStep`; los `inWorld` (y `site.building`) hacen `game.update(0)`, que no mueve el reloj.
- 4 tests: "5.1 the ground workers keep walking through the advance" (0 → 1 con camión: reloj y A y B en cada paso; hubo camión, polvo y `bounceY != 1`, y A pasó por más de un cuadro; al terminar, sin secuencia, el mismo edificio, `bounceY == 1` y un paso más cumple las dos reglas), "5.2 the stage change does not reset the clock" (un único paso de `plotMarked` a `excavation`, con `site.t` cerca de `travel + 0,6` (±0,02); en ese paso el reloj es `prev + 0,01`, no 0 ni 0,01, y están A y B), "5.3 the roof workers join on the ground workers clock" (3 → 4: en `structure` solo A y B; desde el primer paso en `lowerFloors` y en todos los siguientes, los cuatro con el mismo `workerSeconds`, 1 y 2 en `frontWorkers.frames`; nunca vuelve a `structure`; hubo camión y rebote) y "5.4 / 5.2 unticking, the roof workers leave" (corrección 4 → 3 con `playPast(0,6)`: los cuatro mientras está en `lowerFloors`, solo A y B desde el primer paso en `structure`, nunca vuelve; reloj sin reiniciarse en todos los pasos).
- Rojo: ninguno; los 4 tests pasaron apenas se escribieron (salen de T19–T21), como preveía la tarea.
- Mutaciones revertidas: (1) `_workerSeconds = 0` en `showStage` hace fallar los 4 tests (en 5.2 y 5.3, justo en el paso del cambio de etapa: se esperaba 1,29 y dio 0,01); (2) `update` sin avanzar el reloj hace fallar los 4 en el primer paso (0 en lugar de 0,01); (3) que `WorkerLayerComponent` guarde la lista de obreros del primer cálculo hace fallar 5.3 y 5.4 (dos cuadros en lugar de cuatro); como en 5.4 eso falla ya en la preparación, se agregó (4) que la capa conserve a los cuatro obreros una vez que aparecieron, que hace fallar solo 5.4, en la parte de la corrección. Todas se revirtieron y `git diff lib/` quedó vacío.

**Outcome:**

- `test/game/plot/habit_site_component_test.dart`: grupo `walking workers` con 4 tests y el ayudante `expectOneStepFrom`.
- Sin cambios en `lib/`.
- `flutter analyze` sin problemas; `flutter test` con 1150 tests en verde, corrido en tres partes con `--concurrency=1` (`test/domain`, `test/data` y `test/main_test.dart`: 83; `test/game`: 728; `test/ui`: 339).

## T23 — Verificación en el A55 y cierre de la feature

**Requisitos:** 1.2, 1.3 (pregunta abierta: tamaño del recorrido), 1.7–1.9, 2.1–2.4, 3.1–3.3, 4.1, 4.3–4.5, 5.1–5.6, 6.1–6.4, 7.1, 7.2, 8.1 (revisión manual)
**Depende de:** T1–T22

**Descripción:**

Tarea sin test automático (design.md, Estrategia de testing, "Manual en el A55"). Los pasos los hace el usuario, que no es desarrollador: quien ejecuta la tarea los guía **de a uno**, en palabras simples (qué tocar y qué mirar), espera la respuesta antes del siguiente, anota cada respuesta en el Decision log y resume en el Outcome. Como T14 de `docs/specs/2026-12-28-dev-tools/tasks.md`.

Antes de empezar (lo hace quien guía, no el usuario):

- **Copia del hábito real.** "Reiniciar" **borra** el hábito guardado del usuario, así que antes de cualquier paso, con la app cerrada (`adb shell am force-stop com.ciudaddehabitos.ciudad_de_habitos`), se copia el archivo guardado con `adb exec-out run-as com.ciudaddehabitos.ciudad_de_habitos cat shared_prefs/FlutterSharedPreferences.xml > <scratchpad>/FlutterSharedPreferences.xml` (`exec-out` y no `adb shell`, que puede cambiar los fines de línea y romper la comparación byte a byte del cierre). Se verifica que la copia no esté vacía y tenga la clave `flutter.habit`, y se anotan en el Decision log la ruta de la copia, el nombre del hábito, los días y si hoy está cumplido. Sin copia buena no se sigue. Si el archivo no existe o no tiene `flutter.habit`, se anota y se sigue: en el cierre se restaura igual el archivo copiado o, si no existía, se borra (`run-as ... rm`).
- **App al día.** Primero se copia el hábito, después se instala: `flutter build apk --debug`, `adb install -r build/app/outputs/flutter-apk/app-debug.apk` (`-r` reemplaza la app sin borrar sus datos) y `adb shell monkey -p com.ciudaddehabitos.ciudad_de_habitos -c android.intent.category.LAUNCHER 1`. Se mira que la fecha del APK sea la de recién (en building-stages se instaló uno viejo sin querer).
- **"Quitar animaciones".** En One UI: Ajustes → Accesibilidad → Mejoras de visibilidad → Quitar animaciones. Se le pregunta al usuario cómo está y se anota; tiene que estar desactivado para todos los pasos salvo el 5, y en el cierre vuelve a como estaba.
- **Ningún cambio en `lib/`, `test/` ni `android/`** durante la prueba, salvo el cambio temporal del paso 6 (`showPerfOverlay`), que se deshace en ese mismo paso. Si algo falla, se anota y se pregunta; un arreglo es una tarea nueva.

Pasos (entre paréntesis, el criterio; al usuario se le dice solo qué hacer y qué mirar). Para llegar rápido a un estado se usa la llave inglesa: tildar la casilla, esperar a que termine la animación y "Avanzar un día" (la casilla vuelve a quedar sin tildar), tantas veces como haga falta.

1. **Arranque y recorrido (1.3, 1.7, pregunta abierta).** Llave inglesa → "Reiniciar". Elegir una parcela con árboles cerca y crear un hábito ("prueba"). Cuando el camión descarga y aparece la parcela marcada, aparecen dos obreros: uno arriba de la parcela y otro adelante a la derecha, cerca de la punta de abajo. Dan la vuelta a la parcela por fuera del cerco, en el sentido de las agujas del reloj. **Pregunta abierta:** el usuario dice si el tamaño de la vuelta le gusta (más chica, igual o más grande) y si molesta que pisen árboles o rocas vecinas; se anota tal cual, no hace fallar la tarea (cambiarlo es un pedido aparte).
2. **Paradas, martillo y chispa (2.1–2.4, 1.8, 1.9, 7.1, 7.2).** Mirar a un obrero una vuelta entera: camina mirando hacia donde va, rebotando un poco, con el brazo abajo y sin martillo; se detiene tres veces (atrás a la derecha, adelante a la derecha y atrás a la izquierda; adelante a la izquierda no), mira al edificio y da tres martillazos: el martillo solo se ve con el brazo arriba y al bajarlo salta una chispa amarilla chiquita. El tamaño del obrero se ve bien al lado del edificio (unos 13 × 16 px).
3. **Durante una animación de obra y obreros de arriba (5.1–5.6, 4.1, 4.3–4.5).** Llevar el hábito a 3 días con hoy sin tildar (desde el paso 2, con 0 días: tres veces tildar + esperar + "Avanzar un día"). Con 3 días, tildar (paso a "pisos bajos"): mientras pasan el camión y el polvo, los obreros del suelo siguen caminando y no vuelven a empezar, y se ven bien junto al camión y el polvo (design.md, Riesgos: pueden pasar "a través" del camión o asomar fuera de la nube en las puntas; se anota lo que diga el usuario); al cambiar el dibujo aparecen dos obreros arriba del último piso, delante del edificio, uno que va y viene mirando hacia donde camina y otro quieto mirando a la derecha que martilla de a ratos; suben y bajan con el rebote. Destildar (4 → 3): los de arriba desaparecen en ese momento y los del suelo siguen donde estaban; volver a tildar (3 → 4). Seguir hasta 5 días ("Avanzar un día" + tildar): los de arriba quedan sobre la losa nueva. Seguir hasta 6 días ("Avanzar un día" + tildar, "techo y vidrios"): **los de arriba quedan parados a 84 px, sobre el techo a medias, arriba de la pared**; el usuario mira que no floten ni se hundan en el techo (decisión del 2026-12-29). Destildar una vez (6 → 5: los de arriba vuelven a la losa) y volver a tildar (5 → 6). Queda en 6 días con hoy tildado.
4. **Atrás y adelante (3.1–3.3).** Con el edificio alto del paso 3 (6 días), mirar cuando un obrero del suelo pasa por la parte de atrás: el edificio lo tapa; cuando pasa por adelante, se ve entero delante del edificio. Al doblar en las puntas izquierda y derecha cambia de "atrás" a "adelante" sin parpadear ni aparecer dos veces.
5. **Reducir movimiento (6.1–6.4).** Con el edificio en 6 días, activar "Quitar animaciones" con la app abierta y volver a ella: sin reiniciar la app, los obreros quedan quietos (A adelante a la derecha, B atrás a la izquierda tapado por el edificio, los de arriba en su lugar), con el brazo abajo, sin martillo, sin rebote ni chispa, mirando al edificio. Desactivarlo y volver: siguen caminando enseguida. Queda desactivado para los pasos 6 y 7.
6. **Fluidez en el estado 5 (8.1).** Destildar (6 → 5): el hábito queda en 5 días con hoy sin tildar. Quien guía pone `showPerfOverlay = true` en `lib/ui/city_app.dart` (cambio temporal), corre la app en modo profile sin borrar datos con `flutter run --profile` (el comando de 8.1; instala con `-r`, así que el hábito sigue). Si no se puede usar `flutter run`, el equivalente es `flutter build apk --profile` + `adb install -r build/app/outputs/flutter-apk/app-profile.apk` + `monkey`, mirando la fecha del APK; se anota cuál se usó. En profile no hay llave inglesa. El usuario tilda (5 → 6) y mira las barras del overlay durante toda la animación con camión y polvo y los cuatro obreros: quedan bajo la línea (16 ms, 60 fps). Destildar (6 → 5) y mirar de nuevo. Se deshace el cambio con `git checkout -- lib/ui/city_app.dart` y se reinstala el APK debug (`flutter build apk --debug` + `adb install -r` + `monkey`).
7. **Inaugurado sin obreros (5.5, 1.2).** En debug, con 5 días y hoy sin tildar: tildar (5 → 6), "Avanzar un día" y tildar (6 → 7). Al aparecer el edificio inaugurado no queda ningún obrero, ni abajo ni arriba.
8. **Cierre (lo hace quien guía).** Con la app debug del paso 6 instalada y cerrada (`am force-stop`), restaurar la copia con un script en el scratchpad (como en T14 de dev-tools), con `MSYS_NO_PATHCONV=1` para que Git Bash no reescriba las rutas del teléfono: `adb push <copia> /data/local/tmp/FlutterSharedPreferences.xml`, `adb shell run-as com.ciudaddehabitos.ciudad_de_habitos cp /data/local/tmp/FlutterSharedPreferences.xml shared_prefs/FlutterSharedPreferences.xml` y borrar el archivo de `/data/local/tmp`. Volver a sacar el archivo con el mismo `adb exec-out run-as ... cat` del principio y compararlo con la copia byte a byte (`cmp`); recién entonces abrir la app (`monkey`): el usuario confirma que ve su hábito real con los días que tenía. Si no coincide, se frena todo y se intenta de nuevo antes de seguir. El usuario deja "Quitar animaciones" como estaba al empezar. `git status` sin cambios en `lib/`, `test/` ni `android/`. `flutter analyze && flutter test`.

Al cerrar la tarea, si todo lo de arriba pasó, se actualiza `context/` (commits `docs(context): ...` propios, separados del de `tasks.md`; `progress.md` también se commitea):

- `context/spec.md`, sección 8 "Features": agregar la fila "Obreros que caminan" con `[docs/specs/2026-12-29-walking-workers/](../docs/specs/2026-12-29-walking-workers/) (hecha <fecha>)`, con el mismo formato que las otras (hoy no existe la fila).
- `context/progress.md`: la feature en "Estado actual", "Hecho recientemente" y "Próximo paso al retomar", y en "Pendientes" lo que el usuario haya pedido en los pasos 1 (tamaño del recorrido, árboles pisados) o 3 (camión y polvo, alto de los de arriba en el estado 6).

**Criterios de aceptación (trazados desde requirements.md):**

- 1.3 / pregunta abierta — en el paso 1 la opinión del usuario sobre el tamaño del recorrido y los elementos pisados queda anotada en el Decision log (y en `progress.md` si pide un cambio).
- 2.1–2.4, 1.8, 1.9, 7.1, 7.2 — en el paso 2 el usuario confirma caminata con rebote sin martillo, tres paradas con tres golpes, martillo solo con el brazo arriba y chispa, mirada al edificio, y un tamaño que se ve bien.
- 4.1, 4.3–4.5, 5.1–5.6 — en el paso 3 el usuario confirma que los obreros siguen durante la animación sin reiniciarse (y su opinión sobre cómo se ven con el camión y el polvo queda anotada), que los de arriba aparecen con el paso a 4 delante del edificio, uno yendo y viniendo y otro quieto martillando, desaparecen al volver a 3, siguen la losa en 5, **en 6 quedan parados sobre el techo a medias (84 px) sin flotar ni hundirse**, y (paso 7) desaparecen todos en 7. Si en 6 flotan o se hunden, queda anotado y se le pregunta al usuario (un cambio de alto es una tarea nueva con su cambio en design.md).
- 3.1–3.3 — en el paso 4 el usuario confirma que los obreros del suelo pasan detrás del edificio por atrás y delante por adelante, sin parpadeo en las puntas.
- 6.1–6.4 — en el paso 5 los obreros quedan quietos en su parada fija al activar "Quitar animaciones" y vuelven a moverse al desactivarlo, sin reiniciar la app.
- 8.1 — en el paso 6, en profile con el estado 5, las barras del overlay quedan bajo 16 ms durante toda la animación con camión y polvo; el cambio temporal está deshecho.
- Preparación y cierre — la copia del hábito real (sacada con `exec-out`) está en el scratchpad y anotada antes de instalar y antes del paso 1; el hábito real queda restaurado en el paso 8 (igual byte a byte con `cmp`, confirmado por el usuario en la app); "Quitar animaciones" quedó como estaba al empezar; `git status` sin cambios en `lib/`, `test/` ni `android/`; `flutter analyze && flutter test` sin issues ni fallas; `context/spec.md` (§8) y `context/progress.md` actualizados en commits `docs(context): ...`.

**Estado:** [x] Hecho

**Decision log:**

- 2026-12-30, preparación: copia del hábito real con `adb exec-out run-as ... cat` en `C:/Users/manue/AppData/Local/Temp/claude/s/303599714015/scratchpad/FlutterSharedPreferences.xml` (391 bytes, con `flutter.habit`): hábito "leer", 1 día cumplido (2026-12-28), hoy (2026-12-30) sin tildar. APK debug compilado e instalado con `-r` a las 10:24. "Quitar animaciones" estaba desactivado al empezar.
- Paso 1: el usuario ve los dos obreros dando la vuelta por fuera del cerco. Pregunta abierta: el tamaño de la vuelta está bien y no le molesta que pisen árboles o rocas vecinas. Sin pedidos de cambio.
- Paso 2: el usuario confirma caminata con rebote y brazo abajo sin martillo, tres paradas con tres martillazos, martillo solo con el brazo arriba, chispa y un tamaño que se ve bien.
- Paso 3: los obreros del suelo siguen durante la animación sin reiniciarse y se ven bien con el camión y el polvo. Los de arriba aparecen al pasar a 4, desaparecen al volver a 3 (los del suelo siguen donde estaban), quedan sobre la losa en 5 y sobre el techo a medias en 6 sin flotar ni hundirse; de 6 a 5 vuelven a la losa.
- Paso 4: el edificio tapa a los obreros por atrás, se ven delante por adelante y no parpadean en las puntas.
- Paso 5: con "Quitar animaciones" activado los cuatro quedan quietos con el brazo abajo; al desactivarlo vuelven a caminar enseguida, sin reiniciar la app. Quedó desactivado, como al empezar.
- Paso 6: se usó el equivalente a `flutter run --profile`: `showPerfOverlay = true` temporal, `flutter build apk --profile` + `adb install -r` (APK de las 10:48) + `monkey`. Al tildar (5 → 6) y destildar (6 → 5), las barras quedaron bajo la línea de 16 ms. Cambio deshecho con `git checkout -- lib/ui/city_app.dart` y APK debug reinstalado (10:54).
- Paso 7: al inaugurar (6 → 7) no queda ningún obrero.
- Paso 8: hábito restaurado con `adb push` + `run-as cp`; el archivo vuelto a sacar es igual a la copia (`cmp` sin diferencias). El usuario confirma "leer" con 1 día y hoy sin tildar.

**Outcome:**

- Verificación manual en el A55 aprobada en los pasos 1 a 7; sin pedidos de cambio.
- Hábito real restaurado (igual byte a byte) y "Quitar animaciones" desactivado como al empezar.
- Sin cambios en `lib/`, `test/` ni `android/`.
