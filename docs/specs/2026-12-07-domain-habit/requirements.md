# Requirements: Dominio — hábito, función de construcción y reglas de día

**Estado:** Aprobado (2026-12-07)
**Fecha:** 2026-12-07

## Resumen

Modelo de dominio puro del MVP 1 (`lib/domain/`, sin Flutter ni Flame): el hábito con sus validaciones, la función que traduce días cumplidos en etapa del edificio y las reglas de cumplir y deshacer por día. Es la base que usan la escena, la interfaz y el guardado. Ver `context/spec.md`, secciones 5 y 6.

## Fuera de alcance

- Validez de la parcela dentro del mapa (feature "Selección de parcela").
- Guardado y conversión a JSON (feature de guardado local en `lib/data/`).
- Lectura del reloj del dispositivo y generación de la semilla: el dominio los recibe como parámetros.
- Interfaz, animaciones y herramientas de prueba.

## Requirements

### Requirement 1: Crear un hábito válido

**Historia de usuario:** Como persona de prueba, quiero crear un hábito con nombre, motivo, hora de recordatorio y parcela para empezar a construir mi edificio.

**Criterios de aceptación:**

- 1.1 **Dado** el nombre "Leer", el motivo vacío, la hora 21:30, la parcela (3, 4) y la semilla 42, **cuando** se crea el hábito, **entonces** el hábito tiene esos datos y 0 días cumplidos.
- 1.2 **Dado** el nombre "  Leer  ", **cuando** se crea el hábito, **entonces** el nombre guardado es "Leer" (sin espacios al principio ni al final). Lo mismo aplica al motivo.
- 1.3 **Dado** un nombre vacío o con solo espacios, **cuando** se crea el hábito, **entonces** se rechaza con `InvalidHabitException` indicando el campo `name`.
- 1.4 **Dado** un nombre de 25 caracteres después del recorte, **cuando** se crea el hábito, **entonces** se rechaza con `InvalidHabitException` indicando el campo `name`; con 24 caracteres se acepta.
- 1.5 **Dado** un motivo de 91 caracteres después del recorte, **cuando** se crea el hábito, **entonces** se rechaza con `InvalidHabitException` indicando el campo `purpose`; con 90 caracteres se acepta.
- 1.6 **Dado** una hora de recordatorio de 24:00, una hora negativa o 60 minutos, **cuando** se crea la hora de recordatorio, **entonces** se rechaza; 0:00 y 23:59 se aceptan.

### Requirement 2: Etapa del edificio según los días cumplidos

**Historia de usuario:** Como persona de prueba, quiero que cada día cumplido haga avanzar el edificio una etapa para ver mi progreso.

**Criterios de aceptación:**

- 2.1 **Dado** una cantidad de días cumplidos de 0 a 7, **cuando** se calcula la etapa, **entonces** el resultado es, en orden: parcela marcada, excavación, cimientos, estructura, pisos bajos, pisos altos, techo y vidrios, inaugurado.
- 2.2 **Dado** 8 o más días cumplidos, **cuando** se calcula la etapa, **entonces** el resultado es inaugurado.
- 2.3 **Dado** una cantidad negativa, **cuando** se calcula la etapa, **entonces** se rechaza con un error.
- 2.4 **Dado** un hábito con N días cumplidos, **cuando** se consulta su etapa, **entonces** coincide con la etapa calculada para N.

### Requirement 3: Cumplir el día

**Historia de usuario:** Como persona de prueba, quiero tildar el hábito de hoy para sumar un día a la obra.

**Criterios de aceptación:**

- 3.1 **Dado** un hábito no cumplido hoy, **cuando** se cumple con la fecha de hoy, **entonces** el hábito resultante tiene un día cumplido más e indica que hoy está cumplido.
- 3.2 **Dado** un hábito ya cumplido hoy, **cuando** se vuelve a cumplir con la fecha de hoy, **entonces** la cantidad de días cumplidos no cambia.
- 3.3 **Dado** un hábito, **cuando** se cumple, **entonces** el hábito original no se modifica (se obtiene uno nuevo).

### Requirement 4: Deshacer el cumplido de hoy

**Historia de usuario:** Como persona de prueba, quiero destildar el hábito el mismo día para corregir un toque equivocado.

**Criterios de aceptación:**

- 4.1 **Dado** un hábito cumplido hoy, **cuando** se deshace con la fecha de hoy, **entonces** el hábito resultante tiene un día cumplido menos e indica que hoy no está cumplido.
- 4.2 **Dado** un hábito no cumplido hoy con días cumplidos anteriores, **cuando** se deshace con la fecha de hoy, **entonces** el hábito no cambia y los días anteriores se conservan.

### Requirement 5: La obra se frena sin retroceder

**Historia de usuario:** Como persona de prueba, quiero que faltar un día frene la obra sin destruir lo construido para no sentirme castigado.

**Criterios de aceptación:**

- 5.1 **Dado** un hábito cumplido el día 1 y el día 2 y no cumplido el día 3, **cuando** se consulta su etapa el día 4, **entonces** sigue en cimientos; **y cuando** se cumple el día 4, **entonces** pasa a estructura.

### Requirement 6: Completar el hábito

**Historia de usuario:** Como persona de prueba, quiero que el hábito quede completado al cumplir 7 días para cerrar la semana con el edificio inaugurado.

**Criterios de aceptación:**

- 6.1 **Dado** un hábito con 6 días cumplidos, **cuando** se cumple un séptimo día, **entonces** el hábito está completado y su etapa es inaugurado.
- 6.2 **Dado** un hábito completado hoy (su séptimo día es hoy), **cuando** se deshace con la fecha de hoy, **entonces** vuelve a 6 días cumplidos y deja de estar completado.
- 6.3 **Dado** un hábito completado, **cuando** se cumple con una fecha que no está entre sus días cumplidos, **entonces** se rechaza con `HabitAlreadyCompletedException`.
- 6.4 **Dado** un hábito completado hoy, **cuando** se vuelve a cumplir con la fecha de hoy, **entonces** el hábito no cambia y no se rechaza.

> Regla solo para el MVP: poder destildar el séptimo día el mismo día se revisa en versiones futuras.

### Requirement 7: Día calendario local

**Historia de usuario:** Como persona de prueba, quiero que el día cambie a la medianoche de mi teléfono para poder volver a cumplir cada día.

**Criterios de aceptación:**

- 7.1 **Dado** dos momentos locales del mismo día (00:00 y 23:59), **cuando** se convierten a fecha calendario, **entonces** las fechas son iguales.
- 7.2 **Dado** las 23:59 de un día y las 00:00 del día siguiente, **cuando** se convierten a fecha calendario, **entonces** las fechas son distintas.
- 7.3 **Dado** el 31 de enero y el 31 de diciembre, **cuando** se les suma un día, **entonces** el resultado es el 1 de febrero y el 1 de enero del año siguiente.
- 7.4 **Dado** dos fechas calendario con el mismo año, mes y día, **cuando** se comparan, **entonces** son iguales.

## Preguntas abiertas

- Ninguna.
