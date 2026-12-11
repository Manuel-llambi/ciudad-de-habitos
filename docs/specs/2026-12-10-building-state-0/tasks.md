# Tareas — Edificio en estado 0 y badge

**Estado:** Aprobado (2026-12-11)
**Fecha:** 2026-12-10
**Requisitos:** ./requirements.md
**Diseño:** ./design.md

## Resumen de tareas

Cada tarea es un ciclo TDD (test que falla → implementación → test que pasa). Verificación de cada tarea: `flutter analyze && flutter test`. Los tests viven en `test/`, espejando `lib/` (`test/game/iso/`, `test/game/camera/` nueva, `test/game/building/` nueva, `test/game/plot/`, `test/ui/`). El dominio no cambia: `Habit.stage` y `BuildingStage.plotMarked` ya existen. `lucide_icons_flutter`, `flutter_riverpod` y `flame_riverpod` ya están en `pubspec.yaml`; no hay dependencias nuevas. Los tests de escena usan `pumpCityGame` y `containerOf` de `test/game/city_game_harness.dart` y `FakeHabitRepository` de `test/game/habit/fake_habit_repository.dart`; los de la app, `pumpCityApp` de `test/ui/city_app_test.dart`; los de widgets, `testTextTheme` (`test/ui/test_text_theme.dart`). La escena (`lib/game/`) no importa nada de `lib/ui/` y la interfaz no conoce a Flame: se comunican por `cameraViewProvider` y `habitStoreProvider`.

El badge del mapa lleva solo la casilla y el nombre, sin badge de etapa (requirements.md, Resueltas; `decisions.md`, 2026-12-10). Sus medidas están fijadas en "Badge del edificio" de `context/design-system.md` y en design.md (`BuildingBadge`, Estilo): alto `size.56` (la zona táctil de la casilla, de 56×56), casilla de `size.32` con `radius.8` y `spacing.12` de aire arriba, abajo y a la izquierda, `spacing.12` entre casilla y nombre, `spacing.20` a la derecha, nombre 14/20/700 (`bodyStrong` de `AppTextStyles`) en una línea con "…", ancho ajustado al nombre hasta un máximo de 240. Estas medidas y la posición del badge (debajo de la parcela, 8 px bajo su esquina sur) son la corrección de la revisión en el A55 (`context/decisions.md`, 2026-12-11; ver el Decision log de T13); las descripciones de T7–T10 conservan las medidas originales (alto 44, aire 6, 8 y 16; ancla 128 px sobre el centro) como registro. Las tareas de comportamiento del badge (T7–T10) usan esas medidas sin fijar el estilo visual (colores, sombra, borde); el estilo va en T12. Los tokens del DS que falten en `lib/ui/` se transcriben según la convención de "Tokens en Flutter" de `context/design-system.md` (nombres del DS en camelCase, sin renombrar ni borrar los anteriores, cada token nuevo con su test de valor en `test/ui/app_theme_test.dart`). La descripción de la casilla para lectores de pantalla queda fuera de alcance (entra con la feature de la casilla).

| ID | Tarea | Requisitos | Estado |
|----|-------|------------|--------|
| T1 | `worldToScreen`: inversa de `screenToWorld` | 3.1, 3.2 (soporte) | [x] Hecha |
| T2 | `cameraViewProvider`: vista inicial y `set` | 3.3 (soporte) | [x] Hecha |
| T3 | `CityGame._apply` publica la vista en `cameraViewProvider` | 3.3, 1.3 (soporte) | [x] Hecha |
| T4 | Tokens de parcela en `SceneColors` y dibujo del estado 0 | 1.4 | [x] Hecha |
| T5 | `BuildingComponent`: anclaje, profundidad y `Picture` grabado una vez | 1.2 (soporte), 1.4 (soporte), 1.5 | [x] Hecha |
| T6 | `HabitSiteComponent` agrega el `BuildingComponent` | 1.1, 1.2, 1.3, 4.2 (soporte) | [x] Hecha |
| T7 | `BuildingBadge`: casilla y nombre, con sus medidas | 2.2, 2.3 | [x] Hecha |
| T8 | `BuildingBadge`: casilla inerte y ancho máximo 240 con "…" | 2.4, 2.5 | [x] Hecha |
| T9 | `BuildingBadgeLayer`: badge solo con hábito, con su nombre y la casilla inerte | 2.1, 2.2, 2.4 (soporte) | [x] Hecha |
| T10 | `BuildingBadgeLayer`: posición sobre la parcela según la cámara | 3.2, 3.3, 3.4, 3.5 | [x] Hecha |
| T11 | `CityApp`: capa del badge entre el juego y `BottomPanel` | 1.1, 1.2, 1.3, 2.1, 2.2, 3.3, 4.2 (soporte) | [x] Hecha |
| T12 | Estilo de `BuildingBadge`: pill, sombra, casilla vacía y color del nombre | 2.6 | [x] Hecha |
| T13 | Verificación manual en el A55 | 1.4, 2.6, 3.3, 4.1, 4.2 | [x] Hecha |

### Cobertura de requisitos

| Criterio | Tarea |
|----------|-------|
| 1.1 | T6 (escena sin edificio), T11 (app sin hábito) |
| 1.2 | T5 (anclaje al centro del rombo), T6 (al crear), T11 (flujo completo) |
| 1.3 | T3 (soporte: cámara centrada publicada al arrancar), T6 (edificio al montarse), T11 (arranque de la app con hábito guardado) |
| 1.4 | T4 (elementos y tokens), T13 (dibujo contra el lienzo) |
| 1.5 | T5 |
| 2.1 | T9 (la capa vacía sin hábito), T11 (en la app) |
| 2.2 | T7 (casilla vacía a la izquierda y nombre, sin badge de etapa), T9 (la capa pasa el nombre del hábito), T11 (en la app) |
| 2.3 | T7 |
| 2.4 | T8 (casilla inerte con `onToggle: null`), T9 (la capa pasa `onToggle: null`) |
| 2.5 | T8 (ancho máximo 240) |
| 2.6 | T12, T13 |
| 3.1 | T1 |
| 3.2 | T1 (soporte), T10 |
| 3.3 | T2, T3, T10, T11, T13 (en el dispositivo) |
| 3.4 | T10 |
| 3.5 | T10 |
| 4.1 | T13 |
| 4.2 | T6 y T11 (arranque con hábito guardado), T13 (cerrar y reabrir de verdad) |

## T1 — `worldToScreen`: inversa de `screenToWorld`

**Requisitos:** 3.1, 3.2 (soporte: el ancla del badge se pasa a pantalla con esta función)
**Depende de:** ninguno

**Descripción:**

En `lib/game/iso/camera_math.dart`, agregar `Point<double> worldToScreen(Point<double> world, CameraView view, Point<double> screenCenter)` = `screenCenter + (world - view.center) * view.zoom` (design.md, `worldToScreen`), con el comentario `/// Inverse of [screenToWorld].`. Dart puro, junto a `screenToWorld`. Tests en `test/game/iso/camera_math_test.dart`, grupo nuevo `worldToScreen`, con los matchers de `test/game/iso/point_matchers.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.1 (valores) — con `screenCenter` `(200, 400)`, vista centrada en `(0, 256)`: el centro de la vista va a `(200, 400)` con cualquier zoom; el punto `(-32, 112)` va a `(168, 256)` con zoom 1, a `(184, 328)` con zoom 0,5, a `(136, 112)` con zoom 2 (el caso que usa T10) y a `(120, 40)` con zoom 2,5. Zoom 0,5 y 2,5 son los extremos del rango (design.md, Estrategia de testing). Falla si se divide por el zoom en vez de multiplicar o si se olvida `screenCenter`.
- 3.1 (ida y vuelta) — con la misma vista y `screenCenter`, para zoom 0,5, 1, 1,7 y 2,5: los puntos de mundo `(0, 256)`, `(-32, 112)` y `(5000, -3000)` (este último cae fuera de la pantalla) cumplen `screenToWorld(worldToScreen(p, v, c), v, c) == p`, y los puntos de pantalla `(0, 0)`, `(200, 400)` y `(-500, 1200)` cumplen `worldToScreen(screenToWorld(s, v, c), v, c) == s`, con `isPointCloseTo` y tolerancia `1e-9`.
- Diseño (sin regresiones) — los tests previos de `camera_math_test.dart` pasan sin cambios; `flutter analyze` sin issues.

**Decision log:**

- Los valores fijos por zoom se expresan como una lista de records `(zoom:, screen:)` y no como un `Map` constante: Dart no admite claves `double` en un mapa `const` (no tienen igualdad primitiva). El primer intento falló por eso al compilar.
- Rojo: antes de implementar, el archivo de tests no compilaba (`Method not found: 'worldToScreen'`).
- Prueba de los tests con mutaciones (revertidas): dividir por el zoom en lugar de multiplicar hace fallar 3 de los 4 tests nuevos (valores fijos y las dos idas y vueltas; el del centro no, porque ahí el desplazamiento es cero). Quitar `screenCenter` hace fallar los 4 tests nuevos.

**Outcome:**

Se agregó `worldToScreen` en `lib/game/iso/camera_math.dart`, junto a `screenToWorld`, con el comentario `/// Inverse of [screenToWorld].`. Se agregó el grupo `worldToScreen` en `test/game/iso/camera_math_test.dart` con 4 tests: centro de la vista al centro de pantalla (zoom 0,5, 1 y 2,5), valores fijos para zoom 1, 0,5, 2 y 2,5, y las dos idas y vueltas (zoom 0,5, 1, 1,7 y 2,5, tolerancia `1e-9`). Los tests previos del archivo pasan sin cambios (24 en el archivo). `flutter analyze`: sin issues. `flutter test`: 361 tests pasan.

## T2 — `cameraViewProvider`: vista inicial y `set`

**Requisitos:** 3.3 (soporte: la capa del badge se entera de cada cambio de cámara por este provider)
**Depende de:** ninguno

**Descripción:**

Crear `lib/game/camera/camera_view_provider.dart` (carpeta nueva) con `CameraViewNotifier extends Notifier<CameraView>` (`build()` devuelve el centro del mapa, `tileToWorld(Point(MapConfig.size / 2, MapConfig.size / 2))`, con `MapConfig.initialZoom`; `void set(CameraView view)` reemplaza el estado) y `cameraViewProvider = NotifierProvider<CameraViewNotifier, CameraView>(CameraViewNotifier.new)` (design.md, `cameraViewProvider`). Mismo patrón que `plotSelectionProvider`. Importa solo `dart:math`, `flutter_riverpod`, `lib/game/iso/camera_math.dart`, `lib/game/iso/iso_projection.dart` y `lib/game/map_config.dart`: nada de `lib/ui/` ni de Flame, porque `BuildingBadgeLayer` lo importa (T10) y la interfaz no conoce a Flame. `CityGame` no cambia en esta tarea (publicar desde `_apply` es T3). `CameraView` no tiene `==`: los tests comparan `center` y `zoom`, y cada `set` con una vista nueva notifica. Tests en `test/game/camera/camera_view_provider_test.dart` (carpeta nueva) con `ProviderContainer.test()`.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.3 (soporte, inicial) — sin overrides, el provider vale `center == Point(0, 256)` (`tileToWorld(Point(8, 8))`) y `zoom == 1` (el mismo arranque que `CityGame` sin hábito). Falla si el centro sale de la esquina del mapa (`(0, 0)`) o de un tile sin pasar por `tileToWorld` (`(8, 8)`).
- 3.3 (soporte, `set`) — después de `set(CameraView(center: Point(10, 20), zoom: 2))`, el provider vale esa vista (`same`), y un `container.listen` registrado antes recibe exactamente una notificación cuyo `next` es esa misma vista (`same`). Falla si `set` no reemplaza el estado o no notifica.
- Diseño (capas) — `camera_view_provider.dart` no importa nada de `lib/ui/` ni `package:flame` / `package:flame_riverpod` (búsqueda, sin test); los tests previos pasan; `flutter analyze` sin issues.

**Decision log:**

- El centro inicial se calcula con `tileToWorld(const Point(MapConfig.size / 2, MapConfig.size / 2))` en lugar de escribir `(0, 256)` fijo, para que siga al tamaño del mapa.
- La notificación se verifica con un `container.listen` registrado antes de `set`, que guarda cada `next` en una lista; así se comprueba a la vez que hay exactamente una notificación y que trae la misma instancia.
- Rojo: antes de implementar, el archivo de tests no compilaba (`Undefined name 'cameraViewProvider'`, archivo inexistente).
- Prueba de los tests con mutaciones (revertidas): devolver el centro `Point(0, 0)` hace fallar el test de la vista inicial; devolver `Point(8, 8)` sin pasar por `tileToWorld`, también; dejar `set` sin efecto hace fallar el test de `set`.
- Capas: los imports del archivo son solo `dart:math`, `flutter_riverpod`, `camera_math.dart`, `iso_projection.dart` y `map_config.dart`; la búsqueda no encuentra nada de `lib/ui/`, `package:flame` ni `package:flame_riverpod`.

**Outcome:**

Se creó `lib/game/camera/camera_view_provider.dart` con `CameraViewNotifier` (vista inicial en el centro del mapa, `(0, 256)`, con `MapConfig.initialZoom`; `set` reemplaza el estado) y `cameraViewProvider`, con el mismo patrón que `plotSelectionProvider`. Se agregó `test/game/camera/camera_view_provider_test.dart` con 2 tests: la vista inicial y `set` (misma instancia en el provider y una sola notificación con esa instancia). `CityGame` no cambió. `flutter analyze`: sin issues. `flutter test`: 363 tests pasan.

## T3 — `CityGame._apply` publica la vista en `cameraViewProvider`

**Requisitos:** 3.3, 1.3 (soporte: al abrir con un hábito guardado, la vista centrada en la parcela llega al provider, para que el badge arranque sobre ella)
**Depende de:** T2

**Descripción:**

En `lib/game/city_game.dart`, `_apply(view)` (el único lugar que mueve la cámara: arrastre, pellizco, rueda, centrado inicial en `onLoad` y `centerOnPlot`) además de actualizar el `viewfinder` llama a `ref.read(cameraViewProvider.notifier).set(view)` (design.md, Cambio en `CityGame`), e importa `camera/camera_view_provider.dart`. Publica la `view` que recibe, no la que relee del `viewfinder` (que guarda en float32). Actualizar el comentario de la clase (hoy dice que solo traduce gestos a la matemática de cámara; además publica la vista de cámara para la interfaz). Ningún otro método cambia.

Si al correr en `onLoad` Riverpod se queja de que se modifica un provider durante un build, se difiere con `Future.microtask` solo la publicación de `onLoad` (design.md, Manejo de errores) y se anota en el Decision log; los gestos y `centerOnPlot` siguen publicando en el momento, porque el badge no puede ir un frame atrás de la escena (3.3). El arranque con la capa del badge observando el provider lo cubre T11.

Tests en `test/game/city_game_test.dart`, grupo nuevo `camera view provider`, con `pumpCityGame` y `containerOf` (`city_game_harness.dart`), `isPointCloseTo` (`test/game/iso/point_matchers.dart`, a importar; el provider guarda `Point<double>`), y los helpers `scaleGesture` y `scroll` del mismo archivo, que llaman a los handlers del juego de forma sincrónica (sin `pump` entre el gesto y la comprobación). El provider se lee con `containerOf(tester).read(cameraViewProvider)`. Los valores fijos del provider se comparan con `isPointCloseTo(x, y, 1e-6)` y `closeTo(z, 1e-6)` (la vista publicada pasa por `clampToMap`, que puede dejar error de redondeo). El caso con hábito guardado usa `initialHabitProvider.overrideWithValue(h)` con `h = Habit.create(name: 'Leer', reminder: ReminderTime(21, 0), plot: const Plot(12, 3), seed: 1)`, como el grupo `with a saved habit`. El caso de creación usa `habitRepositoryProvider.overrideWithValue(FakeHabitRepository())` y el flujo de `createHabit` de `habit_site_component_test.dart` (`select`, `confirm`, `await create(...)`, `pump`), escrito en el grupo. El `viewfinder` guarda posición y zoom en float32, así que las comparaciones entre provider y `viewfinder` usan tolerancia `1e-4` en el centro y `1e-6` en el zoom.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.3 (arranque sin hábito, coherencia) — después de cargar, el provider vale `center` `(0, 256)` y `zoom` 1, igual que el `viewfinder`. Sin rojo propio: el valor inicial de T2 ya coincide; queda como guarda de que `onLoad` publica la misma vista que aplica.
- 1.3 (soporte) — con el hábito guardado en `Plot(12, 3)`, después de cargar, el provider vale `center` `(288, 272)` (`tileToWorld(13, 4)`, el de `centeredOnPlot(Plot(12, 3), 1)`) y `zoom` 1, igual que el `viewfinder`. Falla si `onLoad` no publica (el provider quedaría en `(0, 256)`).
- 3.3 (arrastre, pellizco y rueda) — partiendo de la vista inicial y sin `pump` intermedio: después de `scaleGesture(from: (100, 100), to: (130, 80))` el provider vale `center` `(-30, 276)` y `zoom` 1; después de `scaleGesture(from: (300, 400), to: (300, 400), scale: 2)` (en un test aparte), `center` `(50, 256)` y `zoom` 2; después de `scroll(at: (300, 400), dy: -100)` (en otro test), `center` y `zoom` del provider coinciden con los del `viewfinder` y el `zoom` es mayor que 1. Falla si algún gesto mueve la cámara sin publicar, o si la publicación se difiere también para los gestos.
- 3.3 (centrado en la parcela) — con `game.camera.viewfinder.zoom = 1.7` (puesto a mano, sin pasar por `_apply`), crear el hábito en `Plot(12, 3)` deja el provider en `center` `(288, 272)` y `zoom` `1,7` (tolerancia `1e-6`), es decir `centeredOnPlot(Plot(12, 3), zoom actual)`. Falla si `centerOnPlot` no publica (el provider quedaría en `(0, 256)` con zoom 1).
- Diseño (sin regresiones) — los tests previos de `city_game_test.dart`, `habit_site_component_test.dart` y `camera_view_provider_test.dart` pasan sin cambios; `flutter analyze` sin issues.

**Decision log:**

- No hizo falta diferir la publicación de `onLoad` con `Future.microtask`: Riverpod no se quejó al publicar durante la carga (el `onLoad` del juego no corre dentro del build del árbol de widgets). Todas las publicaciones, incluida la de `onLoad`, son sincrónicas.
- La comparación entre provider y `viewfinder` se agrupa en un helper local del grupo (`expectMatchesViewfinder`, tolerancia `1e-4` en el centro y `1e-6` en el zoom), que usan el arranque sin hábito, el arranque con hábito guardado y la rueda.
- Rojo: antes de implementar, fallaban 5 de los 6 tests nuevos (el provider seguía en `(0, 256)`). El de arranque sin hábito pasó desde el principio, como preveía la tarea: el valor inicial de T2 ya coincide.
- Prueba de los tests con mutaciones (revertidas): quitar la publicación de `_apply` hace fallar los 5 tests con rojo propio; publicar solo durante la carga (`if (!isLoaded)`) hace fallar los 4 de gestos y de centrado en la parcela. Publicar la vista releída del `viewfinder` en lugar de `view` no es distinguible con las tolerancias fijadas (`1e-6`): para estos valores el error de float32 es menor; queda cubierto por el comentario en `_apply`.

**Outcome:**

`CityGame._apply` publica la `view` que recibe en `cameraViewProvider` además de actualizar el `viewfinder`, sin diferir ninguna publicación; se importó `camera/camera_view_provider.dart` y se actualizó el comentario de la clase. Ningún otro método cambió. Se agregó el grupo `camera view provider` en `test/game/city_game_test.dart` con 6 tests: arranque sin hábito, arranque con hábito guardado en `Plot(12, 3)`, arrastre, pellizco, rueda y centrado al crear el hábito con zoom 1,7. Los tests previos pasan sin cambios. `flutter analyze`: sin issues. `flutter test`: 369 tests pasan.

## T4 — Tokens de parcela en `SceneColors` y dibujo del estado 0

**Requisitos:** 1.4
**Depende de:** ninguno

**Descripción:**

En `lib/game/terrain/scene_colors.dart`, transcribir desde `context/design-system.md` (Escena: fondo y suelo) los tokens de escena `lotGrass` (`#C5E3A6`), `lotGrassStripe` (`#BBDC9B`), `plotSideLight` (`#F6E3C3`) y `plotSideShadow` (`#E3C9A0`), en el grupo "Ground and background", sin tocar los existentes. Su test de valores va en el test del dibujo (son su primer uso).

Crear `lib/game/building/building_painters.dart` (carpeta nueva; importa solo `dart:ui` y `scene_colors.dart`) con una función `paintPlotMarked(Canvas canvas)` que dibuja el estado 0 con origen en el centro del rombo de la parcela (design.md, `BuildingComponent`, Dibujo del estado 0; "Estados del edificio" de `context/design-system.md`), y una constante pública `plotMarkedStakes` (`List<Offset>`, las 4 bases de las estacas respecto del mismo origen) que usa el dibujo y que los tests leen para ubicar estacas, banderines y cinta. Elementos, según la etapa "Parcela marcada" de `sources/screenshots/Etapas de obra@2x.png` (escala 0,571 del lienzo, ver "Base y altura"):

- Parcela: rombo 2×2 de 128×64 (esquinas `(-64, 0)`, `(0, -32)`, `(64, 0)`, `(0, 32)`) en `lotGrass`, con franjas `lotGrassStripe` de 0,25 tile dentro del rombo; plataforma de 2 px debajo, con la cara izquierda (de `(-64, 0)` a `(0, 32)`) en `plotSideLight` y la derecha (de `(0, 32)` a `(64, 0)`) en `plotSideShadow`.
- 4 estacas en `trunk`/`trunkShadow`, una cerca de cada esquina del rombo y dentro de él, cada una con un banderín `orange` en su mitad superior.
- Cinta entre estacas vecinas (los 4 lados), alternando tramos `orange` y `cream`.
- Cartel de obra en la mitad delantera de la parcela: dos patas `trunk` y un tablero `orange` (con franjas `cream`, como el lienzo).

Solo rellenos, sin contornos (regla de la escena); solo `drawRect`, `drawRRect`, `drawOval` y `drawPath` (más `save`/`restore`/`translate` si hicieran falta), para que el test pueda medir cada forma. El obrero queda fuera (requirements.md, Fuera de alcance). Si hiciera falta un color que el DS no tiene, se para la tarea: primero se agrega al DS y se anota en `decisions.md`.

Tests en `test/game/building/building_painters_test.dart` (carpeta nueva). Un `SpyCanvas` propio, extensión del de `test/game/terrain/decor_painters_test.dart`: por cada llamada registra el nombre del método, la `Paint` y la caja de la forma (el `Rect` recibido, `RRect.outerRect` o `Path.getBounds()`). Los colores se comparan con `toARGB32()`. El parecido con el lienzo (proporciones, posición exacta del cartel) se revisa a mano en T13; acá se verifica que cada elemento de 1.4 exista, con su token y en su lugar.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.4 (tokens) — `SceneColors.lotGrass`, `lotGrassStripe`, `plotSideLight` y `plotSideShadow` valen `Color(0xFFC5E3A6)`, `Color(0xFFBBDC9B)`, `Color(0xFFF6E3C3)` y `Color(0xFFE3C9A0)` (como "uses the design system values" de `ground_layer_test.dart`). Falla si falta un token o se transcribe mal.
- 1.4 (colores y relleno) — `paintPlotMarked` usa solo colores de `{lotGrass, lotGrassStripe, plotSideLight, plotSideShadow, trunk, trunkShadow, orange, cream, contactShadow}` y usa todos salvo `contactShadow`, que es opcional; todas las pinturas son `PaintingStyle.fill`; el spy no registra métodos de dibujo fuera de `drawRect`, `drawRRect`, `drawOval` y `drawPath`. Falla si aparece un color fuera de los tokens o un contorno.
- 1.4 (parcela y plataforma) — hay una forma `lotGrass` cuya caja es `Rect.fromLTRB(-64, -32, 64, 32)` (tolerancia 0,01); hay al menos 2 formas `lotGrassStripe`, todas con la caja dentro de esa; la caja de la forma `plotSideLight` va de `x = -64` a `x = 0` con `bottom == 34`, y la de `plotSideShadow` de `x = 0` a `x = 64` con `bottom == 34`. Falla si falta la plataforma, si sus caras están invertidas (la luz va a la izquierda) o si no hay franjas.
- 1.4 (estacas y banderines) — `plotMarkedStakes` tiene 4 puntos, todos dentro del rombo (`|x| / 64 + |y| / 32 < 1`), y el de menor `x`, el de mayor `x`, el de menor `y` y el de mayor `y` son 4 puntos distintos (una estaca por esquina). Para cada punto hay una forma `trunk` (la estaca; puede compartir el ancho con una forma `trunkShadow` al lado) cuya caja contiene el `x` del punto (`left - 1 <= x <= right + 1`), tiene `bottom` en el `y` del punto (tolerancia 1) y al menos 8 de alto, y una forma `orange` (banderín) cuya caja toca o se superpone con la de la estaca (`inflate(1).overlaps`) y llega a su extremo (`top <= top de la estaca + 1`); la cinta va más abajo, así que no cuenta como banderín. Falla si falta una estaca o su banderín.
- 1.4 (cartel) — hay al menos 2 formas `trunk` que no son estacas (patas del cartel), con su centro inferior dentro del rombo y con `y > 0` (mitad delantera), y una forma `orange` más ancha que alta cuya caja se superpone con las de esas patas (tablero). Falla si falta el cartel o si queda en la mitad trasera.
- 1.4 (cinta) — se descartan las formas del cartel (el tablero y toda forma `cream` cuya caja queda dentro de la del tablero, tolerancia 0,5), porque en el lienzo el cartel queda junto al lado izquierda–adelante y su naranja y crema harían pasar ese lado sin cinta. Con las formas restantes, para cada par de estacas vecinas (izquierda–atrás, atrás–derecha, derecha–adelante, adelante–izquierda), dentro de la caja que va de las bases a los extremos superiores de las dos estacas hay al menos una forma `cream` y una forma `orange` que no es banderín. Falla si falta un lado de la cinta o si es de un solo color.
- 1.4 (encuadre) — todas las cajas registradas quedan dentro de `x` en `[-64, 64]` e `y` en `[-128, 34]` respecto del centro del rombo (32 de medio rombo más 2 de plataforma; 128 es la altura máxima del encuadre de "Base y altura").
- Diseño (canvas real) — `paintPlotMarked` sobre un `Canvas(PictureRecorder())` no lanza.
- Diseño (sin regresiones) — `decor_painters_test.dart` y `ground_layer_test.dart` pasan sin cambios; `flutter analyze` sin issues.

**Decision log:**

- Medidas tomadas del lienzo (escala 0,571): estacas en `(-48, 0)`, `(0, -24)`, `(48, 0)` y `(0, 24)`, de 10 px de alto (`trunk` de 1 px y `trunkShadow` de 1 px a su derecha); banderín triangular `orange` de 7×4 px en la punta, apuntando a la derecha; cartel con el tablero como paralelogramo paralelo al lado izquierda–adelante (18×16 de caja, 7 px de alto), dos franjas `cream` y patas con base en `(-26,25; 9)` y `(-12,25; 16)`. No hizo falta ningún color fuera del DS.
- Franjas de la parcela: 4 bandas de 0,25 tile a lo largo del eje `u` del tile (u en 0,25–0,5, 0,75–1, 1,25–1,5 y 1,75–2), calculadas en coordenadas de tile locales de la parcela.
- Cinta: 8 tramos por lado, alternando `orange` y `cream`, a 4,5 px sobre la base de las estacas y de 1,5 px de grosor; en las estacas izquierda y derecha se ancla 1 px hacia afuera (por el lado exterior de la estaca). Con la regla de la caja del criterio de la cinta, los tramos de un lado vecino que tocan la estaca compartida caían dentro de la caja del otro lado y aportaban el color que faltaba (con 8 tramos anclados en la estaca, las mutaciones de lado de un solo color o lado quitado pasaban). Anclar por fuera saca esos tramos de la caja del lado vecino; la altura de 4,5 px mantiene la cinta por debajo de `top de la estaca + 1`, así que no cuenta como banderín. Antes de llegar a esto se probaron 4 tramos con estacas de 14 px y luego de 10 px: los tramos largos subían hasta la punta de la estaca y la cinta pasaba como banderín.
- El test identifica el tablero como la forma `orange` más ancha que alta que se superpone con las patas y tiene **mayor área**: los tramos de la cinta del lado izquierda–adelante también cruzan las patas y son más anchos que altos, así que sin ese desempate el test tomaba un tramo como tablero.
- `SpyCanvas` propio en el test: registra cada llamada con su nombre de método, su `Paint` (si tiene) y la caja de la forma (`Rect`, `RRect.outerRect` o `Path.getBounds()`); el test exige que toda llamada sea de dibujo permitido o `save`/`restore`/`translate`, y que toda llamada con `Paint` sea de dibujo permitido.
- Rojo: antes de implementar, el archivo de tests no compilaba (`Method not found: 'paintPlotMarked'`).
- Prueba de los tests con mutaciones (revertidas): invertir los colores de las caras de la plataforma hace fallar el test de parcela y plataforma; quitar el banderín de cualquiera de las 4 estacas hace fallar el test de estacas; dejar cualquiera de los 4 lados de la cinta solo `orange`, solo `cream` o quitarlo hace fallar el test de la cinta (12 mutaciones); llevar el cartel a la mitad trasera hace fallar los tests del cartel y de la cinta; pintar con `PaintingStyle.stroke` hace fallar el test de colores y relleno.

**Outcome:**

Se agregaron `lotGrass`, `lotGrassStripe`, `plotSideLight` y `plotSideShadow` a `SceneColors`, en el grupo "Ground and background", sin tocar los existentes. Se creó `lib/game/building/building_painters.dart` (importa solo `dart:ui` y `scene_colors.dart`) con `paintPlotMarked` y la constante pública `plotMarkedStakes`: plataforma de 2 px, rombo `lotGrass` de 128×64 con 4 franjas `lotGrassStripe`, cinta `orange`/`cream` en los 4 lados, 4 estacas `trunk`/`trunkShadow` con banderín `orange` y cartel de obra en la mitad delantera; solo rellenos, solo `drawRect` y `drawPath`. Sin obrero. Se agregó `test/game/building/building_painters_test.dart` con 8 tests: valores de los tokens, colores y relleno, parcela y plataforma, estacas y banderines, cartel, cinta, encuadre y dibujo sobre un canvas real. `decor_painters_test.dart` y `ground_layer_test.dart` pasan sin cambios. `flutter analyze`: sin issues. `flutter test`: 377 tests pasan.

## T5 — `BuildingComponent`: anclaje, profundidad y `Picture` grabado una vez

**Requisitos:** 1.2 (soporte: anclado al centro del rombo), 1.4 (soporte: dibuja el estado 0), 1.5
**Depende de:** T4

**Descripción:**

Crear `lib/game/building/building_component.dart` con `BuildingComponent extends PositionComponent`, constructor `({required Plot plot, required BuildingStage stage})` (design.md, `BuildingComponent`), que expone `final Plot plot` y `final BuildingStage stage` (T6 y T11 los leen). El centro de la parcela en tiles es `Point(plot.x + MapConfig.plotSize / 2, plot.y + MapConfig.plotSize / 2)` (el `+ 1` de una parcela 2×2, el mismo punto que usa `GhostPlotComponent.render`); `position` es su `tileToWorld` pasado a `Vector2` y `priority` es su `depthPriority` (`lib/game/scatter/scatter.dart`), ambos en el `super(...)` del constructor, como `DecorComponent`.

El dibujo sigue el patrón de `GroundLayer` (un `Picture` propio del componente): `Picture? _picture`; `onLoad` lo graba una vez con `paintPlotMarked` (T4) sobre un `Canvas(PictureRecorder())`; `render` hace `canvas.drawPicture` si no es `null` y no graba nada; `onRemove` lo libera (`dispose`), lo pone en `null` y llama a `super.onRemove()`. Se expone `@visibleForTesting Picture? get picture`. El dibujo de otras etapas no existe todavía (design.md, Manejo de errores): esta tarea no define ni testea qué pasa con una etapa distinta de `plotMarked`. Agregarlo al mundo es T6.

Tests en `test/game/building/building_component_test.dart`, sin montar un juego (como `ground_layer_test.dart`: el proyecto no tiene `flame_test`): se llama a `onLoad`, `render` y `onRemove` directamente. Para el caso de profundidad, `DecorComponent(Decor(DecorKind.roundTree, Point(x, y)), pictures)` con un `DecorPictures` liberado en `tearDown`, como `decor_component_test.dart`. Para ver qué dibuja `render`, un `SpyCanvas` local (`implements Canvas` con `noSuchMethod`, como el de `decor_painters_test.dart`) que guarda los `Picture` que recibe `drawPicture`. Los tests que graban el `Picture` y no prueban la liberación llaman a `onRemove()` al terminar, para no dejarlo sin liberar.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.2 (soporte) — `BuildingComponent(plot: const Plot(6, 7), stage: BuildingStage.plotMarked)` tiene `position == Vector2(-32, 240)` (`tileToWorld(Point(7, 8))`), `plot == const Plot(6, 7)` y `stage == BuildingStage.plotMarked`. Falla si se ancla a la esquina de la parcela (daría `(-32, 208)`, `tileToWorld(Point(6, 7))`).
- 1.5 — su `priority` es `15000` (`depthPriority(Point(7, 8))`); un `DecorComponent` en el tile `(8, 8)` (más adelante) tiene `priority` mayor y uno en `(6, 7)` (más atrás), menor. Falla si el edificio usa una prioridad fija (como `ghostPriority`) o la de la esquina de la parcela (`13000`, igual a la del árbol de `(6, 7)`, no mayor).
- 1.4 (soporte) — antes de `onLoad`, `picture` es `null` y `render` sobre un `SpyCanvas` no lanza ni dibuja. Después de `await onLoad()`, `picture` no es `null`; tres `render` sobre un `SpyCanvas` registran tres `drawPicture`, todos con un `Picture` idéntico (`identical`) a `picture`, y `picture` sigue siendo el mismo objeto. Falla si `render` graba un `Picture` nuevo en cada cuadro o si no dibuja el grabado.
- 1.4 (soporte, liberación) — después de `onRemove()`, el `Picture` grabado tiene `debugDisposed == true` (como `decor_pictures_test.dart`) y `picture` es `null`. Falla si el `Picture` no se libera.
- Diseño (sin regresiones) — `building_painters_test.dart`, `decor_component_test.dart` y los demás tests previos pasan sin cambios; `flutter analyze` sin issues.

**Decision log:**

- El centro de la parcela en tiles se calcula en un helper estático privado (`_center`), que usan tanto `position` como `priority`, para que el anclaje y la profundidad salgan siempre del mismo punto.
- `onLoad` graba siempre con `paintPlotMarked`, sin mirar `stage`: el dibujo de otras etapas no existe todavía y la tarea no define ese caso.
- `SpyCanvas` local: registra todas las llamadas y, aparte, los `Picture` que recibe `drawPicture`; así el test de "antes de `onLoad`" comprueba que no hay ninguna llamada, y el de `render` compara cada `Picture` con `identical`.
- Rojo: antes de implementar, el archivo de tests no compilaba (`Error when reading 'lib/game/building/building_component.dart'`, `Method not found: 'BuildingComponent'`).
- Prueba de los tests con mutaciones (revertidas): anclar en la esquina de la parcela (sin el `+ 1`) hace fallar el test de anclaje; usar una prioridad fija (`1000000`, la de `ghostPriority`) o la de la esquina (`13000`) hace fallar el test de profundidad; grabar un `Picture` nuevo en cada `render` hace fallar el test del `Picture` grabado una vez; no liberar el `Picture` en `onRemove` hace fallar el test de liberación.

**Outcome:**

Se creó `lib/game/building/building_component.dart` con `BuildingComponent extends PositionComponent` (`plot` y `stage` públicos; `position` en `tileToWorld` del centro de la parcela y `priority` en su `depthPriority`, ambos en el `super(...)`), que graba el estado 0 con `paintPlotMarked` una sola vez en `onLoad`, lo dibuja en `render` y lo libera en `onRemove`; expone `@visibleForTesting Picture? get picture`. No se agrega al mundo (T6). Se agregó `test/game/building/building_component_test.dart` con 5 tests: anclaje al centro del rombo, profundidad frente a árboles en `(6, 7)` y `(8, 8)`, nada dibujado antes de `onLoad`, el mismo `Picture` en tres `render` y liberación en `onRemove`. Los tests previos pasan sin cambios. `flutter analyze`: sin issues. `flutter test`: 382 tests pasan.

## T6 — `HabitSiteComponent` agrega el `BuildingComponent`

**Requisitos:** 1.1, 1.2, 1.3, 4.2 (soporte: al reabrir, el edificio sale del hábito guardado)
**Depende de:** T5

**Descripción:**

En `lib/game/plot/habit_site_component.dart` (design.md, `HabitSiteComponent`), con un helper privado `_addBuilding(Habit habit)` que hace `game.world.add(BuildingComponent(plot: habit.plot, stage: habit.stage))` (importa `../building/building_component.dart`):

- Al crear: en el `ref.listen` existente, cuando el hábito pasa de `null` a existir, además de `clearPlot` y `centerOnPlot`, llama a `_addBuilding(habit)`.
- Al reabrir: en `onMount`, **después** de `super.onMount()`, si `ref.read(habitStoreProvider)` no es `null`, llama a `_addBuilding` con ese hábito. Va después porque `RiverpodComponentMixin.onMount` es quien asigna `ref.game` (antes, `ref.read` falla con `null`); el registro de `addToGameWidgetBuild` sigue antes de `super.onMount()`, como dice el comentario actual. Acá no se llama a `clearPlot` ni a `centerOnPlot`: con hábito guardado, `CityGame.onLoad` ya arranca con la parcela despejada y la cámara centrada. El `listen` no lo vuelve a agregar: `WidgetRef.listen` no dispara al registrarse y, con hábito inicial, `previous` nunca es `null`.

Actualizar el comentario de la clase (también agrega el edificio del hábito, al crearlo o al montarse con uno guardado). `CityGame` no cambia.

Tests en `test/game/plot/habit_site_component_test.dart`, grupo nuevo `building`, con tests nuevos (los existentes no se tocan), reusando `pumpGame`, `createHabit` e `isVectorCloseTo` del archivo, y un helper `buildingsOf(game) => game.world.children.whereType<BuildingComponent>()`. El caso de hábito guardado llama a `pumpCityGame` con `initialHabitProvider.overrideWithValue(h)`, con `h = Habit.create(name: 'Leer', reminder: ReminderTime(21, 0), plot: plot, seed: 1)` (como el grupo `with a saved habit` de `city_game_test.dart`).

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — sin hábito, después de `pumpGame`, `buildingsOf(game)` está vacío.
- 1.2 — después de `createHabit` en `Plot(12, 3)` y un `pump`, `buildingsOf(game)` tiene exactamente un elemento, con `plot == Plot(12, 3)`, `stage == BuildingStage.plotMarked` y `position` `isVectorCloseTo(288, 272)` (`tileToWorld(13, 4)`, el centro del rombo). Falla si el listener solo limpia y centra.
- 1.3 / 4.2 (soporte) — con el hábito guardado en `Plot(12, 3)`, después de `pumpCityGame` y un `pump`, `buildingsOf(game)` tiene exactamente un elemento, con `plot == Plot(12, 3)`, `stage == BuildingStage.plotMarked` y `position` `isVectorCloseTo(288, 272)`, sin excepciones (`tester.takeException()` es `null`). El `pump` extra es necesario: Flame monta un componente agregado a un padre ya montado recién en el cuadro siguiente a que termina su `onLoad` (asíncrono en T5), y `HabitSiteComponent` puede montarse en el último `pump` de `pumpCityGame`. Falla si solo se agrega desde el `listen` (con hábito inicial no hay transición `null` → hábito), si se agrega dos veces, o si `ref.read` se llama antes de `super.onMount()` (`ComponentRef.read` usa `ref.game`, que es `null` hasta entonces).
- 7.2 de habit-form (sin regresiones) — con un guardado que falla (`fake.failNext = true`, `createHabit` lanza `HabitStorageException`) y un `pump`, `buildingsOf(game)` está vacío. Falla si el edificio se agrega antes de que el guardado termine bien.
- Diseño (sin regresiones) — los tests previos de `habit_site_component_test.dart`, `city_game_test.dart` y `building_component_test.dart` pasan sin cambios; `flutter analyze` sin issues.

**Decision log:**

- El hábito guardado se lee con `ref.read` justo después de `super.onMount()`, con un comentario que explica por qué no puede ir antes; el registro del `listen` sigue antes de `super.onMount()`.
- En el grupo `building`, un helper local `expectOneBuildingOnPlot` agrupa las comprobaciones comunes de 1.2 y 1.3 (un solo edificio, `plot`, `stage` y `position`).
- Rojo: antes de implementar, fallaron 1.2 (`buildingsOf` vacío tras crear el hábito) y 1.3 (vacío con hábito guardado); 1.1 y 7.2 pasaban desde el inicio, como se espera de casos negativos.
- Prueba de los tests con mutaciones (revertidas): agregar el edificio solo desde el `listen` hace fallar 1.3; llamar a `ref.read` antes de `super.onMount()` hace fallar los 8 tests del archivo (el componente lanza al montarse); agregarlo dos veces en `onMount` hace fallar 1.3; agregarlo al confirmar la parcela (un `listen` sobre `plotSelectionProvider`, antes de que termine el guardado) hace fallar 1.2 (dos edificios) y 7.2 (un edificio con el guardado fallido).

**Outcome:**

`HabitSiteComponent` (`lib/game/plot/habit_site_component.dart`) agrega el `BuildingComponent` del hábito con un helper privado `_addBuilding`: al crear el hábito, desde el `listen` existente (después de `clearPlot` y `centerOnPlot`), y al montarse con un hábito guardado, después de `super.onMount()`. Se actualizó el comentario de la clase. `CityGame` no cambió. Se agregó el grupo `building` en `test/game/plot/habit_site_component_test.dart` con 4 tests: sin hábito no hay edificio (1.1), crear el hábito agrega un edificio en el centro del rombo (1.2), con hábito guardado el edificio aparece al montarse y sin excepciones (1.3 / 4.2) y un guardado fallido no agrega edificio (7.2). Los tests previos pasan sin cambios. `flutter analyze`: sin issues. `flutter test`: 386 tests pasan.

## T7 — `BuildingBadge`: casilla y nombre, con sus medidas

**Requisitos:** 2.2, 2.3
**Depende de:** ninguno

**Descripción:**

Crear `lib/ui/building_badge.dart` con `BuildingBadge extends StatelessWidget`, presentacional y sin Riverpod, con la interfaz de design.md (`BuildingBadge`): `name`, `checked` y `onToggle` (opcional; `null` = la casilla no hace nada). Sin badge de etapa (requirements.md, Resueltas). Es una fila de alto `size.44`: a la izquierda la zona táctil de la casilla, de 44×44 (`AppShapes.size44`), con la caja visible de 32×32 (`AppShapes.size32`, `radius.8`) a `spacing.6` del borde superior, inferior e izquierdo; el nombre empieza `spacing.8` después del borde derecho de la caja y termina `spacing.16` antes del borde derecho del badge; el ancho del badge se ajusta al nombre (`mainAxisSize: MainAxisSize.min`). El nombre usa `AppTextStyles.of(context).bodyStrong` (14/20/700). Interpretación de las medidas del DS: la zona táctil se extiende 6 a la derecha de la caja, dentro de los 8 de separación, así que el nombre arranca en `x = 46` desde el borde izquierdo del badge.

Transcribir `size.32` a `AppShapes.size32` en `lib/ui/app_colors.dart` (design.md, Resumen; convención de "Tokens en Flutter"), con su test de valor en `test/ui/app_theme_test.dart`; las demás medidas usan tokens existentes (`size44`, `radius8`, `spacing6`, `spacing8`, `spacing16`). Importa `package:material_ui/material_ui.dart` (convención de `lib/ui/`).

Fuera de esta tarea: el ancho máximo de 240, el corte con "…" y el toque en la casilla (T8); colores, sombra, borde y forma de pill (T12). La casilla tildada no se dibuja en esta feature: se prueba solo `checked: false`.

Tests en `test/ui/building_badge_test.dart`, sin `Scaffold`: `MaterialApp(theme: buildAppTheme(textTheme: testTextTheme))` con el badge dentro de un `Center` (sin restricciones ajustadas, para que el badge tome su tamaño propio); el tema es el de `bottom_panel_test.dart`. La casilla y su zona táctil se identifican con `Key`s.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.2 (contenido) — con `name: 'Leer 20 minutos'` y `checked: false`, se ve el texto "Leer 20 minutos"; dentro del badge hay exactamente un `Text` (el nombre) y ningún `Icon`, así que no hay badge de etapa ni check en la casilla. Falla si aparece una etiqueta o un ícono de etapa, o si la casilla vacía dibuja un check.
- 2.2 (orden) — la caja de la casilla está a la izquierda del nombre: su borde derecho (`getTopRight`) tiene `x` menor que el borde izquierdo del nombre (`getTopLeft`). Falla si el orden es otro.
- 2.3 — la caja visible de la casilla mide 32×32 y la zona táctil mide 44×44 (`tester.getSize` sobre sus `Key`s); con un `onToggle` dado, `expectLater(tester, meetsGuideline(iOSTapTargetGuideline))` pasa (mínimo 44×44, como el requisito 2.3 y el DS). Falla si la caja mide 44 o la zona táctil 32.
- Diseño (medidas, design.md `BuildingBadge`) — respecto del borde superior izquierdo del badge: el badge mide 44 de alto; la caja de la casilla empieza en `(6, 6)`; el nombre empieza en `x = 46` (6 + 32 + 8) y está centrado en vertical; el ancho del badge es `46 + ancho del nombre + 16` (se ajusta al nombre). El `Text` del nombre usa un estilo con `fontSize == 14`, `height == 20 / 14` y `fontWeight == FontWeight.w700` (`bodyStrong`). Tolerancia 0,5. Falla si el badge ocupa todo el ancho del padre o si falta alguno de los espacios.
- Diseño (sin regresiones) — `AppShapes.size32 == 32` en `app_theme_test.dart`; los tests previos pasan; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-11 — Tokens: no se transcribe `AppShapes.size32`. Según `context/decisions.md` (2026-12-10) y design.md, los tokens del DS se leen del paquete `ds_tokens` y las copias en `AppShapes` se borraron; `ds_tokens` ya tiene `DsSize.s32`. El badge usa `DsSize.s32`, `DsSize.s44`, `DsRadius.r8`, `DsSpacing.s6`, `DsSpacing.s8` y `DsSpacing.s16`, y no se agrega nada a `lib/ui/`. El test de valor pasa a ser `DsSize.s32 == 32` en `app_theme_test.dart` (en lugar de `AppShapes.size32 == 32`), con el mismo formato que los demás tests de `ds_tokens`.
- 2026-12-11 — Guía de zona táctil: `androidTapTargetGuideline` exige 48×48, por lo que no coincide con la zona de 44×44 del DS y del requisito 2.3. El usuario eligió `iOSTapTargetGuideline` (44×44) y mantener la zona táctil de 44×44; se corrigió el criterio 2.3. Mientras la zona táctil no tenga acción de toque (llega en T8), la guía no encuentra nodos que evaluar y pasa sin medir nada; la medida real de 44×44 la cubre `tester.getSize`.
- 2026-12-11 — Separación casilla–nombre: la zona táctil ya se extiende `DsSize.s44 − DsSpacing.s6 − DsSize.s32 = 6` a la derecha de la caja, así que después de ella se suma solo `DsSpacing.s8 − 6 = 2`, calculado desde los tokens. El nombre queda en `x = 46`.
- 2026-12-11 — Las `Key`s son constantes públicas del componente: `BuildingBadge.checkboxKey` y `BuildingBadge.tapZoneKey`. La caja no tiene color ni borde hasta T12; solo lleva `radius.8`.

**Outcome:**

- Nuevo `lib/ui/building_badge.dart`: `BuildingBadge` (`StatelessWidget`, sin Riverpod) con `name`, `checked` y `onToggle` opcional. Es una fila de alto 44, ajustada al nombre: zona táctil de 44×44 con la caja de 32×32 a 6 del borde superior, inferior e izquierdo, nombre en `bodyStrong` desde `x = 46` y 16 a la derecha. `onToggle` todavía no está conectado (T8).
- Tests nuevos en `test/ui/building_badge_test.dart` (5): contenido, orden, tamaños de la caja y de la zona táctil más `iOSTapTargetGuideline`, medidas y estilo del nombre. En `test/ui/app_theme_test.dart` se agregó 1 test de valor (`DsSize.s32`).
- Rojo: `building_badge_test.dart` no cargaba porque faltaba `building_badge.dart`. Verde: 42 tests en los dos archivos.
- Mutaciones, todas detectadas y revertidas: (a) caja de 44 → fallan 2.3 y medidas; (b) sin la separación de 8 → fallan medidas; (c) badge con el ancho del padre (`MainAxisSize.max`) → fallan medidas; (d) `Icon` agregado → fallan 2.2 contenido y medidas.
- `flutter analyze`: sin issues. `flutter test`: 392 tests, todos pasan.

## T8 — `BuildingBadge`: casilla inerte y ancho máximo 240 con "…"

**Requisitos:** 2.4, 2.5
**Depende de:** T7

**Descripción:**

En `lib/ui/building_badge.dart` (design.md, `BuildingBadge`, Interfaz y Estilo):

- Casilla: la zona táctil de 44×44 de T7 llama a `onToggle` al tocarla si no es `null`; con `onToggle: null` no hace nada y no lanza. El badge no guarda estado propio (sigue siendo `StatelessWidget`): lo que muestra depende solo de `checked`. Que la capa pase `onToggle: null`, y por lo tanto que el hábito guardado no cambie, lo verifica T9.
- Ancho máximo: el badge se ajusta al nombre hasta 240 de ancho total (`decisions.md`, 2026-12-10). El 240 es una constante del componente con nombre (por ejemplo `static const double maxWidth = 240` en `BuildingBadge`), no un token del DS: no va a `AppShapes` ni lleva test en `app_theme_test.dart`. El nombre va en un `Flexible` de la fila, con `maxLines: 1`, `softWrap: false` y `overflow: TextOverflow.ellipsis`, así que con un nombre largo ocupa `240 − 46 − 16 = 178` y se corta con "…"; con un nombre corto el badge sigue ajustado al nombre (medidas de T7).

Tests en `test/ui/building_badge_test.dart`, con el mismo armado de T7 (`MaterialApp` con `buildAppTheme(textTheme: testTextTheme)`, el badge en un `Center` de una pantalla más ancha que 240) y las `Key`s de la casilla y su zona táctil.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.4 (sin `onToggle`) — con `checked: false` y `onToggle: null`, `tester.tap` sobre la zona táctil de la casilla no lanza (`tester.takeException()` es `null`) y, después de un `pump`, se ve lo mismo que antes: el mismo nombre, ningún `Icon` (la casilla no se tilda) y el mismo tamaño y posición de la caja de la casilla y del badge. Falla si la casilla se tilda sola o si tocarla lanza.
- 2.4 (soporte, con `onToggle`) — con un `onToggle` que cuenta llamadas, un toque sobre la zona táctil lo llama exactamente una vez, y un toque en el nombre no lo llama. Falla si la casilla ignora un `onToggle` dado o si todo el badge es la zona táctil.
- 2.5 — con `name: 'WWWWWWWWWWWWWWWWWWWWWWWW'` (24 caracteres anchos, que no entran en 178): el badge mide exactamente 240 de ancho y 44 de alto (tolerancia 0,5); el nombre empieza en `x = 46` y termina en `x = 224` (240 − 16) respecto del borde izquierdo del badge; el `Text` del nombre tiene `maxLines == 1` y `overflow == TextOverflow.ellipsis`; su `RenderParagraph` (`tester.renderObject`) informa `didExceedMaxLines == true` y mide 20 de alto (una línea). Falla si el nombre pasa a dos líneas, si el badge supera 240 o si no hay corte.
- Diseño (sin regresiones) — los tests de T7 pasan sin cambios (con `'Leer 20 minutos'` el badge sigue midiendo `46 + ancho del nombre + 16`, menos de 240); `flutter analyze` sin issues.

**Decision log:**

- 2026-12-11 — Toque: un `GestureDetector` con `behavior: HitTestBehavior.opaque` y `onTap: onToggle` envuelve solo la zona táctil de 44×44 (`BuildingBadge.tapZoneKey`), no todo el badge. Con `onToggle: null` el detector no tiene acción ni nodo de semántica con toque, así que tocar no hace nada.
- 2026-12-11 — Guía de zona táctil: con una acción real, `iOSTapTargetGuideline` ahora mide el nodo de la zona y pasa con 44×44; no hizo falta agrandarla. Se comprobó que mide de verdad: si la acción se pasa a la caja de 32×32, el test 2.3 falla con "Tappable objects should be at least Size(44.0, 44.0)".
- 2026-12-11 — Ancho máximo: `static const double maxWidth = 240` en `BuildingBadge`, aplicado con un `ConstrainedBox(maxWidth)` alrededor de la fila; no es un token del DS ni va a `app_theme_test.dart`. El nombre va en un `Flexible` (ajuste suelto), así que un nombre corto conserva su ancho y uno largo recibe lo que queda (178) y se corta con "…".
- 2026-12-11 — El test 2.5 importa `RenderParagraph` desde `package:flutter/rendering.dart` (`show RenderParagraph`), porque `material_ui` no lo reexporta. En el test 2.4 sin `onToggle` el toque usa `warnIfMissed: false`: sin acción la zona puede no recibir el toque, y lo que se verifica es que no lance ni cambie nada.

**Outcome:**

- `lib/ui/building_badge.dart`: la zona táctil llama a `onToggle` (si no es `null`); constante `BuildingBadge.maxWidth = 240`; el nombre en un `Flexible` con `maxLines: 1`, `softWrap: false` y `overflow: TextOverflow.ellipsis`. Sigue siendo `StatelessWidget`.
- Tests nuevos en `test/ui/building_badge_test.dart` (3): 2.4 sin `onToggle` (no lanza y nada cambia), 2.4 con `onToggle` (la zona lo llama una vez, el nombre no) y 2.5 (nombre largo: badge de 240×44, nombre de `x = 46` a `x = 224`, `maxLines == 1`, `ellipsis`, `didExceedMaxLines == true`, 20 de alto). Los 5 tests de T7 pasan sin cambios.
- Rojo: primero no compilaba (faltaba `BuildingBadge.maxWidth`); con la constante agregada fallaban 2.4 con `onToggle` (0 llamadas en lugar de 1) y 2.5 (ancho 398 en lugar de 240). El test 2.4 sin `onToggle` ya pasaba, como resguardo. Verde: 8 tests en el archivo.
- Mutaciones, todas detectadas y revertidas: (a) ignorar `onToggle` → falla 2.4 con `onToggle`; (b) todo el badge como zona táctil → falla 2.4 con `onToggle` (2 llamadas); (c) sin el ancho máximo → falla 2.5 (398); (d) sin `maxLines`/`softWrap`/`ellipsis` → falla 2.5; extra: acción solo en la caja de 32×32 → falla 2.3 por `iOSTapTargetGuideline`.
- `flutter analyze`: sin issues. `flutter test`: 395 tests, todos pasan.

## T9 — `BuildingBadgeLayer`: badge solo con hábito, con su nombre y la casilla inerte

**Requisitos:** 2.1, 2.2, 2.4 (soporte: la capa pasa `onToggle: null`, así que tocar la casilla no cambia el hábito guardado)
**Depende de:** T7

**Descripción:**

Crear `lib/ui/building_badge_layer.dart` con `BuildingBadgeLayer extends ConsumerWidget` (design.md, `BuildingBadgeLayer`, Comportamiento). Observa `habitStoreProvider` con `ref.watch`. Sin hábito (`null`) devuelve `SizedBox.shrink()`. Con hábito, devuelve un `BuildingBadge` con `name: habit.name`, `checked: false` y `onToggle: null` (la interfaz de T7: sin etapa, ni etiqueta ni ícono; requirements.md, Resueltas). La posición en pantalla y la lectura de `cameraViewProvider` son T10: acá el badge se devuelve sin ubicar. Importa `flutter_riverpod`, `material_ui` y `lib/game/habit/habit_providers.dart` (que no depende de Flame); nada de Flame.

Tests en `test/ui/building_badge_layer_test.dart`, sin montar el juego, con el armado de `pumpPanel` de `bottom_panel_test.dart`: `UncontrolledProviderScope` sobre un `ProviderContainer.test(...)` y `MaterialApp(theme: buildAppTheme(textTheme: testTextTheme))` con la capa en `home`. El hábito guardado se arma con `Habit.create(name: 'Leer 20 minutos', reminder: ReminderTime(21, 0), plot: const Plot(12, 3), seed: 1)` y `initialHabitProvider.overrideWithValue(h)`; el caso de creación usa `FakeHabitRepository` y `habitSeedProvider`, como "6.5 / 6.8: creating the habit removes the form" de `bottom_panel_test.dart`. La zona táctil de la casilla se toca con la `Key` de T7.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 — sin hábito, no hay ningún `BuildingBadge` en el árbol y no hay excepciones.
- 2.2 (hábito guardado) — con el hábito "Leer 20 minutos" (0 días), hay exactamente un `BuildingBadge`, con `name == 'Leer 20 minutos'` y `checked == false`, y se ve el texto "Leer 20 minutos". Falla si el nombre se escribe fijo en vez de salir de `habit.name` (el caso de creación usa otro nombre).
- 2.2 (al crear) — sin hábito al montar, después de `habitStoreProvider.notifier.create(...)` con nombre "Leer" y un `pump`, aparece exactamente un `BuildingBadge` con `name == 'Leer'`. Falla si la capa lee el hábito con `read` en vez de `watch`.
- 2.4 (soporte) — el `BuildingBadge` tiene `onToggle == null`; un `tester.tap` sobre la zona táctil de la casilla no lanza, y después de un `pump` `habitStoreProvider` sigue valiendo el mismo hábito (`same(h)`) y el badge sigue con `checked == false`. Falla si la capa pasa un `onToggle`.
- Diseño (capas) — `building_badge_layer.dart` no importa nada de Flame ni de `lib/game/` salvo `habit_providers.dart` (búsqueda, sin test); los tests previos pasan; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-11 — Rojo en dos pasos: primero el test no compilaba (faltaba `building_badge_layer.dart`); después, con un esqueleto que siempre devuelve `SizedBox.shrink()`, fallaron los tres casos con hábito y 2.1 pasó como resguardo.
- 2026-12-11 — En el test 2.4 el toque usa `warnIfMissed: false`, igual que en T8: con `onToggle: null` la zona táctil no tiene acción y puede no recibir el toque; lo que se verifica es que no lance y que el hábito guardado siga siendo el mismo (`same(h)`).
- 2026-12-11 — `onToggle: null` se escribe explícito en la capa aunque es el valor por defecto, para dejar a la vista que la casilla es inerte en esta feature; `flutter_lints` no lo marca.

**Outcome:**

- Nuevo `lib/ui/building_badge_layer.dart`: `BuildingBadgeLayer` (`ConsumerWidget`) observa `habitStoreProvider` con `ref.watch`; sin hábito devuelve `SizedBox.shrink()` y con hábito un `BuildingBadge(name: habit.name, checked: false, onToggle: null)`, sin ubicar (la posición es T10). Importa solo `flutter_riverpod`, `material_ui`, `habit_providers.dart` y `building_badge.dart` (verificado con búsqueda).
- Tests nuevos en `test/ui/building_badge_layer_test.dart` (4): 2.1 sin hábito, 2.2 con hábito guardado, 2.2 al crear y 2.4 casilla inerte.
- Verde: 4 tests en el archivo.
- Mutaciones, todas detectadas y revertidas: (a) nombre fijo "Leer 20 minutos" → falla 2.2 al crear; (b) `ref.read` en lugar de `ref.watch` → falla 2.2 al crear; (c) `onToggle` que borra el hábito del store → falla 2.4; (d) badge siempre visible, aun sin hábito → fallan 2.1 y 2.2 al crear.
- `flutter analyze`: sin issues. `flutter test`: 399 tests, todos pasan.

## T10 — `BuildingBadgeLayer`: posición sobre la parcela según la cámara

**Requisitos:** 3.2, 3.3, 3.4, 3.5
**Depende de:** T1, T2, T9

**Descripción:**

En `lib/ui/building_badge_layer.dart` (design.md, `BuildingBadgeLayer`, Comportamiento): con hábito, toma la vista de `cameraViewProvider` (T2) con `ref.watch` y el tamaño disponible con un `LayoutBuilder` (centro = `constraints.biggest / 2`), calcula el ancla `worldToScreen(centro de la parcela − (0, 128), vista, centro)` (T1) y ubica el `BuildingBadge` con un `Positioned(left: ancla.x, top: ancla.y)` y `FractionalTranslation(translation: Offset(-0.5, -1))`, así su borde inferior queda en el ancla y centrado en horizontal. Como un `Positioned` tiene que ser hijo directo de un `Stack` y el `LayoutBuilder` corta esa relación, la capa arma su propio `Stack` dentro del `LayoutBuilder` (con el `clipBehavior` por defecto, que recorta lo que queda fuera: design.md, Comportamiento). El centro de la parcela es `tileToWorld(Point(plot.x + 1, plot.y + 1))` (el mismo punto de T5); 128 es la altura máxima del encuadre ("Base y altura" de `context/design-system.md`), como constante con nombre en la capa. Si el ancla queda fuera de pantalla no se corrige nada. Sin hábito sigue devolviendo `SizedBox.shrink()` (T9). Imports nuevos: `lib/game/camera/camera_view_provider.dart`, `lib/game/iso/camera_math.dart` e `lib/game/iso/iso_projection.dart`, todos Dart puro o Riverpod, sin Flame.

Tests en `test/ui/building_badge_layer_test.dart`, grupo nuevo, con el armado de T9 (`UncontrolledProviderScope`, `MaterialApp` con la capa en `home`, que llena la pantalla) y la pantalla fijada a 400×800 con `devicePixelRatio = 1` (como `pumpCityApp`; centro `(200, 400)`), con el hábito en `Plot(6, 7)` (centro de mundo `(-32, 240)`, ancla `(-32, 112)`) y `cameraViewProvider` cambiado con `container.read(cameraViewProvider.notifier).set(...)` seguido de un `pump`. El centro inferior del badge se mide promediando `tester.getBottomLeft` y `tester.getBottomRight` del `BuildingBadge`.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.2 — con la vista inicial (`(0, 256)`, zoom 1), el centro inferior del badge está en `(168, 256)` (tolerancia 0,5). Falla si se ancla al centro de la parcela sin elevar 128 (daría `(168, 384)`), a la esquina de la parcela sin el `+ 1` (daría `(168, 224)`), al borde superior del badge o a su esquina izquierda.
- 3.3 — después de `set` con zoom 2 y el mismo centro, el centro inferior pasa a `(136, 112)`; después de `set` con centro `(-32, 112)` y zoom 1, pasa a `(200, 400)`. Falla si la capa lee el provider con `read` (no se reconstruye) o si divide por el zoom.
- 3.4 — el tamaño del badge (`tester.getSize`) es el mismo con zoom 0,5, 1 y 2,5. Falla si el badge se escala con el zoom.
- 3.5 — con la vista de centro `(1000, 1000)` y zoom 1 (ancla `(-832, -488)`), no hay excepciones, el badge sigue en el árbol (`findsOneWidget`) y su centro inferior está en `(-832, -488)`, fuera de `0..400 × 0..800`. Falla si la capa fija el badge a los bordes o lo quita del árbol.
- Diseño (capas) — `building_badge_layer.dart` no importa Flame ni nada de `lib/game/` salvo `habit_providers.dart`, `camera_view_provider.dart`, `camera_math.dart` e `iso_projection.dart` (búsqueda, sin test).
- Diseño (sin regresiones) — los tests de T9 pasan sin cambios (con la vista inicial y la pantalla de prueba por defecto de 800×600, el badge de `Plot(12, 3)` queda con su centro inferior en `(688, 188)`, dentro de la pantalla, así que el toque sobre la casilla de T9 sigue llegando); `flutter analyze` sin issues.

**Decision log:**

- 2026-12-11 — Centro de la parcela: se calcula con `MapConfig.plotSize / 2` (no con `+ 1` literal), igual que `BuildingComponent._center` de T5, para que el ancla del badge y el del edificio salgan del mismo cálculo. Eso suma un import que la lista de la descripción no nombra: `lib/game/map_config.dart` (Dart puro, sin Flame).
- 2026-12-11 — La altura máxima del encuadre es `BuildingBadgeLayer.buildingFrameHeight = 128` (constante pública con nombre en la capa). El ancla de mundo (centro de la parcela − 128) se calcula fuera del `LayoutBuilder`; dentro solo se pasa a pantalla con `worldToScreen` y el centro `constraints.biggest / 2`.
- 2026-12-11 — Test 3.4: `tester.getSize` mide el tamaño de layout y no ve transformaciones de pintado; con la mutación `Transform.scale(scale: view.zoom)` el test original (solo `getSize`) pasaba. Se agregó al mismo test la comparación del tamaño en pantalla (`getBottomRight − getTopLeft`, que sí pasan por las transformaciones) contra el de layout, para los tres zooms.
- 2026-12-11 — Rojo: con el badge sin ubicar de T9 fallaron 3.2, 3.3 y 3.5; 3.4 pasó como resguardo (el badge sin ubicar no se escala).
- 2026-12-11 — Capas: los imports de `building_badge_layer.dart` son `dart:math`, `flutter_riverpod`, `material_ui`, `camera_view_provider.dart`, `habit_providers.dart`, `camera_math.dart`, `iso_projection.dart`, `map_config.dart` y `building_badge.dart`; nada de Flame (verificado con búsqueda).

**Outcome:**

- `lib/ui/building_badge_layer.dart`: con hábito, la capa observa `cameraViewProvider` con `ref.watch`, calcula el ancla `worldToScreen(centro de la parcela − (0, 128), vista, constraints.biggest / 2)` dentro de un `LayoutBuilder` y ubica el `BuildingBadge` en un `Stack` propio (recorte por defecto) con `Positioned(left: ancla.x, top: ancla.y)` y `FractionalTranslation(Offset(-0.5, -1))`. Sin corrección fuera de pantalla. Sin hábito sigue devolviendo `SizedBox.shrink()`.
- Tests nuevos en `test/ui/building_badge_layer_test.dart`, grupo `position over the plot` (4), pantalla de 400×800 con `devicePixelRatio` 1 y hábito en `Plot(6, 7)`: 3.2 vista inicial `(168, 256)`; 3.3 zoom 2 `(136, 112)` y centro `(-32, 112)` `(200, 400)`; 3.4 mismo tamaño (layout y en pantalla) con zoom 0,5, 1 y 2,5; 3.5 centro `(1000, 1000)`: sin excepciones, en el árbol y en `(-832, -488)`. Los 4 tests de T9 pasan sin cambios.
- Mutaciones, todas detectadas y revertidas: (a) sin elevar 128 → fallan 3.2, 3.3 y 3.5; (b) esquina de la parcela sin el `+ 1` → fallan 3.2, 3.3 y 3.5; (c) `ref.read` en lugar de `ref.watch` → fallan 3.3 y 3.5; dividir por el zoom → falla 3.3; (d) ancla en la esquina superior izquierda (sin `FractionalTranslation`) → fallan 3.2, 3.3 y 3.5; (e) badge escalado con `Transform.scale(view.zoom)` → fallan 3.3 y 3.4 (3.4 recién con el tamaño en pantalla); ancla recortada a la pantalla → falla 3.5.
- `flutter analyze`: sin issues. `flutter test`: 403 tests, todos pasan.

## T11 — `CityApp`: capa del badge entre el juego y `BottomPanel`

**Requisitos:** 1.1, 1.2, 1.3, 2.1, 2.2, 3.3, 4.2 (soporte: al reabrir, edificio y badge salen del hábito guardado)
**Depende de:** T3, T6, T10

**Descripción:**

En `lib/ui/city_app.dart`, agregar `const Positioned.fill(child: BuildingBadgeLayer())` al `Stack` de `home`, entre `RiverpodAwareGameWidget` y el `Align` de `BottomPanel` (design.md, Arquitectura e Interfaz: el formulario y la tarjeta quedan encima del badge), e importar `building_badge_layer.dart`. Actualizar el comentario de la clase (el badge flota sobre la escena, debajo del panel). Es el cableado y la prueba de punta a punta: la capa ya resuelve contenido (T9) y posición (T10); esta tarea no cambia `BuildingBadge` ni `BuildingBadgeLayer`.

Cubre el riesgo de design.md (Manejo de errores): al arrancar con un hábito guardado, `_apply` en `onLoad` publica en `cameraViewProvider` mientras la capa lo observa; si Riverpod lanza por modificar un provider durante un build, se aplica el diferido de T3 (`Future.microtask`) y se anota en el Decision log. La capa no absorbe los toques del mapa fuera del badge: el `Stack` de la capa no tiene fondo, así que un toque que no cae sobre el badge sigue hacia el juego.

Tests en `test/ui/city_app_test.dart`, grupo nuevo `building badge`, con `pumpCityApp` (pantalla 400×800, `devicePixelRatio = 1`, centro `(200, 400)`) y `containerOf`. El caso de creación usa `habitRepositoryProvider.overrideWithValue(FakeHabitRepository())` y el flujo real con toques, como `openForm` del grupo `habit form`: tocar `(129.6, 352)` (elige `Plot(4, 7)`), "Construir acá", `enterText` con "Leer" en el primer `TextField`, `ensureVisible` y tocar "Empezar obra", y dos `pump`. El caso de arranque usa `initialHabitProvider.overrideWithValue(savedHabit)` con el hábito "Leer" en `Plot(12, 3)` armado con `Habit.create` (como el grupo `habit form`). El centro inferior del badge se mide promediando `tester.getBottomLeft` y `tester.getBottomRight` del `BuildingBadge`. Con la cámara centrada en la parcela y zoom 1, el ancla (centro de la parcela − 128 de mundo) cae en `(200, 400 − 128) = (200, 272)` de pantalla, para cualquier parcela (`centeredOnPlot` nunca recorta el centro de una parcela).

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 / 2.1 — sin hábito, después de cargar, no hay ningún `BuildingBadge` en el árbol y el mundo no tiene ningún `BuildingComponent`; la tarjeta de bienvenida se sigue viendo.
- 1.2 / 2.2 — después del flujo completo, el mundo tiene exactamente un `BuildingComponent` con `plot == Plot(4, 7)` y `stage == BuildingStage.plotMarked`; hay exactamente un `BuildingBadge` con `name == 'Leer'` y `checked == false`, se ve el texto "Leer" dentro del badge, no se ve "Parcela marcada" en ningún lado y no hay ningún `Icon` dentro del badge (sin badge de etapa); su centro inferior está en `(200, 272)` (tolerancia 0,5). Falla si la capa no está en el `Stack` o si el badge no toma la vista que publica `centerOnPlot` (con la vista inicial quedaría en `(104, 224)`).
- 1.3 / 4.2 (soporte) — con el hábito guardado, la app arranca sin excepciones (`tester.takeException()` es `null`), el mundo tiene exactamente un `BuildingComponent` en `Plot(12, 3)` en estado 0 y el centro inferior del único `BuildingBadge` (`name == 'Leer'`) está en `(200, 272)` (tolerancia 0,5). Falla si `onLoad` no publica la vista en el provider (con la vista inicial el badge quedaría en `(488, 288)`, fuera de la pantalla) o si publicar durante el arranque lanza.
- 3.3 — con el hábito creado (flujo de 1.2), un `tester.dragFrom(Offset(200, 500), Offset(-100, 0))` (lejos del badge, que ocupa `y` de 228 a 272, y sin panel abierto) seguido de un `pump` mueve el `viewfinder`, y el centro inferior del badge se desplaza exactamente lo mismo que la parcela en pantalla: `nuevo − anterior == (centro anterior del viewfinder − centro nuevo) × zoom` (tolerancia 0,5), con un desplazamiento distinto de cero. Falla si la capa absorbe el arrastre (la cámara no se mueve) o si el badge no se reconstruye con la vista nueva.
- Diseño (orden) — en el `Stack` más cercano por encima de `RiverpodAwareGameWidget` (`find.ancestor(...).first`), los hijos son, en este orden, el juego, un `Positioned` cuyo hijo es `BuildingBadgeLayer` y el `Align` de `BottomPanel`. Falla si el badge queda encima del panel o debajo del juego.
- Diseño (sin regresiones) — los tests previos de `city_app_test.dart` pasan sin cambios (en particular "a scene tap goes through while the plot card is shown" y "8.1 / 8.2", que tocan la escena con la capa ya montada); `flutter analyze` sin issues.

**Decision log:**

- 2026-12-11 — No hizo falta el diferido con `Future.microtask`: al arrancar con el hábito guardado, la publicación de `onLoad` en `cameraViewProvider` mientras la capa lo observa no lanza (`tester.takeException()` es `null`), igual que en T3. `CityGame` no cambia; todas las publicaciones siguen siendo sincrónicas.
- 2026-12-11 — Rojo: antes de agregar la capa fallaron 4 de los 5 tests nuevos (1.2 / 2.2, 1.3 / 4.2, 3.3 y orden). 1.1 / 2.1 pasó como resguardo: sin capa tampoco hay badge.
- 2026-12-11 — La mutación de fondo opaco se aplicó de forma temporal dentro de `BuildingBadgeLayer` (no en `CityApp`), para que no la detecte el test de orden y se vea qué test atrapa la absorción de toques. Con fondo solo cuando hay hábito, la detecta 3.3; los tests previos de toque con hábito ("6.5 / 6.6 / 6.8" y "8.1 / 8.2") esperan que el toque no cambie nada, así que no la distinguen. Con fondo también sin hábito, fallan además "a scene tap goes through while the plot card is shown" y "1.1: confirming the plot opens the form", entre otros.

**Outcome:**

- `lib/ui/city_app.dart`: `const Positioned.fill(child: BuildingBadgeLayer())` entre `RiverpodAwareGameWidget` y el `Align` de `BottomPanel`, import de `building_badge_layer.dart` y comentario de la clase actualizado (el badge flota sobre la escena, debajo del panel, sin fondo). `BuildingBadge`, `BuildingBadgeLayer` y `CityGame` no cambian.
- Tests nuevos en `test/ui/city_app_test.dart`, grupo `building badge` (5): 1.1 / 2.1 sin hábito; 1.2 / 2.2 flujo completo con toques en `Plot(4, 7)` (edificio en estado 0, badge "Leer" sin marcar, sin "Parcela marcada" ni `Icon`, centro inferior `(200, 272)`); 1.3 / 4.2 arranque con hábito guardado en `Plot(12, 3)` (sin excepciones, edificio y badge en `(200, 272)`); 3.3 arrastre desde `(200, 500)` que mueve el `viewfinder` y el badge lo mismo que la parcela; orden de los hijos del `Stack`. Los tests previos pasan sin cambios.
- Mutaciones, todas detectadas y revertidas: (a) capa encima de `BottomPanel` → falla el test de orden; (b) sin capa → fallan 1.2 / 2.2, 1.3 / 4.2, 3.3 y orden; (c) fondo opaco en la capa con hábito → falla 3.3; con fondo también sin hábito → fallan además los toques de escena previos.
- `flutter analyze`: sin issues. `flutter test`: 408 tests, todos pasan.

## T12 — Estilo de `BuildingBadge`: pill, sombra, casilla vacía y color del nombre

**Requisitos:** 2.6
**Depende de:** T8

**Descripción:**

Aplicar en `lib/ui/building_badge.dart` el estilo visual de "Badge del edificio" y de "Casilla de cumplido" (solo vacía) de `context/design-system.md`. Las medidas, el estilo de texto (`bodyStrong`, 14/20/700) y el ancho máximo ya los fijaron T7 y T8; esta tarea agrega solo colores, forma y sombra, sin cambiar el layout. Sin badge de etapa (requirements.md, Resueltas; `decisions.md`, 2026-12-10).

- Pill: el contenedor del badge (el que mide 44 de alto y hasta 240 de ancho) lleva un `BoxDecoration` con `color: AppColors.surfaceOverlay`, `borderRadius: BorderRadius.circular(AppShapes.radiusFull)` y `boxShadow: AppShapes.shadowMd`, sin borde.
- Casilla vacía: la caja visible de 32×32 de T7 lleva un `BoxDecoration` con `color: AppColors.bgDefault`, `border: Border.all(color: AppColors.checkboxBorder, width: AppShapes.borderWidth2)` (`neutral.600`, ver "Fuera del DS") y `borderRadius: BorderRadius.circular(AppShapes.radius8)`. El borde va dentro de la decoración, así que la caja sigue midiendo 32×32. La casilla tildada (`success.default` + check) queda para la feature de la casilla.
- Nombre: `AppTextStyles.of(context).bodyStrong.copyWith(color: AppColors.textDefault)` (solo cambia el color, como pide `AppTextStyles`; nunca la negrita con `copyWith`).

Token nuevo (convención de "Tokens en Flutter"): `AppShapes.shadowMd` en `lib/ui/app_colors.dart`, junto a `shadowXl` y con el mismo formato, que transcribe `shadow.md` del DS: `BoxShadow(color: Color(0x1A181A1C), offset: Offset(0, 4), blurRadius: 8, spreadRadius: -2)` y `BoxShadow(color: Color(0x0F181A1C), offset: Offset(0, 2), blurRadius: 4, spreadRadius: -2)` (10 % y 6 % de `#181A1C`, redondeados como en `shadowXl`). Los demás tokens ya existen (`surfaceOverlay`, `bgDefault`, `checkboxBorder`, `textDefault`, `radiusFull`, `radius8`, `borderWidth2`). Nada de `AppTextStyles` cambia.

Tests en `test/ui/building_badge_test.dart`, grupo nuevo `style`, con el armado de T7 (`MaterialApp(theme: buildAppTheme(textTheme: testTextTheme))`, badge en un `Center`, `name: 'Leer 20 minutos'`, `checked: false`). La pill se identifica con una `Key` nueva en su contenedor y la casilla con la `Key` de la caja de T7; en cada una el test lee el `BoxDecoration` del primer `DecoratedBox` descendiente (`find.descendant(of: find.byKey(...), matching: find.byType(DecoratedBox), matchRoot: true).first`). El valor de `shadowMd` se prueba en `test/ui/app_theme_test.dart`, como el de `shadowXl`.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.6 (pill) — la decoración del contenedor del badge tiene `color == AppColors.surfaceOverlay`, `borderRadius == BorderRadius.circular(AppShapes.radiusFull)`, `boxShadow == AppShapes.shadowMd` y `border == null`. Falla si el badge no tiene fondo, si es rectangular o si usa otra sombra (por ejemplo `shadowXl`).
- 2.6 (casilla vacía) — la decoración de la caja de la casilla tiene `color == AppColors.bgDefault`, `border == Border.all(color: AppColors.checkboxBorder, width: 2)` y `borderRadius == BorderRadius.circular(8)`; la caja sigue midiendo 32×32. Falla si el borde usa `border.strong` u otro color, o si cambia el tamaño de la caja.
- 2.6 (nombre) — el `Text` del nombre tiene `style.color == AppColors.textDefault`, y conserva `fontSize == 14`, `height == 20 / 14` y `fontWeight == FontWeight.w700`. Falla si el nombre hereda otro color del tema o si se cambia el estilo de T7.
- 2.6 (token) — en `app_theme_test.dart`, `AppShapes.shadowMd` vale exactamente las dos `BoxShadow` de arriba. Falla si el offset, el blur, el spread o la opacidad no son los de `shadow.md`.
- Diseño (sin regresiones) — los tests de `building_badge_test.dart` de T7 y T8 (medidas, ancho máximo, toques) y los de T9–T11 pasan sin cambios; `flutter analyze` sin issues.

**Decision log:**

- 2026-12-11 — Los tokens se leen de `ds_tokens` (`context.ds`, `DsShadow.md`, `DsRadius`, `DsBorderWidth`) en lugar de `AppColors`/`AppShapes` (`context/decisions.md`, 2026-12-10); la pill lleva la `Key` `BuildingBadge.pillKey`. El test de valor de `DsShadow.md` está en `app_theme_test.dart`.

**Outcome:**

Hecha. Pill `surface.overlay` con `shadow.md`, casilla vacía con borde `checkboxBorder` de 2 px y `radius.8`, nombre en `text.default`. Commiteada junto con el padding de la corrección de T13 (mismas líneas de `building_badge.dart`).

## T13 — Verificación manual en el A55

**Requisitos:** 1.4, 2.6, 3.3, 4.1, 4.2
**Depende de:** T1–T12

**Descripción:**

Tarea sin test automático (design.md, Estrategia de testing, Manual en el A55). Cubre lo que los tests no pueden medir en el dispositivo real: el parecido del dibujo con el lienzo, el estilo del badge, el seguimiento del mapa con gestos reales, los fps y la persistencia entre aperturas reales. Los pasos los hace el usuario; quien ejecuta la tarea los guía de a uno y anota la respuesta.

1. **Arranque limpio (`flutter run` en el Samsung A55).** Si ya hay un hábito guardado de pruebas anteriores, borrar los datos de la app (Ajustes → Aplicaciones → Ciudad de Hábitos → Almacenamiento → Borrar datos). Ver la bienvenida, sin edificio ni badge.
2. **Crear.** Tocar una parcela válida cerca de árboles → "Construir acá" → escribir un nombre largo (24 caracteres) → "Empezar obra". Aparece el edificio en estado 0 sobre la parcela y el badge debajo de ella, con solo la casilla vacía a la izquierda y el nombre cortado con "…" en una línea: sin badge de etapa, sin "Parcela marcada" y sin bandera en el badge (las banderas están solo en las estacas del dibujo).
3. **Dibujo.** Acercar al máximo y comparar el estado 0 con la etapa "Parcela marcada" de `sources/screenshots/Etapas de obra@2x.png`: pasto con franjas, plataforma de 2 px, 4 estacas con banderines, cinta naranja y crema, cartel de obra. Los árboles que quedan delante de la parcela la tapan y los de atrás quedan detrás.
4. **Badge.** Comparar el badge con "Badge del edificio" de `context/design-system.md`: pill `surface.overlay` con `shadow.md`, casilla vacía de 32×32 con borde y esquinas de `radius.8`, nombre 14/20/700 en `text.default`, alto 56 y ancho máximo 240. Confirmar que no hay badge de etapa. Tocar la casilla: no pasa nada (ni cambia el badge ni el edificio).
5. **Seguir al mapa.** Arrastrar, pellizcar para acercar y alejar: el badge acompaña a la parcela sin retraso visible, con el mismo tamaño en pantalla; al sacar la parcela de la pantalla, el badge sale con ella.
6. **Fps.** Con `showPerfOverlay = true` en `lib/ui/city_app.dart` (sin commitear) y `flutter run --profile`, arrastrar y hacer zoom unos segundos con el edificio y el badge visibles. Volver `showPerfOverlay` a `false`.
7. **Reabrir.** Cerrar la app del todo (quitarla de recientes) y abrirla desde el ícono: la escena arranca centrada en la parcela, con el mismo edificio y el mismo badge.
8. **Cierre.** `flutter analyze && flutter test`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.4 — en el paso 3, el usuario confirma que el dibujo tiene todos los elementos del estado 0 y se parece al lienzo en proporciones y colores.
- 2.6 — en el paso 4, el usuario confirma que el badge respeta el "Badge del edificio" del DS (solo casilla y nombre, sin badge de etapa).
- 3.3 — en el paso 2 (la cámara se centra en la parcela al crear el hábito) y en el paso 5 (arrastre y pellizco), el badge queda sobre la parcela sin retraso visible.
- 4.1 — en el paso 6, las barras del overlay de rendimiento se mantienen en verde (60 fps) mientras se arrastra y se hace zoom.
- 4.2 — en el paso 7, se ven el mismo edificio en estado 0 y el mismo badge, sin errores al arrancar.
- Diseño (limpieza) — `showPerfOverlay` queda en `false` y el test "ships with the performance overlay off" pasa.

**Decision log:**

- 2026-12-11 — Corrección de la revisión en el A55 (decisión del usuario; `context/decisions.md`, 2026-12-11): el badge tapaba la obra y se veía apretado. (1) Posición: el badge pasa debajo de la parcela; su borde superior, centrado en horizontal, queda 8 px de pantalla debajo de la esquina sur, `worldToScreen(tileToWorld(Point(plot.x + plotSize, plot.y + plotSize)), vista, centro) + (0, 8)` con `FractionalTranslation(Offset(-0.5, 0))`; se borra `BuildingBadgeLayer.buildingFrameHeight`. (2) Medidas: alto `DsSize.s56`; la zona táctil pasa a 56×56 (sigue cumpliendo el mínimo de 44×44) con la caja de 32×32 a `DsSpacing.s12` del borde superior, inferior e izquierdo; la zona ya se extiende `56 − 12 − 32 = 12` a la derecha de la caja, que es toda la separación de `DsSpacing.s12`, así que después de ella se suma `12 − 12 = 0`; el nombre arranca en `x = 56` y termina `DsSpacing.s20` antes del borde derecho (con un nombre largo, de `x = 56` a `x = 220`). Se actualizaron los tests de medidas y 2.3 de `building_badge_test.dart` y los de posición (3.2, 3.3, 3.5) de `building_badge_layer_test.dart`.

**Outcome:**

Hecha el 2026-12-11. La primera revisión en el A55 llevó el badge debajo de la parcela y le dio más aire (ver Decision log). Con la corrección, el usuario confirmó que todo se ve bien en el dispositivo. `flutter analyze` sin issues y 411 tests en verde.
