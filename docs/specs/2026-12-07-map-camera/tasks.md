# Tareas — Mapa con cámara (arrastre y zoom)

**Estado:** Aprobado (2026-12-07)
**Fecha:** 2026-12-07
**Requisitos:** ./requirements.md
**Diseño:** ./design.md

## Resumen de tareas

Cada tarea es un ciclo TDD (test que falla → implementación → test que pasa). Verificación de cada tarea: `flutter analyze && flutter test`. Los tests viven en `test/`, espejando `lib/` (`test/game/iso/`, `test/game/`, `test/ui/`), con un test con nombre propio por criterio. `lib/game/iso/` y `lib/game/map_config.dart` son Dart puro (solo `dart:math`): sin imports de Flutter ni Flame. Las comparaciones de `Point<double>` con resultados fraccionarios usan tolerancia (`closeTo` por eje, por ejemplo con un matcher local del test), no `==` exacto. `flame: ^1.38.2` ya está en `pubspec.yaml`; no hace falta agregar dependencias.

| ID | Tarea | Requisitos | Estado |
|----|-------|------------|--------|
| T1 | `MapConfig` (medidas del mapa), `tileToWorld` y `worldToTile` | 2.1, 2.2 | [x] Hecho |
| T2 | `TerrainTile` y `terrainTiles()`: 256 tiles en damero | 1.2 | [x] Hecho |
| T3 | `clampToMap`: límite del centro al rombo | 3.2, 3.3 | [x] Hecho |
| T4 | `CameraView`, `screenToWorld` y `anchoredView` (anclaje sin límites) | 3.1, 4.2, 5.2 | [x] Hecho |
| T5 | `clampZoom` y zoom limitado dentro de `anchoredView` | 4.1, 4.3 | [x] Hecho |
| T6 | `anchoredView` aplica `clampToMap` después del anclaje | 3.4, 4.4 | [x] Hecho |
| T7 | Factor de zoom de la rueda (`zoomAfterScroll`) | 5.1 | [x] Hecho |
| T8 | `TerrainPlaceholder`: dos `Path` precalculados y su `render` | 1.2 | [x] Hecho |
| T9 | `CityGame.onLoad`: terreno en el `world` y cámara inicial | 1.1, 1.2 | [x] Hecho |
| T10 | `CityApp` a pantalla completa, `main.dart` nuevo y baja del test de la plantilla | 1.3 | [x] Hecho |
| T11 | `CityGame.onScaleStart`/`onScaleUpdate`: arrastre y pellizco | 3.1, 3.4, 4.1, 4.2, 4.3, 4.4 | [x] Hecho |
| T12 | `CityGame.onScroll`: zoom con la rueda anclado al puntero | 5.1, 5.2 | [x] Hecho |
| T13 | Verificación manual de fluidez en el A55 | 6.1 | [x] Hecho |

### Cobertura de requisitos

| Criterio | Tarea |
|----------|-------|
| 1.1 | T9 |
| 1.2 | T2 (qué tiles y qué tono), T8 (dibujo), T9 (montado en la escena) |
| 1.3 | T10 |
| 2.1, 2.2 | T1 |
| 3.1 | T4 (fórmula), T11 (gesto) |
| 3.2, 3.3 | T3 |
| 3.4 | T6 (fórmula), T11 (gesto) |
| 4.1 | T5 (fórmula), T11 (gesto) |
| 4.2 | T4 (fórmula), T11 (gesto) |
| 4.3 | T5 (fórmula), T11 (gesto) |
| 4.4 | T6 (fórmula), T11 (gesto) |
| 5.1 | T7 (fórmula), T12 (evento) |
| 5.2 | T4 (fórmula), T12 (evento) |
| 6.1 | T13 |

## T1 — `MapConfig` (medidas del mapa), `tileToWorld` y `worldToTile`

**Requisitos:** 2.1, 2.2
**Depende de:** ninguno

**Descripción:**

Crear `lib/game/map_config.dart` con `abstract final class MapConfig` y solo las constantes que usa esta tarea: `size = 16`, `tileWidth = 64` y `tileHeight = 32` (design.md, MapConfig); el resto de las constantes se declara en la tarea que primero las usa (T5, T7, T9). Se fusiona acá porque son solo constantes. Crear `lib/game/iso/iso_projection.dart` con `Point<double> tileToWorld(Point<double> tile)` = `((x − y) × tileWidth / 2, (x + y) × tileHeight / 2)` y su inversa `Point<double> worldToTile(Point<double> world)` = `x = (wx / 32 + wy / 16) / 2`, `y = (wy / 16 − wx / 32) / 2` (design.md, Proyección isométrica). Dart puro: solo `dart:math`. Es el primer archivo real de `lib/game/`: se elimina `lib/game/.gitkeep`. Tests en `test/game/iso/iso_projection_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 — `tileToWorld` devuelve (0, 0) → (0, 0); (16, 0) → (512, 256); (0, 16) → (−512, 256); (16, 16) → (0, 512); (8, 8) → (0, 256).
- 2.2 — para los puntos de tile (0, 0), (8, 8), (16, 0), (3.25, 11.5), (−2, 5) y (17.75, −0.5), `worldToTile(tileToWorld(p))` da `p` (con tolerancia). Los puntos con x ≠ y y fuera del mapa hacen fallar una inversa con el signo de `wx / 32` invertido.
- Diseño (sin requisito propio) — `worldToTile((512, 256)) == (16, 0)` y `worldToTile((−512, 256)) == (0, 16)`: la inversa también se prueba sola, no solo en la ida y vuelta (una inversa que intercambia x e y no pasa).

**Decision log:**

- 2026-12-07 — Las mitades del tile (`_halfWidth`, `_halfHeight`) se derivan de `MapConfig` en vez de escribir 32 y 16 — **Justificación:** una sola fuente para el tamaño del tile.
- 2026-12-07 — Matcher local `isPointCloseTo` (tolerancia 1e-9 por eje) en el test — **Justificación:** los puntos fraccionarios no se comparan con `==` exacto.
- 2026-12-07 — Se verificó la inversa con dos mutaciones (x e y intercambiados; signo de `wx / 32` invertido): ambas hacen fallar los tests; se restauró — **Justificación:** confirmar que los tests detectan los errores típicos de la inversa.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/iso/iso_projection_test.dart` (3 tests: 2.1, inversa sola, 2.2)
- **Notas:** se eliminó `lib/game/.gitkeep`.

## T2 — `TerrainTile` y `terrainTiles()`: 256 tiles en damero

**Requisitos:** 1.2
**Depende de:** T1

**Descripción:**

Crear `lib/game/iso/terrain_tiles.dart` con `class TerrainTile` (`const TerrainTile(this.x, this.y)`, `final int x, y`, `bool get isDark => (x + y).isOdd` y `List<Point<double>> get corners` con las 4 esquinas en el mundo, en orden (x, y), (x+1, y), (x+1, y+1), (x, y+1), calculadas con `tileToWorld`) y la función `List<TerrainTile> terrainTiles()` que devuelve los `MapConfig.size²` tiles (design.md, Tiles del terreno). Solo decide qué tiles hay y de qué tono; no dibuja (eso es T8). Dart puro. Tests en `test/game/iso/terrain_tiles_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.2 (cantidad) — `terrainTiles()` tiene 256 elementos, sin pares (x, y) repetidos, y todos con 0 ≤ x, y ≤ 15.
- 1.2 (damero) — `TerrainTile(0, 0).isDark == false`, `TerrainTile(1, 0).isDark == true`, `TerrainTile(0, 1).isDark == true`, `TerrainTile(1, 1).isDark == false`; en `terrainTiles()` hay 128 oscuros y 128 claros.
- Diseño (sin requisito propio) — `TerrainTile(3, 5).corners` es, en orden, `tileToWorld(3, 5)`, `tileToWorld(4, 5)`, `tileToWorld(4, 6)`, `tileToWorld(3, 6)`; y `TerrainTile(15, 15).corners[2] == (0, 512)`. Sin esto, un rombo con esquinas mal ordenadas dibuja un polígono cruzado en T8.

**Decision log:**

- 2026-12-07 — `isPointCloseTo` se movió a `test/game/iso/point_matchers.dart`, compartido por los tests de `lib/game/iso/` — **Justificación:** T3 a T7 también comparan puntos con tolerancia.
- 2026-12-07 — Se verificó con dos mutaciones (`isEven` en vez de `isOdd`; esquinas 3 y 4 intercambiadas): ambas hacen fallar los tests; se restauró — **Justificación:** confirmar que el damero y el orden de las esquinas están cubiertos.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/iso/terrain_tiles_test.dart` (4 tests: cantidad, damero, orden de esquinas, esquina final)
- **Notas:** con varios archivos, `flutter test` compila todo junto: un archivo de test que no compila hace fallar la carga de los demás.

## T3 — `clampToMap`: límite del centro al rombo

**Requisitos:** 3.2, 3.3
**Depende de:** T1

**Descripción:**

Crear `lib/game/iso/camera_math.dart` con `Point<double> clampToMap(Point<double> worldCenter)`: convierte a tile con `worldToTile`, limita cada eje a [0, `MapConfig.size`] y vuelve al mundo con `tileToWorld` (design.md, Matemática de cámara; decisión "limitar en coordenadas de tile"). Dart puro. Tests en `test/game/iso/camera_math_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.2 — un punto adentro, por ejemplo (0, 256) y (100, 200), no cambia (con tolerancia).
- 3.2 (puntas) — las 4 puntas del rombo (0, 0), (512, 256), (−512, 256) y (0, 512) no cambian: el borde es inclusivo.
- 3.3 — (1000, 256) queda en (512, 256) y (0, −100) queda en (0, 0).
- Diseño (sin requisito propio) — (−1000, 256) queda en (−512, 256) y (0, 900) queda en (0, 512): se cubren los cuatro lados, para que no pase un límite que solo recorta por arriba o por la derecha.

**Decision log:**

- 2026-12-07 — Se verificó con dos mutaciones (sin límite en el eje y; tope en 15 en vez de 16): ambas hacen fallar el test de los cuatro lados; se restauró — **Justificación:** confirmar que el límite se prueba en ambos ejes y en su valor exacto.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/iso/camera_math_test.dart`, grupo `clampToMap` (4 tests: adentro, puntas, afuera, cuatro lados)
- **Notas:** ninguna.

## T4 — `CameraView`, `screenToWorld` y `anchoredView` (anclaje sin límites)

**Requisitos:** 3.1, 4.2, 5.2
**Depende de:** T3 (crea `camera_math.dart` y su archivo de test)

**Descripción:**

Agregar a `lib/game/iso/camera_math.dart` la clase inmutable `CameraView({required center, required zoom})`, `Point<double> screenToWorld(screen, view, screenCenter)` = `view.center + (screen − screenCenter) / view.zoom` y `CameraView anchoredView({anchorWorld, focalScreen, screenCenter, zoom})` con `centro = anchorWorld − (focalScreen − screenCenter) / zoom` (design.md, Matemática de cámara). En esta tarea `anchoredView` todavía no limita el zoom (T5) ni el centro (T6); los casos de prueba se eligen lejos de los topes y del borde para que sigan valiendo después. Es la fórmula única que resuelve arrastre, pellizco y rueda (design.md, Resumen y Flujo de datos). Tests en `test/game/iso/camera_math_test.dart`, con `screenCenter = (200, 400)`.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.2 / 5.2 — con `anchorWorld = (0, 256)`, `focalScreen = (300, 400)` y zoom 0,5, 1 y 2,5, la vista resultante cumple `screenToWorld(focalScreen, vista, screenCenter) == anchorWorld` (con tolerancia) y `vista.zoom` es el zoom pedido. Con zoom 2 el centro es (−50, 256): falla si se multiplica por el zoom en vez de dividir.
- 3.1 — con la cámara en centro (0, 256) y zoom 2: `ancla = screenToWorld((100, 100), vista, screenCenter)`; `anchoredView(anchorWorld: ancla, focalScreen: (130, 80), zoom: 2)` tiene centro (−15, 266), es decir el centro se movió (−dx / z, −dy / z) con (dx, dy) = (30, −20). Falla si el signo del desplazamiento está invertido (el terreno se alejaría del dedo).
- Diseño (sin requisito propio) — `screenToWorld(screenCenter, vista, screenCenter) == vista.center` con vistas de centro (0, 256) y zoom 0,5, 1 y 2,5: el centro de la pantalla muestra el centro de la cámara.

**Decision log:**

- 2026-12-07 — La división por el zoom se escribe `* (1 / zoom)` — **Justificación:** `Point` de `dart:math` tiene `operator *` pero no `operator /`.
- 2026-12-07 — Se verificó con dos mutaciones en `anchoredView` (multiplicar por el zoom; signo `+` en vez de `−`): ambas hacen fallar el test de anclaje; se restauró — **Justificación:** confirmar que los tests detectan el zoom invertido y el arrastre al revés.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/iso/camera_math_test.dart`, grupos `screenToWorld` (1 test) y `anchoredView` (3 tests: anclaje, división por el zoom, arrastre)
- **Notas:** ninguna.

## T5 — `clampZoom` y zoom limitado dentro de `anchoredView`

**Requisitos:** 4.1, 4.3
**Depende de:** T4

**Descripción:**

Agregar `minZoom = 0.5` y `maxZoom = 2.5` a `MapConfig` y `double clampZoom(double zoom)` a `camera_math.dart` (design.md, MapConfig y Matemática de cámara; tabla de Manejo de errores). `anchoredView` pasa a limitar el zoom recibido con `clampZoom` y a usar ese zoom limitado tanto en la `CameraView` devuelta como en la fórmula del centro: el diseño muestra que quien llama le pasa el zoom sin limitar (`zoomInicial × info.raw.scale`) y que la fórmula usa `zoomLimitado`. Tests en `test/game/iso/camera_math_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.3 — `clampZoom(3)` y `clampZoom(2.5)` dan 2,5; `clampZoom(0.2)` y `clampZoom(0.5)` dan 0,5; `clampZoom(1.7)` da 1,7.
- Diseño (Manejo de errores, 4.1) — `clampZoom(0)` y `clampZoom(-1)` dan 0,5.
- 4.1 — `anchoredView(anchorWorld: (0, 256), focalScreen: (300, 400), screenCenter: (200, 400), zoom: z₀ × s)`: con z₀ = 1 y s = 1,8 la vista tiene zoom 1,8; con z₀ = 2 y s = 5 tiene zoom 2,5; con z₀ = 1 y s = 0,1 tiene zoom 0,5.
- 4.3 / orden límite-anclaje — en el caso z₀ = 2, s = 5 del punto anterior (zoom pedido 10), el centro es (−40, 256), calculado con el zoom limitado 2,5, y el ancla sigue bajo el foco. Falla si el centro se calcula con el zoom sin limitar (daría (−10, 256)).

**Decision log:**

- 2026-12-07 — Se verificó con una mutación (el centro se calcula con el zoom pedido en vez del limitado): falla el test "anchors with the limited zoom"; se restauró — **Justificación:** confirmar la guarda del orden límite → anclaje.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/iso/camera_math_test.dart`, grupo `clampZoom` (2 tests: topes, cero o negativo) y 2 tests nuevos en `anchoredView` (zoom del pellizco, anclaje con zoom limitado)
- **Notas:** ninguna.

## T6 — `anchoredView` aplica `clampToMap` después del anclaje

**Requisitos:** 3.4, 4.4
**Depende de:** T3, T5

**Descripción:**

Hacer que `anchoredView`, después de calcular el centro anclado con el zoom limitado, lo pase por `clampToMap` (design.md, Matemática de cámara: "y después aplica clampToMap"; tabla de Manejo de errores, "se prioriza el límite sobre el anclaje"). Con esto el invariante de Modelos de datos (el centro siempre dentro del rombo) vale para arrastre, pellizco y rueda, que pasan todos por `anchoredView`. Tests en `test/game/iso/camera_math_test.dart`, con `screenCenter = (200, 400)`.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.4 — un pellizco para alejar: `anchoredView(anchorWorld: (0, 0), focalScreen: (200, 600), zoom: 0.5)` (sin límite el centro sería (0, −400)) devuelve centro (0, 0) y zoom 0,5.
- 3.4 — un arrastre exagerado con zoom 0,5 (ancla (0, 256), tomada en el centro de la pantalla con la cámara en (0, 256); foco movido 5000 px a la izquierda, a (−4800, 400); sin límite el centro sería (10000, 256)) devuelve centro (512, 256), cuyo `worldToTile` es (16, 0), dentro de [0, 16] en ambos ejes.
- Diseño (sin requisito propio) — los casos de T4 y T5 lejos del borde siguen dando exactamente el mismo centro: el límite no altera vistas que ya estaban adentro.

**Decision log:**

- 2026-12-07 — Sin mutación aparte: el paso rojo ya es la mutación relevante (sin `clampToMap` fallan los dos tests nuevos) — **Justificación:** la única regla nueva es aplicar el límite.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/iso/camera_math_test.dart`, grupo `anchoredView keeps the center inside the map` (2 tests: pellizco 4.4, arrastre 3.4); los tests de T4 y T5 siguen pasando sin cambios.
- **Notas:** ninguna.

## T7 — Factor de zoom de la rueda (`zoomAfterScroll`)

**Requisitos:** 5.1
**Depende de:** T5

**Descripción:**

Agregar `scrollZoomSensitivity = 0.0015` a `MapConfig` y a `camera_math.dart` la función pura `double zoomAfterScroll(double zoom, double scrollDy)` = `zoom × e^(−scrollDy × MapConfig.scrollZoomSensitivity)` (design.md, Matemática de cámara; Flujo de datos, Rueda del ratón, paso 3). Como dice el diseño, `zoomAfterScroll` **no limita**: el límite a [0,5, 2,5] lo aplica `anchoredView` (T5), que es por donde pasa siempre su resultado. Tests en `test/game/iso/camera_math_test.dart`, con `screenCenter = (200, 400)`.

**Criterios de aceptación (trazados desde requirements.md):**

- 5.1 (sube) — `zoomAfterScroll(1, -100)` ≈ 1,1618 (mayor que 1).
- 5.1 (baja) — `zoomAfterScroll(1, 100)` ≈ 0,8607 (menor que 1). Este par falla si el signo del exponente está invertido.
- 5.1 (topes) — `anchoredView(anchorWorld: (0, 256), focalScreen: (200, 400), screenCenter: (200, 400), zoom: zoomAfterScroll(2.5, -100)).zoom == 2.5` y lo mismo con `zoomAfterScroll(0.5, 100)` da 0,5: la rueda nunca saca el zoom del rango.
- Diseño (sin requisito propio) — `zoomAfterScroll(2.5, -100)` ≈ 2,9046, mayor que 2,5: la función no limita (el límite vive solo en `anchoredView`). Y `zoomAfterScroll(1.3, 0) == 1.3`: sin desplazamiento no hay cambio.

**Decision log:**

- 2026-12-07 — Se verificó con una mutación (signo del exponente invertido): fallan los 3 tests de `zoomAfterScroll`; se restauró — **Justificación:** confirmar que una rueda al revés se detecta.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/iso/camera_math_test.dart`, grupo `zoomAfterScroll` (3 tests: sube y baja, topes vía `anchoredView`, no limita y sin scroll no cambia)
- **Notas:** ninguna.

## T8 — `TerrainPlaceholder`: dos `Path` precalculados y su `render`

**Requisitos:** 1.2
**Depende de:** T2

**Descripción:**

Crear `lib/game/terrain_placeholder.dart` con `class TerrainPlaceholder extends Component` (design.md, TerrainPlaceholder): en `onLoad` arma un `Path` claro y uno oscuro, agregando por cada tile de `terrainTiles()` un polígono cerrado con sus `corners` en el `Path` que corresponde según `isDark`; en `render` hace dos `canvas.drawPath`. Los dos colores son constantes privadas con el comentario `// Placeholder until scene palette tokens exist` (no son tokens; design.md, Interfaz (UI)). Para poder testear qué tile cae en qué tono sin dibujar, los dos `Path` se exponen con getters `@visibleForTesting` (registrar la decisión en el Decision log). Test en `test/game/terrain_placeholder_test.dart`: se llama a `onLoad()` directamente y se consulta `Path.contains`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.2 (tono) — el centro del tile (0, 0), punto del mundo (0, 16), está en el `Path` claro y no en el oscuro; el centro del tile (1, 0), punto (32, 32), está en el oscuro y no en el claro. Falla si los tonos están invertidos.
- 1.2 (cobertura) — el centro del tile (15, 15), punto (0, 496), está en alguno de los dos `Path`; el punto (0, −10), fuera del rombo, no está en ninguno. Falla si el recorrido de `terrainTiles()` se corta antes del último tile o si se agregan polígonos fuera del rombo.
- Diseño (sin requisito propio) — `render` sobre un `Canvas` de prueba (por ejemplo, `PictureRecorder`) no lanza después de `onLoad`.

**Decision log:**

- 2026-12-07 — Los dos `Path` se exponen con getters `@visibleForTesting` (`lightPath`, `darkPath`) — **Justificación:** probar qué tile cae en qué tono con `Path.contains`, sin dibujar ni comparar píxeles.
- 2026-12-07 — Los `Paint` se crean una vez como campos, no en cada `render` — **Justificación:** evitar asignaciones por frame (criterio 6.1).
- 2026-12-07 — Se verificó con dos mutaciones (tonos invertidos; recorrido cortado en 255 tiles): fallan el test de tonos y el de cobertura, respectivamente; se restauró — **Justificación:** confirmar que ambos criterios de 1.2 están cubiertos.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/terrain_placeholder_test.dart` (3 tests: tonos, cobertura, render)
- **Notas:** colores `0xFF7CB342` y `0xFF689F38`, placeholders hasta tener los tokens de la escena.

## T9 — `CityGame.onLoad`: terreno en el `world` y cámara inicial

**Requisitos:** 1.1, 1.2
**Depende de:** T1, T8

**Descripción:**

Agregar `initialZoom = 1` a `MapConfig`. Crear `lib/game/city_game.dart` con `class CityGame extends FlameGame` cuyo `onLoad` hace `world.add(TerrainPlaceholder())` y pone `camera.viewfinder.position` en `tileToWorld((8, 8))` convertido a `Vector2` y `camera.viewfinder.zoom = MapConfig.initialZoom` (design.md, CityGame). Los mixins `ScaleDetector` y `ScrollDetector` y sus handlers se agregan en T11 y T12. Test en `test/game/city_game_test.dart` con `flutter_test` y `GameWidget` (design.md, Estrategia de testing, Escena). Si esperar el `onLoad` dentro de `testWidgets` trae fricción, se puede sumar `flame_test` como dev dependency y se anota en el Decision log (design.md, decisión "sin `flame_test`").

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — después de cargar, `camera.viewfinder.position == Vector2(0, 256)` y `camera.viewfinder.zoom == 1`.
- 1.2 — después de cargar, `game.world.children.whereType<TerrainPlaceholder>()` tiene exactamente un elemento.

**Decision log:**

- 2026-12-07 — Alcanzó `flutter_test`: el helper `pumpCityGame` monta un `GameWidget`, espera `game.loaded` con `tester.runAsync` y hace dos `pump` para que el `world` procese los hijos encolados. No se sumó `flame_test` — **Justificación:** sin fricción, se mantiene la decisión del diseño.
- 2026-12-07 — El centro inicial se calcula como `tileToWorld((size / 2, size / 2))` en vez de escribir (0, 256) — **Justificación:** sigue siendo correcto si cambia el tamaño del mapa.
- 2026-12-07 — Se verificó con dos mutaciones (sin `world.add`; centro en el tile (7, 7)): falla el test correspondiente en cada caso; se restauró — **Justificación:** confirmar que 1.1 y 1.2 están cubiertos.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/city_game_test.dart` (2 tests: cámara inicial 1.1, terreno en el `world` 1.2)
- **Notas:** ninguna.

## T10 — `CityApp` a pantalla completa, `main.dart` nuevo y baja del test de la plantilla

**Requisitos:** 1.3
**Depende de:** T9

**Descripción:**

Crear `lib/ui/city_app.dart` con `const bool showPerfOverlay = false;` y `class CityApp extends StatelessWidget` que devuelve `MaterialApp(showPerformanceOverlay: showPerfOverlay, home: GameWidget(game: CityGame()))`, sin `AppBar` ni márgenes (design.md, CityApp y `lib/main.dart`). El widget importa `package:material_ui/material_ui.dart`, igual que el `main.dart` actual (el proyecto usa el paquete `material_ui`, no `package:flutter/material.dart`). Reemplazar `lib/main.dart` por `void main() => runApp(const CityApp());`, sin el contador de la plantilla. Eliminar `test/widget_test.dart` en la misma tarea (prueba el contador, que deja de existir) y `lib/ui/.gitkeep`. Test en `test/ui/city_app_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.3 — con `CityApp` montada, `tester.getSize(find.byType(GameWidget<CityGame>))` es igual al tamaño lógico de la pantalla de prueba (`tester.view.physicalSize / tester.view.devicePixelRatio`).
- Diseño (sin requisito propio) — el `MaterialApp` montado tiene `showPerformanceOverlay == false`: protege de commitear el overlay encendido después de la verificación 6.1.
- Diseño (sin requisito propio) — `test/widget_test.dart` ya no existe y `flutter analyze && flutter test` pasa sin referencias a `MyApp`.

**Decision log:**

- 2026-12-07 — `CityApp` es `StatefulWidget` (no `StatelessWidget` como dice design.md) y crea el `CityGame` una sola vez en su `State` — **Justificación:** con `StatelessWidget`, cada rebuild (por ejemplo, hot reload) crearía un juego nuevo y la cámara volvería al centro. La interfaz pública (`const CityApp()`) no cambia.
- 2026-12-07 — `debugShowCheckedModeBanner: false` — **Justificación:** el cartel "DEBUG" tapa una esquina de la escena, que debe ocupar la pantalla completa.
- 2026-12-07 — Se verificó con dos mutaciones (`Scaffold` con `AppBar`; overlay en `true`): falla el test correspondiente en cada caso; se restauró — **Justificación:** confirmar que 1.3 y la guarda del overlay están cubiertos.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/ui/city_app_test.dart` (2 tests: pantalla completa 1.3, overlay apagado); se eliminó `test/widget_test.dart`.
- **Notas:** se eliminó `lib/ui/.gitkeep`. `lib/main.dart` quedó en `runApp(const CityApp())`.

## T11 — `CityGame.onScaleStart`/`onScaleUpdate`: arrastre y pellizco

**Requisitos:** 3.1, 3.4, 4.1, 4.2, 4.3, 4.4
**Depende de:** T6, T9

**Descripción:**

Agregar a `CityGame` el mixin `ScaleDetector` y los handlers (design.md, CityGame; Flujo de datos, Arrastre o pellizco): `onScaleStart` guarda `zoomInicial = viewfinder.zoom` y `anclaMundo = screenToWorld(foco, vistaActual, centroPantalla)`, con `foco = info.eventPosition.widget` y `centroPantalla = camera.viewport.size / 2` (leído en cada evento); `onScaleUpdate` calcula `anchoredView(anchorWorld: anclaMundo, focalScreen: foco actual, screenCenter: centroPantalla, zoom: zoomInicial × info.raw.scale)` y escribe `viewfinder.position` y `viewfinder.zoom`. Sin lógica propia más allá de convertir `Vector2`/`Offset` ↔ `Point<double>`.

Tests en `test/game/city_game_test.dart`: se monta el juego en un `GameWidget` con una pantalla de prueba de 400 × 800 lógicos (`centroPantalla = (200, 400)`) y se llama a los handlers con `ScaleStartInfo.fromDetails(game, ScaleStartDetails(...))` y `ScaleUpdateInfo.fromDetails(game, ScaleUpdateDetails(...))`, con `focalPoint` y `localFocalPoint` iguales. Se prefiere llamar a los handlers en vez de `tester.drag` porque el reconocedor de Flutter consume una distancia de arranque (slop) que vuelve inexactos los números; si se elige otra forma, se anota en el Decision log.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.1 — con la cámara inicial (centro (0, 256), zoom 1), inicio en (100, 100) y actualización en (130, 80) con `scale: 1` dejan `viewfinder.position == (−30, 276)` y zoom 1.
- 4.1 / 4.2 — inicio en (300, 400) y actualización en (300, 400) con `scale: 2` dejan zoom 2 y centro (50, 256): el punto (100, 256) que estaba bajo los dedos sigue bajo los dedos.
- 4.3 — con `scale: 10` el zoom queda en 2,5; con `scale: 0.1` queda en 0,5.
- 3.4 — inicio en (200, 400) y actualización en (5200, 400) con `scale: 1` (sin límite el centro sería (−5000, 256)) dejan `viewfinder.position == (−512, 256)`, cuyo `worldToTile` es (0, 16), dentro de [0, 16] en ambos ejes.
- 4.4 — inicio y actualización en (200, 0) con `scale: 0.5` (ancla (0, −144); sin límite el centro sería (0, 656)) dejan zoom 0,5 y `viewfinder.position == (0, 512)`.

**Decision log:**

- 2026-12-07 — Los tests llaman a los handlers con `ScaleStartInfo.fromDetails`/`ScaleUpdateInfo.fromDetails` (helper `scaleGesture`) sobre una pantalla de prueba de 400 × 800 con `devicePixelRatio = 1` — **Justificación:** números exactos, sin la distancia de arranque (slop) del reconocedor de Flutter.
- 2026-12-07 — El test de topes encadena dos gestos (×10 y luego ×0,1 desde 2,5) — **Justificación:** cubre los dos topes en un mismo test; 2,5 × 0,1 = 0,25 queda bajo el mínimo.
- 2026-12-07 — Se verificó con dos mutaciones (ignorar `info.raw.scale`; foco fijo en el centro de la pantalla): fallan 3 y 4 tests, respectivamente; se restauró — **Justificación:** confirmar que la escala y la posición del dedo llegan a la cámara.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/city_game_test.dart`, grupo `drag and pinch` (5 tests: arrastre 3.1, pellizco 4.1/4.2, topes 4.3, borde por arrastre 3.4, borde por pellizco 4.4)
- **Notas:** la transición de 1 a 2 dedos en medio del gesto se revisa en el A55 (T13).

## T12 — `CityGame.onScroll`: zoom con la rueda anclado al puntero

**Requisitos:** 5.1, 5.2
**Depende de:** T7, T11

**Descripción:**

Agregar a `CityGame` el mixin `ScrollDetector` y `onScroll` (design.md, CityGame; Flujo de datos, Rueda del ratón): `foco = info.eventPosition.widget`, `dy = info.scrollDelta.global.y`, `anclaMundo = screenToWorld(foco, vistaActual, centroPantalla)` y `anchoredView(anchorWorld: anclaMundo, focalScreen: foco, screenCenter: centroPantalla, zoom: zoomAfterScroll(zoomActual, dy))`; escribe `viewfinder.position` y `viewfinder.zoom`. Tests en `test/game/city_game_test.dart`, con la misma pantalla de prueba de T11, llamando a `onScroll(PointerScrollInfo.fromDetails(game, PointerScrollEvent(position: ..., scrollDelta: ...)))`. Requirement 5 se verifica solo con tests (no hay target de escritorio; requirements.md, Resueltas).

**Criterios de aceptación (trazados desde requirements.md):**

- 5.1 — desde la cámara inicial, un evento con `scrollDelta: (0, −100)` deja zoom mayor a 1; uno con `scrollDelta: (0, 100)` deja zoom menor a 1. Desde la cámara inicial, un evento con `scrollDelta: (0, −1000)` deja zoom 2,5 (sin límite sería ≈ 4,48): falla si `onScroll` escribe el zoom sin pasar por `anchoredView`.
- 5.2 — con el puntero en (300, 400) y `scrollDelta: (0, −100)`, el punto del mundo que estaba bajo el puntero antes del evento, (100, 256), sigue bajo el puntero después: `screenToWorld((300, 400), vistaNueva, (200, 400))` ≈ (100, 256).

**Decision log:**

- 2026-12-07 — El test de 5.2 calcula el punto bajo el puntero con la fórmula de `screenToWorld` sobre `Vector2` en vez de importar `camera_math` — **Justificación:** verifica el resultado de la escena de forma independiente de la función que usa la implementación.
- 2026-12-07 — Se verificó con dos mutaciones (signo de la rueda invertido; ancla en el centro de la cámara en vez del puntero): fallan los 4 tests de la rueda y el de anclaje, respectivamente; se restauró — **Justificación:** confirmar la dirección de la rueda y el anclaje al puntero.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/city_game_test.dart`, grupo `mouse wheel` (4 tests: sube, baja, tope 2,5, anclaje al puntero)
- **Notas:** sin target de escritorio, la rueda queda verificada solo con tests (requirements.md, Resueltas).

## T13 — Verificación manual de fluidez en el A55

**Requisitos:** 6.1
**Depende de:** T10, T11, T12

**Descripción:**

Tarea sin test automático: 6.1 es una verificación manual (requirements.md, Requirement 6). Poner `showPerfOverlay = true` en `lib/ui/city_app.dart` solo durante la prueba, correr `flutter run --profile` en el Samsung A55 y arrastrar y pellizcar sin parar durante 30 segundos, incluyendo los topes de zoom (0,5× y 2,5×) y los cuatro bordes del mapa. En la misma sesión se revisa la transición de 1 a 2 dedos en medio del gesto (design.md, Flujo de datos y Estrategia de testing, Manual). Al terminar se vuelve a dejar `showPerfOverlay = false` (el test de T10 falla si queda en `true`) y se corre `flutter analyze && flutter test`. El resultado se registra en el Decision log/Outcome; si no se cumple, se abre una tarea nueva en vez de cambiar el diseño acá.

**Criterios de aceptación (trazados desde requirements.md):**

- 6.1 — durante los 30 segundos de arrastre y pellizco en el A55 con `--profile`, las barras de UI y de raster del performance overlay se mantienen por debajo de 16 ms por frame, sin picos sostenidos.
- Diseño (sin requisito propio) — al pasar de 1 a 2 dedos en medio del gesto el mapa no salta (el gesto se reinicia y `onScaleStart` vuelve a anclar).
- Cierre — `showPerfOverlay` vuelve a `false` y `flutter analyze && flutter test` pasa.

**Decision log:**

- 2026-12-07 — Prueba hecha por el usuario en el Samsung A55 con `flutter run --profile` y el performance overlay activado (30 s de arrastre y pellizco, topes de zoom, bordes y transición de 1 a 2 dedos). Resultado informado por el usuario: "quedó perfecto" — **Justificación:** 6.1 es una verificación manual; no se registraron tiempos por frame.

**Outcome:**

- **Estado:** Hecho
- **Tests:** verificación manual (6.1); cierre con `flutter analyze` sin problemas y `flutter test` con 77 tests en verde.
- **Notas:** `showPerfOverlay` volvió a `false` (sin commitear el `true`).
