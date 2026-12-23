# Progreso

**Última actualización:** 2026-12-23

## Estado actual

Fases 1 y 2 terminadas, el terreno de la escena y la selección de parcela. Dominio puro en `lib/domain/`. Escena en `lib/game/`: matemática de cámara (`iso/`), terreno (`scatter/`, `terrain/`), y selección de parcela en `plot/` (`plotAt`, `isPlotValid`, `PlotSelection` de Riverpod con `NoPlot`/`ChoosingPlot`/`ConfirmedPlot`, `GhostPlotComponent`). `CityGame` usa `flame_riverpod` (`RiverpodGameMixin`) y `TapDetector` (deprecado, con `ignore`) junto a `ScaleDetector`. Interfaz en `lib/ui/`: `AppColors`, `AppShapes`, `buildAppTheme` (Nunito vía `google_fonts`, un estilo por peso en `titleMedium`/`bodyMedium`/`labelLarge`), `PlotCard` y `CityApp`. 223 tests, `flutter analyze` sin problemas. Verificado a mano en el A55 (debug y release). Feature "Formulario y guardado local del hábito" (`docs/specs/2026-12-09-habit-form/`): T1–T20 y T23 hechas (codec JSON y `SharedPrefsHabitRepository` en `lib/data/`, providers y `HabitStore` en `lib/game/habit/`, `HabitSiteComponent`, `HabitFormSheet` y `BottomPanel` en `lib/ui/`, `main` carga el hábito antes de `runApp`). Estilo del formulario (T21, T24–T28) hecho con los valores del DS escritos a mano en `lib/ui/` (A0–A7). 354 tests, `flutter analyze` sin problemas. Feature completa: T22 verificada en el A55. Feature "Edificio en estado 0 y badge" (`docs/specs/2026-12-10-building-state-0/`) completa: `worldToScreen` y `cameraViewProvider` (la escena publica la vista de cámara), `BuildingComponent` en estado 0 dentro de `HabitSiteComponent`, y `BuildingBadge`/`BuildingBadgeLayer` en `lib/ui/` (badge debajo de la parcela, tokens de `ds_tokens`). 411 tests, `flutter analyze` sin problemas. Feature "Casilla de cumplido y cambio de día" (`docs/specs/2026-12-11-habit-checkbox/`) completa (T1–T17): `todayProvider` con `Timer` a la medianoche y refresco al volver a primer plano, `HabitStore.toggleToday`, casilla tildada, "pop" y deshabilitada en `BuildingBadge` (hecha a mano, a reemplazar por la de `ds_ui`), y aviso de error con `toastProvider` + `ToastHost` (`DsToast` Danger). 479 tests, `flutter analyze` sin problemas; verificada en el A55. Feature "Estados 1 a 7 del edificio y animación de avance" (`docs/specs/2026-12-17-building-stages/`, rama `feat/building-stages`) completa (T1–T37 sin T27): los 8 estados, grúa, obreros, línea de tiempo pura con el viaje del camión (`sequenceFrame(..., travel: V)`), ruta desde el borde del mapa más cercano (`truckRouteFor`), camión de frente y de atrás con espejo, polvo que sigue al camión, confeti, orden en profundidad, `ConstructionSequence` con `finishNow`, "reducir movimiento" (`ReduceMotionSync`). 762 tests, `flutter analyze` sin problemas; verificada en el A55 (T30), con 60 fps en la inauguración.

## Hecho recientemente

- 2026-12-06: app plantilla corriendo en el A55.
- 2026-12-07: dependencias y estructura de capas commiteadas.
- 2026-12-07: harness instalado (`CLAUDE.md`, `context/`, `docs/specs/`, `sources/`, `.claude/`).
- 2026-12-07: feature "Dominio: hábito, función de construcción y reglas de día" completa (T1–T8, `docs/specs/2026-12-07-domain-habit/`). Se agregó `characters` como dependencia directa.
- 2026-12-07: feature "Mapa con cámara (arrastre y zoom)" completa (T1–T13, `docs/specs/2026-12-07-map-camera/`). El usuario validó la fluidez y la transición de 1 a 2 dedos en el A55.
- 2026-12-07: estilo visual definido en `context/design-system.md` (color, tipografía, formas, tokens de escena, edificio en 8 estados y terreno), a partir del lienzo de diseño.
- 2026-12-07: feature "Terreno y árboles con semilla fija" completa (T1–T16, `docs/specs/2026-12-07-terrain-trees/`). T16 corrigió el tronco del árbol grande, detectado por el usuario en el A55.
- 2026-12-08: spec de "Selección de parcela y validez" aprobado (requirements, design y tasks T1–T12, `docs/specs/2026-12-08-plot-selection/`). Cartel y botones unificados en una tarjeta inferior según las pantallas de `sources/screenshots/`; Nunito vía `google_fonts`.
- 2026-12-08: feature "Selección de parcela y validez" completa (T1–T14, `docs/specs/2026-12-08-plot-selection/`). La primera pasada manual en el A55 abrió T13 y T14 (subrayado de respaldo, tipografía y negrita sintética).
- 2026-12-09: DS de `Prueba-DS-AI` adoptado en `context/` (tokens semánticos). habit-form: tasks aprobado y T1–T20 y T23 implementadas.
- 2026-12-10: habit-form: estilo T21, T24–T28 hecho; T27 y T28 entraron a `main` por el PR #1.
- 2026-12-10: feature "Formulario y guardado local del hábito" completa (T1–T28, `docs/specs/2026-12-09-habit-form/`). T22: el usuario aprobó los 7 pasos en el A55.
- 2026-12-11: feature "Edificio en estado 0 y badge" completa (T1–T13, `docs/specs/2026-12-10-building-state-0/`). La revisión en el A55 llevó el badge debajo de la parcela y le dio más aire (alto 56; `decisions.md`, 2026-12-11).
- 2026-12-16: feature "Casilla de cumplido y cambio de día" completa (T1–T17, `docs/specs/2026-12-11-habit-checkbox/`). Los tests del "pop" (T7) habían entrado a `main` sin implementación (PR #12); se completó y se ajustaron dos tests (tema armado una vez, 1 ms extra). T13 adaptó la firma real de `DsToast` (`actions`, `appearance`, ícono elegido por la app). T16 en el A55 abrió T17 (subrayado de respaldo en el aviso).
- 2026-12-17: spec de "Estados 1 a 7 del edificio y animación de avance" aprobado (requirements, design y tasks T1–T30 sin T27, `docs/specs/2026-12-17-building-stages/`, rama `feat/building-stages`). Arte de obrero, camión y polvo agregado al DS; encuadre del edificio a 136 px; mensajes de avance e inauguración van a una feature aparte (`decisions.md`, 2026-12-17).
- 2026-12-18: building-stages T1–T12 hechas (los 8 estados dibujados). Línea de tiempo pura (`transitionFor`, `sequenceFrame` para `full` y `reduced`) y los dibujos de los estados 0 a 3 en `lib/game/building/stages/` (`paintStage`, `stageTopHeight`, piezas compartidas en `stage_shapes.dart`: `isoBox`, `paintFoundationSlab`, `paintFenceBack` / `paintFenceFront`, huella). 544 tests, `flutter analyze` sin problemas. 602 tests tras T12. Cada estado se renderiza a PNG con un test temporal para compararlo con `Etapas de obra@2x.png`.
- 2026-12-19: building-stages T13–T16 hechas: `BuildingComponent` contenedor con `StagePictureComponent` y `showStage`, rebote desde la base, `CraneComponent` con pluma que gira y `WorkersComponent` (pose a / b cada 0,5 s, del estado 0 al 6). 638 tests, `flutter analyze` sin problemas.
- 2026-12-20: el badge del edificio pasa a `DsCheckboxChip` de `ds_ui` (rama `feat/ds-checkbox-chip-building-badge`); se borran el pill, la casilla y el "pop" hechos a mano (`decisions.md`, 2026-12-20). 628 tests, `flutter analyze` sin problemas.
- 2026-12-20: building-stages T17–T26 hechas (`reduceMotionProvider`, camión, polvo, confeti, `ConstructionSequence`, `HabitSiteComponent` con cada cambio y el inicio de obra). `origin/main` (PR #15, `DsCheckboxChip`) mergeado en `feat/building-stages`. Fix en el DS (PR #46 de `Prueba-DS-AI`, mergeado): los widgets de `ds_ui` ya no heredan el subrayado amarillo de un ancestro (`DsTextStyleScope`, ADR 0015 regla 10); verificado en el A55.
- 2026-12-21: cambio de spec de building-stages: el camión entra por el borde del mapa más cercano a 3 tiles/s y vuelve marcha atrás, con vista de atrás nueva y polvo que lo sigue (`decisions.md` 2026-12-21; T31–T37). T28, T29 y T31–T37 hechas por TDD; T30 verificada en el A55. Feature completa.
- 2026-12-22: spec de "Detalle del hábito" aprobado (requirements, design y tasks T1–T25, `docs/specs/2026-12-22-habit-detail/`, rama `feat/habit-detail`). Cajón "Ver mis edificios" con la tarjeta del hábito, botón "Construir nuevo hábito" deshabilitado, la casilla de la tarjeta no pliega el cajón (`decisions.md` 2026-12-22). T1–T9 y T25 (lógica) se hacen ya; T10–T24 (interfaz) bloqueadas por P1–P6: textos fuera del Content System y piezas de `ds_ui` (Drawer, Checkbox, Meter, tarjeta y chip; las dos últimas no existen en el DS).
- 2026-12-22: habit-detail T1–T9 y T25 hechas por TDD (`HabitDetail` y `habitDetailProvider`, textos en `habit_detail_texts.dart`, `habitDrawerProvider`, `toggleTodayOrToast` y `checkTodayLabel` compartidos con el badge, badge que lee de `habitDetailProvider`). 807 tests, `flutter analyze` sin problemas. `DsCard` ya existe en `ds_ui` (fila de la tarjeta en `design-system.md`).
- 2026-12-22: tipografía de la app desde los tokens del DS (rama `refactor/ds-typography`, sin spec por pedido del usuario): `AppTextStyles` y el `TextTheme` usan `DsFontFamily`, `DsFontSize`, `DsLineHeight` y `DsFontWeight`. El `TextTheme` pasa a los roles del DS: `titleMedium` 17/800 → 18/24/700, `bodyMedium` 14/600 → 14/20/400, `labelLarge` 15/800 → 16/24/700. Verificada en el A55.
- 2026-12-22: se sacan los `Material` transparentes de `PlotCard` y `ToastHost` (rama `refactor/remove-transparent-material`): los widgets del DS ya fijan su estilo de texto (PR #46 del DS). Verificada en el A55.
- 2026-12-22: la ventana inferior del formulario de hábito pasa a `DsDrawer` de `ds_ui` (rama `feat/ds-drawer-habit-form`); se borran la superficie y el grab handle hechos a mano. El pin del DS pasa de `d880359` (ds v1.0.0) a `aa7094a` (`main` del DS, con `DsDrawer`) (`decisions.md`, 2026-12-22). 762 tests, `flutter analyze` sin problemas. Verificada en el A55 (sin grab handle, bordes y campos bien, teclado y creación del hábito funcionan).
- 2026-12-23: la tarjeta del hábito (`HabitCard`, `lib/ui/habit_card.dart`) se arma con `DsCard` de `ds_ui` (rama `feat/ds-card-habit-card`): `outlined`, tono `success` si está cumplido hoy y `neutral` si no; nombre como título, "Edificio residencial" como descripción y el motivo como contenido (T10 de habit-detail y el borde de T12). Todavía no se monta: la monta el cajón (T19). El pin del DS pasa de `aa7094a` a `35a2c6a` (`main` del DS, con las partes de `DsCard` y `DsBadge`) (`decisions.md`, 2026-12-23). 816 tests, `flutter analyze` sin problemas.
- 2026-12-23: la ventana inferior del formulario de hábito muestra el grab handle de `DsDrawer` (`showGrabber: true`; rama `feat/ds-drawer-grabber-habit-form`). El pin del DS pasa de `35a2c6a` a `a714dc6` (`main` del DS, con el grab handle y el `trailing` de `DsDrawer`), lo que desbloquea el cajón de habit-detail (T14–T21) (`decisions.md`, 2026-12-23).

## Decisiones tácticas

- building-stages: criterios de `tasks.md` que medían con los bounds rectangulares y eran geométricamente imposibles se corrigen por su intención (T6: contorno dentro del rombo, con aprobación del usuario; T7: hierros que sobresalen de su pie) y se anotan en el Decision log de cada tarea.
- building-stages: el cerco se dibuja en dos partes (atrás antes del edificio, adelante al final); T9–T12 siguen ese orden.
- 2026-12-06: plan por fases (reordena la sección 9 del brief del MVP): 0 entorno · 1 dominio con tests · 2 mapa y cámara (validar fps con `--profile`) · 3 parcela, formulario y guardado · 4 edificio, casilla, animación y cambio de día · 5 herramientas de prueba y criterios de aceptación.
- 2026-12-07: mapa y cámara con `ScaleDetector`/`ScrollDetector` (detectores del `Game`) y matemática en Dart puro en `lib/game/iso/`; el centro de la cámara se limita al rombo en coordenadas de tile. La rueda del ratón se verifica solo con tests (no hay target de escritorio). Paleta de la escena como tokens antes de "Terreno y árboles".
- 2026-12-07: terreno con semilla fija `MapConfig.terrainSeed = 2026` y generador propio (no `dart:math` `Random`); elementos en posiciones libres con distancia mínima; suelo en un `Picture` y elementos como componentes con `priority` por profundidad, para que el edificio se intercale. Lo que falle en la verificación manual se registra como tarea nueva.
- 2026-12-07: durante TDD se "prueba el test" con mutaciones en las reglas delicadas (conteo en grafemas, orden de chequeos en `complete`).
- 2026-12-08: desde T4 la implementación de cada tarea se delega a un agente (TDD + mutaciones + Decision log) y se verifica con `flutter analyze && flutter test` antes de commitear.
- 2026-12-08: el usuario confirmó el guardado local con `shared_preferences` + JSON detrás de `HabitRepository`.
- 2026-12-08: los widgets toman los roles tipográficos del tema y solo cambian el color (ver `decisions.md`); los tests de UI montan sin `Scaffold` y con `testTextTheme`.
- 2026-12-09: los pendientes A0–A7 se resolvieron con valores del DS escritos a mano en `lib/ui/`; un paquete de tokens en Dart los reemplaza más adelante.
- 2026-12-09: el español de Material usa los delegados de `material_ui` y no `flutter_localizations` del SDK (choque de nombres de `GlobalMaterialLocalizations`; ver Decision log de T23).

## Pendientes

- Feature nueva: obreros que caminan alrededor de la parcela, paran a martillar el edificio y siguen (después de building-stages; `decisions.md` 2026-12-19). Requiere cambiar `spec.md` §7 y "No caminan" de `design-system.md`.
- Feature nueva: mensajes de cumplir, de etapa y de inauguración (`Content System` §7.3, §7.4, §7.7), fuera de building-stages.
- Resolver la pregunta abierta de `context/spec.md` (nombre de la ciudad editable).
- Completar los `TODO:` de `context/`.
- Paquete de tokens del DS para Dart (lo arma el usuario), que reemplace los valores escritos a mano en `lib/ui/`.
- `tasks.md` de habit-form: corregir la mención a `flutter_localizations` (T23) y el número T21→T27 del color del mensaje de error (T17).
- Cambio de horario a medianoche: no verificado en un dispositivo (ver Outcome de T1).
- Cambio de spec pedido en T30 de building-stages: cuando falla el guardado, no mostrar polvo (hoy 7.4 pide avance y corrección). Va con su propio brainstorming.
- `ds_ui` y `ds_tokens` se consumen por ruta (`../Prueba-DS-AI/packages/...`): usan lo que haya en disco. Pasar a dependencia git con `ref` (verificar que pub resuelva la dependencia por ruta de `ds_ui` a `ds_tokens`).

- `AppTextStyles` sin `==`: un tema nuevo con valores iguales dispara la transición de `AnimatedTheme` (ver Decision log de T7 de habit-checkbox).
- Hacer push de la rama `feat/habit-checkbox-t7-t8` y abrir el PR a `main`.

## Próximo paso al retomar

habit-detail en la rama `feat/habit-detail`: la lógica (T1–T9, T25) está hecha. T10 está hecha con `DsCard` (y el borde de estado de T12). El resto de la interfaz espera piezas de `ds_ui`: casilla (`Checkbox`, T13), barra (`Meter`) y chip (T11, y por ellas el pie de T12); el cajón (T14–T21) ya puede armarse con `DsDrawer`, que desde el pin `a714dc6` ofrece el grab handle (`showGrabber`) y un `trailing` del título para el conteo. El mockup nuevo de `sources/screenshots/` es solo referencia visual: manda el spec aprobado. Seguir explicando cada test en lenguaje simple.

## Bloqueos

- Ninguno.
