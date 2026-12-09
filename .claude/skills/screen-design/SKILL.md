---
name: screen-design
description: "Trigger: definir la pantalla, diseño de pantalla, cómo se ve esta pantalla, screen design. Toma la imagen de una pantalla, la aprueba con el usuario, la guarda en el spec y pide al DS el reporte de gaps."
license: Apache-2.0
metadata:
  version: "1.0"
---

## Contrato de activación

Cargar cuando haga falta definir cómo se ve una pantalla de una feature (por ejemplo, mientras se escribe la sección "Interfaz (UI)" de un `design.md`), o cuando el usuario invoque `/screen-design`. La imagen que da el usuario **es** el diseño que la app implementa.

## Reglas duras

- El input es una imagen. Si no hay imagen, pedirla; no diseñar la pantalla a partir de texto.
- No guardar nada ni escribir el `design.md` antes de que el usuario apruebe la lectura de la imagen (paso 2).
- Guardar la imagen en `docs/specs/<feature>/screens/<pantalla>.png`. Nunca en `sources/`, que es material crudo de solo lectura.
- Un elemento que no está en el "Inventario de componentes" de `context/design-system.md` se marca "nuevo para la app". No agregarlo a `design-system.md` ni a `decisions.md`: eso sigue la regla de siempre, con aprobación.
- Si el reporte del DS no puede correr, la imagen y la sección se guardan igual, con "Reporte del DS: pendiente: <motivo>". El DS nunca bloquea la pantalla.
- Documentos en español; nombres de archivo en inglés y en kebab-case.

## Puertas de decisión

| Situación | Acción |
| --- | --- |
| Un elemento de la imagen es ambiguo (¿chip o botón?) | Preguntar en el paso 2, no adivinar |
| La pantalla ya tiene subsección en `## Pantallas` | Reemplazarla con la fecha nueva; reemplazar la imagen |
| El `design.md` no tiene `## Pantallas` | Crearla después de `## Interfaz (UI)` |
| No hay ruta del DS en `context/design-system.md` | Reporte pendiente, nombrando la entrada que falta |

## Pasos de ejecución

1. Pedir la imagen y una línea de contexto: qué pantalla es y de qué feature (`docs/specs/<feature>/`).
2. **Gate de lectura:** listar numerados los elementos de interfaz que se leen en la imagen ("1. Campo de texto 'Hábito'", "2. Selector de fecha"…). Parar y esperar aprobación o correcciones.
3. Guardar la imagen en `docs/specs/<feature>/screens/<pantalla>.png`.
4. Leer la ruta del repo del DS en `context/design-system.md` → "Fuente del DS". Leer y seguir su skill `ds-screen-report` (`.claude/skills/ds-screen-report/SKILL.md` dentro de ese repo), pasándole la imagen, la lista aprobada, la feature, la pantalla y la ruta del `design.md`.
5. Escribir la subsección en `## Pantallas` del `design.md` con el formato de abajo. En "Interfaz (UI)", el ítem "Links de diseño" apunta a esta sección.

```markdown
### <Pantalla>

![<Pantalla>](screens/<pantalla>.png)

- **Imagen aprobada:** <AAAA-MM-DD>. Es el diseño de referencia para implementar.
- **Elementos:**
  1. <elemento> — nuevo para la app (si corresponde)
- **Reporte del DS:** <link al frame>. Al <AAAA-MM-DD>: <N> elementos · <a> 🟢 · <b> 🟠 · <c> 🔴.
```

## Contrato de salida

Terminar indicando: la ruta de la imagen guardada, la subsección escrita en el `design.md`, el link y el contador del reporte del DS (o "pendiente: <motivo>"), y los elementos marcados "nuevo para la app".

## Referencias

- `context/design-system.md` — inventario de componentes y "Fuente del DS".
- `.claude/skills/specify/SKILL.md` — dónde vive el `design.md` y sus secciones.
- En el repo del DS: `.claude/skills/ds-screen-report/SKILL.md` y el spec `docs/superpowers/specs/2026-12-09-screen-to-ds-report-design.md`.
