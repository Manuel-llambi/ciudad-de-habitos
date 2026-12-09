# Design system

**Última actualización:** 2026-12-07
**Origen:** Design System del proyecto (`Design System - Ciudad de Habitos`) más el lienzo de diseño (artboards "Edificio inaugurado", "Etapas de obra" y "Elementos del terreno"). Lo marcado como **(propuesta)** salió del lienzo y todavía no está confirmado en `decisions.md`.

## Voz y tono

- Textos de interfaz en español rioplatense, cercano y breve, como en el brief ("Elegí una parcela para construir tu hábito", "Construir acá", "Cancelar").
- TODO: confirmar el idioma y el tono definitivos de la interfaz.

## Principios

- La ciudad es la protagonista: ocupa la pantalla completa y la interfaz flota por encima (ventanas y paneles inferiores).
- El avance tiene que verse cada día: cada día cumplido produce un cambio visible y una animación corta.
- No castigar: fallar un día frena la obra, nunca la hace retroceder.
- Semántica suave, amigable y minimalista, con bordes redondeados casi infantiles.
- Un solo color característico y marcado: el naranja. El resto de la paleta es cálido y suave para que el naranja siga siendo lo que más se ve.
- Una acción principal por pantalla; la casilla de cumplido siempre a mano.

## Color

Los nombres de los tokens van en inglés (son identificadores de Dart); la columna "Nombre" es el término que se usa en la conversación.

### Núcleo de la interfaz

| Token | Nombre | Hex | Uso |
|---|---|---|---|
| `orange` | Naranja (primario) | `#FF8A2B` | Botón principal, barra de progreso, techo del edificio, acentos |
| `ink` | Tinta | `#2B2520` | Texto principal y texto sobre naranja |
| `inkSoft` | Tinta suave | `#6B5E50` | Texto secundario, porcentajes de apoyo, hex y etiquetas chicas |
| `peach` | Durazno | `#FFE3C7` | Fondo de badges de etapa, botón secundario, superficies suaves |
| `cream` | Crema | `#FFF8EE` | Fondo de tarjetas, ventanas inferiores y pantallas |
| `green` | Verde | `#2A7F47` | Hábito cumplido (casilla tildada, borde de tarjeta), parcela válida |
| `coral` | Coral | `#D6452F` | Parcela inválida, alerta fuerte |
| `checkboxBorder` | Borde de casilla vacía | `#9C8A72` | Casilla sin tildar y borde de inputs (llega a 3:1 contra crema) |
| `progressTrack` | Riel de progreso | `#F5E6D2` | Fondo de la barra de progreso |

Reservados para después del MVP (badges de estado, ver "Reservado para después del MVP"):

| Token | Nombre | Hex | Estado |
|---|---|---|---|
| `yellow` | Amarillo | `#FFC83D` | (propuesta) abandono leve; también es el color de la flor amarilla y del confeti |
| `gray` | Gris | `#CFC5B8` | (propuesta) ruinas / inactivo; es el mismo tono del asfalto |

### Escena: fondo y suelo

| Token | Nombre | Hex | Uso |
|---|---|---|---|
| `mapBackground` | Fondo del mapa | `#FFF1DD` | Todo lo que queda fuera del rombo del terreno |
| `mapEdgeLight` | Borde del mapa, luz | `#E3C9A3` | Cara izquierda del grosor del terreno |
| `mapEdgeShadow` | Borde del mapa, sombra | `#CDAE86` | Cara derecha del grosor del terreno |
| `cloud` | Nube | `#FFF8EE` | Nubes decorativas del fondo (opacidad 0,95) |
| `grassLight` | Pasto claro | `#B7DA9A` | Tiles pares del damero |
| `grassDark` | Pasto oscuro | `#AED493` | Tiles impares del damero |
| `grassTuft` | Motita de pasto | `#8FC074` | Trazos chicos sobre el pasto |
| `lotGrass` | Pasto de parcela | `#C5E3A6` | Superficie de la parcela terminada |
| `lotGrassStripe` | Franja de la parcela | `#BBDC9B` | Franjas alternadas de 0,25 tile sobre `lotGrass` |
| `soil` | Tierra | `#E6CDA4` | Parcela en obra (de excavación a techado), orilla del estanque |
| `soilStripe` | Franja de tierra | `#DEC297` | Franjas alternadas sobre `soil` |
| `soilDark` | Tierra oscura | `#C9A06C` | Montículos de tierra |
| `pit` | Pozo | `#A57C54` | Fondo de la excavación (paredes `#B98F5F` y `#9E7647`) |
| `plotSideLight` | Lateral de parcela, luz | `#F6E3C3` | Cara izquierda de la plataforma de la parcela |
| `plotSideShadow` | Lateral de parcela, sombra | `#E3C9A0` | Cara derecha de la plataforma de la parcela |
| `dirtRoad` | Camino de tierra | `#E2C79C` | Calles sin asfaltar (post-MVP) |
| `asphalt` | Asfalto | `#CFC5B8` | Calles asfaltadas (post-MVP); línea central en `cream` |
| `sidewalk` | Acera | `#EADFCB` | Veredas (post-MVP) |

### Escena: vegetación, agua y piedra

| Token | Nombre | Hex | Uso |
|---|---|---|---|
| `treeLight` | Copa, luz | `#7CC672` | Brillo arriba a la izquierda |
| `tree` | Copa | `#5FAE5C` | Tono base de copas y arbustos |
| `treeShadow` | Copa, sombra | `#3F8C4A` | Sombra abajo a la derecha |
| `pine` | Pino | `#4C9F78` | Tono base del pino |
| `pineLight` | Pino, luz | `#6DBB93` | Brillo del pino |
| `pineShadow` | Pino, sombra | `#357C5B` | Mitad derecha del pino |
| `cherry` | Cerezo | `#FFB48A` | Copa del cerezo (único follaje con acento cálido) |
| `cherryLight` | Cerezo, luz | `#FFD2B5` | Brillo del cerezo |
| `cherryShadow` | Cerezo, sombra | `#F08F66` | Sombra del cerezo |
| `trunk` | Tronco | `#8A5A3B` | Tronco (sombra `#6E4630`) |
| `water` | Agua | `#8EC5D6` | Estanque |
| `waterLight` | Agua, luz | `#A9D6E3` | Reflejo del estanque |
| `rock` | Roca | `#B5AA9C` | Base de las rocas |
| `rockLight` | Roca, luz | `#CFC5B8` | Parte alta de las rocas (resalte `#E3DACD`) |

Flores: `orange`, `yellow`, `coral` y `cream`. Sombras de elementos sueltos: `ink` al 13 % de opacidad, elipse desplazada hacia la derecha.

### Escena: materiales del edificio

Cada material tiene tres tonos: luz (cara izquierda), medio y sombra (cara derecha).

| Material | Luz | Sombra | Notas |
|---|---|---|---|
| Pared | `#FFE3C7` (`peach`) | `#F0C195` | Líneas de piso: `#F1D0AC` / `#DDAD7E` |
| Zócalo | `#E8A66A` | `#D18C52` | Primeros 8 px de pared (en el lienzo; ver escala abajo) |
| Techo | `#FF8A2B` (`orange`) | `#D9701A` | Hileras de tejas `#E9741A` al 45 %; cumbrera `#E2691A`; cantos `#C8630F` |
| Chimenea | `#C8693A` | `#A85430` | Tapa `#8E4527` con remate `cream` |
| Vidrio | `#8EC5D6` | `#7BB0C2` | Marco `cream` (`#F6E6CF` en la cara sombra); reflejo `#C9E7EF` |
| Ventana sin vidrio | `#5A4638` | `#4A382C` | Solo durante la obra de pisos |
| Puerta | `#4A3326` | | Con marco `cream`, vidrio `#8EC5D6` y picaporte `yellow` |
| Toldo | `orange` y `cream` a rayas | `#D9701A` y `#EBD9BE` | 4 rayas |
| Hormigón | `#E9DFD0` | `#B9AF9F` | Platea y losas; medio `#D3C9BA` |
| Acero | `#B7C2CA` | `#7F8E9A` | Columnas y vigas; medio `#9AA7B1` |
| Armadura | `#B65A2A` | | Hierros de los cimientos |
| Andamio | `#FF8A2B` | `#C8630F` | Tablones; postes y cruces `#7A6F63` |
| Grúa | `#FFD45E` | `#E0A820` | Medio `#FFC83D`; contrapeso `#8A7F73` / `#554C43` |
| Cerco de obra | `cream` | `#EBD9BE` | Remate superior `orange` (cara sombra `#D9701A`) |
| Bandera | `orange` | | Mástil `ink`, estrella `cream` |
| Confeti | `orange`, `yellow`, `green`, `coral` y `#4F8FB0` | | Una sola vez al inaugurar |

Accesibilidad de color:

- El texto sobre `orange` va en `ink` (6,43:1); el blanco no pasa (2,35:1).
- `ink` sobre `cream` 14,34:1, sobre `peach` 12,29:1. `inkSoft` sobre `cream` 5,96:1 y sobre `mapBackground` 5,65:1.
- `cream` sobre `green` 4,71:1 (el check de la casilla tildada y el texto sobre verde usan `cream`; `ink` sobre `green` da 3,04:1 y no sirve).
- `checkboxBorder` sobre `cream` 3,16:1 (mínimo 3:1 para bordes de controles).
- `coral` sobre `cream` da 4,19:1: no usarlo como texto normal. Para texto de alerta usar `ink` con ícono; el coral queda para bordes, rellenos e íconos.
- `green` sobre `lotGrass` 3,53:1 y `coral` sobre `lotGrass` 3,14:1: alcanzan para el borde de la parcela fantasma, pero hay que sumar ícono o texto (ver Accesibilidad).
- Verificar el contraste de cualquier texto nuevo contra su fondo (mínimo 4,5:1 para texto normal, 3:1 para texto grande y bordes de controles).

## Tipografía

- Familia: **Nunito** (redondeada, amigable).
- Pesos: 800 para títulos y botones, 700 para etiquetas, 600 a 400 para texto secundario.

| Rol | Tamaño / peso | Color |
|---|---|---|
| Título del mapa | 22 / 800 | `ink` |
| Título de ventana inferior y nombre de hábito | 17 / 800 | `ink` |
| Botón | 15 / 800 | `ink` |
| Cuerpo | 14 / 600 | `ink` |
| Etiqueta | 13 / 700 | `ink` |
| Texto secundario | 12,5 / 600 | `inkSoft` |
| Porcentaje de progreso | 14 / 800 | `ink` |
| Badge de etapa | 11,5 / 800 | `ink` |

Los tamaños salen de las propuestas del lienzo (**propuesta**); los de porcentaje y badge ya estaban definidos en el Design System del proyecto.

## Espaciado

- Escala de 4 px: 4, 8, 12, 16, 20, 24, 32 (**propuesta**, es lo que usa el lienzo).
- Zona táctil mínima de 44 px (por ejemplo la casilla sobre el edificio en el mapa).

### Radios

| Radio | Uso |
|---|---|
| 9 | Casilla de cumplido, muestras de color |
| 14 | Botones, inputs |
| 22 | Tarjetas, modales |
| 999 (pill) | Badges, chips, botón flotante |
| 24 arriba | Ventana inferior (sheet), con "grab handle" de 44×5 |

### Sombras

Siempre suaves y cálidas (tono marrón, nunca gris ni negro), sin bordes duros.

| Uso | Valor |
|---|---|
| Tarjeta | `0 6px 18px rgba(138, 90, 43, 0.12)` |
| Botón flotante sobre el mapa | `0 3px 10px rgba(138, 90, 43, 0.18)` |
| Botón principal grande | `0 6px 16px rgba(214, 100, 20, 0.35)` |
| Badge del edificio | `0 3px 8px rgba(138, 90, 43, 0.28)` |

## Escena isométrica

- Tile de 64×32 px. Proyección: `pantalla = ((x − y) × 32, (x + y) × 16 − altura)`.
- Orden de dibujo por `x + y` (en empate, por altura).
- Luz desde arriba a la izquierda: la cara izquierda es la clara, la derecha la sombra, y las sombras proyectadas caen hacia la derecha.
- Sin contornos: la forma se lee con tres tonos por material. Sombras de contacto suaves en `ink` al 13–17 %.
- Los 8 estados del edificio comparten encuadre y base para que las transiciones no salten.
- Hasta tener arte final: rectángulos de color como placeholders, con los tokens de arriba.

### Base y altura (propuesta)

Las propuestas del lienzo están dibujadas con tile de 112×56 px. Para el juego se escalan por 0,571 (64/112). Medidas ya convertidas al tile de 64×32:

| Medida | Valor |
|---|---|
| Parcela 2×2 (rombo) | 128×64 px, plataforma de 2 px de alto |
| Huella del edificio | 1,3×1,3 tiles, con 0,2 tile de margen atrás y 0,5 adelante (deja lugar al jardín) |
| Alto de un piso | 16 px (5 pisos = 80 px de pared) |
| Techo a dos aguas | +25 px sobre la pared, con cumbrera paralela al eje x |
| Chimenea | +8 px sobre la cumbrera |
| Bandera | +21 px sobre la cumbrera |
| Altura máxima del encuadre | 128 px sobre la base de la parcela (incluye bandera y grúa) |
| Anclaje del sprite | Centro del rombo de la parcela |

### Estados del edificio (MVP 1, propuesta)

Un solo tipo de edificio: **edificio residencial de 5 pisos**, pared durazno, techo naranja a dos aguas. Cada estado corresponde a una etapa del artboard "Etapas de obra" del lienzo.

| Estado | Días | Qué se ve |
|---|---|---|
| 0 Parcela marcada | 0 | Parcela con pasto, 4 estacas con banderines, cinta naranja y crema, cartel de obra. El obrero queda pendiente de definir |
| 1 Excavación | 1 | Parcela de tierra, pozo, cerco de obra |
| 2 Cimientos | 2 | Platea de hormigón con hierros de armadura, cerco |
| 3 Estructura | 3 | Columnas y vigas de acero en 2 niveles, grúa, cerco |
| 4 Pisos bajos | 4 | Tres pisos con ventanas sin vidrio, losa con columnas del piso siguiente, andamios, grúa, cerco |
| 5 Pisos altos | 5 | Cinco pisos, mismos elementos de obra |
| 6 Techo y vidrios | 6 | Vidrios colocados, techo armado a medias (cabios de madera y tejas hasta la mitad), andamios y cerco |
| 7 Inaugurado | 7 | Edificio terminado con puerta, toldo, chimenea y bandera; pasto, canteros con flores, setos y farolas; confeti una sola vez |

Quedan para la versión completa las etapas "Primer piso" y "Terminaciones" del lienzo.

### Terreno

- Terreno verde en damero de dos tonos (`grassLight` / `grassDark`) con motitas de pasto (`grassTuft`). Reemplaza los verdes placeholder de `TerrainPlaceholder`.
- Fondo del mapa `mapBackground`, con el grosor del terreno en `mapEdgeLight` / `mapEdgeShadow` (unos 9 px de alto al tile de 64×32) y nubes decorativas.
- Árboles con forma blanda, hechos de círculos solapados con tres tonos, sin contornos. Tipos: redondo, grande, pino y cerezo (el cerezo, poco frecuente, es el único con acento cálido). Complementos: arbustos (a veces con flores), parches de flores y rocas. Una semilla fija del terreno (`MapConfig.terrainSeed`) decide tipo y posición; no depende del hábito (ver `decisions.md`).
- Estanque, caminos y calles quedan definidos en el lienzo pero fuera del MVP.
- Proporciones: copa redonda de unos 36 px de diámetro al tile de 112×56 (≈ 21 px en el juego); el pino es más alto y angosto; el árbol grande mide algo más de 1,4 veces el redondo.

## Tokens

- Los tokens de color de las tablas de arriba van en una clase `AppColors` (constantes `Color(0xFF……)`) en `lib/ui/`; los de la escena, en `lib/game/`, sin imports cruzados (la escena y la interfaz se comunican por estado de Riverpod).
- `ThemeData` / `ColorScheme` (**propuesta**): `primary` = `orange`, `onPrimary` = `ink`, `secondary` = `peach`, `onSecondary` = `ink`, `surface` = `cream`, `onSurface` = `ink`, `error` = `coral`. `green` va como token propio (éxito), fuera del `ColorScheme`.
- `TextTheme`: Nunito con los roles de la tabla de Tipografía.
- Formas: constantes de radio (9, 14, 22, 999) y de zona táctil (44).
- TODO: nombres definitivos de los archivos y de las constantes al implementar la feature de tokens.

## Inventario de componentes

| Componente | Descripción | Estilo |
|---|---|---|
| Tarjeta de parcela | Tarjeta inferior que guía la elección de parcela; cambia de contenido según el estado (bienvenida, parcela lista, parcela inválida) y desaparece al confirmar. Reemplaza al cartel de bienvenida y a los botones sueltos | Tarjeta `cream`, radio 22, sombra de tarjeta, padding 20, abajo con margen 16. Fila: círculo de 48 px con ícono de 24 px + título 17/800 `ink` y texto 14/600 `inkSoft`. Bienvenida: círculo `peach` con ícono de ubicación `ink`, "Elegí una parcela para construir tu hábito". Válida: círculo `green` con check `cream`, "Parcela lista" / "Tocá otro lugar si querés moverla.". Inválida: círculo `coral` con "!" `cream`, "Esa parcela se sale del terreno" / "Tocá un lugar más adentro para construir tu hábito.". Ver `sources/screenshots/Primera vista del terreno@2x.png`, `Parcela válida@2x.png` y `Parcela inválida@2x.png` |
| Parcela fantasma | 2×2 tiles, verde o roja según validez | Relleno `green` o `coral` al 35 %, borde de 2 px del mismo color y, en el centro, círculo de 24 px del mismo color con check o cruz `cream` (trazo 3 px, puntas redondeadas): no depende solo del color. En la escena se usan los tokens `plotValid` y `plotInvalid` (copias de `green` y `coral`). No usar el borde punteado naranja: ese es el marcador de parcela libre (**propuesta**) |
| Botones de parcela | "Cancelar" y "Construir acá", dentro de la tarjeta de parcela | Dos del mismo ancho, separados 12, alto 48, radio 14, texto 15/800. "Cancelar" (izquierda): fondo `peach`, texto `ink`. "Construir acá" (derecha): fondo `orange`, texto `ink`, sombra de botón principal. Deshabilitado: fondo `progressTrack`, texto `inkSoft`, sin sombra |
| Formulario de hábito | Ventana inferior: nombre (24), para qué (90), hora de recordatorio, duración fija de 7 días | Sheet `cream` con esquinas superiores de 24 y grab handle de 44×5; inputs de radio 14 con borde `checkboxBorder` |
| Badge del edificio | Casilla de cumplido + nombre, flota sobre la parcela | Pill `cream` con sombra; casilla de 30 px (radio 9) a la izquierda; nombre 14/800; badge de etapa `peach` debajo; zona táctil de la casilla de 44×44 |
| Casilla de cumplido | Marca el día | Vacía: borde 2 px `checkboxBorder`; tildada: fondo `green` con check `cream` y animación breve ("pop") |
| Badge de etapa | Nombre del estado del edificio | Pill `peach`, ícono de 14 px en trazo `ink`, texto 11,5/800 |
| Barra de progreso | Días cumplidos sobre 7 | Continua (no por pasos), relleno `orange` sobre `progressTrack`, sin borde, porcentaje al lado (14/800) |
| Detalle del hábito | Panel inferior: nombre, motivo, hora, barra de 7 días, estado actual | Sheet `cream`; si el hábito está cumplido hoy, el borde de la tarjeta pasa a `green` |
| Título del mapa | Nombre de la ciudad y la fecha actual | Arriba a la izquierda, sobre tarjeta `cream` con opacidad 0,92 para asegurar contraste; nombre 22/800, fecha 13/600 en `inkSoft` |
| Panel de pruebas | Solo en desarrollo | Sin estilo de producto (componentes por defecto del tema) |

Nota: el spec describe una "barra de 7 días" y el Design System del proyecto define barras continuas. Hasta confirmar lo contrario, la barra es continua y se rellena en múltiplos de 1/7.

### Reservado para después del MVP

Definido en el Design System del proyecto, no entra en el MVP 1:

- Botón flotante (FAB) "Crear hábito": pill `orange`, texto `ink`, abajo a la derecha, sombra `0 6px 16px rgba(214, 100, 20, 0.35)`.
- Lista de edificios (drawer) y su tarjeta de hábito, con borde verde al cumplir.
- Badges de estado, siempre ícono más texto y nunca solo color: amarillo `yellow` (va quedando abandonado), `coral` (crítico) y `gray` (ruinas).
- Calles, autos, personas y animaciones de abandono y derrumbe.

## Accesibilidad

- Zona táctil de la casilla de cumplido: 44×44 px como mínimo, con descripción para lectores de pantalla.
- No depender solo del color: sumar ícono o texto (parcela válida o inválida, estado del edificio, casilla tildada).
- Respetar "reducir movimiento" del sistema (menos partículas, sin temblores).
- Pausar las animaciones cuando la app pasa a segundo plano.
- Contrastes verificados en la sección Color.

## Restricciones

- Un solo tipo de edificio en el MVP (edificio residencial de 5 pisos).
- Nada de texto blanco sobre `orange`.
- Sin contornos ni sombras duras: las formas se leen por tono.

## Referencias

- `sources/brief/` (especificación completa y prototipo web descrito ahí).
- `sources/screenshots/`: capturas del lienzo (`Edificio inaugurado@2x.png`, `Etapas de obra@2x.png`, `Elementos del terreno@2x.png`). TODO: capturas del prototipo web, si se necesitan.
- Lienzo de diseño con las tres propuestas (edificio inaugurado, etapas de obra y elementos del terreno): https://claude.ai/artifact/Sx1W7xk4oQYZ4WWBekkcG4
- Design System del proyecto en Claude (proyecto "App de habitos"): `Design System - Ciudad de Habitos.md`.
- TODO: link a Figma, si existe.
- **Fuente del DS:** repositorio `C:/Users/manue/Desktop/Prueba-DS-AI` (design system en construcción). Archivo de Figma `XsHRYuRuzQOj7FaXZ8KbIc`; los reportes de pantalla del skill `screen-design` viven en la página "Reportes de pantallas". El DS todavía no se consume desde la app.
