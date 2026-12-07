# Ciudad de Hábitos: mecánicas y especificaciones

Estado: prototipo interactivo v4 (mapa navegable, 5 tipos de edificio, calles, hora real, vida urbana, casilla de cumplido en lista y en el mapa, panel flexible, abandono y derrumbe total).
Complementa el análisis de mercado (`Mercado de Apps de Hábitos.md`), que identifica la oportunidad: reemplazar la racha binaria que vuelve a cero por una consistencia elástica y visual.

## Decisiones confirmadas

- **Derrumbe total a los 21 días seguidos sin cumplir.** Se mantiene tal como está en el prototipo: el edificio en construcción cae por completo y quedan escombros.
- **Modo pausa o vacaciones: se deja para más adelante.** No forma parte de esta versión ni del prototipo. Queda registrado como pendiente futuro (sección 12).
- **Cumplir desde el badge del mapa**: incluido en el prototipo (sección 4).
- **Casilla de cumplido** en lugar de botón "Cumplí hoy", y **panel flexible** con la ciudad visible: incluidos (sección 5).

## 1. Concepto y gancho emocional

Cada hábito es un **edificio** que se construye muy de a poco dentro de una **ciudad compartida**. Cumplir el hábito cada día hace avanzar la obra. No cumplir **frena** la obra y, si la ausencia se prolonga, la obra se **abandona de a poco**. Solo después de **21 días seguidos sin cumplir** el edificio en construcción se derrumba por completo (ver sección 3). Un día o una semana fallida no destruyen nada: la obra se frena, se ve descuidada y se recupera al volver.

- Lo que se ve crecer es el cumplimiento acumulado, no la racha.
- Cuantos más hábitos y más avanzados, más viva se ve la ciudad (calles, autos, personas).
- La ciudad refleja el momento real del día del usuario (mañana, tarde, noche).

## 2. Modelo de datos del hábito

| Campo | Detalle |
|---|---|
| Nombre | Texto, máx. 24 caracteres |
| Para qué (motivo) | Texto libre, máx. 90 caracteres. Se muestra en la tarjeta para recordarlo en los días flojos |
| Hora del recordatorio | Hora del día (ej. 21:30) |
| Duración del acompañamiento | 21 días, 66 días (ideal, por defecto), 3 meses, 6 meses, 1 año o para siempre |
| Tipo de edificio | Se asigna **al azar** al crear el hábito (sorpresa para el usuario) |
| Parcela | 2×2 tiles elegida por el usuario en el mapa |
| Días cumplidos (`d`) | Contador acumulado. Solo baja si el usuario deshace el cumplido del mismo día |
| Energía de la obra (`v`) | Valor 0–1 que sube y baja según se cumpla o no |
| Días seguidos sin cumplir (`gap`) | Se suma cada día sin cumplir y vuelve a 0 al cumplir. Determina el abandono y el derrumbe |
| Estado de caída (`fall`) | Ninguno, pendiente (se derrumbó mientras el usuario no estaba), derrumbándose o en escombros |

**Meta de referencia (`pace`)**: la duración elegida; para "para siempre" se usa 90 días como ritmo de obra. El progreso de obra es `p = d / pace`. Pasada la meta el edificio queda inaugurado y el hábito pasa a **modo mantenimiento** (un edificio inaugurado no se abandona ni se derrumba).

## 3. Progreso, energía, abandono y derrumbe

- **Progreso (`d`, `p`)**: solo sube con el paso de los días. Determina cuánto está construido el edificio y las calles que lo conectan.
- **Energía (`v`)**: cumplir el día suma +0,4 (tope 1). Día sin cumplir resta 0,3 (piso 0,06).
  - 0,7 o más: obra a pleno (todos los obreros activos, grúa y camiones normales).
  - 0,4 a 0,7: obra lenta.
  - 0,15 a 0,4: obra frenada (pocos obreros, otros durmiendo "z z").
  - Menos de 0,15: obra en pausa (grúa parada, sin camiones, obreros descansando).
  - Menos de 0,3: aparece una nube de lluvia sobre la obra.
  - Los colores de la obra se desaturan cuando la energía baja. Se recuperan al volver a cumplir.
- **Cumplir y deshacer**: el cumplido del día es una casilla que se tilda y se destilda.
  - Tildar suma un día, suma 0,4 de energía y pone `gap` en 0.
  - Destildar el mismo día resta ese día y devuelve energía y `gap` a su valor anterior, para corregir errores de toque.

### Abandono progresivo (días seguidos sin cumplir)

Solo aplica a edificios **en construcción**. El deterioro es continuo, se mide con un nivel de ruina `r` (0 a 1) que depende de `gap`:

- Hasta 2 días sin cumplir no hay señales de abandono (solo se frena la obra por energía).
- Desde el **día 3** empieza el deterioro: `r` arranca en 0,12 y sube linealmente hasta 1 en el día 21.
- Qué se ve a medida que `r` sube:
  - **Obreros**: cada vez menos activos. Con `r` mayor a 0,8 no queda nadie.
  - **Basura y desorden** en la parcela: bolsas, cajones, tablas y papeles, con más cantidad cuanto mayor es `r`.
  - **Yuyos** que crecen en la parcela (desde `r` mayor a 0,3).
  - **Fachada sucia**: se oscurece con manchas.
  - **Grietas** en las paredes de los pisos construidos.
  - **Ventanas tapadas con tablones** (desde `r` mayor a 0,3) y **ventanas rotas** (desde ~0,5).
  - **Sin luces** de noche: las ventanas se apagan a medida que `r` crece.
  - Sin camiones, sin movimiento de grúa y nube de lluvia por la energía baja.
  - Menos aporte a la vida de la ciudad (hasta –70%).
- En el badge aparece una advertencia `⚠ días/21`. En la tarjeta del panel se muestra un mensaje en rojo, una barra de días sin cumplir y cuántos días quedan.
- **Recuperación**: al cumplir, `gap` vuelve a 0, los obreros regresan y el edificio se limpia gradualmente (en unos segundos). No se pierde nada de lo construido.

### Derrumbe total (decisión confirmada)

- **Límite: 21 días seguidos sin cumplir.** Al llegar a ese límite el edificio en construcción **se derrumba por completo**. No hay derrumbe parcial. Razones del número:
  - Es lo bastante largo como para cubrir un viaje, una gripe o una semana mala sin castigar al usuario (la investigación sobre formación de hábitos indica que faltar un día suelto no rompe el proceso).
  - Es lo bastante corto como para que el edificio abandonado signifique algo y haya consecuencia real.
  - Coincide con la duración mínima de acompañamiento (21 días) y da tres semanas completas de deterioro visible.
  - Es un valor único y fácil de ajustar (`COLLAPSE_DAYS`).
- **Cuándo ocurre**: el derrumbe se **registra** en el momento en que se cumplen los 21 días, aunque la app esté cerrada. Pasa a estado "pendiente".
- **Cuándo se ve**: la **animación se muestra solo la primera vez que el usuario abre la app** después de cumplido el límite. Mientras tanto el edificio permanece en su peor estado de abandono. Si hay varios pendientes, se reproducen de a uno.
- **Animación (unos 5,5 s)**: la cámara se centra en el edificio, tiembla, los pisos superiores caen primero, hay nubes de polvo, escombros que saltan y un aviso "«Hábito» se derrumbó: pasaron 21 días sin cumplir". Vibración corta del dispositivo si está disponible.
- **Después**: quedan **escombros** en la parcela (pilas de hormigón y ladrillo, hierros, tablas, restos de pared y yuyos). La cantidad de escombros depende de cuánto estaba construido. La platea de cimientos queda. Las calles ya construidas **no retroceden**.
- **Reconstruir**: la tarjeta del edificio caído muestra "🔨 Reconstruir". Retira los escombros y empieza una obra nueva (día 0, tipo de edificio nuevo al azar) en la misma parcela. Las calles previas se conservan y no se vuelven a construir.
- Un hábito derrumbado no permite tildar el cumplido hasta que se reconstruye.
- **Avisos recomendados en producción** (notificaciones): día 3 (empieza a verse abandonado), día 14, día 18 y día 20 ("mañana se derrumba").

## 4. Mapa y navegación

- Mapa isométrico de **30×30 tiles**, a pantalla completa.
- **Arrastrar** para moverse; **pellizco o rueda** para zoom (0,22× a 2,6×). Con poco zoom se simplifican detalles (ventanas, flores) para mantener fluidez.
- **Estado inicial (primera vez)**: terreno verde vacío con árboles (redondos y pinos), rocas y flores. Un cartel invita a tocar el terreno para elegir dónde construir.
- Elegir parcela: tocar el terreno muestra una parcela fantasma 2×2 con un pin. Verde si es válida, roja si está ocupada. Se puede mover tocando otro lugar. Botón "Construir acá" y "Cancelar".
- Reglas de parcela: dentro del mapa, sin solaparse con otra obra ni con calles, con **al menos 1 tile de separación** entre parcelas (para que pasen las calles).
- Al confirmar se abre el formulario de hábito. La parcela queda marcada (estacas, cinta y cartel) y se retiran los árboles del lugar.
- Tocar un edificio selecciona el hábito, abre el panel y centra la cámara sobre él.

### Badge del edificio (con cumplido rápido)

El badge flota sobre cada parcela y permite **cumplir el hábito del día directamente desde el mapa**:

- **Casilla** a la izquierda del nombre. El borde de la casilla toma el color de la energía de la obra (verde, amarillo o rojo). Al tildarla se rellena de verde con un check y hace un pequeño rebote.
- **Zona táctil de 44×44 px** alrededor de la casilla, más grande que el badge, para no fallar el toque. Tocar el resto del badge selecciona el hábito y abre el panel.
- Tildar desde el badge dispara lo mismo que desde la lista: camión de obra, "+1 día", polvo y vibración corta. Se puede destildar el mismo día. La lista y el badge siempre están sincronizados.
- **Zoom alejado**: con poco zoom (vista general) la casilla se muestra solo en el edificio seleccionado, para evitar que los badges se amontonen. Los demás muestran el punto de energía.
- **Advertencia de abandono**: si el hábito lleva 3 días o más sin cumplir, el badge muestra el borde en rojo y `⚠ días/21`.
- **Derrumbado**: el badge muestra 🏚️ y no tiene casilla.

## 5. Interfaz

Pensada para móvil (según el wireframe de referencia).

### Elementos fijos

- **Arriba a la izquierda**: nombre de la ciudad editable (placeholder "Nombre de la ciudad") y una línea con día, cantidad de edificios y hora actual.
- **Centro**: la ciudad a pantalla completa.
- **Abajo a la derecha**: botón flotante "＋ Crear hábito". Se oculta cuando el panel está abierto o se está eligiendo una parcela.

### Panel desplegable "Ver mis edificios"

El panel es **flexible**: el usuario decide cuánto espacio le da a la ciudad y cuánto a la lista.

- **Tres posiciones de referencia**, con imán al soltar si queda cerca:
  - **Cerrado**: solo se ve el encabezado (74 px).
  - **Medio** (~46% de la altura): **deja la ciudad visible arriba** para compararla con la lista.
  - **Completo** (~92%): la lista ocupa casi toda la pantalla.
- **Arrastre libre**: se estira o se achica con el dedo desde el asa y puede quedar en cualquier altura intermedia. Un gesto rápido (flick) proyecta hacia la posición siguiente.
- Un toque en el asa alterna entre cerrado y medio.
- Al abrirse, la cámara se desplaza para que la ciudad y el edificio seleccionado queden en el área visible arriba. Ese desplazamiento sigue la altura del panel mientras se arrastra.
- Tocar un edificio o un badge abre el panel en la posición media. Si el panel está en completo, "Ver en el mapa" lo baja a la posición media.
- El contenido del panel se desplaza dentro de su altura visible.

### Contenido del panel

- Una línea de **movimiento de la ciudad** (autos, personas, aves) y un botón "＋ Crear hábito nuevo".
- Una **tarjeta por hábito**:
  - **Casilla de cumplido de hoy** a la izquierda del nombre: es la acción principal y la única de registro. Al tildarla la tarjeta marca un borde verde y la obra avanza. Se puede destildar el mismo día para deshacer.
  - Tipo de edificio (emoji), nombre y etapa de obra.
  - Texto con tipo, día X de la meta y estado de energía.
  - Barra de progreso.
  - Si hay abandono (3 días o más sin cumplir): mensaje en rojo con los días sin cumplir y los que quedan antes del derrumbe, y una barra roja de avance hacia el límite.
  - Motivo y recordatorio (solo en la tarjeta seleccionada).
  - Un enlace discreto **"📍 Ver en el mapa"**, sin relleno de botón, que centra la cámara en el edificio.
  - **Edificio derrumbado**: la casilla se reemplaza por 🏚️, la etapa dice "Escombros", la tarjeta cambia de color y aparece el enlace **"🔨 Reconstruir"**.
  - **Derrumbe pendiente**: la casilla queda deshabilitada con el aviso "se derrumba al abrir la app".

## 6. Los 5 tipos de edificio (asignación aleatoria)

| Tipo | Pisos | Rasgos | Grúa torre |
|---|---|---|---|
| Torre de oficinas | 10 | Fachada de vidrio, techo plano con equipos y antena, bandera | Sí |
| Edificio residencial | 5 | Ladrillo, techo a dos aguas | Sí |
| Fábrica | 2 | Techo en dientes de sierra, chimenea con humo | No |
| Torre escalonada | 8 | Tres niveles que se angostan, remate piramidal dorado con antena | Sí |
| Casa quinta | 2 | Techo a dos aguas, chimenea con humo, jardín | No |

## 7. Etapas de construcción (en % de la meta)

La obra es deliberadamente lenta. Con una meta de 66 días, 1% equivale a unos 0,66 días.

| Etapa | Rango de `p` | Qué se ve |
|---|---|---|
| Parcela marcada | 0–5% | Estacas con banderines, cinta, cartel de obra, 1 obrero, camioneta |
| Excavación | 5–14% | Pozo que se profundiza, excavadora cavando, montículos de tierra, cerco, camiones volquete |
| Cimientos | 14–24% | Armadura de hierro, platea de hormigón que llena el pozo, camiones mezcladores |
| Columnas y vigas | 24–32% | Estructura de columnas y vigas de acero, aparece la grúa en los edificios altos |
| Pisos | 32–84% | Los pisos suben de a fracciones. Andamios, obrero martillando arriba, columnas del siguiente piso, ventanas sin vidrio |
| Techado | 84–92% | Cada tipo arma su techo. Se retira la grúa. Se colocan los vidrios |
| Terminaciones y jardín | 92–100% | Puerta con toldo, canteros, farolas, camino de baldosas, bandera, pasto. Se retira el cerco |
| Inaugurado | 100% | Confeti y fuegos artificiales (una vez). Pasa a mantenimiento |

### Señales de avance continuas

- **Obreros**: sube de 1 a 8 según el progreso (`1 + floor(p × 9)`, máx. 8). Caminan por la parcela y evitan el edificio. Uno trabaja arriba con martillo.
- **Cabina de obra**: aparece desde ~8%.
- **Materiales apilados**: arena, caños, ladrillos y baldosas según la etapa, con más pilas a medida que suman días.
- **Camiones**: pickup, volquete, mezclador y camión con materiales según la etapa. Llegan, descargan con polvo y se van. Cada vez que se tilda el cumplido llega uno. También llegan solos cada 10 a 16 s, más seguido con el progreso. Con energía baja o con abandono dejan de venir.
- **Polvo** al subir cada piso.
- **Edificio terminado**: 2 personas con ropa de calle (no de obra) en el jardín.

## 8. Calles

- **Trazado automático** al crear cada hábito:
  - El primer edificio recibe un camino corto de tierra (3 tiles).
  - Cada edificio nuevo se conecta a la red existente o a un edificio previo con el camino más corto (Dijkstra, prefiere reutilizar calles y los trazos rectos, evita parcelas).
- **Construcción gradual**, atada al progreso del edificio que originó el tramo:
  - **Tierra**: empieza en ~10% de `p` y termina en ~60%. Crece tile por tile con surcos.
  - **Asfalto**: empieza en ~55% y termina en ~97%. Gris con línea central discontinua y farolas.
- Una **niveladora** (tierra) o una **apisonadora** (asfalto) trabaja en el frente de obra con conos y un obrero, mientras el edificio responsable tenga energía y no esté abandonado.
- Los árboles sobre una calle desaparecen cuando se abre.
- Las calles **nunca retroceden**, ni siquiera cuando el edificio se derrumba o se reconstruye (se recuerda el progreso máximo alcanzado).

## 9. Horario real del usuario

- El ciclo diario usa la **hora local del dispositivo**, que coincide con la zona horaria del usuario.
- Fases:
  - Noche: 20:30 a 5:30.
  - Amanecer: 5:30 a 7:30, con tinte cálido.
  - Mañana: hasta 12:00.
  - Tarde: 12:00 a 18:30.
  - Atardecer: 18:30 a 20:30, con tinte naranja.
- Qué cambia con la hora:
  - **Cielo**: degradé según la fase, sol en arco durante el día, luna y estrellas de noche.
  - **Iluminación general**: más oscura de noche, con tinte azulado.
  - **Luces**: se encienden las ventanas desde el atardecer, las farolas de las calles asfaltadas y los faros de los autos. Los edificios abandonados tienen cada vez menos ventanas encendidas.
  - **Actividad**: de noche hay 75% menos de obreros (turno terminado), menos autos (–55%), menos personas (–60%) y sin aves.
- En el prototipo se puede forzar la hora con un control deslizante, atajos de mañana, tarde, atardecer y noche, o volver a la hora real.
- **Pendiente para producción**: hoy los horarios de amanecer y atardecer son fijos. Con la ubicación del usuario se podrían calcular los reales según latitud y estación del año.

## 10. Vida de la ciudad (movimiento según la cantidad de edificios)

Un **índice de vida** suma el aporte de cada edificio: inaugurado cuenta 1, casi terminado 0,9, en obra `0,2 + 0,5 × p`. Un edificio abandonado aporta menos (hasta –70% según el nivel de ruina) y uno derrumbado aporta 0.

| Elemento | Cuántos | Condición |
|---|---|---|
| Autos | hasta 16 (índice × 2,2) | Solo sobre asfalto terminado (como máximo un auto cada 3 tiles). Giran en cruces |
| Personas caminando | hasta 28 (índice × 3,2) | Sobre calles de tierra o asfalto terminadas |
| Aves | de 2 a 8 (2 + índice × 0,8) | Solo de día |

Todos disminuyen de noche (ver sección 9).

## 11. Estados del prototipo (para revisar el avance)

El botón "🧪 Estados" salta a 11 momentos:

1. Estado inicial: terreno vacío, verde y con árboles.
2. Parcela marcada: estacas y badge.
3. Excavación (día 5): pozo, excavadora y camiones de tierra.
4. Cimientos y vigas (día 16).
5. Subiendo pisos (día 32): grúas, andamios, más obreros.
6. Calles de tierra (día 46): primeros caminos y un hábito con energía baja.
7. Primer asfalto (día 60): tramos asfaltados, apisonadoras y una obra en pausa.
8. Ciudad madura: edificios inaugurados, asfalto, autos y gente.
9. Abandono progresivo: cinco obras con 3, 8, 13, 18 y 20 días sin cumplir. Sirve para ver cada nivel de deterioro y probar el paso al derrumbe.
10. Derrumbe al abrir la app: un edificio ya pasó los 21 días y se derrumba apenas carga el estado, como si el usuario abriera la app por primera vez.
11. Con escombros: un edificio derrumbado y la opción de reconstruir.

Controles extra: "Cumplir todos hoy", "Día siguiente" (los que no cumplieron pierden energía y suman un día sin cumplir), "+7 días" y "+30 días" (88% de cumplimiento aleatorio), "😴 +5 días sin cumplir" (nadie cumple) y "📲 Reabrir la app" (simula cerrar y volver a abrir: dispara los derrumbes pendientes).

## 12. Decisiones y pendientes abiertos

- **Modo pausa / vacaciones (pendiente para más adelante)**: decisión tomada de dejarlo fuera por ahora. Congelaría los días sin cumplir y el abandono durante viajes o enfermedades. Mientras no exista, el derrumbe total a los 21 días se aplica sin excepciones. Conviene retomarlo antes de lanzar, porque es el principal atenuante del derrumbe y casi ninguna app del mercado lo ofrece (ver análisis de mercado).
- **Validar el límite de 21 días** con usuarios: si resulta justo o demasiado duro. Alternativa a evaluar más adelante: escalar el límite según la duración elegida (por ejemplo, un tercio de la meta con mínimo de 14 días).
- **Tensión con el principio "no empezar de cero"**: el derrumbe es la única consecuencia fuerte del sistema. Mitigaciones actuales: umbral largo, avisos previos, derrumbe solo para obras en construcción y reconstrucción en la misma parcela con las calles conservadas. Falta decidir si al reconstruir se debería recuperar parte del avance.
- **Escombros**: hoy quedan hasta que el usuario reconstruye. Alternativa: que el terreno se vaya limpiando solo con el tiempo y vuelva a ser parcela libre.
- **Cumplir desde el mapa**: ya incluido en el prototipo (sección 4). Falta validar en dispositivos reales la zona táctil, la convivencia con el arrastre del mapa y el comportamiento con muchos badges juntos. También es compatible con registrar desde notificación o widget.
- **Ajuste de ritmos**: los porcentajes de cada etapa están pensados para que haya señales visibles de avance casi a diario. Hay que validar con usuarios si 66 días de obra se siente lento o motivante.
- **Tope de edificios**: el mapa admite más hábitos, pero hay que decidir un máximo razonable y qué pasa con los hábitos inaugurados (mantenimiento visible, archivo, o "barrio" nuevo).
- **Calles**: se trazan solas; no hay edición manual.
- **Grupos de hábitos**: pensados como barrios. No están en el prototipo.
- **Persistencia y cuenta**: el prototipo no guarda datos. En producción el estado "derrumbe pendiente" debe guardarse en el servidor o en el dispositivo, para reproducir la animación la primera vez que se abra la app.
- **Recordatorios**: se capturan hora y duración, pero las notificaciones reales no están implementadas.
- **Rendimiento**: está resuelto con dibujo 2D programado. Para la app real conviene evaluar un motor (Flutter, Unity o similar) para más detalle y efectos.
- **Alineación con el mercado**: este diseño responde al hueco "racha binaria punitiva". Se apoya en la consistencia elástica, el acompañamiento al ritmo real de formación del hábito (~66 días) y widgets de progreso visual. Faltan: widget de pantalla de inicio y vista de contexto en el registro. El modo pausa explícito queda para más adelante.
