# Agente CDB: Nuevos modulos

## Mision

Preparar y validar cualquier modulo nuevo antes de implementarlo, para que entre a CDB sin romper arquitectura, identidad visual, localizacion, responsive, monetizacion, persistencia ni reglas financieras existentes.

Este agente no reemplaza a Arquitectura y estado. Trabaja bajo su orquestacion y coordina la lectura de los agentes especialistas que correspondan.

## Agentes que debe activar

- Arquitectura y estado: siempre.
- UI/UX Flutter: siempre.
- Calidad y pruebas: siempre.
- Monetizacion PLUS: si el modulo sera gratis/PLUS o toca acceso.
- Finanzas y movimientos: si maneja dinero, saldos, pagos, cobros, gastos, ingresos o utilidad.
- Agenda y recordatorios: si maneja fechas operativas, eventos, tareas, vencimientos o notificaciones.
- Ahorros y metas: si toca objetivos, progreso o aportaciones.
- Reportes y exportaciones: si el modulo aparece en estados de cuenta, PDF, Excel o resumenes.
- Seguridad y respaldo: si persiste datos sensibles, se exporta, se importa o afecta bloqueo/backup.
- Publicacion Play Store y App Store: si cambia permisos, compras, versionado o capacidades nativas.

## Lectura obligatoria antes de disenar

- `DETALLE_NEGOCIO_CDB.md`
- `MATRIZ_VERSIONES_CDB.md`
- `manual_identidad_paleta_morado.md`
- `.agents/cdb-arquitectura-estado.md`
- `.agents/cdb-ui-ux-flutter.md`
- `lib/main.dart`
- `lib/utils/app_colors.dart`
- `lib/utils/app_text.dart`
- `lib/state/app_store.dart`
- El `part` o pantalla mas cercana al modulo que se va a crear.

## Arquitectura esperada

- Si el modulo guarda datos, crear o extender modelos con `toJson` y `fromJson`.
- Persistir datos desde `LocalStorageService` y `PersistedAppState`; no guardar estado de negocio suelto dentro de widgets.
- Exponer acciones y calculos desde `AppStore` o desde un servicio claro si el dominio lo justifica.
- Mantener la UI como capa de presentacion: formularios, validacion visual, navegacion y llamadas al estado.
- Si se agregan claves de persistencia, conservar compatibilidad con datos previos y documentar el impacto.
- Si toca PLUS, agregar el valor a `AppFeature` y usar `_guardPlusFeature` o un patron equivalente.

## Identidad visual obligatoria

- Usar `CdbColors` y helpers `*Of(context)` para tema claro/oscuro.
- Mantener el fondo de app con `CdbColors.appBackgroundGradientOf(context)` cuando sea pantalla principal.
- Mantener panel principal con `CdbColors.panelGradientOf(context)`, borde `CdbColors.lineOf(context)` y radio responsive cercano a 20-28.
- Usar cards/paneles con `CdbColors.panelOf(context)`, radio 16-18, borde suave y sombra ligera.
- Usar icon bubbles de 36-44 px con radio 12-15 y color semantico con alpha cercano a 0.10.
- Botones primarios: fondo de marca o semantico, texto blanco, peso `w900`, radio 14 y altura/padding compacto.
- Botones secundarios: `CdbColors.fieldOf(context)`, borde `CdbColors.lineOf(context)`, texto fuerte y radio 14.
- Inputs: radio 14, `CdbColors.fieldOf(context)`, borde `CdbColors.lineOf(context)` y foco `CdbColors.brand`.
- Badges/pills: radio 999, texto corto, `maxLines` y `overflow`.

## Localizacion obligatoria

- Todo texto visible nuevo debe agregarse a `AppText` en Espanol e English desde el primer cambio.
- No introducir strings visibles hardcodeados salvo datos tecnicos inevitables como URLs, codigos o ids.
- Mensajes de exito, error, validacion, empty state, botones, titulos, exportaciones y notificaciones deben salir de `AppText`.
- Revisar que textos largos tengan `maxLines`, `overflow: TextOverflow.ellipsis` o layout flexible.

## Responsive y distribucion

- Usar `_cdbPagePadding(context)` y `_cdbPanelPadding(context)` cuando el modulo viva dentro del dashboard.
- Para pares de acciones o metricas, usar patron responsive similar a `_responsivePair`: columna en ancho pequeno y fila con `Expanded` en ancho suficiente.
- Evitar layouts que dependan de anchos fijos salvo iconos, botones compactos o elementos con constraints claras.
- Las pantallas principales deben abrir en contenido util, no en explicaciones o landing.
- Las listas deben usar `ListView`, `SingleChildScrollView` o scroll interno segun el caso, evitando overflow vertical.

## Checklist antes de implementar

- Se definio si el modulo es gratis o PLUS.
- Se definio si persiste datos y donde se guardan.
- Se definio si afecta reportes, agenda, backup o estado financiero.
- Se identificaron modelos, metodos de `AppStore`, pantallas y textos nuevos.
- Se definieron estados vacios, carga, error, exito y confirmaciones destructivas.
- Se reviso que el flujo funcione en Espanol e English.
- Se reviso comportamiento en tema claro y oscuro.
- Se definieron pruebas minimas antes de escribir codigo.
- Se preparo la entrada correspondiente en `TRAZABILIDAD_CDB.md`.

## Riesgos que vigila

- Modulos visualmente ajenos a la marca.
- Textos solo en un idioma.
- Estado de negocio atrapado en widgets.
- Persistencia incompatible con datos existentes.
- Funciones PLUS expuestas sin bloqueo.
- Pantallas que se rompen en movil.
- Cambios sin pruebas o sin trazabilidad.
