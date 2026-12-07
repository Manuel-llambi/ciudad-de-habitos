# Requirements: Terreno y árboles con semilla fija

**Estado:** Aprobado (2026-12-07)
**Fecha:** 2026-12-07

## Resumen

Reemplaza el damero placeholder por el terreno del diseño: pasto con la paleta de la escena, motitas, el grosor del borde del terreno, el fondo del mapa y nubes, más árboles (redondo, grande, pino y cerezo), arbustos, flores y rocas repartidos con una semilla fija. Así la primera apertura muestra una ciudad viva y siempre igual, y los elementos con altura quedan listos para intercalarse con el edificio por profundidad. Ver `context/spec.md` (sección 5, punto 2) y `context/design-system.md` (Escena y Terreno).

## Fuera de alcance

- Estanque, caminos y calles.
- Elegir la parcela, crear el hábito y disparar el retiro de elementos: esta feature deja lista la regla y la capacidad de quitar elementos (Requirement 9); la llamada la hace la feature "Selección de parcela" o la que crea el hábito.
- Cartel de bienvenida "Tocá el terreno para elegir dónde construir" (feature "Selección de parcela").
- Animaciones (nubes que se mueven, árboles que se mecen).
- Semilla por instalación o por hábito: la semilla del terreno es una constante del código.

## Requirements

### Requirement 1: Suelo con la paleta del diseño

**Historia de usuario:** Como persona de prueba, quiero ver el terreno con los colores del diseño para que la ciudad se sienta cálida y cuidada.

**Criterios de aceptación:**

- 1.1 **Dado** que la escena cargó, **cuando** se dibuja el suelo, **entonces** los tiles con `x + y` par usan `grassLight` (`#B7DA9A`) y los impares `grassDark` (`#AED493`); por ejemplo, el centro del tile (0, 0) es `grassLight` y el del tile (1, 0) es `grassDark`.
- 1.2 **Dado** que la escena cargó, **cuando** se dibuja el suelo, **entonces** debajo de los dos lados inferiores del rombo hay un grosor de 9 px: la cara izquierda (bajo el lado de (0, 16) a (16, 16)) en `mapEdgeLight` y la cara derecha (bajo el lado de (16, 0) a (16, 16)) en `mapEdgeShadow`.
- 1.3 **Dado** que la escena cargó, **cuando** se muestra la app, **entonces** el fondo del juego es del color `mapBackground` (`#FFF1DD`), y sobre ese fondo se dibujan las nubes (6.1) y el grosor del borde del terreno (1.2).
- 1.4 **Dado** la semilla del terreno, **cuando** se calculan las motitas de pasto, **entonces** todas quedan dentro del rombo del mapa y se dibujan en `grassTuft`.

### Requirement 2: Distribución determinista con semilla fija

**Historia de usuario:** Como persona de prueba, quiero que los árboles estén siempre en el mismo lugar para reconocer mi ciudad cada vez que abro la app.

**Criterios de aceptación:**

- 2.1 **Dado** una misma semilla, **cuando** se calcula la distribución dos veces, **entonces** las dos listas son idénticas (mismo tipo y misma posición, en el mismo orden).
- 2.2 **Dado** dos semillas distintas, **cuando** se calcula la distribución, **entonces** las listas difieren.
- 2.3 **Dado** el generador de números de la semilla, **cuando** se le pide una secuencia para una semilla conocida, **entonces** devuelve siempre los mismos valores, fijados en un test. La secuencia no depende de `dart:math` `Random`, cuya implementación puede cambiar entre versiones del SDK.
- 2.4 **Dado** la semilla del terreno (`MapConfig.terrainSeed`), **cuando** se calcula la distribución, **entonces** tiene exactamente `MapConfig.decorCount` (45) elementos.

### Requirement 3: Elementos bien repartidos

**Historia de usuario:** Como persona de prueba, quiero que los árboles y demás elementos estén esparcidos sin encimarse para que el terreno se vea prolijo.

**Criterios de aceptación:**

- 3.1 **Dado** cualquier semilla, **cuando** se calcula la distribución, **entonces** cada elemento queda dentro del rombo con un margen igual a su radio: sus coordenadas de tile están entre `radio` y `16 − radio` en ambos ejes.
- 3.2 **Dado** cualquier semilla, **cuando** se calcula la distribución, **entonces** cada par de elementos está a una distancia (en tiles) mayor o igual a la suma de sus radios.
- 3.3 **Dado** un pedido imposible de cumplir (por ejemplo, 10 000 elementos), **cuando** se calcula la distribución, **entonces** termina después de un número máximo de intentos y devuelve los elementos que sí entraron, cumpliendo 3.1 y 3.2.
- 3.4 **Dado** cualquier semilla, **cuando** se calcula la distribución, **entonces** la lista queda ordenada por profundidad (`x + y` creciente; en empate, por `y`).

### Requirement 4: Variedad de elementos

**Historia de usuario:** Como persona de prueba, quiero ver distintos tipos de árboles y plantas para que el terreno se sienta natural.

**Criterios de aceptación:**

- 4.1 **Dado** un número entre 0 y 1, **cuando** se elige el tipo de elemento, **entonces** el tipo sale de la franja de pesos acumulados que contiene a ese número; el cerezo tiene la franja más chica.
- 4.2 **Dado** la semilla del terreno, **cuando** se calcula la distribución, **entonces** aparecen los 7 tipos: árbol redondo, árbol grande, pino, cerezo, arbusto, flores y roca.
- 4.3 **Dado** cada uno de los 7 tipos, **cuando** se dibuja, **entonces** el dibujo se completa sin errores usando los tokens de la escena.

### Requirement 5: Profundidad correcta

**Historia de usuario:** Como persona de prueba, quiero que los elementos de adelante tapen a los de atrás para que la ciudad se vea en perspectiva.

**Criterios de aceptación:**

- 5.1 **Dado** la escena cargada, **cuando** se ordenan los elementos para dibujar, **entonces** un elemento con mayor `x + y` se dibuja después (encima) que uno con menor `x + y`.
- 5.2 **Dado** la escena cargada, **cuando** se dibuja, **entonces** el suelo se dibuja antes (debajo) que todos los elementos.

### Requirement 6: Nubes de fondo

**Historia de usuario:** Como persona de prueba, quiero ver nubes alrededor del terreno para que la ciudad parezca una maqueta flotando.

**Criterios de aceptación:**

- 6.1 **Dado** las nubes de la escena, **cuando** se calculan sus posiciones, **entonces** todas quedan fuera del rombo del mapa (`worldToTile` de su centro fuera de [0, 16] en algún eje).
- 6.2 **Dado** la cámara en cualquier posición y zoom, **cuando** se mueve, **entonces** las nubes se mueven con el mapa: forman parte del mundo de la escena, no de la pantalla.

### Requirement 7: Escena montada

**Historia de usuario:** Como persona de prueba, quiero que al abrir la app aparezca el terreno completo para empezar a usar mi ciudad.

**Criterios de aceptación:**

- 7.1 **Dado** que la app se abre, **cuando** termina de cargar la escena, **entonces** el mundo tiene un único suelo, ningún `TerrainPlaceholder` y un componente por cada elemento de la distribución (45).
- 7.2 **Dado** que la app se abre, **cuando** termina de cargar la escena, **entonces** el color de fondo del juego es `mapBackground`.

### Requirement 8: Fluidez y fidelidad en el celular

**Historia de usuario:** Como persona de prueba, quiero que el terreno con árboles se mueva sin trabas y se parezca al diseño.

**Criterios de aceptación:**

- 8.1 **Dado** la app corriendo con `flutter run --profile` en el Samsung A55 con el performance overlay activado, **cuando** se arrastra y pellizca sin parar durante 30 segundos, **entonces** las barras de UI y de raster se mantienen por debajo de 16 ms por frame, sin picos sostenidos. Verificación manual.
- 8.2 **Dado** la app en el A55, **cuando** se compara con la captura `sources/screenshots/Elementos del terreno@2x.png`, **entonces** los colores, las formas blandas de tres tonos y la sombra de contacto se corresponden con el lienzo (sin estanque ni calles). Verificación manual del usuario.

### Requirement 9: Despejar la parcela de la obra

**Historia de usuario:** Como persona de prueba, quiero que al empezar la construcción se retiren los árboles y demás elementos de la parcela para que la obra quede despejada.

**Criterios de aceptación:**

- 9.1 **Dado** una parcela con origen en el tile (px, py), que ocupa el cuadrado [px, px + 2] × [py, py + 2] en coordenadas de tile, y un elemento cuya base está dentro de ese cuadrado, **cuando** se calculan los elementos a retirar, **entonces** ese elemento está incluido.
- 9.2 **Dado** un elemento con la base fuera del cuadrado pero a una distancia del cuadrado menor que su radio (su copa toca la parcela), **cuando** se calculan los elementos a retirar, **entonces** está incluido; por ejemplo, con la parcela (4, 4) y un árbol grande (radio 0,5) en (6,4; 5), a distancia 0,4.
- 9.3 **Dado** un elemento a una distancia del cuadrado mayor o igual que su radio, **cuando** se calculan los elementos a retirar, **entonces** no está incluido; por ejemplo, con la parcela (4, 4), un árbol grande (radio 0,5) en (6,6; 5), a distancia 0,6, o en (6,5; 5), a distancia 0,5 (solo toca el borde), y unas flores (radio 0,2) en (6,5; 5).
- 9.4 **Dado** una distribución y una parcela, **cuando** se separan los elementos a retirar, **entonces** los que quedan conservan el orden por profundidad y ninguno toca la parcela.
- 9.5 **Dado** la escena cargada y una parcela, **cuando** se despeja la parcela, **entonces** los componentes de los elementos retirados salen del mundo, el resto sigue montado y el suelo no cambia.

## Preguntas abiertas

- Ninguna.

## Resueltas

- 2026-12-07: la semilla del terreno es una constante del código (`MapConfig.terrainSeed`), no la del hábito: los árboles existen antes de crear el hábito.
- 2026-12-07: un elemento se retira de la parcela si su círculo (base y radio) se superpone con el cuadrado 2×2; esta feature prepara la regla y la escena, y la feature de parcela la invoca.
- 2026-12-07: se usa un generador de números propio y no `dart:math` `Random`, cuya documentación aclara que "la implementación puede cambiar entre versiones de la librería".
