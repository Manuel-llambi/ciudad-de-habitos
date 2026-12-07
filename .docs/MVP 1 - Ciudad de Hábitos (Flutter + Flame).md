# MVP 1: mapa, parcela, hábito y primer edificio (Flutter + Flame)

Complementa `Mecánicas y Especificaciones de la Ciudad de Hábitos.md` (qué es el producto) y `Guía Técnica para Desarrollar la Ciudad de Hábitos.md` (por qué este stack). Este documento define el primer MVP real, para probar cómo se ven los estados del edificio con una construcción acelerada.

## 1. Objetivo

Validar con una persona real, durante una semana, que **ver crecer un edificio al cumplir un hábito cada día se siente bien**. El MVP es chico a propósito: un mapa, una parcela, un hábito y un edificio que se completa en 7 días de cumplimiento.

**Pregunta que responde:** ¿el avance visible diario da ganas de volver a cumplir al día siguiente?

## 2. Alcance

### Incluido

1. **Movilidad en el mapa**: arrastrar y hacer zoom.
2. **Elegir parcela y crear hábito**: tocar el terreno, marcar la parcela, completar el formulario.
3. **Creación del edificio en su primer estado**: la parcela marcada con estacas, cartel y badge.
4. **Cumplir el día**: casilla de cumplido que hace avanzar la obra al siguiente estado (necesario para que el edificio se complete en la semana).
5. **Construcción acelerada**: el edificio se completa con **7 días cumplidos** (ver sección 5).
6. **Herramientas de prueba** (solo en modo desarrollo): "cumplir hoy" y "avanzar un día", para revisar los estados sin esperar.
7. **Guardado local**: al cerrar y reabrir la app, el edificio queda como estaba.

### Fuera de alcance (versiones siguientes)

- Calles, autos, personas, aves, obreros animados en movimiento complejo.
- Hora del día real (luces y cielo).
- Abandono y derrumbe, energía de la obra.
- Varios hábitos y varios tipos de edificio (el MVP usa **un solo tipo**).
- Recordatorios y notificaciones, cuenta, sincronización, widget.
- Modo pausa, grupos de hábitos.

## 3. Stack

| Capa | Elección | Para qué |
|---|---|---|
| Framework de app | **Flutter** (canal estable) | Pantallas, formulario, navegación |
| Motor de la ciudad | **Flame** | Bucle de juego, cámara, sprites, gestos, animaciones |
| Estado de la app | **Riverpod** | Compartir el hábito y el edificio entre la interfaz y la escena |
| Guardado local | **drift (SQLite)**, o `shared_preferences` con JSON si se quiere aún más simple | Guardar hábito y días cumplidos |
| Fecha y hora | `intl` y reloj del dispositivo | Cambio de día a medianoche local |
| Pruebas | `flutter_test` y pruebas de la lógica de construcción | Verificar que 7 días cumplidos completan el edificio |
| Assets | Imágenes PNG con atlas de sprites | Terreno, árboles, estados del edificio |

Las versiones exactas de Flutter, Flame y cada paquete deben verificarse en su documentación oficial al empezar.

### Piezas de Flame que se usan

- `FlameGame` con una cámara (`CameraComponent`) que controla zoom y desplazamiento.
- Detectores de gestos de arrastre y de pellizco para mover y hacer zoom.
- `SpriteComponent` para terreno, árboles y edificio.
- Efectos simples (`Effect`) para animar la transición entre estados (polvo, rebote, camión que llega).
- Un `Overlay` o widgets de Flutter por encima del juego para el formulario, el badge y la casilla.

## 4. Arquitectura

- **Dos mundos que se hablan por el estado**: widgets de Flutter (formulario, lista, botones) y escena de Flame (mapa). Ambos leen y escriben el mismo estado con Riverpod.
- **Estado mínimo guardado**: el hábito (nombre, motivo, hora, parcela) y la lista de **fechas cumplidas**. El estado del edificio se **calcula** a partir de la cantidad de días cumplidos. No se guarda "etapa 3".
- **Función de construcción**: recibe días cumplidos (0 a 7) y devuelve la etapa a mostrar. Es una función pura y se prueba sin pantalla.
- **Aleatoriedad con semilla** (posición de árboles y detalles) derivada de un número guardado con el hábito, para que el terreno sea igual cada vez.
- **Proyección isométrica**: tile de 64×32 px, con `pantalla = ((x − y) × 32, (x + y) × 16 − altura)`. Es la misma fórmula del prototipo web, así que se puede portar.
- **Orden de dibujo**: se ordena por `x + y`. Con un solo edificio y árboles es simple, pero la regla queda lista para crecer.

### Estructura de carpetas sugerida

- `lib/domain/`: modelo del hábito, función de construcción, reglas de día.
- `lib/data/`: guardado local.
- `lib/game/`: la escena de Flame (mapa, cámara, terreno, edificio).
- `lib/ui/`: pantallas y widgets (formulario, badge, casilla, panel).
- `assets/`: imágenes.

## 5. Regla de construcción acelerada

**Meta del hábito en el MVP: 7 días.** Cada día cumplido hace avanzar el edificio un estado. Si se cumple los 7 días de la semana, el edificio queda completo el día 7.

| Días cumplidos | Estado del edificio | Qué se ve |
|---|---|---|
| 0 (al crear) | **Parcela marcada** | Estacas con banderines, cinta, cartel de obra, un obrero, badge con el nombre |
| 1 | **Excavación** | Pozo, excavadora, montículos de tierra, cerco |
| 2 | **Cimientos** | Armadura y platea de hormigón |
| 3 | **Estructura** | Columnas y vigas de acero |
| 4 | **Pisos bajos** | Primeros pisos con paredes, andamio |
| 5 | **Pisos altos** | Todos los pisos levantados, sin techo |
| 6 | **Techo y vidrios** | Techo colocado, ventanas con vidrio |
| 7 | **Inaugurado** | Terminaciones, jardín, bandera, confeti (una vez) |

Reglas:

- Un día cumplido suma **un** estado. Cumplir dos veces el mismo día no suma.
- Si un día no se cumple, **la obra se detiene** y no retrocede. No hay abandono ni derrumbe en este MVP.
- El día cambia a la **medianoche local** del dispositivo.
- Se puede **destildar el mismo día** para corregir un error de toque (resta ese día).
- Al pasar de un estado a otro hay una animación corta (un camión llega, polvo, un pequeño rebote del edificio).

## 6. Acciones del usuario (historias y criterios de aceptación)

### A. Moverse y hacer zoom en el mapa

- Arrastrar con un dedo mueve el mapa con suavidad. Los bordes del terreno limitan el movimiento.
- Pellizcar con dos dedos hace zoom centrado entre los dedos. Rango recomendado: de 0,5× a 2,5×.
- En el simulador de escritorio, la rueda del ratón hace zoom.
- **Criterio:** mapa fluido a 60 fps en un celular Android de gama media durante el arrastre y el zoom.

### B. Elegir parcela y crear el hábito

- Al abrir la app por primera vez, el mapa muestra terreno verde con árboles y un cartel "Tocá el terreno para elegir dónde construir".
- Tocar un punto muestra una parcela de 2×2 tiles. Verde si es válida, roja si no (fuera del mapa o sobre un árbol).
- Se puede cambiar tocando otro lugar. Botones "Construir acá" y "Cancelar".
- "Construir acá" abre el formulario con: nombre (máx. 24 caracteres), para qué (máx. 90) y hora de recordatorio. La duración queda fija en 7 días y se muestra como dato.
- **Criterio:** al confirmar, el hábito se guarda y el mapa se centra en la parcela.

### C. Edificio en su primer estado

- Se retiran los árboles de la parcela.
- Aparece el estado 0: estacas, cinta, cartel de obra, un obrero y el badge con casilla y nombre.
- **Criterio:** el estado 0 se ve inmediatamente después de crear el hábito y se mantiene al cerrar y reabrir la app.

### D. Cumplir el día

- El badge del edificio tiene una **casilla** (zona táctil de 44×44 px). Tildarla suma un día y dispara la animación de avance al siguiente estado.
- Un enlace o botón secundario lleva al detalle del hábito (nombre, motivo, días cumplidos de 7).
- **Criterio:** tildar dos veces el mismo día no suma dos veces. Destildar el mismo día resta.

### E. Herramientas de prueba (solo en modo desarrollo)

- "Cumplir hoy" y "Avanzar un día" para recorrer los 8 estados en pocos minutos.
- "Reiniciar" para borrar el hábito y empezar de nuevo.
- Estas herramientas **no aparecen** en la versión que usa la persona de prueba.

## 7. Pantallas

1. **Mapa** (única pantalla principal): ciudad a pantalla completa, título con el nombre de la ciudad y el día, badge sobre el edificio.
2. **Formulario de hábito**: ventana inferior sobre el mapa.
3. **Detalle del hábito**: panel inferior con nombre, motivo, hora, barra de 7 días y estado actual.
4. **Panel de pruebas**: oculto, solo en desarrollo.

Para el MVP no se necesita lista de hábitos ni panel flexible, porque hay un solo hábito. El panel flexible de la especificación entra cuando haya varios.

## 8. Arte necesario

| Elemento | Cantidad | Nota |
|---|---|---|
| Terreno isométrico (pasto) | 1 o 2 variantes | Se repite por todo el mapa |
| Árboles | 2 o 3 variantes | Redondo y pino |
| Estados del edificio | 8 imágenes (estados 0 a 7) | De **un solo tipo** de edificio. Mismo encuadre y base para que encajen |
| Estacas, cinta y cartel | 1 conjunto | Parte del estado 0 |
| Efectos: polvo, confeti | Partículas simples | Se pueden generar por código |
| Camión de obra | 1 | Para la animación de llegada |

**Atajo para empezar:** usar el prototipo web como referencia y generar los 8 estados a partir de capturas, o usar un paquete de activos isométricos y reemplazar después por arte propio.

## 9. Orden de trabajo sugerido

1. Proyecto Flutter con Flame y un mapa vacío con cámara que se mueve y hace zoom (acción A).
2. Terreno y árboles con semilla fija.
3. Toque sobre el terreno, parcela fantasma y validez (acción B, primera parte).
4. Formulario y guardado local del hábito (acción B, segunda parte).
5. Edificio en el estado 0 y badge (acción C).
6. Función de construcción y los 8 estados, probada sin pantalla.
7. Casilla de cumplido, animación de avance y cambio de día (acción D).
8. Herramientas de prueba (acción E).
9. Prueba en dispositivos reales, incluyendo un Android de gama baja.

Los tiempos dependen de la experiencia previa con Flutter y de si el arte ya está listo. Conviene tener el paso 1 funcionando en un celular real antes de seguir.

## 10. Criterios de aceptación del MVP

- [ ] El mapa se mueve y hace zoom con fluidez en un Android de gama media.
- [ ] Se puede elegir una parcela válida y no se puede elegir una inválida.
- [ ] Crear el hábito muestra el estado 0 y lo guarda.
- [ ] Cumplir 7 días seguidos lleva el edificio del estado 0 al 7, con una animación en cada paso.
- [ ] Faltar un día detiene la obra sin retroceder.
- [ ] Cerrar y reabrir la app conserva todo.
- [ ] Cambiar de día a medianoche permite volver a cumplir.
- [ ] Las herramientas de prueba permiten ver los 8 estados en pocos minutos.

## 11. Riesgos

- **Orden de dibujo isométrico:** es la fuente más común de errores visuales. Se resuelve con la regla `x + y` y pruebas con el edificio y los árboles juntos.
- **Cambio de día y husos horarios:** definir bien qué es "hoy". Se usa la medianoche local y se prueba con cambios de zona horaria.
- **Arte de 8 estados con el mismo encuadre:** si no encajan, las transiciones se ven saltadas. Definir la base y la altura máxima antes de dibujar.
- **Rendimiento en gama baja:** probar temprano. Con un solo edificio no debería ser un problema, pero el mapa grande con zoom sí lo puede ser.
- **Tentación de sumar cosas:** calles, hora del día y obreros animados son atractivos, pero no validan el gancho. Quedan para después.

## 12. Después de este MVP

Con el resultado de la semana de prueba se decide el siguiente paso, en este orden probable: varios hábitos y tipos de edificio, panel flexible, ritmo real de 66 días, hora del día real, calles, abandono y derrumbe, vida urbana y notificaciones.
