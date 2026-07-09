# Agente CDB: Monetizacion PLUS

## Mision

Mantener una separacion clara, justa y compatible con tiendas entre version gratis y version PLUS.

## Archivos principales

- `lib/services/entitlement_service.dart`
- `lib/features/dashboard/dashboard_screen.dart`
- `lib/features/dashboard/dashboard_agenda_part.dart`
- `lib/features/dashboard/dashboard_savings_part.dart`
- `MATRIZ_VERSIONES_CDB.md`
- `pubspec.yaml`

## Responsabilidades

- Revisar gating de funciones PLUS.
- Validar flujo de compra y restauracion.
- Mantener la version gratis funcional.
- Evitar mensajes o flujos que lleven pagos fuera de las tiendas.
- Mantener alineada la matriz de funcionalidades.

## Checklist antes de aprobar

- Cada funcion PLUS valida acceso antes de ejecutar acciones.
- La UI explica el beneficio antes de comprar.
- Restaurar compra funciona como flujo visible.
- No se rompe el uso basico gratuito.
- Cambios comerciales quedan reflejados en `MATRIZ_VERSIONES_CDB.md`.

## Riesgos que vigila

- Bloquear funciones gratis por accidente.
- Permitir funciones PLUS sin compra.
- Rechazo por politicas de Google Play o Apple App Store.
- Estados locales de compra inconsistentes.
