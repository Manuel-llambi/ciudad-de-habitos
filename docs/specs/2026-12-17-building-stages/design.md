# Diseño — Estados 1 a 7 del edificio y animación de avance

**Estado:** Aprobado (2026-12-17)
**Fecha:** 2026-12-17
**Requisitos:** ./requirements.md

## Resumen

El edificio deja de ser un dibujo fijo del estado 0: pasa a ser un contenedor que muestra cualquier estado (una `Picture` por estado, grabada al primer uso), con la grúa y los obreros como piezas aparte. `HabitSiteComponent` escucha el hábito, clasifica cada cambio (inicio, avance, inauguración, corrección, salto o nada) con una función pura y arranca una `ConstructionSequence`. La secuencia no usa efectos encadenados de Flame: lee una **línea de tiempo pura** (`sequenceFrame(kind, t)`, Dart sin Flame) que dice dónde está el camión, cómo está el polvo, cuánto rebota el edificio, cuánto gira la pluma y si ya cambió el estado. Los componentes solo dibujan ese cuadro. Nunca hay más de una secuencia: una nueva termina la anterior al instante. "Reducir movimiento" llega desde la interfaz por un provider de Riverpod.

## Arquitectura

```
HabitStore (Riverpod) ──habit──► HabitSiteComponent
                                   │ transitionFor(from, to)            [puro]
                                   ▼
                           ConstructionSequence ──t──► sequenceFrame(kind, t)  [puro]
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

### `sequenceFrame` (R2: 2.1–2.5; R3: 3.1; R4: 4.1–4.3; R5: 5.2; R6: 6.4; R8: 8.1)

- **Responsabilidad:** la línea de tiempo de "Secuencias de cambio de estado" de `context/design-system.md`, como función pura del tiempo. En `lib/game/building/sequence_timeline.dart`, sin imports de Flame ni Flutter.
- **Interfaz:**

```dart
enum SequenceStyle { full, reduced }

class SequenceFrame {
  final double? truckProgress;   // null: no truck. 0 = off-plot right, 1 = parked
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

Duration sequenceLength(StageTransition kind, SequenceStyle style);
SequenceFrame sequenceFrame(StageTransition kind, SequenceStyle style, double t);
```

- Tiempos (`full`): avance e inicio duran 1,9 s, la inauguración 2,8 s (1,9 s de avance más el confeti, que arranca a 1,3 s y cae 1,5 s) y la corrección 0,6 s. La pluma gira solo cuando el estado nuevo tiene grúa (`structure`, `lowerFloors`, `upperFloors`); en el paso `upperFloors → roofAndGlass` la grúa se va con el cambio de estado, debajo del polvo. El cambio de estado (`stageSwapped`) ocurre a 1,1 s en el avance (mitad del pico, 0,9–1,3 s) y a 0,3 s en la corrección. El confeti arranca a 1,3 s solo en `inauguration`. `reduced`: 0,3 s para cualquier tipo salvo la inauguración, que dura 1,65 s (el confeti arranca a 0,15 s y cae 1,5 s, con la secuencia montada hasta que termina); sin camión, sin rebote y sin giro de pluma, con cambio de estado a 0,15 s.
- Las curvas de cada tramo (aceleración del camión, forma del rebote) las elige la implementación y quedan en el Decision log, como el "pop" de la casilla.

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

### `TruckComponent`, `DustCloudComponent`, `ConfettiComponent` (R2: 2.4–2.6; R3: 3.1, 3.5; R7: 7.3; R8: 8.3)

- **`TruckComponent`:** dibuja el camión según `truckProgress` y `truckBedTilt`; recorre una recta desde fuera de la parcela, por la derecha, hasta su lugar de frenado junto a ella.
- **`DustCloudComponent`:** círculos del material Polvo. En el pico, filas apiladas hasta `max(stageTopHeight(from), stageTopHeight(to))`. Posiciones y tamaños de los círculos con un generador con semilla (`SeededRandom` de `scatter/`), así los tests son deterministas.
- **`ConfettiComponent`:** unas 40 piezas (12 con `reduced`) del material Confeti que caen desde arriba del edificio durante 1,5 s y después se quita sola. Arranca cuando el cuadro marca `confettiStarted`.
- Prioridad: camión y polvo por encima del edificio (`building.priority + 1` y `+ 2`); el confeti, `+ 3`.

### `ConstructionSequence` (R2–R5, R7: 7.1–7.4)

- **Responsabilidad:** correr una secuencia: suma su tiempo en `update(dt)`, pide `sequenceFrame` y lo aplica al edificio, al camión, al polvo y al confeti. En el primer cuadro con `stageSwapped` llama `building.showStage(to)`. Al llegar a `done`, se quita junto con sus piezas. En la inauguración `done` llega a 2,8 s, cuando termina el confeti, así `finishNow` también puede quitarlo (7.1) y nunca queda confeti suelto.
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
- **Componentes o tokens nuevos propuestos:** ya agregados a `context/design-system.md` y `context/decisions.md` (2026-12-17).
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
4. Cada frame: `t += dt`, `frame = sequenceFrame(advance, full, t)`; el camión avanza, el polvo crece, la pluma gira (la estructura tiene grúa).
5. A 1,1 s, `stageSwapped`: `building.showStage(lowerFloors)`, debajo del polvo.
6. A 1,9 s, `done`: la secuencia se quita con el camión y el polvo; el edificio queda en `lowerFloors` con escala 1.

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

- **Unitario puro:** `transitionFor` (tabla de los 8 × 8 estados más `null`), `sequenceFrame` (cuadros clave de cada tipo y estilo: camión fuera a 0 s y estacionado a 0,9 s, `stageSwapped` falso a 1,09 s y verdadero a 1,11 s, rebote máximo dentro de 1,3–1,9 s, `done` a 1,9 s; corrección sin camión; `reduced` sin camión, rebote ni pluma), `workerPoseAt`, `stageTopHeight <= 136`.
- **Painters:** cada estado graba su `Picture` sin errores.
- **Componentes con `game.update(dt)`** (como los tests de escena existentes): `showStage` cambia la `Picture`, la grúa y los obreros según el estado; la secuencia aplica el cuadro y se quita al terminar; `finishNow` limpia todo; el confeti solo en `inauguration` y se quita a los 1,5 s; el polvo cubre `stageTopHeight` del mayor de los dos estados.
- **Integración (`HabitSiteComponent` con el store):** abrir con hábito guardado no crea secuencia ni confeti; crear el hábito corre el inicio; tildar corre el avance; destildar la corrección; tildar y destildar seguido deja un solo camión y termina en el estado correcto; guardado fallido termina en el estado anterior; con `reduceMotionProvider` en `true` no hay camión.
- **Manual en el A55:** con un hábito precargado con fechas pasadas, ver los 8 estados y cada secuencia; medir 60 fps con `flutter run --profile` durante la inauguración (9.1); mandar la app a segundo plano en medio de una secuencia (9.2); activar "Quitar animaciones" en el sistema (R8).

## Decisiones de diseño y trade-offs

- **Decisión:** línea de tiempo pura (`sequenceFrame`) en vez de encadenar efectos de Flame (`SequenceEffect`, `MoveEffect`, …). — **Justificación:** el momento exacto del cambio de estado, la interrupción (`finishNow`) y la versión reducida quedan como datos testeables sin escena, igual que la matemática de cámara en `iso/`; terminar una cadena de efectos a mitad de camino es frágil. — **Alternativa considerada:** efectos de Flame, aprobados como idea general en el brainstorming; siguen siendo Flame y `Canvas`, solo cambia quién calcula el cuadro.
- **Decisión:** grúa y obreros como componentes hijos, fuera de la `Picture` del estado. — **Justificación:** la pluma rota y los obreros cambian de pose; grabarlos en la `Picture` obligaría a regrabarla cada frame. — **Alternativa considerada:** una `Picture` por estado y por pose; multiplica las grabaciones sin ganancia.
- **Decisión:** un salto de más de un estado se muestra sin animación. — **Justificación:** en uso normal no pasa; lo van a provocar las herramientas de prueba, y ahí una animación por cada estado intermedio estorba. — **Alternativa considerada:** encadenar avances; más código para un caso de desarrollo.
- **Decisión:** "reducir movimiento" por un provider alimentado desde `CityApp`. — **Justificación:** respeta que escena e interfaz hablen por Riverpod y se puede fijar en los tests. — **Alternativa considerada:** leer `MediaQuery` desde `game.buildContext`; acopla la escena al árbol de widgets y es `null` en los tests de escena.
- **Decisión:** `paintPlotMarked` se mueve a `stages/` con los otros siete. — **Justificación:** ocho estados en `building_painters.dart` lo vuelven un archivo de más de mil líneas; un archivo por estado mantiene cada unidad chica.
