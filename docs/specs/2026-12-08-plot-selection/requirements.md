# Requirements: Selección de parcela y validez

**Estado:** Aprobado (2026-12-08)
**Fecha:** 2026-12-08

## Resumen

Permite elegir dónde construir: tocar el terreno muestra una parcela de 2×2 tiles centrada en el dedo, verde si entra entera en el mapa y roja si no, con los botones "Construir acá" y "Cancelar". En la primera apertura un cartel invita a tocar el terreno. Confirmar deja la parcela elegida para que la feature siguiente (formulario y guardado) cree el hábito. Ver `context/spec.md` (sección 5, puntos 2 y 3) y `context/design-system.md` (Cartel de bienvenida, Parcela fantasma, Botones de parcela).

## Fuera de alcance

- Formulario del hábito, guardado y centrado de la cámara en la parcela (feature "Formulario y guardado local del hábito").
- Retirar los árboles de la parcela: `CityGame.clearPlot` lo llama la feature que crea el hábito.
- Título del mapa con nombre de la ciudad y fecha.
- Volver a elegir otra parcela después de confirmar.
- Marcador de parcela libre (borde punteado naranja).

## Requirements

### Requirement 1: Cartel de bienvenida

**Historia de usuario:** Como persona de prueba, quiero un cartel que me diga qué hacer al abrir la app para saber cómo empezar mi ciudad.

**Criterios de aceptación:**

- 1.1 **Dado** que no hay parcela en pantalla ni confirmada, **cuando** se muestra la app, **entonces** se ve el cartel "Elegí una parcela para construir tu hábito" con el ícono de ubicación.
- 1.2 **Dado** que se ve el cartel, **cuando** se toca el terreno y aparece una parcela, **entonces** el cartel deja de verse.
- 1.3 **Dado** que hay una parcela en pantalla, **cuando** se toca "Cancelar", **entonces** el cartel vuelve a verse.
- 1.4 **Dado** que la parcela está confirmada, **cuando** se muestra la app, **entonces** el cartel no se ve.

### Requirement 2: Parcela bajo el dedo

**Historia de usuario:** Como persona de prueba, quiero que la parcela aparezca donde toco para elegir el lugar sin esfuerzo.

**Criterios de aceptación:**

- 2.1 **Dado** un toque que cae en el punto de tile (x, y), **cuando** se calcula la parcela, **entonces** su origen es la esquina de tile más cercana menos 1 en cada eje, de modo que esa esquina queda en el centro del 2×2; por ejemplo, un toque en (5,4; 7,6) da la parcela (4, 7).
- 2.2 **Dado** un toque exactamente a mitad de camino entre dos esquinas (por ejemplo, x = 5,5), **cuando** se calcula la parcela, **entonces** el resultado es siempre el mismo y queda fijado en un test.
- 2.3 **Dado** que no hay parcela en pantalla, **cuando** se toca un punto de la pantalla, **entonces** aparece la parcela que corresponde a ese punto según la posición y el zoom actuales de la cámara.
- 2.4 **Dado** que hay una parcela en pantalla, **cuando** se toca otro lugar, **entonces** la parcela se mueve al nuevo lugar.
- 2.5 **Dado** cualquier estado de la selección, **cuando** se arrastra o se pellizca el mapa, **entonces** la selección no cambia y la cámara se mueve como antes.

### Requirement 3: Validez de la parcela

**Historia de usuario:** Como persona de prueba, quiero ver claramente si la parcela sirve o no para no intentar construir donde no se puede.

**Criterios de aceptación:**

- 3.1 **Dado** una parcela cuyos 4 tiles están dentro del mapa de 16×16 (origen entre 0 y 14 en ambos ejes), **cuando** se muestra, **entonces** es válida y se dibuja en `green` (relleno translúcido y borde) con un círculo `green` y un check `cream` en el centro.
- 3.2 **Dado** una parcela con al menos un tile fuera del mapa (origen menor que 0 o mayor que 14 en algún eje), **cuando** se muestra, **entonces** es inválida y se dibuja en `coral` (relleno translúcido y borde) con un círculo `coral` y una cruz `cream` en el centro.
- 3.3 **Dado** las parcelas de las 4 esquinas del mapa ((0, 0), (14, 0), (0, 14) y (14, 14)), **cuando** se evalúa su validez, **entonces** las 4 son válidas.
- 3.4 **Dado** un toque sobre el fondo, lejos del terreno, **cuando** se calcula la parcela, **entonces** se muestra igual en ese lugar, inválida.
- 3.5 **Dado** una parcela dentro del mapa que se superpone con árboles u otros elementos, **cuando** se evalúa su validez, **entonces** es válida: los elementos no bloquean la parcela.
- 3.6 **Dado** una parcela en pantalla, **cuando** se dibuja, **entonces** queda por encima de los árboles y demás elementos, sin que ninguno la tape.

### Requirement 4: Botones de parcela

**Historia de usuario:** Como persona de prueba, quiero botones para confirmar o descartar la parcela para decidir con tranquilidad dónde construir.

**Criterios de aceptación:**

- 4.1 **Dado** que hay una parcela en pantalla, **cuando** se muestra la app, **entonces** se ven los botones "Construir acá" y "Cancelar".
- 4.2 **Dado** que no hay parcela en pantalla o que la parcela está confirmada, **cuando** se muestra la app, **entonces** los botones no se ven.
- 4.3 **Dado** una parcela válida en pantalla, **cuando** se muestran los botones, **entonces** "Construir acá" está habilitado y la tarjeta muestra el ícono de check, el título "Parcela lista" y el texto "Tocá otro lugar si querés moverla.".
- 4.4 **Dado** una parcela inválida en pantalla, **cuando** se muestran los botones, **entonces** "Construir acá" está deshabilitado y la tarjeta muestra el ícono "!", el título "Esa parcela se sale del terreno" y el texto "Tocá un lugar más adentro para construir tu hábito.".
- 4.5 **Dado** que hay una parcela en pantalla, **cuando** se toca "Cancelar", **entonces** la parcela desaparece y no queda ninguna seleccionada.

### Requirement 5: Confirmar la parcela

**Historia de usuario:** Como persona de prueba, quiero confirmar la parcela elegida para pasar a crear mi hábito en ese lugar.

**Criterios de aceptación:**

- 5.1 **Dado** una parcela válida en pantalla, **cuando** se toca "Construir acá", **entonces** la parcela queda confirmada: sigue dibujada en verde y los botones dejan de verse.
- 5.2 **Dado** una parcela inválida, **cuando** se pide confirmarla (aunque el botón esté deshabilitado), **entonces** la selección no cambia.
- 5.3 **Dado** que la parcela está confirmada, **cuando** se toca el terreno, **entonces** la selección no cambia.
- 5.4 **Dado** que la parcela está confirmada, **cuando** se mira el terreno, **entonces** los árboles de la parcela siguen ahí: confirmar no los retira.

## Preguntas abiertas

- Ninguna.
