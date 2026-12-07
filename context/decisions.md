# Decisiones permanentes

**Última actualización:** 2026-12-07

| Fecha | Decisión | Motivo | Estado |
|---|---|---|---|
| 2026-12-06 | Stack: Flutter (estable) + Flame + Riverpod, con `flame_riverpod` como puente | Render propio y consistente, motor 2D integrado, una sola base para app y ciudad (ver guía técnica) | Vigente |
| 2026-12-06 | Capas en `lib/`: `domain/` (Dart puro), `data/` (guardado local), `game/` (escena Flame), `ui/` (widgets) | Separar lógica, persistencia, escena e interfaz | Vigente |
| 2026-12-06 | El estado del edificio se **calcula** a partir de las fechas cumplidas; nunca se guarda la etapa | Una sola fuente de verdad; función pura testeable sin pantalla | Vigente |
| 2026-12-06 | Se guarda solo: hábito (nombre, motivo, hora, parcela, semilla) y lista de fechas cumplidas | Estado mínimo; todo lo demás se deriva | Vigente |
| 2026-12-06 | MVP con construcción acelerada: 7 días cumplidos completan el edificio (estados 0 a 7) | Validar el gancho en una semana | Vigente |
| 2026-12-06 | El día cambia a la medianoche local del dispositivo | Definición única de "hoy" | Vigente |
| 2026-12-06 | Aleatoriedad con semilla guardada con el hábito | El terreno se ve igual al reabrir | Vigente |
| 2026-12-06 | Proyección isométrica con tile de 64×32 px: `pantalla = ((x − y) × 32, (x + y) × 16 − altura)`; orden de dibujo por `x + y` | Misma fórmula que el prototipo web | Vigente |
| 2026-12-06 | Orden de trabajo: el dominio puro con tests va primero (antes que el mapa) | Probar la regla de construcción sin depender de la escena | Vigente |
| 2026-12-06 | Rectángulos de color como placeholders hasta tener el arte | No bloquear el desarrollo por los assets | Vigente |
| 2026-12-06 | Guardado local: `shared_preferences` + JSON detrás de un `HabitRepository` (alternativa: `drift`) | Más simple para un solo hábito; la interfaz permite cambiarlo | **Pendiente de confirmar** |

## No se delega a la IA

- TODO: definir qué decisiones o tareas quedan siempre en manos del usuario (por ejemplo, aprobar cambios de alcance, elegir el arte, decidir el paso posterior al MVP).
