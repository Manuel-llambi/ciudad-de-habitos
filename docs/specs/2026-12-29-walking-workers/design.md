# Diseño — Obreros que caminan

**Estado:** Aprobado (2026-12-29)
**Fecha:** 2026-12-29
**Requisitos:** ./requirements.md

## Resumen

Los obreros dejan de ser un ciclo de dos poses en el lugar (`WorkersComponent`) y pasan a seguir una **partitura**: una función pura de Dart que, dado un obrero y un segundo del bucle, dice dónde está, hacia dónde mira, en qué pose está, cuánto rebota, en qué capa se dibuja y si hay chispa. Es el mismo patrón que `sequenceFrame` (`lib/game/building/sequence_timeline.dart`): todo el movimiento se prueba sin Flame, y los componentes solo leen la partitura y dibujan.

- Cuatro obreros: dos del suelo (A y B, estados 0 a 6) y dos de arriba (1 y 2, estados 4 a 6). Ninguno en el 7.
- Todos los números salen de la referencia `sources/animacion/ObrerosCaminando.html` (keyframes `gpos`, `gface`, `gbob`, `gpa`/`gpb`, `gpop`, `t1*`, `t2*`, `gback`/`gfront`; bucle de 14,84 s). Los tiempos del HTML son la única fuente; las leyendas de tiempo de la lámina no se usan (ver "Decisiones de diseño y trade-offs"). La referencia usa el mismo sistema de coordenadas que nuestra escena (origen en el centro del rombo de la parcela, rombo de 128×64 px, `tile(u, v)` de `stage_shapes.dart`), así que las posiciones se copian tal cual.
- El reloj de los obreros vive en `BuildingComponent`, que dura toda la vida del edificio: los cambios de etapa no lo reinician.
- Dos componentes de capa, uno detrás del dibujo del estado y otro delante, leen el mismo reloj; cada obrero se dibuja en una sola de las dos según su cuadro.
- "Reducir movimiento" usa cuadros fijos (sin reloj) y se aplica en vivo.

## Arquitectura

```
HabitSiteComponent ── ref.listen(reduceMotionProvider) ──► BuildingComponent.reduceMotion
        │
        └─ showStage(stage) (sequences, jumps) ──────────► BuildingComponent
                                                              │  _workerSeconds (reloj, 0..14,84)
                                                              │  update(dt): avanza solo si stageHasWorkers(stage)
                                                              │  setBounce(x, y): guarda bounceY
                                                              │
         priority -2  WorkerLayerComponent(back)  ──┐         │
         priority -1  CraneComponent                │ leen    │
         priority  0  StagePictureComponent         │ crew ◄──┘ (WorkerCrew: seconds, stage, reduceMotion, bounceY)
         priority  1  WorkerLayerComponent(front) ──┘
                              │
                              ▼
            worker_timeline.dart (Dart puro, sin Flame)
              workerFrameAt(id, t) / workerStillFrame(id) ──► WorkerFrame
                              │
                              ▼
            paint_worker.dart: paintWorker(canvas, frame) · paintSparkle(...)
```

- Carpeta nueva `lib/game/building/workers/`:
  - `worker_timeline.dart`: la partitura (sin imports de Flame; usa `Offset` de `dart:ui` y `BuildingStage` de `lib/domain/`, como `truck_route.dart`).
  - `paint_worker.dart`: el dibujo del obrero y de la chispa.
  - `worker_layer_component.dart`: el componente de capa.
- Se borra `lib/game/building/workers_component.dart` (y `workerPoseAt`, `workerFeet`, `WorkerPose { a, b }`), como prevé `context/decisions.md` (2026-12-19: "el ciclo de poses está aislado en `WorkersComponent`, que es lo que se reemplaza").
- Cambia `lib/game/building/building_component.dart` (reloj, capas, `setBounce`, `reduceMotion`).
- `HabitSiteComponent` no cambia: ya publica `reduceMotion` en vivo y llama a `showStage`.

## Componentes e interfaces

### Partitura: `worker_timeline.dart` (R1, R2, R3, R4, R6)

- **Responsabilidad:** dado un obrero y un instante, devolver su cuadro. No guarda estado, no conoce Flame ni el canvas.
- **Interfaz:**

```dart
/// The four workers.
enum WorkerId { groundA, groundB, roof1, roof2 }

/// walk: arm down, bobbing while it moves. hammerUp / hammerDown: the two
/// halves of a strike. walk and hammerDown share the drawing (reference
/// pose "a", no hammer drawn); hammerUp is reference pose "b", the only
/// pose that shows the hammer (7.1).
enum WorkerPose { walk, hammerUp, hammerDown }

enum WorkerFacing { left, right }

/// back: drawn before the stage picture. front: after it.
enum WorkerLayer { back, front }

class WorkerFrame {
  const WorkerFrame({
    required this.position, // feet, px. Ground: from the plot diamond center.
                            // Roof: from the roof origin (see roofWorkerHeight).
    required this.facing,
    required this.pose,
    required this.bob,      // px, 0 or negative (up), down to -1.6
    required this.layer,
    required this.sparkle,  // null: none. 0..1: progress of the sparkle.
  });
  // == / hashCode / toString like SequenceFrame.
}

/// Loop of the ground workers (1.5); also the period of roof worker 2.
const workerLoopSeconds = 14.84;

/// B is A delayed by half a loop (1.6).
const groundBOffsetSeconds = 7.42;

/// Cycle of roof worker 1, played twice per loop (4.3).
const roof1CycleSeconds = 7.42;

/// The frame of [id] at [seconds] of the loop (any value; it wraps).
WorkerFrame workerFrameAt(WorkerId id, double seconds);

/// The fixed frame of [id] with reduce motion (6.1–6.3).
WorkerFrame workerStillFrame(WorkerId id);

/// Scale (0..1.3) and opacity (0..1) of a sparkle at [progress] (2.3).
({double scale, double opacity}) sparkleLook(double progress);

/// Whether [stage] shows ground workers A and B (1.1, 1.2): stages 0..6.
bool stageHasGroundWorkers(BuildingStage? stage);

/// Whether [stage] shows roof workers 1 and 2 (4.1, 4.2): stages 4..6.
bool stageHasRoofWorkers(BuildingStage? stage);

/// Height in px of the surface the roof workers stand on, above the plot
/// diamond center (4.1, 5.6); null without roof workers.
double? roofWorkerHeight(BuildingStage? stage);
```

- **Depende de:** `lib/domain/building_stage.dart`, `stages/stage_shapes.dart` (solo constantes `slabThickness`, `floorHeight`).

#### Recorrido del suelo (1.3, 1.4, 1.5, 2.1)

Rombo de 1,3 veces la parcela, centrado en ella (en tiles, de −0,3 a 2,3 en `u` y `v`; por fuera del cerco, que está a 0,12 tile del borde de la parcela). Vértices en px desde el centro del rombo (de `gpos`):

| Punto | px | Tile (`u`, `v`) |
|---|---|---|
| Esquina de arriba | (0; −41,6) | (−0,3; −0,3) |
| Esquina derecha | (83,2; 0) | (2,3; −0,3) |
| Esquina de abajo | (0; 41,6) | (2,3; 2,3) |
| Esquina izquierda | (−83,2; 0) | (−0,3; 2,3) |

Lado `L = 41,6·√5 ≈ 93,02 px`; vuelta de 372,08 px. A 36 px/s camina 10,336 s; con las tres paradas de 1,5 s da 14,836 s. Los 0,004 s que faltan para 14,84 los pasa quieto en la esquina de arriba (como la referencia: `gpos` 99,9704 % → 100 %).

Tramos del obrero A (segundos del bucle; B es el mismo con `t + 7,42`):

| # | Desde → hasta | Segundos | Qué hace | Mira a | Capa | Medios rebotes |
|---|---|---|---|---|---|---|
| 1 | arriba → parada 1 | 0 – 1,292 | camina | derecha | back | 7 |
| P1 | (41,6; −20,8), mitad del costado trasero derecho | 1,292 – 2,792 | martilla | izquierda (al edificio) | back | — |
| 2 | parada 1 → esquina derecha | 2,792 – 4,084 | camina | derecha | back | 7 |
| 3 | esquina derecha → parada 2 | 4,084 – 5,505 | camina | izquierda | front | 8 |
| P2 | (37,44; 22,88), 55 % del costado delantero derecho | 5,505 – 7,005 | martilla | izquierda (al edificio) | front | — |
| 4 | parada 2 → esquina de abajo | 7,005 – 8,168 | camina | izquierda | front | 6 |
| 5 | abajo → esquina izquierda (sin parada) | 8,168 – 10,752 | camina | izquierda | front | 15 |
| 6 | esquina izquierda → parada 3 | 10,752 – 11,914 | camina | derecha | back | 6 |
| P3 | (−45,76; −18,72), 45 % del costado trasero izquierdo | 11,914 – 13,414 | martilla | derecha (al edificio) | back | — |
| 7 | parada 3 → arriba | 13,414 – 14,836 | camina | derecha | back | 8 |
| — | quieto en la esquina de arriba | 14,836 – 14,84 | `walk`, sin rebote | derecha | back | — |

- Posición: interpolación lineal dentro de cada tramo (velocidad constante, 1.4). Los segundos se calculan en el código desde `L`, 36 px/s y las fracciones 0,5 / 0,55 / 0,45 del lado, no se copian redondeados.
- Capa (3.1–3.3, de `gback`/`gfront`): `front` si `t ∈ [4,084; 10,752)`, `back` en el resto. El cambio es en el instante exacto de la esquina; cada cuadro tiene una sola capa.
- Mirada (1.8, 2.4): la de la tabla (`gface`). Al caminar mira hacia donde avanza en x; detenido, hacia el edificio.

#### Rebote (1.9)

Onda triangular de 1,6 px: dentro de cada tramo de caminata de duración `d` con `n` medios rebotes (columna de la tabla, copiada de `gbob`), el medio período es `h = d / n`; con `τ` = segundos desde el inicio del tramo, `bob = −1,6 · tri(τ / h)`, donde `tri` sube de 0 a 1 en los medios pares y baja de 1 a 0 en los impares. Queda en 0 al detenerse, al martillar y en la espera de la esquina de arriba. Medio rebote ≈ 0,17–0,19 s (la lámina dice "cada 0,17 s").

#### Martillo y chispa (2.2, 2.3)

Para una parada que empieza en `s` (1,5 s), golpes `k = 0, 1, 2` (de `gpa`/`gpb`):

- `[s; s + 0,1)`: `hammerDown`.
- `[s + 0,1 + 0,45k; s + 0,3 + 0,45k)`: `hammerUp` (brazo arriba 0,2 s).
- `[s + 0,3 + 0,45k; …)`: `hammerDown` (brazo abajo 0,25 s; el último sigue hasta `s + 1,5`).
- Chispa: nace en cada bajada (`s + 0,3 + 0,45k`) y dura 0,24 s; `sparkle = (t − bajada) / 0,24`. `sparkleLook` (de `gpop`, interpolación lineal): de 0 a 0,1 s escala 0,5 → 1,3 con opacidad 1; de 0,1 a 0,24 s escala 1,3 → 0,4 y opacidad 1 → 0. Fuera de eso, `null`.

#### Obreros de arriba (4.1, 4.3, 4.4, 4.5)

Posiciones desde el **origen de arriba** = centro del rombo subido `roofWorkerHeight(stage)` (de `t1pos`/`t2pos`; en tiles caen dentro de la huella 0,2–1,5, lejos de las columnas del piso siguiente):

| Obrero | Punto | px | Tile (`u`, `v`) |
|---|---|---|---|
| 1 | Q1 | (−4,8; −15,2) | (0,45; 0,6) |
| 1 | Q2 | (24; −0,8) | (1,35; 0,6) |
| 2 | R | (−8; 8,8) | (1,15; 1,4) |

Obrero 1, con `c = t mod 7,42` (ciclo de 7,42 s, dos veces por bucle; de `t1*`):

| `c` (s) | Qué hace | Mira a | Medios rebotes |
|---|---|---|---|
| 0 – 1,5 | martilla en Q1 (parada que empieza en `s = 0`) | izquierda | — |
| 1,5 – 3,4 | camina Q1 → Q2 (32,2 px, ≈ 17 px/s) | derecha | 11 |
| 3,4 – 4,9 | martilla en Q2 (`s = 3,4`) | derecha | — |
| 4,9 – 6,8 | camina Q2 → Q1 | izquierda | 11 |
| 6,8 – 7,42 | espera en Q1, `walk` sin rebote | izquierda | — |

Obrero 2 (de `t2*`): siempre en R, mirando a la derecha, sin rebote; paradas de martillar en `[0,90; 2,40)` y `[9,02; 10,52)` del bucle, con los mismos golpes y chispas. El resto del tiempo, `walk` quieto.

Los dos de arriba tienen `layer = front` siempre (4.5).

Alto donde se paran (`roofWorkerHeight`; la referencia usa otras alturas de piso, −42 y −72, por eso se calcula con las nuestras):

| Estado | Superficie | Alto (px) |
|---|---|---|
| 4 Pisos bajos | losa sobre 3 pisos: `slabThickness + 3·floorHeight + slabThickness` | 56 |
| 5 Pisos altos | losa sobre 5 pisos | 88 |
| 6 Techo y vidrios | arriba de la pared de 5 pisos, sobre el techo a medias (no hay losa; decisión del usuario, 2026-12-29) | 84 |
| 0–3, 7 | — | `null` |

Encuadre (`design-system.md`, 136 px): en el estado 5, el obrero 1 en Q1 con el martillo arriba llega a 88 + 15,2 + 23,9 ≈ 127 px; con el rebote del edificio (×1,05), ≈ 131,5 px. Entra.

#### Reducir movimiento (6.1–6.3)

`workerStillFrame`: pose `hammerDown`, `bob = 0`, `sparkle = null`.

| Obrero | Posición | Mira a | Capa |
|---|---|---|---|
| A | P2 (37,44; 22,88) | izquierda | front |
| B | P3 (−45,76; −18,72) | derecha | back |
| 1 | Q1 (−4,8; −15,2) | izquierda | front |
| 2 | R (−8; 8,8) | derecha | front |

### Dibujo: `paint_worker.dart` (R7, 2.3)

- **Responsabilidad:** dibujar un obrero en un cuadro y la chispa.
- **Interfaz:**

```dart
/// Size factor over the reference base figure (7.2).
const workerScale = 1.35;

/// Draws one worker with its feet at [feet] plus `frame.bob` (the whole
/// figure and its sparkle move up; the shadow too, as in the reference),
/// mirrored when it faces left (7.3).
void paintWorker(Canvas canvas, Offset feet, WorkerFrame frame);

/// The four-point sparkle centered at [center], at [progress] (0..1).
void paintSparkle(Canvas canvas, Offset center, double progress);
```

- Geometría (de la referencia, en unidades base, ×1,35 al dibujar, mirando a la derecha, origen en los pies; mirando a la izquierda se espeja con `scale(−1, 1)` sobre x = 0, sombra incluida, como en la referencia):
  - Sombra: óvalo centro (1,4; 0,2), radios 4,4 × 1,5.
  - Piernas: (−2,6; −3,6) 2,4×3,6 y (0,2; −3,6) 2,4×3,6, radio 1, tonos claro / sombra del pantalón.
  - Brazos (pose `walk`/`hammerDown`): (−4,7; −6,6) 1,8×3,4 piel clara y (2,9; −6,6) 1,8×3,4 piel sombra, radio 0,9.
  - Chaleco: (−3,2; −7,0) 6,4×3,9 radio 1,5, mitad derecha (x ≥ 0) en sombra; franja (−3,2; −5,5) 6,4×0,8, mitad derecha en sombra.
  - Cabeza: círculo (0; −8,5) r 1,95, mitad derecha en sombra; ojos en (−0,8; −8,0) y (0,9; −8,0), r 0,38.
  - Casco: media elipse de 2,85 × 2,65 con base en y = −9,3, en tres franjas (clara x < −0,9, media, sombra x > 1,1); ala (−3,4; −9,6) 6,8×0,9 radio 0,45, mitad derecha en sombra.
  - Poses `walk` y `hammerDown`: no se dibuja el martillo (como la pose "a" de la referencia; 1.9, 6.2, 7.1).
  - Pose `hammerUp`: todo el cuerpo (no la sombra) sube 1,1; el brazo derecho es una línea (3,2; −6,0)→(5,0; −10,6) de 1,8 de ancho, punta redonda, piel sombra, dibujada antes del chaleco; mango (5,0; −10,4)→(5,4; −15,0) de 1,1; cabeza del martillo (3,6; −16,6) 3,6×2,0 radio 0,5, con su mitad derecha (5,4; −16,6) 1,8×2,0 en sombra.
  - Medidas finales: unos 12,7 × 16,1 px en `walk` (7.2); con el martillo arriba llega a 23,9 px de alto.
  - Chispa: estrella de cuatro puntas de radio 4,2 (curvas con puntos de control a 0,18 y 0,28 del radio), centrada en (13; −15) px desde los pies (sin escalar por 1,35; espejada con la mirada), escalada por `sparkleLook`.
- Rendimiento (8.1): cada pose (`walk`/`hammerDown` y `hammerUp`) se graba una vez en un `Picture` y se reproduce con `translate` + `scale`; el camino de la estrella se arma una vez. Los `Picture` se liberan en `onRemove` de la capa, como `StagePictureComponent`.
- **Colores:** todos salen de `SceneColors` y de la tabla de materiales de `context/design-system.md` (ver "Cambios de contexto previos"); no se define ninguno acá.

### `WorkerLayerComponent` (R3, R4, R5, R6)

- **Responsabilidad:** dibujar, en su capa, los obreros visibles del cuadro actual.
- **Interfaz:**

```dart
/// What the worker layers read from the building every frame.
abstract interface class WorkerCrew {
  double get workerSeconds;      // 0..workerLoopSeconds
  BuildingStage? get stage;
  bool get reduceMotion;
  double get bounceY;            // 1 when not bouncing
}

class WorkerLayerComponent extends PositionComponent {
  WorkerLayerComponent({required this.layer, required this.crew});
  final WorkerLayer layer;
  final WorkerCrew crew;

  /// The frames drawn by this layer now, in drawing order (for tests).
  @visibleForTesting
  List<WorkerFrame> get frames;

  @override
  void render(Canvas canvas);
}
```

- `render`: arma la lista de obreros visibles (`groundA`, `groundB` si `stageHasGroundWorkers(stage)`; `roof1`, `roof2` si `stageHasRoofWorkers(stage)`), toma `workerStillFrame(id)` con `reduceMotion` o `workerFrameAt(id, workerSeconds)` sin él, descarta los de la otra capa y dibuja cada uno con `paintWorker` (y `paintSparkle` si `sparkle != null`). Los de arriba se dibujan en `position + (0; −roofWorkerHeight(stage) · bounceY)`.
- Orden dentro de la capa: por `y` de los pies (el de más atrás primero), para que dos obreros que se cruzan se tapen bien.
- Las capas no se agregan ni se quitan por estado: siempre están, y sin obreros visibles no dibujan nada. Así aparecen y desaparecen en el mismo frame en que cambia `stage` (5.3–5.5).

### `BuildingComponent` (cambios) (R1, R5, R6)

- **Responsabilidad nueva:** dueño del reloj de los obreros y de las dos capas. Implementa `WorkerCrew`.
- **Interfaz:**

```dart
class BuildingComponent extends PositionComponent implements WorkerCrew {
  // Igual que hoy: plot, stage, showStage, crane, setBoomAngle.

  /// Seconds of the worker loop, 0..workerLoopSeconds. Starts at 0 when the
  /// component is created; runs only while the stage shows workers; never
  /// resets on a stage change.
  @override
  double get workerSeconds;

  @override
  bool reduceMotion; // getter/setter, as today; the layers read it.

  @override
  double get bounceY;

  @visibleForTesting
  WorkerLayerComponent get backWorkers;  // priority -2
  @visibleForTesting
  WorkerLayerComponent get frontWorkers; // priority 1

  void setBounce(double x, double y); // also stores y for the roof workers

  @override
  void update(double dt) {
    if (stageHasGroundWorkers(stage)) {
      _workerSeconds = (_workerSeconds + dt) % workerLoopSeconds;
    }
  }
}
```

- Prioridades de los hijos: capa trasera −2 (detrás de la grúa, que está en `tile(1,6; 0,1)`, por delante del costado trasero del recorrido), grúa −1, dibujo del estado 0, capa delantera 1.
- El reloj se envuelve con `%` en cada `update` para no perder precisión en sesiones largas; como 7,42 y 14,84 dividen el bucle, ningún obrero salta.
- El reloj sigue corriendo con "reducir movimiento" (como hoy): al desactivarlo, los obreros siguen desde donde va el tiempo (6.4).
- Sale `workers`, `_newWorkers` y el manejo de `WorkersComponent` en `showStage`.

## Interfaz (UI)

- **Pantallas y flujos:** solo la escena del mapa (`lib/game/`). No hay widgets nuevos ni textos.
- **Estados:** sin edificio (antes del inicio): no hay obreros. Estados 0–3: A y B. Estados 4–6: A, B, 1 y 2. Estado 7: ninguno. Reducir movimiento: cuadros fijos.
- **Componentes usados:** arte de Flame según `context/design-system.md` ("Escena", materiales del Obrero, "Elementos de obra animados", "Reducir movimiento").
- **Textos de interfaz:** ninguno.
- **Componentes o tokens nuevos propuestos:** ver "Cambios de contexto previos". No hay colores nuevos: todos los que usa la referencia ya existen en la paleta de la escena.
- **Links de diseño:** `sources/animacion/ObrerosCaminando.html`, `sources/animacion/Recorrido, cuadros clave y tiempos@2x.png`.

### Cambios de contexto previos (antes de implementar)

Este diseño no edita `context/`; estos cambios van primero, en commits `docs(context): ...`, y se anotan en `decisions.md`:

1. `context/design-system.md`, materiales del Obrero (líneas ~147–150):
   - Ojos: `#5E554B` (sombra del pantalón; hoy dice "Ojos y martillo `#2B231D`").
   - Martillo: mango `#C9A06C` (`soilDark`), cabeza `#9AA7B1` con sombra `#7F8E9A` (material Acero).
   - Franja del chaleco: clara `neutral.50` (`#FFF8EE`), sombra `#EBD9BE`.
   - Sombra en el piso: óvalo de contacto, `contactShadow` (`neutral.1000` al 13 %, dentro de la regla de 13–17 %; la referencia usa 15 %).
   - Chispa del martillo: `#FFC83D` (`yellow.300`).
   - En `SceneColors` se agregan alias (`workerHammerHandle`, `workerHammerHead`, `workerHammerHeadShadow`, `workerStripeShadow`, `workerShadow`, `workerSparkle`) que apuntan a los tokens existentes, sin repetir literales.
2. `context/design-system.md`, fila "Obrero" de "Elementos de obra animados" (línea ~292): figura de ~13×16 px (1,35 × la base de la referencia); dos del suelo que recorren el rombo de 1,3 × la parcela a 36 px/s con tres paradas de 1,5 s (3 golpes y chispa), bucle de 14,84 s, B media vuelta atrás; capas trasera y delantera; dos de arriba en los estados 4–6; el martillo solo se ve con el brazo arriba. Reemplaza "No caminan" y "1 o 2 obreros delante de la obra, sobre la parcela".
3. `context/design-system.md`, línea ~284: "Los estados 1 a 6 también muestran a los obreros" pasa a "los estados 0 a 6 muestran dos obreros del suelo; los estados 4 a 6, además, dos obreros sobre el último piso".
4. `context/design-system.md`, fila "Reducir movimiento" (línea ~305): "obreros quietos en la pose a" pasa a "obreros quietos en una parada fija (A delantero derecho, B trasero izquierdo, los de arriba en su punto), brazo abajo sin martillo a la vista, sin rebote ni chispa".
5. `context/spec.md`: línea ~37 ("un obrero" en el estado 0) pasa a "dos obreros"; §7 línea ~72 ("obreros con movimiento complejo" fuera de alcance) se ajusta a "obreros que esquivan o reaccionan" (lo que esta feature deja afuera).
6. `context/decisions.md`: fila nueva con la decisión de esta feature (recorrido, paradas, capas, obreros de arriba, reducir movimiento, partitura pura) que da por cumplida la del 2026-12-19, y las decisiones del usuario del 2026-12-29: B a 7,42 s de A aunque coincidan detenidos dos ventanas de ~0,49 s por bucle; B arranca donde lo pone su atraso; los tiempos del HTML son la única fuente (no las leyendas de la lámina); martillo visible solo con el brazo arriba; obreros de arriba del estado 6 a 84 px sobre el techo a medias.

## Modelos de datos

No se guarda nada: el estado de los obreros se calcula desde el reloj y la etapa, como el del edificio (`CLAUDE.md`). El reloj no se persiste: al abrir la app los obreros arrancan del segundo 0.

Invariantes de `WorkerFrame` (cubiertos por tests):

- `bob ∈ [−1,6; 0]`; `bob == 0` si `pose != walk` o si el obrero no se mueve.
- `sparkle != null` solo si `pose == hammerDown` y dentro de los 0,24 s posteriores a una bajada.
- Obreros de arriba: `layer == front`.
- `workerFrameAt(id, t) == workerFrameAt(id, t + 14,84)` para todo `id` y `t`.
- `workerFrameAt(groundB, t) == workerFrameAt(groundA, t + 7,42)`.
- `workerFrameAt(roof1, t) == workerFrameAt(roof1, t + 7,42)`.

## Flujo de datos

**Crear el hábito, avanzar a la etapa 4 y seguir caminando (1.7, 5.1, 5.2, 5.3)**

1. `HabitSiteComponent` crea `BuildingComponent` sin etapa y la secuencia de inicio. `workerSeconds = 0` y no avanza (`stage == null`).
2. En el cambio de la secuencia, `showStage(plotMarked)`. Desde el `update` siguiente el reloj avanza; la capa trasera dibuja A en la esquina de arriba (t = 0, tramo 1, `back`) y la delantera dibuja B en `workerFrameAt(groundA, 7,42)`: (24,1; 29,6), en el costado delantero derecho, unos 27 px antes de la esquina de abajo, a la que llega a los 0,75 s (1.7).
3. Días después, el paso 3 → 4: mientras pasan el camión y el polvo, `update` sigue sumando `dt` (5.1); el polvo está por encima del edificio y tapa a los obreros que quedan debajo.
4. En el cambio (`V + 0,6`), `showStage(lowerFloors)`: el reloj no se toca (5.2) y en ese mismo render la capa delantera agrega 1 y 2 en `workerFrameAt(roof*, workerSeconds)` a 56 px (5.3).
5. En el rebote, `setBounce(x, y)` guarda `y` y los de arriba suben con la losa (`56 · y`).

**Reducir movimiento en vivo (6.4)**

1. El sistema activa la opción; `ReduceMotionSync` publica `true` en `reduceMotionProvider`.
2. `HabitSiteComponent` lo pasa a `BuildingComponent.reduceMotion`.
3. En el render siguiente, las capas usan `workerStillFrame`: A delante en P2, B detrás en P3, sin rebote ni chispa. Al desactivarlo, vuelven a `workerFrameAt(id, workerSeconds)`.

## Manejo de errores

| Condición | Manejo | Requisito relacionado |
|---|---|---|
| `stage == null` (antes del inicio) | Ninguna capa dibuja; el reloj no avanza | 1.7 |
| Estado 7 | Ninguna capa dibuja; el reloj se detiene | 1.2, 4.2, 5.5 |
| Corrección 7 → 6 | Vuelven los obreros donde quedó el reloj | 5.2 |
| Paso 4 → 3 (destildar) | Los de arriba dejan de dibujarse en el mismo render | 5.4 |
| Paso 5 → 6 | Los de arriba bajan de 88 a 84 px | 5.6 |
| Cambio de etapa en medio de una parada o de una chispa | El cuadro no depende de la etapa (salvo el alto de arriba): la parada sigue | 5.2 |
| "Reducir movimiento" cambia en medio de una parada | Se pasa al cuadro fijo en el mismo render; al volver, se retoma desde el reloj | 6.4 |
| `dt` grande (app en segundo plano) | `%` sobre el bucle; la partitura acepta cualquier `t ≥ 0` | 1.5 |
| `t` en el borde exacto de un tramo | Intervalos cerrados a la izquierda y abiertos a la derecha: un solo tramo, una sola capa | 3.3 |
| Edificio rebotando | Solo se escala el dibujo; los de arriba siguen la losa con `bounceY`; los del suelo no cambian | 5.1 |

## Estrategia de testing

Verificación de cada tarea: `flutter analyze && flutter test`.

- **Unitario, partitura** (`test/game/building/workers/worker_timeline_test.dart`):
  - Vértices y paradas: A en (0; −41,6) en t = 0; en P1 durante `[1,292; 2,792)`, en P2 durante `[5,505; 7,005)`, en P3 durante `[11,914; 13,414)`; nunca detenido en el costado delantero izquierdo (1.3, 2.1).
  - Velocidad: entre dos instantes del mismo tramo, distancia / tiempo = 36 px/s (1.4).
  - Bucle y desfase: `frame(t) == frame(t + 14,84)`; `B(t) == A(t + 7,42)` (1.5, 1.6).
  - Cuadros clave (solo tiempos del HTML; las leyendas de la lámina no se usan): 0,6 s A camina por detrás mirando a la derecha; 4,084 s A dobla en la esquina derecha y pasa a `front`; 5,9 s A detenido en el costado delantero derecho, martillando, mirando a la izquierda; 10,752 s A dobla en la esquina izquierda y pasa a `back`; 11,914 s A se detiene en el costado trasero izquierdo; 14,3 s A vuelve hacia la esquina de arriba (3.1–3.3).
  - Arranque: en t = 0, A en (0; −41,6) y B en (24,1; 29,6) mirando a la izquierda, `front`; B llega a la esquina de abajo a los 0,748 s (1.7).
  - Golpes: 3 subidas por parada, de 0,2 s; bajadas de 0,25 s; no se mueve durante la parada (2.2).
  - Chispa: aparece en cada bajada, `null` a los 0,24 s; `sparkleLook(0) = (0,5; 1)`, pico 1,3 a 0,1 s, `opacity = 0` al final (2.3).
  - Mirada: hacia donde avanza al caminar; hacia el edificio en cada parada (1.8, 2.4).
  - Rebote: entre −1,6 y 0 al caminar; 0 al martillar (1.9).
  - A y B detenidos a la vez (2.5): solo en `[5,505; 5,994)` y `[12,925; 13,414)` (cada ventana < 0,5 s); en el resto del bucle, a lo sumo uno detenido.
  - Arriba: obrero 1 en Q1 / Q2 con los tiempos de la tabla y período 7,42 s; obrero 2 siempre en R mirando a la derecha, dos paradas por bucle con 3 golpes y chispa; siempre `front` (4.3–4.5).
  - `stageHasGroundWorkers`, `stageHasRoofWorkers` y `roofWorkerHeight` para los 8 estados y `null`; las alturas coinciden con `slabThickness`/`floorHeight` (1.1, 1.2, 4.1, 4.2, 5.6).
  - Cuadros fijos: posiciones, mirada, capa, pose `hammerDown`, sin rebote ni chispa (6.1–6.3).
- **Unitario, dibujo** (`test/game/building/workers/paint_worker_test.dart`, con el canvas que graba llamadas de los tests actuales):
  - Medidas: ~13 × 16 px en `walk` (7.2). `walk` y `hammerDown` no dibujan martillo; `hammerUp` dibuja martillo con mango y cabeza (1.9, 7.1).
  - Mirando a la izquierda es el espejo exacto de mirando a la derecha (7.3).
  - Solo colores de `SceneColors` del material del obrero; los alias nuevos apuntan a los tokens existentes y no repiten literales (como los tests de tokens actuales).
  - Encuadre: con cualquier pose y cuadro, nada pasa de 136 px de alto ni de ±92 px de ancho.
- **Integración, escena** (`test/game/building/building_component_test.dart`, `test/game/plot/habit_site_component_test.dart`):
  - Prioridades: capa trasera < grúa < dibujo del estado < capa delantera (3.1, 3.2).
  - Cada obrero aparece en una sola capa en cada frame, también en las esquinas (3.3).
  - Estados 0–3: dos obreros; 4–6: cuatro; 7: ninguno (1.1, 1.2, 4.1, 4.2).
  - El reloj avanza con `update` y no se reinicia con `showStage` (5.2); los de arriba aparecen y desaparecen en el mismo frame del cambio (5.3–5.5) y cambian de alto (5.6).
  - Durante una secuencia de avance, los obreros siguen cambiando de cuadro (5.1).
  - `reduceMotion` en vivo: cuadros fijos al activarlo, reloj al desactivarlo (6.4).
  - Con rebote, los de arriba siguen la altura de la losa.
- **Manual en el A55:** tamaño del recorrido (pregunta abierta), los de arriba en el estado 6 parados a 84 px sobre el techo a medias (que no floten ni se hundan en él), que los obreros se vean bien con el polvo y el camión, y 60 fps con `flutter run --profile` en el estado 5 durante una secuencia con camión y polvo (8.1).
- **Se borran o reescriben:** `test/game/building/workers_component_test.dart` (se reemplaza por los dos archivos nuevos) y las pruebas de `workers`/`WorkerPose.a/b` en `building_component_test.dart` y `habit_site_component_test.dart`.

## Riesgos

- **Árboles vecinos:** el recorrido sale 0,3 tile de la parcela y el despeje (`plot_clearing.dart`) solo saca lo que toca la parcela 2×2. Un árbol cerca puede quedar pisado, y como los obreros se dibujan con la prioridad del edificio, uno que va por atrás puede quedar dibujado delante de un árbol que debería taparlo (o al revés por delante). Esquivar está fuera de alcance; se revisa en el A55.
- **Camión:** sus carriles (`truck_route.dart`, `_frontLane = 2,3`, `_backLane = −0,3`) coinciden con los lados del recorrido. Con el camión estacionado, un obrero puede pasar "a través" de él; el orden lo decide la prioridad del camión frente a la del edificio. Reaccionar al camión está fuera de alcance.
- **Polvo:** el polvo tapa la parcela, pero el recorrido es más ancho (±83 px), así que en las esquinas izquierda y derecha los obreros asoman fuera de la nube. Es coherente con 5.1.
- **Rendimiento:** hasta 4 obreros + chispas por frame, con `Picture` grabados por pose; se mide en el A55 (8.1).

## Decisiones de diseño y trade-offs

- **Decisión:** partitura pura `workerFrameAt` + capas que solo dibujan — **Justificación:** sigue el patrón de `sequenceFrame`; los cuadros clave se prueban sin Flame y sin esperar tiempo real — **Alternativa considerada:** `MoveEffect.along` + `SequenceEffect` + `SpriteAnimationComponent` (lo sugiere la lámina, "Para Flame"): efectos con estado propio, difíciles de sincronizar entre A, B y los de arriba, de congelar en un cuadro fijo y de probar en instantes exactos.
- **Decisión:** el reloj vive en `BuildingComponent` y solo avanza con obreros visibles — **Justificación:** el edificio dura toda la vida del hábito, así que los cambios de etapa no lo reinician (5.2) y el bucle arranca en 0 al aparecer el estado 0 (1.7) — **Alternativa considerada:** un reloj por capa o por componente de obreros, que se reiniciaba cada vez que se agregaba el componente.
- **Decisión:** dos capas siempre presentes, con prioridades −2 y 1 — **Justificación:** cada obrero cae en una sola capa por cuadro (3.3) y aparecen/desaparecen en el mismo render del cambio de etapa (5.3–5.5) sin agregar ni quitar componentes — **Alternativa considerada:** dos copias del obrero con opacidad 0/1 (como `gback`/`gfront` de la referencia), que duplica trabajo de dibujo.
- **Decisión:** los números de las paradas y del rebote se derivan de la geometría (`L`, 36 px/s, 0,5/0,55/0,45) y de la tabla de medios rebotes de `gbob` — **Justificación:** reproduce la referencia cuadro a cuadro y los tests usan los mismos tiempos — **Alternativa considerada:** un rebote de período fijo (0,17 s) para todo: más simple, pero no termina en 0 al llegar a las paradas.
- **Decisión:** se mantiene 36 px/s y se espera 0,004 s en la esquina de arriba para cerrar los 14,84 s — **Justificación:** es lo que hace la referencia y cumple 1.4 y 1.5 a la vez — **Alternativa considerada:** bajar la velocidad a 35,985 px/s para que cierre exacto.
- **Decisión:** el obrero se espeja entero, sombra incluida — **Justificación:** es lo que hace la referencia y lo que pide 7.3 — **Alternativa considerada:** dejar la sombra siempre a la derecha (regla de luz de `design-system.md`); la diferencia es de 2 px y se puede pedir en la revisión.
- **Decisión:** la sombra usa `contactShadow` (13 %) y no un 15 % nuevo — **Justificación:** está dentro de la regla de 13–17 % y evita un token nuevo — **Alternativa considerada:** un token `#2B231D` al 15 % como en la referencia.

- **Decisión:** B va exactamente 7,42 s detrás de A, como la referencia, aunque los dos queden detenidos a la vez dos veces por bucle (`[5,505; 5,994)` y `[12,925; 13,414)`, ~0,49 s cada una) (decisión del usuario, 2026-12-29) — **Justificación:** sigue la referencia y 1.6; 2.5 se reescribió para describir este comportamiento — **Alternativa considerada:** acercar B a 1,5–2,7 s de A o mover las paradas para que nunca coincidan, lo que se aparta de la referencia.
- **Decisión:** B arranca en el punto del bucle que le da su atraso: (24,1; 29,6), unos 27 px antes de la esquina de abajo, a la que llega a los 0,75 s (decisión del usuario, 2026-12-29) — **Justificación:** es coherente con 1.6 y con la referencia; 1.7 se reescribió — **Alternativa considerada:** arrancar B en la esquina de abajo, que obligaría a un desfase distinto de media vuelta.
- **Decisión:** los tiempos del HTML son la única fuente; las leyendas de la lámina (2,4 s, 9,0 s, 12,3 s) no se usan (decisión del usuario, 2026-12-29) — **Justificación:** las leyendas no coinciden con el HTML ni con la línea de tiempo de la propia lámina (A dobla la esquina derecha a los 4,084 s; a los 9,0 s B martilla en P1; a los 12,3 s el detenido en el costado izquierdo es A) — **Alternativa considerada:** ajustar la partitura a las leyendas, lo que rompe velocidad y paradas.
- **Decisión:** el martillo solo se ve con el brazo arriba (pose `hammerUp`); al caminar y con el brazo abajo no se dibuja (decisión del usuario, 2026-12-29) — **Justificación:** es lo que hace la referencia (pose "a" sin martillo); 1.9, 6.2 y 7.1 se reescribieron — **Alternativa considerada:** dibujar el martillo colgando, que no está en la referencia.
- **Decisión:** en el estado 6 los obreros de arriba se paran a 84 px, sobre el techo a medias (arriba de la pared de 5 pisos); se revisa en el A55 (decisión del usuario, 2026-12-29) — **Justificación:** el estado 6 no tiene losa arriba; 84 px es el alto de la pared — **Alternativa considerada:** mantenerlos a 88 px como en el estado 5, que los deja flotando.

## Preguntas abiertas

1. **Tamaño del recorrido** (ya en requirements): 1,3 veces la parcela, por fuera del cerco y sobre las casillas vecinas. El usuario lo revisa en el A55 y puede pedir cambiarlo.
