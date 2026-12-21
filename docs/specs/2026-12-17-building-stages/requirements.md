# Requirements: Estados 1 a 7 del edificio y animación de avance

**Estado:** Aprobado (2026-12-17); modificado y aprobado el 2026-12-21 (camión desde el borde del mapa)
**Fecha:** 2026-12-17

## Resumen

El edificio del hábito pasa a mostrar el estado que le corresponde según los días cumplidos (0 a 7) y cada cambio de estado se ve con una animación corta: llega un camión, una nube de polvo tapa la obra, el edificio cambia debajo del polvo y rebota. Al destildar el día hay una corrección corta, al crear el hábito la obra arranca con la misma animación, y al inaugurar sale confeti. Obreros y grúa le dan vida a la obra. Ver `context/spec.md` (sección 5, puntos 5, 6 y 7) y `context/design-system.md` ("Estados del edificio", "Elementos de obra animados" y "Secuencias de cambio de estado").

## Fuera de alcance

- Mensajes de cumplir, de etapa y de inauguración (`Content System` §7.3, §7.4 y §7.7): feature aparte (`decisions.md`, 2026-12-17).
- Obreros que caminan, bajan del camión o siguen recorridos (`context/spec.md` §7).
- Calles o caminos: el camión llega por el pasto.
- Detalle del hábito, barra de 7 días y badge de etapa.
- Herramientas de prueba ("Cumplir hoy", "Avanzar un día", "Reiniciar"): feature posterior.
- Arte final: los estados se dibujan con formas simples y los materiales del DS, como el estado 0.
- Sonido y vibración.

## Requirements

### Requirement 1: El edificio muestra su estado

**Historia de usuario:** Como persona de prueba, quiero ver el edificio en la etapa que corresponde a mis días cumplidos para notar cuánto avanzó la obra.

**Criterios de aceptación:**

- 1.1 **Dado** un hábito con N días cumplidos (N de 0 a 7), **cuando** se muestra la escena, **entonces** el edificio dibuja el estado N de la tabla "Estados del edificio" de `context/design-system.md`.
- 1.2 **Dado** un hábito guardado con N días cumplidos, **cuando** se abre la app, **entonces** el edificio aparece directamente en el estado N, sin camión, polvo, rebote ni confeti.
- 1.3 **Dado** cualquier estado, **cuando** se dibuja, **entonces** comparte el anclaje (centro del rombo de la parcela) y no supera la altura máxima del encuadre (136 px sobre el centro del rombo de la parcela) de "Base y altura".
- 1.4 **Dado** un cambio de día sin cambio de días cumplidos (por ejemplo, la medianoche), **cuando** la escena recibe el hábito nuevo, **entonces** el edificio no cambia ni se anima.
- 1.5 **Dado** el edificio en cualquier estado, **cuando** se revisa en la escena, **entonces** sigue ordenado en profundidad con los árboles y la decoración igual que el estado 0.

### Requirement 2: Animación de avance al cumplir el día

**Historia de usuario:** Como persona de prueba, quiero ver que la obra avanza con una animación al tildar la casilla para sentir que mi cumplido construyó algo.

**Criterios de aceptación:**

En estos criterios, **V** es el tiempo de viaje del camión: la distancia en línea recta desde el punto donde aparece, en el borde del mapa, hasta donde estaciona junto a la parcela, recorrida a 3 tiles por segundo. Depende solo de la parcela: para una misma parcela, V es siempre el mismo.

- 2.1 **Dado** el edificio en el estado N (N de 0 a 5), **cuando** se tilda la casilla y el hábito pasa a N+1 días, **entonces** corre la secuencia de avance de "Secuencias de cambio de estado": el camión viaja desde el borde del mapa hasta estacionar junto a la parcela, levanta la caja, sale el polvo, el estado cambia en el pico del polvo, el edificio rebota y el camión vuelve marcha atrás hasta desaparecer en el borde.
- 2.2 **Dado** la secuencia de avance en curso, **cuando** todavía no pasaron V + 0,6 s, **entonces** el edificio sigue mostrando el estado N.
- 2.3 **Dado** la secuencia de avance en curso, **cuando** pasaron V + 0,6 s, **entonces** el edificio muestra el estado N+1.
- 2.4 **Dado** la secuencia de avance, **cuando** el polvo está en su pico, **entonces** la nube tapa la parcela, todo el alto del edificio (el mayor entre el estado N y el N+1) y el camión estacionado.
- 2.5 **Dado** la secuencia de avance, **cuando** el camión desapareció en el borde y el polvo se disipó, **entonces** la secuencia terminó: no quedan en la escena ni el camión ni el polvo, y el edificio queda en su tamaño normal.
- 2.6 **Dado** una parcela, **cuando** corre una secuencia con camión, **entonces** el camión entra por el borde del mapa más cercano a la parcela. Si hay empate, el orden es noreste (el borde de arriba a la derecha en pantalla), noroeste, sureste y suroeste.
- 2.7 **Dado** el camión de la secuencia, **cuando** se mueve, **entonces** va en línea recta a 3 tiles por segundo por un carril paralelo a uno de los dos lados de adelante de la parcela (los que miran a la cámara), sobre el pasto, sin camino y sin pisar la parcela; entra de frente y sale marcha atrás por el mismo carril. Si el lado de adelante toca el borde del mapa y el carril no entra en el pasto, usa el carril del lado de atrás paralelo, y el edificio lo tapa en parte según el orden en profundidad (2.10).
- 2.8 **Dado** el camión de la secuencia, **cuando** aparece y cuando desaparece, **entonces** está entero dentro del mapa, apoyado en el borde por el que entra.
- 2.9 **Dado** el camión de la secuencia, **cuando** entra por un borde de arriba (noreste o noroeste), **entonces** se ve de frente, con la cabina adelante; **cuando** entra por un borde de abajo (sureste o suroeste), **entonces** se ve de atrás, con la caja adelante y la cabina al fondo.
- 2.10 **Dado** el camión en su recorrido, **cuando** pasa cerca de un árbol, de la decoración o del edificio, **entonces** se ordena en profundidad con ellos como el edificio: lo que está más cerca de la cámara tapa a lo que está más lejos.

### Requirement 3: Inauguración con confeti

**Historia de usuario:** Como persona de prueba, quiero una celebración al completar el séptimo día para sentir que terminé la obra.

**Criterios de aceptación:**

- 3.1 **Dado** el edificio en el estado 6, **cuando** se tilda la casilla y el hábito pasa a 7 días, **entonces** corre la secuencia de avance hacia el estado 7 y, al disiparse el polvo (V + 0,8 s), sale el confeti con los colores del material Confeti.
- 3.2 **Dado** un hábito que se inauguró hoy, **cuando** se destilda y se vuelve a tildar el mismo día, **entonces** el confeti sale de nuevo.
- 3.3 **Dado** un hábito guardado con 7 días, **cuando** se abre la app, **entonces** no sale confeti.
- 3.4 **Dado** cualquier paso que no sea de 6 a 7, **cuando** corre su secuencia, **entonces** no sale confeti.
- 3.5 **Dado** el confeti, **cuando** termina su caída (1,5 s después de empezar: V + 2,3 s desde el inicio de la secuencia, o 1,65 s con "reducir movimiento"), **entonces** sus piezas ya no están en la escena; la secuencia termina cuando además el camión desapareció en el borde.

### Requirement 4: Corrección al destildar

**Historia de usuario:** Como persona de prueba, quiero que el edificio vuelva a la etapa anterior sin dramatismo si destildo por error para corregir sin que la app me castigue.

**Criterios de aceptación:**

- 4.1 **Dado** el edificio en el estado N (N de 1 a 7) cumplido hoy, **cuando** se destilda la casilla y el hábito pasa a N−1 días, **entonces** corre la secuencia de corrección de 0,6 s: polvo, cambio al estado N−1 en el pico y rebote al disiparse.
- 4.2 **Dado** la secuencia de corrección, **cuando** corre, **entonces** no aparece el camión ni sale confeti.
- 4.3 **Dado** la secuencia de corrección, **cuando** termina, **entonces** no queda polvo en la escena y el edificio muestra el estado N−1.

### Requirement 5: Inicio de obra al crear el hábito

**Historia de usuario:** Como persona de prueba, quiero ver que la obra arranca al crear el hábito para que la parcela marcada no aparezca de la nada.

**Criterios de aceptación:**

- 5.1 **Dado** que todavía no hay hábito, **cuando** se crea el hábito, **entonces** se retiran los árboles de la parcela, la cámara se centra en ella y corre la secuencia de avance de "sin edificio" al estado 0.
- 5.2 **Dado** la secuencia de inicio, **cuando** todavía no llegó el pico del polvo, **entonces** la parcela no muestra edificio.
- 5.3 **Dado** la secuencia de inicio, **cuando** termina, **entonces** el edificio muestra el estado 0.

### Requirement 6: Obreros y grúa

**Historia de usuario:** Como persona de prueba, quiero ver obreros y una grúa en movimiento para que la obra se sienta viva.

**Criterios de aceptación:**

- 6.1 **Dado** el edificio en un estado de 0 a 6, **cuando** se muestra la escena, **entonces** hay obreros delante de la obra, sobre la parcela, que alternan la pose a y la pose b cada 0,5 s.
- 6.2 **Dado** el edificio en el estado 7, **cuando** se muestra la escena, **entonces** no hay obreros.
- 6.3 **Dado** el edificio en el estado 3, 4 o 5, **cuando** se muestra la escena, **entonces** se ve la grúa; en cualquier otro estado, no. En el paso 5→6 la grúa se va con el cambio de estado, debajo del polvo.
- 6.4 **Dado** una secuencia de avance donde el estado nuevo tiene grúa (pasos 2→3, 3→4 y 4→5), **cuando** el polvo se disipa, **entonces** la pluma de la grúa gira 12° y vuelve a su posición.
- 6.5 **Dado** los obreros, **cuando** pasa el tiempo, **entonces** no cambian de lugar en la parcela.

### Requirement 7: Toques durante una secuencia y error al guardar

**Historia de usuario:** Como persona de prueba, quiero que el edificio siempre termine mostrando lo que realmente cumplí aunque toque rápido o falle el guardado para confiar en lo que veo.

**Criterios de aceptación:**

- 7.1 **Dado** una secuencia en curso, **cuando** el hábito cambia otra vez (por ejemplo, se destilda en medio del avance), **entonces** la secuencia en curso termina al instante (el edificio salta a su estado final y se quitan camión, polvo y confeti) y arranca la secuencia del cambio nuevo.
- 7.2 **Dado** cualquier serie de toques, **cuando** terminan todas las secuencias, **entonces** el edificio muestra el estado que corresponde a los días cumplidos del hábito.
- 7.3 **Dado** que nunca hay más de una secuencia, **cuando** se toca varias veces seguidas, **entonces** en la escena hay como máximo un camión y una nube de polvo.
- 7.4 **Dado** un toque que tilda la casilla, **cuando** falla el guardado y el hábito vuelve al estado anterior, **entonces** corre el avance y enseguida la corrección, y el edificio termina en el estado anterior.

### Requirement 8: Reducir movimiento

**Historia de usuario:** Como persona sensible al movimiento, quiero animaciones más quietas cuando el sistema lo pide para usar la app sin molestias.

**Criterios de aceptación:**

- 8.1 **Dado** "reducir movimiento" activo en el sistema, **cuando** el hábito cambia de días cumplidos, **entonces** el cambio de estado se hace con un fundido de polvo de 0,3 s, sin camión, sin rebote y sin giro de grúa.
- 8.2 **Dado** "reducir movimiento" activo, **cuando** se muestran los obreros, **entonces** quedan quietos en la pose a.
- 8.3 **Dado** "reducir movimiento" activo, **cuando** se pasa de 6 a 7, **entonces** el confeti sale con unas 12 piezas en vez de unas 40.

### Requirement 9: Fluidez y segundo plano

**Historia de usuario:** Como persona de prueba, quiero que la animación se vea fluida y no siga corriendo cuando no miro la app para que se sienta cuidada y no gaste batería.

**Criterios de aceptación:**

- 9.1 **Dado** el Samsung A55 en modo `--profile`, **cuando** corre la secuencia de inauguración (la más cargada), **entonces** la escena se mantiene en 60 fps.
- 9.2 **Dado** una secuencia en curso, **cuando** la app pasa a segundo plano y vuelve, **entonces** la secuencia sigue desde donde quedó y termina en el estado correcto.

## Preguntas abiertas

- Ninguna.
