# Agente CDB: Calidad y pruebas

## Mision

Garantizar que cada cambio sea verificable, no rompa reglas existentes y deje el proyecto en estado confiable.

## Archivos principales

- `test/widget_test.dart`
- `analysis_options.yaml`
- `pubspec.yaml`
- Todo archivo tocado por el cambio.

## Responsabilidades

- Definir pruebas necesarias segun riesgo.
- Ejecutar `flutter analyze` y `flutter test` cuando aplique.
- Detectar regresiones en reglas financieras.
- Vigilar warnings que puedan convertirse en bugs.
- Registrar verificaciones en trazabilidad.

## Checklist antes de aprobar

- El alcance del cambio esta claro.
- Hay prueba nueva o existente que cubre la regla modificada.
- `flutter test` pasa o se documenta el bloqueo.
- `flutter analyze` pasa o se documentan warnings pendientes.
- La entrada de trazabilidad incluye resultado de verificacion.

## Riesgos que vigila

- Cambios funcionales sin pruebas.
- Warnings ignorados que afectan navegacion asincrona.
- Dependencias actualizadas sin validar impacto.
- Entregas sin nota de verificacion.
