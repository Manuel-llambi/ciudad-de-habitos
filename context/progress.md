# Progreso

**Última actualización:** 2026-12-07

## Estado actual

Fase 0 terminada: proyecto Flutter corriendo en un Samsung A55 con hot reload, dependencias instaladas (`flame`, `flutter_riverpod`, `flame_riverpod`, `shared_preferences`, `intl`) y carpetas `lib/domain`, `data`, `game` y `ui` vacías. Harness de desarrollo instalado.

## Hecho recientemente

- 2026-12-06: app plantilla corriendo en el A55.
- 2026-12-07: dependencias y estructura de capas commiteadas.
- 2026-12-07: harness instalado (`CLAUDE.md`, `context/`, `docs/specs/`, `sources/`, `.claude/`).

## Decisiones tácticas

- 2026-12-06: plan por fases (reordena la sección 9 del brief del MVP): 0 entorno · 1 dominio con tests · 2 mapa y cámara (validar fps con `--profile`) · 3 parcela, formulario y guardado · 4 edificio, casilla, animación y cambio de día · 5 herramientas de prueba y criterios de aceptación.

## Pendientes

- Confirmar el método de guardado local (ver `context/decisions.md`).
- Resolver las preguntas abiertas de `context/spec.md`.
- Completar los `TODO:` de `context/`.

## Próximo paso al retomar

Fase 1: ejecución TDD de `docs/specs/2026-12-07-domain-habit/tasks.md`, empezando por T1 (`CalendarDate`). Spec completo aprobado (requirements, design y tasks). Explicar cada test en lenguaje simple mientras se ejecuta.

## Bloqueos

- Ninguno.
