# Ciudad de Hábitos

App móvil de hábitos (Flutter + Flame) donde cada hábito es un edificio que se construye en una ciudad isométrica: cumplir el hábito cada día hace avanzar la obra. Estamos en el **MVP 1**: un mapa, una parcela, un hábito y un edificio que se completa con 7 días cumplidos.

## Fuentes de verdad (en orden de precedencia)

1. Lo que dice el usuario en el chat.
2. `context/decisions.md`.
3. `context/spec.md` y `docs/specs/`.
4. El resto de `context/` (`progress.md`, `data-rules.md`, `design-system.md`).
5. `sources/` (material crudo, solo lectura; el brief original está en `sources/brief/`).

**Si falta contexto, preguntá; no inventes.** Si algo no está en `context/`, `docs/` o `sources/`, se pregunta al usuario.

## Al empezar cada sesión

Leer `context/spec.md` y `context/progress.md` antes de hacer nada.

## Flujo por feature

1. Idea → skill `brainstorming` (una pregunta por vez, diseño aprobado).
2. Skill `specify` → `docs/specs/<YYYY-MM-DD>-<feature>/`: `requirements.md` (historias de usuario con criterios Dado/Cuando/Entonces), `design.md` y `tasks.md` (vía `planning-task` y el subagente `planner`). Cada documento lo aprueba el usuario antes de pasar al siguiente.
3. Ejecución TDD tarea por tarea (test que falla → implementación → test que pasa), completando Decision log y Outcome en `tasks.md`.

No se escribe código de una feature sin `tasks.md` aprobado en `docs/specs/<fecha>-<feature>/`.

El `design.md` de cada feature referencia siempre `context/design-system.md` y nunca lo redefine. Si hace falta un componente o token nuevo, primero se agrega a `design-system.md` y se anota en `decisions.md`.

## Cuándo actualizar `context/progress.md`

1. Al tomar una decisión técnica que afecta el futuro.
2. Cuando la ventana de contexto se está llenando o empiezan a olvidarse cosas.
3. Justo antes de cerrar la sesión.

Al cerrar una feature: agregar su link en la tabla de features de `context/spec.md` y actualizar `progress.md`.

## Comandos

| Para qué | Comando |
|---|---|
| Instalar dependencias | `flutter pub get` |
| Correr en el dispositivo | `flutter run` |
| Medir rendimiento (fps) | `flutter run --profile` |
| Tests | `flutter test` |
| Análisis estático | `flutter analyze` |

Verificación de cada tarea TDD: `flutter analyze && flutter test`.

## Convenciones de código

- El código vive en `lib/` (convención de Flutter; no hay `src/`). Tests en `test/`, espejando la estructura de `lib/`.
- Capas: `lib/domain/` (Dart puro, sin imports de Flutter ni Flame), `lib/data/` (guardado local), `lib/game/` (escena Flame), `lib/ui/` (widgets). La escena y la interfaz se comunican por estado de Riverpod.
- El estado del edificio se calcula desde las fechas cumplidas; nunca se guarda.
- Identificadores, comentarios y nombres de archivo en inglés. Textos de interfaz según `context/design-system.md` (estilo) y `sources/brief/Content System - Ciudad de Habitos.md` (voz, tono, vocabulario y banco de mensajes).
- Lints: `flutter_lints` (ver `analysis_options.yaml`).

## Git

- Remoto: `origin` → `https://github.com/Manuel-llambi/ciudad-de-habitos.git`, rama `main`.
- Un commit por cambio lógico, con Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`, `design:`, `test:`, `build:`).
- `brainstorming` y `specify` no commitean solos: se commitea **después de que el usuario aprueba** cada documento (`docs(spec): requirements de <feature>`, `docs(spec): design de <feature>`, `docs(spec): tasks de <feature>`).
- Cambios en `context/` van en commits propios (`docs(context): ...`). `progress.md` se commitea cada vez que se actualiza.
- Push después de cada commit o grupo corto de commits. Pedir confirmación antes de push si hay dudas sobre qué se sube.
- Nunca commitear secretos ni nada marcado "Nunca entra" en `context/data-rules.md` (`.env*`, keystores, `android/key.properties`).
- Sin `push --force` ni reescritura de historia salvo pedido explícito.
