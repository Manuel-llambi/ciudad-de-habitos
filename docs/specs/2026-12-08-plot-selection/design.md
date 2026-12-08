# Diseño — Selección de parcela y validez

**Estado:** Aprobado (2026-12-08)
**Fecha:** 2026-12-08
**Requisitos:** ./requirements.md

## Resumen

Un toque en la escena se traduce de pantalla a mundo y de mundo a tile con la matemática que ya existe (`screenToWorld`, `worldToTile`). Después, dos funciones de Dart puro deciden la parcela (`plotAt`, centrada en la esquina de tile más cercana) y su validez (`isPlotValid`, que solo mira los límites del mapa). La selección vive en un `Notifier` de Riverpod con tres estados (`NoPlot`, `ChoosingPlot`, `ConfirmedPlot`), y ese estado es el único puente entre la escena y la interfaz, a través de `flame_riverpod` (`context/decisions.md`). La escena dibuja la parcela fantasma por encima de los árboles. La interfaz suma una sola tarjeta inferior sobre el `GameWidget` (`PlotCard`), que cambia de contenido según el estado: cartel de bienvenida, parcela lista o parcela inválida, siguiendo las pantallas de `sources/screenshots/`. Esta es la primera feature con widgets, así que también crea `AppColors` y el tema (Nunito vía `google_fonts`). Colores, radios, sombras y tipografía salen de `context/design-system.md`.

## Arquitectura

```
toque ──► CityGame.onTapUp (TapDetector)
            │ screenToWorld → worldToTile → plotAt
            ▼
        plotSelectionProvider.notifier.select(plot)
            │
            ▼
   PlotSelectionState (NoPlot | ChoosingPlot | ConfirmedPlot)
      │                         │
      │ ref.listen (escena)     │ ref.watch (interfaz)
      ▼                         ▼
 GhostPlotComponent        CityApp: Stack[ RiverpodAwareGameWidget,
 (rombo + ícono,                        PlotCard ]
  priority sobre los árboles)           │ botones
                                        ▼
                               notifier.confirm() / cancel()
```

- `lib/game/plot/plot_placement.dart`: Dart puro (solo `dart:math`, `lib/domain/plot.dart` y `MapConfig`).
- `lib/game/plot/plot_selection.dart`: estado y `Notifier` (depende de Riverpod, sin Flame ni widgets).
- `lib/game/plot/ghost_plot_component.dart`: componente Flame.
- `lib/ui/`: `app_colors.dart`, `app_theme.dart`, `plot_card.dart`; se modifica `city_app.dart`.
- Ni `lib/ui/` importa componentes de `lib/game/` ni al revés. La única excepción es `plot_selection.dart`, que leen los dos lados porque es el estado compartido.

## Componentes e interfaces

### MapConfig (`lib/game/map_config.dart`, modificado) — Req. 3.1–3.3

```dart
static const int plotSize = 2; // lado de la parcela, en tiles
```

`plot_clearing.dart` reemplaza su `_plotSide` privado por `MapConfig.plotSize`, para tener una sola fuente.

### Ubicación y validez (`lib/game/plot/plot_placement.dart`) — Req. 2.1, 2.2, 3.1–3.5

```dart
/// Plot centered on the tile corner nearest to [tile]: that corner minus 1
/// on each axis. Uses Dart's round() (halves round away from zero).
Plot plotAt(Point<double> tile) =>
    Plot(tile.x.round() - 1, tile.y.round() - 1);

/// True if the whole plot lies inside the map. Decor does not matter (3.5).
bool isPlotValid(Plot plot) =>
    plot.x >= 0 && plot.y >= 0 &&
    plot.x + MapConfig.plotSize <= MapConfig.size &&
    plot.y + MapConfig.plotSize <= MapConfig.size;
```

Ejemplos: `plotAt((5.4, 7.6))` da `Plot(4, 7)` (2.1) y `plotAt((5.5, 3.0))` da `Plot(5, 2)` (2.2). Un toque sobre el fondo, por ejemplo en el tile (−3; 20), da una parcela fuera del mapa, que es inválida pero existe (3.4).

### Selección (`lib/game/plot/plot_selection.dart`) — Req. 1, 2.3, 2.4, 4.5, 5.1–5.3

```dart
sealed class PlotSelectionState { const PlotSelectionState(); }

final class NoPlot extends PlotSelectionState { const NoPlot(); }

final class ChoosingPlot extends PlotSelectionState {
  const ChoosingPlot(this.plot);
  final Plot plot;
  bool get isValid => isPlotValid(plot);
}

final class ConfirmedPlot extends PlotSelectionState {
  const ConfirmedPlot(this.plot);
  final Plot plot;
}
// == y hashCode por valor en los tres, para los tests.

class PlotSelection extends Notifier<PlotSelectionState> {
  @override
  PlotSelectionState build() => const NoPlot();

  /// NoPlot or ChoosingPlot → ChoosingPlot(plot). Ignored when confirmed (5.3).
  void select(Plot plot);

  /// ChoosingPlot → NoPlot. Ignored otherwise.
  void cancel();

  /// Valid ChoosingPlot → ConfirmedPlot. Invalid or other states: no change (5.2).
  void confirm();
}

final plotSelectionProvider =
    NotifierProvider<PlotSelection, PlotSelectionState>(PlotSelection.new);
```

Las reglas (no confirmar una parcela inválida, ignorar toques después de confirmar) viven acá y no en la escena ni en los botones. Así un botón deshabilitado o un toque fuera de lugar no pueden saltearlas.

### CityGame (`lib/game/city_game.dart`, modificado) — Req. 2.3–2.5

- Suma `TapDetector` y `RiverpodGameMixin` a la clase (`... with ScaleDetector, ScrollDetector, TapDetector, RiverpodGameMixin`).
- `onTapUp(TapUpInfo info)`: `screenToWorld(_toPoint(info.eventPosition.widget), _currentView, _screenCenter)` → `worldToTile` → `plotAt` → `ref.read(plotSelectionProvider.notifier).select(plot)`. No mira el estado: la regla de 5.3 la aplica `select`.
- `onLoad` agrega un `GhostPlotComponent` al `world`.
- Arrastre, pellizco y rueda no cambian (2.5). Que Flutter reparta bien el gesto entre `TapDetector` y `ScaleDetector` se verifica en la primera tarea (ver Riesgos).

### GhostPlotComponent (`lib/game/plot/ghost_plot_component.dart`) — Req. 3.1, 3.2, 3.6, 5.1

```dart
class GhostPlotComponent extends PositionComponent
    with HasVisibility, RiverpodComponentMixin {
  // priority = ghostPriority (por encima de cualquier depthPriority del mapa)
  // onMount: addToGameWidgetBuild(() => ref.listen(plotSelectionProvider, ...))
  //   NoPlot        → isVisible = false
  //   ChoosingPlot  → visible, plot, isValid según el estado
  //   ConfirmedPlot → visible, plot, isValid = true
  @visibleForTesting Plot? get plot;
  @visibleForTesting bool get isValid;
  @visibleForTesting Path get outline; // rombo en coordenadas de mundo
}
```

- **Geometría:** el rombo une `tileToWorld` de (x, y), (x + 2, y), (x + 2, y + 2) y (x, y + 2), que es la base de 128×64 px de design-system.md (Base y altura).
- **Prioridad:** `ghostPriority = 1000000`, mayor que el máximo de `depthPriority` (que ronda 32 000 para x + y = 32) (3.6).
- **Dibujo** (design-system.md, Parcela fantasma, y `sources/screenshots/Parcela válida@2x.png` y `Parcela inválida@2x.png`): relleno del color al 35 %, borde de 2 px del mismo color y, en el centro del rombo, un círculo relleno del color de 24 px de diámetro con el ícono en `cream` (check si es válida, cruz si no), con trazo de 3 px y puntas redondeadas. Ver Componentes nuevos propuestos.
- **Colores:** `SceneColors.plotValid` (`#2A7F47`, igual a `green`) y `SceneColors.plotInvalid` (`#D6452F`, igual a `coral`). El `cream` del ícono ya está en `SceneColors` (flores). Se agregan a `SceneColors` porque la escena no importa `AppColors` (design-system.md, Tokens).

### AppColors y tema (`lib/ui/app_colors.dart`, `lib/ui/app_theme.dart`) — Req. 1.1, 4

- `abstract final class AppColors`: los 9 tokens del "Núcleo de la interfaz" (`orange`, `ink`, `inkSoft`, `peach`, `cream`, `green`, `coral`, `checkboxBorder`, `progressTrack`), con los valores tal cual design-system.md.
- `abstract final class AppShapes`: `radiusButton = 14`, `radiusCard = 22`, `touchTarget = 44`. Solo los que usa esta feature.
- `ThemeData buildAppTheme({TextTheme? textTheme})`: `ColorScheme` según design-system.md (Tokens) y `textTheme` en Nunito. Por defecto usa `GoogleFonts.nunitoTextTheme()` con los roles tipográficos de esta feature reemplazados por estilos armados con `GoogleFonts.nunito(fontSize: …, fontWeight: …)`, así cada peso baja su propio archivo:
  - `titleMedium`: 17/800 (título de la tarjeta; "Título de ventana inferior" en design-system.md);
  - `bodyMedium`: 14/600 (texto de la tarjeta; "Cuerpo");
  - `labelLarge`: 15/800 (botones; "Botón").

  Los tests pasan un `TextTheme` base para no depender de la red.
- **Regla de uso de los roles:** los widgets toman el estilo del rol del tema (`Theme.of(context).textTheme.<rol>`) y solo le cambian el color. Nunca cambian el peso ni el tamaño con `copyWith` o con un `TextStyle` propio: `google_fonts` nombra la familia con el peso adentro (por ejemplo `Nunito_regular`), y otro peso sale como negrita sintética del archivo cargado. Los demás roles de la tabla de Tipografía se agregan cuando una feature los use.
- **Dependencia nueva:** `google_fonts`. Como baja la fuente en tiempo de ejecución, se agrega `<uses-permission android:name="android.permission.INTERNET"/>` al `AndroidManifest.xml` de `main`: hoy solo está en `debug` y `profile`, y sin el permiso la versión release caería siempre a la fuente del sistema.

### PlotCard (`lib/ui/plot_card.dart`) — Req. 1, 4, 5.1

- **Responsabilidad:** la tarjeta inferior, con un contenido distinto por estado. Es un `ConsumerWidget` que hace `ref.watch(plotSelectionProvider)`.
- **Contenido por estado:**

| Estado | Círculo (48 px) | Título (17/800 `ink`) | Texto (14/600 `inkSoft`) | Botones |
|---|---|---|---|---|
| `NoPlot` | `peach` con ícono de ubicación `ink` | "Elegí una parcela para construir tu hábito" | — | — |
| `ChoosingPlot` válida | `green` con check `cream` | "Parcela lista" | "Tocá otro lugar si querés moverla." | "Cancelar" + "Construir acá" habilitado |
| `ChoosingPlot` inválida | `coral` con "!" `cream` | "Esa parcela se sale del terreno" | "Tocá un lugar más adentro para construir tu hábito." | "Cancelar" + "Construir acá" deshabilitado |
| `ConfirmedPlot` | — | — | — | — (la tarjeta no se ve: `SizedBox.shrink()`) |

- **Tarjeta:** fondo `cream`, radio 22, sombra de tarjeta `0 6px 18px rgba(138, 90, 43, 0.12)`, padding de 20. Va abajo, dentro de `SafeArea`, con margen de 16 a los lados y abajo. El círculo y el texto van en fila con separación de 16, y los botones debajo, con separación de 16 respecto del texto.
- **Botones:** dos del mismo ancho, en fila con separación de 12, alto 48 (mínimo 44), radio 14 y texto 15/800.
  - "Cancelar" a la izquierda: fondo `peach`, texto `ink`. Llama a `cancel()`.
  - "Construir acá" a la derecha: fondo `orange`, texto `ink` y sombra de botón principal `0 6px 16px rgba(214, 100, 20, 0.35)`. Llama a `confirm()`.
  - Deshabilitado (`onPressed: null`): fondo `progressTrack`, texto `inkSoft` y sin sombra.
- **Íconos:** el de ubicación es `Icons.location_on_outlined` de Material, de 24 px. El check y el "!" son `Icons.check_rounded` y `Icons.priority_high_rounded`, también de 24 px.
- **Para tests:** cada estado se identifica por sus textos, y el botón por `find.widgetWithText`.

### CityApp (`lib/ui/city_app.dart`, modificado) — Req. 1, 4

- `runApp(ProviderScope(child: CityApp()))` en `main.dart`.
- `CityApp({TextTheme? textTheme})`: el parámetro opcional se pasa a `buildAppTheme(textTheme: textTheme)`, así los tests de `CityApp` no dependen de la red. En producción va `null` y queda Nunito.
- `MaterialApp(theme: buildAppTheme(textTheme: textTheme), home: Stack(children: [RiverpodAwareGameWidget(key: _gameKey, game: _game), Align(alignment: Alignment.bottomCenter, child: PlotCard())]))`. El juego y la `GlobalKey` se crean una sola vez, como hoy.

## Interfaz (UI)

- **Pantallas y flujos:** una sola pantalla (la escena). El flujo es: tarjeta de bienvenida → toque → parcela con la tarjeta "Parcela lista" o "Esa parcela se sale del terreno" → "Cancelar" (vuelve la bienvenida) o "Construir acá" (parcela confirmada, sin tarjeta).
- **Estados:** los de la tabla de `PlotCard`. No hay estados de carga ni de error de red: si Nunito no baja, `google_fonts` cae a la fuente del sistema.
- **Componentes usados:** Cartel de bienvenida, Parcela fantasma y Botones de parcela (`context/design-system.md`, Inventario de componentes).
- **Componentes o tokens nuevos propuestos** (se agregan a `context/design-system.md` y se anotan en `context/decisions.md` antes de implementar):
  - **Tarjeta de parcela:** el cartel de bienvenida y los botones de parcela pasan a ser una sola tarjeta inferior con círculo de ícono, título, texto y botones (tabla de `PlotCard`). Reemplaza el texto "Tocá el terreno para elegir dónde construir" por "Elegí una parcela para construir tu hábito".
  - **Botón principal deshabilitado:** fondo `progressTrack`, texto `inkSoft`, sin sombra.
  - **Ícono de la parcela fantasma:** círculo de 24 px del color de la parcela con check o cruz `cream`. Reemplaza "ícono de check o cruz" sin más detalle.
  - **Tokens de escena** `plotValid` y `plotInvalid` (copias de `green` y `coral` del lado de la escena).
  - **Nunito vía `google_fonts`** y el permiso `INTERNET` en release.
- **Links de diseño:** `sources/screenshots/Primera vista del terreno@2x.png`, `Parcela válida@2x.png` y `Parcela inválida@2x.png`. El título del mapa que se ve arriba queda fuera de alcance. En `Parcela válida@2x.png` el fantasma ocupa un solo tile; se toma como un detalle del boceto y se mantiene el 2×2 del spec.

## Modelos de datos

No se persiste nada: la parcela confirmada la guarda la feature siguiente junto con el hábito. Invariantes:

- `ChoosingPlot.isValid` se deriva siempre de `isPlotValid(plot)`; nunca se guarda aparte.
- `ConfirmedPlot.plot` siempre es válida (solo se llega desde una `ChoosingPlot` válida).
- Desde `ConfirmedPlot` no hay transiciones en esta feature.

## Flujo de datos

**Elegir y confirmar (2.1, 2.3, 3.1, 4.1, 4.3, 5.1):**

1. Con `NoPlot`, se ve el cartel. Se toca la pantalla en el punto P.
2. `CityGame.onTapUp` calcula P → mundo → tile (5,4; 7,6) → `Plot(4, 7)` y llama a `select`.
3. El estado pasa a `ChoosingPlot(Plot(4, 7))`, que es válida.
4. El fantasma recibe el cambio por `ref.listen`, se hace visible y dibuja el rombo verde con check. `PlotCard` pasa de la bienvenida a "Parcela lista", con "Construir acá" habilitado.
5. "Construir acá" → `confirm()` → `ConfirmedPlot(Plot(4, 7))`. La tarjeta desaparece y el fantasma sigue verde.

**Parcela inválida y cancelar (3.2, 3.4, 4.4, 4.5, 1.3):**

1. Un toque sobre el fondo da `ChoosingPlot` inválida: fantasma rojo con cruz y la tarjeta "Esa parcela se sale del terreno", con "Construir acá" deshabilitado.
2. "Cancelar" → `NoPlot`: el fantasma se oculta y la tarjeta vuelve a la bienvenida.

## Manejo de errores

| Condición | Manejo | Requisito relacionado |
|-----------|--------|------------------------|
| Toque fuera del mapa | Se muestra la parcela, inválida | 3.2, 3.4 |
| `confirm()` con parcela inválida | No cambia el estado | 5.2 |
| `confirm()` o `cancel()` sin parcela | No cambia el estado | 4.5, 5.2 |
| Toque con parcela confirmada | `select` lo ignora | 5.3 |
| Arrastre o pellizco | Lo resuelve el gesture arena: no hay `onTapUp` | 2.5 |
| Toque justo a mitad de camino entre esquinas | `round()` redondea alejándose del cero; es determinista | 2.2 |
| Nunito no disponible (sin red) | `google_fonts` usa la fuente del sistema | — |
| Tests sin red | Los widgets se prueban con un `TextTheme` base (`buildAppTheme(textTheme: ...)`) | — |

## Estrategia de testing

- **Unitario (Dart puro):**
  - `plotAt`: el ejemplo de 2.1, toques cerca de cada esquina de un tile, el punto medio de 2.2 y coordenadas negativas.
  - `isPlotValid`: las 4 esquinas de 3.3, los orígenes −1 y 15 en cada eje (3.2), un toque lejano (3.4) y una parcela con árboles encima (3.5).
- **Unitario (`ProviderContainer`):** todas las transiciones de `PlotSelection`: `select` desde cada estado, `cancel`, `confirm` válida e inválida, y mover la parcela (2.4, 4.5, 5.1–5.3).
- **Escena (`testWidgets` con `ProviderScope` y `RiverpodAwareGameWidget`):**
  - Un `tapAt` en un punto de pantalla conocido, con la cámara en una posición y un zoom fijados, deja el `ChoosingPlot` esperado (2.3); se repite con otro zoom.
  - Un `drag` no cambia la selección (2.5).
  - El fantasma se ve u oculta y cambia de validez según el estado (3.1, 3.2, 5.1); su `priority` es mayor que la de cualquier `DecorComponent` (3.6).
  - Con la parcela confirmada, los árboles de la parcela siguen en el `world` (5.4).
- **Widgets (`PlotCard`):**
  - Con `NoPlot` se ve la bienvenida y no hay botones (1.1, 4.2).
  - Con `ChoosingPlot` válida se ven "Parcela lista" y los dos botones, con "Construir acá" habilitado (1.2, 4.1, 4.3).
  - Con `ChoosingPlot` inválida se ve "Esa parcela se sale del terreno" y "Construir acá" está deshabilitado (4.4).
  - Con `ConfirmedPlot` no se ve nada (1.4, 4.2).
  - "Cancelar" vuelve a la bienvenida y "Construir acá" confirma (1.3, 4.5, 5.1).
- **Manual en el A55:** que el toque no compita con el arrastre ni con el pellizco, que la parcela aparezca bajo el dedo con zoom de 0,5×, 1× y 2,5×, y que se vea Nunito. Lo que falle se registra como tarea nueva.

## Riesgos

- **`TapDetector` junto a `ScaleDetector`:** la primera tarea de la escena verifica que Flame acepte combinarlos y que un toque no mueva la cámara. Si falla, el plan B es detectar el toque dentro de `ScaleDetector`: un gesto de un dedo, corto y con poco movimiento, cuenta como toque. Eso se anota en el Decision log.
- **`TapDetector` está deprecado en Flame 1.38.2** (`@Deprecated('Use TapCallbacks instead')`). Se usa igual, con `// ignore: deprecated_member_use` y el motivo anotado, porque `TapCallbacks` vive en los componentes, y el diseño de map-camera ya descartó mezclar detectores del `Game` con callbacks de componentes. Si se aplica el plan B, no hace falta ni el `TapDetector` ni el `ignore`. Migrar todos los gestos a callbacks de componentes queda para cuando Flame elimine los detectores.
- **`flame_riverpod`:** esta es la primera vez que se usa. La misma tarea verifica `RiverpodGameMixin`, `RiverpodComponentMixin` y `RiverpodAwareGameWidget` con la versión instalada (5.5.5), además de cómo probarlos en `testWidgets`.

## Decisiones de diseño y trade-offs

- **Decisión:** las reglas de selección viven en el `Notifier`. — **Justificación:** hay una sola fuente de verdad que se testea sin pantalla, y un botón o un toque no pueden saltearlas. — **Alternativa considerada:** que la escena ignore los toques con parcela confirmada. Se descartó porque duplica la regla.
- **Decisión:** `flame_riverpod` como puente entre escena y estado. — **Justificación:** es la decisión vigente en `decisions.md` y mantiene a la escena y a la interfaz sin importarse entre sí. — **Alternativa considerada:** callbacks y setters en `CityGame` conectados desde un widget. Son más fáciles de testear con un juego suelto, pero se apartan de la decisión del stack.
- **Decisión:** el fantasma es un solo componente que se muestra u oculta, en lugar de crearlo y borrarlo. — **Justificación:** es más simple y no genera trabajo por cada toque. — **Alternativa considerada:** agregarlo y quitarlo del `world` en cada cambio de estado.
- **Decisión:** Nunito vía `google_fonts` (elegido por el usuario). — **Justificación:** no hay archivos de fuente que mantener. — **Costo aceptado:** necesita red la primera vez y el permiso `INTERNET` en release; los tests usan un `TextTheme` base.
- **Decisión:** los roles tipográficos viven en el tema, con un `GoogleFonts.nunito(fontWeight: …)` por peso, y los widgets solo cambian el color (2026-12-08, tras la primera pasada de T12). — **Justificación:** con `GoogleFonts.nunitoTextTheme()` más `copyWith(fontWeight: …)` el 800 salía como negrita sintética de la regular. — **Alternativa considerada:** empaquetar Nunito en `assets/fonts/`; se descartó para mantener la elección de `google_fonts`.
- **Decisión:** una sola tarjeta inferior para bienvenida, parcela válida e inválida. — **Justificación:** es lo que muestran las pantallas de `sources/screenshots/`, y la interfaz no salta de lugar entre estados. — **Alternativa considerada:** cartel arriba y botones abajo (la propuesta del brainstorming), reemplazada por las pantallas del usuario.
- **Decisión:** el fantasma se dibuja por encima de los árboles. — **Justificación:** la parcela nunca queda tapada (3.6). — **Alternativa considerada:** intercalarlo por profundidad. Se descartó porque un árbol delante taparía el rombo justo cuando se está eligiendo.
