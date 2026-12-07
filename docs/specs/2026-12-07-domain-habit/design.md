# Diseño — Dominio: hábito, función de construcción y reglas de día

**Estado:** Aprobado (2026-12-07)
**Fecha:** 2026-12-07
**Requisitos:** ./requirements.md

## Resumen

Modelo de dominio puro en `lib/domain/`: Dart sin imports de Flutter ni Flame. El `Habit` es inmutable y protege sus invariantes; la etapa del edificio y el estado "completado" se derivan de las fechas cumplidas y nunca se guardan. "Hoy" y la semilla entran como parámetros, así el dominio es determinista: misma entrada, misma salida.

## Arquitectura

```
reloj del dispositivo ──► CalendarDate.fromLocal ──► today
                                                     │
UI / provider ──► habit.complete(today) ──► Habit nuevo ──► provider ──► escena / guardado
```

El dominio no conoce Riverpod, Flame ni el almacenamiento. Las capas `ui/`, `game/` y `data/` dependen de `domain/`, nunca al revés.

## Componentes e interfaces

### CalendarDate — `lib/domain/calendar_date.dart`

- **Responsabilidad:** fecha local sin hora. Único lugar donde se resuelve la medianoche local (R7).
- **Interfaz:**

```dart
class CalendarDate {
  const CalendarDate(this.year, this.month, this.day);
  factory CalendarDate.fromLocal(DateTime moment); // uses moment.toLocal()
  final int year, month, day;
  CalendarDate addDays(int days);                  // DateTime(year, month, day + days)
  // == and hashCode by value; toString as YYYY-MM-DD
}
```

- **Depende de:** nada.

### ReminderTime — `lib/domain/reminder_time.dart`

- **Responsabilidad:** hora de recordatorio validada (1.6).
- **Interfaz:**

```dart
class ReminderTime {
  ReminderTime(this.hour, this.minute); // throws InvalidHabitException(HabitField.reminder)
  final int hour;   // 0..23
  final int minute; // 0..59
}
```

### Plot — `lib/domain/plot.dart`

- **Responsabilidad:** tile de origen de la parcela 2×2. Solo datos; su validez dentro del mapa es de otra feature.
- **Interfaz:**

```dart
class Plot {
  const Plot(this.x, this.y);
  final int x, y;
  // == and hashCode by value
}
```

### BuildingStage y stageFor — `lib/domain/building_stage.dart`

- **Responsabilidad:** traducir días cumplidos a etapa del edificio (R2).
- **Interfaz:**

```dart
enum BuildingStage {
  plotMarked, excavation, foundations, structure,
  lowerFloors, upperFloors, roofAndGlass, inaugurated,
}

/// Throws ArgumentError if completedDays < 0; saturates at inaugurated.
BuildingStage stageFor(int completedDays);
```

### Habit — `lib/domain/habit.dart`

- **Responsabilidad:** datos del hábito, validaciones (R1) y reglas de cumplir, deshacer y completar (R3–R6).
- **Interfaz:**

```dart
class Habit {
  static const goalDays = 7;
  static const maxNameLength = 24;
  static const maxPurposeLength = 90;

  factory Habit.create({
    required String name,
    String purpose = '',
    required ReminderTime reminder,
    required Plot plot,
    required int seed,
  }); // trims name and purpose; throws InvalidHabitException

  final String name;
  final String purpose;
  final ReminderTime reminder;
  final Plot plot;
  final int seed;
  final Set<CalendarDate> completedDates; // unmodifiable

  int get completedCount;
  BuildingStage get stage;   // stageFor(completedCount)
  bool get isCompleted;      // completedCount >= goalDays
  bool isCompletedOn(CalendarDate date);

  Habit complete(CalendarDate today);   // R3, R6
  Habit uncomplete(CalendarDate today); // R4, R6.2
}
```

- **Depende de:** `CalendarDate`, `ReminderTime`, `Plot`, `BuildingStage`, excepciones, paquete `characters`.

### Excepciones — `lib/domain/habit_exceptions.dart`

```dart
enum HabitField { name, purpose, reminder }

class InvalidHabitException implements Exception {
  const InvalidHabitException(this.field, this.reason);
  final HabitField field;
  final String reason;
}

class HabitAlreadyCompletedException implements Exception {
  const HabitAlreadyCompletedException();
}
```

## Interfaz (UI)

No aplica: esta feature no tiene parte visual. Las constantes `maxNameLength` y `maxPurposeLength` las va a usar el formulario de hábito.

## Modelos de datos

Estado guardado del hábito: `name`, `purpose`, `reminder`, `plot`, `seed`, `completedDates`. Derivados (nunca se guardan): `completedCount`, `stage`, `isCompleted`.

Invariantes:

- `name` recortado, de 1 a 24 caracteres (1.2–1.4).
- `purpose` recortado, de 0 a 90 caracteres (1.2, 1.5).
- `completedDates` es un conjunto: una fecha no puede estar dos veces (3.2).
- El largo se cuenta en caracteres visibles (grafemas), no en unidades UTF-16: un emoji cuenta como 1.

## Flujo de datos

**Cumplir** — `complete(today)`:

1. Si `today` está en `completedDates` → devuelve `this` (3.2, 6.4).
2. Si `isCompleted` → lanza `HabitAlreadyCompletedException` (6.3).
3. Si no → devuelve un `Habit` nuevo con `today` agregado (3.1, 3.3, 6.1).

**Deshacer** — `uncomplete(today)`:

1. Si `today` no está en `completedDates` → devuelve `this` (4.2).
2. Si está → devuelve un `Habit` nuevo sin `today` (4.1, 6.2).

Como solo recibe "hoy", nunca se borra un día pasado: desde el día siguiente al séptimo, el hábito queda completado para siempre sin reglas extra.

**Frenar sin retroceder** (5.1): faltar un día no modifica `completedDates`, y la etapa depende solo de `completedCount`.

## Manejo de errores

| Condición | Manejo | Requisito relacionado |
|-----------|--------|------------------------|
| Nombre vacío, solo espacios o de más de 24 caracteres | `InvalidHabitException(HabitField.name, …)` | 1.3, 1.4 |
| Motivo de más de 90 caracteres | `InvalidHabitException(HabitField.purpose, …)` | 1.5 |
| Hora fuera de 0–23 o minuto fuera de 0–59 | `InvalidHabitException(HabitField.reminder, …)` | 1.6 |
| `stageFor` con valor negativo | `ArgumentError` | 2.3 |
| Cumplir un día nuevo con el hábito completado | `HabitAlreadyCompletedException` | 6.3 |

Estos errores solo aparecen por bugs: la UI frena la entrada inválida y oculta la casilla en un hábito completado.

## Estrategia de testing

Tests unitarios puros en `test/domain/`, espejando `lib/domain/`, con `flutter test`. Un test con nombre propio por criterio.

- **Unitario:**
  - `calendar_date_test.dart`: 7.1–7.4.
  - `reminder_time_test.dart`: 1.6.
  - `building_stage_test.dart`: 2.1–2.3.
  - `habit_test.dart`: 1.1–1.5, 2.4, 3.1–3.3, 4.1–4.2, 5.1, 6.1–6.4.
- **Casos borde:** 24 y 25 caracteres; 90 y 91; nombre con emoji; 23:59 contra 00:00; 31 de diciembre más un día; tildar dos veces; deshacer sin haber tildado; tildar después de completado.
- **Integración:** no aplica.

## Decisiones de diseño y trade-offs

- **Decisión:** `Habit` inmutable con comportamiento — **Justificación:** las reglas viven junto a los datos que protegen y el estado nuevo reemplaza al viejo en Riverpod — **Alternativa considerada:** datos y reglas separados (permite armar hábitos inválidos) o historial de eventos (YAGNI sin sincronización).
- **Decisión:** "hoy" y semilla como parámetros — **Justificación:** dominio determinista y testeable sin dobles — **Alternativa considerada:** `Clock` inyectado (dependencia sin beneficio) o `DateTime.now()` (no testeable).
- **Decisión:** excepciones tipadas — **Justificación:** los errores solo ocurren por bugs — **Alternativa considerada:** tipo resultado (costo en cada llamada para casos que el usuario no provoca).
- **Decisión:** contar el largo en grafemas con el paquete `characters` (Dart puro), agregándolo como dependencia directa — **Justificación:** el `TextField` de Flutter cuenta `maxLength` en grafemas; si el dominio contara unidades UTF-16, un nombre de 24 caracteres con emoji pasaría el formulario y el dominio lo rechazaría — **Alternativa considerada:** `String.length` (más simple, pero desalineado con la UI).
- **Decisión:** el constructor de `CalendarDate` no valida fechas imposibles — **Justificación:** en producción solo se crea con `fromLocal` y `addDays`, que siempre dan fechas válidas — **Alternativa considerada:** validar en el constructor (sin requisito que lo pida).
- **Decisión:** reconstruir un `Habit` guardado (con fechas cumplidas) queda para la feature de guardado local — **Justificación:** YAGNI en esta feature.
