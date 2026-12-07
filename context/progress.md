# Progreso

**Última actualización:** 2026-12-07

## Estado actual

Fases 1 y 2 terminadas. Dominio puro en `lib/domain/`. Escena en `lib/game/`: matemática de cámara en Dart puro (`iso/iso_projection.dart`, `iso/camera_math.dart`, `iso/terrain_tiles.dart`), `TerrainPlaceholder` (damero de dos verdes) y `CityGame` con arrastre, pellizco y rueda. `lib/ui/city_app.dart` monta la escena a pantalla completa; ya no queda nada de la plantilla. 77 tests, `flutter analyze` sin problemas. Fluidez validada a mano en el A55 con `--profile`. `lib/data/` sigue vacía.

## Hecho recientemente

- 2026-12-06: app plantilla corriendo en el A55.
- 2026-12-07: dependencias y estructura de capas commiteadas.
- 2026-12-07: harness instalado (`CLAUDE.md`, `context/`, `docs/specs/`, `sources/`, `.claude/`).
- 2026-12-07: feature "Dominio: hábito, función de construcción y reglas de día" completa (T1–T8, `docs/specs/2026-12-07-domain-habit/`). Se agregó `characters` como dependencia directa.
- 2026-12-07: feature "Mapa con cámara (arrastre y zoom)" completa (T1–T13, `docs/specs/2026-12-07-map-camera/`). El usuario validó la fluidez y la transición de 1 a 2 dedos en el A55.
- 2026-12-07: estilo visual definido en `context/design-system.md` (color, tipografía, formas, tokens de escena, edificio en 8 estados y terreno), a partir del lienzo de diseño. Sin commitear todavía.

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

Feature "Terreno y árboles con semilla fija". La paleta de la escena (pasto, árboles, fondo) ya está definida como tokens en `context/design-system.md` y anotada en `decisions.md`; hay que usarla en lugar de los verdes placeholder de `TerrainPlaceholder`. Antes de empezar, confirmar las decisiones marcadas como pendientes en `decisions.md` (estados del edificio, barra de progreso). Seguir explicando cada test en lenguaje simple durante el TDD.

## Bloqueos

- Ninguno.
