# Diseño — Edificio en estado 0 y badge

**Estado:** Aprobado (2026-12-10)
**Fecha:** 2026-12-10
**Requisitos:** ./requirements.md

## Resumen

El edificio se dibuja en la escena Flame como un componente del mundo (`BuildingComponent`) con su orden de dibujo por profundidad, igual que los árboles. El badge es un widget de Flutter que se superpone al juego y se ubica en pantalla a partir de la vista de cámara, que `CityGame` publica en un provider de Riverpod. Así el badge reusa el tema, Nunito, los íconos Lucide y la zona táctil de 44 px, y mantiene su tamaño con cualquier zoom. La etapa no se guarda: sale de `Habit.stage`. Todo el estilo viene de `context/design-system.md`; esta feature no agrega tokens.

## Arquitectura

```
HabitStore (Riverpod) ──► HabitSiteComponent ──► BuildingComponent (mundo Flame)
        │
        └──────────────► BuildingBadgeLayer (widget) ──► BuildingBadge
                                 ▲
CityGame._apply(view) ──► cameraViewProvider (Riverpod)
```

- `lib/game/iso/camera_math.dart`: suma `worldToScreen`, inversa pura de `screenToWorld` (Dart puro).
- `lib/game/camera/camera_view_provider.dart` (nuevo): el provider con la vista de cámara actual.
- `lib/game/building/` (nuevo): `BuildingComponent` y el dibujo del estado 0.
- `lib/ui/`: `BuildingBadge` (presentacional) y `BuildingBadgeLayer` (contenedor), en el `Stack` de `CityApp` entre el juego y `BottomPanel`.
- El dominio no cambia: `Habit.stage` y `BuildingStage` ya existen.

## Componentes e interfaces

### `worldToScreen` (R3: 3.1, 3.2)

- **Responsabilidad:** pasar un punto del mundo a coordenadas de pantalla con una vista de cámara.
- **Interfaz:**

```dart
/// Inverse of [screenToWorld].
Point<double> worldToScreen(
  Point<double> world,
  CameraView view,
  Point<double> screenCenter,
) => screenCenter + (world - view.center) * view.zoom;
```

- **Depende de:** `CameraView`.

### `cameraViewProvider` (R3: 3.3)

- **Responsabilidad:** exponer la vista de cámara actual (centro y zoom) a la interfaz.
- **Interfaz:**

```dart
class CameraViewNotifier extends Notifier<CameraView> {
  @override
  CameraView build(); // initial: map center, MapConfig.initialZoom
  void set(CameraView view);
}

final cameraViewProvider =
    NotifierProvider<CameraViewNotifier, CameraView>(CameraViewNotifier.new);
```

- **Depende de:** `CameraView`, `MapConfig`.
- **Cambio en `CityGame`:** `_apply(view)` es el único lugar que mueve la cámara (arrastre, pellizco, rueda, centrado inicial y centrado en la parcela); además de actualizar el `viewfinder`, llama a `ref.read(cameraViewProvider.notifier).set(view)`.

### `BuildingComponent` (R1: 1.2–1.5)

- **Responsabilidad:** dibujar el edificio de una parcela en la etapa que recibe. En esta feature solo existe el dibujo del estado 0.
- **Interfaz:**

```dart
class BuildingComponent extends PositionComponent {
  BuildingComponent({required Plot plot, required BuildingStage stage});
  // position: world point of the plot diamond center (sprite anchor).
  // priority: depthPriority(plot center in tiles).
}
```

- **Dibujo del estado 0:** un `Picture` grabado una vez (mismo patrón que `DecorPictures`), anclado al centro del rombo. Elementos según "Base y altura" y "Estados del edificio" de `context/design-system.md`: rombo 2×2 de 128×64 px con `lotGrass` y franjas `lotGrassStripe`, plataforma de 2 px con `plotSideLight` y `plotSideShadow`; 4 estacas (`trunk`/`trunkShadow`) con banderines `orange`; cinta entre las estacas alternando `orange` y `cream`; cartel de obra al frente. Las proporciones siguen el artboard "Etapas de obra" (`sources/screenshots/Etapas de obra@2x.png`). Los tokens que falten en `SceneColors` (`lotGrass`, `lotGrassStripe`, `plotSideLight`, `plotSideShadow`) se transcriben desde el DS, donde ya existen. Si hiciera falta un color que el DS no tiene, primero se agrega al DS y se anota en `decisions.md`.
- **Depende de:** `Plot`, `BuildingStage`, `SceneColors`, `depthPriority`, `tileToWorld`.

### `HabitSiteComponent` (R1: 1.2, 1.3)

- **Cambio:** cuando el hábito pasa de `null` a existir, además de `clearPlot` y `centerOnPlot`, agrega `BuildingComponent(plot: habit.plot, stage: habit.stage)` al mundo. Si al montarse ya hay un hábito (app reabierta), lo agrega en `onMount`.

### `BuildingBadge` (R2: 2.2–2.6)

- **Responsabilidad:** dibujar el badge. Presentacional, sin Riverpod.
- **Interfaz:**

```dart
class BuildingBadge extends StatelessWidget {
  const BuildingBadge({
    required this.name,
    required this.stageLabel,
    required this.stageIcon,
    required this.checked,
    this.onToggle, // null: the checkbox does nothing (this feature)
  });
}
```

- **Estilo:** "Badge del edificio" y "Badge de etapa" de `context/design-system.md`. Casilla de 32×32 (`radius.8`) dentro de una zona táctil de 44×44; nombre 14/700 en una sola línea con `TextOverflow.ellipsis` dentro de un ancho máximo; debajo, pill `brand.subtle` con ícono de 16 en `text.default` y texto 12/700.

### `BuildingBadgeLayer` (R2: 2.1, 2.2; R3: 3.2–3.5)

- **Responsabilidad:** decidir si hay badge y dónde va.
- **Interfaz:** `class BuildingBadgeLayer extends ConsumerWidget`.
- **Comportamiento:** sin hábito devuelve un widget vacío. Con hábito: toma la vista de `cameraViewProvider` y el tamaño disponible (`LayoutBuilder`, centro = tamaño / 2), calcula el ancla `worldToScreen(centro de la parcela − (0, 128), vista, centro)` y ubica el `BuildingBadge` con su borde inferior en el ancla y centrado en horizontal (`Positioned` + `FractionalTranslation(-0.5, -1)`). Pasa `name`, la etiqueta y el ícono de la etapa (`stageLabel`: estado 0 → "Parcela marcada", ícono `flag`), `checked: false` y `onToggle: null`. Si el ancla queda fuera de pantalla, el badge se dibuja igual fuera de la vista y el `Stack` lo recorta.

## Interfaz (UI)

- **Pantallas y flujos:** la escena del mapa. Con hábito, el badge flota sobre la parcela. El formulario y la tarjeta de parcela (`BottomPanel`) quedan encima del badge.
- **Estados:** sin hábito → sin edificio ni badge. Con hábito → estado 0 y badge con la casilla vacía.
- **Componentes usados:** Badge del edificio y Badge de etapa (`context/design-system.md`); ícono Lucide `flag` (`decisions.md`, 2026-12-10).
- **Componentes o tokens nuevos propuestos:** ninguno.
- **Links de diseño:** `sources/screenshots/Etapas de obra@2x.png`.

## Modelos de datos

Sin cambios en el dominio ni en el guardado. La etapa se calcula con `Habit.stage`. La etiqueta y el ícono de cada etapa viven en `lib/ui/` (texto de interfaz), con un mapa `BuildingStage → (label, icon)` que en esta feature solo necesita el estado 0.

## Flujo de datos

1. **Crear el hábito (1.2, 2.2):** "Empezar obra" → `HabitStore` guarda → `HabitSiteComponent` escucha el cambio → `clearPlot`, `centerOnPlot` (→ `_apply` → `cameraViewProvider`) y agrega el `BuildingComponent`. A la vez, `BuildingBadgeLayer` ve el hábito y la vista nueva, y dibuja el badge sobre la parcela.
2. **Reabrir la app (1.3, 4.2):** `main` carga el hábito → `CityGame.onLoad` aplica `centeredOnPlot` (→ provider) → `HabitSiteComponent` agrega el edificio al montarse → la capa dibuja el badge.
3. **Mover el mapa (3.3, 3.4):** arrastre, pellizco o rueda → `_apply` → provider → la capa se reconstruye y recalcula la posición. El tamaño del badge no depende del zoom.

## Manejo de errores

| Condición | Manejo | Requisito relacionado |
|-----------|--------|------------------------|
| No hay hábito | Ni edificio ni badge | 1.1, 2.1 |
| Nombre que no entra en el ancho máximo | Una línea con "…" | 2.5 |
| Toque en la casilla | `onToggle` es `null`: no pasa nada | 2.4 |
| Ancla fuera de pantalla | El badge queda fuera de la vista, sin fijarse a los bordes | 3.5 |
| `_apply` en `onLoad` actualiza el provider mientras se construye el árbol de widgets | Riverpod no permite cambiar un provider durante un build. Si pasa, la publicación se difiere hasta después del build (`Future.microtask`); lo cubre un test de arranque con hábito guardado | 1.3, 3.3 |
| Etapa distinta de 0 (no ocurre todavía) | El dibujo y la etiqueta solo cubren el estado 0; los demás llegan con la feature siguiente | 1.4 |

## Estrategia de testing

- **Unitario (Dart puro):** `worldToScreen` con zoom 1, 0,5 y 2,5, y la ida y vuelta con `screenToWorld` (3.1).
- **Provider:** `cameraViewProvider` arranca con el centro del mapa y el zoom inicial, y `set` cambia el valor. `CityGame` lo actualiza al arrastrar y al centrar en la parcela (3.3).
- **Escena:** `BuildingComponent` queda en el centro del rombo y con la `priority` de `depthPriority`; `HabitSiteComponent` lo agrega al crear el hábito y al montarse con un hábito guardado, y no lo agrega sin hábito (1.1–1.3, 1.5). El dibujo del estado 0 se verifica a mano (1.4).
- **Widgets:** `BuildingBadge` muestra el nombre, "Parcela marcada", el ícono `flag` y la casilla vacía; la zona táctil mide al menos 44×44; con un nombre de 24 caracteres anchos queda en una línea con "…"; tocar la casilla no cambia nada (2.2–2.5). `BuildingBadgeLayer` no muestra nada sin hábito, y con hábito ubica el badge en el ancla calculada y lo mueve cuando cambia el provider, con el mismo tamaño en cualquier zoom (2.1, 3.2–3.5).
- **Manual en el A55:** dibujo del estado 0 contra el lienzo (1.4, 2.6), badge que sigue al mapa, 60 fps en `--profile` (4.1) y cerrar y reabrir la app (4.2).

## Decisiones de diseño y trade-offs

- **Decisión:** badge como widget de Flutter superpuesto — **Justificación:** reusa tema, tipografía, íconos y zona táctil; tamaño constante con el zoom; widget tests — **Alternativa considerada:** componente de Flame, descartada porque obliga a dibujar texto y sombra a mano y la casilla quedaría por debajo de 44 px a 0,5×.
- **Decisión:** `CityGame` publica la vista en un provider desde `_apply` — **Justificación:** un único punto de cambio de cámara, y la capa no conoce a Flame — **Alternativa considerada:** que la capa lea el `viewfinder` del juego, descartada porque acopla la interfaz a Flame y no avisa los cambios.
- **Decisión:** ancla fija 128 px por encima del centro de la parcela — **Justificación:** es la altura máxima del encuadre, así el badge no salta cuando crezca el edificio — **Alternativa considerada:** ancla según la altura de cada etapa, descartada porque mueve el badge en cada avance.
- **Decisión:** `priority` del edificio con `depthPriority` del centro de la parcela — **Justificación:** misma regla que los árboles; el centro es un buen representante de la parcela 2×2 — **Alternativa considerada:** dividir el edificio en partes con prioridades distintas, descartada (YAGNI para un solo edificio).
