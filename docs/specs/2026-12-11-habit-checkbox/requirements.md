# Requirements: Casilla de cumplido y cambio de día

**Estado:** Aprobado (2026-12-11)
**Fecha:** 2026-12-11

## Resumen

La casilla del badge del edificio pasa a funcionar: tocarla marca el hábito como cumplido hoy (o lo desmarca, para corregir un error), lo guarda y lo muestra al instante. El día cambia a la medianoche local, también con la app abierta, y la casilla vuelve a quedar disponible. Al completar los 7 días la casilla queda tildada y bloqueada. Ver `context/spec.md` (sección 5, puntos 6, 7 y 8) y `context/design-system.md` (Badge del edificio, Casilla de cumplido).

## Fuera de alcance

- Dibujar los estados 1 a 7 del edificio: el edificio sigue mostrando el estado 0 (feature siguiente).
- Animación de avance (camión, polvo, rebote), confeti, animación de inicio de obra al crear el hábito, y los mensajes de cumplir y de etapa (`Content System`, secciones 7.3 y 7.4): feature de animación.
- Herramientas de prueba ("Cumplir hoy", "Avanzar un día", "Reiniciar").
- Detalle del hábito y barra de 7 días.
- Detectar que el reloj del teléfono se atrasó a mano: se toma la fecha que diga el reloj.

## Requirements

### Requirement 1: Cumplir el día con la casilla

**Historia de usuario:** Como persona de prueba, quiero tocar la casilla del badge para marcar que hoy cumplí mi hábito.

**Criterios de aceptación:**

- 1.1 **Dado** un hábito sin cumplir hoy y sin completar, **cuando** se toca la casilla, **entonces** la casilla se ve tildada en el mismo frame del toque y el hábito suma el día de hoy.
- 1.2 **Dado** un hábito cumplido hoy, **cuando** se toca la casilla, **entonces** la casilla se ve vacía y el hábito resta el día de hoy, sin tocar los días anteriores.
- 1.3 **Dado** un toque que tilda o destilda la casilla, **cuando** el guardado termina bien, **entonces** el hábito guardado tiene los mismos días cumplidos que se ven en pantalla.
- 1.4 **Dado** un hábito cumplido hoy, **cuando** se cierra y se reabre la app el mismo día, **entonces** la casilla se ve tildada.
- 1.5 **Dado** la casilla tildada, **cuando** se revisa su estilo, **entonces** respeta la "Casilla de cumplido" tildada de `context/design-system.md`: fondo `success.default`, check `success.on` y un "pop" de `duration.200` al tildarse.

### Requirement 2: Hábito completado

**Historia de usuario:** Como persona de prueba, quiero que la casilla quede tildada y bloqueada al terminar los 7 días para saber que la obra terminó.

**Criterios de aceptación:**

- 2.1 **Dado** un hábito con 6 días cumplidos y sin cumplir hoy, **cuando** se toca la casilla, **entonces** el hábito queda con 7 días cumplidos y la casilla se ve tildada.
- 2.2 **Dado** un hábito que llegó a 7 días hoy, **cuando** se toca la casilla ese mismo día, **entonces** el hábito vuelve a 6 días y la casilla se ve vacía.
- 2.3 **Dado** un hábito con 7 días cumplidos y sin cumplir hoy (completado otro día), **cuando** se muestra el badge, **entonces** la casilla se ve tildada y deshabilitada.
- 2.4 **Dado** la casilla deshabilitada de 2.3, **cuando** se toca, **entonces** no cambia nada: ni el hábito guardado ni lo que se ve, y la app no muestra ningún error.

### Requirement 3: Cambio de día

**Historia de usuario:** Como persona de prueba, quiero que la casilla se vacíe sola al empezar un día nuevo para poder volver a cumplir.

**Criterios de aceptación:**

- 3.1 **Dado** la app abierta con el hábito cumplido hoy y sin completar, **cuando** llega la medianoche local, **entonces** la casilla se ve vacía y habilitada, sin tocar nada.
- 3.2 **Dado** la app abierta a las 23:59:59, **cuando** todavía no llegó la medianoche, **entonces** la casilla sigue mostrando el día que termina.
- 3.3 **Dado** la app en segundo plano desde antes de la medianoche, **cuando** vuelve a primer plano después de la medianoche, **entonces** la casilla muestra el día nuevo.
- 3.4 **Dado** la app abierta durante varios días, **cuando** pasan dos medianoches, **entonces** la casilla cambia en cada una.
- 3.5 **Dado** un día con cambio de horario (el día dura 23 o 25 horas), **cuando** llega la medianoche local, **entonces** la casilla cambia a esa medianoche, ni antes ni después.
- 3.6 **Dado** un día nuevo después de cumplir el anterior, **cuando** se toca la casilla, **entonces** el hábito suma el día nuevo y conserva el anterior.

### Requirement 4: Error al guardar

**Historia de usuario:** Como persona de prueba, quiero enterarme si no se pudo guardar mi cumplido para no creer que quedó registrado.

**Criterios de aceptación:**

- 4.1 **Dado** que el guardado falla, **cuando** se toca la casilla, **entonces** la casilla vuelve a como estaba antes del toque y el hábito en memoria no cambia.
- 4.2 **Dado** que el guardado falla, **cuando** la casilla vuelve atrás, **entonces** aparece un aviso con el texto "No pudimos guardar los cambios. Probá de nuevo en un rato." (`Content System`, 7.9), con el estilo del `Toast` de `context/design-system.md`.
- 4.3 **Dado** el aviso visible, **cuando** pasan 4 segundos, **entonces** el aviso desaparece solo.
- 4.4 **Dado** dos toques seguidos donde falla el guardado del primero y el segundo ya cambió el hábito, **cuando** llega el error del primero, **entonces** se mantiene lo del segundo toque.

### Requirement 5: Accesibilidad

**Historia de usuario:** Como persona que usa un lector de pantalla, quiero que la casilla diga qué hábito marca y si está cumplido.

**Criterios de aceptación:**

- 5.1 **Dado** el badge visible, **cuando** el lector de pantalla enfoca la casilla, **entonces** la anuncia como casilla con la etiqueta "Cumplir «{hábito}» hoy" y su estado (tildada o no).
- 5.2 **Dado** la casilla deshabilitada de 2.3, **cuando** el lector de pantalla la enfoca, **entonces** la anuncia como deshabilitada.
- 5.3 **Dado** el badge visible, **cuando** se mide la zona táctil de la casilla, **entonces** sigue midiendo 56×56.

### Requirement 6: Verificación en el dispositivo

**Historia de usuario:** Como persona de prueba, quiero que esto funcione en mi teléfono real para confiar en la app durante la semana.

**Criterios de aceptación:**

- 6.1 **Dado** la app en el A55, **cuando** se tilda, se destilda, se cierra y se reabre, **entonces** la casilla muestra siempre lo guardado.
- 6.2 **Dado** el reloj del A55 a las 23:59, **cuando** pasa la medianoche con la app abierta y, en otra prueba, con la app en segundo plano, **entonces** la casilla queda vacía en el día nuevo.

## Preguntas abiertas

- Ninguna.

## Resueltas

- 2026-12-11: desde el día siguiente al 7, la casilla queda tildada y deshabilitada (decisión del usuario en el brainstorming).
- 2026-12-11: el cambio de día es en vivo (temporizador a la medianoche) y también se revisa al volver del segundo plano.
- 2026-12-11: si falla el guardado, la casilla vuelve atrás y aparece el `Toast` con el mensaje de error del `Content System`.
- 2026-12-11: los mensajes de cumplir (7.3) quedan para la feature de animación.
