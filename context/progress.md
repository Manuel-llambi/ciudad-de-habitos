# Progreso

**Última actualización:** 2026-12-08

## Estado actual

Fases 1 y 2 terminadas, el terreno de la escena y la selección de parcela. Dominio puro en `lib/domain/`. Escena en `lib/game/`: matemática de cámara (`iso/`), terreno (`scatter/`, `terrain/`), y selección de parcela en `plot/` (`plotAt`, `isPlotValid`, `PlotSelection` de Riverpod con `NoPlot`/`ChoosingPlot`/`ConfirmedPlot`, `GhostPlotComponent`). `CityGame` usa `flame_riverpod` (`RiverpodGameMixin`) y `TapDetector` (deprecado, con `ignore`) junto a `ScaleDetector`. Interfaz en `lib/ui/`: `AppColors`, `AppShapes`, `buildAppTheme` (Nunito vía `google_fonts`, un estilo por peso en `titleMedium`/`bodyMedium`/`labelLarge`), `PlotCard` y `CityApp`. 223 tests, `flutter analyze` sin problemas. Verificado a mano en el A55 (debug y release). `lib/data/` sigue vacía; `ConfirmedPlot` todavía no tiene llamador que cree el hábito.

## Hecho recientemente

- 2026-12-06: app plantilla corriendo en el A55.
- 2026-12-07: dependencias y estructura de capas commiteadas.
- 2026-12-07: harness instalado (`CLAUDE.md`, `context/`, `docs/specs/`, `sources/`, `.claude/`).
- 2026-12-07: feature "Dominio: hábito, función de construcción y reglas de día" completa (T1–T8, `docs/specs/2026-12-07-domain-habit/`). Se agregó `characters` como dependencia directa.
- 2026-12-07: feature "Mapa con cámara (arrastre y zoom)" completa (T1–T13, `docs/specs/2026-12-07-map-camera/`). El usuario validó la fluidez y la transición de 1 a 2 dedos en el A55.
- 2026-12-07: estilo visual definido en `context/design-system.md` (color, tipografía, formas, tokens de escena, edificio en 8 estados y terreno), a partir del lienzo de diseño.
- 2026-12-07: feature "Terreno y árboles con semilla fija" completa (T1–T16, `docs/specs/2026-12-07-terrain-trees/`). T16 corrigió el tronco del árbol grande, detectado por el usuario en el A55.
- 2026-12-08: spec de "Selección de parcela y validez" aprobado (requirements, design y tasks T1–T12, `docs/specs/2026-12-08-plot-selection/`). Cartel y botones unificados en una tarjeta inferior según las pantallas de `sources/screenshots/`; Nunito vía `google_fonts`.
- 2026-12-08: feature "Selección de parcela y validez" completa (T1–T14, `docs/specs/2026-12-08-plot-selection/`). La primera pasada manual en el A55 abrió T13 y T14 (subrayado de respaldo, tipografía y negrita sintética).

## Decisiones tácticas

- 2026-12-06: plan por fases (reordena la sección 9 del brief del MVP): 0 entorno · 1 dominio con tests · 2 mapa y cámara (validar fps con `--profile`) · 3 parcela, formulario y guardado · 4 edificio, casilla, animación y cambio de día · 5 herramientas de prueba y criterios de aceptación.
- 2026-12-07: mapa y cámara con `ScaleDetector`/`ScrollDetector` (detectores del `Game`) y matemática en Dart puro en `lib/game/iso/`; el centro de la cámara se limita al rombo en coordenadas de tile. La rueda del ratón se verifica solo con tests (no hay target de escritorio). Paleta de la escena como tokens antes de "Terreno y árboles".
- 2026-12-07: terreno con semilla fija `MapConfig.terrainSeed = 2026` y generador propio (no `dart:math` `Random`); elementos en posiciones libres con distancia mínima; suelo en un `Picture` y elementos como componentes con `priority` por profundidad, para que el edificio se intercale. Lo que falle en la verificación manual se registra como tarea nueva.
- 2026-12-07: durante TDD se "prueba el test" con mutaciones en las reglas delicadas (conteo en grafemas, orden de chequeos en `complete`).
- 2026-12-08: desde T4 la implementación de cada tarea se delega a un agente (TDD + mutaciones + Decision log) y se verifica con `flutter analyze && flutter test` antes de commitear.
- 2026-12-08: el usuario confirmó el guardado local con `shared_preferences` + JSON detrás de `HabitRepository`.
- 2026-12-08: los widgets toman los roles tipográficos del tema y solo cambian el color (ver `decisions.md`); los tests de UI montan sin `Scaffold` y con `testTextTheme`.

## Pendientes

- Resolver la pregunta abierta de `context/spec.md` (nombre de la ciudad editable).
- Completar los `TODO:` de `context/`.
- `ReminderTime` no tiene `==`; la feature de guardado local probablemente lo necesite.
- Cambio de horario a medianoche: no verificado en un dispositivo (ver Outcome de T1).

## Próximo paso al retomar

Fase 3, siguiente feature: `brainstorming` de "Formulario y guardado local del hábito". Se engancha en `ConfirmedPlot`: abre el formulario (nombre 24, para qué 90, hora, duración fija de 7 días), guarda el hábito, llama a `CityGame.clearPlot(plot)` y centra la cámara en la parcela. Guardado: `shared_preferences` + JSON detrás de `HabitRepository` (confirmado 2026-12-08). Tener en cuenta que `ReminderTime` no tiene `==`. Puntos de partida para el brainstorming:
- Con `ConfirmedPlot`, `PlotCard` devuelve `SizedBox.shrink()`. Ese es el lugar donde se engancha el formulario.
- El formulario ya está en el inventario de `context/design-system.md` (Formulario de hábito: sheet `cream`, esquinas de 24 y grab handle).
- Usar los roles tipográficos del tema y montar los tests de UI con `testTextTheme`.
- Volver a elegir otra parcela después de confirmar quedó fuera de alcance de la feature anterior. Decidir si el formulario necesita "Volver" o "Cancelar".

Antes de la Fase 4, confirmar las decisiones pendientes en `decisions.md` (estados del edificio, barra de progreso). Seguir explicando cada test en lenguaje simple durante el TDD.

## Bloqueos

- Ninguno.
