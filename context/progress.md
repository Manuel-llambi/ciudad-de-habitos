# Progreso

**Última actualización:** 2026-12-07

## Estado actual

Fase 1 terminada: dominio puro en `lib/domain/` (`CalendarDate`, `ReminderTime`, `Plot`, `BuildingStage`/`stageFor`, `Habit` y excepciones) con 37 tests en `test/domain/`, más el test de la plantilla. `flutter analyze` sin problemas. Las carpetas `lib/data`, `game` y `ui` siguen vacías.

## Hecho recientemente

- 2026-12-06: app plantilla corriendo en el A55.
- 2026-12-07: dependencias y estructura de capas commiteadas.
- 2026-12-07: harness instalado (`CLAUDE.md`, `context/`, `docs/specs/`, `sources/`, `.claude/`).
- 2026-12-07: feature "Dominio: hábito, función de construcción y reglas de día" completa (T1–T8, `docs/specs/2026-12-07-domain-habit/`). Se agregó `characters` como dependencia directa.

## Decisiones tácticas

- 2026-12-06: plan por fases (reordena la sección 9 del brief del MVP): 0 entorno · 1 dominio con tests · 2 mapa y cámara (validar fps con `--profile`) · 3 parcela, formulario y guardado · 4 edificio, casilla, animación y cambio de día · 5 herramientas de prueba y criterios de aceptación.
- 2026-12-07: mapa y cámara con `ScaleDetector`/`ScrollDetector` (detectores del `Game`) y matemática en Dart puro en `lib/game/iso/`; el centro de la cámara se limita al rombo en coordenadas de tile. La rueda del ratón se verifica solo con tests (no hay target de escritorio). Paleta de la escena como tokens antes de "Terreno y árboles".
- 2026-12-07: durante TDD se "prueba el test" con mutaciones en las reglas delicadas (conteo en grafemas, orden de chequeos en `complete`).

## Pendientes

- Confirmar el método de guardado local (ver `context/decisions.md`).
- Resolver la pregunta abierta de `context/spec.md` (nombre de la ciudad editable).
- Completar los `TODO:` de `context/`.
- `ReminderTime` no tiene `==`; la feature de guardado local probablemente lo necesite.
- Cambio de horario a medianoche: no verificado en un dispositivo (ver Outcome de T1).

## Próximo paso al retomar

Fase 2: ejecutar por TDD el spec aprobado `docs/specs/2026-12-07-map-camera/` (T1–T13), empezando por T1. T13 valida los fps en el A55 con `flutter run --profile`. Seguir explicando cada test en lenguaje simple durante el TDD.

## Bloqueos

- Ninguno.
