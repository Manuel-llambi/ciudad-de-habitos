# Requirements: Edificio en estado 0 y badge

**Estado:** Aprobado (2026-12-10)
**Fecha:** 2026-12-10

## Resumen

Cuando existe el hábito, su parcela muestra el edificio en estado 0 ("Parcela marcada") y, flotando sobre ella, un badge con la casilla de cumplido y el nombre del hábito. Es el primer paso visible de la obra y la base sobre la que la feature siguiente conecta la casilla. Ver `context/spec.md` (sección 5, punto 5) y `context/design-system.md` (Estados del edificio, Base y altura, Badge del edificio).

## Fuera de alcance

- El obrero del estado 0: queda pendiente de definir (ver `context/decisions.md`, 2026-12-10).
- Tildar la casilla, sumar días, la animación de avance y el cambio de día (feature "Casilla de cumplido, animación de avance y cambio de día").
- Dibujar los estados 1 a 7 del edificio.
- Retirar los árboles y centrar la cámara al crear el hábito: ya lo hace la feature "Formulario y guardado local del hábito".
- Mantener el badge visible cuando la parcela sale de la pantalla (fijarlo a los bordes).
- Panel de detalle del hábito.
- Descripción de la casilla para lectores de pantalla: entra con la feature de la casilla, cuando refleje si está tildada (decisión del usuario, 2026-12-10).

## Requirements

### Requirement 1: Edificio en estado 0 sobre la parcela

**Historia de usuario:** Como persona de prueba, quiero ver mi parcela marcada como obra apenas creo el hábito para sentir que la construcción empezó.

**Criterios de aceptación:**

- 1.1 **Dado** que no hay hábito guardado, **cuando** se muestra la escena, **entonces** no hay ningún edificio en el mapa.
- 1.2 **Dado** el formulario completo, **cuando** se toca "Empezar obra" y el hábito se guarda, **entonces** aparece un edificio en estado 0 anclado al centro del rombo de la parcela del hábito.
- 1.3 **Dado** un hábito guardado, **cuando** se abre la app, **entonces** la escena arranca con el edificio en estado 0 sobre la parcela del hábito.
- 1.4 **Dado** un hábito con 0 días cumplidos, **cuando** se dibuja el edificio, **entonces** se dibuja el estado 0: la parcela 2×2 con pasto y plataforma de 2 px, 4 estacas con banderines, la cinta naranja y crema y el cartel de obra, con los colores de los tokens de escena de `context/design-system.md`.
- 1.5 **Dado** el edificio y árboles cercanos, **cuando** se dibuja la escena, **entonces** el orden de dibujo del edificio sale de su profundidad con la misma regla que los árboles, de modo que lo que está más adelante tapa a lo que está más atrás.

### Requirement 2: Badge sobre la parcela

**Historia de usuario:** Como persona de prueba, quiero ver sobre mi obra el nombre del hábito y la casilla de cumplido para saber de un vistazo qué estoy construyendo.

**Criterios de aceptación:**

- 2.1 **Dado** que no hay hábito, **cuando** se muestra la app, **entonces** no se ve ningún badge.
- 2.2 **Dado** un hábito, **cuando** se muestra la app, **entonces** se ve un badge con la casilla vacía a la izquierda, y el nombre del hábito, sin badge de etapa.
- 2.3 **Dado** el badge visible, **cuando** se mide la casilla, **entonces** se dibuja de 32×32 y su zona táctil es de al menos 44×44.
- 2.4 **Dado** el badge visible, **cuando** se toca la casilla, **entonces** no cambia nada: ni el hábito guardado ni lo que se ve.
- 2.5 **Dado** un nombre de 24 caracteres que no entra en el ancho máximo del badge, **cuando** se muestra el badge, **entonces** el nombre queda en una sola línea y termina en "…".
- 2.6 **Dado** el badge visible, **cuando** se revisa su estilo, **entonces** respeta el "Badge del edificio" de `context/design-system.md`.

### Requirement 3: El badge sigue a la parcela

**Historia de usuario:** Como persona de prueba, quiero que el badge acompañe a mi obra cuando muevo o acerco el mapa para no perder de vista cuál es.

**Criterios de aceptación:**

- 3.1 **Dado** una vista de cámara (centro y zoom), **cuando** un punto del mundo se pasa a pantalla y de vuelta al mundo, **entonces** se obtiene el mismo punto, para cualquier zoom entre 0,5× y 2,5×.
- 3.2 **Dado** un hábito, **cuando** se muestra el badge, **entonces** queda centrado en horizontal debajo del punto de pantalla que corresponde a la esquina sur (inferior) de la parcela, con su borde superior 8 px de pantalla por debajo de ese punto, con cualquier zoom (corrección de la revisión en el A55, `context/decisions.md`, 2026-12-11).
- 3.3 **Dado** el badge visible, **cuando** se arrastra el mapa, se hace zoom o la cámara se centra en la parcela, **entonces** el badge se mueve a la nueva posición de pantalla calculada según 3.2.
- 3.4 **Dado** el badge visible, **cuando** cambia el zoom de la cámara, **entonces** el badge mantiene el mismo tamaño en pantalla.
- 3.5 **Dado** que el punto de anclaje del badge queda fuera de la pantalla, **cuando** se muestra la app, **entonces** el badge no se fija a los bordes: queda fuera de la vista igual que la parcela.

### Requirement 4: Rendimiento y persistencia en el dispositivo

**Historia de usuario:** Como persona de prueba, quiero que el mapa siga fluido y que mi obra siga ahí al reabrir la app para confiar en ella.

**Criterios de aceptación:**

- 4.1 **Dado** el edificio y el badge visibles en el A55, **cuando** se arrastra y se hace zoom en `--profile`, **entonces** la escena se mantiene en 60 fps.
- 4.2 **Dado** un hábito creado, **cuando** se cierra y se reabre la app, **entonces** se ven el mismo edificio en estado 0 y el mismo badge.

## Preguntas abiertas

- Ninguna.

## Resueltas

- 2026-12-10: el ícono del badge de etapa "Parcela marcada" es `flag` de Lucide (por los banderines de las estacas).
- 2026-12-10: el badge del mapa no lleva badge de etapa; solo casilla y nombre (decisión del usuario al planificar).
