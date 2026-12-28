# Diseño — Detalle del hábito

**Estado:** Aprobado (2026-12-22). Cambiado el 2026-12-28 por decisión del usuario: `HabitCard` sigue la pantalla del diseño (ver `HabitCard`).
**Fecha:** 2026-12-22
**Requisitos:** ./requirements.md

## Resumen

El detalle del hábito se arma en dos capas. Primero, un valor de solo lectura, `HabitDetail`, que se calcula a partir del hábito y de hoy (nombre, motivo, hora, días cumplidos, estado, porcentaje, si se cumplió hoy y si la casilla está tildada y habilitada) y se publica con `habitDetailProvider`. Nunca se guarda. Segundo, la interfaz: `HabitDrawer` (cajón con título, conteo, botón deshabilitado y tarjeta) y `HabitCard` (tarjeta del hábito), que `BottomPanel` muestra en el lugar que hoy queda vacío cuando ya existe el hábito. Si el cajón está desplegado o plegado es estado de interfaz (`habitDrawerProvider`) y no se guarda. La casilla de la tarjeta usa el mismo camino que el badge: la lógica de "tildar hoy y avisar si falla" sale de `BuildingBadgeLayer` a una función compartida.

La parte visual depende de piezas que todavía no existen en `ds_ui` (cajón, casilla, barra, tarjeta, chip). Por eso la feature se parte en dos: la lógica y los textos se hacen ya con TDD, y la interfaz queda bloqueada hasta que el usuario construya esas piezas en el DS (ver "Piezas del DS que faltan").

## Arquitectura

```
habitStoreProvider ─┐
                    ├─► habitDetailProvider ──► HabitDrawer ──► HabitCard
todayProvider ──────┘          (HabitDetail?)       │   ▲            │ onToggle
                                                    │   │            ▼
habitDrawerProvider (expandido: bool) ◄─────────────┘   │   toggleTodayOrToast(ref)
reduceMotionProvider ───────────────────────────────────┘      │            │ error
                                                               ▼            ▼
                                               HabitStore.toggleToday   toastProvider
                                                               ▲
                                    BuildingBadgeLayer ────────┘ (mismo camino)
```

- `lib/domain/`: sin cambios (`Habit`, `BuildingStage`, `stageFor`, `ReminderTime`, `Habit.goalDays`).
- `lib/game/habit/`: `HabitDetail` y `habitDetailProvider` (archivo nuevo `habit_detail.dart`).
- `lib/ui/`:
  - Textos del detalle, en funciones puras (archivo nuevo `habit_detail_texts.dart`).
  - `habitDrawerProvider` (archivo nuevo `habit_drawer_provider.dart`).
  - `toggleTodayOrToast` (archivo nuevo `habit_toggle.dart`, que sale de `BuildingBadgeLayer`).
  - `HabitDrawer` y `HabitCard` (nuevos).
  - `BottomPanel` y `BuildingBadgeLayer` (cambian).

## Componentes e interfaces

### `HabitDetail` y `habitDetailProvider` (R4: 4.1–4.11; R5: 5.4, 5.5)

- **Responsabilidad:** reunir en un solo valor todo lo que muestra la tarjeta, derivado del hábito y de hoy. Es la única fuente de "tildada", "habilitada", "cumplido hoy" y del porcentaje, tanto para la tarjeta como para el badge.
- **Interfaz:**

```dart
/// Read-only view of the habit for the detail card, derived from the habit
/// and today. Never stored.
class HabitDetail {
  factory HabitDetail.of(Habit habit, CalendarDate today);

  final String name;
  final String purpose;          // trimmed; empty when there is none
  final ReminderTime reminder;
  final int completedDays;       // 0..Habit.goalDays
  final BuildingStage stage;     // stageFor(completedDays)
  final bool completedToday;     // habit.isCompletedOn(today)
  final bool checked;            // completedToday || habit.isCompleted
  final bool toggleEnabled;      // !habit.isCompleted || completedToday

  /// completedDays / Habit.goalDays, from 0.0 to 1.0.
  double get progress;

  /// progress as a whole percentage, rounded half up: 0, 14, 29, 43, 57,
  /// 71, 86, 100.
  int get percent;
}

/// The detail of the app's habit, or null before it is created. Recomputed
/// when the habit or today changes.
final habitDetailProvider = Provider<HabitDetail?>((ref) {
  final habit = ref.watch(habitStoreProvider);
  if (habit == null) return null;
  return HabitDetail.of(habit, ref.watch(todayProvider));
});
```

- **Comportamiento:** como `todayProvider` cambia a la medianoche, `completedToday` y `checked` se recalculan solos (4.10). Las reglas de `checked` y `toggleEnabled` son las mismas que hoy calcula `BuildingBadgeLayer`; el badge pasa a leerlas de acá para que las dos casillas no se separen (5.4).
- **Depende de:** `habitStoreProvider`, `todayProvider`, dominio.

### Textos del detalle (R1: 1.2, 1.4; R4: 4.1, 4.4, 4.7–4.9, 4.11; R6: 6.1)

- **Responsabilidad:** armar cada texto de la interfaz en un solo lugar, con funciones puras que se prueban sin montar widgets.
- **Interfaz (`lib/ui/habit_detail_texts.dart`):**

```dart
const drawerTitle = 'Ver mis edificios';
const buildNewHabitLabel = 'Construir nuevo hábito';
const buildingTypeLabel = 'Edificio residencial'; // unused by the card since 2026-12-28
const viewOnMapLabel = 'Ver en el mapa';         // added 2026-12-28

/// "1 edificio" for 1, "{n} edificios" otherwise.
String buildingCountLabel(int count);

/// Stage names from context/spec.md §5.7.
String stageLabel(BuildingStage stage);

/// "Día {n} de 7 · cumplido hoy" or "Día {n} de 7 · pendiente hoy".
String dayProgressLabel(int completedDays, {required bool completedToday});

/// 24 h with two digits: "08:00", "21:30". Unused by the card since
/// 2026-12-28 (the card no longer shows the reminder).
String reminderLabel(ReminderTime reminder);

/// "57%": no space, as in the screen (see "Decisiones").
String percentLabel(int percent);

/// Screen reader label of the title row: "Ver mis edificios, 1 edificio".
String drawerTitleSemantics(int count);

/// Screen reader label of the checkbox, shared by the badge and the card:
/// "Cumplir «{name}» hoy". Replaces the literal in building_badge.dart.
String checkTodayLabel(String name);
```

- **Depende de:** dominio (`BuildingStage`, `ReminderTime`, `Habit.goalDays`).
- **Cambio (2026-12-28, decisión del usuario):** se agrega `viewOnMapLabel` ("Ver en el mapa", texto decidido por el usuario; no está en el `Content System`). `buildingTypeLabel` y `reminderLabel` dejan de usarse en la tarjeta; se dejan (y `HabitDetail` sigue teniendo `purpose` y `reminder`) hasta que el usuario decida si se borran.

### `habitDrawerProvider` (R1: 1.5; R2: 2.1–2.4)

- **Responsabilidad:** recordar si el cajón está desplegado. Es estado de interfaz, en memoria: al reabrir la app vuelve a plegado (1.5).
- **Interfaz (`lib/ui/habit_drawer_provider.dart`):**

```dart
class HabitDrawerNotifier extends Notifier<bool> {
  @override
  bool build() => false; // folded
  void expand();
  void collapse();
  void toggle();
}

final habitDrawerProvider =
    NotifierProvider<HabitDrawerNotifier, bool>(HabitDrawerNotifier.new);
```

- **Comportamiento:** tocar la casilla de la tarjeta **no** lo cambia (5.3), y el botón deshabilitado tampoco (3.2).

### `toggleTodayOrToast` (R5: 5.1, 5.2, 5.6)

- **Responsabilidad:** tildar o destildar hoy y, si el guardado falla, pedir el aviso de error. Hoy este código vive en el método privado `BuildingBadgeLayer._toggle`; pasa a una función compartida para que el badge y la tarjeta hagan exactamente lo mismo.
- **Interfaz (`lib/ui/habit_toggle.dart`):**

```dart
/// Toggles today on the habit. On HabitStorageException shows the save
/// error toast (Content System 7.9); HabitAlreadyCompletedException is
/// ignored.
Future<void> toggleTodayOrToast(WidgetRef ref);
```

- **Comportamiento:** es el mismo código de `_toggle`, sin cambios de comportamiento. `BuildingBadgeLayer` pasa a llamarla y sus tests actuales tienen que seguir pasando sin tocarlos.

### `HabitDrawer` (R1: 1.1–1.3; R2; R3; R6: 6.1, 6.3)

- **Responsabilidad:** el cajón. Plegado muestra el grab handle y la fila del título ("Ver mis edificios" y el conteo). Desplegado agrega el botón "Construir nuevo hábito" deshabilitado y la `HabitCard`. La superficie es `DsDrawer` de `ds_ui`; el toque, el arrastre y la animación son de la app (decisión del 2026-12-23, ver "Gesto y movimiento del cajón").
- **Interfaz:**

```dart
class HabitDrawer extends ConsumerWidget {
  const HabitDrawer({super.key});
  // watches habitDetailProvider, habitDrawerProvider, reduceMotionProvider
}
```

- **Comportamiento:**
  - Desplegado o plegado sale de `habitDrawerProvider`. `DsDrawer` no tiene estado propio: desplegado recibe el contenido (botón y tarjeta) como `child`; plegado, ninguno. Al plegar con animación, el contenido sigue hasta que termina el plegado (ver "Gesto y movimiento del cajón", Animación).
  - Tocar la fila del título llama a `toggle()` (2.1, 2.3). Arrastrar hacia arriba llama a `expand()` (2.2) y hacia abajo a `collapse()` (2.4).
  - El alto es el de su contenido (2.5).
  - Al desplegar y plegar el cambio de alto se anima con `DsDuration.d300` (`duration.300` del DS) al desplegar y al plegar; curva `Curves.easeOut` al desplegar y `Curves.easeIn` al plegar (`docs/design/motion.md` del DS, DR4 y DR5). El DS no tiene tokens de curva (`motion.md`, OQ1): si el DS los define, reemplazan a estas curvas de Flutter; con `Duration.zero` si `reduceMotionProvider` está encendido (2.6, 2.7).
  - El botón es `DsButton` con `onPressed: null` (3.1–3.3).
  - El conteo es 1 cuando hay detalle. El cajón no se muestra sin hábito: eso lo decide `BottomPanel`.
- **Depende de:** `DsDrawer`, `DsButton`, `HabitCard`, textos del detalle, `DsDuration` de `ds_tokens`.

### Gesto y movimiento del cajón (R2: 2.1–2.4, 2.6, 2.7; R6: 6.1, 6.3) — de la app

Decisión del usuario (2026-12-23, `context/decisions.md`): el toque, el arrastre y la animación del cajón son de la app, no de `DsDrawer`. Coincide con el DS: el encabezado del cajón no tiene comportamiento y, si una pantalla lo despliega tocando el título, ese toque y su accesibilidad son de la app (ADR 0024 del DS, regla 12), y `DsDrawer` es solo la superficie (`packages/ui_dart/README.md` del DS). Un envoltorio de gesto o de animación alrededor de `DsDrawer` no es un componente hecho a mano: la regla "`lib/ui/` no arma a mano un componente que falta" sigue valiendo (no se dibuja superficie, borde, grab handle ni encabezado propio).

- **Toque de la fila del título (2.1, 2.3, 6.1, 6.3).** `HabitDrawer` pone encima de la parte de arriba del `DsDrawer` (en un `Stack`) una banda táctil transparente: todo el ancho del cajón, desde su borde de arriba hasta el borde de abajo de la fila del encabezado, que incluye el grab handle, el título y el conteo. El borde de abajo de la banda se toma del layout real (por ejemplo, el `RenderBox` del título con una `GlobalKey`; la fila del encabezado centra el conteo con el título), nunca de un número calculado. La banda es un `Semantics(button: true, expanded: …, label: drawerTitleSemantics(1))` con un `GestureDetector(onTap: toggle)`; el título y el conteo se le pasan a `DsDrawer` dentro de `ExcludeSemantics`, así el lector lee una sola vez la fila. La banda mide al menos `DsSize.s44` de alto por cómo es el cajón (padding, grab handle y título); si midiera menos, se agranda hasta `DsSize.s44` sin tapar el contenido. El contenido desplegado (botón y tarjeta) queda fuera de la banda: tocarlo no pliega el cajón (3.2, 5.3). **Aprobado por el usuario (2026-12-23).**
- **Arrastre (2.2, 2.4).** Un `GestureDetector` con `onVerticalDragUpdate` y `onVerticalDragEnd` envuelve todo el `DsDrawer`. Suma el desplazamiento vertical del gesto y, al soltar, el signo decide: hacia arriba `expand()`, hacia abajo `collapse()` (nunca `toggle()`). No hay umbral propio: alcanza con el umbral de arrastre de Flutter, que ya separa un arrastre de un toque. El cajón no sigue al dedo durante el gesto; al soltar, anima al estado pedido. Un arrastre vertical no compite con los toques del contenido ni de la banda, porque Flutter le da el toque al reconocedor de toque si el dedo no se mueve. El arrastre se acepta desde cualquier parte del cajón, también desde el botón y la tarjeta (**aprobado por el usuario, 2026-12-23**). Riesgo a futuro: si el contenido del cajón llega a desplazarse (scroll), el arrastre compite con el desplazamiento y hay que revisarlo.
  - **Por qué no `DraggableScrollableSheet`:** mide fracciones de la pantalla (`minChildSize`/`maxChildSize`), y el cajón tiene que medir lo que ocupa su contenido (2.5); además lleva un estado de tamaño propio que habría que sincronizar con `habitDrawerProvider`, y ocupa todo el alto de su padre, lo que arriesga los toques del mapa por encima del cajón (2.8). El `GestureDetector` es lo más simple que cumple los criterios.
- **Animación (2.6, 2.7).** El cambio de alto del cajón se anima con un `AnimatedSize` alrededor del `DsDrawer`, con el hijo alineado arriba (`Alignment.topCenter`): como el cajón está pegado al borde de abajo, el `AnimatedSize` crece hacia arriba, su borde de arriba (y la fila del título) sube deslizándose y el contenido aparece desde abajo (Decision log de T21). La duración es `DsDuration.d300` y la curva `easeOut` al desplegar y `easeIn` al plegar; con "reducir movimiento" no se monta el `AnimatedSize` y el cambio se hace en el mismo frame (un `AnimatedSize` con `Duration.zero` hace fallar una aserción de Flutter; Decision log de T21).
  - **Plegado = despliegue al revés (2.6, aclarado el 2026-12-28 por el hallazgo del usuario en el A55, T24).** Al plegar, el contenido no se saca en el frame del cambio: el cajón baja con el botón y la tarjeta a la vista y se van tapando desde abajo. `AnimatedSize` solo anima cuando cambia el alto de su hijo, así que no alcanza con dejar el contenido: mientras se pliega, el hijo del `AnimatedSize` informa el alto plegado pero dibuja el cajón entero, con un `Align(alignment: Alignment.topCenter, heightFactor: altoPlegado / altoDesplegado)` (el cajón desborda hacia abajo y el recorte del `AnimatedSize`, `Clip.hardEdge` por defecto, lo tapa). Los dos altos salen del layout real (por ejemplo, el alto del cajón desplegado menos lo que hay entre el borde de abajo de la fila del encabezado, `DsDrawer.headerKey`, y el borde de abajo del contenido), como la banda del título, nunca de un número. Cuando el `AnimatedSize` termina (`onEnd`), `HabitDrawer` saca el contenido y el `Align`: el cajón ya mide el alto plegado y no salta. Si se vuelve a desplegar en medio del plegado, el contenido nunca deja de estar y el cajón crece desde donde estaba. Con "reducir movimiento" no hay `AnimatedSize` ni `onEnd`: plegado no hay contenido, en el mismo frame. Mientras se pliega, el área táctil del cajón ya es la plegada (lo que se ve por debajo no responde); no se agrega nada para cambiarlo.
  - **Resuelto (2026-12-23, aprobado por el usuario):** `DsDuration.d300` (`duration.300` del DS) al desplegar y al plegar; curva `Curves.easeOut` al desplegar y `Curves.easeIn` al plegar (`docs/design/motion.md` del DS, DR4 y DR5). El DS no tiene tokens de curva (`motion.md`, OQ1): si el DS los define, reemplazan a estas curvas de Flutter. `AnimatedSize` tiene una sola curva: `HabitDrawer` le pasa `easeOut` cuando el estado nuevo es desplegado y `easeIn` cuando es plegado. Anotado en `context/design-system.md` y `context/decisions.md`.

### `HabitCard` (R4; R5: 5.1–5.5; R6: 6.2, 6.3)

**Cambiado el 2026-12-28 por decisión del usuario:** la tarjeta sigue `sources/screenshots/Home - drawer desplegado@2x.png`, adaptada al MVP. Reemplaza el contenido anterior (encabezado con "Edificio residencial", motivo, chip con ícono como etiqueta de la barra y pie con el día y la campana con la hora; ver T10–T12 y `context/decisions.md`, 2026-12-23 y 2026-12-27).

- **Responsabilidad:** la tarjeta del hábito. No lee providers: recibe el detalle y el callback, así se prueba sola.
- **Interfaz:**

```dart
class HabitCard extends StatelessWidget {
  const HabitCard({super.key, required this.detail, required this.onToggle});
  final HabitDetail detail;
  /// null disables the checkbox (detail.toggleEnabled == false).
  final VoidCallback? onToggle;
}
```

- **Partes de `DsCard` (`outlined`):**
  - `leading`: la casilla grande `DsCheckbox` `lg` (tildada si `detail.checked`, con etiqueta "Cumplir «{hábito}» hoy"); sin cambios (T13).
  - `title`: el nombre del hábito.
  - `description`: `dayProgressLabel(detail.completedDays, completedToday: detail.completedToday)`, "Día N de 7 · cumplido hoy / pendiente hoy" (`Content System`, líneas 311–312), con el estilo que `DsCard` le da a la descripción (4.1, 4.7, 4.8).
  - `trailing`: el chip `DsBadge` con `stageLabel(detail.stage)`, **sin ícono** (4.4).
  - `child`: `DsMeter` **sin etiqueta**, con `showValue` y `valueText: percentLabel(detail.percent)`, y la barra en `detail.progress` (rango de 0 a 1) (4.5, 4.6, 4.11).
  - `footer`: `DsButton` variante `ghost`, tamaño `sm`, `onPressed: null` (deshabilitado, como "Construir nuevo hábito"), texto `viewOnMapLabel`, sin ícono. El `footer` de `DsCard` lo alinea al final (4.12).
  - El borde es `success.default` si `detail.completedToday`; si no, el de la tarjeta del DS (tono `success` / `neutral`; 4.7, 4.8). Sin cambios.
- **Ya no muestra:** "Edificio residencial", el motivo, la campana con la hora y el ícono del chip (4.1, 4.2, 4.3, 4.9). El motivo y la hora se siguen guardando y siguen en `HabitDetail`.
- **Depende de:** `DsCard`, `DsCheckbox`, `DsBadge`, `DsMeter` y `DsButton` de `ds_ui`, textos del detalle. Ya no usa íconos Lucide.

### `BottomPanel` (R1: 1.1, 1.3)

- **Cambio:** cuando ya existe el hábito devuelve `HabitDrawer` en lugar de `SizedBox.shrink()`. Sin hábito no cambia nada.

### `BuildingBadgeLayer` (R5: 5.4)

- **Cambio:** toma `checked` y `toggleEnabled` de `habitDetailProvider` y el toque llama a `toggleTodayOrToast`. Lo que se ve no cambia.

## Interfaz (UI)

- **Pantallas y flujos:** una sola pantalla, el mapa. Sin hábito, abajo sigue la tarjeta de parcela o el formulario. Con hábito, el cajón aparece plegado; se despliega y se pliega sobre el mapa, y el mapa sigue respondiendo fuera del cajón (2.8), porque `BottomPanel` ya está alineado abajo en el `Stack` de `CityApp`.
- **Estados:**
  - Sin hábito: no hay cajón.
  - Plegado y desplegado.
  - Cumplido hoy o pendiente.
  - Completado (día 7).
  - Error al guardar: el aviso que ya existe.
  - No hay estado de carga, porque el hábito se carga antes de `runApp`.
- **Componentes usados:** `Drawer`, `Button`, `Checkbox`, `Meter`, `Card` y `Badge` del DS (el 2026-12-22 la tarjeta y el chip todavía no estaban definidos; hoy son `DsCard` y `DsBadge`). Desde el 2026-12-28 la tarjeta usa también un `Button` `ghost` `sm` deshabilitado ("Ver en el mapa"). Todos se conectan desde `ds_ui`; `lib/ui/` solo los combina. El toque, el arrastre y la animación del cajón son de la app (ver "Gesto y movimiento del cajón"). Ver `context/design-system.md` (Detalle del hábito, Adopción de ds_ui).
- **Textos de interfaz:**
  - De las pantallas y del pedido del usuario: "Ver mis edificios", "1 edificio" / "{n} edificios", "Construir nuevo hábito", "Día {n} de 7 · cumplido hoy / pendiente hoy". "Edificio residencial" ya no se muestra (2026-12-28).
  - Decidido por el usuario el 2026-12-28, fuera del `Content System`: "Ver en el mapa" (`context/decisions.md`).
  - Del spec §5.7: los nombres de los estados.
  - Del `Content System` §7.9: el aviso de error.
  - Los textos que no están en el `Content System` se agregan ahí (pregunta abierta de requirements).
- **Componentes o tokens nuevos propuestos (antes de las tareas de interfaz):**
  - `context/design-system.md`:
    - La fila "Detalle del hábito" del inventario pasa a describir el cajón y la tarjeta.
    - Se agregan filas **pendiente** en "Adopción de ds_ui" para el cajón (`Drawer`), la casilla (`Checkbox`), la barra (`Meter`), la tarjeta y el chip.
    - La nota de la barra continua se marca resuelta.
  - `context/decisions.md`:
    - Barra continua con porcentaje.
    - El cajón reemplaza al "panel inferior" del spec §5.9.
    - Botón "Construir nuevo hábito" deshabilitado y sin mensaje.
    - La casilla de la tarjeta no pliega el cajón.
- **Links de diseño:** `sources/screenshots/Home - drawer plegado@2x.png` y `Home - drawer desplegado@2x.png`.

## Piezas del DS que faltan

| Pieza | En el DS | En `ds_ui` | Usa |
|---|---|---|---|
| Cajón | `Drawer` | `DsDrawer` (solo la superficie; gesto y movimiento de la app) | `HabitDrawer` |
| Casilla grande | `Checkbox` | `DsCheckbox` (`size` `lg`; sin parte de etiqueta: la pone la app) | `HabitCard` |
| Barra de progreso | `Meter` | falta | `HabitCard` |
| Tarjeta con borde de estado | no existe | falta | `HabitCard` |
| Chip de estado (sin ícono desde 2026-12-28) | `Badge` | `DsBadge` | `HabitCard` |

Las firmas de esas piezas las define el usuario al construirlas. Las tareas de `HabitDrawer` y `HabitCard` se planifican contra el comportamiento de este documento y se ajustan a la API real cuando las piezas existan, como pasó con `DsToast` (T13 de habit-checkbox).

## Modelos de datos

No hay persistencia nueva. `HabitDetail` se calcula; el hábito guardado no cambia de formato. Invariantes de `HabitDetail`:

- `0 <= completedDays <= 7` (lo garantiza `Habit`).
- `stage == stageFor(completedDays)`.
- `percent == (completedDays * 100 / 7).round()`.
- `checked` es verdadero si `completedToday` lo es.
- Si `completedDays == 7` y `!completedToday`, entonces `!toggleEnabled`.

## Flujo de datos

**Tildar desde la tarjeta (5.1, 5.3, 5.4):**

1. Con el cajón desplegado, se toca la casilla de la tarjeta, que llama a `toggleTodayOrToast(ref)`.
2. `HabitStore.toggleToday()` publica el hábito con hoy cumplido y guarda.
3. `habitDetailProvider` se recalcula: `completedToday` pasa a verdadero, sube `completedDays` y cambian `stage` y `percent`.
4. La tarjeta (casilla, texto del día, chip, porcentaje, barra y borde) y el badge se redibujan con el mismo detalle. La escena arranca la secuencia de obra como siempre.
5. `habitDrawerProvider` no cambia: el cajón sigue desplegado.

**Medianoche (4.10):** `todayProvider` publica el día nuevo, `habitDetailProvider` se recalcula con `completedToday` en falso y el texto del día y el borde cambian sin tocar nada.

## Manejo de errores

| Condición | Manejo | Requisito relacionado |
|-----------|--------|------------------------|
| Falla el guardado al tildar desde la tarjeta | `toggleToday` vuelve atrás; `toggleTodayOrToast` muestra el aviso de §7.9 | 5.6 |
| Toque en la casilla de un hábito completado otro día | La casilla está deshabilitada (`onToggle: null`) y no hace nada | 5.5 |
| Toque que cruza la medianoche en un hábito completado | `HabitAlreadyCompletedException`, ignorada como hoy | 5.5 |
| Motivo vacío o no | La tarjeta no muestra el motivo (desde 2026-12-28): mide lo mismo | 4.3 |
| Toque en "Ver en el mapa" | `DsButton` con `onPressed: null`; no hace nada | 4.12 |
| Toque en el botón deshabilitado | `DsButton` con `onPressed: null`; no hace nada | 3.2 |

## Estrategia de testing

- **Unitario (sin `ds_ui`, se hace ya):**
  - `HabitDetail.of`: N = 0..7, cumplido hoy o no, completado hoy o en otro día, motivo con espacios o vacío.
  - `percent` para N = 0..7.
  - `habitDetailProvider`: null sin hábito; se recalcula al tildar y al cambiar el día (con `clockProvider`).
  - Textos: singular y plural, los 8 estados, `dayProgressLabel` en sus dos variantes, `reminderLabel` con ceros a la izquierda.
  - `habitDrawerProvider`: arranca plegado; `expand`, `collapse` y `toggle`.
  - `toggleTodayOrToast`: aviso con guardado fallido, nada con `HabitAlreadyCompletedException`. Los tests de `BuildingBadgeLayer` siguen pasando.
- **Widgets (con las piezas de `ds_ui`):**
  - `HabitCard`: cada parte de `DsCard`, borde, que no se vean motivo, hora ni "Edificio residencial", "Ver en el mapa" deshabilitado, casilla deshabilitada, semántica y zona táctil.
  - `HabitDrawer`: plegado y desplegado, toque de la banda del título, arrastre, animación y reducir movimiento, botón deshabilitado y semántica.
  - `BottomPanel`: sin hábito, después de crearlo y con hábito.
  - Mapa tocable fuera del cajón.
- **Casos borde:** medianoche con la tarjeta visible; tildar desde la tarjeta y ver el badge tildado (y al revés); guardado que falla.
- **Integración:** verificación manual en el A55 (R7).

## Decisiones de diseño y trade-offs

- **Decisión:** `HabitDetail` como valor derivado y no como campos sueltos que cada widget calcula. — **Justificación:** el badge y la tarjeta muestran lo mismo; una sola fuente evita que se separen (5.4) y se prueba en Dart puro. — **Alternativa considerada:** que cada widget derive del `Habit`; duplica las reglas de `checked` y `toggleEnabled`.
- **Decisión:** `HabitDetail` en `lib/game/habit/` y no en `lib/domain/`. — **Justificación:** el porcentaje y "habilitada" son de presentación, no reglas del hábito; vive junto a `habitStoreProvider`. — **Alternativa considerada:** dominio; mezcla presentación con reglas de negocio.
- **Decisión:** el estado plegado o desplegado en un provider en memoria, no en el widget ni guardado. — **Justificación:** se prueba sin widgets y permite que otras partes lo lean; no guardarlo cumple 1.5. — **Alternativa considerada:** `StatefulWidget`; obliga a probar la lógica montando el cajón, que hoy no se puede (falta `ds_ui`).
- **Decisión:** extraer `toggleTodayOrToast` de `BuildingBadgeLayer`. — **Justificación:** la tarjeta tiene que hacer lo mismo que el badge, error incluido; copiarlo arriesga que se separen. — **Alternativa considerada:** duplicar el método privado.
- **Decisión:** el porcentaje se muestra pegado, "57%", como en la pantalla. — **Justificación:** sigue `Home - drawer desplegado@2x.png`. — **Alternativa considerada:** "57 %" con espacio (norma del español); se puede cambiar en `percentLabel` sin tocar nada más.
- **Decisión:** el toque, el arrastre y la animación del cajón son de la app, alrededor de `DsDrawer` (2026-12-23). — **Justificación:** el DS los deja fuera a propósito (ADR 0024 del DS, regla 12: el encabezado no tiene comportamiento; `DsDrawer` es solo la superficie). — **Alternativa considerada:** pedirlos al DS; el DS lo pospone hasta que más de una pantalla lo necesite.
- **Decisión:** arrastre con `GestureDetector` y animación con `AnimatedSize`, no `DraggableScrollableSheet`. — **Justificación:** el cajón mide su contenido (2.5) y su estado vive en `habitDrawerProvider`; la hoja arrastrable mide fracciones de pantalla y lleva su propio estado. — **Alternativa considerada:** `DraggableScrollableSheet`, que además sigue al dedo; se descarta por 2.5 y 2.8.
- **Decisión:** partir la feature; la interfaz espera a `ds_ui`. — **Justificación:** regla del usuario: los componentes salen de `ds_ui`, nunca hechos a mano en `lib/ui/`. — **Alternativa considerada:** piezas provisorias a mano; ya hubo que tirar la casilla del badge por eso.
