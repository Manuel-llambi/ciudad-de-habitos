# Requirements: Obreros que caminan

**Estado:** Aprobado (2026-12-29)
Cambios 2026-12-29 (decisión del usuario, revisión de design): 1.7, 1.9, 2.5, 6.2, 7.1.
**Fecha:** 2026-12-29

## Resumen

Hoy los obreros de la obra martillan quietos delante del edificio (`context/design-system.md`, "No caminan"). Con esta feature, dos obreros del suelo dan la vuelta a la parcela, paran tres veces por vuelta a martillar mirando a la obra y siguen caminando; desde la etapa 4 se suman dos obreros que trabajan sobre el último piso. Todo sigue la referencia `sources/animacion/ObrerosCaminando.html` y la lámina `sources/animacion/Recorrido, cuadros clave y tiempos@2x.png`, y cumple el pedido del usuario anotado en `context/decisions.md` (2026-12-19). Diseño aprobado en brainstorming el 2026-12-29.

## Fuera de alcance

- Que los obreros esquiven árboles, rocas u otros elementos del terreno: el recorrido es fijo aunque pase por encima de ellos.
- Que los obreros reaccionen al camión (se aparten, se detengan) o a los toques del usuario.
- Obreros en el estado 7 (Inaugurado).
- Más de cuatro obreros, o caminos distintos según la etapa.
- Sonidos.
- Mostrar los obreros de arriba en las etapas 0 a 3.

## Requirements

### Requirement 1: Obreros del suelo que dan la vuelta a la parcela

**Historia de usuario:** Como persona que construye su hábito, quiero ver obreros caminando alrededor de mi obra para sentir que se está trabajando en ella.

**Criterios de aceptación:**

- 1.1 **Dado** un edificio en una etapa de 0 a 6, **cuando** se muestra la escena, **entonces** hay exactamente dos obreros del suelo, A y B.
- 1.2 **Dado** un edificio en la etapa 7, **cuando** se muestra la escena, **entonces** no hay obreros del suelo ni de arriba.
- 1.3 **Dado** los obreros del suelo, **cuando** caminan, **entonces** recorren un rombo centrado en la parcela y 1,3 veces más grande que ella (por fuera del cerco), en el orden esquina de arriba → derecha → abajo → izquierda → arriba de la pantalla.
- 1.4 **Dado** los obreros del suelo, **cuando** caminan, **entonces** avanzan a velocidad constante de 36 px por segundo sobre el suelo del mapa.
- 1.5 **Dado** el obrero A, **cuando** pasan 14,84 s, **entonces** completó una vuelta entera y vuelve a estar en la misma posición y haciendo lo mismo que al empezar (bucle).
- 1.6 **Dado** el obrero B, **cuando** se lo compara con A, **entonces** hace exactamente lo mismo que A con 7,42 s de atraso (media vuelta).
- 1.7 **Dado** un hábito recién creado, **cuando** aparecen los obreros, **entonces** arrancan en el segundo 0 del bucle: A en la esquina de arriba del recorrido y B en el punto que le corresponde por su atraso de 7,42 s (1.6), en el costado delantero derecho, unos 27 px antes de la esquina de abajo, a la que llega a los 0,75 s.
- 1.8 **Dado** un obrero del suelo que camina, **cuando** avanza hacia la izquierda o hacia la derecha de la pantalla, **entonces** mira hacia donde avanza.
- 1.9 **Dado** un obrero del suelo que camina, **cuando** se lo mira en el tiempo, **entonces** rebota hacia arriba 1,6 px y vuelve, una y otra vez, con el brazo abajo y sin martillo a la vista.

### Requirement 2: Paradas a martillar

**Historia de usuario:** Como persona que construye su hábito, quiero que los obreros paren a martillar la obra para que se vea que la están construyendo.

**Criterios de aceptación:**

- 2.1 **Dado** un obrero del suelo, **cuando** da una vuelta, **entonces** se detiene 3 veces, 1,5 s cada una: a mitad del costado trasero derecho, en el costado delantero derecho y en el costado trasero izquierdo. En el costado delantero izquierdo no se detiene.
- 2.2 **Dado** un obrero del suelo detenido, **cuando** pasa la parada, **entonces** da 3 golpes de martillo (brazo arriba 0,2 s, brazo abajo 0,25 s) y no se mueve de lugar.
- 2.3 **Dado** un obrero que martilla, **cuando** baja el brazo en cada golpe, **entonces** aparece una chispa amarilla de cuatro puntas junto al martillo, que crece y se apaga en menos de 0,3 s.
- 2.4 **Dado** un obrero del suelo detenido, **cuando** martilla, **entonces** mira hacia el edificio.
- 2.5 **Dado** los obreros A y B, **cuando** pasa cualquier momento del bucle, **entonces** nunca están detenidos los dos al mismo tiempo durante más de 0,5 s seguidos: coinciden detenidos solo dos veces por bucle, de 5,505 a 5,994 s (A en el costado delantero derecho, B en el trasero izquierdo) y de 12,925 a 13,414 s (A en el trasero izquierdo, B en el delantero derecho), como en la referencia.

### Requirement 3: Delante o detrás del edificio

**Historia de usuario:** Como persona que construye su hábito, quiero que los obreros pasen por detrás del edificio cuando van por atrás para que la escena se vea con profundidad.

**Criterios de aceptación:**

- 3.1 **Dado** un obrero del suelo en un costado trasero del recorrido (de la esquina izquierda a la de arriba y de ahí a la derecha), **cuando** se dibuja la escena, **entonces** queda dibujado detrás del edificio, que lo tapa donde se superponen.
- 3.2 **Dado** un obrero del suelo en un costado delantero del recorrido (de la esquina derecha a la de abajo y de ahí a la izquierda), **cuando** se dibuja la escena, **entonces** queda dibujado delante del edificio.
- 3.3 **Dado** un obrero del suelo que llega a la esquina derecha o izquierda, **cuando** dobla, **entonces** pasa de una capa a la otra en ese momento, sin aparecer dos veces.

### Requirement 4: Obreros de arriba

**Historia de usuario:** Como persona que construye su hábito, quiero ver obreros trabajando en lo más alto cuando el edificio ya tiene pisos para que se note que la obra sube.

**Criterios de aceptación:**

- 4.1 **Dado** un edificio en la etapa 4, 5 o 6, **cuando** se muestra la escena, **entonces** hay dos obreros de arriba, parados a la altura del último piso de ese estado.
- 4.2 **Dado** un edificio en una etapa de 0 a 3, o en la 7, **cuando** se muestra la escena, **entonces** no hay obreros de arriba.
- 4.3 **Dado** el obrero de arriba 1, **cuando** pasa el tiempo, **entonces** va y viene entre dos puntos del último piso: martilla 1,5 s en un punto, camina al otro, martilla 1,5 s y vuelve, en un ciclo de 7,42 s que se repite dos veces por bucle; mira hacia donde camina.
- 4.4 **Dado** el obrero de arriba 2, **cuando** pasa el tiempo, **entonces** se queda siempre en el mismo punto, mirando a la derecha, y martilla dos veces por bucle de 14,84 s (con 3 golpes y chispa cada vez).
- 4.5 **Dado** los obreros de arriba, **cuando** se dibuja la escena, **entonces** quedan dibujados delante del edificio.

### Requirement 5: Animación de obra y cambios de etapa

**Historia de usuario:** Como persona que construye su hábito, quiero que los obreros sigan trabajando mientras avanza la obra para que la escena no se corte.

**Criterios de aceptación:**

- 5.1 **Dado** una animación de obra en curso (camión, polvo, rebote del edificio), **cuando** pasa el tiempo, **entonces** los obreros siguen caminando y martillando como siempre.
- 5.2 **Dado** un cambio de etapa (al tildar o al destildar), **cuando** cambia el dibujo del edificio, **entonces** los obreros del suelo siguen en el punto del bucle donde estaban, sin volver al segundo 0.
- 5.3 **Dado** un paso de la etapa 3 a la 4, **cuando** cambia el dibujo del edificio, **entonces** aparecen los obreros de arriba en ese mismo momento, en el punto del bucle donde están los del suelo.
- 5.4 **Dado** un paso de la etapa 4 a la 3 (al destildar), **cuando** cambia el dibujo del edificio, **entonces** los obreros de arriba desaparecen en ese mismo momento.
- 5.5 **Dado** un paso de la etapa 6 a la 7, **cuando** aparece el edificio inaugurado, **entonces** desaparecen todos los obreros en ese mismo momento.
- 5.6 **Dado** un paso de una etapa a otra de 4 a 6, **cuando** cambia el dibujo del edificio, **entonces** los obreros de arriba pasan a la altura del último piso de la etapa nueva.

### Requirement 6: Reducir movimiento

**Historia de usuario:** Como persona que activó "reducir movimiento" en el teléfono, quiero que los obreros queden quietos para que la escena no se mueva de más.

**Criterios de aceptación:**

- 6.1 **Dado** "reducir movimiento" activado, **cuando** se muestra la escena, **entonces** cada obrero está quieto en una parada fija: A en la parada del costado delantero derecho, B en la del costado trasero izquierdo, y los de arriba en su punto de martillar.
- 6.2 **Dado** "reducir movimiento" activado, **cuando** pasa el tiempo, **entonces** los obreros no caminan, no rebotan, tienen el brazo abajo sin martillo a la vista, miran hacia el edificio (los del suelo) y no aparece ninguna chispa.
- 6.3 **Dado** "reducir movimiento" activado, **cuando** se dibuja la escena, **entonces** A queda delante del edificio y B detrás, según el costado en el que está su parada.
- 6.4 **Dado** la app abierta, **cuando** se activa o desactiva "reducir movimiento" en el teléfono, **entonces** los obreros pasan de inmediato a quietos o a moverse, sin reiniciar la app.

### Requirement 7: Aspecto del obrero

**Historia de usuario:** Como quien diseña la app, quiero que los obreros se vean como en la referencia para que la escena sea la que diseñé.

**Criterios de aceptación:**

- 7.1 **Dado** un obrero, **cuando** se dibuja, **entonces** se ve como en la referencia: cabeza redonda con casco, chaleco con franja, pantalón, una sombra ovalada en el piso y un martillo con mango y cabeza que solo se ve cuando levanta el brazo para golpear (al caminar y con el brazo abajo no se dibuja), con los colores definidos en `context/design-system.md`.
- 7.2 **Dado** un obrero, **cuando** se mide su dibujo, **entonces** mide unos 13 × 16 px (1,35 veces la figura base de la referencia) sobre el mapa de tiles de 64 × 32.
- 7.3 **Dado** un obrero que mira a la izquierda, **cuando** se dibuja, **entonces** es el mismo dibujo que mirando a la derecha, espejado.

### Requirement 8: Fluidez

**Historia de usuario:** Como persona que construye su hábito, quiero que la escena siga fluida con los obreros caminando para que la app no se trabe.

**Criterios de aceptación:**

- 8.1 **Dado** el Samsung A55 con un edificio en la etapa 5 (cuatro obreros), **cuando** pasa una animación de obra con camión y polvo, **entonces** la escena se mantiene en 60 fps (verificación manual con `flutter run --profile`).

## Preguntas abiertas

- El tamaño del recorrido (1,3 veces la parcela, por fuera del cerco y sobre las casillas vecinas) es para probar cómo queda: el usuario lo revisa en el A55 y puede pedir cambiarlo después.
