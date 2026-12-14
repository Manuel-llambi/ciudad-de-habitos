# Design system

**Última actualización:** 2026-12-11
**Origen:** Tokens del DS del proyecto, repositorio `C:/Users/manue/Desktop/Prueba-DS-AI`, carpeta `packages/tokens/tokens/` (DTCG, un archivo por colección), y uso de esos tokens en los componentes de `packages/react/src/`. La escena isométrica sale del lienzo de diseño (artboards "Edificio inaugurado", "Etapas de obra" y "Elementos del terreno"). Lo marcado como **(propuesta)** todavía no está confirmado en `decisions.md`. Desde el 2026-12-09 el DS es la fuente de los tokens de la interfaz (ver `decisions.md`).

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
- Los tokens de la interfaz salen del DS. Si hace falta un valor que el DS no tiene, se anota en "Fuera del DS" y se pide al DS antes de inventarlo.

## Color

El DS tiene dos niveles (ADR 0008 del DS): **primitivos** (rampas de 12 pasos, de 50 a 1100) y **semánticos** (roles que referencian a un primitivo). La interfaz usa siempre el rol semántico; el primitivo solo se usa donde el DS no tiene rol (ver "Fuera del DS"). En el MVP solo se usa el tema claro; el DS también define el oscuro.

### Primitivos

| Rampa | 50 | 100 | 200 | 300 | 400 | 500 | 600 | 700 | 800 | 900 | 1000 | 1100 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `primary` (naranja) | `#FFF5EE` | `#FFE8DA` | `#FED4BA` | `#FEBE94` | `#FEA161` | `#FF8A2B` | `#D67016` | `#B65B01` | `#8F4706` | `#683101` | `#4A2100` | `#2F1100` |
| `secondary` (verde copa) | `#EBFDE9` | `#DDF5DB` | `#C8E9C5` | `#B0DBAD` | `#94CB91` | `#73B96F` | `#5FAE5C` | `#468944` | `#336D31` | `#1F4F1E` | `#0F380E` | `#022202` |
| `tertiary` (agua) | `#ECF9FE` | `#DDF1F7` | `#C6E4ED` | `#ADD6E3` | `#8EC5D6` | `#7BAEBD` | `#6997A6` | `#567F8B` | `#40646F` | `#294750` | `#18323A` | `#081E24` |
| `red` | `#FFF4F2` | `#FFE7E2` | `#FFD2C9` | `#FEBBAD` | `#F99F8E` | `#EE816E` | `#E1614C` | `#D6452F` | `#A42E1C` | `#791A0C` | `#590A01` | `#3A0100` |
| `yellow` | `#FFF6E3` | `#FFEBC1` | `#FED988` | `#FFC83D` | `#E5B22E` | `#CC9D1E` | `#B38808` | `#967101` | `#765903` | `#543F03` | `#3C2B00` | `#241900` |
| `green` | `#EBFCEE` | `#DEF3E2` | `#CBE6D0` | `#B6D8BD` | `#9DC7A6` | `#7FB38C` | `#62A072` | `#2A7F47` | `#216E3C` | `#114F28` | `#053819` | `#00220B` |
| `neutral` (cálido) | `#FFF8EE` | `#FFF1DD` | `#EADFCB` | `#CFC5B8` | `#C6B8A8` | `#B5AA9C` | `#9C8A72` | `#7A6F63` | `#6B5E50` | `#48413A` | `#2B2520` | `#1A1511` |
| `pine` | `#EAFCF2` | `#DCF3E6` | `#C8E7D6` | `#B1D9C3` | `#95C8AD` | `#74B594` | `#4C9F78` | `#3E8866` | `#2B6C4E` | `#184E36` | `#083724` | `#002113` |
| `cherry` | `#FFF4EF` | `#FFE8DB` | `#FED4BD` | `#FFB48A` | `#EFA880` | `#D5936E` | `#BB7F5D` | `#9E694B` | `#7F5137` | `#5E3821` | `#442411` | `#2D1203` |
| `brick` | `#FFF4F0` | `#FFE7DD` | `#FDD4C2` | `#F4C1AA` | `#E9AA8D` | `#DC8F6B` | `#C8693A` | `#B35C30` | `#8F4620` | `#6A2F0F` | `#4D1D03` | `#320E00` |
| `soil` | `#FFF5E9` | `#F9EAD9` | `#EFDBC2` | `#E4C9A9` | `#D6B48A` | `#C9A06C` | `#AC8859` | `#917147` | `#745834` | `#543E20` | `#3C2A10` | `#261703` |
| `wood` | `#FFF5EE` | `#F9E9E0` | `#EDDACE` | `#E0C8BA` | `#D1B4A3` | `#BF9D88` | `#AD866D` | `#986C50` | `#8A5A3B` | `#5C3922` | `#412614` | `#291508` |
| `steel` | `#F4F7FA` | `#E9EDF1` | `#D9DFE4` | `#C7CFD5` | `#B2BCC4` | `#9AA7B1` | `#85919A` | `#6F7981` | `#565F66` | `#3C4349` | `#292F33` | `#161B1F` |

Más `color.white` (`#FFFFFF`) y `color.black` (`#000000`).

### Semánticos (tema claro)

| Rol | Primitivo | Hex | Uso en la app |
|---|---|---|---|
| `color.bg.default` | `white` | `#FFFFFF` | Fondo de inputs y casillas |
| `color.bg.subtle` | `neutral.50` | `#FFF8EE` | Fondos suaves |
| `color.bg.muted` | `neutral.100` | `#FFF1DD` | Fondo del mapa (lo que queda fuera del terreno), inputs deshabilitados |
| `color.bg.inverse` | `neutral.1000` | `#2B2520` | |
| `color.bg.backdrop` | (crudo) | `#181A1C` al 50 % (`#80181A1C`) | Velo detrás de un modal o de la ventana inferior; el alfa ya va en el color |
| `color.surface.default` | `white` | `#FFFFFF` | |
| `color.surface.raised` | `white` | `#FFFFFF` | |
| `color.surface.overlay` | `neutral.50` | `#FFF8EE` | Tarjetas y ventanas inferiores que flotan sobre el mapa |
| `color.text.default` | `neutral.1100` | `#1A1511` | Texto principal |
| `color.text.muted` | `neutral.800` | `#6B5E50` | Texto secundario |
| `color.text.subtle` | `neutral.700` | `#7A6F63` | Placeholders, íconos de apoyo |
| `color.text.disabled` | `neutral.400` | `#C6B8A8` | Texto deshabilitado |
| `color.text.inverse` | `white` | `#FFFFFF` | |
| `color.text.link` | `primary.700` | `#B65B01` | Enlaces |
| `color.border.default` | `neutral.200` | `#EADFCB` | Borde de inputs y botones de contorno |
| `color.border.subtle` | `neutral.100` | `#FFF1DD` | Borde de ventanas inferiores |
| `color.border.strong` | `neutral.500` | `#B5AA9C` | Hover de inputs |
| `color.border.focus` | `primary.600` | `#D67016` | Anillo de foco |
| `color.brand.default` | `primary.500` | `#FF8A2B` | Botón principal, barra de progreso, acentos |
| `color.brand.hover` | `primary.400` | `#FEA161` | |
| `color.brand.active` | `primary.300` | `#FEBE94` | |
| `color.brand.subtle` | `primary.100` | `#FFE8DA` | Botón secundario, badge de etapa, círculo de bienvenida |
| `color.brand.subtle-hover` | `primary.200` | `#FED4BA` | |
| `color.brand.on` | `neutral.1000` | `#2B2520` | Texto e íconos sobre `brand.default` |
| `color.brand.text` | `primary.700` | `#B65B01` | Texto en naranja sobre fondo claro |
| `color.brand.border` | `primary.300` | `#FEBE94` | |
| `color.brand-secondary.default` | `secondary.100` | `#DDF5DB` | (sin uso en el MVP) |
| `color.brand-secondary.hover` | `secondary.200` | `#C8E9C5` | |
| `color.brand-secondary.active` | `secondary.300` | `#B0DBAD` | |
| `color.brand-secondary.subtle` | `secondary.50` | `#EBFDE9` | |
| `color.brand-secondary.on` | `secondary.1000` | `#0F380E` | |
| `color.brand-secondary.text` | `secondary.800` | `#336D31` | |
| `color.brand-secondary.border` | `secondary.300` | `#B0DBAD` | |
| `color.success.default` | `green.700` | `#2A7F47` | Hábito cumplido, parcela válida |
| `color.success.hover` | `green.800` | `#216E3C` | |
| `color.success.subtle` | `green.50` | `#EBFCEE` | |
| `color.success.on` | `white` | `#FFFFFF` | Check y texto sobre `success.default` |
| `color.success.text` | `green.800` | `#216E3C` | |
| `color.success.border` | `green.300` | `#B6D8BD` | |
| `color.danger.default` | `red.700` | `#D6452F` | Parcela inválida, alerta fuerte |
| `color.danger.hover` | `red.800` | `#A42E1C` | |
| `color.danger.subtle` | `red.50` | `#FFF4F2` | |
| `color.danger.on` | `white` | `#FFFFFF` | Íconos sobre `danger.default` |
| `color.danger.text` | `red.800` | `#A42E1C` | Texto de error |
| `color.danger.border` | `red.300` | `#FEBBAD` | |
| `color.warning.default` | `yellow.400` | `#E5B22E` | (post-MVP) abandono leve |
| `color.warning.hover` | `yellow.500` | `#CC9D1E` | |
| `color.warning.subtle` | `yellow.50` | `#FFF6E3` | |
| `color.warning.on` | `neutral.1100` | `#1A1511` | |
| `color.warning.text` | `yellow.800` | `#765903` | |
| `color.warning.border` | `yellow.300` | `#FFC83D` | |

### Equivalencias con los tokens anteriores

| Antes | Ahora |
|---|---|
| `orange` | `color.brand.default` |
| `ink` | `color.text.default` para texto; `color.brand.on` sobre naranja |
| `inkSoft` | `color.text.muted` |
| `peach` (`#FFE3C7`) | `color.brand.subtle` (`#FFE8DA`) en la interfaz; en la pared del edificio sigue `#FFE3C7` (ver Escena) |
| `cream` | `color.surface.overlay` |
| `green` | `color.success.default` (el check pasa de `cream` a `color.success.on`, blanco) |
| `coral` | `color.danger.default` |
| `checkboxBorder` | `color.neutral.600` (ver "Fuera del DS") |
| `progressTrack` (`#F5E6D2`) | `color.neutral.200` (ver "Fuera del DS") |
| `yellow` (post-MVP) | `color.warning.default` |
| `gray` (post-MVP) | `color.neutral.300` |

### Escena: fondo y suelo

La escena usa primitivos (no roles semánticos): son materiales, no interfaz. La columna DS indica el primitivo cuando el hex coincide; sin primitivo, el hex queda como token propio de la escena.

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
| Confeti | `primary.500`, `yellow.300`, `green.700`, `red.700` y `#4F8FB0` | | Una sola vez al inaugurar |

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
- `border.strong` sobre `surface.overlay` 2,17:1: **no** llega al 3:1 de un borde de control. Por eso la casilla de cumplido usa `neutral.600` (3,16:1).
- `success.default` sobre `lotGrass` 3,53:1 y `danger.default` sobre `lotGrass` 3,14:1: alcanzan para el borde de la parcela fantasma, pero hay que sumar ícono o texto (ver Accesibilidad).
- Verificar el contraste de cualquier texto nuevo contra su fondo (mínimo 4,5:1 para texto normal, 3:1 para texto grande y bordes de controles).

## Tipografía

- Familias: `font-family.sans` = **Nunito** (con `sans-serif` de respaldo). `font-family.mono` = Roboto Mono (sin uso en el MVP).
- Tamaños (`font-size`): 12, 14, 16, 18, 20, 24, 30, 36, 48, 60.
- Pesos (`font-weight`): 400, 500, 600, 700. **No hay 800**: títulos y botones van en 700.
- Alturas de línea (`line-height`, en px): 16, 20, 24, 28, 32, 36, 44, 56, 72.

| Rol | Tamaño / alto de línea / peso | Color | Referencia en el DS |
|---|---|---|---|
| Título del mapa | 24 / 32 / 700 | `text.default` | |
| Título de ventana inferior | 20 / 28 / 700 | `text.default` | `Drawer.Title` |
| Título de tarjeta y nombre de hábito | 18 / 24 / 700 | `text.default` | |
| Botón | 16 / 24 / 700 | según variante | `Button` tamaño `lg` |
| Cuerpo | 14 / 20 / 400 | `text.default` | `Input`, `Drawer.Description` |
| Etiqueta | 14 / 20 / 700 | `text.default` | `Field.Label` |
| Texto secundario | 12 / 16 / 400 | `text.muted` | `Field.Description` |
| Porcentaje de progreso | 14 / 20 / 700 | `text.default` | |
| Badge de etapa | 12 / 16 / 700 | `text.default` | |

## Espaciado y tamaños

- `spacing` (gaps y padding): 0, 2, 4, 6, 8, 10, 12, 16, 20, 24, 28, 32, 40, 48, 56, 64, 80, 96.
- `size` (íconos, controles, avatares): 4, 6, 8, 12, 16, 20, 24, 28, 32, 36, 40, 44, 48, 56, 64, 80, 96, 128.
- `border-width`: 0, 1, 2, 4.
- `opacity`: 0, 0,05, 0,1, 0,2, 0,4, 0,6, 0,8, 1.
- Zona táctil mínima: `size.44` (por ejemplo la casilla sobre el edificio en el mapa).
- `duration` (animaciones): 0, 100, 150, 200, 300, 500 ms.
- `z-index` y `breakpoint` existen en el DS pero no aplican a Flutter en el MVP. `panel-width` (360 / 400 / 560) tampoco: en el teléfono las ventanas ocupan todo el ancho.

### Radios

| Token | Valor | Uso |
|---|---|---|
| `radius.8` | 8 | Casilla de cumplido (`Checkbox`) |
| `radius.12` | 12 | Inputs (`Input`) |
| `radius.24` | 24 | Tarjetas, modales (`Dialog`), esquinas superiores de la ventana inferior (`Drawer`) |
| `radius.full` | 9999 | Botones (todos son pill en el DS), badges, chips, barra de progreso |

También existen 0, 2, 4, 6 y 16, sin uso en el MVP.

### Sombras

Sombras de elevación del DS, en color `#181A1C` (gris oscuro). En Flutter son listas de `BoxShadow`.

| Token | Valor | Uso |
|---|---|---|
| `shadow.xs` | `0 1px 2px 0 rgba(24,26,28,0.06)` | |
| `shadow.sm` | `0 1px 3px 0 rgba(24,26,28,0.10)`, `0 1px 2px -1px rgba(24,26,28,0.08)` | Botón flotante sobre el mapa (post-MVP) |
| `shadow.md` | `0 4px 8px -2px rgba(24,26,28,0.10)`, `0 2px 4px -2px rgba(24,26,28,0.06)` | Badge del edificio |
| `shadow.lg` | `0 12px 16px -4px rgba(24,26,28,0.10)`, `0 4px 6px -2px rgba(24,26,28,0.05)` | Tarjetas sobre el mapa |
| `shadow.xl` | `0 20px 24px -4px rgba(24,26,28,0.12)`, `0 8px 8px -4px rgba(24,26,28,0.04)` | Ventana inferior y modales (`Drawer`, `Dialog`) |
| `shadow.2xl` | `0 24px 48px -12px rgba(24,26,28,0.22)` | |

Los botones no llevan sombra (el `Button` del DS no la tiene).

### Fuera del DS

Valores que la app necesita y el DS no cubre con un rol. Se usan así hasta que el DS los resuelva:

| Necesidad | Valor usado | Motivo |
|---|---|---|
| Borde de la casilla vacía | `color.neutral.600` (`#9C8A72`) | `border.strong` no llega a 3:1 sobre `surface.overlay` |
| Riel de la barra de progreso | `color.neutral.200` (`#EADFCB`) | `bg.muted` (el riel del `Meter` del DS) casi no se distingue sobre `surface.overlay` |
| Casilla de cumplido de 32 px | `size.32` | El `Checkbox` del DS mide 16, demasiado chico para tocar sobre el mapa |
| Casilla tildada en verde | `success.default` + `success.on` | El `Checkbox` del DS usa `brand.default`; en la app "cumplido" es éxito |
| Grab handle de la ventana inferior | 40×4 (`size.40` × `size.4`), `border.strong`, `radius.full` | El DS no tiene grab handle (decisión del usuario, 2026-12-09; reemplaza el 44×5 anterior). Es decorativo: el 2,17:1 de `border.strong` no aplica |
| Alto del campo de hora del formulario | `size.44`, igual que el `Input` del DS | Regla DR5 del DS: zona táctil mínima `size.44` en el teléfono (decisión del usuario, 2026-12-09). El campo de nombre también la cumple: es `DsInput`, que mide `size.44` desde que el DS subió el `Input` a ese alto (2026-12-13). El campo "¿Para qué?" es `DsTextArea`, de alto fijo `size.80` (2026-12-13) |
| Franja de duración del formulario | Métricas del `Toast` del DS: fondo `brand.subtle`, sin borde ni sombra, `radius.8`, padding `spacing.16`, separación ícono–texto `spacing.12` | El DS no tiene un componente de aviso fijo en línea (decisión del usuario, 2026-12-09) |
| Pared del edificio | `#FFE3C7` | Material de la escena; no tiene primitivo |

## Escena isométrica

- Tile de 64×32 px. Proyección: `pantalla = ((x − y) × 32, (x + y) × 16 − altura)`.
- Orden de dibujo por `x + y` (en empate, por altura).
- Luz desde arriba a la izquierda: la cara izquierda es la clara, la derecha la sombra, y las sombras proyectadas caen hacia la derecha.
- Sin contornos: la forma se lee con tres tonos por material. Sombras de contacto suaves en `neutral.1000` al 13–17 %.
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

### Estados del edificio (MVP 1)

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
- Fondo del mapa `mapBackground` (`neutral.100`), con el grosor del terreno en `mapEdgeLight` / `mapEdgeShadow` (unos 9 px de alto al tile de 64×32) y nubes decorativas.
- Árboles con forma blanda, hechos de círculos solapados con tres tonos, sin contornos. Tipos: redondo, grande, pino y cerezo (el cerezo, poco frecuente, es el único con acento cálido). Complementos: arbustos (a veces con flores), parches de flores y rocas. Una semilla fija del terreno (`MapConfig.terrainSeed`) decide tipo y posición; no depende del hábito (ver `decisions.md`).
- Estanque, caminos y calles quedan definidos en el lienzo pero fuera del MVP.
- Proporciones: copa redonda de unos 36 px de diámetro al tile de 112×56 (≈ 21 px en el juego); el pino es más alto y angosto; el árbol grande mide algo más de 1,4 veces el redondo.

## Íconos

- Set: **Lucide**, el del DS, en Flutter con el paquete `lucide_icons_flutter` (decisión del usuario, 2026-12-09; ver `decisions.md`).
- Tamaños de la escala `size` (16 y 20 en el formulario). Color según el rol del contexto (`text.subtle` para íconos de apoyo).

## Tokens en Flutter

- Fuente de verdad: `Prueba-DS-AI/packages/tokens/tokens/*.tokens.json`, que el DS compila al paquete Dart `ds_tokens`; si el DS cambia, se actualiza primero este archivo y después el código.
- Dos niveles, igual que el DS: primitivos (rampas) y roles semánticos que los referencian. Los widgets usan solo roles. Van en `lib/ui/`; los tokens de la escena, en `lib/game/`, sin imports cruzados (la escena y la interfaz se comunican por estado de Riverpod).
- `ThemeData` / `ColorScheme` (**propuesta**): `primary` = `brand.default`, `onPrimary` = `brand.on`, `primaryContainer` = `brand.subtle`, `onPrimaryContainer` = `text.default`, `secondary` = `brand-secondary.default`, `onSecondary` = `brand-secondary.on`, `surface` = `surface.overlay`, `onSurface` = `text.default`, `onSurfaceVariant` = `text.muted`, `outline` = `border.default`, `outlineVariant` = `border.subtle`, `error` = `danger.default`, `onError` = `danger.on`. `success` y `warning` van como tokens propios, fuera del `ColorScheme`.
- `TextTheme`: Nunito con los roles de la tabla de Tipografía (un `GoogleFonts.nunito(fontWeight: …)` por peso, ver `decisions.md`).
- Widgets del DS: paquete `ds_ui` (`Prueba-DS-AI/packages/ui_dart`, dependencia por ruta). Los botones del formulario de hábito son `DsButton` (desde 2026-12-11) y sus campos de nombre y "¿Para qué?" son `DsInput` y `DsTextArea` (desde 2026-12-13); ver `decisions.md`. `DsButton` pide la familia `Nunito` (`DsFontFamily.sans`), que la app empaqueta en `assets/fonts/` (400–700, OFL); el resto del texto sigue con `google_fonts`.
- Constantes de `spacing`, `size`, `radius`, `border-width`, `opacity`, `duration` y `shadow` con los nombres que genera `ds_tokens` (por ejemplo `DsRadius.r12`, `DsSpacing.s16`, `DsShadow.lg`).
- Paquete `ds_tokens` (desde 2026-12-10, ver `decisions.md`): la app consume los tokens del DS desde `Prueba-DS-AI/packages/tokens_dart` como dependencia por ruta (`path: ../Prueba-DS-AI/packages/tokens_dart` en `pubspec.yaml`), en lugar de copiarlos a mano. El paquete se genera desde los mismos `*.tokens.json`; nunca se edita desde la app.
  - Roles semánticos de color: `DsColors.light`, registrado en `buildAppTheme` como extensión del tema y leído con `context.ds` (`lib/ui/ds_theme.dart`), por ejemplo `context.ds.surfaceOverlay`.
  - Medidas con nombre del DS: constantes estáticas del paquete, `DsRadius` (`r8`, `r12`, `r24`, `full`), `DsBorderWidth` (`b1`, `b2`), `DsSpacing` (`s6`…`s24`), `DsSize` (`s4`…`s80`), `DsOpacity` (`o40`) y `DsShadow` (`xl`). Son `const`.
  - Quedan propios de la app, sin nombre del DS (asignarlos a un rol es decisión del usuario): en `AppColors`, `orange`, `ink`, `inkSoft`, `peach`, `cream`, `green`, `coral`, `checkboxBorder` y `progressTrack` (los usa la tarjeta de parcela y el `ColorScheme`); en `AppShapes`, `radiusButton`, `radiusCard` y `touchTarget` (`progressTrack` y `radiusButton` ya no los usa ningún widget desde que los botones de parcela pasaron a `DsButton`). Los estilos de texto del formulario siguen en `AppTextStyles` (extensión del tema), sin tocar los roles del `TextTheme` que usa la tarjeta de parcela. Los colores de la escena siguen en `lib/game/`.

### Adopción de ds_ui

Dónde usa la app cada widget del DS. Es la fuente que lee el DS cuando mergea un widget nuevo: busca acá las filas de ese componente con estado **pendiente** y las conecta en una rama de la app (skill `ds-connect-app` del DS). Una pieza sin fila no se conecta sola: primero se agrega la fila.

| Pieza de la app | Archivo | Componente del DS | Widget de `ds_ui` | Estado |
|---|---|---|---|---|
| Botones "Volver" y "Empezar obra" | `lib/ui/habit_form_sheet.dart` | `Button` | `DsButton` | conectado (2026-12-11) |
| Botones "Cancelar" y "Construir acá" | `lib/ui/plot_card.dart` | `Button` | `DsButton` | conectado (2026-12-11) |
| Campo del nombre | `lib/ui/habit_form_sheet.dart` | `Input` | `DsInput` | conectado (2026-12-13) |
| Campo "¿Para qué?" | `lib/ui/habit_form_sheet.dart` | `TextArea` | `DsTextArea` | conectado (2026-12-13) |
| Ventana inferior del formulario de hábito | `lib/ui/habit_form_sheet.dart` | `Drawer` | — | pendiente |
| Barra de progreso (detalle del hábito) | todavía no existe | `Meter` | — | pendiente |
| Aviso de error al guardar la casilla | `lib/ui/toast_host.dart` (todavía no existe) | `Toast` | `DsToast` | pendiente |

## Inventario de componentes

| Componente | Descripción | Estilo |
|---|---|---|
| Tarjeta de parcela | Tarjeta inferior que guía la elección de parcela; cambia de contenido según el estado (bienvenida, parcela lista, parcela inválida) y desaparece al confirmar. Reemplaza al cartel de bienvenida y a los botones sueltos | `surface.overlay`, `radius.24`, `shadow.lg`, padding `spacing.20`, abajo con margen `spacing.16`. Fila: círculo de `size.48` con ícono de `size.24` + título 18/700 `text.default` y texto 14/400 `text.muted`. Bienvenida: círculo `brand.subtle` con ícono de ubicación `text.default`, "Elegí una parcela para construir tu hábito". Válida: círculo `success.default` con check `success.on`, "Parcela lista" / "Tocá otro lugar si querés moverla.". Inválida: círculo `danger.default` con "!" `danger.on`, "Esa parcela se sale del terreno" / "Tocá un lugar más adentro para construir tu hábito.". Ver `sources/screenshots/Primera vista del terreno@2x.png`, `Parcela válida@2x.png` y `Parcela inválida@2x.png` |
| Parcela fantasma | 2×2 tiles, verde o roja según validez | Relleno `success.default` o `danger.default` con `opacity.40`, borde `border-width.2` del mismo color y, en el centro, círculo de `size.24` del mismo color con check o cruz `success.on` / `danger.on` (trazo 3 px, puntas redondeadas): no depende solo del color. En la escena se usan los tokens `plotValid` y `plotInvalid` (copias de `green.700` y `red.700`). No usar el borde punteado naranja: ese es el marcador de parcela libre (**propuesta**) |
| Botones de parcela | "Cancelar" y "Construir acá", dentro de la tarjeta de parcela | `DsButton` de `ds_ui`, `Button` del DS, tamaño `lg`: pill (`radius.full`), alto `size.44`, padding horizontal `spacing.20`, texto 16/700, sin sombra. Dos del mismo ancho, separados `spacing.12`. "Cancelar" (izquierda): variante secundaria, `brand.subtle` con texto `text.default`. "Construir acá" (derecha): variante principal, `brand.default` con texto `brand.on`. Deshabilitado: todo el botón con `opacity.40` (lo aplica `DsButton`) |
| Formulario de hábito | Ventana inferior: nombre (24), para qué (90), hora de recordatorio, duración fija de 7 días | Velo `bg.backdrop` sobre el mapa (solo pinta, no bloquea toques). `Drawer` del DS desde abajo: `surface.overlay`, borde `border-width.1` `border.subtle`, `radius.24` arriba, `shadow.xl`, padding `spacing.12` arriba y `spacing.24` a los lados y abajo, separación `spacing.16` entre bloques; grab handle de 40×4 (ver "Fuera del DS"); título 20/28/700 `text.default`. Campos con `Field`: etiqueta 14/20/700 `text.default`, `spacing.6` entre etiqueta e `Input`, `spacing.16` entre campos. Nombre: `DsInput` de `ds_ui` (desde 2026-12-13), alto `size.44`, padding horizontal `spacing.12`, `radius.12`, fondo `bg.default`, borde `border-width.1` `border.default`, foco en `border.focus` (borde y anillo interior de `border-width.1`, sin mover el contenido), hover con puntero en `border.strong`, texto 14/20/400 `text.default`, ejemplo en `text.subtle`, sin contador. Para qué: `DsTextArea` de `ds_ui` (desde 2026-12-13), alto fijo `size.80` que no crece (el texto que no entra se desplaza dentro de la caja), ancho completo, padding `spacing.8` vertical y `spacing.12` horizontal, `radius.12`, fondo `bg.default`, borde `border-width.1` `border.default`, foco en `border.focus` (borde y anillo interior de `border-width.1`, sin mover el contenido), hover con puntero en `border.strong`, texto 14/20/400 `text.default`, ejemplo en `text.subtle`, sin contador. Campo de hora: marco del `Input`, campana y reloj de `size.16` en `text.subtle`, `spacing.8` entre ícono y texto. Franja de duración: ver "Fuera del DS", calendario de `size.20` en `brand.default`, "Duración: **7 días**" 14/20 con "7 días" en 700. Error al guardar: estilo `Field.Error` del DS, fila con `spacing.6`, ícono `circle-x` de `size.16` y texto 12/16/400, los dos en `danger.text`, arriba de los botones. Botones: `DsButton` de `ds_ui`, `Button` `lg` (alto `size.44`, padding horizontal `spacing.20`, pill, sin sombra, texto 16/24/700), dos del mismo ancho separados `spacing.12`; "Volver" Outline (`bg.default`, borde `border-width.1` `border.default`, texto `text.default`) y "Empezar obra" Primary (`brand.default`, texto `brand.on`). Deshabilitado: todo el botón con `opacity.40`, sin colores propios (lo aplica `DsButton`) |
| Badge del edificio | Casilla de cumplido + nombre, flota debajo de la parcela | Pill `surface.overlay` con `shadow.md`; su borde superior, centrado en horizontal, queda 8 px de pantalla debajo de la esquina sur (inferior) de la parcela, con cualquier zoom; alto `size.56` (la zona táctil de la casilla, de 56×56); casilla de `size.32` (`radius.8`) con `spacing.12` de aire arriba, abajo y a la izquierda (dentro de la zona táctil); `spacing.12` entre casilla y nombre; `spacing.20` a la derecha; nombre 14/20/700 en una línea, cortado con "…"; ancho según el nombre, máximo 240; sin badge de etapa (decisiones del usuario, 2026-12-10 y 2026-12-11) |
| Casilla de cumplido | Marca el día | Caja de `size.32` con `radius.8`. Vacía: borde `border-width.2` `neutral.600` sobre `bg.default`. Tildada: fondo `success.default`, sin borde, check Lucide `check` de `size.20` en `success.on`, centrado. Al pasar de vacía a tildada, "pop": escala 1 → 1,15 → 1 en `duration.200` (pico a la mitad), centrada en la caja y sin mover el layout; sin "pop" al montar ni al destildar. Deshabilitada (hábito completado otro día): la caja con `opacity.40`, el nombre sin atenuar; el toque no hace nada |
| Aviso de error | Avisa que no se pudo guardar el día | `DsToast` de `ds_ui` (`Toast` del DS), tipo Danger; el estilo lo pone `DsToast` (`surface.overlay`, borde `border-width.1` `border.default`, `radius.8`, `shadow.lg`, padding `spacing.16`, ícono `circle-x` de `size.20` en `danger.text`, título 14/20/600 y descripción 14/20/400 `text.muted`). Sin botón de cerrar ni acción. Abajo, centrado, dentro del área segura, con margen `spacing.16`; se va solo a los 4 s; uno por vez (uno nuevo reemplaza al anterior). No bloquea los gestos del mapa. Texto: banco de mensajes 7.9 |
| Badge de etapa | Nombre del estado del edificio | Pill `brand.subtle`, ícono de `size.16` en trazo `text.default`, texto 12/700. Estado 0 "Parcela marcada": ícono Lucide `flag` |
| Barra de progreso | Días cumplidos sobre 7 | Como el `Meter` del DS: continua (no por pasos), alto `size.8`, `radius.full`, relleno `brand.default` sobre `neutral.200`, sin borde, porcentaje al lado (14/700) |
| Detalle del hábito | Panel inferior: nombre, motivo, hora, barra de 7 días, estado actual | Igual que el formulario (`Drawer`); si el hábito está cumplido hoy, el borde pasa a `success.default` |
| Título del mapa | Nombre de la ciudad y la fecha actual | Arriba a la izquierda, sobre tarjeta `surface.overlay` con opacidad 0,92 para asegurar contraste; nombre 24/700, fecha 14/400 `text.muted` |
| Panel de pruebas | Solo en desarrollo | Sin estilo de producto (componentes por defecto del tema) |

Nota: el spec describe una "barra de 7 días" y el DS define barras continuas. Hasta confirmar lo contrario, la barra es continua y se rellena en múltiplos de 1/7.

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
- Ningún valor de interfaz fuera de los tokens del DS, salvo los listados en "Fuera del DS".

## Referencias

- `sources/brief/` (especificación completa y prototipo web descrito ahí).
- `sources/brief/Content System - Ciudad de Habitos.md`: cómo suenan los textos de la app (complementa este documento, que define cómo se ven).
- `sources/screenshots/`: capturas del lienzo (`Edificio inaugurado@2x.png`, `Etapas de obra@2x.png`, `Elementos del terreno@2x.png`). TODO: capturas del prototipo web, si se necesitan.
- Lienzo de diseño con las tres propuestas (edificio inaugurado, etapas de obra y elementos del terreno): https://claude.ai/artifact/Sx1W7xk4oQYZ4WWBekkcG4
- **Fuente del DS:** repositorio `C:/Users/manue/Desktop/Prueba-DS-AI` (tokens en `packages/tokens/tokens/`, componentes en `packages/react/src/`, ADR 0007 a 0009 sobre tokens). Archivo de Figma `XsHRYuRuzQOj7FaXZ8KbIc`; los reportes de pantalla del skill `screen-design` viven en la página "Reportes de pantallas".
- Design System anterior en Claude (proyecto "App de habitos"): `Design System - Ciudad de Habitos.md`. Reemplazado por el DS el 2026-12-09.
