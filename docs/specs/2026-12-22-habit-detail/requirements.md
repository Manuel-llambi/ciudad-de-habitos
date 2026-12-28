# Requirements: Detalle del hábito

**Estado:** Aprobado (2026-12-22). Cambiado el 2026-12-28 por decisión del usuario: la tarjeta queda como la pantalla del diseño (Requirement 4).
**Fecha:** 2026-12-22

## Resumen

Una vez creado el hábito, abajo de la pantalla aparece un cajón "Ver mis edificios". Al desplegarlo muestra una tarjeta con el detalle del hábito (nombre, día y si se cumplió hoy, estado del edificio, porcentaje y barra de 7 días), una casilla para cumplir el día, que funciona igual que la del badge, y el botón "Ver en el mapa" deshabilitado (cambiado el 2026-12-28 por decisión del usuario: la tarjeta sigue la pantalla del diseño; ya no muestra el motivo ni la hora). También muestra el botón "Construir nuevo hábito", deshabilitado porque el MVP tiene un solo hábito. Ver `context/spec.md` (sección 5, punto 9), `context/design-system.md` (Detalle del hábito) y las pantallas `sources/screenshots/Home - drawer plegado@2x.png` y `Home - drawer desplegado@2x.png`.

## Fuera de alcance

- Varios hábitos: el cajón muestra siempre una sola tarjeta (`context/spec.md` §7).
- Que el botón "Construir nuevo hábito" haga algo, y cualquier mensaje que explique por qué está deshabilitado.
- El botón flotante "+ Crear hábito" de la pantalla plegada.
- Que "Ver en el mapa" haga algo: se muestra deshabilitado, sin comportamiento y sin mensaje (cambiado el 2026-12-28 por decisión del usuario; antes quedaba fuera de la tarjeta).
- Mostrar el motivo y la hora del recordatorio en la tarjeta: se siguen guardando, pero la tarjeta no los muestra (cambiado el 2026-12-28 por decisión del usuario).
- El cajón con la ciudad vacía: sin hábito, la parte de abajo sigue con la tarjeta de parcela y el formulario, como hoy.
- Editar el hábito (nombre, motivo, hora) desde la tarjeta.
- Mensajes de cumplir, de etapa y de inauguración (`Content System` §7.3, §7.4, §7.7).
- Construir en `ds_ui` las piezas que faltan (cajón, casilla, barra, tarjeta, chip): las construye el usuario en el DS; esta feature las consume.

## Requirements

### Requirement 1: Cajón plegado

**Historia de usuario:** Como persona de prueba, quiero ver abajo de la pantalla un acceso a mis edificios para encontrar el detalle de mi hábito sin buscarlo en el mapa.

**Criterios de aceptación:**

- 1.1 **Dado** que no hay hábito creado, **cuando** se muestra la pantalla, **entonces** no aparece el cajón y la parte de abajo muestra lo mismo que hoy (tarjeta de parcela o formulario).
- 1.2 **Dado** que hay un hábito creado, **cuando** se muestra la pantalla, **entonces** aparece el cajón plegado con el grab handle, el título "Ver mis edificios" y, a la derecha, "1 edificio".
- 1.3 **Dado** el formulario de hábito abierto, **cuando** se confirma y el hábito se guarda, **entonces** el formulario desaparece y aparece el cajón plegado.
- 1.4 **Dado** una cantidad de edificios, **cuando** se arma el texto del conteo, **entonces** dice "1 edificio" para 1 y "{n} edificios" para cualquier otra cantidad (por ejemplo "0 edificios", "4 edificios").
- 1.5 **Dado** el cajón desplegado, **cuando** se cierra y se reabre la app, **entonces** el cajón aparece plegado.

### Requirement 2: Desplegar y plegar el cajón

**Historia de usuario:** Como persona de prueba, quiero abrir y cerrar el cajón con un toque o arrastrando para ver el detalle cuando quiero y volver al mapa.

**Criterios de aceptación:**

- 2.1 **Dado** el cajón plegado, **cuando** se toca la fila del título, **entonces** el cajón se despliega.
- 2.2 **Dado** el cajón plegado, **cuando** se arrastra el grab handle hacia arriba, **entonces** el cajón se despliega.
- 2.3 **Dado** el cajón desplegado, **cuando** se toca la fila del título, **entonces** el cajón se pliega.
- 2.4 **Dado** el cajón desplegado, **cuando** se arrastra hacia abajo, **entonces** el cajón se pliega.
- 2.5 **Dado** el cajón desplegado, **cuando** se mide su alto, **entonces** mide lo que ocupa su contenido (título, botón y tarjeta) y el resto de la pantalla sigue mostrando el mapa.
- 2.6 **Dado** "reducir movimiento" apagado, **cuando** el cajón se despliega o se pliega, **entonces** se desliza, con una duración de la escala de tokens del DS (la animación es de la app; ver design.md, "Gesto y movimiento del cajón"). El plegado es el despliegue al revés: el contenido sigue a la vista mientras el cajón baja y se va tapando desde abajo; no desaparece antes de que el cajón empiece a bajar (cambio pedido por el usuario en el A55, 2026-12-28).
- 2.7 **Dado** "reducir movimiento" encendido, **cuando** el cajón se despliega o se pliega, **entonces** cambia en el mismo frame, sin deslizarse.
- 2.8 **Dado** el cajón plegado o desplegado, **cuando** se arrastra o se toca el mapa por encima del cajón, **entonces** el mapa responde como siempre (arrastre, zoom y casilla del badge).

### Requirement 3: Botón "Construir nuevo hábito" deshabilitado

**Historia de usuario:** Como persona de prueba, quiero ver el botón de crear otro hábito para saber hacia dónde va la app, sin que me deje hacer algo que todavía no existe.

**Criterios de aceptación:**

- 3.1 **Dado** el cajón desplegado, **cuando** se muestra su contenido, **entonces** arriba de la tarjeta aparece el botón "Construir nuevo hábito" con ícono `plus`, con el aspecto deshabilitado del `Button` del DS.
- 3.2 **Dado** el botón deshabilitado, **cuando** se toca, **entonces** no pasa nada: ni cambia la pantalla, ni aparece un mensaje, ni se pliega el cajón.
- 3.3 **Dado** el botón deshabilitado, **cuando** el lector de pantalla lo enfoca, **entonces** lo anuncia como botón deshabilitado con la etiqueta "Construir nuevo hábito".

### Requirement 4: Tarjeta del hábito

**Historia de usuario:** Como persona de prueba, quiero ver en un solo lugar cómo va mi hábito para saber cuánto falta y si ya cumplí hoy.

**Criterios de aceptación:**

- 4.1 **Dado** el cajón desplegado, **cuando** se muestra la tarjeta, **entonces** se ve el nombre del hábito y debajo el texto del día de 4.7 o 4.8; no se ve "Edificio residencial". (Cambiado el 2026-12-28 por decisión del usuario: antes debajo del nombre iba "Edificio residencial".)
- 4.2 **Dado** un hábito con motivo, **cuando** se muestra la tarjeta, **entonces** el motivo no se ve; el hábito lo sigue guardando. (Cambiado el 2026-12-28 por decisión del usuario: antes se veía el motivo completo debajo del encabezado.)
- 4.3 **Dado** un hábito con motivo y el mismo hábito sin motivo, **cuando** se muestra la tarjeta, **entonces** las dos tarjetas miden lo mismo y ninguna tiene un texto vacío ni un hueco. (Cambiado el 2026-12-28 por decisión del usuario: antes, sin motivo, no aparecía la línea del motivo.)
- 4.4 **Dado** un hábito con N días cumplidos, **cuando** se muestra la tarjeta, **entonces** a la derecha del nombre hay un chip, sin ícono, con el nombre del estado de la tabla de `context/spec.md` §5.7: 0 "Parcela marcada", 1 "Excavación", 2 "Cimientos", 3 "Estructura", 4 "Pisos bajos", 5 "Pisos altos", 6 "Techo y vidrios", 7 "Inaugurado". (Cambiado el 2026-12-28 por decisión del usuario: antes el chip iba con un ícono, a la izquierda de la fila del porcentaje.)
- 4.5 **Dado** un hábito con N días cumplidos, **cuando** se muestra la tarjeta, **entonces** el porcentaje es N/7 redondeado al entero más cercano: 0%, 14%, 29%, 43%, 57%, 71%, 86% y 100% (sin espacio, ver design.md) para N = 0 a 7, y se ve a la derecha, arriba de la barra. (Ubicación cambiada el 2026-12-28 por decisión del usuario: la fila del porcentaje ya no lleva el chip.)
- 4.6 **Dado** un hábito con N días cumplidos, **cuando** se muestra la tarjeta, **entonces** la barra está rellena en N/7 de su largo.
- 4.7 **Dado** un hábito con N días cumplidos y cumplido hoy, **cuando** se muestra la tarjeta, **entonces** debajo del nombre dice "Día N de 7 · cumplido hoy" y el borde de la tarjeta es `success.default`. (Cambiado el 2026-12-28 por decisión del usuario: antes el texto iba en el pie.)
- 4.8 **Dado** un hábito con N días cumplidos y sin cumplir hoy, **cuando** se muestra la tarjeta, **entonces** debajo del nombre dice "Día N de 7 · pendiente hoy" y el borde de la tarjeta es el normal de la tarjeta. (Cambiado el 2026-12-28 por decisión del usuario: antes el texto iba en el pie.)
- 4.9 **Dado** un hábito con hora de recordatorio, **cuando** se muestra la tarjeta, **entonces** no se ven la campana ni la hora; el hábito la sigue guardando. (Cambiado el 2026-12-28 por decisión del usuario: antes, a la derecha del pie, iban la campana y la hora en formato de 24 h.)
- 4.10 **Dado** la tarjeta visible con el hábito cumplido hoy, **cuando** llega la medianoche local, **entonces** el texto del día pasa a "pendiente hoy" y el borde vuelve al normal, sin tocar nada.
- 4.11 **Dado** un hábito con 7 días cumplidos, **cuando** se muestra la tarjeta, **entonces** el chip dice "Inaugurado", el porcentaje es 100 % y la barra está llena.
- 4.12 **Dado** el cajón desplegado, **cuando** se muestra la tarjeta, **entonces** abajo a la derecha, debajo de la barra, está el botón "Ver en el mapa" con el aspecto deshabilitado del `Button` del DS; al tocarlo no pasa nada (ni cambia la pantalla, ni aparece un mensaje, ni se pliega el cajón, ni cambia el hábito), y el lector de pantalla lo anuncia como botón deshabilitado con la etiqueta "Ver en el mapa". (Agregado el 2026-12-28 por decisión del usuario.)

### Requirement 5: Cumplir el día desde la tarjeta

**Historia de usuario:** Como persona de prueba, quiero tildar mi hábito desde la tarjeta y ver avanzar la obra para no tener que buscar el badge en el mapa.

**Criterios de aceptación:**

- 5.1 **Dado** un hábito sin cumplir hoy y sin completar, **cuando** se toca la casilla de la tarjeta, **entonces** el hábito suma el día de hoy, igual que al tocar la casilla del badge.
- 5.2 **Dado** un hábito cumplido hoy, **cuando** se toca la casilla de la tarjeta, **entonces** el hábito resta el día de hoy, igual que al tocar la casilla del badge.
- 5.3 **Dado** el cajón desplegado, **cuando** se toca la casilla de la tarjeta, **entonces** el cajón sigue desplegado.
- 5.4 **Dado** un toque en la casilla del badge o en la de la tarjeta, **cuando** cambia el hábito, **entonces** las dos casillas, el chip, el porcentaje, la barra, el texto del día y el borde muestran el mismo estado. ("El pie" pasa a "el texto del día" el 2026-12-28: el texto se mudó debajo del nombre.)
- 5.5 **Dado** un hábito con 7 días cumplidos y sin cumplir hoy (completado otro día), **cuando** se muestra la tarjeta, **entonces** la casilla se ve tildada y deshabilitada, y tocarla no cambia nada.
- 5.6 **Dado** que el guardado falla, **cuando** se toca la casilla de la tarjeta, **entonces** el hábito vuelve a como estaba antes del toque y aparece el mismo aviso de error que con el badge (`Content System` §7.9).

### Requirement 6: Accesibilidad

**Historia de usuario:** Como persona que usa un lector de pantalla, quiero que el cajón y la tarjeta digan qué son y en qué estado están.

**Criterios de aceptación:**

- 6.1 **Dado** el cajón, **cuando** el lector de pantalla enfoca la fila del título, **entonces** la anuncia como botón con la etiqueta "Ver mis edificios, 1 edificio" y dice si está desplegado o plegado.
- 6.2 **Dado** la tarjeta visible, **cuando** el lector de pantalla enfoca su casilla, **entonces** la anuncia como casilla con la etiqueta "Cumplir «{hábito}» hoy" y su estado (tildada o no; deshabilitada en el caso de 5.5).
- 6.3 **Dado** la tarjeta visible, **cuando** se mide la zona táctil de la casilla y de la fila del título, **entonces** cada una mide al menos 44×44.

### Requirement 7: Verificación en el dispositivo

**Historia de usuario:** Como persona de prueba, quiero que el cajón funcione en mi teléfono real para confiar en la app durante la semana.

**Criterios de aceptación:**

- 7.1 **Dado** la app en el A55 con un hábito creado, **cuando** se despliega el cajón y se tilda la casilla de la tarjeta, **entonces** el cajón sigue desplegado, la tarjeta muestra el día sumado y, al plegarlo, el edificio en el mapa está en el estado nuevo.
- 7.2 **Dado** el cajón desplegado en el A55, **cuando** se compara con `sources/screenshots/Home - drawer desplegado@2x.png`, **entonces** coincide en orden y estilo de las piezas, salvo lo que esta feature deja fuera de alcance.

## Preguntas abiertas

- ~~Textos que no están en el `Content System`~~ **Resuelto (2026-12-22):** se agregaron al `Content System` como §7.10, por pedido del usuario.
- "Ver en el mapa" no está en el `Content System` (`sources/` es solo lectura): el texto lo decidió el usuario el 2026-12-28 y queda en `context/decisions.md`.
- Nombres y API de las piezas de `ds_ui` que faltan (cajón, casilla, barra, tarjeta, chip): los define el usuario al construirlas. Hasta entonces, las tareas de interfaz quedan bloqueadas.
