# Diseño — Terreno y árboles con semilla fija

**Estado:** Aprobado (2026-12-07)
**Fecha:** 2026-12-07
**Requisitos:** ./requirements.md

## Resumen

La distribución del terreno es Dart puro: un generador propio (`SeededRandom`, mulberry32) con la semilla fija `MapConfig.terrainSeed` reparte 45 elementos de 7 tipos en posiciones libres (coordenadas de tile con decimales), con margen al borde y distancia mínima según el radio de cada tipo, y los ordena por profundidad. La escena separa lo plano de lo que tiene altura: `GroundLayer` graba una sola vez un `Picture` con el borde del terreno, el damero, las motitas y las nubes; cada elemento es un `DecorComponent` con `priority` por profundidad que dibuja el `Picture` precalculado de su tipo. Una función pura decide qué elementos tocan una parcela, y `CityGame.clearPlot` los quita del mundo. Colores: solo tokens de `context/design-system.md`.

## Arquitectura

```
MapConfig.terrainSeed ──► scatterDecor() ──► List<Decor> (ordenada por x + y)
                       │       │ usa SeededRandom, pickKind, DecorKind
                       │       ▼
                       │   CityGame.onLoad ──► world: GroundLayer (priority −1)
                       │                         + DecorComponent × 45 (priority por profundidad)
                       │                                     │ dibuja
                       └► scatterTufts() ──► GroundLayer     ▼
                                                     DecorPictures (un Picture por DecorKind)
                                                     ◄── decor_painters.dart

Plot ──► decorTouchingPlot() ──► CityGame.clearPlot(plot) ──► quita DecorComponent del world
```

- `lib/game/scatter/`: Dart puro (solo `dart:math` y `lib/domain/plot.dart`). Sin Flame ni Flutter, como `lib/game/iso/`.
- `lib/game/terrain/`: componentes y dibujo (Flame + `dart:ui`). `scene_colors.dart` vive acá, sin imports desde `lib/ui/` ni hacia `lib/ui/` (design-system.md, Tokens).
- Se elimina `lib/game/terrain_placeholder.dart` y su test; `lib/game/iso/terrain_tiles.dart` se reusa sin cambios.

## Componentes e interfaces

### MapConfig (`lib/game/map_config.dart`) — Req. 2.4, 1.4

```dart
static const int terrainSeed = 2026;   // ajustable en TDD si no cumple 4.2 (se anota en el Decision log)
static const int decorCount = 45;
static const int decorMaxAttempts = 2000;
static const int tuftCount = 60;
static const double edgeThickness = 9; // px de mundo, grosor del borde del terreno
```

### SeededRandom (`lib/game/scatter/seeded_random.dart`) — Req. 2.1, 2.3

- **Responsabilidad:** secuencia de números determinista y propia (mulberry32 de 32 bits), independiente de `dart:math` `Random`.
- **Interfaz:**

```dart
class SeededRandom {
  SeededRandom(int seed);          // estado = seed & 0xFFFFFFFF
  int nextUint32();                // 0 ≤ n < 2^32
  double nextDouble();             // nextUint32() / 2^32, en [0, 1)
}
```

### DecorKind y Decor (`lib/game/scatter/decor.dart`) — Req. 4.1, 3.1, 3.2

```dart
enum DecorKind {
  //          peso   radio (tiles)
  roundTree  (0.22, 0.35),
  bigTree    (0.10, 0.50),
  pine       (0.22, 0.30),
  cherry     (0.05, 0.35),  // la franja más chica (4.1)
  bush       (0.16, 0.25),
  flowers    (0.13, 0.20),
  rock       (0.12, 0.25);

  const DecorKind(this.weight, this.radius);
  final double weight;   // los pesos suman 1
  final double radius;   // margen al borde y distancia mínima
}

class Decor {
  const Decor(this.kind, this.tile);
  final DecorKind kind;
  final Point<double> tile;        // base del elemento, en coordenadas de tile
  // == y hashCode por valor (2.1)
}

/// Tipo cuya franja de pesos acumulados (en el orden del enum) contiene a r ∈ [0, 1).
DecorKind pickKind(double r);
```

### Distribución (`lib/game/scatter/scatter.dart`) — Req. 1.4, 2, 3, 6.1

```dart
/// Hasta [count] elementos; termina tras [maxAttempts] intentos (3.3).
/// Ordenados por x + y y, en empate, por y (3.4).
List<Decor> scatterDecor(
  int seed, {
  int count = MapConfig.decorCount,
  int maxAttempts = MapConfig.decorMaxAttempts,
});

/// Posiciones de las motitas de pasto, dentro del rombo (1.4). Pueden encimarse.
List<Point<double>> scatterTufts(int seed, {int count = MapConfig.tuftCount});

/// Centros de las nubes en el mundo, todos fuera del rombo (6.1).
const List<Point<double>> cloudCenters = [
  Point(-420, 40), Point(380, 20), Point(-520, 520), Point(520, 480),
];

/// Prioridad de dibujo de un elemento: ((x + y) × 1000).floor() (5.1).
int depthPriority(Point<double> tile);
```

- **Algoritmo de `scatterDecor`:** `rng = SeededRandom(seed)`; en cada intento: `kind = pickKind(rng.nextDouble())`, `x = r + rng.nextDouble() × (16 − 2r)`, `y` igual (con `r = kind.radius`); se acepta si la distancia a cada elemento aceptado es ≥ la suma de los radios. Corta al llegar a `count` o a `maxAttempts`.
- **`scatterTufts`:** usa `SeededRandom(seed + 1)` para no compartir la secuencia con los elementos; posiciones en [0,1; 15,9].

### Despeje de la parcela (`lib/game/scatter/plot_clearing.dart`) — Req. 9.1–9.4

```dart
/// true si el círculo (base, radio) del elemento se superpone con el cuadrado
/// [px, px + 2] × [py, py + 2]: distancia del punto al cuadrado < radio
/// (0 si la base está adentro).
bool touchesPlot(Decor decor, Plot plot);

/// Los elementos que no tocan la parcela, en el mismo orden.
List<Decor> decorOutsidePlot(List<Decor> decor, Plot plot);
```

### SceneColors (`lib/game/terrain/scene_colors.dart`) — Req. 1, 4.3, 7.2

- `abstract final class SceneColors` con un `static const Color` por token de escena usado: `mapBackground`, `mapEdgeLight`, `mapEdgeShadow`, `cloud`, `grassLight`, `grassDark`, `grassTuft`, `treeLight`, `tree`, `treeShadow`, `pine`, `pineLight`, `pineShadow`, `cherry`, `cherryLight`, `cherryShadow`, `trunk`, `trunkShadow` (`#6E4630`), `rock`, `rockLight`, `rockHighlight` (`#E3DACD`), las flores (`orange`, `yellow`, `coral`, `cream`) y `contactShadow` (`ink` al 13 %). Valores tal cual `design-system.md`; no se redefine ninguno.

### GroundLayer (`lib/game/terrain/ground_layer.dart`) — Req. 1.1–1.4, 5.2, 6.2

- **Responsabilidad:** todo lo plano, grabado una vez.
- **Interfaz:** `class GroundLayer extends Component` con `priority = -1`. En `onLoad` arma las capas y graba un `Picture`; `render` hace `canvas.drawPicture`; `onRemove` hace `dispose` del `Picture`.
- **Capas, en orden de dibujo:** nubes (`cloud` al 95 %) → cara izquierda del borde (`mapEdgeLight`, polígono (−512, 256), (0, 512), (0, 521), (−512, 265)) → cara derecha (`mapEdgeShadow`, polígono (0, 512), (512, 256), (512, 265), (0, 521)) → damero (`grassLight`/`grassDark` con `terrainTiles()`) → motitas (`grassTuft`, trazos cortos en "v" en cada punto de `scatterTufts`).
- **Para tests:** `@visibleForTesting List<({Path path, Color color})> get layers`, en orden de dibujo.

### Dibujo de elementos (`lib/game/terrain/decor_painters.dart`) — Req. 4.3, 8.2

- `void paintDecor(Canvas canvas, DecorKind kind)`: dibuja el elemento con la base en (0, 0) del canvas, hacia arriba (y negativa). Un `switch` sobre `kind` delega en una función privada por tipo.
- Estilo (design-system.md, Terreno y Escena isométrica): círculos solapados en tres tonos (luz arriba a la izquierda, base, sombra abajo a la derecha), pinos como conos redondeados en dos mitades (`pineLight`/`pine` y `pineShadow`), sin contornos, sombra de contacto en elipse `contactShadow` corrida a la derecha.
- Tamaños al tile de 64×32: copa redonda ≈ 21 px de diámetro; árbol grande ≈ 1,4 veces el redondo; pino más alto y angosto; arbusto, flores y rocas más bajos que un árbol.

### DecorPictures (`lib/game/terrain/decor_pictures.dart`) — Req. 8.1

- **Responsabilidad:** un `Picture` por `DecorKind`, grabado una sola vez con `paintDecor`.
- **Interfaz:** `class DecorPictures { Picture operator [](DecorKind kind); void dispose(); }` (graba cada tipo la primera vez que se pide).

### DecorComponent (`lib/game/terrain/decor_component.dart`) — Req. 5.1, 7.1, 9.5

```dart
class DecorComponent extends PositionComponent {
  DecorComponent(this.decor, this._pictures);
  // position = tileToWorld(decor.tile); priority = depthPriority(decor.tile)
  final Decor decor;
  @override void render(Canvas canvas); // canvas.drawPicture(_pictures[decor.kind])
}
```

### CityGame (`lib/game/city_game.dart`, modificado) — Req. 7, 9.5

- `backgroundColor()` devuelve `SceneColors.mapBackground` (7.2).
- `onLoad`: `world.add(GroundLayer())` en lugar de `TerrainPlaceholder`, y un `DecorComponent` por elemento de `scatterDecor(MapConfig.terrainSeed)`, en el orden de la lista. La cámara inicial no cambia.
- `void clearPlot(Plot plot)`: quita del `world` los `DecorComponent` cuyo `decor` cumple `touchesPlot` (9.5). No lo llama nadie todavía: lo invoca la feature de parcela.
- `onRemove`: `DecorPictures.dispose()`.

## Interfaz (UI)

- **Pantallas y flujos:** la misma escena a pantalla completa; no hay widgets nuevos.
- **Componentes usados:** ninguno del inventario de UI; la escena usa los tokens de "Escena" de `context/design-system.md`.
- **Componentes o tokens nuevos propuestos:** ninguno. `trunkShadow` (`#6E4630`) y `rockHighlight` (`#E3DACD`) ya figuran en design-system.md como tonos de `trunk` y `rockLight`; `contactShadow` es la "sombra de elementos sueltos: `ink` al 13 %".
- **Links de diseño:** `sources/screenshots/Elementos del terreno@2x.png`.

## Modelos de datos

No hay persistencia: todo se deriva de `MapConfig.terrainSeed`. Invariantes de `scatterDecor`:

- `radio ≤ x, y ≤ 16 − radio` para cada elemento (3.1).
- `distancia(a, b) ≥ a.radio + b.radio` para cada par (3.2).
- Orden por `(x + y, y)` creciente (3.4).

## Flujo de datos

**Apertura (1, 2, 5, 6, 7):**

1. `CityGame.onLoad` agrega `GroundLayer` (graba su `Picture`: nubes, borde, damero, motitas).
2. `scatterDecor(terrainSeed)` → 45 `Decor` ordenados.
3. Por cada uno, `DecorComponent(decor, pictures)` con `priority = depthPriority(decor.tile)`; los empates de prioridad respetan el orden de inserción del `OrderedSet` de Flame, que ya es el de la lista.
4. Cada frame: `GroundLayer` (1 `drawPicture`) y luego los 45 `DecorComponent` por prioridad (45 `drawPicture`).

**Despeje (9):** `clearPlot(Plot(4, 4))` → recorre los `DecorComponent` del `world` → `touchesPlot` → `removeFromParent()` de los que tocan.

## Manejo de errores

| Condición | Manejo | Requisito relacionado |
|-----------|--------|------------------------|
| No entran `count` elementos | Se corta en `maxAttempts` y se devuelven los aceptados | 3.3 |
| La semilla fija no produce los 7 tipos | Se elige otra semilla durante TDD y se anota en el Decision log | 4.2 |
| `r` fuera de [0, 1) en `pickKind` | `assert` en debug; `SeededRandom.nextDouble` nunca lo produce | 4.1 |
| Elemento a distancia igual a su radio de la parcela | No se retira (comparación estricta `<`) | 9.3 |
| `clearPlot` con una parcela sin elementos encima | No quita nada | 9.5 |
| Juego removido | `GroundLayer` y `DecorPictures` liberan sus `Picture` | 8.1 |

## Estrategia de testing

- **Unitario (`test/game/scatter/`, Dart puro):**
  - `seeded_random_test`: los primeros valores de `nextUint32` para una semilla conocida, fijados (2.3); `nextDouble` en [0, 1).
  - `decor_test`: pesos que suman 1; `pickKind` en los límites de cada franja, con el cerezo en la más chica (4.1).
  - `scatter_test`: determinismo (2.1), semillas distintas (2.2), 45 con `terrainSeed` (2.4), margen (3.1), distancia mínima por pares (3.2), corte con 10 000 pedidos (3.3), orden (3.4), los 7 tipos (4.2), motitas dentro del rombo (1.4), nubes fuera del rombo (6.1), `depthPriority` monótona (5.1).
  - `plot_clearing_test`: los ejemplos de 9.1–9.3 y el orden de 9.4.
  - Mutaciones: `<` vs `≤` en distancia mínima y en `touchesPlot`, margen en 0, orden invertido, semilla de las motitas igual a la de los elementos.
- **Escena (`flutter_test`):**
  - `ground_layer_test`: centro del tile (0, 0) en la capa `grassLight`, del (1, 0) en `grassDark` (1.1); un punto 4 px debajo de (−256, 384) en la capa `mapEdgeLight` y debajo de (256, 384) en `mapEdgeShadow` (1.2); `render` no lanza.
  - `decor_painters_test`: `paintDecor` para cada `DecorKind` sobre un `PictureRecorder` no lanza (4.3).
  - `city_game_test`: un `GroundLayer`, ningún `TerrainPlaceholder`, 45 `DecorComponent` (7.1); `backgroundColor() == SceneColors.mapBackground` (7.2); prioridades no decrecientes en el orden de los hijos y `GroundLayer` primero (5.1, 5.2); las nubes en el `GroundLayer` del `world` (6.2); `clearPlot` quita exactamente los que `touchesPlot` marca (9.5).
- **Manual:** 8.1 y 8.2 en el A55.

## Decisiones de diseño y trade-offs

- **Decisión:** generador propio mulberry32 — **Justificación:** `dart:math` `Random` documenta que su secuencia puede cambiar entre versiones; con uno propio la ciudad no se mueve al actualizar Flutter. — **Alternativa considerada:** `Random(seed)` con un test que fije posiciones (detecta el cambio, pero no lo evita).
- **Decisión:** posiciones libres en coordenadas de tile con decimales — **Justificación:** se ve orgánico y el despeje de parcela sigue siendo una cuenta de distancia punto-cuadrado. — **Alternativa considerada:** un elemento por tile (más simple, pero cuadriculado).
- **Decisión:** suelo en un `Picture` + elementos como componentes con `Picture` por tipo — **Justificación:** 46 `drawPicture` por frame y el edificio de la Fase 4 se intercala por profundidad. — **Alternativa considerada:** todo en un solo `Picture` (no permite intercalar ni quitar elementos sin regrabar).
- **Decisión:** nubes dentro de `GroundLayer` — **Justificación:** son planas y fijas en el mundo; no necesitan profundidad. — **Alternativa considerada:** componentes propios (más objetos sin beneficio).
- **Decisión:** `GroundLayer` reemplaza a `TerrainPlaceholder` (se borra) — **Justificación:** era un placeholder declarado; mantener ambos duplica el damero.
- **Decisión:** `clearPlot` sin llamador en esta feature — **Justificación:** la regla queda testeada donde nace la distribución; la feature de parcela solo la invoca.
