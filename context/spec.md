# Spec general: Ciudad de Hábitos

**Última actualización:** 2026-12-29
**Estado:** Aprobado (2026-12-07)
**Fuentes:** `sources/brief/MVP 1 - Ciudad de Hábitos (Flutter + Flame).md` (principal), `sources/brief/Mecánicas y Especificaciones de la Ciudad de Hábitos.md`, `sources/brief/Guía Técnica para Desarrollar la Ciudad de Hábitos.md`, `sources/brief/Content System - Ciudad de Habitos.md` (textos de la app)

> Este spec cubre el **MVP 1**. La visión completa del producto (calles, energía, abandono, derrumbe, varios tipos de edificio) está en `sources/brief/` y queda fuera de alcance hasta que se decida el paso siguiente.

## 1. Qué es

App móvil de hábitos donde cada hábito es un **edificio** que se construye dentro de una ciudad isométrica. Cumplir el hábito cada día hace avanzar la obra. Lo que se ve crecer es el cumplimiento acumulado, no la racha.

El MVP 1 es deliberadamente chico: un mapa, una parcela, un hábito y un edificio que se completa con 7 días cumplidos.

## 2. Para quién

- **MVP 1:** una persona real de prueba durante una semana.
- **Producto:** personas que quieren formar un hábito y abandonan las apps de rachas porque fallar un día las devuelve a cero.
- TODO: perfil concreto de la persona de prueba (edad, uso de apps de hábitos, dispositivo).

## 3. Problema que resuelve

Las apps de hábitos usan una racha binaria que vuelve a cero al fallar un día, lo que castiga y desmotiva. Ciudad de Hábitos propone una consistencia elástica y visual: fallar un día frena la obra, no la destruye.

## 4. Objetivos y cómo se mide el éxito

- **Pregunta que responde el MVP:** ¿el avance visible diario da ganas de volver a cumplir al día siguiente?
- **Validación:** una persona real usa la app durante una semana.
- TODO: métrica concreta de éxito (por ejemplo, cuántos de los 7 días cumplió, entrevista al final, ganas declaradas de seguir).

## 5. Comportamiento esperado del producto

1. **Mapa:** terreno isométrico de 16×16 tiles (tamaño definido como constante). La ciudad ocupa la pantalla completa, con un título que muestra el nombre de la ciudad y la fecha actual. Arrastrar con un dedo mueve el mapa, limitado por los bordes del terreno. Pellizcar hace zoom centrado entre los dedos (0,5× a 2,5×). En escritorio, la rueda del ratón hace zoom.
2. **Primera apertura:** terreno verde con árboles (posición fija por semilla) y un cartel "Tocá el terreno para elegir dónde construir".
3. **Elegir parcela:** tocar el terreno muestra una parcela de 2×2 tiles, verde si es válida y roja si no (alguna parte queda fuera del mapa). Los árboles no bloquean la parcela: se retiran al crear el hábito. Tocar otro lugar la mueve. Botones "Construir acá" y "Cancelar".
4. **Crear hábito:** "Construir acá" abre un formulario inferior con nombre (máx. 24 caracteres), para qué (máx. 90) y hora de recordatorio. La duración se muestra fija en 7 días. Al confirmar, el hábito se guarda y la cámara se centra en la parcela.
5. **Estado 0:** se retiran los árboles de la parcela y aparece la parcela marcada (estacas, cinta, cartel de obra, dos obreros) con un badge que tiene casilla y nombre.
6. **Cumplir el día:** la casilla del badge (zona táctil de 44×44 px) suma un día y anima el paso al siguiente estado (camión que llega, polvo, rebote). Se puede destildar el mismo día para corregir un error; eso resta el día.
7. **Construcción acelerada:** el estado del edificio se calcula a partir de los días cumplidos:

   | Días cumplidos | Estado |
   |---|---|
   | 0 | Parcela marcada |
   | 1 | Excavación |
   | 2 | Cimientos |
   | 3 | Estructura |
   | 4 | Pisos bajos |
   | 5 | Pisos altos |
   | 6 | Techo y vidrios |
   | 7 | Inaugurado (confeti una vez) |

   Al llegar al día 7 el hábito queda **completado**: la casilla de cumplido deja de estar disponible.

8. **Reglas de día:** el día cambia a la medianoche local del dispositivo. Cumplir dos veces el mismo día no suma. Un día sin cumplir detiene la obra; no retrocede.
9. **Detalle del hábito:** un panel inferior muestra nombre, motivo, hora, barra de 7 días y estado actual.
10. **Guardado local:** al cerrar y reabrir la app, el hábito y el edificio quedan como estaban.
11. **Herramientas de prueba (solo en desarrollo):** "Avanzar un día" y "Reiniciar". No aparecen en la versión de la persona de prueba. Para cumplir el día se usa la casilla (cambiado el 2026-12-28; `decisions.md`).

## 6. Criterios de aceptación generales

- [ ] El mapa se mueve y hace zoom con fluidez (60 fps) en un Android de gama media.
- [ ] Se puede elegir una parcela válida y no se puede elegir una inválida.
- [ ] Crear el hábito muestra el estado 0 y lo guarda.
- [ ] Cumplir 7 días seguidos lleva el edificio del estado 0 al 7, con una animación en cada paso.
- [ ] Faltar un día detiene la obra sin retroceder.
- [ ] Cerrar y reabrir la app conserva todo.
- [ ] Cambiar de día a medianoche permite volver a cumplir.
- [ ] Las herramientas de prueba permiten ver los 8 estados en pocos minutos.

## 7. Fuera de alcance (MVP 1)

- Calles, autos, personas, aves, obreros que esquivan o reaccionan (a árboles, al camión o entre ellos).
- Hora del día real (luces y cielo).
- Energía de la obra, abandono y derrumbe.
- Varios hábitos y varios tipos de edificio (un solo tipo).
- Recordatorios y notificaciones (la hora se captura pero no se usa), cuenta, sincronización, widget.
- Modo pausa, grupos de hábitos, lista de hábitos, panel flexible.

## 8. Features

| Feature | Spec |
|---|---|
| Dominio: hábito, función de construcción y reglas de día | [docs/specs/2026-12-07-domain-habit/](../docs/specs/2026-12-07-domain-habit/) (hecha 2026-12-07) |
| Mapa con cámara (arrastre y zoom) | [docs/specs/2026-12-07-map-camera/](../docs/specs/2026-12-07-map-camera/) (hecha 2026-12-07) |
| Terreno y árboles con semilla fija | [docs/specs/2026-12-07-terrain-trees/](../docs/specs/2026-12-07-terrain-trees/) (hecha 2026-12-07) |
| Selección de parcela y validez | [docs/specs/2026-12-08-plot-selection/](../docs/specs/2026-12-08-plot-selection/) (hecha 2026-12-08) |
| Formulario y guardado local del hábito | [docs/specs/2026-12-09-habit-form/](../docs/specs/2026-12-09-habit-form/) (hecha 2026-12-10) |
| Formulario y guardado local del hábito | TODO |
| Edificio en estado 0 y badge | [docs/specs/2026-12-10-building-state-0/](../docs/specs/2026-12-10-building-state-0/) (hecha 2026-12-11) |
| Casilla de cumplido y cambio de día | [docs/specs/2026-12-11-habit-checkbox/](../docs/specs/2026-12-11-habit-checkbox/) (hecha 2026-12-16) |
| Estados 1 a 7 del edificio y animación de avance | [docs/specs/2026-12-17-building-stages/](../docs/specs/2026-12-17-building-stages/) (hecha 2026-12-21) |
| Estados 1 a 7 del edificio y animación de avance | TODO |
| Detalle del hábito (cajón «Ver mis edificios») | [docs/specs/2026-12-22-habit-detail/](../docs/specs/2026-12-22-habit-detail/) (hecha 2026-12-28) |
| Herramientas de prueba (modo desarrollo) | [docs/specs/2026-12-28-dev-tools/](../docs/specs/2026-12-28-dev-tools/) (hecha 2026-12-29) |
| Obreros que caminan | [docs/specs/2026-12-29-walking-workers/](../docs/specs/2026-12-29-walking-workers/) (hecha 2026-12-30) |

## Preguntas abiertas

- **Nombre de la ciudad:** ¿es editable en el MVP o es un texto fijo?

## Resueltas

- 2026-12-07: los árboles no invalidan la parcela; se retiran al crear el hábito.
- 2026-12-07: mapa de 16×16 tiles (se ve casi entero a 0,5× y obliga a arrastrar a 1×; 256 tiles no exigen rendimiento).
- 2026-12-07: el título del mapa muestra la fecha actual.
- 2026-12-07: al completar el día 7 el hábito queda completado y no se puede seguir tildando.
