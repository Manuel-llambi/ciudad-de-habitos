# Diseño — Casilla de cumplido y cambio de día

**Estado:** Aprobado (2026-12-13)
**Fecha:** 2026-12-11
**Requisitos:** ./requirements.md

## Resumen

La fecha de hoy pasa a ser estado de Riverpod: `todayProvider` la calcula desde un reloj inyectable (`clockProvider`) y la actualiza sola a la medianoche local con un `Timer`, y también al volver del segundo plano. `HabitStore.toggleToday()` tilda o destilda el día con las reglas que ya tiene el dominio (`complete` / `uncomplete`), publica el cambio al instante y guarda; si el guardado falla, vuelve atrás y relanza el error. `BuildingBadgeLayer` deriva de hábito + hoy si la casilla está tildada y habilitada, y ante un error pide un aviso a `toastProvider`, que muestra `ToastHost` con el `DsToast` del paquete `ds_ui`. "Tildada" nunca se guarda: siempre se calcula. El dominio no cambia y el edificio sigue dibujando el estado 0. Todo el estilo sale de `context/design-system.md` y de `ds_tokens`.

## Arquitectura

```
clockProvider ──► todayProvider ◄── refresh() ── CityApp (AppLifecycleListener)
                       │  Timer a la medianoche
                       ▼
habitStoreProvider ◄── toggleToday() ◄── BuildingBadgeLayer ──► BuildingBadge
     │  save                                  │ error
     ▼                                        ▼
HabitRepository                         toastProvider ──► ToastHost ──► DsToast (ds_ui)
```

- `lib/domain/`: sin cambios (`Habit.complete`, `uncomplete`, `isCompletedOn`, `isCompleted`, `CalendarDate.fromLocal`).
- `lib/game/habit/`: `clockProvider`, `todayProvider` (archivo nuevo `today_provider.dart`) y `HabitStore.toggleToday()`.
- `lib/ui/`: `BuildingBadge` (tildada, deshabilitada, "pop", semántica), `BuildingBadgeLayer` (deriva el estado y conecta el toque), `ToastHost` y `toastProvider` (nuevos; el aviso en sí es `DsToast` de `ds_ui`) y `CityApp` (refresco al volver a primer plano y `ToastHost` en el `Stack`).

## Componentes e interfaces

### `clockProvider` y `todayProvider` (R3: 3.1–3.5)

- **Responsabilidad:** saber qué día es hoy y avisar cuando cambia.
- **Interfaz:**

```dart
/// Current local time; tests override it with a fixed or advancing clock.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Time from [now] to the next local midnight.
Duration timeUntilNextMidnight(DateTime now);

class TodayNotifier extends Notifier<CalendarDate> {
  @override
  CalendarDate build(); // fromLocal(clock()), schedules the timer, cancels it on dispose
  void refresh();       // re-reads the clock; updates and reschedules only if the date changed
}

final todayProvider = NotifierProvider<TodayNotifier, CalendarDate>(TodayNotifier.new);
```

- **Comportamiento:** `timeUntilNextMidnight` usa `DateTime(now.year, now.month, now.day + 1).difference(now)`; el constructor local de `DateTime` ya contempla días de 23 o 25 horas. Cuando el `Timer` salta, vuelve a leer el reloj: si la fecha cambió, la publica; en cualquier caso programa el próximo `Timer` desde la hora leída. Así, si el `Timer` salta antes de tiempo, no cambia el día y se reprograma (3.2, 3.5). `refresh()` sigue la misma regla (3.3). El `Timer` se cancela con `ref.onDispose`.
- **Depende de:** `CalendarDate` (dominio), `dart:async`.

### `HabitStore.toggleToday()` (R1: 1.1–1.3; R2: 2.1, 2.2; R4: 4.1, 4.4)

- **Responsabilidad:** tildar o destildar hoy, guardar y volver atrás si el guardado falla.
- **Interfaz:**

```dart
/// Completes today, or undoes it if it is already completed. Publishes the
/// new habit at once, then saves. On [HabitStorageException] it restores the
/// previous habit, only if no later change replaced this one, and rethrows.
Future<void> toggleToday();
```

- **Comportamiento:** sin hábito no hace nada. `before = state`; `after = before.isCompletedOn(today) ? before.uncomplete(today) : before.complete(today)`; `state = after`; `await save(after)`. En `HabitStorageException`: si `identical(state, after)`, `state = before`; después relanza. `HabitAlreadyCompletedException` (hábito completado otro día) sale de `complete` antes de tocar el estado y se propaga.
- **Depende de:** `todayProvider`, `habitRepositoryProvider`.

### `BuildingBadge` (R1: 1.5; R2: 2.3, 2.4; R5: 5.1–5.3)

- **Responsabilidad:** dibujar la casilla vacía, tildada o deshabilitada. Sigue siendo presentacional.
- **Interfaz:** sin cambios de firma (`name`, `checked`, `onToggle`). `onToggle == null` significa deshabilitada.
- **Tildada:** la caja de 32×32 lleva fondo `success.default`, sin borde, y el ícono Lucide `check` de `size.20` en `success.on`, centrado.
- **"Pop":** cuando `checked` pasa de `false` a `true` entre dos builds, la caja escala 1 → 1,15 → 1 en `DsDuration.d200`. No hay "pop" al montar el widget ya tildado (al reabrir la app) ni al destildar.
- **Deshabilitada:** la caja va con `DsOpacity.o40` (el estado deshabilitado del DS); el nombre no cambia. El toque no hace nada.
- **Semántica:** la zona táctil lleva `Semantics(checked: checked, enabled: onToggle != null, label: 'Cumplir «$name» hoy', onTap: onToggle)`; la zona táctil sigue midiendo 56×56.
- **Depende de:** `ds_tokens`, `lucide_icons_flutter`.

### `BuildingBadgeLayer` (R1: 1.1, 1.2, 1.4; R2: 2.3, 2.4; R3: 3.1, 3.6; R4: 4.2)

- **Responsabilidad:** decidir el estado de la casilla y conectar el toque.
- **Comportamiento:** observa `habitStoreProvider` y `todayProvider`.
  - `checked = habit.isCompletedOn(today) || habit.isCompleted`
  - `enabled = !habit.isCompleted || habit.isCompletedOn(today)`
  - `onToggle = enabled ? _toggle : null`. `_toggle` llama a `toggleToday()`; con `HabitStorageException` llama a `toastProvider.notifier.show(...)` con el aviso de error (4.2); con `HabitAlreadyCompletedException` no hace nada (2.4).
- La posición del badge no cambia.

### `toastProvider`, `ToastHost` y `DsToast` (R4: 4.2, 4.3)

- **Responsabilidad:** mostrar un aviso por vez, abajo, y esconderlo solo a los 4 s.
- **Interfaz:**

```dart
class ToastMessage {
  const ToastMessage({required this.title, required this.description});
  final String title;
  final String description;
}

class ToastNotifier extends Notifier<ToastMessage?> {
  void show(ToastMessage message); // replaces the current one and restarts the 4 s timer
}
final toastProvider = NotifierProvider<ToastNotifier, ToastMessage?>(ToastNotifier.new);

/// Bottom of the screen, above the scene and the panel; shows a danger
/// DsToast (ds_ui) with the message while toastProvider holds one.
class ToastHost extends ConsumerWidget { ... }
```

- **`DsToast`:** widget del paquete `ds_ui` (`Prueba-DS-AI/packages/ui_dart`), que construye el usuario a partir del `Toast` del DS, igual que `DsButton`. Esta feature usa su tipo Danger con título y descripción, sin acción ni botón de cerrar. Su firma exacta se toma de `ds_ui` cuando exista; `ToastHost` es el único lugar que la conoce. Es un requisito previo de las tareas del aviso.

- **Duración:** constante `ToastNotifier.visibleFor = Duration(seconds: 4)`. Un `Timer` vuelve el estado a `null`; se cancela con `ref.onDispose`.
- **Ubicación:** `ToastHost` va en el `Stack` de `CityApp`, arriba de `BottomPanel`, alineado abajo con margen `spacing.16` a los lados y abajo, dentro de `SafeArea`.

### `CityApp` (R3: 3.3)

- Pasa a `ConsumerStatefulWidget`. En `initState` crea un `AppLifecycleListener(onResume: () => ref.read(todayProvider.notifier).refresh())` y lo libera en `dispose`. Suma `ToastHost` al `Stack`.

## Interfaz (UI)

- **Pantallas y flujos:** la escena del mapa con el badge. No hay pantallas nuevas.
- **Estados de la casilla:** vacía (sin cumplir hoy) · tildada (cumplido hoy) · tildada y deshabilitada (completado otro día). Error: el aviso abajo durante 4 s.
- **Componentes usados:** Badge del edificio y Casilla de cumplido (`context/design-system.md`); `DsToast` de `ds_ui` (`Toast` del DS).
- **Textos de interfaz:**
  - Aviso: título "No pudimos guardar los cambios." y descripción "Probá de nuevo en un rato." (`Content System`, 7.9, "Error al guardar", partido en título y descripción como en el `Toast` del DS).
  - Lector de pantalla: "Cumplir «{hábito}» hoy" (requirements 5.1), con el vocabulario oficial "cumplir".
- **Componentes o tokens nuevos propuestos** (se agregan a `context/design-system.md` y se anotan en `context/decisions.md` antes de las tareas):
  - **Aviso de error:** `DsToast` de `ds_ui`, tipo Danger (el `Toast` del DS: `surface.overlay`, borde `border-width.1` `border.default`, `radius.8`, `shadow.lg`, padding `spacing.16`, ícono `circle-x` de `size.20` en `danger.text`, título 14/20/600 y descripción 14/20/400 `text.muted`); sin botón de cerrar ni acción; abajo, centrado, con margen `spacing.16`; se va solo a los 4 s. El estilo lo pone `DsToast`; la app no transcribe nada.
  - **Casilla de cumplido:** se completan la tildada (check Lucide `check` de `size.20`, sin borde), el "pop" (escala 1 → 1,15 → 1) y la deshabilitada (`opacity.40` sobre la caja).
- **Links de diseño:** `Toast.module.css` del DS (`Prueba-DS-AI/packages/react/src/toast/`), referencia de `DsToast`.

## Modelos de datos

Sin cambios en el modelo guardado: el hábito sigue guardando solo `completedDates`. Estado nuevo, en memoria:

```dart
CalendarDate today;      // todayProvider
ToastMessage? message;   // toastProvider; null = sin aviso
```

## Flujo de datos

1. **Tildar (1.1, 1.3):** toque → `_toggle` → `toggleToday()` → `complete(hoy)` → `state = after` → el badge se reconstruye tildado en ese frame, con el "pop" → `save(after)` termina.
2. **Destildar (1.2, 2.2):** igual, con `uncomplete(hoy)`. Los días anteriores no se tocan.
3. **Medianoche con la app abierta (3.1, 3.4, 3.6):** salta el `Timer` → `todayProvider` publica el día nuevo y programa el siguiente → la capa recalcula: vacía y habilitada, o tildada y deshabilitada si el hábito está completado.
4. **Volver a primer plano (3.3):** `onResume` → `refresh()` → si cambió la fecha, publica y reprograma.
5. **Reabrir (1.4):** `main` carga el hábito → `todayProvider` arranca con la fecha del reloj → la casilla sale de hábito + hoy, sin "pop".
6. **Error al guardar (4.1, 4.2):** `save` tira `HabitStorageException` → `state = before` → la casilla vuelve atrás → `_toggle` captura el error → `toastProvider.show` → `ToastHost` muestra el aviso → a los 4 s desaparece (4.3).

## Manejo de errores

| Condición | Manejo | Requisito relacionado |
|-----------|--------|------------------------|
| Falla el guardado | `toggleToday` restaura el hábito anterior y relanza; la capa muestra el aviso | 4.1, 4.2 |
| Falla el guardado del primer toque cuando un segundo toque ya cambió el hábito | No se restaura (`state` ya no es `after`); se muestra el aviso igual | 4.4 |
| Toque con el hábito completado otro día | La casilla está deshabilitada (`onToggle: null`); si llegara a `toggleToday`, `HabitAlreadyCompletedException` se ignora sin aviso | 2.4 |
| Toque sin hábito | No puede pasar (no hay badge); `toggleToday` no hace nada | — |
| El `Timer` salta antes de la medianoche | No cambia el día; se reprograma desde la hora leída | 3.2, 3.5 |
| El reloj del teléfono se atrasa a mano | Se toma la fecha que diga el reloj (fuera de alcance vigilarlo) | — |
| Un aviso nuevo con otro visible | Reemplaza al anterior y reinicia los 4 s | 4.3 |

## Estrategia de testing

- **Unitario** (`ProviderContainer.test()` con `clockProvider` falso y `fakeAsync`):
  - `timeUntilNextMidnight`: a las 23:00, a las 00:00 y a las 23:59:59.
  - `todayProvider`: arranca con la fecha del reloj (1.4); no cambia a las 23:59:59 (3.2); cambia a la medianoche (3.1) y vuelve a cambiar en la siguiente (3.4); si el `Timer` salta y el reloj todavía no llegó a la medianoche, no cambia y se reprograma (3.5); `refresh()` cambia la fecha solo si es otra (3.3); al desmontarse no queda ningún `Timer` pendiente.
  - `toggleToday`: tilda y guarda (1.1, 1.3); destilda sin tocar días anteriores (1.2); del día 6 al 7 y de vuelta al 6 el mismo día (2.1, 2.2); día nuevo después de uno cumplido (3.6); guardado que falla: vuelve atrás y relanza (4.1); dos toques con el primero fallando: queda el segundo (4.4). Con un repositorio falso que puede fallar o demorar.
  - `toastProvider`: `show` publica el mensaje y a los 4 s vuelve a `null` (4.3); un segundo `show` reinicia el plazo.
- **Widgets:**
  - `BuildingBadge`: tildada con fondo `success.default` y check `success.on` (1.5); "pop" solo al pasar a tildada; deshabilitada con `opacity.40` y sin efecto al tocar (2.3, 2.4); semántica: etiqueta, `checked` y `enabled` (5.1, 5.2); zona táctil de 56×56 (5.3).
  - `BuildingBadgeLayer`: los tres estados según hábito + hoy (1.1, 1.2, 2.3); el toque llama a `toggleToday`; con el guardado fallando aparece el aviso (4.2).
  - `ToastHost`: con mensaje muestra un `DsToast` Danger con el título y la descripción; sin mensaje no muestra nada. El estilo del `DsToast` se prueba en `ds_ui`.
  - `CityApp`: tildar, pasar la medianoche con el reloj falso y ver la casilla vacía (3.1); `resumed` llama a `refresh()` (3.3); reabrir con el hábito cumplido hoy muestra la casilla tildada (1.4).
- **Manual en el A55:** 6.1 y 6.2 (tildar, destildar, cerrar y reabrir; 23:59 con la app abierta y en segundo plano).

## Decisiones de diseño y trade-offs

- **Decisión:** `todayProvider` con un `Timer` a la medianoche más `refresh()` al volver a primer plano — **Justificación:** cambia en el momento exacto, se despierta una vez por día y se prueba con `fakeAsync` — **Alternativa considerada:** revisar la fecha cada minuto, descartada porque tarda hasta un minuto y corre todo el día.
- **Decisión:** al saltar el `Timer`, volver a leer el reloj y reprogramar desde ahí — **Justificación:** cubre los días de 23 o 25 horas y un `Timer` que salta antes de tiempo, sin lógica especial de cambio de horario — **Alternativa considerada:** confiar en la duración calculada, descartada porque un salto temprano cambiaría el día antes de la medianoche.
- **Decisión:** cambio inmediato y vuelta atrás si falla el guardado, comparando con `identical` — **Justificación:** el toque se siente instantáneo y un error viejo no pisa un toque más nuevo — **Alternativa considerada:** esperar al guardado, descartada (decisión del usuario en el brainstorming).
- **Decisión:** `onToggle == null` significa deshabilitada, sin un campo `enabled` aparte — **Justificación:** una sola fuente de verdad; con `null` el toque ya no hace nada — **Alternativa considerada:** un `bool enabled`, descartada porque permite combinaciones sin sentido (habilitada sin acción).
- **Decisión:** el aviso es `DsToast` de `ds_ui` y no un widget propio de `lib/ui/` (decisión del usuario, 2026-12-11) — **Justificación:** un solo componente compartido con el DS, igual que `DsButton` — **Alternativa considerada:** transcribir el `Toast` a mano con `ds_tokens`, descartada porque duplica el componente.
- **Decisión:** el aviso como `toastProvider` + `ToastHost` en `CityApp` — **Justificación:** la feature de animación reusa el mismo canal para los mensajes de la sección 7.3 — **Alternativa considerada:** `ScaffoldMessenger` / `SnackBar` de Material, descartada porque la app no usa `Scaffold` y el estilo no es el del DS.
