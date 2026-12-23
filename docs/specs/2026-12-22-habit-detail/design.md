# Diseño — Detalle del hábito

**Estado:** Aprobado (2026-12-22)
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
const buildingTypeLabel = 'Edificio residencial';

/// "1 edificio" for 1, "{n} edificios" otherwise.
String buildingCountLabel(int count);

/// Stage names from context/spec.md §5.7.
String stageLabel(BuildingStage stage);

/// "Día {n} de 7 · cumplido hoy" or "Día {n} de 7 · pendiente hoy".
String dayProgressLabel(int completedDays, {required bool completedToday});

/// 24 h with two digits: "08:00", "21:30".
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

### `HabitDrawer` (R1: 1.1–1.3; R2; R3; R6: 6.1, 6.3) — bloqueado por `ds_ui`

- **Responsabilidad:** el cajón. Plegado muestra el grab handle y la fila del título ("Ver mis edificios" y el conteo). Desplegado agrega el botón "Construir nuevo hábito" deshabilitado y la `HabitCard`.
- **Interfaz:**

```dart
class HabitDrawer extends ConsumerWidget {
  const HabitDrawer({super.key});
  // watches habitDetailProvider, habitDrawerProvider, reduceMotionProvider
}
```

- **Comportamiento:**
  - Tocar la fila del título llama a `toggle()` (2.1, 2.3). Arrastrar hacia arriba llama a `expand()` (2.2) y hacia abajo a `collapse()` (2.4).
  - El alto es el de su contenido (2.5).
  - Al desplegar y plegar se desliza con la duración del `Drawer` del DS, o con `Duration.zero` si `reduceMotionProvider` está encendido (2.6, 2.7).
  - El botón es `DsButton` con `onPressed: null` (3.1–3.3).
  - El conteo es 1 cuando hay detalle. El cajón no se muestra sin hábito: eso lo decide `BottomPanel`.
- **Depende de:** cajón de `ds_ui` (falta), `DsButton`, `HabitCard`, textos del detalle.

### `HabitCard` (R4; R5: 5.1–5.5; R6: 6.2, 6.3) — bloqueado por `ds_ui`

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

- **Contenido, de arriba hacia abajo:**
  - Encabezado: la casilla grande (tildada si `detail.checked`, con etiqueta "Cumplir «{hábito}» hoy"), el nombre y debajo "Edificio residencial".
  - El motivo, que no se dibuja si está vacío (4.2, 4.3).
  - El chip con `stageLabel` y, a la derecha, el porcentaje.
  - La barra rellena en `detail.progress`.
  - El pie: `dayProgressLabel` a la izquierda y, a la derecha, la campana con `reminderLabel`.
  - El borde es `success.default` si `detail.completedToday`; si no, el de la tarjeta del DS (4.7, 4.8).
- **Depende de:** tarjeta, casilla, chip y barra de `ds_ui` (faltan), íconos Lucide (`bell`, `building`), textos del detalle.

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
- **Componentes usados:** `Drawer`, `Button`, `Checkbox` y `Meter` del DS, más una tarjeta y un chip que el DS todavía no define. Todos se conectan desde `ds_ui`; `lib/ui/` solo los combina. Ver `context/design-system.md` (Detalle del hábito, Adopción de ds_ui).
- **Textos de interfaz:**
  - De las pantallas y del pedido del usuario: "Ver mis edificios", "1 edificio" / "{n} edificios", "Construir nuevo hábito", "Edificio residencial", "Día {n} de 7 · cumplido hoy / pendiente hoy".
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
| Cajón | `Drawer` | falta | `HabitDrawer` |
| Casilla grande | `Checkbox` | falta | `HabitCard` |
| Barra de progreso | `Meter` | falta | `HabitCard` |
| Tarjeta con borde de estado | no existe | falta | `HabitCard` |
| Chip de estado con ícono | no existe | falta | `HabitCard` |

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
4. La tarjeta (casilla, chip, porcentaje, barra, pie y borde) y el badge se redibujan con el mismo detalle. La escena arranca la secuencia de obra como siempre.
5. `habitDrawerProvider` no cambia: el cajón sigue desplegado.

**Medianoche (4.10):** `todayProvider` publica el día nuevo, `habitDetailProvider` se recalcula con `completedToday` en falso y el pie y el borde cambian sin tocar nada.

## Manejo de errores

| Condición | Manejo | Requisito relacionado |
|-----------|--------|------------------------|
| Falla el guardado al tildar desde la tarjeta | `toggleToday` vuelve atrás; `toggleTodayOrToast` muestra el aviso de §7.9 | 5.6 |
| Toque en la casilla de un hábito completado otro día | La casilla está deshabilitada (`onToggle: null`) y no hace nada | 5.5 |
| Toque que cruza la medianoche en un hábito completado | `HabitAlreadyCompletedException`, ignorada como hoy | 5.5 |
| Motivo vacío | No se dibuja la línea | 4.3 |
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
  - `HabitCard`: cada dato, borde, motivo vacío, deshabilitada, semántica y zona táctil.
  - `HabitDrawer`: plegado y desplegado, toque, arrastre, reducir movimiento, botón deshabilitado y semántica.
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
- **Decisión:** partir la feature; la interfaz espera a `ds_ui`. — **Justificación:** regla del usuario: los componentes salen de `ds_ui`, nunca hechos a mano en `lib/ui/`. — **Alternativa considerada:** piezas provisorias a mano; ya hubo que tirar la casilla del badge por eso.
