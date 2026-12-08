# Progreso

**Última actualización:** 2026-12-08

## Estado actual

Fases 1 y 2 terminadas, más el terreno de la escena. Dominio puro en `lib/domain/`. Escena en `lib/game/`: matemática de cámara en Dart puro (`iso/`); distribución del terreno en Dart puro (`scatter/`: `SeededRandom` mulberry32, `DecorKind`, `scatterDecor`, motitas, nubes, `touchesPlot`); dibujo en `terrain/` (`SceneColors`, `GroundLayer`, `decor_painters`, `DecorPictures`, `DecorComponent`); `CityGame` con arrastre, pellizco, rueda, 45 elementos por profundidad y `clearPlot(Plot)` (sin llamador todavía). `lib/ui/city_app.dart` monta la escena a pantalla completa. 142 tests, `flutter analyze` sin problemas. Fluidez y fidelidad validadas a mano en el A55. `lib/data/` sigue vacía.

## Hecho recientemente

- 2026-12-06: app plantilla corriendo en el A55.
- 2026-12-07: dependencias y estructura de capas commiteadas.
- 2026-12-07: harness instalado (`CLAUDE.md`, `context/`, `docs/specs/`, `sources/`, `.claude/`).
- 2026-12-07: feature "Dominio: hábito, función de construcción y reglas de día" completa (T1–T8, `docs/specs/2026-12-07-domain-habit/`). Se agregó `characters` como dependencia directa.
- 2026-12-07: feature "Mapa con cámara (arrastre y zoom)" completa (T1–T13, `docs/specs/2026-12-07-map-camera/`). El usuario validó la fluidez y la transición de 1 a 2 dedos en el A55.
- 2026-12-07: estilo visual definido en `context/design-system.md` (color, tipografía, formas, tokens de escena, edificio en 8 estados y terreno), a partir del lienzo de diseño.
- 2026-12-07: feature "Terreno y árboles con semilla fija" completa (T1–T16, `docs/specs/2026-12-07-terrain-trees/`). T16 corrigió el tronco del árbol grande, detectado por el usuario en el A55.
- 2026-12-08: spec de "Selección de parcela y validez" aprobado (requirements, design y tasks T1–T12, `docs/specs/2026-12-08-plot-selection/`). Cartel y botones unificados en una tarjeta inferior según las pantallas de `sources/screenshots/`; Nunito vía `google_fonts`.

## Decisiones tácticas

- 2026-12-06: plan por fases (reordena la sección 9 del brief del MVP): 0 entorno · 1 dominio con tests · 2 mapa y cámara (validar fps con `--profile`) · 3 parcela, formulario y guardado · 4 edificio, casilla, animación y cambio de día · 5 herramientas de prueba y criterios de aceptación.
- 2026-12-07: mapa y cámara con `ScaleDetector`/`ScrollDetector` (detectores del `Game`) y matemática en Dart puro en `lib/game/iso/`; el centro de la cámara se limita al rombo en coordenadas de tile. La rueda del ratón se verifica solo con tests (no hay target de escritorio). Paleta de la escena como tokens antes de "Terreno y árboles".
- 2026-12-07: terreno con semilla fija `MapConfig.terrainSeed = 2026` y generador propio (no `dart:math` `Random`); elementos en posiciones libres con distancia mínima; suelo en un `Picture` y elementos como componentes con `priority` por profundidad, para que el edificio se intercale. Lo que falle en la verificación manual se registra como tarea nueva.
- 2026-12-07: durante TDD se "prueba el test" con mutaciones en las reglas delicadas (conteo en grafemas, orden de chequeos en `complete`).

## Pendientes

- Confirmar el método de guardado local (ver `context/decisions.md`).
- Resolver la pregunta abierta de `context/spec.md` (nombre de la ciudad editable).
- Completar los `TODO:` de `context/`.
- `ReminderTime` no tiene `==`; la feature de guardado local probablemente lo necesite.
- Cambio de horario a medianoche: no verificado en un dispositivo (ver Outcome de T1).

## Próximo paso al retomar

Ejecución TDD de "Selección de parcela y validez" desde T1 (`docs/specs/2026-12-08-plot-selection/tasks.md`). Riesgos a confirmar en T4–T5: migración a `flame_riverpod` (`RiverpodAwareGameWidget`, `super.onLoad()`) y `TapDetector` (deprecado en Flame 1.38.2) junto a `ScaleDetector`; plan B en `design.md`. Antes de la Fase 4, confirmar las decisiones pendientes en `decisions.md` (estados del edificio, barra de progreso). Seguir explicando cada test en lenguaje simple durante el TDD.

## Bloqueos

- Ninguno.
