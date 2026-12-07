# Diseño — Mapa con cámara (arrastre y zoom)

**Estado:** Aprobado (2026-12-07)
**Fecha:** 2026-12-07
**Requisitos:** ./requirements.md

## Resumen

La escena es un `FlameGame` (`CityGame`) que solo traduce gestos a llamadas de funciones puras. Toda la matemática (proyección isométrica, su inversa, límite al rombo y zoom anclado) vive en Dart puro en `lib/game/iso/`, sin importar Flame, y se testea con TDD sin pantalla. Una sola fórmula, "anclar el punto del mundo bajo el foco", resuelve arrastre, pellizco y rueda del ratón. El terreno es un placeholder de dos tonos que se dibuja en un solo `render` con dos `Path` precalculados.

## Arquitectura

```
Gestos (Flutter) ──► CityGame (ScaleDetector, ScrollDetector)
                         │  convierte el evento a Point<double>
                         ▼
                lib/game/iso/camera_math.dart  ──usa──►  iso_projection.dart
                         │  devuelve CameraView (centro, zoom)            ▲
                         ▼                                                │
                camera.viewfinder.position / .zoom        terrain_tiles.dart
                                                                  ▲
                         TerrainPlaceholder (world) ──────────────┘
```

- `lib/game/iso/` y `lib/game/map_config.dart`: Dart puro (solo `dart:math`). Prohibido importar Flame o Flutter, igual que `lib/domain/`.
- `lib/game/` (resto): componentes de Flame. Sin lógica propia más allá de leer eventos y escribir la cámara.
- `lib/ui/city_app.dart`: el widget raíz que monta el `GameWidget`.
- Riverpod no participa en esta feature.

## Componentes e interfaces

### MapConfig (`lib/game/map_config.dart`) — Req. 1, 2, 4, 5

- **Responsabilidad:** constantes del mapa y de la cámara.
- **Interfaz:**

```dart
abstract final class MapConfig {
  static const int size = 16;                  // tiles por lado
  static const double tileWidth = 64;
  static const double tileHeight = 32;
  static const double minZoom = 0.5;
  static const double maxZoom = 2.5;
  static const double initialZoom = 1;
  static const double scrollZoomSensitivity = 0.0015; // por píxel de rueda
}
```

### Proyección isométrica (`lib/game/iso/iso_projection.dart`) — Req. 2

- **Responsabilidad:** convertir entre coordenadas de tile y de mundo (altura 0).
- **Interfaz:**

```dart
/// ((x − y) × 32, (x + y) × 16)
Point<double> tileToWorld(Point<double> tile);

/// Inversa: x = (wx / 32 + wy / 16) / 2, y = (wy / 16 − wx / 32) / 2
Point<double> worldToTile(Point<double> world);
```

- **Depende de:** `MapConfig`.

### Matemática de cámara (`lib/game/iso/camera_math.dart`) — Req. 3, 4, 5

- **Responsabilidad:** límite al rombo, límite de zoom, conversión pantalla→mundo y la fórmula de anclaje.
- **Interfaz:**

```dart
class CameraView {
  const CameraView({required this.center, required this.zoom});
  final Point<double> center; // punto del mundo en el centro de la pantalla
  final double zoom;
}

/// Limita las coordenadas de tile del centro a [0, MapConfig.size] en cada eje.
Point<double> clampToMap(Point<double> worldCenter);

/// Limita a [MapConfig.minZoom, MapConfig.maxZoom].
double clampZoom(double zoom);

/// Punto del mundo que se ve en [screen] con la cámara [view].
Point<double> screenToWorld(
  Point<double> screen, CameraView view, Point<double> screenCenter);

/// Zoom después de girar la rueda: zoom × e^(−scrollDy × scrollZoomSensitivity).
/// No limita: el límite lo aplica anchoredView.
double zoomAfterScroll(double zoom, double scrollDy);

/// Limita [zoom] con clampZoom, deja [anchorWorld] bajo [focalScreen]
/// con ese zoom limitado y después aplica clampToMap.
/// centro = anchorWorld − (focalScreen − screenCenter) / zoomLimitado
CameraView anchoredView({
  required Point<double> anchorWorld,
  required Point<double> focalScreen,
  required Point<double> screenCenter,
  required double zoom,
});
```

- **Depende de:** `iso_projection.dart`, `MapConfig`.

### Tiles del terreno (`lib/game/iso/terrain_tiles.dart`) — Req. 1.2

- **Responsabilidad:** decidir qué tiles hay y de qué tono es cada uno, sin dibujar.
- **Interfaz:**

```dart
class TerrainTile {
  const TerrainTile(this.x, this.y);
  final int x, y;
  bool get isDark => (x + y).isOdd; // damero
  /// Las 4 esquinas del rombo en el mundo: (x,y), (x+1,y), (x+1,y+1), (x,y+1).
  List<Point<double>> get corners;
}

List<TerrainTile> terrainTiles(); // MapConfig.size² tiles
```

### TerrainPlaceholder (`lib/game/terrain_placeholder.dart`) — Req. 1.2, 6.1

- **Responsabilidad:** dibujar el terreno.
- **Interfaz:** `class TerrainPlaceholder extends Component`. En `onLoad` arma dos `Path` (tono claro y tono oscuro) con las esquinas de `terrainTiles()`. En `render` hace dos `canvas.drawPath`.
- **Colores:** dos constantes privadas marcadas `// Placeholder until scene palette tokens exist`. No son tokens (ver Interfaz (UI)).

### CityGame (`lib/game/city_game.dart`) — Req. 1.1, 3, 4, 5

- **Responsabilidad:** montar el terreno, fijar la cámara inicial y traducir los gestos.
- **Interfaz:**

```dart
class CityGame extends FlameGame with ScaleDetector, ScrollDetector {
  @override Future<void> onLoad();            // world.add(TerrainPlaceholder()); cámara en tileToWorld(8, 8), zoom 1
  @override void onScaleStart(ScaleStartInfo info);
  @override void onScaleUpdate(ScaleUpdateInfo info);
  @override void onScroll(PointerScrollInfo info);
}
```

- **Depende de:** Flame 1.38 (`ScaleDetector` y `ScrollDetector`, que no están deprecados), `camera_math.dart`.

### CityApp (`lib/ui/city_app.dart`) y `lib/main.dart` — Req. 1.3

- `CityApp` devuelve `MaterialApp(showPerformanceOverlay: showPerfOverlay, home: GameWidget(game: CityGame()))`, a pantalla completa, sin `AppBar` ni márgenes. `showPerfOverlay` es un `const bool` en el mismo archivo, `false` por defecto; se pone en `true` a mano para la verificación 6.1. `main.dart` hace `runApp(const CityApp())` y deja de tener el contador de la plantilla.

## Interfaz (UI)

- **Pantallas y flujos:** una sola pantalla, la escena a pantalla completa. No hay widgets encima.
- **Estados:** no hay carga visible ni error. La escena es local y síncrona.
- **Componentes usados:** ninguno del inventario de `context/design-system.md`. El "Título del mapa" queda fuera de alcance.
- **Componentes o tokens nuevos propuestos:** ninguno. Los dos verdes son placeholders temporales, como permite `design-system.md` ("rectángulos de color como placeholders"). Los tokens de la paleta de la escena se definen antes de la feature "Terreno y árboles".
- **Links de diseño:** no hay.

## Modelos de datos

No hay persistencia. Los únicos datos son `CameraView` (valor inmutable) y `TerrainTile`. Invariantes:

- Después de cualquier gesto, el `center` de la cámara cumple `0 ≤ worldToTile(center).x, .y ≤ 16` (3.4).
- Después de cualquier gesto, `zoom ∈ [0,5, 2,5]` (4.1, 4.3, 5.1).

## Flujo de datos

**Arrastre o pellizco (3.1, 4.1, 4.2, 4.4):**

1. `onScaleStart`: se guarda `zoomInicial = viewfinder.zoom` y `anclaMundo = screenToWorld(foco, vistaActual, centroPantalla)`, donde `foco = info.eventPosition.widget` y `centroPantalla = camera.viewport.size / 2`.
2. `onScaleUpdate`: `vista = anchoredView(anchorWorld: anclaMundo, focalScreen: foco actual, screenCenter, zoom: zoomInicial × info.raw.scale)`.
3. Se escribe `viewfinder.position = vista.center` y `viewfinder.zoom = vista.zoom`.

Con un dedo, `scale` vale 1 y el resultado es un arrastre puro: el centro se mueve (−dx/z, −dy/z) (3.1). Si cambia la cantidad de dedos en medio del gesto, el `ScaleGestureRecognizer` de Flutter reinicia el gesto y `onScaleStart` vuelve a anclar. Esto se verifica en el A55.

**Rueda del ratón (5.1, 5.2):**

1. `onScroll`: `foco = info.eventPosition.widget`, `dy = info.scrollDelta.global.y`.
2. `anclaMundo = screenToWorld(foco, vistaActual, centroPantalla)`.
3. `vista = anchoredView(anclaMundo, foco, centroPantalla, zoom: zoomAfterScroll(zoomActual, dy))`. Con `dy < 0` el zoom sube y con `dy > 0` baja.

## Manejo de errores

| Condición | Manejo | Requisito relacionado |
|-----------|--------|------------------------|
| El centro propuesto queda fuera del rombo | `clampToMap` limita las coordenadas de tile a [0, 16] | 3.3, 3.4, 4.4 |
| El zoom pedido es menor a 0,5× o mayor a 2,5× | `clampZoom` lo deja en el tope, sin rebote | 4.3, 5.1 |
| El ancla deja de quedar bajo el dedo porque se aplicó el límite | Se acepta: se prioriza el límite sobre el anclaje | 4.2, 5.2 (solo exigen anclaje si no se toca el borde) |
| La pantalla rota o cambia de tamaño | `centroPantalla` se lee en cada evento, y el límite no depende de la pantalla | 3.4 |
| `scale` llega en 0 o negativo (no debería ocurrir) | `clampZoom` lo lleva a 0,5× | 4.1 |

## Estrategia de testing

- **Unitario (`test/game/iso/`, Dart puro):**
  - `iso_projection_test`: las 5 esquinas de 2.1 y la ida y vuelta en varios puntos, incluidos fraccionarios y negativos (2.2).
  - `camera_math_test`: `clampToMap` con un punto adentro sin cambios, (1000, 256) → (512, 256), (0, −100) → (0, 0) y las 4 puntas (3.2, 3.3). `clampZoom` en los topes (4.3). `anchoredView` con el ancla bajo el foco, sin borde, con zoom 0,5, 1 y 2,5 (4.2, 5.2). Arrastre con escala 1 que mueve el centro (−dx/z, −dy/z) (3.1). Zoom multiplicado y limitado (4.1). `zoomAfterScroll` con `dy < 0` que sube y `dy > 0` que baja (5.1).
  - `terrain_tiles_test`: 256 tiles, sin repetidos, con damero por paridad y esquinas que coinciden con `tileToWorld` (1.2).
  - Mutaciones en las fórmulas delicadas: el signo de la inversa, el orden clamp/anclaje y el signo del exponente de la rueda.
- **Escena (`test/game/city_game_test.dart`, `flutter_test` + `GameWidget`):** después de cargar, `viewfinder.position == (0, 256)`, `zoom == 1` y el `world` tiene un `TerrainPlaceholder` (1.1, 1.2). En `test/ui/city_app_test.dart`, el tamaño del `GameWidget` es igual al de la pantalla (1.3). Reemplaza al `test/widget_test.dart` de la plantilla.
- **Manual:** 6.1 en el A55 con `flutter run --profile` y el performance overlay (`showPerfOverlay = true` solo durante la prueba). La transición de 1 a 2 dedos se revisa en la misma sesión.

## Decisiones de diseño y trade-offs

- **Decisión:** usar `ScaleDetector`/`ScrollDetector` (detectores del `Game`) — **Justificación:** el `ScaleGestureRecognizer` de Flutter entrega el arrastre de un dedo y el pellizco como un mismo gesto con escala acumulada, así que alcanza con una sola fórmula. Ninguno de los dos está deprecado en Flame 1.38. — **Alternativa considerada:** `ScaleCallbacks` + `DragCallbacks` del sistema nuevo de eventos. Ahí `onScaleUpdate` solo se dispara con 2 dedos o más, lo que obliga a dos caminos de código y a manejar la transición entre ellos.
- **Decisión:** matemática en Dart puro con `Point<double>` — **Justificación:** se testea sin Flame y la reusa la selección de parcela (`worldToTile`). — **Alternativa considerada:** `camera.setBounds` con un polígono. El límite queda dentro de Flame, sin tests.
- **Decisión:** limitar en coordenadas de tile (clamp por eje) — **Justificación:** es simple y exacto en las puntas. No da el punto más cercano en distancia euclidiana, pero el usuario no lo nota. — **Alternativa considerada:** proyección ortogonal sobre el borde del rombo. Es más matemática sin beneficio visible.
- **Decisión:** dos `Path` precalculados en lugar de 256 componentes — **Justificación:** dos llamadas de dibujo por frame, lo que cuida el criterio 6.1. — **Alternativa considerada:** un `SpriteComponent` por tile. Llega con el arte, en otra feature.
- **Decisión:** sin `flame_test` — **Justificación:** el único test de escena se resuelve con `flutter_test` y `GameWidget`. Si aparece fricción (por ejemplo, esperar `onLoad`), se suma como dev dependency y se anota en el Decision log. — **Alternativa considerada:** sumarlo desde ya, que es una dependencia más sin necesidad demostrada.
- **Riesgo conocido:** cuando llegue "Selección de parcela", el toque del terreno tiene que convivir con `ScaleDetector`. Mezclar detectores del `Game` con `TapCallbacks` de componentes puede chocar en Flame. La salida prevista es `TapDetector` en el `Game` + `worldToTile`. Se valida en esa feature.
