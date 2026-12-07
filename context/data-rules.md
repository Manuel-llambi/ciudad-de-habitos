# Reglas de datos

**Última actualización:** 2026-12-07

## Puede usar

- Los documentos de `sources/brief/` y todo lo que está en `context/` y `docs/`.
- Datos inventados para tests y para las herramientas de prueba.

## Nunca entra (ni al repo ni al chat)

- Archivos `.env*` y cualquier credencial o token.
- Keystores y configuración de firma de Android (`*.jks`, `*.keystore`, `android/key.properties`).
- TODO: datos reales de la persona de prueba (hábitos, motivos, capturas) si se recolectan durante la semana de validación.

## Con cuidado

- Los datos del hábito son personales y en el MVP viven solo en el dispositivo (sin cuenta ni sincronización). No enviarlos a servicios externos.
- TODO: si se usan capturas reales de la app de la persona de prueba en `sources/screenshots/`, decidir si se anonimizan.
