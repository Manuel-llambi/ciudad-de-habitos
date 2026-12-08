# Tareas — Selección de parcela y validez

**Estado:** Aprobado (2026-12-08)
**Fecha:** 2026-12-08
**Requisitos:** ./requirements.md
**Diseño:** ./design.md

## Resumen de tareas

Cada tarea es un ciclo TDD (test que falla → implementación → test que pasa). Verificación de cada tarea: `flutter analyze && flutter test`. Los tests viven en `test/`, espejando `lib/` (`test/game/plot/`, `test/game/`, `test/ui/`). `lib/game/plot/plot_placement.dart` es Dart puro (solo `dart:math`, `lib/domain/plot.dart` y `lib/game/map_config.dart`). `lib/game/plot/plot_selection.dart` depende de Riverpod, sin Flame ni widgets. Los widgets importan `package:material_ui/material_ui.dart`, no `package:flutter/material.dart` (convención vigente en `lib/ui/city_app.dart`). `lib/ui/` no importa componentes de `lib/game/` salvo `plot_selection.dart` y el `CityGame` que ya monta `city_app.dart` (design.md, Arquitectura). `flutter_riverpod ^3.5.0` y `flame_riverpod ^5.5.5` ya están en `pubspec.yaml`; la única dependencia nueva es `google_fonts` (T8). Las constantes nuevas se declaran en la tarea que primero las usa. `context/design-system.md` y `context/decisions.md` ya tienen los componentes y tokens nuevos (commit `6678044`): no hay tarea para eso.

| ID | Tarea | Requisitos | Estado |
|----|-------|------------|--------|
| T1 | `plotAt`: parcela centrada en la esquina de tile más cercana | 2.1, 2.2 | [x] Hecho |
| T2 | `MapConfig.plotSize`, `isPlotValid` y `plot_clearing.dart` con la constante compartida | 3.1, 3.2, 3.3, 3.4, 3.5 | [x] Hecho |
| T3 | `PlotSelectionState` y `PlotSelection`: transiciones del `Notifier` | 2.4, 3.4, 4.5, 5.1, 5.2, 5.3 | [x] Hecho |
| T4 | Migración a `flame_riverpod` sin cambio de comportamiento: `RiverpodGameMixin`, `ProviderScope` y `RiverpodAwareGameWidget` | — (cableado) | [x] Hecho |
| T5 | `CityGame` con `TapDetector`: toque → `select` (verifica el riesgo de gestos) | 2.3, 2.4, 2.5 | [x] Hecho |
| T6 | `GhostPlotComponent`: visibilidad, parcela, validez, rombo y prioridad según el estado | 2.4, 3.1, 3.2, 3.4, 3.6, 4.5, 5.1, 5.4 | [x] Hecho |
| T7 | `SceneColors.plotValid`/`plotInvalid` y dibujo del fantasma | 3.1, 3.2, 5.1 | [x] Hecho |
| T8 | `AppColors`, `AppShapes`, `buildAppTheme`, `google_fonts` y permiso `INTERNET` | 1.1, 4.3, 4.4 (soporte) | [x] Hecho |
| T9 | `PlotCard`: contenido y estilo de la tarjeta por estado | 1.1, 1.2, 1.4, 4.1, 4.2, 4.3, 4.4 | [x] Hecho |
| T10 | `PlotCard`: acciones y estilo de los botones | 1.3, 4.3, 4.4, 4.5, 5.1, 5.2 | [x] Hecho |
| T11 | `CityApp`: tema y `PlotCard` sobre la escena, flujo completo | 1.1, 1.2, 5.1, 5.3 | [x] Hecho |
| T12 | Verificación manual en el A55 | 2.3, 2.5 | [x] Hecho |
| T13 | `buildAppTheme`: roles tipográficos `titleMedium`, `bodyMedium` y `labelLarge` con un `GoogleFonts.nunito` por peso | 1.1, 4.3, 4.4 (soporte) | [x] Hecho |
| T14 | `PlotCard`: `Material` transparente alrededor de la tarjeta, y textos y botones con los roles del tema cambiando solo el color | 1.1, 4.3, 4.4 (guarda: 1.2, 2.4) | [x] Hecho |

### Cobertura de requisitos

| Criterio | Tarea |
|----------|-------|
| 1.1 | T9 (tarjeta con `NoPlot`), T11 (al abrir la app), T13 (rol `titleMedium` 17/800 con el archivo de Nunito de ese peso), T14 (título sin subrayado de respaldo, con el rol del tema y solo el color propio) |
| 1.2 | T9 (de `NoPlot` a `ChoosingPlot` con `ref.watch`), T11 (después de un toque real), T14 (guarda: la tarjeta no se traga los toques) |
| 1.3 | T10 |
| 1.4 | T9 |
| 2.1, 2.2 | T1 |
| 2.3 | T5 (automático, con posición y zoom de cámara fijados), T12 (bajo el dedo en el A55) |
| 2.4 | T3 (regla), T5 (dos toques en la escena), T6 (el fantasma se mueve), T14 (guarda: segundo toque con la tarjeta de parcela montada) |
| 2.5 | T5 (toque, arrastre y pellizco en `testWidgets`), T12 (en el A55) |
| 3.1, 3.2 | T2 (regla), T6 (validez del fantasma), T7 (colores e ícono) |
| 3.3 | T2 |
| 3.4 | T2 (regla de validez), T3 (`select` acepta la parcela inválida), T6 (el fantasma se muestra, inválido) |
| 3.5 | T2 |
| 3.6 | T6 |
| 4.1, 4.2 | T9 |
| 4.3, 4.4 | T9 (ícono, círculo, textos y habilitado), T10 (estilo del botón), T13 (roles `titleMedium` 17/800, `bodyMedium` 14/600 y `labelLarge` 15/800, un archivo de Nunito por peso), T14 (título, texto y etiquetas de los botones con el rol del tema y solo el color propio; sin subrayado de respaldo) |
| 4.5 | T3 (regla), T6 (el fantasma se oculta), T10 (botón "Cancelar") |
| 5.1 | T3 (regla), T6 (fantasma visible y válido), T7 (dibujo verde), T10 (botón), T11 (flujo completo) |
| 5.2 | T3 (regla), T10 (botón deshabilitado) |
| 5.3 | T3 (regla), T11 (toque real después de confirmar) |
| 5.4 | T6 (test de guarda) |

## T1 — `plotAt`: parcela centrada en la esquina de tile más cercana

**Requisitos:** 2.1, 2.2
**Depende de:** ninguno

**Descripción:**

Crear `lib/game/plot/plot_placement.dart` con `Plot plotAt(Point<double> tile) => Plot(tile.x.round() - 1, tile.y.round() - 1)` (design.md, Ubicación y validez). Dart puro: solo `dart:math` y `lib/domain/plot.dart`. Tests en `test/game/plot/plot_placement_test.dart`, grupo `plotAt`.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 — `plotAt(Point(5.4, 7.6)) == Plot(4, 7)`. Toques cerca de cada esquina del tile (5, 7): `(5.1, 7.1)` → `Plot(4, 6)`, `(5.9, 7.1)` → `Plot(5, 6)`, `(5.1, 7.9)` → `Plot(4, 7)`, `(5.9, 7.9)` → `Plot(5, 7)`. Falla si se usa `floor()` (daría el tile y no la esquina) o si falta el `− 1`.
- 2.2 — `plotAt(Point(5.5, 3.0)) == Plot(5, 2)` (el ejemplo de 2.2) y `plotAt(Point(4.5, 2.5)) == Plot(4, 2)`: en la mitad de camino `round()` se aleja del cero, en ambos ejes. El segundo caso falla con redondeo al par (daría `Plot(3, 1)`); el caso negativo de abajo falla con `(x + 0.5).floor()`.
- Diseño (coordenadas negativas) — `plotAt(Point(-0.5, -0.4)) == Plot(-2, -1)` y `plotAt(Point(-3, 20)) == Plot(-4, 19)`: la parcela existe aunque caiga fuera del mapa (3.4 se cierra en T2).

**Decision log:**

- 2026-12-08 — Se verificó con cuatro mutaciones (`floor()` en lugar de `round()`, sin el `− 1`, `(x + 0.5).floor()` y redondeo al par): las cuatro hacen fallar al menos un test; se restauró — **Justificación:** confirmar que el test fija la esquina, el `− 1` y la regla de redondeo.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/plot/plot_placement_test.dart` (4 tests: ejemplo de 2.1, cuatro esquinas del tile, mitad de camino, coordenadas negativas y fuera del mapa)
- **Notas:** ninguna.

## T2 — `MapConfig.plotSize`, `isPlotValid` y `plot_clearing.dart` con la constante compartida

**Requisitos:** 3.1, 3.2, 3.3, 3.4, 3.5
**Depende de:** T1

**Descripción:**

Rojo: grupo `isPlotValid` en `test/game/plot/plot_placement_test.dart` (no compila: no existen `isPlotValid` ni `MapConfig.plotSize`). Verde: agregar `static const int plotSize = 2;` a `MapConfig` (design.md, MapConfig) y a `plot_placement.dart` `bool isPlotValid(Plot plot)`: `plot.x >= 0 && plot.y >= 0 && plot.x + MapConfig.plotSize <= MapConfig.size && plot.y + MapConfig.plotSize <= MapConfig.size` (design.md, Ubicación y validez); recibe solo la `Plot`, no mira los elementos del terreno. `plot_placement.dart` suma el import de `lib/game/map_config.dart`. Refactor: en `lib/game/scatter/plot_clearing.dart`, borrar el `const double _plotSide = 2` y usar `MapConfig.plotSize` en `touchesPlot`. Como es `int`, `plot.x + MapConfig.plotSize` da `int` y `double.clamp(double, int)` devuelve `num`, con lo que `Point` queda `Point<num>` y `distanceTo` no compila: el límite superior se escribe `(plot.x + MapConfig.plotSize).toDouble()` (igual en `y`). El refactor no tiene test nuevo: lo cubren los tests existentes de `test/game/scatter/plot_clearing_test.dart`, que deben seguir pasando sin cambios.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.1 / 3.3 — `isPlotValid` es verdadero para `Plot(0, 0)`, `Plot(14, 0)`, `Plot(0, 14)`, `Plot(14, 14)` y `Plot(7, 7)`. Falla con `<` en vez de `<=` en el límite superior.
- 3.2 — `isPlotValid` es falso para `Plot(-1, 5)`, `Plot(15, 5)`, `Plot(5, -1)` y `Plot(5, 15)`. Falla si se usa `x <= size` en vez de `x + plotSize <= size`.
- 3.4 — `isPlotValid(plotAt(Point(-3, 20)))` es falso (toque sobre el fondo: la parcela existe y es inválida).
- 3.5 — el test primero comprueba que sobre `Plot(12, 3)` hay elementos (`scatterDecor(MapConfig.terrainSeed).any((d) => touchesPlot(d, const Plot(12, 3)))` es verdadero, la misma parcela que usa `plot_clearing_test.dart`) y después que `isPlotValid(const Plot(12, 3))` es verdadero.
- Diseño (una sola fuente) — un test comprueba `MapConfig.plotSize == 2`; `plot_clearing.dart` ya no declara `_plotSide` (se comprueba con una búsqueda en `lib/`, sin test); los tests de `plot_clearing_test.dart` pasan sin cambios y `flutter analyze` no reporta nada.

**Decision log:**

- 2026-12-08 — Se verificó con tres mutaciones (`<` en vez de `<=` en el límite superior, `x <= size` sin sumar `plotSize`, sin el chequeo `y >= 0`): las tres hacen fallar al menos un test; se restauró — **Justificación:** confirmar que los bordes de la regla están fijados.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/plot/plot_placement_test.dart`, grupo `isPlotValid` (5 tests: `plotSize`, parcelas dentro incluidas las esquinas, un tile afuera por cada borde, toque sobre el fondo, elementos sobre la parcela). `plot_clearing_test.dart` pasa sin cambios.
- **Notas:** `_plotSide` ya no existe en `lib/`.

## T3 — `PlotSelectionState` y `PlotSelection`: transiciones del `Notifier`

**Requisitos:** 2.4, 3.4, 4.5, 5.1, 5.2, 5.3
**Depende de:** T2

**Descripción:**

Crear `lib/game/plot/plot_selection.dart` según design.md (Selección): `sealed class PlotSelectionState` con `NoPlot`, `ChoosingPlot(plot)` (con `bool get isValid => isPlotValid(plot)`, nunca guardado aparte) y `ConfirmedPlot(plot)`, con `==` y `hashCode` por valor en los tres; `class PlotSelection extends Notifier<PlotSelectionState>` con `build() => const NoPlot()`, `select(Plot)`, `cancel()` y `confirm()`; y `final plotSelectionProvider = NotifierProvider<PlotSelection, PlotSelectionState>(PlotSelection.new)`. Importa `package:flutter_riverpod/flutter_riverpod.dart` (no hay dependencia directa de `riverpod`, así que importarlo dispararía `depend_on_referenced_packages`), `lib/domain/plot.dart` y `plot_placement.dart` (por `isPlotValid`); nada de Flame ni de widgets. Las reglas viven solo acá (design.md, Decisiones): `select` mira el estado pero no la validez, `confirm` mira las dos cosas. Tests en `test/game/plot/plot_selection_test.dart`, con un `ProviderContainer.test()` por test (Riverpod 3.5.0: se descarta solo al final del test) y las acciones vía `container.read(plotSelectionProvider.notifier)`. El `Notifier` no tiene setter público: `ConfirmedPlot` se alcanza en los tests con `select(Plot(4, 7))` seguido de `confirm()`.

**Criterios de aceptación (trazados desde requirements.md):**

- Diseño (estado inicial) — `container.read(plotSelectionProvider) == const NoPlot()`.
- 2.4 — `select(Plot(4, 7))` desde `NoPlot` da `ChoosingPlot(Plot(4, 7))`; un segundo `select(Plot(10, 2))` da `ChoosingPlot(Plot(10, 2))`.
- 3.4 (regla) — `select(Plot(-4, 19))` (el toque sobre el fondo de T1/T2) desde `NoPlot` da `ChoosingPlot(Plot(-4, 19))` con `isValid` falso, y un `select(Plot(15, 5))` desde una `ChoosingPlot` válida la mueve a `ChoosingPlot(Plot(15, 5))`. Falla si `select` descarta las parcelas inválidas.
- 4.5 — desde `ChoosingPlot(Plot(4, 7))` y desde `ChoosingPlot(Plot(15, 5))`, `cancel()` da `NoPlot`; `cancel()` desde `NoPlot` deja `NoPlot`.
- 5.1 — desde `ChoosingPlot(Plot(4, 7))` (válida), `confirm()` da `ConfirmedPlot(Plot(4, 7))`.
- 5.2 — desde `ChoosingPlot(Plot(15, 5))` (inválida), `confirm()` deja `ChoosingPlot(Plot(15, 5))`; `confirm()` desde `NoPlot` deja `NoPlot`. Falla si `confirm` no mira la validez.
- 5.3 — desde `ConfirmedPlot(Plot(4, 7))`, `select(Plot(10, 2))`, `select(Plot(-4, 19))`, `cancel()` y `confirm()` dejan `ConfirmedPlot(Plot(4, 7))`. Falla si `select` o `cancel` no miran el estado.
- Diseño (igualdad e invariante) — `ChoosingPlot(Plot(1, 1)) == ChoosingPlot(Plot(1, 1))` con el mismo `hashCode`, distinto de `ChoosingPlot(Plot(1, 2))` y de `ConfirmedPlot(Plot(1, 1))`; `const NoPlot() == NoPlot()`; `ChoosingPlot(Plot(15, 5)).isValid` es falso y `ChoosingPlot(Plot(4, 7)).isValid` verdadero.
- Diseño (capas) — `plot_selection.dart` no importa `package:flame` ni `package:flutter/` (se comprueba con una búsqueda, sin test); `flutter analyze` no reporta nada.

**Decision log:**

- 2026-12-08 — El test de igualdad crea las instancias en tiempo de ejecución (helper `p(x, y)` y `NoPlot()` sin `const`) — **Justificación:** dos `const` iguales son el mismo objeto y el test pasaría aunque no hubiera `==`.
- 2026-12-08 — Se verificó con cuatro mutaciones (`confirm` sin mirar la validez, `select` sin mirar el estado, `cancel` sin mirar el estado, `==` de `ChoosingPlot` sin comparar la parcela): las cuatro hacen fallar al menos un test; se restauró — **Justificación:** confirmar que cada regla del `Notifier` está fijada.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/plot/plot_selection_test.dart` (11 tests: estado inicial, `select` con parcela válida e inválida, `cancel`, `confirm`, bloqueo después de confirmar, igualdad y validez derivada).
- **Notas:** `plot_selection.dart` solo importa `flutter_riverpod`, `domain/plot.dart` y `plot_placement.dart`.

## T4 — Migración a `flame_riverpod` sin cambio de comportamiento: `RiverpodGameMixin`, `ProviderScope` y `RiverpodAwareGameWidget`

**Requisitos:** ninguno directo (cableado del diseño: el puente escena–estado que usan T5, T6 y T11)
**Depende de:** T3

**Descripción:**

Verifica el riesgo de `flame_riverpod` de design.md (Riesgos) antes de sumar comportamiento a la escena. Con `RiverpodGameMixin`, montar el juego en un `GameWidget` común rompe: en `flame_riverpod` 5.5.5, `RiverpodGameMixin.onMount` hace `widgetKey!.currentState!.forceBuild()`, y `widgetKey` solo lo asigna `RiverpodAwareGameWidgetState.initState`. Por eso la migración del juego, de la app y de los helpers de test va junta, y sin cambiar ningún gesto.

Rojo: en `test/game/city_game_test.dart`, un test nuevo que llama a `containerOf(tester).read(plotSelectionProvider.notifier).select(const Plot(4, 7))` y espera `game.ref.read(plotSelectionProvider) == const ChoosingPlot(Plot(4, 7))` (no compila: `CityGame` no tiene `ref` ni existe `containerOf`); en `test/ui/city_app_test.dart`, `CityApp` envuelto en `ProviderScope` y la búsqueda de `RiverpodAwareGameWidget<CityGame>` (`find.byType` compara el tipo exacto, así que `GameWidget<CityGame>` deja de servir).

Verde:

- `lib/game/city_game.dart`: `CityGame extends FlameGame with ScaleDetector, ScrollDetector, RiverpodGameMixin`. `onLoad` llama primero a `await super.onLoad()`: `RiverpodGameMixin.onLoad` es `@mustCallSuper` y asigna `ref.game = this`; sin esa llamada `flutter analyze` reporta `must_call_super` y `ref.read` falla porque `ref.game` queda nulo. No se agrega `TapDetector` (es T5).
- `lib/main.dart`: `runApp(const ProviderScope(child: CityApp()))`.
- `lib/ui/city_app.dart`: `home: RiverpodAwareGameWidget(key: _gameKey, game: _game)`, con una `GlobalKey<RiverpodAwareGameWidgetState<CityGame>>` creada una sola vez en el `State`, como el juego. El `Stack` con `PlotCard`, el tema y `textTheme` son T11.
- `test/game/city_game_test.dart`: `pumpCityGame` monta `ProviderScope(child: RiverpodAwareGameWidget(key: GlobalKey<RiverpodAwareGameWidgetState<CityGame>>(), game: game))`, y se agrega `ProviderContainer containerOf(WidgetTester tester) => ProviderScope.containerOf(tester.element(find.byType(RiverpodAwareGameWidget<CityGame>)))`. La firma de `pumpCityGame` no cambia.

Lo que se aprenda de `flame_riverpod` en `testWidgets` (si hacen falta más `pump` después de `game.loaded` por el `forceBuild` de `onMount`, cómo leer el contenedor) se anota en el Decision log, porque T5 y T6 lo reutilizan.

**Criterios de aceptación (trazados desde requirements.md):**

- Diseño (puente) — el juego y el árbol de widgets comparten el contenedor: después de `select(Plot(4, 7))` vía `containerOf(tester)`, `game.ref.read(plotSelectionProvider)` da `ChoosingPlot(Plot(4, 7))`. Falla si falta `super.onLoad()` o si `pumpCityGame` no monta `RiverpodAwareGameWidget` dentro de un `ProviderScope`.
- Diseño (cableado) — `city_app_test.dart` encuentra `RiverpodAwareGameWidget<CityGame>` dentro de un `ProviderScope` y ocupa toda la pantalla; el test del performance overlay sigue pasando.
- Diseño (sin regresiones) — los 18 tests previos de `city_game_test.dart` (cámara, elementos, `clearPlot`, suelo, arrastre, pellizco, rueda) pasan sin cambios en sus cuerpos; `flutter analyze` no reporta nada.

**Decision log:**

- 2026-12-08 — `pumpCityGame` no necesita más `pump`: con `RiverpodAwareGameWidget` alcanzan los mismos `runAsync(() => game.loaded)` y dos `pump` de antes — **Justificación:** el `forceBuild()` de `onMount` es un `setState` que se resuelve en esos `pump`; T5 y T6 pueden reutilizar el helper tal cual.
- 2026-12-08 — El contenedor se lee con `ProviderScope.containerOf(tester.element(find.byType(RiverpodAwareGameWidget<CityGame>)))` (helper `containerOf`), y desde la escena con `game.ref.read(...)` — **Justificación:** es el mismo `ProviderContainer` que usa `RiverpodAwareGameWidgetState` (`ProviderScope.containerOf(context)`), verificado en el código de `flame_riverpod` 5.5.5.
- 2026-12-08 — Se verificó con una mutación (quitar `await super.onLoad()`): `flutter analyze` reporta `must_call_super` y el test del puente falla; se restauró — **Justificación:** confirmar que el test fija la llamada a `super.onLoad()`.
- 2026-12-08 — En `city_game_test.dart` se quitó `import 'dart:ui'`: con el nuevo `import 'package:flutter/widgets.dart'` (para `GlobalKey`) pasó a ser `unnecessary_import` — **Justificación:** dejar `flutter analyze` sin issues; no cambia ningún cuerpo de test.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/city_game_test.dart`, test nuevo `shares the provider container with the widget tree` (19 tests en el archivo; los 18 previos pasan sin cambios en sus cuerpos). `test/ui/city_app_test.dart`: `CityApp` dentro de `ProviderScope` y búsqueda de `RiverpodAwareGameWidget<CityGame>` (2 tests). Total: 163 tests, `flutter analyze` sin issues.
- **Notas:** `main.dart` monta `ProviderScope(child: CityApp())`; `CityApp` crea el juego y la `GlobalKey<RiverpodAwareGameWidgetState<CityGame>>` una sola vez en su `State`. Sin cambios en gestos ni `TapDetector` (T5).

## T5 — `CityGame` con `TapDetector`: toque → `select` (verifica el riesgo de gestos)

**Requisitos:** 2.3, 2.4, 2.5
**Depende de:** T4

**Descripción:**

Verifica el riesgo de `TapDetector` junto a `ScaleDetector` de design.md (Riesgos). `CityGame` pasa a `with ScaleDetector, ScrollDetector, TapDetector, RiverpodGameMixin` y suma `onTapUp(TapUpInfo info)`: `screenToWorld(_toPoint(info.eventPosition.widget), _currentView, _screenCenter)` → `worldToTile` → `plotAt` → `ref.read(plotSelectionProvider.notifier).select(plot)`, sin mirar el estado (design.md, CityGame). `city_game.dart` suma los imports de `plot/plot_placement.dart` y `plot/plot_selection.dart`.

Rojo: grupo `tap` en `test/game/city_game_test.dart`, con `pumpCityGame` y `containerOf` de T4 y gestos reales de `WidgetTester` (`tapAt`, `dragFrom`, `TestGesture`), seguidos de `pump`. Los tests de 2.3 y 2.4 fallan porque `CityGame` no tiene `onTapUp` (el estado queda en `NoPlot`). Los tests previos de arrastre y pellizco llaman a los handlers directamente, así que estos son los primeros que pasan por el gesture arena. Cada caso de 2.3 es un `testWidgets` aparte que arranca en `NoPlot`: si un toque no llegara, el estado no podría quedar igual al de un toque anterior y pasar por casualidad.

`TapDetector` está marcado `@Deprecated('Use TapCallbacks instead')` en Flame 1.38.2 (`lib/src/gestures/detectors.dart`; `ScaleDetector` y `ScrollDetector` no lo están, y `TapUpInfo` tampoco), así que `flutter analyze` reporta `deprecated_member_use` en el `with` y falla. Se mantiene `TapDetector` como pide design.md (CityGame), con un `// ignore: deprecated_member_use` en la línea anterior a la que contiene `TapDetector` y la razón en el Decision log. No se pasa a `TapCallbacks`: design.md de map-camera (Riesgos) ya descartó mezclar detectores del `Game` con callbacks de componentes, y cambiarlo sería cambiar el diseño.

Si Flame no reparte bien el gesto entre `TapDetector` y `ScaleDetector` (un toque mueve la cámara o un arrastre dispara `onTapUp`), se aplica el plan B de design.md: detectar el toque dentro de `ScaleDetector` (un dedo, gesto corto, poco movimiento) y anotarlo en el Decision log. Con el plan B, `TapDetector` y el `ignore` no se agregan.

Puntos de prueba, precalculados por el planner con la pantalla de `pumpCityGame` (400 × 800, centro (200, 400)), `pantalla = (200, 400) + (mundo − centro de cámara) · zoom` y `tileToWorld(x, y) = ((x − y) · 32, (x + y) · 16)`. El tile (5,4; 7,6) es el mundo (−70,4; 208):

| Cámara (centro, zoom) | Pantalla del tile (5,4; 7,6) | Ese punto con la cámara inicial ((0, 256), zoom 1) daría |
|---|---|---|
| (0, 256), 1 (inicial) | (129,6; 352) | — |
| (0, 256), 2 | (59,2; 304) | tile (2,8; 7,2) → `Plot(2, 6)` |
| (64, 256), 1 | (65,6; 352) | tile (4,4; 8,6) → `Plot(3, 8)` |

El centro de la pantalla con la cámara inicial es el mundo (0, 256), tile (8, 8), que da `Plot(7, 7)`. Ningún punto cae a mitad de camino entre esquinas, así que el error de coma flotante no cambia el redondeo.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.3 (posición y zoom) — tres `testWidgets`, cada uno desde `NoPlot`, con `tester.tapAt` y un `pump`: con la cámara inicial, `tapAt(Offset(129.6, 352))` deja `ChoosingPlot(Plot(4, 7))` en `containerOf(tester)`; con `camera.viewfinder.zoom = 2`, `tapAt(Offset(59.2, 304))` da `ChoosingPlot(Plot(4, 7))` (falla si se ignora el zoom: daría `Plot(2, 6)`); con `camera.viewfinder.position = Vector2(64, 256)`, `tapAt(Offset(65.6, 352))` da `ChoosingPlot(Plot(4, 7))` (falla si se usa un centro fijo en vez de la posición de la cámara: daría `Plot(3, 8)`).
- 2.4 — después de `tapAt(Offset(129.6, 352))` (`ChoosingPlot(Plot(4, 7))`), `tapAt(Offset(200, 400))` da `ChoosingPlot(Plot(7, 7))`.
- 2.5 (toque) — un `tapAt(Offset(129.6, 352))` no cambia `camera.viewfinder.position` (`(0, 256)`) ni `zoom` (1).
- 2.5 (arrastre) — con `NoPlot`, `tester.dragFrom(const Offset(200, 400), const Offset(-100, 0))` mueve la cámara (la posición deja de ser `(0, 256)`) y deja `NoPlot`; con `ChoosingPlot(Plot(4, 7))` (puesto con `containerOf(tester).read(plotSelectionProvider.notifier).select(const Plot(4, 7))`), el mismo arrastre mueve la cámara y la selección sigue siendo `ChoosingPlot(Plot(4, 7))`. Falla si el arrastre dispara `onTapUp` (quedaría la parcela del punto donde se suelta el dedo).
- 2.5 (pellizco) — con `ChoosingPlot(Plot(4, 7))`, dos `TestGesture` que empiezan en (150, 400) y (250, 400) y se separan hasta (100, 400) y (300, 400) cambian el zoom (deja de ser 1) y no cambian la selección. Si el pellizco con dos `TestGesture` resulta frágil en `testWidgets`, se deja documentado en el Decision log y se cubre en T12.
- Diseño (sin regresiones) — los tests previos de `city_game_test.dart` y `city_app_test.dart` siguen pasando; `flutter analyze` no reporta nada (con el `ignore` de `deprecated_member_use` como única excepción, justificada en el Decision log).

**Decision log:**

- 2026-12-08 — Se usa `TapDetector` junto a `ScaleDetector` (sin plan B) — **Justificación:** con gestos reales de `WidgetTester` el toque llega a `onTapUp` y no mueve la cámara, y el arrastre y el pellizco mueven la cámara sin disparar `onTapUp`; Flame reparte bien el gesto en el gesture arena.
- 2026-12-08 — `TapDetector` se importa con `import 'package:flame/input.dart' show TapDetector;` y lleva `// ignore: deprecated_member_use` en el import y en el `with` — **Justificación:** en Flame 1.38.2 `package:flame/events.dart` no exporta `TapDetector` (solo `input.dart`), y está `@Deprecated('Use TapCallbacks instead')`; se mantiene porque design.md (CityGame, Riesgos) pide `TapDetector` y el diseño de map-camera descartó mezclar detectores del `Game` con callbacks de componentes.
- 2026-12-08 — El pellizco se prueba con dos `TestGesture` reales (pointers 1 y 2, cinco pasos de 10 px hacia afuera) — **Justificación:** resultó estable en `testWidgets`; no hizo falta dejarlo para T12.
- 2026-12-08 — Mutación 1: `onTapUp` con la cámara fija (`CameraView(center: Point(0, 256), zoom: 1)`) en vez de `_currentView` — **Justificación:** probar el test; fallaron "takes the zoom into account" (dio `Plot(2, 6)`) y "takes the camera position into account" (dio `Plot(3, 8)`), exactamente los valores precalculados. Se revirtió.
- 2026-12-08 — Mutación 2: `onScaleStart` también llama a `select` con el punto inicial — **Justificación:** probar que los tests de 2.5 detectan un arrastre o pellizco que selecciona; fallaron los dos de arrastre y el de pellizco (dieron `Plot(7, 7)`). Se revirtió.

**Outcome:**

- **Estado:** Hecho.
- **Tests:** grupo `tap` en `test/game/city_game_test.dart` (8 tests: tres de 2.3, uno de 2.4, toque/arrastre ×2/pellizco de 2.5). Rojo: los 4 de 2.3/2.4 fallaban con `NoPlot` porque `CityGame` no tenía `onTapUp`; los 4 de 2.5 pasaban desde el inicio como guardas. `flutter analyze` sin issues; `flutter test` 171 tests pasando (163 + 8).
- **Notas:** `onTapUp` convierte pantalla → mundo → tile → `plotAt` y llama a `select` sin mirar el estado. TapDetector + ScaleDetector funcionó; no se aplicó el plan B.

## T6 — `GhostPlotComponent`: visibilidad, parcela, validez, rombo y prioridad según el estado

**Requisitos:** 2.4, 3.1, 3.2, 3.4, 3.6, 4.5, 5.1, 5.4
**Depende de:** T4

**Descripción:**

Crear `lib/game/plot/ghost_plot_component.dart` con `const int ghostPriority = 1000000` y `class GhostPlotComponent extends PositionComponent with HasVisibility, RiverpodComponentMixin` (design.md, GhostPlotComponent): el constructor pasa `priority: ghostPriority` y deja `isVisible = false`; la posición queda en (0, 0), así que `outline` y `render` trabajan en coordenadas de mundo. En `onMount` registra con `addToGameWidgetBuild` un callback con `ref.listen(plotSelectionProvider, ...)` y recién después llama a `super.onMount()`: en `flame_riverpod` 5.5.5, `RiverpodComponentMixin.onMount` copia `_onBuildCallbacks` al juego dentro de su propio `onMount` y fuerza un rebuild del `RiverpodAwareGameWidget`; un callback agregado después no se copia nunca y el fantasma no se entera de ningún cambio. El listener aplica `NoPlot` → oculto; `ChoosingPlot` → visible, `plot` e `isValid` del estado; `ConfirmedPlot` → visible, `plot`, `isValid = true`. Expone `@visibleForTesting` `plot` (`Plot?`), `isValid` y `outline` (`Path`, el rombo que une `tileToWorld` de (x, y), (x + `MapConfig.plotSize`, y), (x + `plotSize`, y + `plotSize`) y (x, y + `plotSize`), con las coordenadas pasadas a `double` porque `tileToWorld` recibe `Point<double>`). `render` queda vacío: el dibujo es T7. `CityGame.onLoad` agrega un `GhostPlotComponent` al `world` y `city_game.dart` suma el import de `plot/ghost_plot_component.dart`.

`WidgetRef.listen` de `flame_riverpod` no tiene `fireImmediately`: el listener existe recién desde el rebuild que sigue al montaje, y un cambio anterior se pierde. Con el estado inicial `NoPlot` y el fantasma oculto de entrada no hace falta leer el estado al montar; en los tests, los dos `pump` que `pumpCityGame` ya hace después de `game.loaded` (uno monta el componente, el otro hace el rebuild) tienen que alcanzar, y si no alcanzan se anota en el Decision log junto con lo aprendido en T4.

Rojo: `test/game/plot/ghost_plot_component_test.dart` (no compila: no existe `GhostPlotComponent`), con `pumpCityGame` y `containerOf` de T4 (si conviene compartirlos, se mueven a un helper de test y se anota); el estado se cambia con `containerOf(tester).read(plotSelectionProvider.notifier)` seguido de `pump`, y el fantasma se toma de `game.world.children.whereType<GhostPlotComponent>().single`. Los puntos de `outline` se prueban con `outline.contains(Offset(p.x, p.y))`, con `p = tileToWorld(const Point(...))`.

**Criterios de aceptación (trazados desde requirements.md):**

- Diseño (montaje) — después de `pumpCityGame`, `game.world.children.whereType<GhostPlotComponent>()` tiene exactamente uno, montado y oculto (`isVisible` falso, `NoPlot`).
- 3.1 — tras `select(Plot(4, 7))`, el fantasma es visible, `plot == Plot(4, 7)` e `isValid` es verdadero; `outline` contiene `tileToWorld(Point(5, 8))` (centro de la parcela) y no contiene `tileToWorld(Point(3.8, 8))` ni `tileToWorld(Point(5, 9.2))` (fuera del 2×2). Falla si el callback se registra después de `super.onMount()` (el fantasma sigue oculto) o si el rombo usa un lado de 1 tile.
- 2.4 — tras `select(Plot(4, 7))` y `select(Plot(10, 2))`, `plot == Plot(10, 2)` y `outline` contiene `tileToWorld(Point(11, 3))` y ya no `tileToWorld(Point(5, 8))`: el fantasma se mueve con la selección.
- 3.2 / 3.4 — tras `select(Plot(-4, 19))` (toque sobre el fondo), el fantasma es visible, `plot == Plot(-4, 19)` e `isValid` es falso; después, `select(Plot(4, 7))` lo vuelve válido. Falla si el fantasma se oculta para parcelas inválidas o si `isValid` no se actualiza.
- 4.5 — desde `ChoosingPlot(Plot(4, 7))` y desde `ChoosingPlot(Plot(-4, 19))`, `cancel()` deja el fantasma oculto.
- 5.1 — tras `select(Plot(4, 7))` y `confirm()`, el fantasma sigue visible, con `plot == Plot(4, 7)` e `isValid` verdadero. Falla si `ConfirmedPlot` oculta el fantasma.
- 3.6 — `ghost.priority == ghostPriority` y es mayor que la `priority` de cada `DecorComponent` del `world` y que la del `GroundLayer`.
- 5.4 — con `select(Plot(12, 3))` y `confirm()`, siguen los 45 `DecorComponent` del `world` (sobre `Plot(12, 3)` hay elementos, ver T2). Es un test de guarda: no guía la implementación (pasaría sin el fantasma, porque hoy nada retira árboles) y falla si alguien conecta `confirm` con `clearPlot`.
- Diseño (sin regresiones) — los tests previos de `city_game_test.dart` (incluido `hasLength(45)` sobre los `DecorComponent`) y de `city_app_test.dart` siguen pasando (el fantasma, con la `priority` más alta, queda último en `world.children`, así que `children.first` sigue siendo el `GroundLayer`); `flutter analyze` no reporta nada.

**Decision log:**

- 2026-12-08 — `pumpCityGame` y `containerOf` se mueven de `test/game/city_game_test.dart` a `test/game/city_game_harness.dart`, que importan los dos tests — **Justificación:** importar un archivo de test con `main` desde otro funciona pero es confuso; con el helper compartido `city_game_test.dart` pierde los imports de `flame_riverpod` y `flutter_riverpod`, que ya no usa.
- 2026-12-08 — Alcanzan los dos `pump` de `pumpCityGame` después de `game.loaded`, y un `pump` después de cada cambio de estado — **Justificación:** el callback de `addToGameWidgetBuild` registrado antes de `super.onMount()` se copia al juego, el `forceBuild()` del montaje hace que `ref.listen` exista, y cada cambio de estado llega al listener en el siguiente `pump`; no hizo falta leer el estado al montar (no hay `fireImmediately`).
- 2026-12-08 — El test de 3.1 suma `outline` contiene `tileToWorld(Point(5.5, 8.5))` — **Justificación:** la mutación del rombo de 1 tile pasaba con los puntos del plan, porque (5, 8) es un vértice del rombo de 1 tile y `Path.contains` lo cuenta como adentro; (5,5; 8,5) está dentro del 2×2 y fuera del rombo de 1 tile.
- 2026-12-08 — Mutación 1: `addToGameWidgetBuild` después de `super.onMount()` — **Justificación:** probar el test; fallaron 6 de 9 (el fantasma siguió oculto y con `plot` nulo); pasaron solo los que no dependen del listener (montaje, prioridad, guarda de 5.4). Se revirtió.
- 2026-12-08 — Mutación 2: rombo de 1 tile (`const s = 1`) — **Justificación:** probar el test; con los puntos del plan pasaba todo (ver decisión anterior); con el punto (5,5; 8,5) falla "shows a valid plot as a 2x2 diamond". Se revirtió.
- 2026-12-08 — Mutación 3: `ConfirmedPlot` oculta el fantasma — **Justificación:** probar el test de 5.1; falló solo "stays visible and valid once confirmed". Se revirtió.

**Outcome:**

- **Estado:** Hecho.
- **Tests:** `test/game/plot/ghost_plot_component_test.dart` (9 tests: montaje, 3.1, 2.4, 3.2/3.4, 4.5 ×2, 5.1, 3.6, guarda de 5.4). Rojo: no compilaba porque no existían `GhostPlotComponent` ni `ghostPriority`. `flutter analyze` sin issues; `flutter test` 180 tests pasando (171 + 9).
- **Notas:** `GhostPlotComponent` con `HasVisibility` y `RiverpodComponentMixin`, `priority: ghostPriority`, oculto de entrada; el listener aplica `NoPlot` → oculto, `ChoosingPlot` → visible con `plot` e `isValid`, `ConfirmedPlot` → visible y válido. `render` vacío (el dibujo es T7). `CityGame.onLoad` lo agrega al `world` después de los `DecorComponent`. Desvíos: helper de test compartido y un punto extra en el test de 3.1 (ver Decision log).

## T7 — `SceneColors.plotValid`/`plotInvalid` y dibujo del fantasma

**Requisitos:** 3.1, 3.2, 5.1
**Depende de:** T6

**Descripción:**

Agregar a `lib/game/terrain/scene_colors.dart` `plotValid` (`#2A7F47`) y `plotInvalid` (`#D6452F`) (design.md, GhostPlotComponent, Colores; `cream` ya existe). `plotInvalid` repite el valor de `SceneColors.coral` (flores) a propósito: es un token con otro uso (design-system.md, Parcela fantasma).

`GhostPlotComponent.render` (vacío desde T6) dibuja en coordenadas de mundo, con `c = isValid ? SceneColors.plotValid : SceneColors.plotInvalid` y `centro = tileToWorld(Point(x + 1.0, y + 1.0))` (el centro del 2×2), en este orden (design.md, Dibujo; `sources/screenshots/Parcela válida@2x.png` y `Parcela inválida@2x.png`):

1. `drawPath(outline, …)` relleno con `c.withValues(alpha: 0.35)`.
2. `drawPath(outline, …)` con trazo de 2 px de `c`.
3. `drawCircle(centro, 12, …)` relleno de `c` opaco (24 px de diámetro).
4. El ícono en `cream`, trazo de 3 px y `StrokeCap.round`, con dos `drawLine` dentro del círculo: check (dos segmentos que comparten el vértice de abajo) si es válida, cruz (las dos diagonales, que se cortan en `centro`) si no. Se dibuja con `drawLine` y no con un `Path` porque `Offset` compara por valor y `Path` no, así que la forma del ícono se puede probar.

Si `plot` es nulo (nunca hubo selección), `render` no dibuja nada. Ocultar el fantasma no es tarea de `render`: `HasVisibility` corta en `renderTree` (probado en T6). Los tamaños están en píxeles de mundo, como la base de 128×64 de design-system.md, así que escalan con el zoom. La fidelidad visual se revisa en T12.

Rojo: grupo `render` en `test/game/plot/ghost_plot_component_test.dart` (no compila: no existen `SceneColors.plotValid` ni `plotInvalid`). El fantasma no tiene setters: se lleva al estado con `pumpCityGame`, `containerOf(tester).read(plotSelectionProvider.notifier).select(...)` y `pump`, como en T6, y después se llama a `ghost.render(canvas)` directo. `canvas` es un `RecordingCanvas implements Canvas` local del test, con la misma técnica de `noSuchMethod` que el `SpyCanvas` de `test/game/terrain/decor_painters_test.dart`, pero que guarda cada llamada (`memberName` y argumentos posicionales) en orden y no solo los `Paint`; `decor_painters_test.dart` no se toca. Si `render` usa `save`/`restore`, el `RecordingCanvas` sobreescribe `save` devolviendo `0` (el `noSuchMethod` devuelve `null` y un `int` no nulo lanzaría). Colores comparados con `toARGB32()`; el color del relleno translúcido se compara con `withValues(alpha: 1)`. Parcelas: `Plot(4, 7)` (válida, centro `(-96, 208)`) y `Plot(-4, 19)` (inválida, centro `(-736, 272)`).

**Criterios de aceptación (trazados desde requirements.md):**

- 3.1 — con `ChoosingPlot(Plot(4, 7))`, las llamadas son, en orden: `drawPath` con `Paint` de relleno color `plotValid` y opacidad `closeTo(0.35, 0.01)`; `drawPath` con `Paint` `stroke` de `plotValid` y `strokeWidth` 2; `drawCircle` con centro `Offset(-96, 208)`, radio 12 y relleno opaco de `plotValid`; y después solo `drawLine` con `Paint` `stroke` `cream`, `strokeWidth` 3 y `StrokeCap.round`. Ningún `Paint` usa `plotInvalid`. Falla si el ícono se dibuja antes que el círculo (quedaría tapado) o si el círculo no está en el centro del 2×2.
- 3.1 (check) — los dos `drawLine` `cream` comparten un extremo (el vértice del check) y todos sus extremos quedan a menos de 12 de `Offset(-96, 208)`.
- 3.2 — con `ChoosingPlot(Plot(-4, 19))`, la misma secuencia con `plotInvalid` y el círculo en `Offset(-736, 272)`; ningún `Paint` usa `plotValid`. Falla con los colores invertidos.
- 3.2 (cruz) — los dos `drawLine` `cream` tienen su punto medio en `Offset(-736, 272)` (`closeTo` 0,01 en cada eje), no comparten extremos y todos sus extremos quedan a menos de 12 del centro. Falla si la parcela inválida dibuja el check.
- 5.1 — con `select(Plot(4, 7))` y `confirm()`, la secuencia es la de 3.1 (`plotValid` y check).
- Diseño (sin parcela) — con `NoPlot` desde el arranque (`plot` nulo), `render` no registra ninguna llamada.
- Diseño (tokens) — `SceneColors.plotValid == Color(0xFF2A7F47)` y `SceneColors.plotInvalid == Color(0xFFD6452F)`; `render` sobre un `Canvas(PictureRecorder())`, con parcela válida e inválida, no lanza. Los tests previos de `ghost_plot_component_test.dart` (T6) siguen pasando; `flutter analyze` no reporta nada.

**Decision log:**

- 2026-12-08 — Geometría del ícono, en píxeles de mundo desde el centro: check de (−5, 0) a (−1,5; 3,5) y de ahí a (5,5; −4); cruz con las diagonales de (±4,5; ±4,5) — **Justificación:** el plan no fijaba los puntos; quedan dentro del círculo de radio 12 con margen para el trazo de 3 px y se parecen a `Parcela válida@2x.png`. La fidelidad se revisa en T12.
- 2026-12-08 — El centro se calcula con `tileToWorld(Point(x + plotSize / 2, y + plotSize / 2))` en vez de `x + 1.0` — **Justificación:** da el mismo punto y sale de la misma constante que el rombo.
- 2026-12-08 — `RecordingCanvas` no sobreescribe `save`, y los tests filtran las llamadas que reciben un `Paint` para comprobar la secuencia — **Justificación:** `render` no usa `save`/`restore`; el test de "sin parcela" sí mira todas las llamadas sin filtrar.
- 2026-12-08 — Mutación 1: check y cruz intercambiados (`if (!_isValid)`) — **Justificación:** probar el test del ícono; fallaron los tres tests de dibujo (válida, inválida, confirmada). Se revirtió.
- 2026-12-08 — Mutación 2: relleno sin alpha 0,35 — **Justificación:** probar la opacidad; fallaron los tres tests de dibujo. Se revirtió.
- 2026-12-08 — Mutación 3: colores invertidos y Mutación 4: círculo en la esquina (x, y) en vez del centro del 2×2 — **Justificación:** probar los criterios "falla con los colores invertidos" y "falla si el círculo no está en el centro"; en los dos casos fallaron los tres tests de dibujo. Se revirtieron.

**Outcome:**

- **Estado:** Hecho.
- **Tests:** grupo `render` en `test/game/plot/ghost_plot_component_test.dart` (6 tests: tokens, sin parcela, válida con check, inválida con cruz, confirmada con check, `Canvas` real sin lanzar). Rojo: primero no compilaba (no existían `SceneColors.plotValid` ni `plotInvalid`); con los tokens agregados y `render` vacío, los tres tests de dibujo fallaban con 0 llamadas (se esperaban al menos 5). `flutter analyze` sin issues; `flutter test` 186 tests pasando (180 + 6).
- **Notas:** `render` dibuja relleno al 35 %, borde de 2 px, círculo de radio 12 y el ícono `cream` con dos `drawLine` (trazo 3 px, `StrokeCap.round`); no dibuja nada con `plot` nulo. El test de `Canvas(PictureRecorder())` va aparte del de tokens.

## T8 — `AppColors`, `AppShapes`, `buildAppTheme`, `google_fonts` y permiso `INTERNET`

**Requisitos:** 1.1, 4.3, 4.4 (soporte: colores, forma y tipografía de la tarjeta)
**Depende de:** ninguno

**Descripción:**

Setup de la interfaz (design.md, AppColors y tema). Hoy `lib/ui/` solo tiene `city_app.dart`, no hay `ThemeData` en el proyecto y `google_fonts` no está en `pubspec.yaml`.

Rojo: `test/ui/app_theme_test.dart` (no compila: no existen `AppColors`, `AppShapes` ni `buildAppTheme`).

Verde:

- `flutter pub add google_fonts` (necesita red en la máquina de desarrollo, no en los tests).
- `lib/ui/app_colors.dart`: `abstract final class AppColors` con los 9 tokens del Núcleo de la interfaz (`orange` `#FF8A2B`, `ink` `#2B2520`, `inkSoft` `#6B5E50`, `peach` `#FFE3C7`, `cream` `#FFF8EE`, `green` `#2A7F47`, `coral` `#D6452F`, `checkboxBorder` `#9C8A72`, `progressTrack` `#F5E6D2`; `context/design-system.md`, Colores) y `abstract final class AppShapes` con `static const double radiusButton = 14`, `radiusCard = 22` y `touchTarget = 44` (solo los que usa esta feature; design.md).
- `lib/ui/app_theme.dart` (importa `package:material_ui/material_ui.dart`, convención de `city_app.dart`, y `package:google_fonts/google_fonts.dart`): `ThemeData buildAppTheme({TextTheme? textTheme})` con `colorScheme: ColorScheme.light(primary: orange, onPrimary: ink, secondary: peach, onSecondary: ink, surface: cream, onSurface: ink, error: coral)` (design-system.md, Tokens; `ColorScheme.light` y no el constructor base porque este exige `onError`, que design-system.md no define: queda el valor por defecto) y `textTheme: textTheme ?? GoogleFonts.nunitoTextTheme()`. Si se recibe un `textTheme`, se usa tal cual, sin pasarlo por `GoogleFonts`: cualquier llamada a `GoogleFonts.nunito…` (también `nunitoTextTheme(base)`) dispara en el acto la descarga de la fuente, y en `flutter test` el pedido HTTP falla y rompe el test con un error asíncrono.
- `<uses-permission android:name="android.permission.INTERNET"/>` en `android/app/src/main/AndroidManifest.xml` (hoy solo está en `debug` y `profile`). No tiene test automático (`android/**` está excluido del análisis): se comprueba con una búsqueda y, en T12, con una build release.

Ningún test llama a `buildAppTheme()` sin `textTheme`: el camino por defecto (Nunito real) se comprueba a mano en T12.

**Criterios de aceptación (trazados desde requirements.md):**

- Soporte de 1.1 / 4.3 / 4.4 — `AppColors` tiene los 9 valores de arriba (un `expect` por token, comparando con `Color(0xFF…)`); `AppShapes.radiusButton == 14`, `radiusCard == 22` y `touchTarget == 44`.
- Diseño (tema) — `buildAppTheme(textTheme: base).colorScheme` tiene `primary == AppColors.orange`, `onPrimary == AppColors.ink`, `secondary == AppColors.peach`, `onSecondary == AppColors.ink`, `surface == AppColors.cream`, `onSurface == AppColors.ink` y `error == AppColors.coral`. Falla con `primary` y `secondary` intercambiados.
- Diseño (sin red) — con `base = const TextTheme(bodyMedium: TextStyle(fontFamily: 'TestFont'))`, `buildAppTheme(textTheme: base).textTheme.bodyMedium?.fontFamily == 'TestFont'`. Falla si el `textTheme` recibido pasa por `GoogleFonts.nunitoTextTheme` (la familia cambia y además se dispara el pedido de red).
- Diseño (setup) — `pubspec.yaml` declara `google_fonts`; `android/app/src/main/AndroidManifest.xml` tiene el permiso `INTERNET` (búsqueda, sin test); `flutter analyze && flutter test` pasa, sin que ningún test llame a `buildAppTheme()` sin argumento.

**Decision log:**

- 2026-12-08 — `google_fonts` queda en `^9.0.0` (resuelto 9.0.0 con Dart 3.14.2) — **Justificación:** es la versión que eligió `flutter pub add` como compatible con el SDK.
- 2026-12-08 — `AppShapes` vive en `lib/ui/app_colors.dart` junto a `AppColors` — **Justificación:** así lo pide la descripción de la tarea; no hace falta otro archivo para tres constantes.
- 2026-12-08 — Un `test` por token de color (9) dentro de un `group('AppColors')`, más uno para `AppShapes` y dos para `buildAppTheme` — **Justificación:** el criterio pide un `expect` por token; con un test por token, un valor mal copiado se ve por nombre en la salida.
- 2026-12-08 — Mutación 1: `textTheme` recibido pasado por `GoogleFonts.nunitoTextTheme(textTheme)` — **Justificación:** probar el criterio "sin red"; falló el test del `textTheme` (`Expected: 'TestFont'`, `Actual: 'Nunito_regular'`). Se revirtió.
- 2026-12-08 — Mutación 2: `primary` y `secondary` intercambiados — **Justificación:** probar el criterio del tema; falló el test del `ColorScheme`. Se revirtió.
- 2026-12-08 — Mutación 3: `cream` con otro valor (`0xFFFFF8EF`) — **Justificación:** probar los tokens; falló solo el test `AppColors cream`. Se revirtió.

**Outcome:**

- **Estado:** Hecho.
- **Tests:** `test/ui/app_theme_test.dart` (12 tests: 9 tokens de color, `AppShapes`, `ColorScheme` y `textTheme` sin red). Rojo: no compilaba (no existían `AppColors`, `AppShapes` ni `buildAppTheme`). `flutter analyze` sin issues; `flutter test` 198 tests pasando (186 + 12).
- **Notas:** `google_fonts: ^9.0.0` en `pubspec.yaml`. `ColorScheme.light` con los 7 roles de design-system.md (`onError` queda por defecto). Permiso `INTERNET` agregado a `android/app/src/main/AndroidManifest.xml` (comprobado con búsqueda; la build release se revisa en T12). Ningún test llama a `buildAppTheme()` sin `textTheme`.

## T9 — `PlotCard`: contenido y estilo de la tarjeta por estado

**Requisitos:** 1.1, 1.2, 1.4, 4.1, 4.2, 4.3, 4.4
**Depende de:** T3, T8

**Descripción:**

Crear `lib/ui/plot_card.dart` con `class PlotCard extends ConsumerWidget` que hace `ref.watch(plotSelectionProvider)` y arma la tarjeta según la tabla de design.md (PlotCard) y la Tarjeta de parcela de `context/design-system.md` (Inventario de componentes). Importa `package:flutter_riverpod/flutter_riverpod.dart`, `package:material_ui/material_ui.dart` (exporta `Icons`, `FilledButton` y `ButtonStyleButton`), `../game/plot/plot_selection.dart` y `app_colors.dart`; ningún otro archivo de `lib/game/`.

- **Tarjeta:** `SafeArea` con un `Container(margin: EdgeInsets.fromLTRB(16, 0, 16, 16), padding: EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(AppShapes.radiusCard), boxShadow: [BoxShadow(color: Color(0x1F8A5A2B), offset: Offset(0, 6), blurRadius: 18)]))` (sombra de tarjeta `0 6px 18px rgba(138, 90, 43, 0.12)`; 0,12 · 255 ≈ 31 = `0x1F`).
- **Fila:** círculo de 48 × 48 (`BoxShape.circle`) con un `Icon` de 24, separado 16 de la columna de textos. Por estado: `NoPlot` → círculo `peach`, `Icons.location_on_outlined` `ink`, título "Elegí una parcela para construir tu hábito" y sin texto; `ChoosingPlot` válida → círculo `green`, `Icons.check_rounded` `cream`, "Parcela lista" / "Tocá otro lugar si querés moverla."; `ChoosingPlot` inválida → círculo `coral`, `Icons.priority_high_rounded` `cream`, "Esa parcela se sale del terreno" / "Tocá un lugar más adentro para construir tu hábito.". La validez sale de `ChoosingPlot.isValid`, nunca de una llamada propia a `isPlotValid`.
- **Textos:** `TextStyle` explícitos (título `fontSize: 17`, `FontWeight.w800`, `ink`; texto `fontSize: 14`, `FontWeight.w600`, `inkSoft`) sin `fontFamily`, así la familia (Nunito) llega del `DefaultTextStyle` del tema. No se leen roles de `Theme.of(context).textTheme` con `!`: en los tests el `TextTheme` base solo define `bodyMedium`.
- **Botones (solo con `ChoosingPlot`):** debajo de la fila, separados 16, "Cancelar" y "Construir acá" como `FilledButton` con el estilo por defecto; "Cancelar" con `onPressed: () {}` y "Construir acá" con `onPressed: isValid ? () {} : null`. Las acciones (`cancel`/`confirm`), el `Expanded`, el alto y los colores de los botones son T10, que puede cambiar el estilo pero tiene que seguir usando un `ButtonStyleButton`.
- **`ConfirmedPlot`:** `SizedBox.shrink()`.

La separación entre círculo, textos y botones no tiene test: se revisa contra las capturas en T12.

Rojo: `test/ui/plot_card_test.dart` (no compila: no existe `PlotCard`). Helper local `pumpPlotCard(WidgetTester tester, ProviderContainer container)` que monta `UncontrolledProviderScope(container: container, child: MaterialApp(theme: buildAppTheme(textTheme: const TextTheme(bodyMedium: TextStyle(fontFamily: 'TestFont'))), home: const Scaffold(body: PlotCard())))` y hace `pump`; T10 lo reutiliza. Cada test crea su contenedor con `ProviderContainer.test()` y llega al estado con el `Notifier` real (`select(...)`, y `select(Plot(4, 7))` + `confirm()` para `ConfirmedPlot`), sin `overrides`. Ningún test llama a `buildAppTheme()` sin `textTheme` (regla de T8). Búsquedas: textos con `find.text`, íconos con `find.byIcon`, el botón con `find.ancestor(of: find.text('Construir acá'), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton))` y su habilitación con `ButtonStyleButton.enabled` (así el test no depende del tipo exacto que elija T10); el círculo con un predicado sobre `Container` con `BoxDecoration.shape == BoxShape.circle`, y la tarjeta con uno sobre `Container` con `BoxDecoration.color == AppColors.cream`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 / 4.2 — con `NoPlot` se ven "Elegí una parcela para construir tu hábito" y `Icons.location_on_outlined` (color `AppColors.ink`, `size` 24) sobre un círculo `AppColors.peach` de 48 × 48 (`tester.getSize`), y no se ven "Cancelar", "Construir acá" ni ningún `ButtonStyleButton`.
- 1.2 — en el mismo test, desde `NoPlot`, `container.read(plotSelectionProvider.notifier).select(const Plot(4, 7))` y un `pump` hacen que deje de verse el texto de bienvenida y aparezca "Parcela lista". Falla si `PlotCard` lee el estado con `ref.read` en vez de `ref.watch`.
- 4.1 / 4.3 — con `ChoosingPlot(Plot(4, 7))` se ven `Icons.check_rounded` (`AppColors.cream`) sobre un círculo `AppColors.green`, "Parcela lista", "Tocá otro lugar si querés moverla.", "Cancelar" y "Construir acá", ambos `ButtonStyleButton` con `enabled` verdadero.
- 4.4 — con `ChoosingPlot(Plot(15, 5))` se ven `Icons.priority_high_rounded` (`AppColors.cream`) sobre un círculo `AppColors.coral`, "Esa parcela se sale del terreno", "Tocá un lugar más adentro para construir tu hábito.", "Cancelar" habilitado y "Construir acá" con `enabled` falso; no se ve `Icons.check_rounded`. Falla si la habilitación o el contenido no salen de `isValid`.
- 1.4 / 4.2 — con `ConfirmedPlot(Plot(4, 7))` no hay ningún `Text`, `Icon` ni `ButtonStyleButton` debajo de `PlotCard` (`find.descendant(of: find.byType(PlotCard), ...)`) ni el `Container` `cream` de la tarjeta.
- Diseño (tarjeta y tipografía) — con `ChoosingPlot(Plot(4, 7))`: el `Container` de la tarjeta tiene `padding == EdgeInsets.all(20)`, `margin == EdgeInsets.fromLTRB(16, 0, 16, 16)` y `BoxDecoration` con `color == AppColors.cream`, `borderRadius == BorderRadius.circular(22)` y un `boxShadow` igual a `BoxShadow(color: Color(0x1F8A5A2B), offset: Offset(0, 6), blurRadius: 18)`, y es descendiente de un `SafeArea`; el `Text` "Parcela lista" tiene `style` con `fontSize` 17, `FontWeight.w800` y `color` `AppColors.ink`, y "Tocá otro lugar si querés moverla." `fontSize` 14, `FontWeight.w600` y `AppColors.inkSoft`.
- Diseño (capas y sin regresiones) — `plot_card.dart` no importa nada de `lib/game/` salvo `plot_selection.dart` (búsqueda, sin test); los tests previos siguen pasando y `flutter analyze` no reporta nada.

**Decision log:**

- 2026-12-08 — El contenido por estado sale de un `switch` sobre el estado sellado (`NoPlot()`, `ChoosingPlot(isValid: true)`, `ChoosingPlot()`, `ConfirmedPlot()`) que arma un `_CardContent` privado (círculo + título + texto opcional) — **Justificación:** la validez se lee de `ChoosingPlot.isValid` con un patrón, sin llamar a `isPlotValid`, y el compilador exige cubrir los tres estados.
- 2026-12-08 — Los botones van en un `Row` sin `Expanded` ni separación — **Justificación:** el ancho igual, la separación de 12, el alto y los colores son T10; en T9 alcanza con que existan como `FilledButton` con el estilo por defecto.
- 2026-12-08 — Rojo en dos pasos: primero no compilaba (no existía `PlotCard`); con un stub que devolvía `SizedBox.shrink()` fallaron 4 de 5 tests por contenido ausente, y el de `ConfirmedPlot` pasó desde el principio (es el caso de la tarjeta oculta, de guarda) — **Justificación:** confirmar que los asserts fallan por la razón esperada y no solo por compilación.
- 2026-12-08 — Mutación 1: `ref.read` en vez de `ref.watch` — **Justificación:** probar el criterio 1.2; falló solo el test de `NoPlot` (seguía viéndose la bienvenida tras `select`). Se revirtió.
- 2026-12-08 — Mutación 2: `ChoosingPlot(isValid: false)` en el caso de "Parcela lista" (contenidos de válida e inválida intercambiados) — **Justificación:** probar el criterio 4.4 ("falla si el contenido no sale de `isValid`"); fallaron 4 de 5 tests (todos salvo `ConfirmedPlot`). Se revirtió.
- 2026-12-08 — Mutación 3: "Construir acá" con `onPressed: () {}` siempre — **Justificación:** probar el criterio 4.4 ("falla si la habilitación no sale de `isValid`"); falló solo el test de la parcela inválida (`Expected: false`, `Actual: <true>`). Se revirtió.

**Outcome:**

- **Estado:** Hecho.
- **Tests:** `test/ui/plot_card_test.dart` (5 tests: grupo `content` con `NoPlot` + paso a "Parcela lista", válida, inválida y `ConfirmedPlot`; grupo `style` con tarjeta y tipografía) y helper `pumpPlotCard` para T10. `flutter analyze` sin issues; `flutter test` 203 tests pasando (198 + 5).
- **Notas:** `lib/ui/plot_card.dart` importa de `lib/game/` solo `plot_selection.dart`. Ningún test llama a `buildAppTheme()` sin `textTheme`. Los `TextStyle` no llevan `fontFamily`. La separación entre círculo, textos y botones queda para T12.

## T10 — `PlotCard`: acciones y estilo de los botones

**Requisitos:** 1.3, 4.3, 4.4, 4.5, 5.1, 5.2
**Depende de:** T9

**Descripción:**

Conectar los botones de `PlotCard` (T9) al `Notifier` y darles el estilo de Botones de parcela (design.md, PlotCard, Botones; `context/design-system.md`, Inventario de componentes). `PlotCard` lee el `Notifier` con `ref.read(plotSelectionProvider.notifier)` dentro de cada callback; las reglas siguen solo en el `Notifier` (design.md, Decisiones).

- **Acciones:** "Cancelar" → `onPressed: () => ref.read(plotSelectionProvider.notifier).cancel()`; "Construir acá" → `onPressed: isValid ? () => ref.read(plotSelectionProvider.notifier).confirm() : null`. La habilitación sigue saliendo de `ChoosingPlot.isValid` (T9).
- **Fila:** `Row` con dos `Expanded` separados por `SizedBox(width: 12)`; "Cancelar" a la izquierda.
- **Estilo:** los dos siguen siendo `FilledButton` (un `ButtonStyleButton`, como exige T9), con `FilledButton.styleFrom(minimumSize: const Size(0, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppShapes.radiusButton)), textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800), elevation: 0, foregroundColor: AppColors.ink, ...)`. "Cancelar": `backgroundColor: AppColors.peach`. "Construir acá": `backgroundColor: AppColors.orange`, `disabledBackgroundColor: AppColors.progressTrack`, `disabledForegroundColor: AppColors.inkSoft`. El `TextStyle` va sin `fontFamily` (la familia llega del tema, regla de T9).
- **Sombra de botón principal:** `0 6px 16px rgba(214, 100, 20, 0.35)` (design-system.md, Sombras; 0,35 · 255 ≈ 89 = `0x59`) no se puede expresar con `elevation` (la sombra de `Material` no admite color ni desplazamiento propios), así que "Construir acá" habilitado va envuelto en `DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppShapes.radiusButton), boxShadow: const [BoxShadow(color: Color(0x59D66414), offset: Offset(0, 6), blurRadius: 16)]))`; deshabilitado, sin ese `DecoratedBox` (o con `boxShadow` vacío). Con `elevation: 0` no queda la sombra gris de Material.

Rojo: grupo `buttons` en `test/ui/plot_card_test.dart`, con el helper `pumpPlotCard` de T9 (`UncontrolledProviderScope` + `buildAppTheme(textTheme: const TextTheme(bodyMedium: TextStyle(fontFamily: 'TestFont')))`, sin red), un `ProviderContainer.test()` por test y el estado puesto con el `Notifier` real (`select(...)`), sin `overrides`. Los botones se buscan como en T9: `find.ancestor(of: find.text('Cancelar'), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton))` (igual para "Construir acá"); se tocan con `tester.tap(...)` seguido de `pump`. El estilo efectivo se lee del `Material` que pinta cada botón: `tester.widget<Material>(find.descendant(of: boton, matching: find.byType(Material)).first)` (`ButtonStyleButton` le pasa el fondo resuelto en `color`, la forma en `shape`, la `elevation` y el `textStyle` con el color de texto resuelto), así el test mide lo que se pinta y no solo el `ButtonStyle` declarado. La sombra se busca con `find.ancestor(of: boton, matching: find.byWidgetPredicate((w) => w is DecoratedBox && w.decoration is BoxDecoration && ((w.decoration as BoxDecoration).boxShadow ?? const []).contains(sombraPrincipal)))`, con `sombraPrincipal = BoxShadow(color: Color(0x59D66414), offset: Offset(0, 6), blurRadius: 16)`: el predicado no confunde la sombra de la tarjeta (otro `BoxShadow`), que también es ancestro. Fallan de entrada los tests de acciones (los `onPressed` de T9 no hacen nada) y los de estilo (colores por defecto del tema); el de 5.2 es de guarda y pasa desde el principio (el botón ya está deshabilitado y `confirm()` ya ignora la parcela inválida).

**Criterios de aceptación (trazados desde requirements.md):**

- 1.3 / 4.5 — desde `ChoosingPlot(Plot(4, 7))`, tocar "Cancelar" deja `container.read(plotSelectionProvider) == const NoPlot()`, vuelve a verse "Elegí una parcela para construir tu hábito" y ya no hay ningún `ButtonStyleButton`. Lo mismo desde `ChoosingPlot(Plot(15, 5))` (inválida): "Cancelar" no depende de la validez. Falla si "Cancelar" no llama a `cancel()` o si la tarjeta lee el estado con `ref.read` en el `build`.
- 5.1 — desde `ChoosingPlot(Plot(4, 7))`, tocar "Construir acá" deja `ConfirmedPlot(Plot(4, 7))` y no queda ningún `Text`, `Icon` ni `ButtonStyleButton` debajo de `PlotCard`. Falla si "Construir acá" llama a otra acción o a ninguna.
- 5.2 (guarda) — desde `ChoosingPlot(Plot(15, 5))`, `tester.tap` sobre "Construir acá" (deshabilitado) deja `ChoosingPlot(Plot(15, 5))` y sigue viéndose "Esa parcela se sale del terreno".
- 4.3 (estilo, habilitado) — con `ChoosingPlot(Plot(4, 7))`: el `Material` de "Construir acá" tiene `color == AppColors.orange`, el de "Cancelar" `color == AppColors.peach`; los dos tienen `shape == RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))`, `elevation == 0` y `textStyle` con `color == AppColors.ink`, `fontSize` 15 y `FontWeight.w800`. "Construir acá" tiene exactamente un ancestro `DecoratedBox` con `sombraPrincipal`; "Cancelar", ninguno. Falla con los fondos intercambiados o sin la sombra.
- 4.4 (estilo, deshabilitado) — con `ChoosingPlot(Plot(15, 5))`: el `Material` de "Construir acá" tiene `color == AppColors.progressTrack`, `textStyle.color == AppColors.inkSoft` y `elevation == 0`, y no tiene ningún ancestro `DecoratedBox` con `sombraPrincipal`; "Cancelar" mantiene `AppColors.peach` y texto `AppColors.ink`. Falla si el deshabilitado conserva la sombra o usa los colores por defecto del tema.
- 4.3 / 4.4 (fila) — con `ChoosingPlot(Plot(4, 7))`: `tester.getSize` de los dos botones da el mismo ancho y alto 48; `tester.getTopRight(cancelar).dx + 12 == tester.getTopLeft(construir).dx` (con "Cancelar" a la izquierda) y los dos tienen el mismo `dy` arriba.
- Diseño (sin regresiones) — los tests de T9 en `plot_card_test.dart` siguen pasando sin cambios en sus cuerpos (los botones siguen siendo `ButtonStyleButton`); ningún test llama a `buildAppTheme()` sin `textTheme`; `plot_card.dart` sigue sin importar nada de `lib/game/` salvo `plot_selection.dart`; `flutter analyze` no reporta nada.

**Decision log:**

- 2026-12-08 — Un `_buttonStyle({backgroundColor})` privado arma el `FilledButton.styleFrom` común (alto 48, radio `AppShapes.radiusButton`, texto 15/800 sin `fontFamily`, `elevation: 0`, texto `ink`, deshabilitado `progressTrack`/`inkSoft`) y cada botón solo cambia el fondo — **Justificación:** los dos botones comparten todo salvo el fondo; un solo lugar evita que se desalineen.
- 2026-12-08 — "Construir acá" es un `_BuildButton` privado que envuelve el `FilledButton` en el `DecoratedBox` con la sombra de botón principal solo si `onPressed != null`; deshabilitado devuelve el botón sin envoltorio — **Justificación:** la sombra con color y desplazamiento propios no se puede expresar con `elevation`, y el diseño pide deshabilitado sin sombra.
- 2026-12-08 — Rojo: fallaron 6 de 7 tests nuevos por la razón esperada (los `onPressed` de T9 no cambiaban el estado: `Expected: NoPlot`/`ConfirmedPlot`, `Actual: ChoosingPlot`; "Cancelar" pintado `orange` por el tema en vez de `peach`; deshabilitado con el gris por defecto del tema; anchos distintos sin `Expanded`). El de 5.2 pasó desde el principio, como guarda — **Justificación:** confirmar que cada assert falla por lo que mide y no por compilación.
- 2026-12-08 — Mutación 1: acciones intercambiadas ("Cancelar" llama a `confirm()` y "Construir acá" a `cancel()`) — **Justificación:** probar 1.3/4.5 y 5.1; fallaron los dos tests de "Cancelar" y el de confirmar (el de 5.2 sigue pasando porque el botón está deshabilitado). Se revirtió.
- 2026-12-08 — Mutación 2: deshabilitado conservando la sombra (sin el `return` temprano de `_BuildButton`) — **Justificación:** probar 4.4 ("falla si el deshabilitado conserva la sombra"); falló solo el test de estilo deshabilitado. Se revirtió.
- 2026-12-08 — Mutación 3: fondos intercambiados (`orange` en "Cancelar", `peach` en "Construir acá") — **Justificación:** probar 4.3 ("falla con los fondos intercambiados"); fallaron los tests de estilo habilitado y deshabilitado. Se revirtió.

**Outcome:**

- **Estado:** Hecho.
- **Tests:** grupo `buttons` en `test/ui/plot_card_test.dart` (7 tests: "Cancelar" desde parcela válida e inválida, confirmar con parcela válida, guarda 5.2, estilo habilitado, estilo deshabilitado y fila), con `pumpPlotCard`. `flutter analyze` sin issues; `flutter test` 210 tests pasando (203 + 7).
- **Notas:** los tests de T9 pasan sin cambios en sus cuerpos. `lib/ui/plot_card.dart` sigue importando de `lib/game/` solo `plot_selection.dart`. Ningún test llama a `buildAppTheme()` sin `textTheme`. El estilo se mide sobre el `Material` que pinta cada botón.

## T11 — `CityApp`: tema y `PlotCard` sobre la escena, flujo completo

**Requisitos:** 1.1, 1.2, 5.1, 5.3
**Depende de:** T5, T6, T8, T10

**Descripción:**

Integración de la interfaz con la escena (design.md, CityApp). En `lib/ui/city_app.dart`:

- `const CityApp({super.key, this.textTheme})` con `final TextTheme? textTheme`, tal como fija design.md (CityApp): el parámetro se pasa a `buildAppTheme(textTheme: widget.textTheme)`. `main.dart` queda como lo dejó T4 (`ProviderScope(child: CityApp())`, sin `textTheme`): en producción va `null` y queda Nunito.
- `MaterialApp(theme: buildAppTheme(textTheme: widget.textTheme), home: Stack(children: [RiverpodAwareGameWidget(key: _gameKey, game: _game), const Align(alignment: Alignment.bottomCenter, child: PlotCard())]))`, manteniendo `showPerformanceOverlay: showPerfOverlay`, `debugShowCheckedModeBanner: false` y el juego y la `GlobalKey` creados una sola vez en el `State` (T4).
- Imports nuevos: `app_theme.dart` y `plot_card.dart`. `city_app.dart` sigue sin importar componentes de `lib/game/` salvo el `CityGame` que ya monta (design.md, Arquitectura).

Rojo: en `test/ui/city_app_test.dart`, un helper local `pumpCityApp(WidgetTester tester)` que fija la pantalla a 400 × 800 con `devicePixelRatio` 1 (como `pumpCityGame` de T4, para usar los puntos de toque precalculados en T5), monta `ProviderScope(child: CityApp(textTheme: const TextTheme(bodyMedium: TextStyle(fontFamily: 'TestFont'))))`, toma el juego de `tester.widget<RiverpodAwareGameWidget<CityGame>>(find.byType(RiverpodAwareGameWidget<CityGame>)).game`, espera `game.loaded` con `runAsync` y hace los mismos dos `pump` que `pumpCityGame` (o los que haya fijado el Decision log de T4/T6). El estado se lee con `containerOf(tester)` de T4 (si T6 lo movió a un helper compartido, se importa de ahí; si no, se usa una copia local con el mismo cuerpo, que encuentra el `RiverpodAwareGameWidget<CityGame>` dentro del `ProviderScope`). No compila de entrada: `CityApp` no tiene `textTheme`. Ningún test llama a `CityApp()` ni a `buildAppTheme()` sin `textTheme` (regla de T8: dispararía el pedido de red). Después de cada toque se hace `pump`, nunca `pumpAndSettle` (el bucle del juego pide cuadros sin parar y no se asienta). Botones como en T9/T10: `find.ancestor(of: find.text('Construir acá'), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton))`. El fantasma, como en T6: `game.world.children.whereType<GhostPlotComponent>().single`.

Si el `RiverpodAwareGameWidget` deja de ocupar toda la pantalla dentro del `Stack` (hijo sin posicionar, restricciones flojas), se usa `fit: StackFit.expand` y se anota en el Decision log.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — después de `pumpCityApp`, sin ninguna acción, se ven "Elegí una parcela para construir tu hábito" y `Icons.location_on_outlined`, y `containerOf(tester).read(plotSelectionProvider) == const NoPlot()`. Falla si `CityApp` no monta `PlotCard`.
- Diseño (posición) — con `NoPlot`, `tester.getRect(find.byType(PlotCard))` tiene `bottom == 800` y `top > 400`: la tarjeta va abajo, no tapa el centro. Falla sin el `Align(alignment: Alignment.bottomCenter)`.
- 1.2 — `tester.tapAt(const Offset(129.6, 352))` (cámara inicial; tile (5,4; 7,6), ver T5) y `pump` dejan `ChoosingPlot(Plot(4, 7))` en `containerOf(tester)`, hacen que se vean "Parcela lista" y "Construir acá" y que deje de verse el texto de bienvenida. Falla si la capa de la tarjeta se traga los toques fuera de ella (por ejemplo, un `Scaffold` o un `Material` a pantalla completa encima del juego) o si el juego y la tarjeta no comparten el `ProviderScope`.
- 5.1 — en el mismo flujo, `tester.tap` sobre "Construir acá" y `pump` dejan `ConfirmedPlot(Plot(4, 7))`, no queda ningún `Text`, `Icon` ni `ButtonStyleButton` debajo de `PlotCard`, y el fantasma tiene `isVisible` verdadero, `isValid` verdadero y `plot == Plot(4, 7)`.
- 5.3 — a continuación, `tester.tapAt(const Offset(200, 400))` (daría `Plot(7, 7)`, ver T5) y `pump` dejan `ConfirmedPlot(Plot(4, 7))`, el fantasma sigue en `Plot(4, 7)` y no reaparece ningún texto de la tarjeta.
- Diseño (tema) — `Theme.of(tester.element(find.byType(PlotCard)))` tiene `colorScheme.primary == AppColors.orange` y `textTheme.bodyMedium?.fontFamily == 'TestFont'`. Falla si `CityApp` no usa `buildAppTheme` o no le pasa `textTheme`.
- Diseño (sin regresiones) — los dos tests previos de `city_app_test.dart` (tal como los dejó T4: `RiverpodAwareGameWidget<CityGame>` del tamaño de la pantalla y overlay apagado) pasan a montar con `pumpCityApp` (cambia solo el montaje, no las aserciones; sin `textTheme` romperían por la red); `main.dart` no pasa `textTheme` (búsqueda, sin test); los demás tests siguen pasando y `flutter analyze` no reporta nada.

**Decision log:**

- 2026-12-08 — `pumpCityApp` es un helper local en `city_app_test.dart` (pantalla 400 × 800, `devicePixelRatio` 1, `CityApp(textTheme: TextTheme(bodyMedium: TextStyle(fontFamily: 'TestFont')))`, `runAsync(game.loaded)` y dos `pump`, como `pumpCityGame`); el juego se toma con `.game!` porque `RiverpodAwareGameWidget.game` es nullable; `containerOf` se importa de `test/game/city_game_harness.dart` — **Justificación:** reutilizar el helper compartido de T4/T6 y los puntos de toque de T5 sin red.
- 2026-12-08 — El `Stack` va sin `fit: StackFit.expand` — **Justificación:** el test previo "the city scene fills the whole screen" sigue pasando sin cambios: el `RiverpodAwareGameWidget` ocupa toda la pantalla como hijo sin posicionar.
- 2026-12-08 — Los cinco criterios de flujo van en 4 tests nuevos (bienvenida 1.1, posición, tema, y un solo test de flujo 1.2 → 5.1 → 5.3 en secuencia) — **Justificación:** 5.1 y 5.3 se definen "en el mismo flujo" y "a continuación"; partirlos obligaría a repetir los pasos previos.
- 2026-12-08 — Rojo en dos pasos: primero no compilaba (`No named parameter with the name 'textTheme'`); con solo el parámetro agregado, fallaron los 4 tests nuevos por la tarjeta ausente (bienvenida no encontrada, `PlotCard` no encontrada en posición y tema, y "Parcela lista" no encontrada en el flujo, aunque el toque ya dejaba `ChoosingPlot(Plot(4, 7))`); los 2 previos pasaron — **Justificación:** confirmar que los asserts fallan por lo que miden y no solo por compilación.
- 2026-12-08 — Mutación 1: `PlotCard` directo en el `Stack`, sin el `Align` — **Justificación:** probar el criterio de posición; falló solo "the card sits at the bottom of the screen". Se revirtió.
- 2026-12-08 — Mutación 2: `MaterialApp` sin `theme: buildAppTheme(...)` — **Justificación:** probar el criterio de tema; falló solo "the card uses the app theme with the given text theme". Se revirtió.
- 2026-12-08 — Mutación 3: la tarjeta dentro de un `Scaffold(backgroundColor: Colors.transparent)` a pantalla completa encima del juego — **Justificación:** probar 1.2 ("falla si la capa de la tarjeta se traga los toques"); falló solo el test de flujo (`Expected: ChoosingPlot(Plot(4, 7))`, `Actual: NoPlot()`). Se revirtió.

**Outcome:**

- **Estado:** Hecho.
- **Tests:** `test/ui/city_app_test.dart` (6 tests: los 2 previos de T4 montando con `pumpCityApp` sin cambios en sus aserciones, más bienvenida 1.1, posición, tema y flujo 1.2 → 5.1 → 5.3). `flutter analyze` sin issues; `flutter test` 214 tests pasando (210 + 4).
- **Notas:** `main.dart` sin cambios y sin `textTheme` (búsqueda). Ningún test llama a `CityApp()` ni a `buildAppTheme()` sin `textTheme`. Después de cada toque, `pump` (nunca `pumpAndSettle`). `city_app.dart` importa de `lib/game/` solo `city_game.dart`.

## T12 — Verificación manual en el A55

**Requisitos:** 2.3, 2.5
**Depende de:** T1–T11, T13 y T14 (abiertas por la primera pasada: título y texto de la tarjeta con el doble subrayado amarillo, y tipografía de la tarjeta y de los botones que no es Nunito o sale en negrita sintética; T12 se repite completa cuando T13 y T14 estén `[x] Hecho`)

**Descripción:**

Tarea sin test automático (design.md, Estrategia de testing, Manual en el A55). Cubre lo que los tests no pueden medir en el dispositivo real y lo que otras tareas derivaron acá: espaciado de la tarjeta (T9), tamaño en pantalla del fantasma según el zoom (T7) y Nunito con el permiso `INTERNET` en release (T8). Los pasos los hace el usuario; quien ejecuta la tarea los guía de a uno y anota la respuesta.

1. **Debug (`flutter run` en el Samsung A55).** Zoom 1× es el de la apertura (`MapConfig.initialZoom`); 0,5× y 2,5× son los topes (`MapConfig.minZoom`/`maxZoom`), a los que se llega pellizcando hasta que el zoom deja de cambiar. En cada uno de los tres zooms: tocar al menos dos puntos del terreno, uno de ellos cerca de un borde del mapa, y mirar dónde aparece el fantasma y qué tamaño tienen el borde, el círculo y el ícono.
2. **Gestos.** Sin parcela en pantalla, con una parcela válida y con una inválida: arrastrar con un dedo y pellizcar con dos, incluido un arrastre corto (que el dedo se mueva poco).
3. **Flujo y fidelidad.** Desde una apertura nueva: bienvenida → parcela válida → "Cancelar" → toque sobre el fondo (parcela inválida) → parcela válida → "Construir acá" → otro toque en el terreno. En cada pantalla el usuario compara la tarjeta y el fantasma con `sources/screenshots/Primera vista del terreno@2x.png`, `Parcela válida@2x.png` y `Parcela inválida@2x.png`, salvo el título del mapa (fuera de alcance) y el fantasma de un solo tile del boceto (la feature usa 2×2).
4. **Release.** Comprobar con una búsqueda que `android/app/src/main/AndroidManifest.xml` tiene el permiso `INTERNET` (T8), y correr `flutter run --release` con el teléfono conectado a internet (la build release firma con las claves de debug, `android/app/build.gradle.kts`, así que no hace falta keystore). Mirar la tipografía de la tarjeta.
5. **Cierre.** `flutter analyze && flutter test`.

**Registro.** Cada pasada se anota en el Decision log con la fecha, los pasos hechos y la respuesta del usuario por criterio. Si un criterio no se cumple, no se corrige el código ni el diseño dentro de T12: se agrega una tarea nueva (T13, T14, …) con su entrada en el Resumen de tareas y en Cobertura de requisitos, T12 pasa a depender también de ella, y T12 se repite completa cuando esa tarea esté `[x] Hecho` (como T15/T16 de terrain-trees). Si la falla es del spec (por ejemplo, un tamaño que design.md fija y no convence), se lleva al usuario antes de abrir la tarea.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.3 — con zoom 0,5×, 1× y 2,5×, en cada toque el punto tocado queda dentro del rombo del fantasma, a menos de medio tile de su círculo central (`plotAt` centra la parcela en la esquina de tile más cercana). Falla si en algún zoom el fantasma aparece corrido del dedo de forma visible.
- 2.5 — en el paso 2, ningún arrastre ni pellizco hace aparecer una parcela, mueve el fantasma o cambia el texto de la tarjeta, y la cámara se mueve y hace zoom igual que antes de la feature (sin saltos ni retraso perceptible al empezar el gesto); ningún toque del paso 1 mueve la cámara ni cambia el zoom.
- Diseño (fantasma según el zoom, T7) — el usuario confirma que en 0,5× el ícono (check o cruz) y el borde del fantasma se distinguen, y que en 2,5× el círculo no tapa la parcela de forma molesta.
- Diseño (fidelidad, T9) — el usuario confirma que la tarjeta en sus tres estados (bienvenida, válida, inválida) y el fantasma válido e inválido se corresponden con las capturas, incluidos los espacios entre círculo, textos y botones y los márgenes de la tarjeta; que tras "Construir acá" la tarjeta desaparece y el fantasma queda verde; y que el último toque del paso 3 no cambia nada (5.3 ya está cubierto en T11; acá es parte del recorrido).
- Diseño (tipografía y permiso, T8) — la búsqueda encuentra `android.permission.INTERNET` en el manifiesto de `main`, y en la build release los textos de la tarjeta y de los botones se ven en Nunito (terminaciones redondeadas, como en las capturas) y no en la tipografía por defecto de Android.
- Cierre — `flutter analyze && flutter test` pasa, y T12 no deja cambios en `lib/`, `test/` ni `android/`.

**Decision log:**

- 2026-12-08 — Primera pasada en el A55 (debug). Paso 1 (toque bajo el dedo en 0,5×, 1× y 2,5×): OK según el usuario. Paso 2 (arrastre y pellizco sin parcela, con válida y con inválida): OK. Paso 3: el título y el texto de la tarjeta salen con doble subrayado amarillo y la tipografía no es la de las capturas. Causas verificadas en el SDK: sin `Material` ancestro el texto hereda el estilo de respaldo de `MaterialApp` (monospace subrayado); el `textStyle` de los botones descarta la familia del tema (Roboto); y cambiar el peso de un estilo de `google_fonts` con `copyWith` da negrita sintética. Se abrieron T13 y T14 (design.md actualizado con los roles tipográficos, aprobado por el usuario); el resto del paso 3 y los pasos 4–5 quedan para la nueva pasada — **Justificación:** regla de Registro de T12.
- 2026-12-08 — Segunda pasada completa, con T13 y T14 hechas. Paso 1 (toque bajo el dedo en 0,5×, 1× y 2,5×): OK. Paso 2 (arrastre y pellizco sin parcela, con válida y con inválida): OK. Paso 3 (flujo completo y fidelidad contra las tres capturas, sin subrayado y en Nunito): "se ve perfecto". Paso 4: el manifiesto de `main` tiene `android.permission.INTERNET` (búsqueda) y en `flutter run --release` la tarjeta y los botones se ven en Nunito. Paso 5: `flutter analyze` sin problemas y 223 tests pasando; T12 no dejó cambios en `lib/`, `test/` ni `android/` — **Justificación:** regla de Registro de T12.

**Outcome:**

- **Estado:** Hecho
- **Tests:** manual en el Samsung A55 (debug y release); suite completa de 223 tests en verde.
- **Notas:** la primera pasada abrió T13 y T14 (subrayado de respaldo, tipografía y negrita sintética de `google_fonts`).

## T13 — `buildAppTheme`: roles tipográficos `titleMedium`, `bodyMedium` y `labelLarge` con un `GoogleFonts.nunito` por peso

**Requisitos:** 1.1, 4.3, 4.4 (soporte: tipografía de la tarjeta y de los botones)
**Depende de:** T8

**Descripción:**

Abierta por la primera pasada de T12 en el A55 (con T14): la tarjeta y los botones no salían en Nunito ExtraBold/SemiBold. `GoogleFonts.nunitoTextTheme()` arma cada rol con el peso de la tipografía por defecto (Material 3: `titleMedium` 16/`w500`, `bodyMedium` 14/`w400`, `labelLarge` 14/`w500`) y `google_fonts` nombra la familia con el peso adentro (`Nunito_500`, `Nunito_regular`): un `copyWith(fontWeight: w800)` posterior no cambia el archivo cargado y el 800 sale como negrita sintética. design.md (AppColors y tema, Regla de uso de los roles, Decisiones) resuelve esto en el tema; `context/decisions.md` (2026-12-08) lo registra. T8 está `[x] Hecho` y no se edita; la corrección va acá.

Verde, en `lib/ui/app_theme.dart`: el camino por defecto pasa a `textTheme ?? GoogleFonts.nunitoTextTheme().copyWith(titleMedium: GoogleFonts.nunito(fontSize: 17, fontWeight: FontWeight.w800), bodyMedium: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600), labelLarge: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w800))` (puede ir en una función privada `_nunitoTextTheme()`). Cada `GoogleFonts.nunito(fontWeight: …)` elige el archivo de ese peso (`Nunito_800`, `Nunito_600`). Los demás roles quedan como los deja `nunitoTextTheme()`. Un `textTheme` recibido se sigue usando tal cual, sin pasar por `GoogleFonts` (T8). Se actualiza el comentario de la función.

Rojo, en `test/ui/app_theme_test.dart`: grupo nuevo `default text theme` con `setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false)` y tests que llaman a `buildAppTheme()` sin argumento. Es la única excepción a la regla de T8 ("ningún test llama a `buildAppTheme()` sin `textTheme`"), y vale solo con `allowRuntimeFetching` en falso. Por qué se puede probar sin red: `GoogleFonts.nunito(...)` devuelve el `TextStyle` en el acto (`fontSize`, `fontWeight` y `fontFamily = 'Nunito_<variante>'`) y la carga del archivo va aparte, en un `Future` cuyo error `google_fonts` atrapa (`loadingFuture.whenComplete(...).ignore()` en `google_fonts_base.dart` 9.0.0). Con `allowRuntimeFetching = false` no hay pedido HTTP: la carga falla con una `Exception` que solo se imprime con `debugPrint`. El planner lo comprobó el 2026-12-08 con un test descartable (`test()` y `testWidgets()` con `GoogleFonts.nunito(fontSize: 17, fontWeight: FontWeight.w800)`): los dos pasaron y la salida mostró los avisos `google_fonts was unable to load font Nunito-ExtraBold`, que son esperables y no rompen el test. Alternativa descartada: extraer una función pura que reciba un constructor de estilo y probarla con uno falso. No mediría la familia real `Nunito_800`, que es justo lo que falló, y suma una API que design.md no tiene.

Hoy fallan los tres roles: tamaño, peso y familia salen de la tipografía por defecto (`titleMedium` con `Nunito_500` y 16, `bodyMedium` con `Nunito_regular` y `w400`, `labelLarge` con `Nunito_500` y 14).

**Criterios de aceptación (trazados desde requirements.md):**

- Soporte de 1.1 / 4.3 / 4.4 (título y texto) — `buildAppTheme().textTheme.titleMedium` tiene `fontSize` 17, `fontWeight == FontWeight.w800` y `fontFamily == 'Nunito_800'`; `bodyMedium` tiene 14, `FontWeight.w600` y `'Nunito_600'`.
- Soporte de 4.3 / 4.4 (botones) — `labelLarge` tiene 15, `FontWeight.w800` y `'Nunito_800'`.
- Diseño (un archivo por peso) — falla si los roles se arman como `nunitoTextTheme()` más `copyWith(fontSize: …, fontWeight: …)`: la familia queda `Nunito_500` o `Nunito_regular` (el bug de la negrita sintética). Quien ejecuta lo prueba con esa mutación y la anota en el Decision log.
- Diseño (base Nunito) — `buildAppTheme().textTheme.bodyLarge?.fontFamily == 'Nunito_regular'`: los demás roles siguen saliendo de `nunitoTextTheme()`. Falla si la base se cambia por un `TextTheme` vacío.
- Diseño (sin regresiones) — los 12 tests previos de `app_theme_test.dart` pasan sin cambios, incluido "uses the given textTheme as is, without GoogleFonts". Fuera del grupo nuevo, ningún test llama a `buildAppTheme()` ni a `CityApp()` sin `textTheme`. `flutter analyze` no reporta nada. Los avisos de `debugPrint` del grupo nuevo no cuentan como falla.

**Decision log:**

- 2026-12-08 — Rojo: grupo `default text theme` en `test/ui/app_theme_test.dart` con `setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false)` y cuatro tests que llaman a `buildAppTheme()` sin argumento. Fallaron los tres de roles por la razón esperada (el rol sale de la tipografía por defecto: `fontSize` nulo en el primer `expect`, porque el `TextTheme` base de `ThemeData` no trae tamaños); el de `bodyLarge` con `Nunito_regular` pasó desde el principio porque es una guarda contra cambiar la base. El comentario de arriba del archivo se ajustó para nombrar la excepción del grupo; los 12 tests previos no se tocaron — **Justificación:** criterios de T13 y regla de T8.
- 2026-12-08 — Verde: función privada `_nunitoTextTheme()` con `GoogleFonts.nunitoTextTheme().copyWith(titleMedium: GoogleFonts.nunito(17, w800), bodyMedium: GoogleFonts.nunito(14, w600), labelLarge: GoogleFonts.nunito(15, w800))` y comentario de `buildAppTheme` actualizado. Un `textTheme` recibido se sigue usando tal cual — **Justificación:** design.md (AppColors y tema, Decisiones).
- 2026-12-08 — Mutación 1 (la que pide la tarea): roles armados con `nunitoTextTheme().<rol>?.copyWith(fontSize: …, fontWeight: …)`. Fallan los tres tests de roles por la familia (`Nunito_regular` en vez de `Nunito_800`/`Nunito_600`). En el entorno de test la familia sale `Nunito_regular` y no `Nunito_500` como anticipaba la descripción, porque la tipografía base no trae pesos; el bug que se detecta es el mismo — **Justificación:** criterio "un archivo por peso".
- 2026-12-08 — Mutación 2: base cambiada por `const TextTheme()`. Falla "the other roles keep the Nunito text theme" (`Roboto` en vez de `Nunito_regular`) — **Justificación:** criterio "base Nunito".
- 2026-12-08 — Mutación 3: `labelLarge` con `FontWeight.w700`. Falla el test de `labelLarge` por el peso. Las tres mutaciones se revirtieron — **Justificación:** comprobar que el peso se mide aparte de la familia.
- 2026-12-08 — Sin red: con `allowRuntimeFetching = false` (y en `test()` sin binding) la carga de la fuente falla en el acto y solo imprime el aviso `google_fonts was unable to load font …`; no hay pedido HTTP. Fuera del grupo nuevo ningún test llama a `buildAppTheme()` ni a `CityApp()` sin `textTheme` (verificado con `rg`) — **Justificación:** criterio "sin regresiones".

**Outcome:**

- **Estado:** Hecho.
- **Tests:** 4 nuevos en `test/ui/app_theme_test.dart` (grupo `default text theme`); `flutter analyze` sin issues y `flutter test` 218 pasando (214 + 4).
- **Notas:** los avisos de `debugPrint` de `google_fonts` en el grupo nuevo son esperables y no fallan. T14 (`PlotCard` con los roles del tema) y la nueva pasada de T12 siguen pendientes.

## T14 — `PlotCard`: `Material` transparente alrededor de la tarjeta, y textos y botones con los roles del tema cambiando solo el color

**Requisitos:** 1.1, 4.3, 4.4 (guarda: 1.2, 2.4)
**Depende de:** T11

**Descripción:**

Abierta por la primera pasada de T12 en el A55, que encontró tres fallas de la tarjeta (la cuarta, la negrita sintética del tema, es T13):

1. **Subrayado y familia del título y el texto.** El título y el texto salen con el doble subrayado amarillo y en `monospace`. En `lib/ui/` no hay ningún `Material` ni `Scaffold` por encima de los `Text` de `PlotCard`: la tarjeta va en el `Stack` de `home` de `MaterialApp`, sobre el `RiverpodAwareGameWidget` (T11). Entonces su `DefaultTextStyle` es el de respaldo que `MaterialApp` le pasa a `WidgetsApp` (`_errorTextStyle` en `material_ui` `src/app.dart`: `monospace`, subrayado doble amarillo).
2. **Familia de las etiquetas de los botones.** "Cancelar" y "Construir acá" salen en Roboto. `ButtonStyleButton` resuelve cada propiedad como `widgetValue ?? themeValue ?? defaultValue`, sin mezclarlas (`effectiveValue` en `button_style_button.dart`). Así, el `textStyle` de `FilledButton.styleFrom` de T10 (15/`w800`, sin `fontFamily`) reemplaza entero al `labelLarge` del tema, que es el que trae la familia.
3. **Tamaño y peso fuera del tema.** T9 y T10 fijan 17/800, 14/600 y 15/800 con `TextStyle` propios. design.md (Regla de uso de los roles) ahora pide tomar el rol del tema (`titleMedium`, `bodyMedium`, `labelLarge`, definidos en T13) y cambiar solo el color.

T9 y T10 están `[x] Hecho` y no se editan; la corrección va acá. Los tests de T9 y T10 no vieron las fallas por tres razones. `pumpPlotCard` monta `home: const Scaffold(body: PlotCard())`, y el `Material` del `Scaffold` tapa la falla 1. Su tema solo define `bodyMedium`, así que no se podía ver la familia de los botones. Y ningún test mira la familia ni la decoración efectivas.

Verde, en `lib/ui/plot_card.dart`:

- La rama que arma la tarjeta queda `SafeArea(child: Material(type: MaterialType.transparency, child: Container(...)))`; el `Container` de T9 no cambia. Se usa `MaterialType.transparency` porque no pinta color ni sombra (la tarjeta conserva su `BoxDecoration` `cream` con radio y sombra de T9), aplica el `DefaultTextStyle` del tema (`bodyMedium`) y no absorbe toques (con `transparency`, `absorbHitTest` es falso). Se descarta un `Material` o `Scaffold` a pantalla completa en `CityApp`: taparía la escena y se tragaría los toques (mutación 3 de T11). También se descarta un `DefaultTextStyle` suelto: arreglaría el subrayado, pero los `Text` quedarían sin el `Material` que Material espera encima. `ConfirmedPlot` sigue devolviendo `SizedBox.shrink()`, sin `Material`. `city_app.dart` no cambia.
- `_CardContent`: el título usa `style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.ink)` y el texto `bodyMedium?.copyWith(color: AppColors.inkSoft)`, sin `fontSize` ni `fontWeight`. Se borra el comentario "No fontFamily". Se usa `?.` y no `!`: con un tema sin el rol, el `Text` cae al `DefaultTextStyle` en vez de lanzar.
- `_buttonStyle`: se quita el `textStyle` de `FilledButton.styleFrom`, y el resto de T10 no cambia. Sin `textStyle`, `FilledButton` usa por defecto `Theme.of(context).textTheme.labelLarge` (documentado en `filled_button.dart`), y `ButtonStyleButton` le cambia solo el color con `resolvedTextStyle?.copyWith(color: resolvedForegroundColor)`. El color sigue saliendo de `foregroundColor` y `disabledForegroundColor`. Se actualiza el comentario de `_buttonStyle`. Alternativas descartadas: `textStyle: labelLarge` explícito (hace lo mismo que el valor por defecto y obliga a pasar el `BuildContext`), `labelLarge.copyWith(fontSize: 15, fontWeight: w800)` (viola la regla y vuelve a dar negrita sintética) y un `filledButtonTheme` en `buildAppTheme` (cambia el tema que fija design.md).

Rojo:

- **Tema base compartido.** Archivo nuevo `test/ui/test_text_theme.dart` con `const TextTheme testTextTheme`. Define `titleMedium: TextStyle(fontFamily: 'TestFont', fontSize: 17, fontWeight: FontWeight.w800)`, `bodyMedium: TextStyle(fontFamily: 'TestFont', fontSize: 14, fontWeight: FontWeight.w600)` y `labelLarge: TextStyle(fontFamily: 'TestFont', fontSize: 15, fontWeight: FontWeight.w800)`: los roles y tamaños de design.md, sin red. Lo importan `plot_card_test.dart` y `city_app_test.dart`. `app_theme_test.dart` conserva su `base`.
- **`pumpPlotCard`.** Cambia `home: const Scaffold(body: PlotCard())` por `home: const Align(alignment: Alignment.bottomCenter, child: PlotCard())`, el mismo montaje que `CityApp` (T11). Suma un parámetro opcional `{TextTheme textTheme = testTextTheme}`, que pasa a `buildAppTheme(textTheme: textTheme)`. Sin el cambio de `home`, el test del subrayado pasaría hoy por el `Material` del `Scaffold`.
- **`pumpCityApp`.** Pasa a montar `CityApp(textTheme: testTextTheme)`.
- **Cuerpos de los tests de T9, T10 y T11: no cambian.** El test de estilo de T9 lee el `style` del `Text` ("Parcela lista" con 17/`w800`/`ink`, el texto con 14/`w600`/`inkSoft`). Los de T10 leen el `textStyle` del `Material` de cada botón (15/`w800`/`ink`). Ahora esos tamaños y pesos llegan de `testTextTheme` a través del rol, así que las mismas aserciones siguen verificando 17/800, 14/600 y 15/800. Solo cambian los dos helpers. Si algún cuerpo tuviera que cambiar, quien ejecuta lo anota en el Decision log con el motivo.
- **Test de la regla.** En `plot_card_test.dart`, un `const TextTheme oddTextTheme` local con roles distinguibles y tamaños y pesos distintos de los del diseño: `titleMedium: TextStyle(fontFamily: 'TitleFont', fontSize: 30, fontWeight: FontWeight.w300)`, `bodyMedium: TextStyle(fontFamily: 'BodyFont', fontSize: 11, fontWeight: FontWeight.w200)` y `labelLarge: TextStyle(fontFamily: 'LabelFont', fontSize: 21, fontWeight: FontWeight.w100)`. Se monta con `pumpPlotCard(tester, container, textTheme: oddTextTheme)`. Con los tamaños del diseño, un widget que fije 17/800 a mano pasaría igual. Con `oddTextTheme`, solo pasa si toma el rol y cambia nada más que el color.
- **Lectura del estilo.** El estilo efectivo de cada texto se lee del `RichText` que arma el `Text`: `tester.widget<RichText>(find.descendant(of: find.text(texto), matching: find.byType(RichText))).text.style`. Para las etiquetas de los botones, ese estilo ya es el `DefaultTextStyle` del `Material` del botón, porque sus `Text` no tienen `style`.
- **Por qué falla hoy.** El título y el texto tienen `decoration == TextDecoration.underline`, la familia `monospace` y 17/800 o 14/600 en vez de los del tema. Las etiquetas tienen `fontFamily` nula y 15/800. Quien ejecuta confirma en el Decision log que el rojo falla por eso y no por compilación ni por el cambio de los helpers.
- **Guarda en `city_app_test.dart`.** Un test nuevo con `pumpCityApp` (T11).

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 / 4.3 / 4.4 (textos, regla del rol) — con `oddTextTheme`, en `NoPlot` (título de bienvenida), en `ChoosingPlot(Plot(4, 7))` (título y texto de válida) y en `ChoosingPlot(Plot(15, 5))` (título y texto de inválida):
  - cada título tiene estilo efectivo con `fontFamily == 'TitleFont'`, `fontSize` 30, `FontWeight.w300` y `color` `AppColors.ink`;
  - cada texto tiene `'BodyFont'`, 11, `FontWeight.w200` y `AppColors.inkSoft`;
  - todos tienen `decoration` nula o `TextDecoration.none`.

  Falla sin el `Material` (subrayado doble), con `TextStyle` propios (tamaño, peso o familia fijos) o con `copyWith(fontSize:…/fontWeight:…)` sobre el rol.
- 4.3 / 4.4 (botones, regla del rol) — con `oddTextTheme` y `ChoosingPlot(Plot(4, 7))`, el estilo efectivo de "Cancelar" y de "Construir acá" tiene `fontFamily == 'LabelFont'`, `fontSize` 21, `FontWeight.w100` y `color` `AppColors.ink`. Con `ChoosingPlot(Plot(15, 5))`, el de "Construir acá" (deshabilitado) tiene `'LabelFont'`, 21, `FontWeight.w100` y `AppColors.inkSoft`. Falla con el `textStyle` suelto de T10 (`fontFamily` nula, 15/800).
- Diseño (solo la tarjeta) — debajo de `PlotCard` hay exactamente un `Material` con `type == MaterialType.transparency`; los de los botones son `MaterialType.button`. Ese `Material` es ancestro del `Container` `cream` de la tarjeta (finder `card` de T9) y descendiente del `SafeArea`, y `tester.getSize` del `Material` es igual a `tester.getSize(card)`. Falla si el `Material` envuelve otra cosa que la tarjeta.
- 1.2 / 2.4 (guarda, `city_app_test.dart`) — con `pumpCityApp`, `tester.tapAt(const Offset(129.6, 352))` y `pump` dejan `ChoosingPlot(Plot(4, 7))`, y se ve "Parcela lista". Con esa tarjeta montada (con botones y el `Material` nuevo), `tester.tapAt(const Offset(200, 400))` y `pump` dejan `ChoosingPlot(Plot(7, 7))`. Ese toque cae fuera de la tarjeta, que empieza por debajo de y = 400 (ver T5). Pasa desde el principio: es de guarda, como el toque con la bienvenida montada del test de flujo de T11, que sigue pasando. Falla si el `Material` pasa a cubrir la pantalla con un tipo que absorbe toques (por ejemplo, `MaterialType.canvas` con color transparente alrededor del `Align` de `CityApp`).
- Diseño (sin regresiones):
  - los tests de T9 y T10 en `plot_card_test.dart` y los de T11 en `city_app_test.dart` pasan sin cambios en sus cuerpos: solo cambian `pumpPlotCard` (`home`, parámetro `textTheme` y `testTextTheme`) y `pumpCityApp` (`testTextTheme`), y el test de fila de T10 sigue dando alto 48 e igual ancho con `labelLarge` 15;
  - ningún test fuera del grupo `default text theme` de T13 llama a `buildAppTheme()` ni a `CityApp()` sin `textTheme`;
  - `plot_card.dart` no tiene ningún `fontSize` ni `fontWeight` (búsqueda, sin test) y sigue sin importar nada de `lib/game/` salvo `plot_selection.dart`;
  - `flutter analyze` no reporta nada.

**Decision log:**

- 2026-12-08 — Rojo: archivo nuevo `test/ui/test_text_theme.dart` con `testTextTheme` (roles 17/800, 14/600 y 15/800 en `TestFont`); `pumpPlotCard` monta `Align(alignment: Alignment.bottomCenter, child: PlotCard())` y recibe `{TextTheme textTheme = testTextTheme}`; `pumpCityApp` monta `CityApp(textTheme: testTextTheme)`. En `plot_card_test.dart`, `oddTextTheme`, el helper `effectiveStyle` (estilo del `RichText` del `Text`) y un grupo `theme roles` con cuatro tests (título de bienvenida; título, texto y etiquetas con parcela válida; título, texto y etiqueta deshabilitada con parcela inválida; un solo `Material` `transparency` alrededor de la tarjeta). En `city_app_test.dart`, la guarda "a scene tap goes through while the plot card is shown". Los cuatro tests de roles fallaron por la razón esperada y no por compilación ni por los helpers: con un test descartable se imprimió el estilo efectivo, título y texto con `monospace`, `TextDecoration.underline` y 17/`w800` o 14/`w600`; etiquetas con `fontFamily` nula y 15/`w800`. El de `Material` falló porque no había ninguno `transparency`. La guarda pasó desde el principio, como pide la tarea. Con el cambio de helpers, los tests de T9, T10 y T11 siguieron pasando — **Justificación:** criterios de T14.
- 2026-12-08 — Cuerpos de los tests de T9, T10 y T11 sin cambios (verificado con `git diff -U0`: solo cambian `pumpPlotCard`, `pumpCityApp`, imports y los tests nuevos). El test de fila de T10 sigue dando alto 48 e igual ancho con `labelLarge` 15 — **Justificación:** criterio "sin regresiones".
- 2026-12-08 — Verde, `lib/ui/plot_card.dart`: `SafeArea(child: Material(type: MaterialType.transparency, child: Container(...)))` con el `Container` de T9 igual; título con `textTheme.titleMedium?.copyWith(color: AppColors.ink)` y texto con `textTheme.bodyMedium?.copyWith(color: AppColors.inkSoft)`; `textStyle` quitado de `_buttonStyle` y comentarios actualizados (se borró "No fontFamily"). `city_app.dart` no cambia. `plot_card.dart` no tiene `fontSize` ni `fontWeight` y solo importa `plot_selection.dart` de `lib/game/` (verificado con `rg`) — **Justificación:** design.md, Regla de uso de los roles.
- 2026-12-08 — Mutación 1: `Material(color: Color(0x00000000))` (tipo `canvas`) a pantalla completa alrededor del `Align` de `CityApp`. Fallan la guarda nueva y el flujo de T11 (el toque no llega a la escena) — **Justificación:** criterio de guarda 1.2 / 2.4.
- 2026-12-08 — Mutación 2: título con `const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.ink)`. Fallan los tres tests de textos con `oddTextTheme` — **Justificación:** regla del rol.
- 2026-12-08 — Mutación 3: `textStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)` de vuelta en `_buttonStyle`. Fallan los dos tests con etiquetas (familia nula, 15/800) — **Justificación:** regla del rol en botones.
- 2026-12-08 — Mutación 4: sin el `Material` (reemplazado por `KeyedSubtree`). Falla solo el test del `Material` transparente; los de textos pasan porque los roles del tema traen `decoration: TextDecoration.none` de la tipografía base de `ThemeData`, que pisa el subrayado del respaldo. El subrayado lo vigila entonces el test de estructura — **Justificación:** dejar claro qué test cubre la falla 1.
- 2026-12-08 — Mutación 5: `titleMedium?.copyWith(color: …, fontSize: 17, fontWeight: FontWeight.w800)`. Fallan los tres tests de textos. Mutación 6: `Material` de la tarjeta con tipo `canvas` y color transparente. Falla el test del `Material` transparente. Todas las mutaciones se revirtieron — **Justificación:** criterios de T14.
- 2026-12-08 — Sin red: fuera del grupo `default text theme` de T13 ningún test llama a `buildAppTheme()` ni a `CityApp()` sin `textTheme` (verificado con `rg`) — **Justificación:** regla de T8.

**Outcome:**

- **Estado:** Hecho.
- **Tests:** 5 nuevos (4 en `test/ui/plot_card_test.dart`, grupo `theme roles`; 1 guarda en `test/ui/city_app_test.dart`); `flutter analyze` sin issues y `flutter test` 223 pasando (218 + 5).
- **Notas:** `test/ui/test_text_theme.dart` es el tema base compartido de los tests de UI. Falta repetir completa la verificación manual de T12 en el A55.
