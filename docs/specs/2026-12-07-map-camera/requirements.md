# Requirements: Mapa con cámara (arrastre y zoom)

**Estado:** Aprobado (2026-12-07)
**Fecha:** 2026-12-07

## Resumen

Primera escena de Flame del MVP 1: un terreno isométrico de 16×16 tiles, dibujado con placeholders, que se puede arrastrar y acercar o alejar con los dedos (y con la rueda del ratón en escritorio). Sirve para validar temprano que el mapa se mueve a 60 fps en un Android de gama media y deja lista la proyección isométrica que usarán la parcela y los árboles. Ver `context/spec.md`, sección 5 (punto 1) y sección 6.

## Fuera de alcance

- Título del mapa con el nombre de la ciudad y la fecha (queda pendiente si el nombre es editable).
- Árboles, arte definitivo y tokens de color de la escena (feature "Terreno y árboles").
- Tocar el terreno y elegir parcela (feature "Selección de parcela").
- Inercia al soltar el arrastre, rebote en los topes de zoom y animaciones de cámara.
- Estado compartido con Riverpod: la escena todavía no lee ningún hábito.

## Requirements

### Requirement 1: Ver el terreno al abrir la app

**Historia de usuario:** Como persona de prueba, quiero ver el terreno de mi ciudad apenas abro la app para saber dónde voy a construir.

**Criterios de aceptación:**

- 1.1 **Dado** que la app se abre, **cuando** termina de cargar la escena, **entonces** la cámara está centrada en el centro del mapa (tile (8, 8), punto del mundo (0, 256)) con zoom 1×.
- 1.2 **Dado** que la escena cargó, **cuando** se dibuja el terreno, **entonces** se dibujan los 256 tiles del mapa de 16×16, alternando dos tonos de verde según la paridad de `x + y` (damero).
- 1.3 **Dado** que la escena cargó, **cuando** se muestra la app, **entonces** la escena ocupa la pantalla completa.

### Requirement 2: Proyección isométrica

**Historia de usuario:** Como persona de prueba, quiero que el terreno se vea en perspectiva isométrica para que la ciudad parezca una maqueta.

**Criterios de aceptación:**

- 2.1 **Dado** un punto en coordenadas de tile (x, y) a altura 0, **cuando** se proyecta al mundo, **entonces** el resultado es `((x − y) × 32, (x + y) × 16)`: (0, 0) → (0, 0); (16, 0) → (512, 256); (0, 16) → (−512, 256); (16, 16) → (0, 512); (8, 8) → (0, 256).
- 2.2 **Dado** cualquier punto en coordenadas de tile, **cuando** se proyecta al mundo y se vuelve a convertir a coordenadas de tile, **entonces** se obtiene el punto original.

### Requirement 3: Arrastrar el mapa

**Historia de usuario:** Como persona de prueba, quiero arrastrar el mapa con un dedo para recorrer mi ciudad.

**Criterios de aceptación:**

- 3.1 **Dado** la cámara con zoom z y el centro dentro del mapa, **cuando** se arrastra un dedo (dx, dy) píxeles de pantalla sin salir del mapa, **entonces** el centro de la cámara se mueve (−dx / z, −dy / z) en el mundo (el terreno sigue al dedo).
- 3.2 **Dado** un centro propuesto dentro del rombo del mapa (coordenadas de tile entre 0 y 16 en ambos ejes), **cuando** se aplica el límite, **entonces** el centro no cambia.
- 3.3 **Dado** un centro propuesto fuera del rombo, **cuando** se aplica el límite, **entonces** sus coordenadas de tile se limitan a [0, 16] en cada eje; por ejemplo, el punto del mundo (1000, 256) queda en (512, 256) y el punto (0, −100) queda en (0, 0).
- 3.4 **Dado** cualquier arrastre, **cuando** termina de procesarse, **entonces** el centro de la cámara queda dentro del rombo del mapa.

### Requirement 4: Hacer zoom con dos dedos

**Historia de usuario:** Como persona de prueba, quiero pellizcar la pantalla para acercarme a un lugar del mapa o alejarme para verlo entero.

**Criterios de aceptación:**

- 4.1 **Dado** un pellizco que empieza con zoom z₀, **cuando** la escala del gesto es s, **entonces** el zoom pasa a ser z₀ × s, limitado entre 0,5× y 2,5×.
- 4.2 **Dado** un pellizco cuyo resultado no toca el borde del mapa, **cuando** se aplica el zoom, **entonces** el punto del mundo que estaba bajo el centro de los dedos al empezar el gesto queda bajo el centro de los dedos.
- 4.3 **Dado** zoom 2,5×, **cuando** se pellizca para acercar más, **entonces** el zoom sigue en 2,5×; **dado** zoom 0,5×, **cuando** se pellizca para alejar más, **entonces** el zoom sigue en 0,5×.
- 4.4 **Dado** un pellizco que dejaría el centro fuera del rombo, **cuando** se aplica el zoom, **entonces** el centro se limita como en 3.3.

### Requirement 5: Hacer zoom con la rueda del ratón

**Historia de usuario:** Como desarrollador, quiero hacer zoom con la rueda del ratón en escritorio para probar el mapa sin un celular.

**Criterios de aceptación:**

- 5.1 **Dado** la cámara con zoom z, **cuando** la rueda gira hacia arriba (desplazamiento vertical negativo), **entonces** el zoom aumenta; **cuando** gira hacia abajo, **entonces** el zoom disminuye. Siempre dentro de 0,5× a 2,5×.
- 5.2 **Dado** un giro de la rueda que no lleva la cámara al borde del mapa, **cuando** se aplica el zoom, **entonces** el punto del mundo bajo el puntero queda bajo el puntero.

### Requirement 6: Fluidez en el celular

**Historia de usuario:** Como persona de prueba, quiero que el mapa se mueva sin trabas para que la ciudad se sienta viva.

**Criterios de aceptación:**

- 6.1 **Dado** la app corriendo con `flutter run --profile` en el Samsung A55 con el performance overlay activado, **cuando** se arrastra y pellizca sin parar durante 30 segundos (incluidos los topes de zoom y los bordes del mapa), **entonces** las barras de UI y de raster se mantienen por debajo de 16 ms por frame, sin picos sostenidos. Verificación manual.

## Preguntas abiertas

- Ninguna.

## Resueltas

- 2026-12-07: el Requirement 5 (rueda del ratón) se verifica solo con tests unitarios; no se habilita un target de escritorio (el proyecto solo tiene Android).
