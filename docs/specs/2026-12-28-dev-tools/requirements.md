# Requirements: Herramientas de prueba

**Estado:** Aprobado (2026-12-28)
**Fecha:** 2026-12-28

## Resumen

En la versión de desarrollo (`debug`), un botón chico arriba a la derecha abre un menú con dos herramientas: "Avanzar un día" y "Reiniciar". Sirven para recorrer los 8 estados del edificio en pocos minutos, alternando la casilla de cumplido con "Avanzar un día", y para empezar de cero. En la versión que recibe la persona de prueba (`release`) no existen. Cierran el último criterio de `context/spec.md` §6 ("Las herramientas de prueba permiten ver los 8 estados en pocos minutos") y cambian el §5.11: "Cumplir hoy" no se hace porque ya lo hace la casilla del badge y de la tarjeta (decisión del usuario, 2026-12-28, brainstorming).

## Fuera de alcance

- Un botón "Cumplir hoy": lo hacen la casilla del badge y la de la tarjeta, con su animación.
- Mostrar las herramientas en una versión `release` o `profile`, o con una opción al armar la app (`--dart-define`).
- Retroceder un día, saltar varios días de una vez o elegir una fecha.
- Pedir confirmación antes de reiniciar.
- Una animación o un aviso al avanzar el día o al reiniciar (salvo el aviso de error al guardar o borrar).
- Agregar un componente de menú al DS: el menú es una herramienta de desarrollo y usa el de Flutter.
- Cambiar el reloj del teléfono o el cálculo de "hoy" de la app.

## Requirements

### Requirement 1: Acceso a las herramientas

**Historia de usuario:** Como quien desarrolla la app, quiero un botón de herramientas que solo exista en la versión de desarrollo para probar la app sin que la persona de prueba lo vea.

**Criterios de aceptación:**

- 1.1 **Dado** la versión `debug`, **cuando** se muestra la pantalla, **entonces** aparece arriba a la derecha, dentro del área segura, un botón con un ícono de llave inglesa, con o sin hábito creado.
- 1.2 **Dado** una versión que no es `debug`, **cuando** se muestra la pantalla, **entonces** el botón no existe en el árbol de widgets.
- 1.3 **Dado** el botón a la vista, **cuando** se mide su zona táctil, **entonces** mide al menos 44 × 44.
- 1.4 **Dado** el botón a la vista, **cuando** se mide su lugar, **entonces** no se superpone con el cajón "Ver mis edificios" (plegado o desplegado), la tarjeta de parcela ni el formulario de hábito.
- 1.5 **Dado** un lector de pantalla activo, **cuando** llega al botón, **entonces** lo anuncia como botón con la etiqueta "Herramientas de prueba".
- 1.6 **Dado** el botón a la vista, **cuando** se toca, **entonces** se abre un menú con "Avanzar un día" y "Reiniciar", en ese orden.
- 1.7 **Dado** el menú abierto, **cuando** se elige una opción o se toca fuera del menú, **entonces** el menú se cierra.

### Requirement 2: Avanzar un día

**Historia de usuario:** Como quien desarrolla la app, quiero pasar al día siguiente sin esperar a la medianoche para cumplir el hábito varias veces seguidas y ver cada estado del edificio.

**Criterios de aceptación:**

- 2.1 **Dado** un hábito con los días cumplidos 13 y 14 de diciembre y hoy 14 de diciembre, **cuando** se elige "Avanzar un día", **entonces** los días cumplidos pasan a ser 12 y 13 de diciembre, hoy queda sin cumplir, y la casilla del badge y la de la tarjeta quedan sin tildar y habilitadas.
- 2.2 **Dado** un hábito con días cumplidos, **cuando** se elige "Avanzar un día", **entonces** la cantidad de días cumplidos y la etapa del edificio no cambian, y no se reproduce ninguna animación de obra.
- 2.3 **Dado** un hábito, **cuando** se elige "Avanzar un día", **entonces** el nombre, el motivo, la hora del recordatorio, la parcela y la semilla quedan iguales.
- 2.4 **Dado** días cumplidos que cruzan de mes o de año (1 de marzo, 1 de enero), **cuando** se elige "Avanzar un día", **entonces** pasan al día anterior correcto (28 o 29 de febrero según el año, 31 de diciembre del año anterior).
- 2.5 **Dado** un hábito sin cumplir hoy, **cuando** se elige "Avanzar un día", **entonces** la obra no retrocede: la cantidad de días cumplidos y la etapa quedan iguales ("faltar un día detiene la obra", `context/spec.md` §5.8).
- 2.6 **Dado** un hábito inaugurado (7 días cumplidos), **cuando** se elige "Avanzar un día", **entonces** las fechas se corren igual, el edificio sigue inaugurado y la casilla sigue deshabilitada.
- 2.7 **Dado** que se eligió "Avanzar un día", **cuando** se cierra y se reabre la app, **entonces** el hábito tiene las fechas corridas.
- 2.8 **Dado** que el guardado falla, **cuando** se elige "Avanzar un día", **entonces** el hábito vuelve a como estaba antes y aparece el aviso de error "No pudimos guardar los cambios." con "Probá de nuevo en un rato.", el mismo de la casilla.
- 2.9 **Dado** que no hay hábito creado, **cuando** se abre el menú, **entonces** "Avanzar un día" aparece deshabilitado y elegirlo no hace nada.
- 2.10 **Dado** un hábito recién creado (estado 0), **cuando** se tilda la casilla y se elige "Avanzar un día" siete veces seguidas, **entonces** el edificio pasa por los estados 1 a 7 y termina inaugurado.

### Requirement 3: Reiniciar

**Historia de usuario:** Como quien desarrolla la app, quiero borrar el hábito y volver a la primera apertura para probar de nuevo la creación del hábito desde cero.

**Criterios de aceptación:**

- 3.1 **Dado** un hábito creado, **cuando** se elige "Reiniciar", **entonces**, sin pedir confirmación, el hábito guardado se borra y la app se muestra como en la primera apertura: terreno con todos los árboles (también los de la parcela), sin edificio, sin badge, sin cajón, con la tarjeta "Elegí una parcela para construir tu hábito" y la cámara en su encuadre inicial.
- 3.2 **Dado** que se eligió "Reiniciar", **cuando** se cierra y se reabre la app, **entonces** no hay hábito.
- 3.3 **Dado** que se eligió "Reiniciar", **cuando** se elige una parcela y se confirma el formulario, **entonces** se crea un hábito nuevo como en la primera apertura, en estado 0.
- 3.4 **Dado** una parcela elegida o el formulario de hábito abierto, **cuando** se elige "Reiniciar", **entonces** la app vuelve a la primera apertura, sin parcela elegida ni formulario.
- 3.5 **Dado** que no hay hábito creado, **cuando** se elige "Reiniciar", **entonces** la app vuelve a la primera apertura sin error.
- 3.6 **Dado** que el borrado falla, **cuando** se elige "Reiniciar", **entonces** la app no se rearma, el hábito sigue a la vista y guardado, y aparece el aviso "No pudimos guardar los cambios." con "Probá de nuevo en un rato.".
- 3.7 **Dado** la versión `debug`, **cuando** la app vuelve a la primera apertura después de reiniciar, **entonces** el botón de herramientas sigue a la vista.

## Preguntas abiertas

- Ninguna.
