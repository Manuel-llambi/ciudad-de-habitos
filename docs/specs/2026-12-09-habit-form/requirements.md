# Requirements: Formulario y guardado local del hábito

**Estado:** Aprobado (2026-12-09)
**Fecha:** 2026-12-09

## Resumen

Después de confirmar la parcela, un formulario inferior permite crear el hábito (nombre, para qué, hora de recordatorio y duración fija de 7 días). Al confirmar, el hábito se guarda en el dispositivo, se retiran los árboles de la parcela y la cámara se centra en ella. Al reabrir la app, el hábito guardado se carga antes de mostrar la escena. Ver `context/spec.md` (sección 5, puntos 4 y 10), `context/design-system.md` (Formulario de hábito) y la pantalla aprobada en `screens/habit-form.png`.

## Fuera de alcance

- Dibujar el edificio en estado 0 y el badge con la casilla (feature "Edificio en estado 0 y badge"): en esta feature la parcela queda limpia y vacía.
- Elegir la duración: se muestra fija en 7 días. El desplegable de duración (`screens/habit-form-duration-future.png`) queda para una versión futura.
- Usar la hora de recordatorio (notificaciones): se captura y se guarda, nada más.
- Editar o borrar el hábito, y tener más de un hábito.
- Título del mapa con nombre de la ciudad y fecha.
- Recuperar datos guardados que estén dañados.

## Requirements

### Requirement 1: Abrir y cerrar el formulario

**Historia de usuario:** Como persona de prueba, quiero que al confirmar la parcela se abra el formulario, y poder volver atrás, para crear mi hábito sin quedar atrapada si me equivoqué de lugar.

**Criterios de aceptación:**

- 1.1 **Dado** una parcela válida en pantalla y ningún hábito guardado, **cuando** se toca "Construir acá", **entonces** aparece el formulario con el título "Nuevo hábito" y los botones "Volver" y "Empezar obra".
- 1.2 **Dado** que no hay parcela confirmada, **cuando** se muestra la app, **entonces** el formulario no se ve.
- 1.3 **Dado** que el formulario está abierto, **cuando** se toca "Volver", **entonces** el formulario se cierra y la misma parcela vuelve a estar en elección, con la tarjeta "Parcela lista" y los botones "Construir acá" y "Cancelar".
- 1.4 **Dado** una parcela confirmada, **cuando** se pide volver, **entonces** la selección pasa a "en elección" con la misma parcela; **dado** que no hay parcela o que está en elección, **cuando** se pide volver, **entonces** la selección no cambia.
- 1.5 **Dado** que el formulario está abierto, **cuando** aparece el teclado, **entonces** el formulario sube por encima del teclado y su contenido se puede desplazar si no entra.

### Requirement 2: Nombre del hábito

**Historia de usuario:** Como persona de prueba, quiero escribir el nombre de mi hábito con un límite visible para saber cuánto me queda.

**Criterios de aceptación:**

- 2.1 **Dado** el formulario abierto, **cuando** se muestra, **entonces** se ve la etiqueta "¿Qué hábito querés construir?", el campo vacío con el ejemplo "Leer 20 minutos" y el contador "0/24".
- 2.2 **Dado** el campo de nombre, **cuando** se escribe, **entonces** el contador muestra la cantidad de caracteres visibles escritos (un emoji cuenta 1), por ejemplo "5/24".
- 2.3 **Dado** un nombre de 24 caracteres visibles, **cuando** se intenta escribir uno más, **entonces** el campo no lo acepta y el nombre sigue teniendo 24.

### Requirement 3: Para qué

**Historia de usuario:** Como persona de prueba, quiero anotar para qué hago el hábito, si quiero, para recordarlo en los días flojos.

**Criterios de aceptación:**

- 3.1 **Dado** el formulario abierto, **cuando** se muestra, **entonces** se ve la etiqueta "¿Para qué?" seguida de "(opcional)", el campo de varias líneas vacío con el ejemplo "Para dormir mejor" y el contador "0/90".
- 3.2 **Dado** el campo "para qué", **cuando** se escribe, **entonces** el contador muestra la cantidad de caracteres visibles escritos.
- 3.3 **Dado** un texto de 90 caracteres visibles, **cuando** se intenta escribir uno más, **entonces** el campo no lo acepta.
- 3.4 **Dado** el campo "para qué" vacío y un nombre válido, **cuando** se toca "Empezar obra", **entonces** el hábito se crea igual, con el "para qué" vacío.

### Requirement 4: Hora de recordatorio

**Historia de usuario:** Como persona de prueba, quiero elegir a qué hora me recuerda el hábito para que encaje en mi día.

**Criterios de aceptación:**

- 4.1 **Dado** el formulario recién abierto, **cuando** se muestra, **entonces** se ve la etiqueta "Recordatorio" y el campo de hora con 21:00 elegida.
- 4.2 **Dado** el campo de hora, **cuando** se toca, **entonces** se abre el selector de hora nativo de Material con la hora elegida.
- 4.3 **Dado** el selector de hora abierto, **cuando** se elige otra hora y se confirma, **entonces** el campo muestra la nueva hora; **cuando** se cancela, **entonces** el campo conserva la hora anterior.
- 4.4 **Dado** una hora elegida, **cuando** se muestra en el campo, **entonces** respeta el formato de 12 o 24 horas configurado en el dispositivo (por ejemplo, "21:00" o "9:00 PM").
- 4.5 **Dado** el selector de hora abierto, **cuando** se muestra, **entonces** sus textos están en español (por ejemplo, "Cancelar" y "Aceptar"), no en inglés.

### Requirement 5: Duración informativa

**Historia de usuario:** Como persona de prueba, quiero ver cuánto dura la obra para saber qué compromiso estoy tomando.

**Criterios de aceptación:**

- 5.1 **Dado** el formulario abierto, **cuando** se muestra, **entonces** se ve la franja "Duración: 7 días" y no se puede editar.

### Requirement 6: Empezar la obra

**Historia de usuario:** Como persona de prueba, quiero confirmar el formulario para que mi hábito quede creado en la parcela elegida.

**Criterios de aceptación:**

- 6.1 **Dado** un nombre vacío o formado solo por espacios, **cuando** se muestra el formulario, **entonces** "Empezar obra" está deshabilitado.
- 6.2 **Dado** un nombre con al menos un carácter que no sea espacio, **cuando** se muestra el formulario, **entonces** "Empezar obra" está habilitado.
- 6.3 **Dado** un formulario válido, **cuando** se toca "Empezar obra", **entonces** se crea un hábito con el nombre y el "para qué" sin espacios al principio ni al final, la hora elegida, la parcela confirmada, ningún día cumplido y una semilla propia del hábito.
- 6.4 **Dado** un formulario válido, **cuando** se toca "Empezar obra", **entonces** el hábito queda guardado en el dispositivo antes de que la app lo muestre como creado.
- 6.5 **Dado** que el hábito se creó, **cuando** se mira la app, **entonces** el formulario desaparece, los árboles y demás elementos que tocaban la parcela ya no están y la parcela fantasma no se dibuja.
- 6.6 **Dado** que el hábito se creó, **cuando** se mira la cámara, **entonces** su centro está en el centro de la parcela (o en el punto más cercano permitido por los límites del mapa) y el zoom no cambió.
- 6.7 **Dado** que se tocó "Empezar obra" y el guardado todavía no terminó, **cuando** se vuelve a tocar, **entonces** no se crea un segundo hábito: el botón está deshabilitado mientras guarda.
- 6.8 **Dado** que hay un hábito creado, **cuando** se toca el terreno, **entonces** no aparece ninguna parcela y no se ve el cartel de bienvenida.

### Requirement 7: Error al guardar

**Historia de usuario:** Como persona de prueba, quiero enterarme si mi hábito no se pudo guardar y no perder lo que escribí, para poder reintentar.

**Criterios de aceptación:**

- 7.1 **Dado** que el guardado falla, **cuando** se toca "Empezar obra", **entonces** el formulario sigue abierto con los datos escritos, aparece el mensaje "No se pudo guardar. Probá de nuevo." y "Empezar obra" vuelve a estar habilitado.
- 7.2 **Dado** que el guardado falla, **cuando** se mira la app, **entonces** no hay hábito creado: los árboles siguen en la parcela y la cámara no se movió.
- 7.3 **Dado** que se mostró el mensaje de error, **cuando** se toca "Empezar obra" y el guardado funciona, **entonces** el hábito se crea como en el Requirement 6.

### Requirement 8: Reabrir la app

**Historia de usuario:** Como persona de prueba, quiero que al cerrar y reabrir la app mi hábito siga ahí, para no tener que empezar de nuevo.

**Criterios de aceptación:**

- 8.1 **Dado** un hábito guardado, **cuando** se abre la app, **entonces** la escena arranca sin árboles en la parcela del hábito y con la cámara centrada en ella, sin que se vean los árboles antes de retirarse.
- 8.2 **Dado** un hábito guardado, **cuando** se abre la app, **entonces** no se ve el cartel de bienvenida ni el formulario, y tocar el terreno no muestra ninguna parcela.
- 8.3 **Dado** que no hay hábito guardado, **cuando** se abre la app, **entonces** se comporta como la primera apertura: árboles completos y cartel de bienvenida.
- 8.4 **Dado** que lo guardado está dañado (JSON inválido, versión desconocida o datos que no pasan las validaciones del hábito), **cuando** se abre la app, **entonces** se comporta como si no hubiera hábito guardado y no se borra lo guardado.

### Requirement 9: Guardado fiel

**Historia de usuario:** Como persona de prueba, quiero que mi hábito vuelva exactamente como lo dejé, incluidos los días cumplidos, para confiar en la app.

**Criterios de aceptación:**

- 9.1 **Dado** un hábito con nombre, "para qué", hora, parcela, semilla y días cumplidos, **cuando** se guarda y se vuelve a cargar, **entonces** todos esos datos son iguales a los originales y su estado de construcción también.
- 9.2 **Dado** un hábito con emojis o tildes en el nombre y el "para qué" vacío, **cuando** se guarda y se vuelve a cargar, **entonces** el texto es idéntico.
- 9.3 **Dado** un hábito, **cuando** se guarda, **entonces** solo se guardan nombre, para qué, hora, parcela, semilla y días cumplidos, junto con un número de versión del formato; el estado del edificio no se guarda.
- 9.4 **Dado** datos guardados con días cumplidos que excederían la regla del hábito (más de 7 días o días repetidos), **cuando** se cargan, **entonces** se tratan como datos dañados (criterio 8.4).

## Preguntas abiertas

- Ninguna.
