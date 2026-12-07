# Guía técnica: cómo desarrollar la Ciudad de Hábitos en mobile

Complementa `Mecánicas y Especificaciones de la Ciudad de Hábitos.md`. Es una guía de decisión y buenas prácticas para quien no ha trabajado antes con mecánicas de juego 2D. Las versiones y características de cada herramienta cambian seguido: conviene verificarlas en su documentación oficial antes de decidir.

## 1. Qué hay que construir realmente

La app se parte en dos mundos:

- **App común (~80% del trabajo)**: formulario de hábito, lista, panel desplegable, recordatorios y notificaciones, cuenta, sincronización, widgets de pantalla de inicio, suscripción, analítica.
- **Escena de la ciudad (~20%, pero la parte que enamora)**: mapa isométrico con zoom y arrastre, edificios que crecen, obreros, autos, hora del día, derrumbe.

La escena es 2D, con unos pocos cientos de elementos en pantalla a la vez, sin física ni 3D. No necesita un motor de juegos pesado. La elección tiene que favorecer sobre todo a la app común y ser suficiente para la escena.

## 2. Opciones evaluadas

| Opción | Cómo se dibuja la ciudad | A favor | En contra |
|---|---|---|---|
| **Flutter + Flame** | Motor 2D de Flame dentro de la app Flutter | Una base de código para iOS y Android. Render propio, se ve igual en todos los dispositivos. Flame resuelve el bucle de juego, sprites, cámara y animaciones | Lenguaje Dart (nuevo si venís de JavaScript). Comunidad de juegos más chica que Unity |
| **React Native + Skia** | Librería de dibujo 2D (React Native Skia) con animaciones en hilo nativo | Mismo lenguaje y ecosistema que la web. Más fácil de contratar. Se puede reutilizar lógica del prototipo | No hay motor de juego: el bucle, la cámara y el orden de dibujo se arman a mano. Mayor cuidado para mantener 60 fps con mucha animación |
| **PixiJS + Capacitor** | Motor 2D de WebGL dentro de una app web empaquetada | Es el camino más corto desde el prototipo actual. Un equipo web puede construirlo rápido | Corre dentro de una vista web: menos fluido en Android de gama baja, más consumo de batería. Los widgets y notificaciones dependen de plugins |
| **Unity** | Motor de juegos completo con herramientas de mapas isométricos | Potente, con muchas herramientas y efectos | Base de 30–50 MB o más. Formularios, listas, notificaciones y widgets son incómodos. Sobra para una escena 2D |
| **Godot** | Motor 2D liviano y libre | Muy bueno en 2D, pequeño, sin costo de licencia | La parte de app común (listas, formularios, widgets) es la más débil de todas |

## 3. Por qué Flutter y no React (React Native)

**React Native es una alternativa válida.** Flutter no es "mejor" en todo. La recomendación se apoya en estos puntos:

1. **Render propio y consistente.** Flutter dibuja todo con su propio motor, por lo que la ciudad se ve y se mueve igual en un Android económico y en un iPhone. En React Native la interfaz usa componentes nativos de cada sistema, y solo el lienzo de la ciudad es propio. Para una app cuyo atractivo es visual, el control total del render pesa.
2. **Hay un motor de juego integrado.** Flame ofrece el bucle de actualización, la cámara con zoom, los sprites, los efectos y las animaciones. En React Native con Skia hay que armar eso a mano: orden de dibujo, cámara, gestos, bucle, partículas.
3. **Animaciones sin pasar por un puente.** El juego y la interfaz corren en el mismo lenguaje y el mismo hilo de render. En React Native hay que cuidar qué corre en el hilo de JavaScript y qué corre en el nativo, o aparecen caídas de cuadros.
4. **Una sola base para app y ciudad.** El panel desplegable, la casilla de cumplido y la escena comparten estado y estilo sin código de unión.

**Cuándo elegir React Native en cambio:**

- El equipo ya domina React y TypeScript y no quiere aprender Dart.
- Se quiere reutilizar lógica o componentes de una web existente.
- La contratación de desarrolladores es una prioridad y el mercado de React es más grande.

**Regla práctica:** si es un equipo nuevo o una sola persona que aprende, Flutter + Flame. Si es un equipo de React con experiencia, React Native + Skia es razonable, con la expectativa de armar más infraestructura propia.

## 4. Arquitectura recomendada

- **Separar datos y dibujo.** El estado de la app son los **eventos de cumplido** (qué hábito, qué día) más los datos del hábito. Todo lo demás se calcula a partir de eso: pisos construidos, calles, nivel de abandono, derrumbe. No se guarda "el edificio tiene 3 pisos".
- **Funciones puras de simulación.** Una función recibe los cumplidos y la fecha, y devuelve el estado de cada edificio. Se puede probar sin pantalla y da el mismo resultado en cualquier dispositivo.
- **Aleatoriedad con semilla.** Tipo de edificio, posición de árboles, basura y grietas se derivan de un número fijo por hábito. Así la ciudad no cambia al reabrir la app ni entre dispositivos.
- **Derrumbe pendiente como dato.** Se guarda un indicador "derrumbe sin mostrar" y se reproduce la animación la primera vez que se abre la app después del límite.
- **Offline primero.** La app funciona sin conexión y sincroniza después. Los cumplidos son eventos con fecha, lo que evita conflictos de sincronización.
- **Capas de la escena:** terreno y calles (cambian poco), edificios (cambian por día), vida urbana (autos y personas, cada cuadro), efectos de hora del día (un tinte final sobre todo).

## 5. Buenas prácticas de rendimiento

- **Dibujar solo lo visible** (descarte por cámara) y simplificar detalles cuando el zoom está alejado.
- **Guardar el terreno en una imagen** que no se vuelva a dibujar en cada cuadro, y redibujarla solo cuando cambia algo.
- **Reutilizar objetos** (autos, personas, partículas) con un "pool" en vez de crearlos y destruirlos.
- **Atlas de sprites:** juntar todos los dibujos en pocas imágenes grandes para reducir las llamadas de dibujo.
- **Orden de dibujo isométrico:** ordenar por `x + y` y, en casos de empate, por altura. Es el punto que más errores visuales produce.
- **Presupuesto de cuadros:** apuntar a 60 fps, y bajar a 30 fps cuando no hay movimiento visible.
- **Hora del día con un tinte:** una capa de color sobre la escena es mucho más barata que recolorear cada sprite.
- **Probar en un Android económico desde el primer día.** Es donde aparecen los problemas reales.

## 6. Batería y accesibilidad

- Pausar toda la animación cuando la app pasa a segundo plano.
- Respetar el ajuste del sistema "reducir movimiento": menos partículas, sin temblor en el derrumbe.
- Evitar efectos que obliguen a la GPU a trabajar sin cambios en pantalla.
- Mantener la casilla de cumplido de 44 px o más, con descripción para lectores de pantalla.
- No depender solo del color (verde, amarillo, rojo) para indicar la energía: sumar íconos o texto.

## 7. Arte y herramientas

- El prototipo dibuja todo por código. Para el producto real conviene **sprites ilustrados**, que se ven mejor y rinden más.
- **Opciones de arte:** paquetes de activos isométricos (por ejemplo los de Kenney o de itch.io, revisando las licencias), o un ilustrador que haga los cinco edificios y sus etapas.
- **Tiled** (editor de mapas) para componer terrenos y calles si se quiere diseñar a mano.
- **Estados por edificio:** hacen falta imágenes de cada etapa de obra, abandono y escombros. Se puede reducir el trabajo dibujando el edificio terminado por capas (piso, techo, detalles) y generando las etapas por recorte.
- **Sonido:** efectos suaves (martillo, camión, derrumbe) y silencio por defecto, con opción de activarlos.

## 8. Plan por etapas sugerido

1. **Prueba técnica (1–2 semanas):** mapa con zoom y arrastre, un solo tipo de edificio que crece con los días. Medir cuadros por segundo en un Android económico.
2. **MVP:** crear hábito, casilla de cumplido, 3 tipos de edificio, parcela elegida en el mapa, panel desplegable, recordatorios, almacenamiento local.
3. **Versión 1.1:** calles, hora real del día, abandono y derrumbe.
4. **Versión 1.2:** vida urbana (autos, personas), widget de pantalla de inicio, cuenta y sincronización.
5. **Después:** modo pausa, barrios para grupos de hábitos, más tipos de edificio.

## 9. Riesgos y cómo manejarlos

- **Rendimiento en gama baja:** prueba técnica temprana y presupuesto de cuadros desde el comienzo.
- **Costo de arte:** empezar con paquetes de activos y reemplazar por arte propio más adelante.
- **Complejidad de la escena:** el prototipo web sirve como especificación viva. Se puede portar pieza por pieza.
- **Sincronización de la hora y el cambio de día:** definir claramente cuándo empieza un día (medianoche local) y manejar husos horarios y viajes.
- **Notificaciones:** en iOS y Android tienen permisos y límites distintos. Probarlas pronto en dispositivos reales.
- **Alcance:** la tentación es sumar vida urbana, derrumbe y calles antes de validar el gancho. Conviene validar primero con edificio, cumplido y avance visible.
