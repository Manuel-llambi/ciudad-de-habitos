# Design system

**Última actualización:** 2026-12-29
**Origen:** Tokens del DS del proyecto, repositorio `C:/Users/manue/Desktop/Prueba-DS-AI`, carpeta `packages/tokens/tokens/` (DTCG, un archivo por colección), y uso de esos tokens en los componentes de `packages/react/src/`. La escena isométrica sale del lienzo de diseño (artboards "Edificio inaugurado", "Etapas de obra" y "Elementos del terreno"). Lo marcado como **(propuesta)** todavía no está confirmado en `decisions.md`. Desde el 2026-12-09 el DS es la fuente de los tokens de la interfaz (ver `decisions.md`).

## Regla de origen: interfaz del DS, escena libre

| Capa | Qué incluye | De dónde sale el estilo |
|---|---|---|
| **Interfaz** (`lib/ui/`) | Todo lo que se dibuja con widgets: ventanas, tarjetas, botones, campos, casilla, badges, avisos, barras, textos e íconos. También lo que flota sobre el mapa, como el badge del edificio | **Solo del DS**: componentes de `ds_ui` y tokens de `ds_tokens` |
| **Escena** (`lib/game/`) | Todo lo que dibuja Flame: terreno, vegetación, parcela y parcela fantasma, edificio, grúa, obreros, camión, polvo, confeti | **Arte propio**: colores, medidas y tiempos libres, definidos en las secciones de escena de este documento |

Excepción: las herramientas de prueba (botón de llave inglesa y su menú, solo en la versión `debug`) quedan fuera de esta regla y usan widgets de Flutter, porque nunca llegan a la persona de prueba (`decisions.md`, 2026-12-28). No son deuda ni van a "Fuera del DS".

**Interfaz**

- Cada pieza es un componente de `ds_ui`. `lib/ui/` solo los compone: elige variante, ícono, texto y ubicación, y no redefine su estilo.
- Lo que `lib/ui/` necesita para componer (márgenes, separaciones, color o estilo de un texto suelto) usa tokens: `context.ds` para el color y `DsSpacing`, `DsSize`, `DsRadius`, `DsBorderWidth`, `DsShadow`, `DsOpacity`, `DsDuration`, `DsFontFamily`, `DsFontSize`, `DsLineHeight` y `DsFontWeight` para el resto.
- No se escriben valores de estilo a mano: ni `Color(0x…)` ni `Colors.…`, ni números sueltos de tamaño, espacio, radio, borde, sombra, opacidad, duración o tipografía. Tampoco cuentan como DS las constantes propias que copian o reemplazan un token.
- Si falta un componente o un token, se pide al DS y la pieza espera. No se arma una versión provisoria ni se usa un primitivo en su lugar. Lo que hoy incumple la regla está en "Fuera del DS".
- No son estilo, y los decide la app: límites de texto, tiempo que un aviso queda en pantalla, posición calculada desde la cámara y medidas del dispositivo (área segura, teclado).

**Escena**

- Los colores van como tokens de escena en `SceneColors` (`lib/game/terrain/scene_colors.dart`), no sueltos en cada dibujo. Pueden coincidir con un primitivo del DS, pero no dependen de él.
- La escena no usa `ds_ui`, y la interfaz no usa `SceneColors`.

## Voz y tono

- Los textos de interfaz siguen el Content System, `sources/brief/Content System - Ciudad de Habitos.md` (v1): voz, tono según el momento, vocabulario oficial, puntuación, longitudes, banco de mensajes y checklist antes de publicar un texto.
- En resumen: español rioplatense con voseo, cercano y breve; botones y títulos en infinitivo y sin punto final ("Construir acá", "Cancelar").
- TODO: confirmar la variante de español (pendiente abierto en la sección 11 del Content System).

## Principios

- La ciudad es la protagonista: ocupa la pantalla completa y la interfaz flota por encima (ventanas y paneles inferiores).
- El avance tiene que verse cada día: cada día cumplido produce un cambio visible y una animación corta.
- No castigar: fallar un día frena la obra, nunca la hace retroceder.
- Semántica suave, amigable y minimalista, con bordes redondeados (botones pill, tarjetas de radio 24).
- Un solo color característico y marcado: el naranja (`color.brand.default`). El resto de la paleta es cálido y suave para que el naranja siga siendo lo que más se ve.
- Una acción principal por pantalla; la casilla de cumplido siempre a mano.
- La interfaz sale entera del DS, componentes y valores; la escena es arte propio (ver "Regla de origen").

## Color

El DS tiene dos niveles (ADR 0008 del DS): **primitivos** (rampas de 12 pasos, de 50 a 1100) y **semánticos** (roles que referencian a un primitivo). Los valores viven en el DS (ver "Tokens en Flutter") y acá no se copian: este documento solo anota qué rol usa la app y para qué. La interfaz usa siempre el rol semántico, nunca el primitivo. En el MVP solo se usa el tema claro; el DS también define el oscuro.

### Roles que usa la app (tema claro)

| Rol | Uso en la app |
|---|---|
| `color.bg.default` | Fondo de inputs y casillas |
| `color.bg.subtle` | Fondos suaves |
| `color.bg.muted` | Fondo del mapa (lo que queda fuera del terreno), inputs deshabilitados |
| `color.bg.backdrop` | Velo detrás de un modal o de la ventana inferior; el alfa ya va en el color |
| `color.surface.overlay` | Tarjetas y ventanas inferiores que flotan sobre el mapa |
| `color.text.default` | Texto principal |
| `color.text.muted` | Texto secundario |
| `color.text.subtle` | Placeholders, íconos de apoyo |
| `color.text.disabled` | Texto deshabilitado |
| `color.text.link` | Enlaces |
| `color.border.default` | Borde de inputs y botones de contorno |
| `color.border.subtle` | Borde de ventanas inferiores |
| `color.border.strong` | Hover de inputs |
| `color.border.focus` | Anillo de foco |
| `color.brand.default` | Botón principal, barra de progreso, acentos |
| `color.brand.subtle` | Botón secundario, badge de etapa, círculo de bienvenida |
| `color.brand.on` | Texto e íconos sobre `brand.default` |
| `color.brand.text` | Texto en naranja sobre fondo claro |
| `color.success.default` | Hábito cumplido, parcela válida |
| `color.success.on` | Check y texto sobre `success.default` |
| `color.danger.default` | Parcela inválida, alerta fuerte |
| `color.danger.on` | Íconos sobre `danger.default` |
| `color.danger.text` | Texto de error |
| `color.warning.default` | (post-MVP) abandono leve |

### Escena: fondo y suelo

La escena es arte propio de Flame: son materiales, no interfaz, y todos sus colores son tokens de la escena. La columna DS solo informa el primitivo cuando el hex coincide.

| Token | Nombre | DS | Hex | Uso |
|---|---|---|---|---|
| `mapBackground` | Fondo del mapa | `neutral.100` | `#FFF1DD` | Todo lo que queda fuera del rombo del terreno |
| `mapEdgeLight` | Borde del mapa, luz | | `#E3C9A3` | Cara izquierda del grosor del terreno |
| `mapEdgeShadow` | Borde del mapa, sombra | | `#CDAE86` | Cara derecha del grosor del terreno |
| `cloud` | Nube | `neutral.50` | `#FFF8EE` | Nubes decorativas del fondo (opacidad 0,95) |
| `grassLight` | Pasto claro | | `#B7DA9A` | Tiles pares del damero |
| `grassDark` | Pasto oscuro | | `#AED493` | Tiles impares del damero |
| `grassTuft` | Motita de pasto | | `#8FC074` | Trazos chicos sobre el pasto |
| `lotGrass` | Pasto de parcela | | `#C5E3A6` | Superficie de la parcela terminada |
| `lotGrassStripe` | Franja de la parcela | | `#BBDC9B` | Franjas alternadas de 0,25 tile sobre `lotGrass` |
| `soil` | Tierra | | `#E6CDA4` | Parcela en obra (de excavación a techado), orilla del estanque |
| `soilStripe` | Franja de tierra | | `#DEC297` | Franjas alternadas sobre `soil` |
| `soilDark` | Tierra oscura | `soil.500` | `#C9A06C` | Montículos de tierra |
| `pit` | Pozo | | `#A57C54` | Fondo de la excavación (paredes `#B98F5F` y `#9E7647`) |
| `plotSideLight` | Lateral de parcela, luz | | `#F6E3C3` | Cara izquierda de la plataforma de la parcela |
| `plotSideShadow` | Lateral de parcela, sombra | | `#E3C9A0` | Cara derecha de la plataforma de la parcela |
| `dirtRoad` | Camino de tierra | | `#E2C79C` | Calles sin asfaltar (post-MVP) |
| `asphalt` | Asfalto | `neutral.300` | `#CFC5B8` | Calles asfaltadas (post-MVP); línea central en `neutral.50` |
| `sidewalk` | Acera | `neutral.200` | `#EADFCB` | Veredas (post-MVP) |

### Escena: vegetación, agua y piedra

| Token | Nombre | DS | Hex | Uso |
|---|---|---|---|---|
| `treeLight` | Copa, luz | | `#7CC672` | Brillo arriba a la izquierda |
| `tree` | Copa | `secondary.600` | `#5FAE5C` | Tono base de copas y arbustos |
| `treeShadow` | Copa, sombra | | `#3F8C4A` | Sombra abajo a la derecha |
| `pine` | Pino | `pine.600` | `#4C9F78` | Tono base del pino |
| `pineLight` | Pino, luz | | `#6DBB93` | Brillo del pino |
| `pineShadow` | Pino, sombra | | `#357C5B` | Mitad derecha del pino |
| `cherry` | Cerezo | `cherry.300` | `#FFB48A` | Copa del cerezo (único follaje con acento cálido) |
| `cherryLight` | Cerezo, luz | | `#FFD2B5` | Brillo del cerezo |
| `cherryShadow` | Cerezo, sombra | | `#F08F66` | Sombra del cerezo |
| `trunk` | Tronco | `wood.800` | `#8A5A3B` | Tronco (sombra `#6E4630`) |
| `water` | Agua | `tertiary.400` | `#8EC5D6` | Estanque |
| `waterLight` | Agua, luz | | `#A9D6E3` | Reflejo del estanque |
| `rock` | Roca | `neutral.500` | `#B5AA9C` | Base de las rocas |
| `rockLight` | Roca, luz | `neutral.300` | `#CFC5B8` | Parte alta de las rocas (resalte `#E3DACD`) |

Flores: `primary.500`, `yellow.300`, `red.700` y `neutral.50`. Sombras de elementos sueltos: `neutral.1000` al 13 % de opacidad, elipse desplazada hacia la derecha.

### Escena: materiales del edificio

Cada material tiene tres tonos: luz (cara izquierda), medio y sombra (cara derecha).

| Material | Luz | Sombra | Notas |
|---|---|---|---|
| Pared | `#FFE3C7` | `#F0C195` | Líneas de piso: `#F1D0AC` / `#DDAD7E` |
| Zócalo | `#E8A66A` | `#D18C52` | Primeros 8 px de pared (en el lienzo; ver escala abajo) |
| Techo | `#FF8A2B` (`primary.500`) | `#D9701A` | Hileras de tejas `#E9741A` al 45 %; cumbrera `#E2691A`; cantos `#C8630F` |
| Chimenea | `#C8693A` (`brick.600`) | `#A85430` | Tapa `#8E4527` con remate `neutral.50` |
| Vidrio | `#8EC5D6` (`tertiary.400`) | `#7BB0C2` | Marco `neutral.50` (`#F6E6CF` en la cara sombra); reflejo `#C9E7EF` |
| Ventana sin vidrio | `#5A4638` | `#4A382C` | Solo durante la obra de pisos |
| Puerta | `#4A3326` | | Con marco `neutral.50`, vidrio `tertiary.400` y picaporte `yellow.300` |
| Toldo | `primary.500` y `neutral.50` a rayas | `#D9701A` y `#EBD9BE` | 4 rayas |
| Hormigón | `#E9DFD0` | `#B9AF9F` | Platea y losas; medio `#D3C9BA` |
| Acero | `#B7C2CA` | `#7F8E9A` | Columnas y vigas; medio `#9AA7B1` (`steel.500`) |
| Armadura | `#B65A2A` | | Hierros de los cimientos |
| Andamio | `#FF8A2B` (`primary.500`) | `#C8630F` | Tablones; postes y cruces `#7A6F63` (`neutral.700`) |
| Grúa | `#FFD45E` | `#E0A820` | Medio `#FFC83D` (`yellow.300`); contrapeso `#8A7F73` / `#554C43` |
| Cerco de obra | `neutral.50` | `#EBD9BE` | Remate superior `primary.500` (cara sombra `#D9701A`) |
| Bandera | `primary.500` | | Mástil `neutral.1000`, estrella `neutral.50` |
| Cabios de madera | `#E6CDA4` (`soil`) | `#C9A06C` (`soilDark`) | Techo a medias del estado 6 |
| Farola | `#FFC83D` (`yellow.300`) | | Poste `#2B231D`; halo `#FFD45E` al 40 % alrededor del globo |
| Confeti | `primary.500`, `yellow.300`, `green.700`, `red.700` y `#4F8FB0` | | Una sola vez al inaugurar |
| Obrero: casco | `#FFD45E` | `#E0A820` | Medio `#FFC83D` (`yellow.300`) |
| Obrero: chaleco | `#FF8A2B` (`primary.500`) | `#D9701A` | Mitad derecha del chaleco en sombra |
| Obrero: franja del chaleco | `#FFF8EE` (`neutral.50`) | `#EBD9BE` | Franja reflectiva; mitad derecha en sombra |
| Obrero: piel | `#F0B98D` | `#D99A6C` | Cara y manos; el brazo derecho y la mitad derecha de la cabeza en sombra |
| Obrero: pantalón | `#7A6F63` (`neutral.700`) | `#5E554B` | Pierna izquierda clara, derecha en sombra. Ojos `#5E554B` (sombra del pantalón) |
| Obrero: martillo | Mango `#C9A06C` (`soilDark`) | Cabeza `#9AA7B1` (`steel.500`) con su mitad derecha en `#7F8E9A` | Mango y cabeza con los tonos de la Tierra oscura y del Acero; solo se ve con el brazo arriba |
| Obrero: sombra en el piso | `contactShadow` (`neutral.1000` al 13 %) | | Óvalo de contacto debajo de los pies |
| Obrero: chispa del martillo | `#FFC83D` (`yellow.300`) | | Estrella de cuatro puntas al bajar el martillo |
| Camión: cabina | `#FF8A2B` (`primary.500`) | `#D9701A` | Ventanas con el material Vidrio (`#8EC5D6` / `#7BB0C2`) |
| Camión: caja | `#B7C2CA` | `#7F8E9A` | Medio `#9AA7B1` (`steel.500`); mismo material que el Acero |
| Camión: ruedas | `#7A6F63` (`neutral.700`) | `#5E554B` | Llanta `neutral.50` |
| Polvo | `#FFF8EE` (`neutral.50`) y `#EBD9BE` | `#DEC297` y `#E6CDA4` | Cuatro tonos por círculo, sin contorno |

### Accesibilidad de color

Contrastes calculados con la fórmula de WCAG 2.

- Texto sobre `brand.default`: `brand.on` 6,43:1. El blanco no pasa (2,35:1).
- `text.default` sobre `surface.overlay` 17,18:1 y sobre `brand.subtle` 15,36:1.
- `text.muted` sobre `surface.overlay` 5,96:1 y sobre `bg.muted` 5,65:1.
- `text.subtle` sobre `surface.overlay` 4,65:1: alcanza para texto normal.
- `text.disabled` sobre `surface.overlay` 1,84:1: solo para estados deshabilitados (WCAG los exime).
- `success.on` sobre `success.default` 4,97:1.
- `danger.on` sobre `danger.default` 4,42:1: alcanza para íconos y texto grande, no para texto normal. Para texto de error sobre fondo claro usar `danger.text` (6,67:1 sobre `surface.overlay`).
- `brand.text` sobre `surface.overlay` 4,44:1: solo texto grande o negrita de 14 en adelante; para texto chico usar `text.default`.
- `border.strong` sobre `surface.overlay` 2,17:1: **no** llega al 3:1 de un borde de control. Afecta a la casilla de cumplido vacía, que usa ese rol igual que `CheckboxChip`. Hay que resolverlo en el DS (ver "Fuera del DS").
- `success.default` sobre `lotGrass` 3,53:1 y `danger.default` sobre `lotGrass` 3,14:1: alcanzan para el borde de la parcela fantasma, pero hay que sumar ícono o texto (ver Accesibilidad).
- Verificar el contraste de cualquier texto nuevo contra su fondo (mínimo 4,5:1 para texto normal, 3:1 para texto grande y bordes de controles).

## Tipografía

Estos roles son para los textos que compone la app, armados con `DsFontSize`, `DsLineHeight` y `DsFontWeight`. El texto que va dentro de un componente del DS lo define el componente.

- Familia: `font-family.sans` = **Nunito** (con `sans-serif` de respaldo). Tamaños, pesos y alturas de línea: las escalas del DS.
- El DS no tiene peso 800: títulos y botones van en 700.

| Rol | Tamaño / alto de línea / peso | Color | Referencia en el DS |
|---|---|---|---|
| Título del mapa | 24 / 32 / 700 | `text.default` | |
| Título de ventana inferior | 20 / 28 / 700 | `text.default` | `Drawer.Title` (lo aplica `DsDrawer`) |
| Título de tarjeta y nombre de hábito | 18 / 24 / 700 | `text.default` | |
| Título de la tarjeta de parcela | 16 / 24 / 700 | `text.default` | `Toast` apariencia `card` (lo aplica `DsToast`) |
| Botón | 16 / 24 / 700 | según variante | `Button` tamaño `lg` |
| Cuerpo | 14 / 20 / 400 | `text.default` | `Input`, `Drawer.Description` |
| Etiqueta | 14 / 20 / 700 | `text.default` | `Field.Label` |
| Texto secundario | 12 / 16 / 400 | `text.muted` | `Field.Description` |
| Porcentaje de progreso | 14 / 20 / 700 | `text.default` | |
| Badge de etapa | 14 / 20 / 700 | `text.default` | `DsBadge` (`label.md`) |

## Espaciado y tamaños

- Escalas de `spacing`, `size`, `border-width`, `opacity` y `duration`: las del DS.
- Zona táctil mínima: `size.44` (por ejemplo la casilla sobre el edificio en el mapa).
- `z-index` y `breakpoint` existen en el DS pero no aplican a Flutter en el MVP. `panel-width` (360 / 400 / 560) tampoco: en el teléfono las ventanas ocupan todo el ancho.

### Radios

| Token | Uso |
|---|---|
| `radius.12` | Inputs (`Input`) |
| `radius.24` | Tarjetas, modales (`Dialog`), esquinas superiores de la ventana inferior (`Drawer`) |
| `radius.full` | Botones (todos son pill en el DS), badges, chips, barra de progreso |

### Sombras

Sombras de elevación del DS (en Flutter, `DsShadow`).

| Token | Uso |
|---|---|
| `shadow.sm` | Botón flotante sobre el mapa (post-MVP) |
| `shadow.md` | Sin uso (el badge del edificio es `DsCheckboxChip` desde 2026-12-20, sin sombra) |
| `shadow.lg` | Tarjetas sobre el mapa |
| `shadow.xl` | Ventana inferior y modales (`Drawer`, `Dialog`) |

Los botones no llevan sombra (el `Button` del DS no la tiene).

### Fuera del DS

Lista de deuda, no de excepciones permitidas: lo que hoy existe en la interfaz sin salir del DS y cómo se resuelve. No se agregan filas para habilitar un valor a mano en algo nuevo.

**Falta en el DS** (se pide allí; hasta entonces el código actual queda como está)

| Pieza | Hoy en la app | Qué hace falta |
|---|---|---|
| Etiqueta y error de los campos | Armados a mano con tokens | `Field` en `ds_ui` |
| Campo de hora | Armado a mano con tokens, imita el marco del `Input` | Componente de campo que abra un selector |
| Selector de hora | Diálogo de Material con el tema de la app | Selector de hora en el DS |
| Franja de duración | Armada a mano con las métricas del `Toast` | Componente de aviso fijo en línea |
| Barra de progreso | `DsMeter` en `HabitCard` (desde 2026-12-27), con el riel y el relleno del DS | Revisar el riel en el DS: `bg.muted` casi no se distingue sobre `surface.default` de la tarjeta (1,11:1) ni sobre `surface.overlay`, y el relleno `brand.default` da 2,12:1 sobre el riel. El porcentaje dice el valor en texto |
| Tarjeta del título del mapa | No existe todavía | Componente de tarjeta. La opacidad 0,92 prevista no es un token |
| Borde de la casilla vacía | `border.strong`, con contraste insuficiente | Que el borde de `CheckboxChip` llegue a 3:1 (`border.strong` da 2,17:1 sobre `surface.overlay`) |

**Valores a mano en `lib/ui/`** (el DS ya tiene con qué reemplazarlos, salvo donde se aclara)

| Valor | Archivo | Reemplazo |
|---|---|---|
| Separación de 8 entre parcela y badge | `building_badge_layer.dart` | `DsSpacing.s8` |
| Ancho máximo 240 alrededor de `DsCheckboxChip` | `building_badge.dart` | El DS no tiene token para el ancho máximo. El badge y la casilla ya son `DsCheckboxChip` (2026-12-20) y el "pop" de 1,15 se borró |

## Escena isométrica

- Tile de 64×32 px. Proyección: `pantalla = ((x − y) × 32, (x + y) × 16 − altura)`.
- Orden de dibujo por `x + y` (en empate, por altura).
- Luz desde arriba a la izquierda: la cara izquierda es la clara, la derecha la sombra, y las sombras proyectadas caen hacia la derecha.
- Sin contornos: la forma se lee con tres tonos por material. Sombras de contacto suaves en `neutral.1000` al 13–17 %.
- Los 8 estados del edificio comparten encuadre y base para que las transiciones no salten.
- Es arte de Flame: sus colores, medidas y tiempos no tienen que salir del DS (ver "Regla de origen").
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
| Altura máxima del encuadre | 136 px sobre el centro del rombo de la parcela (incluye bandera y grúa) |
| Anclaje del sprite | Centro del rombo de la parcela |

### Estados del edificio (MVP 1)

Un solo tipo de edificio: **edificio residencial de 5 pisos**, pared durazno, techo naranja a dos aguas. Cada estado corresponde a una etapa del artboard "Etapas de obra" del lienzo.

| Estado | Días | Qué se ve |
|---|---|---|
| 0 Parcela marcada | 0 | Parcela con pasto, 4 estacas con banderines, cinta naranja y crema, cartel de obra, obreros |
| 1 Excavación | 1 | Parcela de tierra, pozo, cerco de obra |
| 2 Cimientos | 2 | Platea de hormigón con hierros de armadura, cerco |
| 3 Estructura | 3 | Columnas y vigas de acero en 2 niveles, grúa, cerco |
| 4 Pisos bajos | 4 | Tres pisos con ventanas sin vidrio, losa con columnas del piso siguiente, andamios, grúa, cerco |
| 5 Pisos altos | 5 | Cinco pisos, mismos elementos de obra |
| 6 Techo y vidrios | 6 | Vidrios colocados, techo armado a medias (cabios de madera y tejas hasta la mitad), andamios y cerco |
| 7 Inaugurado | 7 | Edificio terminado con puerta, toldo, chimenea y bandera; pasto, canteros con flores, setos y farolas; confeti una sola vez |

Quedan para la versión completa las etapas "Primer piso" y "Terminaciones" del lienzo.

Los estados 0 a 6 muestran dos obreros del suelo; los estados 4 a 6, además, dos obreros sobre el último piso (ver "Obreros"). La grúa aparece solo en los estados 3, 4 y 5. El estado 7 no tiene obreros, grúa, andamios ni cerco.

### Elementos de obra animados

Fuente: `sources/screenshots/Elementos de obra animados@2x.png`, con los ajustes aprobados el 2026-12-17 (ver `decisions.md`). Medidas al tile de 64×32.

| Elemento | Forma y medidas | Movimiento |
|---|---|---|
| Obrero | Figura de unos 13×16 px (1,35 veces la figura base de la referencia): casco, chaleco con franja, piel, pantalón, sombra en el piso. Con el brazo arriba llega a unos 24 px de alto y es la única pose que muestra el martillo; caminando y con el brazo abajo no se ve el martillo. Mirando a la izquierda se dibuja espejada, sombra incluida | Dos obreros del suelo (A y B) recorren un rombo de 1,3 veces la parcela a 36 px/s, con tres paradas de 1,5 s para martillar (3 golpes con chispa); bucle de 14,84 s; B va media vuelta (7,42 s) detrás de A. Pasan por detrás o por delante del edificio según el costado. Del estado 0 al 6. En los estados 4 a 6, dos obreros más sobre el último piso. Detalle en "Obreros" |
| Camión volcador | Huella de 1×0,5 tile, unos 48×38 px. Cabina, caja y ruedas. Dos vistas, cada una también espejada: de frente (la cabina adelante, como en la lámina) y de atrás (la caja adelante, la cabina al fondo, los mismos materiales y medidas, sin colores nuevos). La caja se levanta 18° sobre su bisagra en las dos | Aparece entero en el borde del mapa más cercano a la parcela (empate: noreste, noroeste, sureste, suroeste), va en línea recta a 3 tiles/s por el pasto (sin camino) por un carril junto a un lado de adelante de la parcela (el de atrás si el de adelante no entra en el mapa), frena junto a la parcela, levanta la caja y vuelve marcha atrás hasta desaparecer en el mismo borde. Desde los bordes de arriba se ve de frente; desde los de abajo, de atrás. Se ordena en profundidad con los árboles y el edificio |
| Nube de polvo | Círculos de los cuatro tonos del material Polvo. Inicio: 4 a 6 círculos de Ø 11–19 px junto a las ruedas del camión, donde sea que estacione, opacidad 0,95. Pico: círculos de Ø 60–68 px, opacidad 0,94; tapan la parcela, todo el alto del edificio (el mayor entre el estado anterior y el nuevo), con filas de círculos apiladas, y el camión estacionado. Disipándose: Ø 70–78 px, sube unos 9 px y baja de opacidad 0,32 a 0 | Ver secuencias |
| Grúa | La del estado 3 a 5 (material Grúa) | La pluma gira 12° y vuelve, cuando el estado nuevo tiene grúa (pasos 2→3, 3→4 y 4→5). En el paso 5→6 la grúa se va con el cambio de estado, debajo del polvo |
| Confeti | Material Confeti | (**propuesta**) unas 40 piezas que caen desde arriba del edificio durante 1,5 s; la secuencia de inauguración dura hasta que terminan el confeti y el viaje de vuelta del camión |

### Obreros

Fuente: `sources/animacion/ObrerosCaminando.html` (los tiempos del HTML son la única fuente; las leyendas de tiempo de `Recorrido, cuadros clave y tiempos@2x.png` no se usan) con los ajustes aprobados el 2026-12-29 (ver `decisions.md`). Medidas en px desde el centro del rombo de la parcela, al tile de 64×32. Materiales: los del Obrero en "Materiales del edificio".

| Aspecto | Valor |
|---|---|
| Recorrido del suelo | Rombo de 1,3 veces la parcela, centrado en ella, por fuera del cerco: esquinas arriba (0; −41,6), derecha (83,2; 0), abajo (0; 41,6) e izquierda (−83,2; 0). Sentido: arriba → derecha → abajo → izquierda → arriba |
| Velocidad | 36 px/s constante. Al llegar a la esquina de arriba espera 0,004 s quieto para cerrar el bucle |
| Paradas | Tres por vuelta, de 1,5 s, mirando al edificio: mitad del costado trasero derecho (41,6; −20,8), 55 % del costado delantero derecho (37,44; 22,88) y 45 % del costado trasero izquierdo (−45,76; −18,72). En el costado delantero izquierdo no para |
| Bucle y desfase | 14,84 s por vuelta. B es A 7,42 s después y arranca donde lo pone ese atraso, unos 27 px antes de la esquina de abajo |
| Mirada | Al caminar, hacia donde avanza en x; detenido, hacia el edificio |
| Rebote al caminar | Sube y baja hasta 1,6 px, unos 0,17–0,19 s por medio rebote; en 0 al detenerse y al martillar |
| Martillo | En cada parada: 0,1 s con el brazo abajo y luego 3 golpes, cada uno con el brazo arriba 0,2 s y abajo 0,25 s (el último sigue abajo hasta terminar la parada). Con el brazo arriba todo el cuerpo sube 1,1 unidades base; el martillo solo se ve en esa pose |
| Chispa | Nace en cada bajada del martillo, a (13; −15) px de los pies hacia el lado al que mira, y dura 0,24 s: de 0 a 0,1 s crece de escala 0,5 a 1,3 con opacidad 1; de 0,1 a 0,24 s baja a escala 0,4 y opacidad 0 |
| Capas | Por los costados de atrás (desde la esquina izquierda, pasando por arriba, hasta la derecha) se dibujan detrás del edificio y de la grúa; por los de adelante, delante del edificio. Cambian de capa justo en las esquinas derecha e izquierda |
| Obreros de arriba | Estados 4 a 6, siempre delante del edificio, sobre una superficie a 56 px (estado 4, losa sobre 3 pisos), 88 px (estado 5, losa sobre 5 pisos) y 84 px (estado 6, sobre el techo a medias, arriba de la pared de 5 pisos). Suben y bajan con el rebote del edificio. Obrero 1: ciclo de 7,42 s (dos por bucle): martilla 1,5 s en (−4,8; −15,2) mirando a la izquierda, camina 1,9 s a (24; −0,8), martilla 1,5 s mirando a la derecha, vuelve en 1,9 s y espera 0,62 s. Obrero 2: quieto en (−8; 8,8) mirando a la derecha; martilla de 0,90 a 2,40 s y de 9,02 a 10,52 s del bucle. Mismo martillo, chispa y rebote que los del suelo |
| Aparecer y desaparecer | Aparecen y desaparecen en el mismo cuadro en que cambia el estado; el bucle no se reinicia con los cambios de estado |

### Secuencias de cambio de estado

| Secuencia | Cuándo | Tiempo |
|---|---|---|
| Avance | Se suma un día (N → N+1), y al crear el hábito (sin edificio → estado 0) | Depende del viaje del camión, V = distancia desde el borde / 3 tiles/s. 0–V: llega el camión y frena. V–V+0,4: levanta la caja y nace el polvo. V+0,4–V+0,8: polvo en el pico; el edificio cambia al estado nuevo a V+0,6. V+0,8–V+1,4: el polvo se disipa, el edificio rebota (alto ×1,05, ancho ×1,012, desde la base), la pluma de la grúa gira y la caja baja. V+0,8–2V+0,8: el camión vuelve marcha atrás hasta el borde. En la parcela del centro, unos 5,5 s |
| Inauguración | Paso de 6 a 7 | La secuencia de avance y, al disiparse el polvo (V+0,8), el confeti, que cae 1,5 s; termina cuando terminaron el confeti y el viaje de vuelta |
| Corrección | Se resta un día (N → N−1) | 0,6 s, sin camión: el polvo crece hasta el pico, el edificio vuelve al estado anterior en el pico, y el polvo se disipa con el rebote |
| Reducir movimiento | La opción del sistema está activa | Sin camión, sin rebote y sin giro de grúa; obreros quietos en una parada fija (A en el costado delantero derecho, B en el trasero izquierdo, los de arriba en su punto), con el brazo abajo y sin martillo a la vista, sin rebote ni chispa. El cambio se hace con un fundido de polvo de 0,3 s. Confeti con unas 12 piezas, que arranca a 0,15 s y cae 1,5 s: la inauguración reducida dura 1,65 s |

Al abrir la app el edificio aparece en su estado, sin secuencia ni confeti.

### Terreno

- Terreno verde en damero de dos tonos (`grassLight` / `grassDark`) con motitas de pasto (`grassTuft`). Reemplaza los verdes placeholder de `TerrainPlaceholder`.
- Fondo del mapa `mapBackground` (`neutral.100`), con el grosor del terreno en `mapEdgeLight` / `mapEdgeShadow` (unos 9 px de alto al tile de 64×32) y nubes decorativas.
- Árboles con forma blanda, hechos de círculos solapados con tres tonos, sin contornos. Tipos: redondo, grande, pino y cerezo (el cerezo, poco frecuente, es el único con acento cálido). Complementos: arbustos (a veces con flores), parches de flores y rocas. Una semilla fija del terreno (`MapConfig.terrainSeed`) decide tipo y posición; no depende del hábito (ver `decisions.md`).
- Estanque, caminos y calles quedan definidos en el lienzo pero fuera del MVP.
- Proporciones: copa redonda de unos 36 px de diámetro al tile de 112×56 (≈ 21 px en el juego); el pino es más alto y angosto; el árbol grande mide algo más de 1,4 veces el redondo.

## Íconos

- Set: **Lucide**, el del DS, en Flutter con el paquete `lucide_icons_flutter` (decisión del usuario, 2026-12-09; ver `decisions.md`).
- Tamaños de la escala `size` (16 y 20 en el formulario). Color según el rol del contexto (`text.subtle` para íconos de apoyo).

## Tokens en Flutter

- Fuente de verdad: `Prueba-DS-AI/packages/tokens/tokens/*.tokens.json`, que el DS compila al paquete Dart `ds_tokens`. Si el DS cambia un valor, este archivo no se toca; solo se actualiza (antes que el código) si cambia un rol o un componente que la app usa.
- Los widgets de `lib/ui/` usan solo roles semánticos, que vienen de `ds_tokens`. Los tokens de la escena van en `lib/game/`, sin compartir estilos entre las dos capas (la escena y la interfaz se comunican por estado de Riverpod).
- `ThemeData` / `ColorScheme` (en `buildAppTheme`, desde 2026-12-19): `primary` = `brand.default`, `onPrimary` = `brand.on`, `primaryContainer` = `brand.subtle`, `onPrimaryContainer` = `text.default`, `secondary` = `brand-secondary.default`, `onSecondary` = `brand-secondary.on`, `surface` = `surface.overlay`, `onSurface` = `text.default`, `onSurfaceVariant` = `text.muted`, `outline` = `border.default`, `outlineVariant` = `border.subtle`, `error` = `danger.default`, `onError` = `danger.on`. Los valores salen de `DsColors.light`, no de constantes propias. `success` y `warning` quedan fuera del `ColorScheme` y se leen con `context.ds`.
- `TextTheme`: `DsFontFamily.sans` (Nunito) con los roles de la tabla de Tipografía, armados con `DsFontSize`, `DsLineHeight` y `DsFontWeight`: `titleMedium` es el título de tarjeta (18 / 24 / 700), `bodyMedium` el cuerpo (14 / 20 / 400) y `labelLarge` el botón (16 / 24 / 700). Un estilo de GoogleFonts por peso (ver `decisions.md`).
- Widgets del DS: paquete `ds_ui` (`Prueba-DS-AI/packages/ui_dart`, dependencia por ruta). Los botones del formulario de hábito son `DsButton` (desde 2026-12-11) y sus campos de nombre y "¿Para qué?" son `DsInput` y `DsTextArea` (desde 2026-12-13); la tarjeta de parcela es `DsToast` (desde 2026-12-14); el badge del edificio es `DsCheckboxChip` (desde 2026-12-20); la ventana inferior del formulario de hábito es `DsDrawer` (desde 2026-12-22); la tarjeta del hábito es `DsCard` y su casilla grande `DsCheckbox` (desde 2026-12-23, todavía sin montar); ver `decisions.md`. `DsButton` pide la familia `Nunito` (`DsFontFamily.sans`), que la app empaqueta en `assets/fonts/` (400–700, OFL); el resto del texto sigue con `google_fonts`.
- Constantes de `spacing`, `size`, `radius`, `border-width`, `opacity`, `duration` y `shadow` con los nombres que genera `ds_tokens` (por ejemplo `DsRadius.r12`, `DsSpacing.s16`, `DsShadow.lg`).
- Paquete `ds_tokens` (desde 2026-12-10, ver `decisions.md`): la app consume los tokens del DS desde `Prueba-DS-AI/packages/tokens_dart` como dependencia por ruta (`path: ../Prueba-DS-AI/packages/tokens_dart` en `pubspec.yaml`), en lugar de copiarlos a mano. El paquete se genera desde los mismos `*.tokens.json`; nunca se edita desde la app.
  - Roles semánticos de color: `DsColors.light`, registrado en `buildAppTheme` como extensión del tema y leído con `context.ds` (`lib/ui/ds_theme.dart`), por ejemplo `context.ds.surfaceOverlay`.

### Adopción de ds_ui

Dónde usa la app cada widget del DS. Es la fuente que lee el DS cuando mergea un widget nuevo: busca acá las filas de ese componente con estado **pendiente** y las conecta en una rama de la app (skill `ds-connect-app` del DS). Una pieza sin fila no se conecta sola: primero se agrega la fila.

| Pieza de la app | Archivo | Componente del DS | Widget de `ds_ui` | Estado |
|---|---|---|---|---|
| Botones "Volver" y "Empezar obra" | `lib/ui/habit_form_sheet.dart` | `Button` | `DsButton` | conectado (2026-12-11) |
| Botones "Cancelar" y "Construir acá" | `lib/ui/plot_card.dart` | `Button` | `DsButton` | conectado (2026-12-11) |
| Campo del nombre | `lib/ui/habit_form_sheet.dart` | `Input` | `DsInput` | conectado (2026-12-13) |
| Campo "¿Para qué?" | `lib/ui/habit_form_sheet.dart` | `TextArea` | `DsTextArea` | conectado (2026-12-13) |
| Tarjeta de parcela | `lib/ui/plot_card.dart` | Toast | DsToast | conectado (2026-12-14) |
| Badge del edificio, con la casilla de cumplido | `lib/ui/building_badge.dart` | `CheckboxChip` | `DsCheckboxChip` | conectado (2026-12-20) |
| Ventana inferior del formulario de hábito | `lib/ui/habit_form_sheet.dart` | `Drawer` | `DsDrawer` | conectado (2026-12-22); grab handle desde 2026-12-23 |
| Etiquetas y error al guardar del formulario | `lib/ui/habit_form_sheet.dart` | `Field` | — | pendiente |
| Cajón "Ver mis edificios" | `lib/ui/habit_drawer.dart` | `Drawer` (desde abajo, con grab handle; conteo en `trailing`) | `DsDrawer` | conectado (2026-12-23). Se despliega y se pliega con el toque de la fila y el arrastre, y se desliza en `duration.300` (`easeOut` / `easeIn`); el gesto y la animación son de la app alrededor de `DsDrawer` (`decisions.md`, 2026-12-23; T16, T17 y T21 de habit-detail). Desplegado muestra el botón y la tarjeta (T19) |
| Botón "Construir nuevo hábito" (deshabilitado) | `lib/ui/habit_drawer.dart` | `Button` (Primary, `lg`, ícono Lucide `plus`, deshabilitado) | `DsButton` | conectado (2026-12-23), en el contenido desplegado del cajón |
| Tarjeta del hábito, con borde de estado | `lib/ui/habit_card.dart` | `Card` (`outlined`; tono `success` si está cumplido hoy, `neutral` si no) | `DsCard` | conectado (2026-12-28): armado con `DsCard` (2026-12-23), montado en `HabitDrawer` (T19) y con las partes de la pantalla del diseño desde T27 y T28 de habit-detail (2026-12-28): `leading` la casilla, `title` el nombre, `description` "Día N de 7 · …", `trailing` el chip, `child` el `DsMeter`, `footer` "Ver en el mapa"; sin "Edificio residencial", motivo ni hora.  |
| Casilla grande de la tarjeta | `lib/ui/habit_card.dart` | `Checkbox` (`size` `lg`, caja de 44) | `DsCheckbox` | conectado (2026-12-23), en el encabezado de `HabitCard` (`leading` de `DsCard`); la etiqueta para el lector es de la app. Se ve cuando el cajón monte la tarjeta (T19); hasta que la monte con `onToggle` (T20) queda deshabilitada. Zona táctil 44×44, sin la guía de Android de 48×48 (decisión del usuario, 2026-12-23) |
| Chip de estado del edificio | `lib/ui/habit_card.dart` | `Badge` (sin ícono desde 2026-12-28) | `DsBadge` | conectado (2026-12-27) como etiqueta del `DsMeter`; desde T27 de habit-detail (2026-12-28) va en el `trailing` de `DsCard`, sin ícono (`decisions.md`, 2026-12-28) |
| Barra de progreso de la tarjeta | `lib/ui/habit_card.dart` | `Meter` (sin etiqueta desde 2026-12-28; valor: el porcentaje) | `DsMeter` | conectado (2026-12-27) (T11 de habit-detail): `value` es `detail.progress` de 0 a 1 y `valueText` el porcentaje (`percentLabel`); relleno siempre `brand.default`. Desde T27 (2026-12-28) va sin etiqueta (el chip está en el `trailing` de `DsCard`), como contenido de la tarjeta |
| Botón "Ver en el mapa" (deshabilitado) | `lib/ui/habit_card.dart` | `Button` (Ghost, `sm`, sin ícono, deshabilitado) | `DsButton` | conectado (2026-12-28): armado en T28 de habit-detail (2026-12-28), en el `footer` de `DsCard`, sin acción (`decisions.md`, 2026-12-28).  |
| Aviso de error al guardar la casilla | `lib/ui/toast_host.dart` | `Toast` | `DsToast` | conectado (2026-12-14) |

## Inventario de componentes

Todas las piezas son de interfaz y salen del DS, salvo la parcela fantasma, que es de la escena. Las medidas anotadas en piezas todavía hechas a mano describen lo que hay hoy; al conectar el componente de `ds_ui`, manda el estilo del componente.

| Componente | Descripción | Estilo |
|---|---|---|
| Tarjeta de parcela | Tarjeta inferior que guía la elección de parcela; cambia de contenido según el estado (bienvenida, parcela lista, parcela inválida) y desaparece al confirmar. Reemplaza al cartel de bienvenida y a los botones sueltos | `DsToast` de `ds_ui` (desde 2026-12-14), `Toast` del DS, apariencia `card`, tipo Neutral en todos los estados. El estilo lo define el DS (superficie, padding, radio, sombra, separaciones, círculo del ícono en `brand.subtle`, color del ícono, título y texto); la app no lo redefine. La app decide el ícono Lucide de cada estado, los textos y la ubicación: abajo, con margen `spacing.16` a los lados y abajo. Bienvenida: ícono `map-pin`, "Elegí una parcela para construir tu hábito". Válida: ícono `check`, "Parcela lista" / "Tocá otro lugar si querés moverla.". Inválida: ícono `triangle-alert`, "Esa parcela se sale del terreno" / "Tocá un lugar más adentro para construir tu hábito.". El estado no cambia el color del círculo: el significado lo llevan el ícono y el texto. Ver `sources/screenshots/Primera vista del terreno@2x.png`, `Parcela válida@2x.png` y `Parcela inválida@2x.png` |
| Parcela fantasma | 2×2 tiles, verde o roja según validez | Pieza de la escena (Flame), no de la interfaz. Relleno `success.default` o `danger.default` con `opacity.40`, borde `border-width.2` del mismo color y, en el centro, círculo de `size.24` del mismo color con check o cruz `success.on` / `danger.on` (trazo 3 px, puntas redondeadas): no depende solo del color. En la escena se usan los tokens `plotValid` y `plotInvalid` (copias de `green.700` y `red.700`). No usar el borde punteado naranja: ese es el marcador de parcela libre (**propuesta**) |
| Botones de parcela | "Cancelar" y "Construir acá", dentro de la tarjeta de parcela | `DsButton` (`Button` del DS) tamaño `lg`, dos del mismo ancho separados `spacing.12`. "Cancelar" (izquierda): variante Secondary. "Construir acá" (derecha): variante Primary. Forma, alto, texto y deshabilitado los define el DS |
| Formulario de hábito | Ventana inferior: nombre (24), para qué (90), hora de recordatorio, duración fija de 7 días | Velo `bg.backdrop` sobre el mapa (solo pinta, no bloquea toques). `DsDrawer` de `ds_ui` (desde 2026-12-22), `Drawer` del DS desde abajo, con el grab handle del DS (`showGrabber`, `Drawer.Grabber`, desde 2026-12-23) y el título "Nuevo hábito" como `Drawer.Title`. El estilo lo define el DS (superficie, borde, radio, sombra, padding, grab handle y título); la app no lo redefine. La app separa sus bloques con `spacing.16`. Campos con `Field` del DS, `spacing.16` entre campos. Nombre: `DsInput` (`Input` del DS), máximo 24, sin contador. Para qué: `DsTextArea` (`TextArea` del DS), máximo 90, sin contador. Campo de hora: marco del `Input` del DS, campana y reloj de `size.16` en `text.subtle`, `spacing.8` entre ícono y texto. Franja de duración: ver "Fuera del DS", calendario de `size.20` en `brand.default`, "Duración: **7 días**" con "7 días" en 700. Error al guardar: `Field.Error` del DS, arriba de los botones. Botones: `DsButton` `lg`, dos del mismo ancho separados `spacing.12`; "Volver" Outline y "Empezar obra" Primary |
| Badge del edificio | Casilla de cumplido + nombre, flota debajo de la parcela | `DsCheckboxChip` de `ds_ui` (desde 2026-12-20), `CheckboxChip` del DS. El estilo lo define el DS (pill, borde, fondo, alto, padding, separación entre casilla y nombre, estilo del nombre, anillo de foco); la app no lo redefine. Todo el chip es la zona táctil, también el nombre. La app decide el nombre (una línea, cortado con "…"), la etiqueta para lectores de pantalla "Cumplir «{hábito}» hoy", el ancho máximo de 240 alrededor del chip (ver "Valores a mano") y la ubicación: su borde superior, centrado en horizontal, queda 8 px de pantalla debajo de la esquina sur (inferior) de la parcela, con cualquier zoom. Sin badge de etapa (decisiones del usuario, 2026-12-10 y 2026-12-11) |
| Casilla de cumplido | Marca el día | Parte de `DsCheckboxChip` (desde 2026-12-20): caja, check, tildada y vacía los define el DS. Sin "pop" al tildar (el DS no lo tiene). Deshabilitada (hábito completado otro día): el DS atenúa todo el chip, caja y nombre; el toque no hace nada |
| Aviso de error | Avisa que no se pudo guardar el día | `DsToast` (`Toast` del DS), tipo Danger, sin botón de cerrar ni acción; el estilo lo define el DS. Abajo, centrado, dentro del área segura, con margen `spacing.16`; se va solo a los 4 s; uno por vez (uno nuevo reemplaza al anterior). No bloquea los gestos del mapa. Texto: banco de mensajes 7.9 |
| Badge de etapa | Nombre del estado del edificio | `DsBadge` de `ds_ui` (`Badge` del DS, ADR 0022; el estilo lo pone el DS): pill `brand.subtle`, ícono de `size.16` en `text.default`, texto `label.md` (14/20/700). Sin ícono en la tarjeta del hábito (decisión del usuario, 2026-12-28; antes el estado 0 llevaba Lucide `flag` y la tarjeta usaba `building`) |
| Barra de progreso | Días cumplidos sobre 7 | `DsMeter` de `ds_ui` (desde 2026-12-27), `Meter` del DS (continuo, no por pasos): riel `bg.muted` y un solo color de relleno, `brand.default`, que no cambia con el avance (decisión del usuario del 2026-12-27; ver el riel en "Fuera del DS"). Un solo `DsMeter` arma la fila y la barra: el chip de estado es su etiqueta, a la izquierda, y el porcentaje su valor, a la derecha (14/20/400 `text.muted`, sin espacio antes del signo: "57%"); la barra va debajo, a todo el ancho. El estilo lo pone el DS |
| Detalle del hábito | Cajón inferior "Ver mis edificios", solo cuando ya existe el hábito. Plegado: grab handle, título y conteo ("1 edificio"). Desplegado: botón "Construir nuevo hábito" deshabilitado y la tarjeta del hábito como `Home - drawer desplegado@2x.png` (desde 2026-12-28): casilla grande, nombre y debajo "Día N de 7 · cumplido hoy / pendiente hoy", a la derecha el chip de estado, porcentaje, barra y abajo "Ver en el mapa" deshabilitado. No muestra "Edificio residencial", el motivo ni la hora | `DsDrawer` de `ds_ui` (`Drawer` del DS, solo la superficie). Se despliega con un toque en la fila del título (banda táctil de la app sobre el grab handle y el encabezado, botón para el lector, al menos `size.44`) o arrastrando hacia arriba, y se pliega con un toque en la fila o arrastrando hacia abajo desde cualquier parte del cajón; el gesto es de la app (`decisions.md`, 2026-12-23). Movimiento: el alto cambia en `duration.300` (`DsDuration.d300`), con `easeOut` al desplegar y `easeIn` al plegar (`docs/design/motion.md` del DS, DR4 y DR5; el DS no tiene tokens de curva, así que son curvas de Flutter hasta que el DS las defina); con reducir movimiento cambia en el mismo frame, sin deslizarse. Botón: `DsButton` deshabilitado con ícono Lucide `plus`. Tarjeta: `DsCard` de `ds_ui` (`Card` del DS, `outlined`, tono `success` si está cumplido hoy; desde 2026-12-23). Partes (`decisions.md`, 2026-12-28): `leading` la casilla, `DsCheckbox` de `ds_ui` (`Checkbox` del DS, `size` `lg`, caja de `size.44`), con la etiqueta "Cumplir «{hábito}» hoy" de la app; `title` el nombre; `description` "Día N de 7 · …", con el estilo de la descripción de la tarjeta; `trailing` el chip, `DsBadge` de `ds_ui` (`Badge` del DS) sin ícono; `child` la barra, `DsMeter` de `ds_ui` (`Meter` del DS) sin etiqueta y con el porcentaje como valor; `footer` "Ver en el mapa", `DsButton` Ghost `sm` deshabilitado, alineado al final por la tarjeta. Si el hábito está cumplido hoy, el borde de la tarjeta pasa a `success.default`. Ver `sources/screenshots/Home - drawer plegado@2x.png` y `Home - drawer desplegado@2x.png` y `docs/specs/2026-12-22-habit-detail/` |
| Título del mapa | Nombre de la ciudad y la fecha actual | Arriba a la izquierda, sobre tarjeta `surface.overlay` para asegurar contraste (componente y opacidad: ver "Fuera del DS"); nombre 24/700, fecha 14/400 `text.muted` |
| Panel de pruebas | Solo en desarrollo | Sin estilo de producto (componentes por defecto del tema) |

Nota: el spec describe una "barra de 7 días" y el DS define barras continuas. Resuelto (2026-12-22): la barra es continua, se rellena en múltiplos de 1/7 y lleva porcentaje (ver `decisions.md`).

### Reservado para después del MVP

No entra en el MVP 1:

- Botón flotante (FAB) "Crear hábito": `Button` pill `brand.default`, texto `brand.on`, abajo a la derecha, `shadow.sm`.
- Lista de edificios (`Drawer` lateral, `panel-width.xs`) y su tarjeta de hábito, con borde `success.default` al cumplir.
- Badges de estado, siempre ícono más texto y nunca solo color: `warning` (va quedando abandonado), `danger` (crítico) y `neutral.300` (ruinas).
- Calles, autos, personas y animaciones de abandono y derrumbe.

## Accesibilidad

- Zona táctil de la casilla de cumplido: `size.44` como mínimo, con descripción para lectores de pantalla.
- No depender solo del color: sumar ícono o texto (parcela válida o inválida, estado del edificio, casilla tildada).
- Respetar "reducir movimiento" del sistema (menos partículas, sin temblores).
- Pausar las animaciones cuando la app pasa a segundo plano.
- Contrastes verificados en la sección Color.

## Restricciones

- Un solo tipo de edificio en el MVP (edificio residencial de 5 pisos).
- Nada de texto blanco sobre `brand.default`.
- Sin contornos en la escena: las formas se leen por tono.
- Interfaz: ningún componente ni valor de estilo fuera del DS (ver "Regla de origen"). "Fuera del DS" lista deuda por resolver, no excepciones. La escena de Flame queda afuera de esta restricción.

## Referencias

- `sources/brief/` (especificación completa y prototipo web descrito ahí).
- `sources/brief/Content System - Ciudad de Habitos.md`: cómo suenan los textos de la app (complementa este documento, que define cómo se ven).
- `sources/screenshots/`: capturas del lienzo (`Edificio inaugurado@2x.png`, `Etapas de obra@2x.png`, `Elementos del terreno@2x.png`). TODO: capturas del prototipo web, si se necesitan.
- Lienzo de diseño con las tres propuestas (edificio inaugurado, etapas de obra y elementos del terreno): https://claude.ai/artifact/Sx1W7xk4oQYZ4WWBekkcG4
- **Fuente del DS:** repositorio `C:/Users/manue/Desktop/Prueba-DS-AI` (tokens en `packages/tokens/tokens/`, componentes en `packages/react/src/`, ADR 0007 a 0009 sobre tokens). Archivo de Figma `XsHRYuRuzQOj7FaXZ8KbIc`; los reportes de pantalla del skill `screen-design` viven en la página "Reportes de pantallas".
