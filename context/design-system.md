# Design system

**Última actualización:** 2026-12-07

## Voz y tono

- Textos de interfaz en español rioplatense, cercano y breve, como en el brief ("Tocá el terreno para elegir dónde construir", "Construir acá", "Cancelar").
- TODO: confirmar el idioma y el tono definitivos de la interfaz.

## Principios

- La ciudad es la protagonista: ocupa la pantalla completa y la interfaz flota por encima (ventanas y paneles inferiores).
- El avance tiene que verse cada día: cada día cumplido produce un cambio visible y una animación corta.
- No castigar: fallar un día frena la obra, nunca la hace retroceder.

## Color

- Parcela válida: verde. Parcela inválida: rojo.
- TODO: paleta completa y tokens de color.

## Tipografía

- TODO.

## Espaciado

- TODO.

## Escena isométrica

- Tile de 64×32 px. Proyección: `pantalla = ((x − y) × 32, (x + y) × 16 − altura)`.
- Orden de dibujo por `x + y` (en empate, por altura).
- Los 8 estados del edificio comparten encuadre y base para que las transiciones no salten. TODO: definir la base y la altura máxima antes de dibujar.
- Hasta tener arte: rectángulos de color como placeholders.

## Tokens

- TODO.

## Inventario de componentes

| Componente | Descripción |
|---|---|
| Cartel de bienvenida | Invita a tocar el terreno en la primera apertura |
| Parcela fantasma | 2×2 tiles, verde o roja según validez |
| Botones de parcela | "Construir acá" y "Cancelar" |
| Formulario de hábito | Ventana inferior: nombre (24), para qué (90), hora de recordatorio, duración fija de 7 días |
| Badge del edificio | Casilla de cumplido + nombre, flota sobre la parcela |
| Detalle del hábito | Panel inferior: nombre, motivo, hora, barra de 7 días, estado actual |
| Título del mapa | Nombre de la ciudad y la fecha actual |
| Panel de pruebas | Solo en desarrollo |

## Accesibilidad

- Zona táctil de la casilla de cumplido: 44×44 px como mínimo, con descripción para lectores de pantalla.
- No depender solo del color: sumar ícono o texto.
- Respetar "reducir movimiento" del sistema (menos partículas, sin temblores).
- Pausar las animaciones cuando la app pasa a segundo plano.

## Restricciones

- Un solo tipo de edificio en el MVP.

## Referencias

- `sources/brief/` (especificación completa y prototipo web descrito ahí).
- `sources/screenshots/`: TODO, capturas del prototipo web o referencias visuales.
- TODO: link a Figma, si existe.
