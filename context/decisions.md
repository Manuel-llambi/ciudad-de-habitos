# Decisiones permanentes

**Última actualización:** 2026-12-09

| Fecha | Decisión | Motivo | Estado |
|---|---|---|---|
| 2026-12-06 | Stack: Flutter (estable) + Flame + Riverpod, con `flame_riverpod` como puente | Render propio y consistente, motor 2D integrado, una sola base para app y ciudad (ver guía técnica) | Vigente |
| 2026-12-06 | Capas en `lib/`: `domain/` (Dart puro), `data/` (guardado local), `game/` (escena Flame), `ui/` (widgets) | Separar lógica, persistencia, escena e interfaz | Vigente |
| 2026-12-06 | El estado del edificio se **calcula** a partir de las fechas cumplidas; nunca se guarda la etapa | Una sola fuente de verdad; función pura testeable sin pantalla | Vigente |
| 2026-12-06 | Se guarda solo: hábito (nombre, motivo, hora, parcela, semilla) y lista de fechas cumplidas | Estado mínimo; todo lo demás se deriva | Vigente |
| 2026-12-06 | MVP con construcción acelerada: 7 días cumplidos completan el edificio (estados 0 a 7) | Validar el gancho en una semana | Vigente |
| 2026-12-06 | El día cambia a la medianoche local del dispositivo | Definición única de "hoy" | Vigente |
| 2026-12-06 | Aleatoriedad con semilla guardada con el hábito | El terreno se ve igual al reabrir | Reemplazada para el terreno (ver 2026-12-07); la semilla del hábito queda para detalles propios del hábito |
| 2026-12-06 | Proyección isométrica con tile de 64×32 px: `pantalla = ((x − y) × 32, (x + y) × 16 − altura)`; orden de dibujo por `x + y` | Misma fórmula que el prototipo web | Vigente |
| 2026-12-06 | Orden de trabajo: el dominio puro con tests va primero (antes que el mapa) | Probar la regla de construcción sin depender de la escena | Vigente |
| 2026-12-06 | Rectángulos de color como placeholders hasta tener el arte | No bloquear el desarrollo por los assets | Vigente |
| 2026-12-06 | Guardado local: `shared_preferences` + JSON detrás de un `HabitRepository` (alternativa: `drift`) | Más simple para un solo hábito; la interfaz permite cambiarlo | Vigente (confirmada por el usuario el 2026-12-08) |
| 2026-12-07 | Estilo visual: un solo color característico (naranja `#FF8A2B`), texto sobre naranja en tinta `#2B2520` (nunca blanco), tipografía Nunito, radios 9/14/22/pill, sombras cálidas sin bordes duros. Tokens en `context/design-system.md` | Semántica suave, amigable y minimalista; el blanco sobre naranja no pasa contraste AA | Reemplazada por la adopción del DS (ver 2026-12-09); siguen vigentes el naranja, Nunito y nada de blanco sobre naranja |
| 2026-12-07 | Tokens de la escena (suelo, vegetación, agua y piedra, fondo del mapa) y materiales del edificio definidos en `context/design-system.md`; reemplazan los verdes placeholder de `TerrainPlaceholder` | Cierra el paso previo a la feature "Terreno y árboles con semilla fija" | Vigente |
| 2026-12-07 | Edificio del MVP: un solo tipo, residencial de 5 pisos, pared durazno y techo naranja a dos aguas | Cumple "un solo tipo de edificio"; el techo naranja refuerza el color característico | Vigente |
| 2026-12-07 | Estados del edificio 0 a 7 mapeados a las etapas del lienzo (0 parcela marcada, 1 excavación, 2 cimientos, 3 estructura, 4 tercer piso, 5 quinto piso, 6 techo y vidrios, 7 inaugurado); base de parcela 128×64 px y altura máxima de encuadre de 128 px al tile de 64×32 | Define encuadre y base comunes para que las transiciones no salten | **Propuesta, pendiente de confirmar** |
| 2026-12-07 | Barra de progreso continua (no por pasos), rellena en múltiplos de 1/7, con porcentaje | El Design System la define continua; el spec habla de "barra de 7 días" | **Pendiente de confirmar** |
| 2026-12-07 | Amarillo `#FFC83D` y gris `#CFC5B8` propuestos para los badges de estado (post-MVP) | Faltaban los tonos exactos en el Design System | **Propuesta, pendiente de confirmar** |
| 2026-12-07 | Semilla del terreno fija en el código (`MapConfig.terrainSeed`) y generador de números propio (no `dart:math` `Random`) | Los árboles existen antes de crear el hábito; la secuencia de `Random` puede cambiar entre versiones del SDK | Vigente |
| 2026-12-07 | Un elemento del terreno se retira de la parcela si su círculo (base y radio) se superpone con el cuadrado 2×2 | Ninguna copa invade la obra | Vigente |
| 2026-12-08 | Cartel de bienvenida y botones de parcela unificados en una tarjeta inferior (tarjeta de parcela) con textos nuevos; ícono de la parcela fantasma como círculo con check o cruz `cream`; botón principal deshabilitado en `progressTrack` / `inkSoft` | Pantallas del usuario en `sources/screenshots/`; la interfaz no salta de lugar entre estados | Vigente; colores, ícono y botón deshabilitado pasan a los tokens del DS (ver 2026-12-09) |
| 2026-12-08 | Nunito vía `google_fonts` (descarga en tiempo de ejecución) y permiso `INTERNET` en el manifest de release | Sin archivos de fuente que mantener; sin red cae a la fuente del sistema. Los tests usan un `TextTheme` base | Vigente |
| 2026-12-08 | Los roles tipográficos se definen en el tema con un `GoogleFonts.nunito(fontWeight: …)` por peso; los widgets toman el rol y solo cambian el color, nunca el peso ni el tamaño | `google_fonts` nombra la familia con el peso (`Nunito_regular`); cambiar el peso con `copyWith` da negrita sintética. Detectado en el A55 | Vigente |
| 2026-12-09 | Se adopta completo el DS de `C:/Users/manue/Desktop/Prueba-DS-AI` (`packages/tokens/tokens/`): colores en dos niveles (primitivos y roles semánticos), escala tipográfica 12–60 con pesos 400–700 (sin 800), radios 8/12/24/full (botones pill), sombras de elevación `shadow.xs`–`2xl` del DS (grises, ya no cálidas) y escalas de `spacing` y `size`. La interfaz usa roles semánticos; las excepciones quedan en "Fuera del DS" de `context/design-system.md`. Los tokens de la escena siguen siendo propios y referencian primitivos del DS cuando el hex coincide | Pedido del usuario: una sola fuente de tokens compartida con Figma y la librería del DS | Vigente |

## No se delega a la IA

- TODO: definir qué decisiones o tareas quedan siempre en manos del usuario (por ejemplo, aprobar cambios de alcance, elegir el arte, decidir el paso posterior al MVP).
