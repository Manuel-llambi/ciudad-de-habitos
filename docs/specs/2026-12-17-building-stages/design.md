# Diseño — Estados 1 a 7 del edificio y animación de avance

**Estado:** Aprobado (2026-12-17); modificado y aprobado el 2026-12-21 (camión desde el borde del mapa)
**Fecha:** 2026-12-17
**Requisitos:** ./requirements.md

## Resumen

El edificio deja de ser un dibujo fijo del estado 0: pasa a ser un contenedor que muestra cualquier estado (una `Picture` por estado, grabada al primer uso), con la grúa y los obreros como piezas aparte. `HabitSiteComponent` escucha el hábito, clasifica cada cambio (inicio, avance, inauguración, corrección, salto o nada) con una función pura y arranca una `ConstructionSequence`. La secuencia no usa efectos encadenados de Flame: lee una **línea de tiempo pura** (`sequenceFrame(kind, style, t, travel: V)`, Dart sin Flame) que dice dónde está el camión, cómo está el polvo, cuánto rebota el edificio, cuánto gira la pluma y si ya cambió el estado. La ruta del camión (borde del mapa, carril, estacionamiento y vista) la calcula otra función pura, `truckRouteFor(plot)`, y su largo da el tiempo de viaje V a 3 tiles por segundo. Los componentes solo dibujan ese cuadro. Nunca hay más de una secuencia: una nueva termina la anterior al instante. "Reducir movimiento" llega desde la interfaz por un provider de Riverpod.

## Arquitectura

```
HabitStore (Riverpod) ──habit──► HabitSiteComponent
                                   │ transitionFor(from, to)            [puro]
                                   ▼
                           ConstructionSequence ──t──► sequenceFrame(kind, style, t, travel: V)  [puro]
                                   │ truckRouteFor(building.plot)        [puro] ──► V = largo / 3
                             │      │      │                 │
                   TruckComponent  DustCloud  Confetti        │ frame
                             └──────┴──────┴──── world        ▼
                                                  BuildingComponent
                                                   ├─ CraneComponent    (estados 3–5)
                                                   ├─ StagePicture      (estado actual, rebote)
                                                   └─ WorkersComponent  (estados 0–6)

CityApp ──MediaQuery.disableAnimations──► ReduceMotionSync ──► reduceMotionProvider ──► escena
```

- Todo vive en `lib/game/building/` salvo `reduceMotionProvider` (`lib/game/motion/`) y `ReduceMotionSync` (`lib/ui/`). El dominio no cambia: el estado sale de `Habit.stage`.
- La escena y la interfaz se siguen comunicando solo por Riverpod.

## Componentes e interfaces

### `transitionFor` (R1: 1.4; R2: 2.1; R3: 3.1, 3.4; R4: 4.1; R5: 5.1; R7: 7.4)

- **Responsabilidad:** decidir qué secuencia corresponde a un cambio de estado. Dart puro, en `lib/game/building/stage_transition.dart`.
- **Interfaz:**

```dart
enum StageTransition { start, advance, inauguration, correction, jump }

/// Null when nothing changes (same stage, or the habit is gone).
StageTransition? transitionFor(BuildingStage? from, BuildingStage? to);
```

- Reglas: `null → plotMarked` es `start`; `N → N+1` es `advance`, salvo `roofAndGlass → inaugurated`, que es `inauguration`; `N → N−1` es `correction`; cualquier otro cambio entre dos estados (un salto de más de uno) es `jump`, sin animación; mismo estado, o `to == null`, es `null`.

### `truckRouteFor` (R2: 2.6–2.9)

- **Responsabilidad:** calcular la ruta del camión para una parcela. Dart puro, en `lib/game/building/truck_route.dart` (usa `Offset` de `dart:ui`, como `truck_component.dart`; sin Flame).
- **Interfaz:**

```dart
const truckSpeed = 3.0; // tiles per second

enum MapEdge { northEast, northWest, southEast, southWest }

/// Which drawing of the truck to use; [mirrored] flips it horizontally.
enum TruckView { front, back }

class TruckRoute {
  final MapEdge edge;
  final Offset spawnUV;   // footprint center when it appears and disappears
  final Offset parkedUV;  // footprint center when parked
  final TruckView view;
  final bool mirrored;
  double get length;      // tiles, spawnUV → parkedUV
  double get travelTime;  // length / truckSpeed: V
}

TruckRoute truckRouteFor(Plot plot);
```

- **Coordenadas:** `(u, v)` relativas a la esquina de la parcela, de 0 a 2 por eje, como hoy en `truck_component.dart`. En el mapa, `x = plot.x + u` e `y = plot.y + v`. En pantalla, `+v` va hacia abajo a la izquierda y `+u` hacia abajo a la derecha.
- **Bordes:** noreste es `y = 0`, noroeste `x = 0`, sureste `x = 16` y suroeste `y = 16`. La distancia de la parcela a cada uno es `plot.y`, `plot.x`, `14 − plot.x` y `14 − plot.y`. Gana la menor; en un empate, el orden es noreste, noroeste, sureste, suroeste (2.6).
- **Carril y estacionamiento**, con el camino de hoy (`truckParkedUV = (2.3, 0.55)`, a 0,3 tile del lado `u = 2`) como base y sus simetrías:

| Borde | Avanza hacia | Carril de adelante | Carril de atrás | Estaciona en | Vista |
|---|---|---|---|---|---|
| Noreste | `+v` | `u = 2,3` | `u = −0,3` | `v = 0,55` | `front` |
| Noroeste | `+u` | `v = 2,3` | `v = −0,3` | `u = 0,55` | `front`, espejada |
| Sureste | `−u` | `v = 2,3` | `v = −0,3` | `u = 1,45` | `back`, espejada |
| Suroeste | `−v` | `u = 2,3` | `u = −0,3` | `v = 1,45` | `back` |

- El carril de adelante se usa si el camión entra entero en el mapa (su huella de 0,5 tile de ancho, centrada en el carril, no pasa de `x = 16` o `y = 16`); si no, el carril de atrás (2.7). Con parcelas de coordenadas enteras, el de adelante falla solo cuando la parcela toca el borde sureste (para los carriles `u`) o el suroeste (para los carriles `v`), y ahí el de atrás siempre entra.
- **Aparición (2.8):** sobre el carril, con la huella entera dentro del mapa y apoyada en el borde: su centro a 0,5 tile del borde (la mitad del largo de la huella). Por ejemplo, desde el noreste, `spawnUV = (2,3, 0,5 − plot.y)`.
- `length` es la distancia entre `spawnUV` y `parkedUV`. En una parcela pegada a su borde más cercano es de 0,05 tile, y el viaje dura menos de un cuadro.

### `sequenceFrame` (R2: 2.1–2.5, 2.7; R3: 3.1, 3.5; R4: 4.1–4.3; R5: 5.2; R6: 6.4; R8: 8.1)

- **Responsabilidad:** la línea de tiempo de "Secuencias de cambio de estado" de `context/design-system.md`, como función pura del tiempo. En `lib/game/building/sequence_timeline.dart`, sin imports de Flame ni Flutter.
- **Interfaz:**

```dart
enum SequenceStyle { full, reduced }

class SequenceFrame {
  final double? truckProgress;   // null: no truck. 0 = at spawnUV (map edge), 1 = parked
  final double truckBedTilt;     // degrees, 0..18
  final DustPhase dustPhase;     // none, rising, peak, fading
  final double dustSpread;       // 0..1 inside the phase
  final double dustOpacity;      // 0..0.95
  final bool stageSwapped;       // true from the peak on
  final double bounceY;          // 1..1.05 height scale
  final double bounceX;          // 1..1.012 width scale
  final double boomAngle;        // degrees, 0..12
  final bool confettiStarted;
  final bool done;
}

/// [travel] is the route's travelTime (V); ignored when the sequence has no truck.
Duration sequenceLength(StageTransition kind, SequenceStyle style, {required double travel});
SequenceFrame sequenceFrame(StageTransition kind, SequenceStyle style, double t, {required double travel});
```

- Tiempos (`full`), con `V = travel`: todo lo que hoy pasa desde que el camión llega se corre a partir de V.

| Tramo | Avance, inicio e inauguración |
|---|---|
| 0 → V | El camión viaja de `spawnUV` a `parkedUV` (`truckProgress` de 0 a 1). Velocidad media 3 tiles/s; frena en los últimos `min(0,3 s, V)` |
| V → V + 0,4 | Estacionado: la caja sube de 0° a 18° y el polvo nace (`rising`) |
| V + 0,4 → V + 0,8 | Polvo en el pico (`peak`); `stageSwapped` desde V + 0,6 |
| V + 0,8 → V + 1,4 | El polvo se disipa (`fading`), el edificio rebota, la pluma gira y la caja baja |
| V + 0,8 → 2V + 0,8 | El camión vuelve marcha atrás, arrancando despacio (`truckProgress` de 1 a 0); al llegar a 0 deja de estar (`null`) |
| V + 0,8 | Arranca el confeti, solo en `inauguration`; cae 1,5 s |

- `done` llega cuando terminó todo: `max(2V + 0,8, V + 1,4)` en avance e inicio, y `max(2V + 0,8, V + 2,3)` en la inauguración. En la parcela del centro, `Plot(7, 7)` (V = 7,05 / 3 = 2,35 s), el cambio de estado es a 2,95 s y el avance termina a 5,5 s.
- Sin cambios: la corrección (0,6 s, cambio a 0,3 s) y `reduced` (0,3 s, o 1,65 s en la inauguración; cambio a 0,15 s), que no tienen camión y no usan `travel`. La pluma gira solo cuando el estado nuevo tiene grúa (`structure`, `lowerFloors`, `upperFloors`); en el paso `upperFloors → roofAndGlass` la grúa se va con el cambio de estado, debajo del polvo.
- Las curvas de cada tramo (el frenado y el arranque del camión, la forma del rebote) las elige la implementación y quedan en el Decision log. El frenado no puede cambiar que el camión esté en `parkedUV` exactamente a V ni la velocidad media de 3 tiles/s.

### `paintStage` y `stageTopHeight` (R1: 1.1, 1.3)

- **Responsabilidad:** dibujar cada estado con los materiales del DS, anclado en el centro del rombo de la parcela, y decir cuánto mide hacia arriba (para el polvo).
- **Interfaz:** un archivo por estado en `lib/game/building/stages/` (`paint_plot_marked.dart` (ya existe como `paintPlotMarked`, se mueve), `paint_excavation.dart`, …, `paint_inaugurated.dart`), con los helpers comunes (`tile`, `fill`, `polygon`, cerco, andamio) en `stages/stage_shapes.dart`.

```dart
void paintStage(Canvas canvas, BuildingStage stage);
double stageTopHeight(BuildingStage stage); // px above the plot diamond center, <= 136
```

- Sin la grúa ni los obreros: esos son componentes aparte.

### `BuildingComponent` (modificado) (R1: 1.1–1.3, 1.5; R2: 2.3; R6: 6.1–6.3)

- **Responsabilidad:** contenedor del edificio en la parcela, ordenado en profundidad como hoy (`depthPriority` del centro de la parcela). Ya no dibuja: sus hijos, en este orden, son `CraneComponent`, `StagePictureComponent` y `WorkersComponent`.
- **Interfaz:**

```dart
class BuildingComponent extends PositionComponent {
  BuildingComponent({required Plot plot, BuildingStage? stage});
  BuildingStage? get stage;            // null: empty plot (start sequence)
  void showStage(BuildingStage? stage); // swaps picture, crane and workers
  void setBounce(double x, double y);   // scale of the stage picture, from the base
  void setBoomAngle(double degrees);
}
```

- `StagePictureComponent` guarda en un mapa la `Picture` de cada estado (grabada la primera vez) y las libera en `onRemove`.
- La grúa se ve solo en `structure`, `lowerFloors` y `upperFloors`; los obreros, de `plotMarked` a `roofAndGlass`.

### `CraneComponent`, `WorkersComponent` (R6: 6.1–6.5; R8: 8.2)

- **`CraneComponent`:** dibuja la grúa del material Grúa, atrás a la derecha de la obra como en el lienzo; la pluma rota `boomAngle` alrededor de la torre.
- **`WorkersComponent`:** dos obreros en posiciones fijas delante de la obra; cuenta su propio tiempo y alterna pose a / pose b cada 0,5 s. Con `reduceMotionProvider` en `true` queda en la pose a.

```dart
WorkerPose workerPoseAt(double seconds); // pure: a for [0, .5), b for [.5, 1), ...
```

### `TruckComponent`, `DustCloudComponent`, `ConfettiComponent` (R2: 2.4, 2.5, 2.7–2.10; R3: 3.1, 3.5; R7: 7.3; R8: 8.3)

- **`TruckComponent`:** recibe la `TruckRoute`. Con `truckProgress` se ubica en la recta de `spawnUV` a `parkedUV` y con `truckBedTilt` levanta la caja. Dibuja la vista de la ruta (`front` es el dibujo de hoy; `back` es el nuevo de "Elementos de obra animados", con la caja adelante y la cabina al fondo), espejada con `canvas.scale(-1, 1)` cuando `mirrored`. La caja gira sobre su bisagra en las dos vistas.
- **Profundidad (2.10):** en cada `apply` el camión toma `priority = depthPriority(centro de su huella en el mapa)`, la misma regla que el edificio y la decoración, así un árbol más cercano a la cámara lo tapa y él tapa a uno más lejano. Flame reordena a los hijos del mundo cuando cambia una prioridad.
- **`DustCloudComponent`:** círculos del material Polvo. Recibe la `TruckRoute` (2.4): el polvo que nace junto a las ruedas sale del lado visible del camión estacionado en `route.parkedUV` (hoy está fijo en `truckParkedUV`), y la nube del pico, además de la parcela y las filas apiladas hasta `max(stageTopHeight(from), stageTopHeight(to))`, suma círculos sobre la huella del camión estacionado, así lo tapa en cualquiera de los lugares donde puede estacionar (siete alcanzables: el carril de atrás del suroeste nunca gana, porque pide una parcela pegada al borde sureste y ahí gana el sureste). En la corrección y con `reduced` no hay camión: la nube no cambia. Posiciones y tamaños con un generador con semilla (`SeededRandom` de `scatter/`), así los tests son deterministas.
- **`ConfettiComponent`:** unas 40 piezas (12 con `reduced`) del material Confeti que caen desde arriba del edificio durante 1,5 s y después se quita sola. Arranca cuando el cuadro marca `confettiStarted`.
- **Prioridades:** con `top = max(building.priority, depthPriority(parkedUV en el mapa))`, el polvo va en `top + 1` y el confeti en `top + 2`. Así el polvo tapa al camión estacionado y al edificio (2.4), sea cual sea el carril, y el confeti va por encima de los dos.

### `ConstructionSequence` (R2–R5, R7: 7.1–7.4)

- **Responsabilidad:** correr una secuencia: al crearse calcula `route = truckRouteFor(building.plot)`; suma su tiempo en `update(dt)`, pide `sequenceFrame(..., travel: route.travelTime)` y lo aplica al edificio, al camión, al polvo y al confeti. En el primer cuadro con `stageSwapped` llama `building.showStage(to)`. Al llegar a `done`, se quita junto con sus piezas. En la inauguración `done` llega cuando terminaron el confeti y el viaje de vuelta, así `finishNow` también puede quitarlo (7.1) y nunca queda confeti suelto.
- **Interfaz:**

```dart
class ConstructionSequence extends Component {
  ConstructionSequence({
    required BuildingComponent building,
    required StageTransition kind,
    required BuildingStage to,
    required SequenceStyle style,
  });
  void finishNow(); // shows `to`, resets bounce and boom, removes truck, dust, confetti
  // (the truck too, wherever it is on its route)
}
```

### `HabitSiteComponent` (modificado) (R1: 1.2, 1.4; R5: 5.1; R7: 7.1, 7.2, 7.4)

- **Responsabilidad:** escuchar **cada** cambio de `habitStoreProvider` (hoy solo escucha la creación). Con un hábito guardado al montar, agrega el edificio en su estado, sin secuencia (1.2). Ante cada cambio: `transitionFor(current, habit.stage)`, con `current = sequence?.to ?? building.stage` (el estado al que va la secuencia en curso, si hay una; así un guardado fallido en medio del avance da `correction` y un hábito republicado con los mismos días no corta la animación); `null` no hace nada; `jump` llama `showStage` directo; el resto termina la secuencia en curso con `finishNow()` y arranca una nueva. En `start` primero retira los árboles y centra la cámara (como hoy) y agrega el edificio vacío.

### `reduceMotionProvider` y `ReduceMotionSync` (R8)

- **`reduceMotionProvider`** (`lib/game/motion/reduce_motion_provider.dart`): `NotifierProvider<ReduceMotion, bool>`, `false` por defecto, con `set(bool)`.
- **`ReduceMotionSync`** (`lib/ui/reduce_motion_sync.dart`): widget sin dibujo propio que envuelve la escena en `CityApp`; en `didChangeDependencies` lee `MediaQuery.disableAnimationsOf(context)` y lo publica en el provider con `addPostFrameCallback` (Riverpod no deja modificar un provider mientras se construye el árbol). No es un componente visual del DS: solo pasa un dato.
- La secuencia lee el provider al arrancar (`SequenceStyle.reduced` o `full`); los obreros lo escuchan.

### `SceneColors` (modificado)

- Agrega los materiales Obrero, Camión y Polvo de `context/design-system.md` y los de los estados 1 a 7 que todavía no estén (pared, zócalo, techo, chimenea, vidrio, ventana sin vidrio, puerta, toldo, hormigón, acero, armadura, andamio, grúa, cerco, bandera, confeti).

## Interfaz (UI)

- **Pantallas y flujos:** no cambian. La única pieza nueva en `lib/ui/` es `ReduceMotionSync`, que no dibuja.
- **Componentes usados:** ninguno nuevo de `ds_ui`.
- **Textos de interfaz:** ninguno (los mensajes quedan para otra feature).
- **Componentes o tokens nuevos propuestos:** ya agregados a `context/design-system.md` y `context/decisions.md` (2026-12-17). La vista de atrás del camión y la línea de tiempo con V, el 2026-12-21; sin colores nuevos.
- **Links de diseño:** `sources/screenshots/Etapas de obra@2x.png`, `Edificio inaugurado@2x.png` y `Elementos de obra animados@2x.png`.

## Modelos de datos

No hay datos nuevos ni cambios en lo guardado: el estado sale de `Habit.stage`, el confeti no se recuerda y las secuencias viven solo en memoria. Invariantes:

- Como máximo una `ConstructionSequence` en el mundo.
- Fuera de una secuencia, `building.stage == habit.stage`.
- `stageTopHeight(stage) <= 136` para todo estado.

## Flujo de datos

**Tildar el día (estado 3 → 4):**

1. `BuildingBadge` llama `HabitStore.toggleToday()`; el store publica el hábito con 4 días.
2. `HabitSiteComponent` recibe el cambio: `transitionFor(structure, lowerFloors) == advance`.
3. Si hay una secuencia corriendo, `finishNow()`. Lee `reduceMotionProvider` y agrega `ConstructionSequence(advance, lowerFloors, full)`.
4. La secuencia calcula la ruta: con la parcela en `(5, 3)` gana el borde noreste (distancia 3), carril `u = 2,3`, `spawnUV = (2,3, −2,5)`, `parkedUV = (2,3, 0,55)`, largo 3,05 tiles y V ≈ 1,02 s.
5. Cada frame: `t += dt`, `frame = sequenceFrame(advance, full, t, travel: V)`; el camión avanza y toma la prioridad de su lugar, el polvo crece, la pluma gira (la estructura tiene grúa).
6. A V + 0,6 ≈ 1,62 s, `stageSwapped`: `building.showStage(lowerFloors)`, debajo del polvo.
7. A 2V + 0,8 ≈ 2,83 s, `done`: el camión llegó a su borde, la secuencia se quita con el camión y el polvo, y el edificio queda en `lowerFloors` con escala 1.

**Falla el guardado (7.4):** el store publica 4 días y después vuelve a 3. El segundo cambio llega con la secuencia de avance corriendo: `finishNow()` deja el edificio en `lowerFloors` y arranca la corrección `lowerFloors → structure`.

## Manejo de errores

| Condición | Manejo | Requisito relacionado |
|-----------|--------|------------------------|
| Cambio de hábito con una secuencia en curso | `finishNow()` y secuencia nueva desde el estado final de la anterior | 7.1, 7.2, 7.3 |
| Guardado fallido (el store vuelve atrás) | Avance interrumpido y corrección | 7.4 |
| Salto de más de un estado | `showStage` directo, sin animación | 7.2 |
| Mismo estado (medianoche) | Nada | 1.4 |
| El hábito pasa a `null` | Nada en esta feature (lo resuelve "Reiniciar" en herramientas de prueba) | — |
| App en segundo plano | Flame pausa el juego (`pauseWhenBackgrounded`, `true` por defecto en Flame 1.38.2); la secuencia sigue al volver | 9.2 |
| Toque sobre la casilla deshabilitada | El store no cambia, no hay secuencia (ya cubierto por habit-checkbox) | — |

## Estrategia de testing

- **Unitario puro:** `transitionFor` (tabla de los 8 × 8 estados más `null`); `truckRouteFor` (parcelas en las cuatro esquinas del mapa, pegadas a cada borde y en el centro: borde más cercano y orden de empate, carril de adelante o de atrás, la huella nunca sobre la parcela y siempre dentro del mapa, `spawnUV` apoyado en el borde, vista y espejo, `travelTime == length / 3`); `sequenceFrame` con varios V, incluido uno casi nulo (camión en `spawnUV` a 0 s y en `parkedUV` exactamente a V, velocidad media 3 tiles/s, `stageSwapped` falso justo antes de V + 0,6 y verdadero justo después, rebote dentro de V + 0,8 → V + 1,4, camión de vuelta en `spawnUV` a 2V + 0,8, `done` en `max(2V + 0,8, V + 1,4)` y en la inauguración `max(2V + 0,8, V + 2,3)`; corrección y `reduced` iguales con cualquier `travel`); `workerPoseAt`; `stageTopHeight <= 136`.
- **Painters:** cada estado graba su `Picture` sin errores; las dos vistas del camión, con y sin espejo, con la caja abajo y levantada.
- **Componentes con `game.update(dt)`** (como los tests de escena existentes): `showStage` cambia la `Picture`, la grúa y los obreros según el estado; la secuencia aplica el cuadro y se quita al terminar; el camión toma la prioridad de su lugar (un árbol más cercano a la cámara queda por encima); el polvo queda por encima del camión estacionado en los dos carriles; el polvo de las ruedas nace junto al camión y la nube del pico cubre su huella en cada lugar de estacionamiento; `finishNow` limpia todo; el confeti solo en `inauguration` y se quita a los 1,5 s; el polvo cubre `stageTopHeight` del mayor de los dos estados.
- **Integración (`HabitSiteComponent` con el store):** abrir con hábito guardado no crea secuencia ni confeti; crear el hábito corre el inicio; tildar corre el avance; destildar la corrección; tildar y destildar seguido deja un solo camión y termina en el estado correcto; guardado fallido termina en el estado anterior; con `reduceMotionProvider` en `true` no hay camión.
- **Manual en el A55:** con un hábito precargado con fechas pasadas, ver los 8 estados y cada secuencia; medir 60 fps con `flutter run --profile` durante la inauguración (9.1); mandar la app a segundo plano en medio de una secuencia (9.2); activar "Quitar animaciones" en el sistema (R8).

## Decisiones de diseño y trade-offs

- **Decisión:** línea de tiempo pura (`sequenceFrame`) en vez de encadenar efectos de Flame (`SequenceEffect`, `MoveEffect`, …). — **Justificación:** el momento exacto del cambio de estado, la interrupción (`finishNow`) y la versión reducida quedan como datos testeables sin escena, igual que la matemática de cámara en `iso/`; terminar una cadena de efectos a mitad de camino es frágil. — **Alternativa considerada:** efectos de Flame, aprobados como idea general en el brainstorming; siguen siendo Flame y `Canvas`, solo cambia quién calcula el cuadro.
- **Decisión:** grúa y obreros como componentes hijos, fuera de la `Picture` del estado. — **Justificación:** la pluma rota y los obreros cambian de pose; grabarlos en la `Picture` obligaría a regrabarla cada frame. — **Alternativa considerada:** una `Picture` por estado y por pose; multiplica las grabaciones sin ganancia.
- **Decisión:** un salto de más de un estado se muestra sin animación. — **Justificación:** en uso normal no pasa; lo van a provocar las herramientas de prueba, y ahí una animación por cada estado intermedio estorba. — **Alternativa considerada:** encadenar avances; más código para un caso de desarrollo.
- **Decisión:** "reducir movimiento" por un provider alimentado desde `CityApp`. — **Justificación:** respeta que escena e interfaz hablen por Riverpod y se puede fijar en los tests. — **Alternativa considerada:** leer `MediaQuery` desde `game.buildContext`; acopla la escena al árbol de widgets y es `null` en los tests de escena.
- **Decisión:** `paintPlotMarked` se mueve a `stages/` con los otros siete. — **Justificación:** ocho estados en `building_painters.dart` lo vuelven un archivo de más de mil líneas; un archivo por estado mantiene cada unidad chica.
- **Decisión:** la ruta del camión como función pura de la parcela, y la línea de tiempo con el viaje V como parámetro. — **Justificación:** reutiliza la línea de tiempo y sus tests (T2–T4) corriendo los tiempos, el borde, el carril y V se prueban sin escena, y `finishNow` sigue igual aunque el camión esté a mitad de camino. — **Alternativas consideradas:** que el camión maneje solo y avise al llegar (dos relojes, interrupción frágil) o una tabla de tiempos por parcela (rígida).
- **Decisión:** velocidad fija de 3 tiles/s, sin tope de duración. — **Justificación:** decisión del usuario (2026-12-21); el camión se ve igual en cualquier parcela y para una misma parcela la duración no cambia. — **Alternativa considerada:** tiempo de viaje fijo; duración pareja, pero el camión iría a velocidades distintas según la parcela.
- **Decisión:** carril de atrás cuando el de adelante no entra en el mapa. — **Justificación:** en la esquina de abajo ningún lado de adelante tiene pasto; el orden en profundidad hace que el edificio tape al camión de forma creíble. — **Alternativas consideradas:** elegir otro borde (no alcanza en la esquina de abajo) o dejar el carril fuera del mapa (contradice 2.8).
