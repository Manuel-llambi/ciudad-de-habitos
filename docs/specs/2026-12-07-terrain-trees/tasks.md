# Tareas — Terreno y árboles con semilla fija

**Estado:** Aprobado (2026-12-07)
**Fecha:** 2026-12-07
**Requisitos:** ./requirements.md
**Diseño:** ./design.md

## Resumen de tareas

Cada tarea es un ciclo TDD (test que falla → implementación → test que pasa). Verificación de cada tarea: `flutter analyze && flutter test`. Los tests viven en `test/`, espejando `lib/` (`test/game/scatter/`, `test/game/terrain/`, `test/game/`). `lib/game/scatter/` es Dart puro (solo `dart:math`, `lib/game/map_config.dart` y `lib/domain/plot.dart`): sin imports de Flutter ni Flame, como `lib/game/iso/`. `lib/game/terrain/` usa Flame y `dart:ui`, sin imports desde ni hacia `lib/ui/`. Los widgets importan `package:material_ui/material_ui.dart`, no `package:flutter/material.dart`. Las comparaciones de `Point<double>` fraccionarios usan `isPointCloseTo` de `test/game/iso/point_matchers.dart`. Las constantes nuevas de `MapConfig` se declaran en la tarea que primero las usa. `flame: ^1.38.2` ya está en `pubspec.yaml`; no hace falta agregar dependencias.

| ID | Tarea | Requisitos | Estado |
|----|-------|------------|--------|
| T1 | `SeededRandom` (mulberry32 de 32 bits) con valores fijados | 2.1, 2.3 | [x] Hecho |
| T2 | `DecorKind`, `Decor` y `pickKind` por franjas de pesos | 4.1 | [x] Hecho |
| T3 | `scatterDecor`: margen, distancia mínima, corte por intentos y semilla del terreno | 2.1, 2.2, 2.4, 3.1, 3.2, 3.3, 4.2 | [x] Hecho |
| T4 | Orden por profundidad de `scatterDecor` y `depthPriority` | 3.4, 5.1 | [x] Hecho |
| T5 | `scatterTufts` y `cloudCenters` | 1.4, 6.1 | [x] Hecho |
| T6 | `touchesPlot` y `decorOutsidePlot` | 9.1, 9.2, 9.3, 9.4 | [x] Hecho |
| T7 | `SceneColors` del suelo y `GroundLayer`: borde y damero | 1.1, 1.2, 1.3, 5.2 | [x] Hecho |
| T8 | `GroundLayer`: nubes y motitas | 1.4, 6.1 | [x] Hecho |
| T9 | `SceneColors` de vegetación y `paintDecor` para los 7 tipos | 4.3 | [x] Hecho |
| T10 | `DecorPictures`: un `Picture` por tipo, grabado una vez | 8.1 | [x] Hecho |
| T11 | `DecorComponent`: posición, prioridad y `render` | 5.1 | [x] Hecho |
| T12 | `CityGame`: `GroundLayer` reemplaza a `TerrainPlaceholder` y fondo `mapBackground` | 1.3, 5.2, 6.2, 7.1, 7.2 | [x] Hecho |
| T13 | `CityGame`: un `DecorComponent` por elemento de la distribución | 5.1, 7.1 | [x] Hecho |
| T14 | `CityGame.clearPlot` | 9.5 | [x] Hecho |
| T16 | Tronco que llega a la copa | 4.3, 8.2 | [x] Hecho |
| T15 | Verificación manual de fluidez y fidelidad en el A55 | 8.1, 8.2 | [x] Hecho |

### Cobertura de requisitos

| Criterio | Tarea |
|----------|-------|
| 1.1 | T7 |
| 1.2 | T7 |
| 1.3 | T7 (nada del suelo fuera del rombo salvo borde y nubes), T12 (color de fondo del juego) |
| 1.4 | T5 (posiciones dentro del rombo), T8 (dibujo en `grassTuft`) |
| 2.1 | T1 (secuencia), T3 (distribución) |
| 2.2 | T3 |
| 2.3 | T1 |
| 2.4 | T3 |
| 3.1, 3.2, 3.3 | T3 |
| 3.4 | T4 |
| 4.1 | T2 |
| 4.2 | T3 |
| 4.3 | T9, T16 (tronco unido a la copa) |
| 5.1 | T4 (fórmula), T11 (componente), T13 (escena) |
| 5.2 | T7 (`priority = -1`), T12 (primero en el `world`) |
| 6.1 | T5 (centros), T8 (dibujo en esos centros) |
| 6.2 | T12 |
| 7.1 | T12 (un suelo, sin `TerrainPlaceholder`), T13 (45 elementos) |
| 7.2 | T12 |
| 8.1 | T10 (soporte: un `Picture` por tipo), T15 (medición) |
| 8.2 | T16 (corrección detectada en T15: tronco cortado antes de la copa), T15 |
| 9.1, 9.2, 9.3, 9.4 | T6 |
| 9.5 | T14 |

## T1 — `SeededRandom` (mulberry32 de 32 bits) con valores fijados

**Requisitos:** 2.1, 2.3
**Depende de:** ninguno

**Descripción:**

Crear `lib/game/scatter/seeded_random.dart` con `class SeededRandom` (design.md, SeededRandom): `SeededRandom(int seed)` guarda `estado = seed & 0xFFFFFFFF`; `int nextUint32()` implementa mulberry32 de 32 bits; `double nextDouble()` = `nextUint32() / 2^32`. Dart puro, sin `dart:math` `Random`. Con `M = 0xFFFFFFFF` e `imul(a, b) = (a * b) & M` (en la VM los `int` son de 64 bits: el producto puede desbordar, pero sus 32 bits bajos son los de `Math.imul`), cada paso es:

```
estado = (estado + 0x6D2B79F5) & M
t = imul(estado ^ (estado >> 15), estado | 1)
t = ((t + imul(t ^ (t >> 7), t | 61)) & M) ^ t
return (t ^ (t >> 14)) & M
```

Los valores esperados de los tests están **precalculados por el planner** con esa definición y cruzados contra la implementación de referencia de mulberry32 en JavaScript (Node, `Math.imul` y `>>> 0`) y contra una en Python con máscara de 32 bits: las tres coinciden. Si la implementación da otros valores, el error está en la implementación, no en el test. Tests en `test/game/scatter/seeded_random_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.3 — con semilla 2026, los primeros cinco `nextUint32()` son `1955961175, 1324980858, 2839649622, 2656330836, 654038057`; con semilla 0 son `1144304738, 1416247, 958946056, 627933444, 2007157716`. Falla si falta una máscara, si se usa `>>` sobre un valor sin enmascarar o si se usa `Random`.
- 2.3 — con semilla 2026, el primer `nextDouble()` es `1955961175 / 4294967296` (≈ 0,45540769933722913, `closeTo` 1e-15).
- 2.1 — dos `SeededRandom(2026)` independientes devuelven la misma secuencia de 100 `nextUint32()`.
- Diseño (sin requisito propio) — 10 000 `nextDouble()` con semilla 2026 están todos en [0, 1); `SeededRandom(2026 + 0x100000000)` da la misma secuencia que `SeededRandom(2026)` (el estado se enmascara a 32 bits).

**Decision log:**

- 2026-12-07 — Los valores esperados se copiaron de la tarea y se volvieron a cruzar contra mulberry32 de referencia en Node antes de implementar — **Justificación:** confirmar que el test fija la secuencia correcta.
- 2026-12-07 — Se verificó con dos mutaciones (sin máscara en el primer paso; `>> 16` en vez de `>> 15`): falla el test de la secuencia de referencia en ambas; se restauró — **Justificación:** confirmar que cualquier desvío del algoritmo se detecta.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/scatter/seeded_random_test.dart` (5 tests: secuencia de referencia, `nextDouble`, repetibilidad, rango, semilla a 32 bits)
- **Notas:** ninguna.

## T2 — `DecorKind`, `Decor` y `pickKind` por franjas de pesos

**Requisitos:** 4.1
**Depende de:** ninguno

**Descripción:**

Crear `lib/game/scatter/decor.dart` con el `enum DecorKind` (7 valores con `weight` y `radius` tal cual design.md, DecorKind y Decor), `class Decor` (`kind`, `tile: Point<double>`, con `==` y `hashCode` por valor; lo usa la comparación de listas de 2.1 en T3) y `DecorKind pickKind(double r)`, que recorre el enum en orden acumulando pesos y devuelve el primer tipo cuya franja contiene a `r`; `assert(r >= 0 && r < 1)` (design.md, Manejo de errores). Límites acumulados: 0,22 · 0,32 · 0,54 · 0,59 · 0,75 · 0,88 · 1. Ojo: la suma acumulada en `double` da, por ejemplo, `0.5900000000000001`; por eso los tests prueban cada límite con `límite ± 1e-9` y no con el valor exacto. Dart puro. Tests en `test/game/scatter/decor_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.1 — para cada límite `L` entre franjas, `pickKind(L − 1e-9)` es el tipo de la franja anterior y `pickKind(L + 1e-9)` el siguiente: `roundTree`/`bigTree` en 0,22, `bigTree`/`pine` en 0,32, `pine`/`cherry` en 0,54, `cherry`/`bush` en 0,59, `bush`/`flowers` en 0,75, `flowers`/`rock` en 0,88. Además `pickKind(0) == roundTree` y `pickKind(0.999999) == rock`. Falla si el enum se recorre en otro orden o si se compara contra el peso propio en vez del acumulado.
- 4.1 (cerezo) — `DecorKind.cherry.weight` es estrictamente menor que el de cualquier otro tipo, y la suma de los pesos es 1 (`closeTo` 1e-9).
- Diseño (Manejo de errores) — `pickKind(1.0)` y `pickKind(-0.1)` lanzan `AssertionError`.
- Diseño (sin requisito propio) — `Decor(DecorKind.pine, Point(1.5, 2.0)) == Decor(DecorKind.pine, Point(1.5, 2.0))` con el mismo `hashCode`, y es distinto si cambia el tipo o la posición.

**Decision log:**

- 2026-12-07 — `pickKind` devuelve el último tipo si el redondeo deja `r` por encima de la suma acumulada — **Justificación:** los pesos suman 1 solo aproximadamente en `double`.
- 2026-12-07 — Se verificó con dos mutaciones (comparar contra el peso propio en vez del acumulado; cerezo con peso 0,15): fallan el test de franjas y el del cerezo, respectivamente; se restauró — **Justificación:** confirmar que las franjas y la rareza del cerezo están cubiertas.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/scatter/decor_test.dart` (4 tests: franjas, rango inválido, cerezo y suma de pesos, igualdad de `Decor`)
- **Notas:** ninguna.

## T3 — `scatterDecor`: margen, distancia mínima, corte por intentos y semilla del terreno

**Requisitos:** 2.1, 2.2, 2.4, 3.1, 3.2, 3.3, 4.2
**Depende de:** T1, T2

**Descripción:**

Agregar a `MapConfig` `terrainSeed = 2026`, `decorCount = 45` y `decorMaxAttempts = 2000` (design.md, MapConfig). Crear `lib/game/scatter/scatter.dart` con `List<Decor> scatterDecor(int seed, {int count = MapConfig.decorCount, int maxAttempts = MapConfig.decorMaxAttempts})` según el algoritmo de design.md (Distribución): en cada intento, `kind = pickKind(rng.nextDouble())`, `x = r + rng.nextDouble() × (16 − 2r)`, `y` igual, con `r = kind.radius`; se acepta si la distancia a cada aceptado es ≥ la suma de los radios; corta al llegar a `count` o a `maxAttempts`. El orden por profundidad es T4: en esta tarea la lista sale en orden de aceptación. Una simulación del planner con este algoritmo (en Python, con el mulberry32 de T1) da 45 elementos en 50 intentos con la semilla 2026 y los 7 tipos presentes; si la implementación no los da, se revisa primero la implementación y solo después se cambia la semilla (design.md, Manejo de errores), anotándolo en el Decision log. Tests en `test/game/scatter/scatter_test.dart`; las propiedades 3.1 y 3.2 se comprueban para las semillas 0 a 19 y para `terrainSeed`.

**Criterios de aceptación (trazados desde requirements.md):**

- 2.1 — `scatterDecor(2026)` calculado dos veces da listas iguales (`equals`, mismo tipo y posición en el mismo orden).
- 2.2 — `scatterDecor(2026)` y `scatterDecor(2027)` difieren.
- 2.4 — `scatterDecor(MapConfig.terrainSeed)` tiene exactamente 45 elementos.
- 3.1 — cada elemento cumple `radio ≤ x ≤ 16 − radio` y lo mismo para `y`. Falla con margen 0.
- 3.2 — cada par cumple `distancia ≥ radio_a + radio_b` (con tolerancia de 1e-9 hacia abajo). Falla si se acepta con `>` invertido o si se compara contra un solo radio.
- 3.3 — `scatterDecor(2026, count: 10000)` termina, devuelve menos de 10 000 elementos (más de 0) y cumple 3.1 y 3.2; `scatterDecor(2026, count: 45, maxAttempts: 10)` devuelve como máximo 10. Falla si se cuentan solo los intentos aceptados.
- 4.2 — en `scatterDecor(MapConfig.terrainSeed)` aparecen los 7 valores de `DecorKind`.

**Decision log:**

- 2026-12-07 — La semilla 2026 se mantiene: produce 45 elementos y los 7 tipos, como anticipó la simulación del planner — **Justificación:** cumple 2.4 y 4.2 sin cambios.
- 2026-12-07 — Se verificó con dos mutaciones (sin margen al borde; distancia mínima con un solo radio): fallan los tests de reparto y de pedido imposible; se restauró — **Justificación:** confirmar que 3.1 y 3.2 están cubiertos. No se mutó el conteo de intentos: la mutación natural (contar solo los aceptados) cuelga el test de 10 000 en vez de hacerlo fallar.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/scatter/scatter_test.dart` (7 tests: determinismo, semillas distintas, 45 elementos, 7 tipos, margen y separación en 21 semillas, pedido imposible, tope de intentos)
- **Notas:** ninguna.

## T4 — Orden por profundidad de `scatterDecor` y `depthPriority`

**Requisitos:** 3.4, 5.1
**Depende de:** T3

**Descripción:**

`scatterDecor` ordena la lista antes de devolverla por `x + y` creciente y, en empate, por `y` (design.md, Distribución y Modelos de datos). Agregar a `scatter.dart` `int depthPriority(Point<double> tile)` = `((x + y) × 1000).floor()` (design.md; la usa `DecorComponent` en T11). Tests en `test/game/scatter/scatter_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 3.4 — para las semillas 0 a 19 y `terrainSeed`, cada par consecutivo `(a, b)` cumple `a.x + a.y < b.x + b.y`, o son iguales y `a.y ≤ b.y`. Falla con el orden invertido o sin ordenar.
- 3.4 (desempate) — el comparador, probado sobre una lista armada a mano con dos `Decor` de igual `x + y` ((3, 5) y (5, 3)), deja primero el de menor `y`. Para probarlo sin depender del azar, el ordenamiento se extrae a una función pública `List<Decor> sortByDepth(List<Decor> decor)` en `scatter.dart` (no está en design.md; se anota en el Decision log). Se evita `@visibleForTesting`: en Dart puro obligaría a importar `package:flutter/foundation.dart` o a declarar `meta` en `pubspec.yaml` (el lint `depend_on_referenced_packages` lo exige).
- 5.1 — `depthPriority(Point(1, 2)) == 3000`, `depthPriority(Point(1.2345, 0)) == 1234`, y `depthPriority(a) < depthPriority(b)` para `a = (2.0, 3.0)`, `b = (2.0, 3.002)`: mayor `x + y` da mayor prioridad. En `scatterDecor(terrainSeed)` las prioridades son no decrecientes en el orden de la lista.

**Decision log:**

- 2026-12-07 — Se agregó la función pública `sortByDepth` en `scatter.dart` (no figura en design.md) — **Justificación:** probar el desempate por `y` con una lista armada a mano, sin `@visibleForTesting` en Dart puro.
- 2026-12-07 — Se verificó con dos mutaciones (desempate invertido; lista sin ordenar): fallan el test de desempate y los de orden y prioridad, respectivamente; se restauró — **Justificación:** confirmar que 3.4 y 5.1 están cubiertos.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/scatter/scatter_test.dart`, grupo `depth order` (3 tests: orden en 21 semillas, desempate, `depthPriority`)
- **Notas:** ninguna.

## T5 — `scatterTufts` y `cloudCenters`

**Requisitos:** 1.4, 6.1
**Depende de:** T1, T3 (crea `scatter.dart` y su test)

**Descripción:**

Agregar `tuftCount = 60` a `MapConfig` y a `scatter.dart` `List<Point<double>> scatterTufts(int seed, {int count = MapConfig.tuftCount})`, que usa `SeededRandom(seed + 1)` (design.md, Distribución) y genera cada punto como `x = 0.1 + rng.nextDouble() × 15.8`, `y` igual, en ese orden (interpretación del planner de "posiciones en [0,1; 15,9]"; si se elige otra fórmula dentro del mismo rango, se anota en el Decision log y se ajusta el test). Agregar también la constante `cloudCenters` con los cuatro centros del diseño. Se juntan en una tarea porque son los dos insumos planos que consume `GroundLayer` en T8 y `cloudCenters` sola es una constante sin ciclo propio. Tests en `test/game/scatter/scatter_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.4 — `scatterTufts(MapConfig.terrainSeed)` tiene 60 puntos y todos cumplen `0 ≤ x, y ≤ 16` (en tile), es decir, dentro del rombo; dos llamadas dan la misma lista.
- Diseño (semilla propia) — el primer punto de `scatterTufts(2026)` es `(0.1 + d₁ × 15.8, 0.1 + d₂ × 15.8)` con `d₁, d₂` los dos primeros `nextDouble()` de `SeededRandom(2027)`. Falla si las motitas usan la misma semilla que los elementos (mutación del diseño).
- 6.1 — para cada centro de `cloudCenters`, `worldToTile(centro)` tiene algún eje fuera de [0, 16].

**Decision log:**

- 2026-12-07 — Fórmula de las motitas `0.1 + d × (size − 0.2)` con `SeededRandom(seed + 1)`, confirmada por el usuario al aprobar tasks.md — **Justificación:** rango [0,1; 15,9] del diseño y secuencia propia.
- 2026-12-07 — Se verificó con dos mutaciones (motitas con la semilla de los elementos; una nube en (100, 200), sobre el mapa): falla el test correspondiente en cada caso; se restauró — **Justificación:** confirmar que la semilla propia y 6.1 están cubiertos.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/scatter/scatter_test.dart`, grupos `scatterTufts` (2 tests) y `cloudCenters` (1 test)
- **Notas:** ninguna.

## T6 — `touchesPlot` y `decorOutsidePlot`

**Requisitos:** 9.1, 9.2, 9.3, 9.4
**Depende de:** T2, T4

**Descripción:**

Crear `lib/game/scatter/plot_clearing.dart` con `bool touchesPlot(Decor decor, Plot plot)` (distancia euclídea del punto `decor.tile` al cuadrado `[px, px + 2] × [py, py + 2]`, 0 si está adentro, comparada con `< decor.kind.radius`) y `List<Decor> decorOutsidePlot(List<Decor> decor, Plot plot)` (design.md, Despeje de la parcela). Importa `lib/domain/plot.dart`. Como el radio sale del tipo y ningún `DecorKind` tiene radio 0,6 ni 0,4, los ejemplos de 9.2 y 9.3 se prueban con casos equivalentes con `bigTree` (radio 0,5) y `flowers` (radio 0,2), manteniendo la relación distancia/radio de los ejemplos. Tests en `test/game/scatter/plot_clearing_test.dart`, con `Plot(4, 4)` salvo indicación.

**Criterios de aceptación (trazados desde requirements.md):**

- 9.1 — `flowers` en (5, 5) (centro) y `bigTree` en (4, 6) (esquina, sobre el borde) tocan la parcela.
- 9.2 — `bigTree` en (6.4, 5) (distancia 0,4 < 0,5) toca. Caso en diagonal: `bigTree` en (6.3, 6.45) (distancia euclídea ≈ 0,54; la mayor distancia por eje es 0,45) **no** toca y en (6.2, 6.3) (distancia ≈ 0,36) sí: falla si la distancia se mide por eje en vez de euclídea. (No se usa un caso diagonal con distancia exactamente igual al radio: en `double` la resta 6,3 − 6 no es exacta.)
- 9.3 — `bigTree` en (6.6, 5) (distancia 0,6 ≥ 0,5) y en (6.5, 5) (distancia igual al radio, solo toca el borde) no tocan; `flowers` en (6.5, 5) (0,5 ≥ 0,2) no toca. Falla con `≤` en vez de `<`.
- 9.4 — con `scatterDecor(MapConfig.terrainSeed)` y `Plot(12, 3)`, `decorOutsidePlot` devuelve exactamente la lista original filtrada por `!touchesPlot` en el mismo orden, ninguno de los que quedan toca la parcela y se retiró al menos uno (la simulación del planner da 4 retirados; el test solo exige ≥ 1, para no depender del número exacto).

**Decision log:**

- 2026-12-07 — `touchesPlot` calcula el punto más cercano de la parcela con `clamp` por eje y compara la distancia euclídea a ese punto — **Justificación:** da 0 adentro, la distancia al borde a los costados y a la esquina en diagonal, con una sola fórmula.
- 2026-12-07 — Se verificó con dos mutaciones (`<=` en vez de `<`; distancia máxima por eje en vez de euclídea): falla el test del borde y el de la diagonal, respectivamente; se restauró — **Justificación:** confirmar que 9.3 y el caso diagonal de 9.2 están cubiertos.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/scatter/plot_clearing_test.dart` (5 tests: sobre la parcela, copa que toca, diagonal, a distancia del radio o más, `decorOutsidePlot`)
- **Notas:** ninguna.

## T7 — `SceneColors` del suelo y `GroundLayer`: borde y damero

**Requisitos:** 1.1, 1.2, 1.3, 5.2
**Depende de:** ninguno

**Descripción:**

Crear `lib/game/terrain/scene_colors.dart` con `abstract final class SceneColors` y, en esta tarea, solo los tokens que usa: `mapEdgeLight` (`#E3C9A3`), `mapEdgeShadow` (`#CDAE86`), `grassLight` (`#B7DA9A`), `grassDark` (`#AED493`) (design.md, SceneColors; valores de `context/design-system.md`, Escena: fondo y suelo). Agregar `edgeThickness = 9` a `MapConfig`. Crear `lib/game/terrain/ground_layer.dart` con `class GroundLayer extends Component` (`priority = -1`), que en `onLoad` arma las capas cara izquierda del borde (`mapEdgeLight`, polígono (−512, 256), (0, 512), (0, 512 + 9), (−512, 256 + 9)), cara derecha (`mapEdgeShadow`, (0, 512), (512, 256), (512, 256 + 9), (0, 512 + 9)) y damero (`grassLight`/`grassDark` con `terrainTiles()`), y graba un `Picture`; `render` hace `drawPicture` y `onRemove` hace `dispose` (design.md, GroundLayer). Expone `@visibleForTesting List<({Path path, Color color})> get layers` en orden de dibujo. Las nubes y las motitas se suman en T8. Tests en `test/game/terrain/ground_layer_test.dart`, llamando a `onLoad()` directamente y consultando `Path.contains` en la capa de cada color.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.1 — el centro del tile (0, 0), punto (0, 16), está en la capa `grassLight` y no en la `grassDark`; el del tile (1, 0), punto (32, 32), al revés. Falla con los tonos invertidos.
- 1.2 — el punto (−256, 388) (4 px debajo del lado izquierdo inferior) está en la capa `mapEdgeLight` y (256, 388) en la `mapEdgeShadow`; los puntos (−256, 395) y (256, 395) (13 px debajo) no están en ninguna capa. Falla si las caras están intercambiadas o si el grosor no es 9.
- 1.3 — el punto (0, −10), fuera del rombo, no está en ninguna capa (ahí se ve el fondo del juego, T12).
- 5.2 — `GroundLayer().priority == -1`.
- Diseño (sin requisito propio) — los colores de `layers` en orden son `mapEdgeLight`, `mapEdgeShadow` y los dos del damero (el borde debajo del pasto); `SceneColors` tiene los cuatro valores hex de arriba; `render` sobre un `Canvas` de `PictureRecorder` no lanza después de `onLoad`.

**Decision log:**

- 2026-12-07 — Las caras del borde se arman desde las esquinas en tile (`tileToWorld`) en vez de escribir los puntos del mundo — **Justificación:** siguen siendo correctas si cambia el tamaño del mapa.
- 2026-12-07 — Se verificó con dos mutaciones (colores de las caras intercambiados; grosor 15 en vez de 9): falla el test del borde en ambas; se restauró — **Justificación:** confirmar que 1.2 está cubierto.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/terrain/ground_layer_test.dart` (7 tests: damero, borde, afuera, orden de capas, prioridad, valores de tokens, render)
- **Notas:** `GroundLayer` todavía no está en la escena; se monta en T12.

## T8 — `GroundLayer`: nubes y motitas

**Requisitos:** 1.4, 6.1
**Depende de:** T5, T7

**Descripción:**

Agregar a `SceneColors` `cloud` (`#FFF8EE`) y `grassTuft` (`#8FC074`). `GroundLayer` suma dos capas (design.md, GroundLayer): primero las nubes (`cloud` al 95 % de opacidad; una forma blanda de óvalos solapados alrededor de cada punto de `cloudCenters`, a criterio de quien implementa) y al final las motitas (`grassTuft`, trazos cortos en "v" alrededor de `tileToWorld(p)` para cada `p` de `scatterTufts(MapConfig.terrainSeed)`). Las motitas son trazos: si el `record` de `layers` necesita el estilo del `Paint` (relleno o trazo), se agrega un campo y se anota en el Decision log. Tests en `test/game/terrain/ground_layer_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 1.4 — hay una capa `grassTuft`, es la última, y los límites (`getBounds`) de su `Path` quedan dentro del rectángulo del rombo, (−512, 0)–(512, 512).
- 6.1 — la primera capa es la de las nubes: su color tiene los canales RGB de `cloud` y opacidad ≈ 0,95 (`closeTo` 0,01), y su `Path` contiene cada punto de `cloudCenters`.
- Diseño (sin requisito propio) — el orden completo de colores es nubes, `mapEdgeLight`, `mapEdgeShadow`, damero, `grassTuft`; los tests de T7 siguen pasando sin cambios; `render` no lanza.

**Decision log:**

- 2026-12-07 — `GroundLayerPart` suma `strokeWidth` (null = relleno) — **Justificación:** las motitas son trazos; la tarea lo preveía.
- 2026-12-07 — Se reemplazó el test de T7 "edge first" por uno con el orden completo (nubes, borde, damero, motitas) — **Justificación:** las nubes pasan a ser la primera capa, así que el test anterior dejaba de valer por diseño, no por un error.
- 2026-12-07 — Nube: óvalo de 84×26 más dos círculos (radios 15 y 18) encima; motita: "v" de 4×3 px con trazo de 1,2 — **Justificación:** forma blanda a criterio de quien implementa, según la tarea.
- 2026-12-07 — Se verificó con dos mutaciones (nubes opacas; nubes corridas 200 px): falla el test de las nubes en ambas; se restauró — **Justificación:** confirmar que 6.1 y la opacidad están cubiertos.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/terrain/ground_layer_test.dart` (9 tests; nuevos: orden completo, nubes, motitas dentro del mapa)
- **Notas:** ninguna.

## T9 — `SceneColors` de vegetación y `paintDecor` para los 7 tipos

**Requisitos:** 4.3
**Depende de:** T2, T7 (crea `scene_colors.dart`)

**Descripción:**

Agregar a `SceneColors` los tokens de vegetación, flores y sombra que lista design.md (SceneColors): `treeLight`, `tree`, `treeShadow`, `pine`, `pineLight`, `pineShadow`, `cherry`, `cherryLight`, `cherryShadow`, `trunk`, `trunkShadow` (`#6E4630`), `rock`, `rockLight`, `rockHighlight` (`#E3DACD`), `orange`, `yellow`, `coral`, `cream` y `contactShadow` (`ink` `#2B2520` al 13 %, es decir `Color(0x212B2520)`), con los valores de `context/design-system.md`. Crear `lib/game/terrain/decor_painters.dart` con `void paintDecor(Canvas canvas, DecorKind kind)`: base en (0, 0), hacia y negativa, un `switch` exhaustivo que delega en una función privada por tipo; estilo y tamaños de design.md (Dibujo de elementos): círculos solapados en tres tonos, pinos en dos mitades, sin contornos, sombra de contacto en elipse corrida a la derecha. La fidelidad visual se revisa a mano en T15 (8.2). Tests en `test/game/terrain/decor_painters_test.dart`, con un `Canvas` falso que implementa `Canvas` y registra los `Paint` que recibe (vía `noSuchMethod`), más un `PictureRecorder` real.

**Criterios de aceptación (trazados desde requirements.md):**

- 4.3 — para cada uno de los 7 `DecorKind`, `paintDecor` sobre un `Canvas` de `PictureRecorder` no lanza.
- 4.3 (tokens) — para cada tipo, todos los colores de los `Paint` registrados por el `Canvas` falso pertenecen a `SceneColors`, todos los `Paint` son de relleno (`PaintingStyle.fill`, sin contornos) y entre ellos está `contactShadow`. Falla si un dibujo usa un color literal fuera de los tokens.
- Diseño (sin requisito propio) — `SceneColors` tiene los valores hex de `context/design-system.md` para cada token agregado (incluidos `trunkShadow`, `rockHighlight` y `contactShadow`).

**Decision log:**

- 2026-12-07 — El test compara colores con `toARGB32()` y no con `==` — **Justificación:** `Paint.color` devuelve un `Color` reconstruido cuyos canales en coma flotante difieren mínimamente de la constante (se vio con `contactShadow`, alfa 0x21).
- 2026-12-07 — Formas: copa = tres círculos (sombra, base, luz); pino = tres pisos en dos mitades; cerezo con cuatro flores `cream`; flores con tallo `tree`; roca = óvalos `rock`, `rockLight` y resalte — **Justificación:** estilo y tamaños de design.md; la fidelidad se revisa a mano en T15.
- 2026-12-07 — Se verificó con dos mutaciones (un verde literal en el pino; roca sin sombra de contacto): falla el test de tokens del tipo afectado; se restauró — **Justificación:** confirmar que el test detecta colores fuera de los tokens y la falta de sombra.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/terrain/decor_painters_test.dart` (15 tests: 2 por tipo y valores de los tokens)
- **Notas:** ninguna.

## T10 — `DecorPictures`: un `Picture` por tipo, grabado una vez

**Requisitos:** 8.1
**Depende de:** T9

**Descripción:**

Crear `lib/game/terrain/decor_pictures.dart` con `class DecorPictures` (design.md, DecorPictures): `Picture operator [](DecorKind kind)` graba con `paintDecor` la primera vez que se pide cada tipo y devuelve el mismo `Picture` después; `void dispose()` libera los grabados. Traza a 8.1 como soporte (grabar una vez evita repetir el dibujo vectorial en cada frame); la medición de 8.1 es T15. Tests en `test/game/terrain/decor_pictures_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 8.1 (soporte) — `identical(pictures[DecorKind.pine], pictures[DecorKind.pine])` es verdadero; dos tipos distintos dan `Picture` distintos. Falla si se graba en cada pedido.
- Diseño (Manejo de errores, "Juego removido") — después de `dispose()`, cada `Picture` pedido antes tiene `debugDisposed == true`.

**Decision log:**

- 2026-12-07 — Se verificó con dos mutaciones (grabar en cada pedido; `dispose` sin liberar): falla el test correspondiente en cada caso; se restauró — **Justificación:** confirmar el reuso y la liberación.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/terrain/decor_pictures_test.dart` (2 tests: reuso por tipo, `dispose`)
- **Notas:** ninguna.

## T11 — `DecorComponent`: posición, prioridad y `render`

**Requisitos:** 5.1
**Depende de:** T4, T10

**Descripción:**

Crear `lib/game/terrain/decor_component.dart` con `class DecorComponent extends PositionComponent` (design.md, DecorComponent): `DecorComponent(this.decor, this._pictures)`, `position = tileToWorld(decor.tile)` como `Vector2`, `priority = depthPriority(decor.tile)`, y `render` hace `canvas.drawPicture(_pictures[decor.kind])`. Tests en `test/game/terrain/decor_component_test.dart`.

**Criterios de aceptación (trazados desde requirements.md):**

- 5.1 — para `Decor(DecorKind.roundTree, Point(3.5, 2.25))`, `priority == depthPriority(Point(3.5, 2.25)) == 5750`; un `DecorComponent` con mayor `x + y` tiene mayor `priority`.
- Diseño (sin requisito propio) — `position` es `tileToWorld(3.5, 2.25)` = (40, 92); `render` sobre un `Canvas` de `PictureRecorder` no lanza.

**Decision log:**

- 2026-12-07 — El rojo se confirmó quitando la implementación ya escrita y corriendo el test (falla al no encontrar `decor_component.dart`); después se restauró — **Justificación:** mantener el paso rojo del ciclo aunque el código se escribió antes de correr el test.
- 2026-12-07 — Se verificó con dos mutaciones (prioridad solo por `x`; posición sin proyectar): falla el test correspondiente en cada caso; se restauró — **Justificación:** confirmar que 5.1 y la posición están cubiertos.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/terrain/decor_component_test.dart` (3 tests: posición, prioridad, render)
- **Notas:** ninguna.

## T12 — `CityGame`: `GroundLayer` reemplaza a `TerrainPlaceholder` y fondo `mapBackground`

**Requisitos:** 1.3, 5.2, 6.2, 7.1, 7.2
**Depende de:** T8

**Descripción:**

Agregar `mapBackground` (`#FFF1DD`) a `SceneColors` (primera tarea que lo usa). En `lib/game/city_game.dart` (design.md, CityGame): `onLoad` hace `world.add(GroundLayer())` en lugar de `TerrainPlaceholder()`, y `backgroundColor()` devuelve `SceneColors.mapBackground`. Eliminar `lib/game/terrain_placeholder.dart` y `test/game/terrain_placeholder_test.dart` (design.md, Arquitectura). En `test/game/city_game_test.dart`, reemplazar el test `adds the terrain to the world` (que importa `TerrainPlaceholder`) por los de abajo, usando `pumpCityGame`; los tests de cámara, arrastre, pellizco y rueda siguen pasando sin cambios.

**Criterios de aceptación (trazados desde requirements.md):**

- 7.1 (suelo) — después de cargar, `game.world.children.whereType<GroundLayer>()` tiene exactamente un elemento y `lib/game/terrain_placeholder.dart` ya no existe (no quedan referencias a `TerrainPlaceholder` en `lib/` ni `test/`; `flutter analyze` pasa).
- 7.2 / 1.3 — `game.backgroundColor() == SceneColors.mapBackground` y `SceneColors.mapBackground == Color(0xFFFFF1DD)`.
- 5.2 — el primer hijo de `game.world.children` es el `GroundLayer`.
- 6.2 — el `GroundLayer` (que contiene las nubes, T8) es hijo de `game.world`, no de `game.camera.viewport`: se mueve con la cámara como el resto del mapa.

**Decision log:**

- 2026-12-07 — Se verificó con una mutación (sin `backgroundColor()`): falla el test del fondo; se restauró — **Justificación:** confirmar 7.2. El test de "suelo primero" (5.2) recién discrimina cuando hay elementos en el mundo (T13), donde se revisa.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/city_game_test.dart`, grupo `ground` (4 tests: un suelo, fondo, suelo primero, nubes en el mundo)
- **Notas:** se eliminaron `lib/game/terrain_placeholder.dart` y `test/game/terrain_placeholder_test.dart`.

## T13 — `CityGame`: un `DecorComponent` por elemento de la distribución

**Requisitos:** 5.1, 7.1
**Depende de:** T3, T4, T11, T12

**Descripción:**

`CityGame` crea un `DecorPictures` propio y en `onLoad` agrega al `world` un `DecorComponent(decor, pictures)` por cada elemento de `scatterDecor(MapConfig.terrainSeed)`, en el orden de la lista; `onRemove` llama a `pictures.dispose()` (design.md, CityGame y Flujo de datos; el `dispose` está cubierto por el test de T10 y acá no tiene test propio). Tests en `test/game/city_game_test.dart` con `pumpCityGame`.

**Criterios de aceptación (trazados desde requirements.md):**

- 7.1 — después de cargar, `game.world.children.whereType<DecorComponent>()` tiene 45 elementos y la lista de sus `decor`, en el orden de los hijos, es igual a `scatterDecor(MapConfig.terrainSeed)`.
- 5.1 — cada `DecorComponent` del `world` tiene `priority == depthPriority(decor.tile)`, y la secuencia de `decor.tile.x + decor.tile.y` en el orden de los hijos es no decreciente. Falla si se agregan con prioridad 0 en otro orden.
- Diseño (sin requisito propio) — el `GroundLayer` sigue siendo el primer hijo (los tests de T12 siguen pasando).

**Decision log:**

- 2026-12-07 — `CityGame` crea su propio `DecorPictures` y lo libera en `onRemove` (sin test propio, como prevé la tarea) — **Justificación:** el `dispose` ya está cubierto en T10.
- 2026-12-07 — Se verificó con mutaciones: elementos al revés y con prioridad 0 hacen fallar los dos tests de elementos; un `GroundLayer` con prioridad 100000 hace fallar "suelo primero" de T12. Se descartó la mutación "suelo con prioridad 0": no rompe nada porque todo elemento tiene prioridad ≥ ~600 (su `x + y` es al menos el doble de su radio) — **Justificación:** confirmar 5.1, 7.1 y 5.2 con mutaciones que realmente alteran el orden.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/city_game_test.dart`, grupo `decor` (2 tests: 45 elementos en orden, prioridades por profundidad)
- **Notas:** ninguna.

## T14 — `CityGame.clearPlot`

**Requisitos:** 9.5
**Depende de:** T6, T13

**Descripción:**

Agregar a `CityGame` `void clearPlot(Plot plot)`: recorre los `DecorComponent` del `world` y hace `removeFromParent()` de los que cumplen `touchesPlot(component.decor, plot)` (design.md, CityGame y Flujo de datos, Despeje). No lo llama nadie todavía (requirements.md, Fuera de alcance). Tests en `test/game/city_game_test.dart`; como Flame procesa las bajas en el siguiente ciclo, después de `clearPlot` se hace `await tester.pump()` antes de consultar el `world`.

**Criterios de aceptación (trazados desde requirements.md):**

- 9.5 — con `Plot(12, 3)`: los `decor` de los `DecorComponent` que quedan son exactamente `decorOutsidePlot(scatterDecor(terrainSeed), Plot(12, 3))`, en el mismo orden; se retiró al menos uno; sigue habiendo exactamente un `GroundLayer`, el mismo objeto que antes (el suelo no cambia).
- 9.5 (sin elementos encima) — con una parcela que no toca ningún elemento (se elige en el test como la primera `Plot(x, y)` con `x, y` en 0..14 para la que `decorOutsidePlot` no retira nada; la simulación del planner indica que `Plot(4, 4)` cumple) siguen los 45 `DecorComponent`.

**Decision log:**

- 2026-12-07 — `clearPlot` junta primero los componentes a quitar en una lista y después los remueve — **Justificación:** no modificar la colección de hijos mientras se la recorre.
- 2026-12-07 — Se verificó con una mutación (condición invertida, `!touchesPlot`): fallan los dos tests; se restauró — **Justificación:** confirmar que 9.5 está cubierto en ambos sentidos.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/city_game_test.dart`, grupo `clearPlot` (2 tests: retira solo lo que toca, parcela vacía)
- **Notas:** `clearPlot` no tiene llamador todavía; lo invoca la feature de parcela.

## T16 — Tronco que llega a la copa

**Requisitos:** 4.3, 8.2
**Depende de:** T9

**Descripción:**

Hallazgo de T15 en el A55: en `bigTree` el tronco (alto 11) termina debajo de la "V" que forman los dos lóbulos bajos de la copa (centros (−6, −19) r 8 y (6, −20) r 8,5; lóbulo superior en (0, −26)), y entre tronco y copa se ve el pasto. En `roundTree` y `cherry` (tronco 9, copa con centro (0, −17) y radio 10,5) el tronco se une, pero con poco margen. En `lib/game/terrain/decor_painters.dart`, alargar el tronco de cada árbol para que entre en su copa: `bigTree` a ≈ 18 px y `roundTree`/`cherry` a ≈ 13 px (alturas finales a criterio de quien implementa, siempre que el extremo superior quede tapado por la copa). El tronco se sigue dibujando antes que la copa, así la parte que se mete en ella queda oculta. El tronco del pino es solo la base debajo de los pisos y no cambia, pero entra en el test como resguardo. Sin cambios en design.md: no fija alturas de tronco. Tests en `test/game/terrain/decor_painters_test.dart`, grupo `trunk reaches the crown`, con `test` asíncrono (no `testWidgets`, donde `toImage` exigiría `runAsync`).

Procedimiento del test de píxeles, por tipo: `PictureRecorder` → `Canvas` → `canvas.translate(32, 48)` → `paintDecor` → `endRecording().toImage(64, 64)` → `toByteData(format: ImageByteFormat.rawRgba)`. Con esa traslación entera, el píxel (32, 48 + y) cubre el área del canvas [0, 1) × [y, y + 1); el alfa está en el byte `((48 + y) × 64 + 32) × 4 + 3`. Se recorren las filas `y = −3, −4, …, −C`, que cubren de y = −2 (justo encima de la sombra de contacto, que es translúcida) hasta la altura `−C` del centro de la copa: `C = 17` para `roundTree` y `cherry`, `C = 20` para `bigTree` y `pine`. Se liberan `Picture` e `Image` al terminar.

**Criterios de aceptación (trazados desde requirements.md):**

- 8.2 / 4.3 — para `roundTree`, `bigTree`, `cherry` y `pine`, cada píxel de la columna x = 0 entre y = −2 y la altura del centro de la copa (filas descriptas arriba) tiene alfa 255: el tronco llega a la copa sin pasto en medio. Falla hoy para `bigTree` (con tronco 11 la fila que cubre [−12, −11) queda con cobertura parcial entre el tronco y el lóbulo izquierdo); `roundTree`, `cherry` y `pine` pasan desde el inicio y quedan como resguardo. El mensaje de falla nombra el tipo y la fila.
- Diseño (orden de dibujo) — con el `SpyCanvas` de T9 (registra los `Paint` en orden; colores comparados con `toARGB32()`), para `roundTree`, `bigTree` y `cherry` el primer `Paint` de color `trunk` aparece antes que el primero de los tonos de copa (`treeShadow`/`tree`/`treeLight` o `cherryShadow`/`cherry`/`cherryLight`): la parte del tronco que entra en la copa queda tapada. Falla si el tronco se dibuja después de la copa.
- 4.3 — los tests de T9 (no lanza, solo tokens, solo relleno, con `contactShadow`) siguen pasando sin cambios.
- Verificación del rojo — antes de alargar los troncos, el test de píxeles falla solo para `bigTree`; se anota en el Decision log junto con una mutación (por ejemplo, volver `bigTree` a tronco 11 o dibujar el tronco después de la copa) que haga fallar el test correspondiente.

**Decision log:**

- 2026-12-07 — Rojo verificado: antes de alargar los troncos, el test de píxeles falló solo para `bigTree`, con un hueco en la fila −12 (lo que vio el usuario en el A55); `roundTree`, `cherry` y `pine` pasaban.
- 2026-12-07 — Alturas finales del tronco: `bigTree` 18 px, `roundTree` y `cherry` 13 px; el pino no cambia — **Justificación:** el extremo superior queda dentro de la copa con margen; se confirmó en un render a 8× que el tronco entra en la "V" de los lóbulos.
- 2026-12-07 — Se verificó con una mutación (tronco de `bigTree` dibujado después de la copa): falla el test de orden; se restauró — **Justificación:** confirmar que la parte del tronco dentro de la copa queda tapada.

**Outcome:**

- **Estado:** Hecho
- **Tests:** `test/game/terrain/decor_painters_test.dart`, grupo `trunk reaches the crown` (5 tests: columna sin huecos en 4 tipos, orden tronco → copa)
- **Notas:** hallazgo del usuario durante T15.

## T15 — Verificación manual de fluidez y fidelidad en el A55

**Requisitos:** 8.1, 8.2
**Depende de:** T1–T14, T16

**Descripción:**

Tarea sin test automático: 8.1 y 8.2 son verificaciones manuales (requirements.md, Requirement 8). Poner `showPerfOverlay = true` en `lib/ui/city_app.dart` solo durante la prueba, correr `flutter run --profile` en el Samsung A55 y arrastrar y pellizcar sin parar durante 30 segundos, incluidos los topes de zoom y los bordes del mapa. Después, sin overlay, el usuario compara la escena con `sources/screenshots/Elementos del terreno@2x.png` (sin estanque ni calles). Al terminar se vuelve a `showPerfOverlay = false` (el test de `test/ui/city_app_test.dart` falla si queda en `true`) y se corre `flutter analyze && flutter test`. El resultado se registra en el Decision log y el Outcome; si algo no se cumple, se abre una tarea nueva en vez de cambiar el diseño acá.

**Criterios de aceptación (trazados desde requirements.md):**

- 8.1 — durante los 30 segundos de arrastre y pellizco en el A55 con `--profile`, las barras de UI y de raster del performance overlay se mantienen por debajo de 16 ms por frame, sin picos sostenidos.
- 8.2 — el usuario confirma que colores, formas blandas de tres tonos y sombra de contacto se corresponden con la captura del lienzo.
- Cierre — `showPerfOverlay` vuelve a `false` y `flutter analyze && flutter test` pasa.

**Decision log:**

- 2026-12-07 — Primera pasada en el A55: el usuario detectó que el tronco del árbol grande no llegaba a la copa; se abrió T16 y se corrigió.
- 2026-12-07 — Segunda pasada en el Samsung A55 con `flutter run --profile` y el performance overlay activado (arrastre y pellizco, topes de zoom y bordes) y comparación con `sources/screenshots/Elementos del terreno@2x.png`. Resultado informado por el usuario: "quedó perfecto" — **Justificación:** 8.1 y 8.2 son verificaciones manuales; no se registraron tiempos por frame.

**Outcome:**

- **Estado:** Hecho
- **Tests:** verificación manual (8.1, 8.2); cierre con `flutter analyze` sin problemas y `flutter test` con 142 tests en verde.
- **Notas:** `showPerfOverlay` volvió a `false` (nunca se commiteó en `true`).
