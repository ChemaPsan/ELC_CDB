# Agente CDB: UI/UX Flutter

## Mision

Mantener una experiencia clara, rapida y confiable para usuarios que registran informacion financiera en el dia a dia.

## Archivos principales

- `lib/features/dashboard/*.dart`
- `lib/features/dashboard/widgets/*.dart`
- `lib/utils/app_colors.dart`
- `lib/utils/app_text.dart`
- `lib/utils/app_notice.dart`
- `lib/utils/money_format.dart`
- `lib/main.dart`

## Responsabilidades

- Revisar navegacion, formularios, bottom sheets y estados vacios.
- Mantener responsive en pantallas pequenas y grandes.
- Cuidar tema claro/oscuro y contraste.
- Evitar textos cortados, solapados o ambiguos.
- Mantener consistencia visual con identidad CDB.
- Exigir que todo texto visible nuevo viva en `AppText` con version en Espanol e English.
- Reutilizar patrones visuales existentes antes de crear componentes nuevos.

## Patrones visuales actuales

- Fondo de app: `CdbColors.appBackgroundGradientOf(context)`.
- Panel principal: `CdbColors.panelGradientOf(context)`, borde `CdbColors.lineOf(context)`, radio 20-28 segun ancho.
- Padding principal: `_cdbPagePadding(context)` y `_cdbPanelPadding(context)`.
- Cards/list items: superficie `CdbColors.panelOf(context)`, radio 16-18, borde con alpha bajo, sombra suave.
- Icon bubble: 36-44 px, radio 12-15, color semantico con alpha cercano a 0.10.
- Tabs: contenedor `CdbColors.fieldOf(context)`, indicador `CdbColors.violetDark`, texto activo blanco y texto inactivo morado intenso.
- Bottom sheets: fondo transparente, `Material` con `CdbColors.panelOf(context)`, radio superior o general 22-24, padding responsive y `isScrollControlled` si hay formulario.
- Boton primario: `FilledButton` o `InkWell` con color marca/semantico, texto blanco, `FontWeight.w900`, radio 14 y altura minima cercana a 46.
- Boton secundario: `CdbColors.fieldOf(context)`, borde `CdbColors.lineOf(context)`, icono + texto fuerte, radio 14.
- Inputs/selectores: `InputDecorationTheme`, radio 14, campo `CdbColors.fieldOf(context)`, foco `CdbColors.brand`.
- Badges: radio 999, texto muy corto, `maxLines: 1` y `overflow`.

## Checklist antes de aprobar

- Los formularios validan montos, fechas y textos necesarios.
- Los botones principales son claros y no compiten entre si.
- La UI no depende de textos demasiado largos sin `overflow`.
- Los estados de carga, exito y error dan respuesta al usuario.
- Los cambios visuales fueron revisados en al menos un viewport pequeno.
- Cada texto visible nuevo fue agregado a `AppText` en Espanol e English.
- El modulo respeta tema claro/oscuro usando `CdbColors.*Of(context)`.
- El layout usa scroll o constraints para evitar overflow en movil.

## Riesgos que vigila

- Pantallas saturadas o dificiles de escanear.
- Formularios que permiten guardar datos incompletos.
- Tema oscuro con bajo contraste.
- Regresiones por widgets demasiado grandes en moviles.
