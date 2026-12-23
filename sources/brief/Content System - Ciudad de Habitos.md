# Content System: Ciudad de Hábitos

Documento base para escribir todo lo que la app le dice al usuario: botones, avisos, notificaciones, onboarding, estados vacíos y errores. Complementa `Design System - Ciudad de Habitos.md` (cómo se ve) y `Mecánicas y Especificaciones de la Ciudad de Hábitos.md` (cómo funciona). Acá se define **cómo suena**.

Estado: v1, para validar con usuarios. Los puntos abiertos están al final (sección 11).

---

## 1. Propósito de la comunicación

La app no le habla al usuario para exigirle, sino para **acompañarlo mientras construye algo**. Cada texto tiene que cumplir al menos una de estas tres funciones:

1. **Orientar**: que el usuario sepa qué pasa y qué puede hacer ahora.
2. **Reconocer**: que vea que su esfuerzo se nota, sin inflarlo.
3. **Avisar con honestidad**: que nunca lo sorprenda una consecuencia (el derrumbe).

Si un texto no hace ninguna de las tres, sobra.

---

## 2. La voz: quiénes somos

La voz es **un compañero de obra**: alguien amable que está al lado, conoce el trabajo, se alegra cuando avanzás y no te hace sentir mal cuando la obra se frena.

### Atributos

| Atributo | Qué significa | Se nota cuando... | No es... |
|---|---|---|---|
| **Cercana** | Habla de vos a vos, con palabras de todos los días | Usa voseo, frases cortas, sin jerga técnica | Informal en exceso, ni chistosa a la fuerza |
| **Motivadora, no exagerada** | Reconoce lo concreto que hiciste, en proporción | Dice "Hoy la obra avanzó" | "¡Increíble! ¡Sos imparable!" |
| **Amigable** | Cálida, paciente, sin juzgar | Ante un día flojo dice "no se perdió nada" | Condescendiente ni infantil, aunque el diseño sea redondeado |
| **Clara** | Una idea por mensaje, la acción a la vista | El usuario sabe qué tocar | Críptica, poética sin necesidad |
| **Honesta** | Dice lo que va a pasar y cuándo | Avisa del derrumbe con días de margen | Alarmista ni evasiva |

Las primeras tres son la personalidad. Las dos últimas son **límites**: la calidez nunca puede esconder una consecuencia real ni volverse confusa.

### Somos / No somos

| Somos | No somos |
|---|---|
| Un compañero que celebra lo concreto | Un animador de tribuna |
| Alguien que dice "retomá cuando puedas" | Alguien que dice "no abandones" |
| Directos y cálidos a la vez | Fríos como una app bancaria, o empalagosos como una mascota |
| Claros sobre el derrumbe | Dramáticos con el derrumbe |
| Una voz que puede sonreír | Una voz que hace chistes cuando el usuario está mal |

### Sobre un personaje o mascota
Por ahora **no hay personaje narrador**. La voz habla de "la obra", "tu ciudad", "tu edificio". Usa "nosotros" solo cuando hace falta ("te avisamos antes"). Si más adelante se crea un personaje, tiene que respetar esta misma voz.

---

## 3. El tono cambia según el momento

La **voz** es siempre la misma. El **tono** se ajusta a lo que está viviendo el usuario. Se vincula con los colores del design system, que ya marcan el estado del edificio.

| Momento | Estado visual | Tono | Intensidad |
|---|---|---|---|
| Cumplió hoy | Verde | Cálido, breve, tranquilo | Baja |
| Cambio de etapa (cimientos, pisos...) | Verde / durazno | Contento, concreto | Media |
| Inauguración (meta cumplida) | Naranja | Festivo y orgulloso | Alta. Es el único momento de exclamaciones y celebración plena |
| Día de rutina (recordatorio) | Neutro | Amable, directo, sin presión | Baja |
| Obra frenada (1-2 días sin cumplir) | Neutro | Tranquilizador | Baja |
| Abandono leve (3 a 13 días) | Amarillo | Cercano y sereno, sin culpa | Media |
| Abandono serio (14 a 18 días) | Amarillo / coral | Claro y directo, con margen | Media-alta |
| Último aviso (19 a 20 días) | Coral | Muy claro, breve, sin dramatismo | Alta en claridad, baja en emoción |
| Derrumbe | Gris | Sobrio, respetuoso, orientado a lo que sigue | Baja |
| Reconstrucción | Naranja | Esperanzado, práctico | Media |
| Error técnico | Neutro | Honesto, tranquilo, con solución | Baja |

**Regla central:** cuanto peor está el estado del edificio, **menos adjetivos y más claridad**. Cuando algo se pone serio, no se disfraza: se dice simple.

---

## 4. Lenguaje

### 4.1 Idioma y variante
- **Español rioplatense con voseo** (vos, tenés, querés, probá, elegí). Es la base porque es donde se define y se prueba el producto.
- Los botones y títulos usan **infinitivo** (como ya está en el prototipo): "Crear hábito", "Reconstruir", "Ver en el mapa". Las frases hacia el usuario usan voseo: "Tocá el terreno para elegir dónde construir".
- Español e inglés neutros y portugués quedan para una etapa posterior (ver sección 11). Escribir hoy en voseo no debería impedirlo: evitar modismos muy locales ("laburo", "bondi", "pibe") para que la traducción sea fácil.

### 4.2 Vocabulario propio de la app
Siempre las mismas palabras para las mismas cosas. Nada de sinónimos creativos en la interfaz.

| Concepto | Palabra oficial | No usar |
|---|---|---|
| Lo que el usuario quiere sostener | **hábito** | tarea, meta, objetivo, reto |
| Su representación en el mapa | **edificio** (o **obra** mientras se construye) | casa, proyecto, nivel |
| El lugar donde se construye | **parcela** | lote, terreno propio |
| Todo el mapa | **ciudad** | mundo, reino |
| Marcar que lo hizo hoy | **cumplir** / **cumplido** | completar, hecho, check-in |
| Sumar días en el tiempo | **días cumplidos** | racha, streak, puntos |
| Parte de la construcción | **etapa** | nivel, fase |
| Cuando se cae por 21 días sin cumplir | **derrumbe** / **se derrumbó** | perdiste, game over, fracaso |
| Lo que queda después | **escombros** | ruinas (salvo en el badge gris), restos |
| Empezar de nuevo en la misma parcela | **reconstruir** | reiniciar, resetear, volver a empezar de cero |
| Estar 3 o más días sin cumplir | **obra abandonada** / **sin avance** | descuidado, fallaste |
| Cumplido que se completó la meta | **inaugurado** | terminado, ganado, nivel máximo |
| Fase en que ya no corre riesgo | **mantenimiento** | |

**La palabra "racha" no se usa.** El producto nace como alternativa a la racha que vuelve a cero, y el lenguaje tiene que reflejarlo.

### 4.3 Palabras y construcciones a evitar
Todo lo que culpa, exige o infla.

| Evitar | Por qué | Usar en cambio |
|---|---|---|
| "Fallaste", "perdiste", "no cumpliste" | Pone al usuario como culpable | "La obra se frenó", "Hace X días sin avance" |
| "Tenés que", "debés", "no te olvides" | Tono de obligación | "Cuando quieras", "Un toque y listo" |
| "No abandones", "no te rindas" | Presiona y da por hecho el abandono | "Retomá cuando puedas" |
| "¡Increíble!", "¡Genial!", "¡Sos una máquina!" | Elogio inflado, pierde valor | "Hoy la obra avanzó" |
| "Nunca", "siempre", "para siempre" (como promesa) | Absolutos que no se sostienen | "Cada día cuenta" |
| "Última chance", "urgente", "ahora o nunca" | Alarmismo | "Quedan 3 días" |
| Jerga técnica ("sincronizar", "caché", "token") | Aleja | "Guardar", "actualizar" |
| Humor ante un error o un derrumbe | Se siente burla | Tono sobrio |

### 4.4 Puntuación, formato y números
- **Exclamaciones**: solo en inauguraciones, hitos grandes y bienvenida. Máximo una por mensaje, siempre con apertura y cierre (¡ !).
- **Emojis**: máximo uno por mensaje y solo cuando es parte del sistema visual (🏚️, 🔨, 📍, ⚠). **Nunca solos**: siempre acompañados de texto, igual que los badges de estado en el design system.
- **Mayúsculas**: solo la inicial de la oración (sentence case). Nada de títulos en mayúsculas sostenidas.
- **Botones y títulos**: sin punto final. **Frases completas**: con punto.
- **Puntos suspensivos**: evitarlos como recurso de suspenso.
- **Nombres de hábito**: se muestran entre comillas angulares: «Leer 10 páginas». Es lo que usa el aviso de derrumbe en el prototipo.
- **Números**: separador de miles con punto (1.000), decimales con coma. Horas en 24 h (21:30). Fechas: "11 de diciembre".
- **Días**: siempre "N días" aun cuando es 1 ("1 día"). Para el abandono se usa la forma "7 de 21 días" o `n/21` en el badge.

### 4.5 Longitudes orientativas

| Elemento | Máximo |
|---|---|
| Botón | 3 palabras (ideal 1-2) |
| Título de pantalla o sheet | 5 palabras |
| Mensaje breve (toast) | 8 palabras |
| Notificación push (título) | 30 caracteres |
| Notificación push (cuerpo) | 90 caracteres |
| Mensaje en tarjeta | 1-2 oraciones |
| Oración | 20 palabras |

---

## 5. Cómo reconocemos el esfuerzo

La motivación en esta app **no viene del elogio, viene de ver la ciudad crecer**. El texto acompaña lo que el mapa ya muestra.

1. **Reconocer lo concreto, no la persona.** "Hoy la obra avanzó" en vez de "Sos genial". Habla del hecho, no del carácter.
2. **Proporción.** Un día cumplido es un día cumplido: reconocimiento chico. Una etapa nueva es más. Una inauguración es lo máximo. Si todo se celebra igual, nada se celebra.
3. **Mostrar lo acumulado.** "Van 34 días de obra" tiene más peso que cualquier adjetivo.
4. **Mirar hacia lo que sigue**, no solo hacia atrás: "Ahora vienen las columnas".
5. **Variar el texto** para que no se vuelva ruido. Cada mensaje frecuente tiene 4 o 5 variantes que rotan (ver sección 7).

---

## 6. Cómo manejamos el derrumbe (el punto más delicado)

El derrumbe es la **única consecuencia fuerte** del sistema y choca con la idea de "nunca empezar de cero". La voz tiene que sostener esa tensión sin esconder nada ni asustar.

Principios:

1. **Avisar antes, siempre, y con margen.** Es el compromiso de honestidad. Los avisos recomendados son el día 3, 14, 18 y 20.
2. **Nunca culpar.** La obra se frena, no "el usuario falló".
3. **Decir qué se conserva.** Lo construido en las calles se mantiene; la parcela queda disponible. Esa información baja la angustia.
4. **Dar siempre una salida concreta.** Cada aviso termina en una acción posible: cumplir hoy, retomar, reconstruir.
5. **Sin humor y sin dramatismo.** El derrumbe se comunica con sobriedad, como se informa algo que pasó.
6. **Un derrumbe no se celebra ni se lamenta en exceso.** Es un hecho, y lo importante es lo que viene.

Escala de avisos (ver textos en la sección 7.5):

| Día sin cumplir | Qué decimos | Foco |
|---|---|---|
| 1-2 | Nada de abandono. Solo la obra se frena. | Tranquilizar |
| 3 | La obra empieza a verse quieta. | Invitar a retomar |
| 14 | Quedan 7 días. | Dar margen claro |
| 18 | Quedan 3 días. | Foco en la acción |
| 20 | Mañana se derrumba si hoy no se cumple. | Máxima claridad |
| 21 | Se derrumbó. | Sobriedad y camino a seguir |

---

## 7. Banco de mensajes

Los textos son propuestas para validar. `{hábito}` es el nombre que puso el usuario, `{n}` un número de días.

### 7.1 Onboarding y primeras veces

| Situación | Texto |
|---|---|
| Bienvenida | Acá vas a construir tu ciudad, un hábito a la vez. |
| Explicación 1 | Cada hábito es un edificio. Se levanta de a poco, con los días que cumplís. |
| Explicación 2 | Faltar un día no derrumba nada. La obra solo se frena. |
| Explicación 3 | Si pasan 21 días sin cumplir, el edificio en obra se derrumba. Te vamos a avisar antes. |
| Botón de cierre | Empezar |
| Ciudad vacía (cartel en el mapa) | Tu ciudad está vacía, por ahora. Tocá el terreno para elegir dónde construir. |
| Parcela válida | Acá se puede construir. |
| Parcela ocupada | Este lugar está ocupado. Probá en otro. |
| Botones de parcela | Construir acá · Cancelar |
| Placeholder del nombre de la ciudad | Nombre de la ciudad |

### 7.2 Crear un hábito

| Campo | Texto |
|---|---|
| Nombre | ¿Qué querés construir? |
| Ayuda del nombre | Una acción concreta. Por ejemplo: «Caminar 20 minutos». |
| Motivo | ¿Para qué lo hacés? |
| Ayuda del motivo | Te lo mostramos en los días flojos. |
| Recordatorio | ¿A qué hora te aviso? |
| Duración | ¿Cuánto querés que te acompañemos? |
| Opción por defecto | 66 días (recomendado) |
| Botón | Crear hábito |
| Confirmación | Listo, tu obra de «{hábito}» ya está en marcha. |
| Nombre demasiado largo | Máximo 24 caracteres. |

### 7.3 Cumplir (mensajes breves, rotan)

- Hoy la obra avanzó.
- Un día más de obra.
- Sumaste un día.
- Buen ritmo.
- Listo por hoy.

| Situación | Texto |
|---|---|
| Primer día cumplido | Primer día cumplido. Así arrancan las obras grandes. |
| Deshacer | Deshecho. Hoy queda pendiente. |
| Cumplir el mismo hábito dos veces | Ya cumpliste «{hábito}» hoy. |
| Edificio derrumbado, intento de tildar | Para cumplir este hábito, primero reconstruí el edificio. |

### 7.4 Progreso y etapas

| Situación | Texto |
|---|---|
| Excavación | Empezó la excavación de «{hábito}». |
| Cimientos | Terminaste los cimientos. Ahora vienen las columnas. |
| Columnas y vigas | Ya hay estructura. El edificio empieza a tomar forma. |
| Pisos (cada tramo) | «{hábito}» sigue subiendo. Van {n} días de obra. |
| Techado | Ya casi: se está armando el techo. |
| Terminaciones | Últimos detalles. Falta muy poco. |
| Calle nueva | Se abrió un camino que conecta «{hábito}» con el resto de la ciudad. |
| Mitad del camino | Mitad de la meta. Van {n} días cumplidos. |

### 7.5 Obra frenada y abandono

| Situación | Título | Cuerpo |
|---|---|---|
| 1-2 días sin cumplir (tarjeta) | Obra frenada | No se perdió nada. Con un día cumplido, retoma. |
| Día 3 (push) | «{hábito}» está quieto | Hace 3 días que la obra no avanza. Retomala cuando puedas. |
| Día 3 (tarjeta) | ⚠ 3/21 | Sin avance hace 3 días. Todo lo construido sigue en pie. |
| Día 14 (push) | Quedan 7 días | «{hábito}» lleva 14 días sin avance. Todavía estás a tiempo. |
| Día 14 (tarjeta) | ⚠ 14/21 | Quedan 7 días antes del derrumbe. Cumplir hoy lo frena. |
| Día 18 (push) | Quedan 3 días | Un cumplido hoy salva «{hábito}» y todo lo construido. |
| Día 18 (tarjeta) | ⚠ 18/21 | Quedan 3 días. Un cumplido alcanza para retomar. |
| Día 20 (push) | Mañana se derrumba | Si hoy no cumplís «{hábito}», mañana se derrumba. Un toque alcanza. |
| Día 20 (tarjeta) | ⚠ 20/21 | Último día. Cumplir hoy evita el derrumbe. |
| Derrumbe pendiente (casilla deshabilitada) | Se derrumba al abrir la app | |
| Recuperación | | La obra volvió a arrancar. |

### 7.6 Derrumbe y reconstrucción

| Situación | Texto |
|---|---|
| Aviso durante la animación | «{hábito}» se derrumbó. Pasaron 21 días sin cumplir. |
| Después de la animación | Las calles siguen en su lugar y la parcela te espera. |
| Etapa en la tarjeta | Escombros |
| Botón | Reconstruir |
| Pantalla de reconstruir | Empezamos de nuevo en la misma parcela. Las calles ya están. |
| Reconstrucción confirmada | Nueva obra en marcha: «{hábito}». |
| Badge gris | 🏚️ Escombros |

### 7.7 Inauguración y mantenimiento

| Situación | Texto |
|---|---|
| Título | ¡Inauguraste «{hábito}»! |
| Cuerpo | Fueron {n} días de obra. Eso lo hiciste vos. |
| Aviso de mantenimiento | El edificio quedó firme: ya no corre riesgo de derrumbe. |
| Botón | Ver mi ciudad |

### 7.8 Recordatorios diarios (rotan, nunca el mismo dos días seguidos)

- Es hora de «{hábito}». ¿Lo cumplís?
- Tu obra de «{hábito}» te espera. Un toque y listo.
- «{hábito}» en 1 minuto: tildalo cuando lo termines.
- Cuando puedas: «{hábito}».
- Para qué lo hacés: {motivo}. (usar el motivo del usuario en los días flojos, nunca más de una vez por semana)

Reglas para los recordatorios:
- Si el hábito ya está cumplido ese día, **no se envía** la notificación.
- Máximo **una** notificación diaria por hábito.
- Nunca usar "no te olvides" ni "no te lo pierdas".

### 7.9 Estados vacíos, errores y permisos

| Situación | Texto |
|---|---|
| Lista vacía en el panel | Todavía no hay edificios. Creá tu primer hábito y empezamos. |
| Sin conexión | Sin conexión. Tus cumplidos quedan guardados y se actualizan cuando vuelvas a estar online. |
| Error al guardar | No pudimos guardar los cambios. Probá de nuevo en un rato. |
| Error genérico | Algo salió mal de nuestro lado. Probá de nuevo. |
| Pedir permiso de notificaciones | Para avisarte a la hora que elegiste, necesitamos tu permiso. Podés cambiarlo cuando quieras. |
| Permiso denegado | Sin notificaciones no podemos avisarte. Podés activarlas desde los ajustes del teléfono. |
| Eliminar hábito (confirmación) | ¿Eliminar «{hábito}»? El edificio desaparece del mapa y no se puede recuperar. |
| Botones de eliminar | Eliminar · Cancelar |

### 7.10 Mis edificios (cajón y tarjeta del hábito)

| Situación | Texto |
|---|---|
| Título del cajón | Ver mis edificios |
| Conteo de edificios | 1 edificio · {n} edificios |
| Botón para otro hábito (deshabilitado en el MVP) | Construir nuevo hábito |
| Tipo de edificio | Edificio residencial |
| Pie de la tarjeta, cumplido | Día {n} de 7 · cumplido hoy |
| Pie de la tarjeta, sin cumplir | Día {n} de 7 · pendiente hoy |
| Casilla (lector de pantalla) | Cumplir «{hábito}» hoy |

---

## 8. Escribir para todas las personas

- **Lenguaje no binario sin forzar.** Evitar marcas de género en los textos de la app: "Te damos la bienvenida" en vez de "Bienvenido/a"; "Quien lo cumple" en vez de "El que lo cumple". Sin "@", "x" ni "e" como solución.
- **Nivel de lectura simple**: oraciones cortas, voz activa, sin siglas.
- **Accesibilidad**: todo icono tiene una etiqueta de texto para lectores de pantalla ("Cumplir «Leer 10 páginas» hoy", no "casilla"). Los estados nunca se comunican solo con color ni solo con emoji.
- **Sensibilidad con los hábitos**: la app puede alojar hábitos de salud, alimentación, sueño o salud mental. La voz **no juzga, no compara ni opina** sobre el hábito en sí. Para hábitos de comida o peso no se usan mensajes de "metas" ni números de calorías o kilos. No se hacen afirmaciones médicas.
- **Días difíciles**: si un usuario deja un hábito, la app no insiste ni culpa. Los avisos son los de la escala de la sección 6, no más.

---

## 9. Ejemplos antes y después

| Antes (no es nuestra voz) | Después |
|---|---|
| ¡Increíble! ¡Cumpliste tu hábito! ¡Sos imparable! | Hoy la obra avanzó. |
| Fallaste 3 días seguidos. No abandones. | Hace 3 días que la obra no avanza. Retomala cuando puedas. |
| ¡ÚLTIMA OPORTUNIDAD! Tu edificio se destruirá mañana | Mañana se derrumba «Leer» si hoy no se cumple. Un toque alcanza. |
| Has perdido tu progreso. | «Leer» se derrumbó. Las calles siguen en su lugar y la parcela te espera. |
| Racha de 7 días 🔥 | Van 7 días de obra. |
| No olvides completar tu tarea de hoy | Es hora de «Leer». ¿Lo cumplís? |
| Se ha producido un error de sincronización | No pudimos guardar los cambios. Probá de nuevo en un rato. |

---

## 10. Checklist antes de publicar un texto

1. ¿Orienta, reconoce o avisa con honestidad? Si no, ¿sobra?
2. ¿Usa el vocabulario oficial (hábito, obra, cumplir, derrumbe, reconstruir)?
3. ¿Habla de vos, con voseo, y en infinitivo si es botón o título?
4. ¿Evita culpar, exigir o inflar?
5. ¿La intensidad es proporcional al hecho?
6. ¿Tiene como máximo una exclamación y un emoji, y el emoji lleva texto al lado?
7. ¿Cabe en la longitud orientativa?
8. Si habla de una consecuencia, ¿dice qué pasa, cuándo y cómo evitarlo?
9. ¿Se entiende sin ver el mapa?
10. ¿Suena a algo que le diría un compañero amable, no un manual ni una animadora?

---

## 11. Decisiones y pendientes abiertos

- **Variante de español**: se asumió voseo rioplatense. Confirmar si es el único mercado inicial o si hace falta una versión neutra latinoamericana desde el lanzamiento. El análisis de mercado menciona localización al español y portugués.
- **Personaje narrador**: hoy no hay. Decidir si el producto va a tener uno (capataz, vecino, la propia ciudad) antes de escribir contenido de largo plazo.
- **Texto del modo pausa**: cuando se defina el modo pausa o vacaciones, hay que escribir su copy y revisar los avisos de abandono, que hoy asumen que el derrumbe se aplica sin excepciones.
- **Validar los avisos con usuarios**: probar si los días 3, 14, 18 y 20 se sienten útiles o insistentes, y si "mañana se derrumba" genera ansiedad o se agradece.
- **Recuperar avance al reconstruir**: si se decide que se recupere algo, cambia el texto de la sección 7.6.
- **Frecuencia de variantes**: definir cuántas variantes por mensaje hacen falta para que no se sienta repetitivo (propuesta inicial: 4 a 5 para los de uso diario).
- **Tono de las notificaciones**: validar si el uso del motivo del usuario ("Para qué lo hacés") se siente motivador o invasivo.
- **Textos legales y de suscripción**: fuera de este documento. Cuando se escriban, mantener claridad y sin tono de venta insistente.
- **Mantenimiento del documento**: toda palabra nueva que entre al vocabulario (sección 4.2) se agrega acá antes de usarse en la app.
