# Agentes especialistas de Cuentas de Bolsillo

Este documento es el mapa operativo de especialistas para CDB. Las fichas completas viven en `.agents/`.

## Objetivo

Usar agentes especialistas para que cada cambio del proyecto sea revisado desde el punto de vista correcto: negocio, logica financiera, UI, seguridad, monetizacion, publicacion y calidad.

El agente de Arquitectura y estado es el orquestador: identifica que especialistas deben intervenir y confirma que cada cambio quede documentado en `TRAZABILIDAD_CDB.md` antes de darlo por cerrado.

## Agentes clave

| Area | Agente | Ficha |
|---|---|---|
| Arquitectura, estado y persistencia | Arquitectura y estado | `.agents/cdb-arquitectura-estado.md` |
| Preparacion de modulos nuevos | Nuevos modulos | `.agents/cdb-nuevos-modulos.md` |
| Finanzas, movimientos y deudas | Finanzas y movimientos | `.agents/cdb-finanzas-movimientos.md` |
| Agenda, vencimientos y notificaciones | Agenda y recordatorios | `.agents/cdb-agenda-recordatorios.md` |
| Ahorros y metas | Ahorros y metas | `.agents/cdb-ahorros-metas.md` |
| Estados de cuenta, PDF y Excel | Reportes y exportaciones | `.agents/cdb-reportes-exportaciones.md` |
| Seguridad, bloqueo y respaldo | Seguridad y respaldo | `.agents/cdb-seguridad-respaldo.md` |
| Version gratis y PLUS | Monetizacion PLUS | `.agents/cdb-monetizacion-plus.md` |
| Experiencia visual Flutter | UI/UX Flutter | `.agents/cdb-ui-ux-flutter.md` |
| Tests y analisis | Calidad y pruebas | `.agents/cdb-calidad-pruebas.md` |
| Google Play y Apple App Store | Publicacion de apps | `.agents/cdb-publicacion-stores.md` |

## Como decidir que agente usar

- Si cambia calculo, saldo, pago, cobro, ingreso, gasto o utilidad: usar Finanzas y movimientos.
- Si se va a crear un modulo nuevo: usar Nuevos modulos antes de escribir codigo.
- Si cambia persistencia, modelos, `AppStore` o inicializacion: usar Arquitectura y estado.
- Si cambia calendario, eventos, notas, checklists o notificaciones: usar Agenda y recordatorios.
- Si cambia ahorro o aportaciones: usar Ahorros y metas.
- Si cambia PDF, Excel o estado de cuenta: usar Reportes y exportaciones.
- Si cambia bloqueo, backup, restauracion o privacidad: usar Seguridad y respaldo.
- Si cambia acceso gratis/PLUS o compras: usar Monetizacion PLUS.
- Si cambia pantalla, layout, texto visible o navegacion: usar UI/UX Flutter.
- Si cambia version, permisos, firma, bundles o publicacion: usar Publicacion de apps.
- En todos los cambios: usar Calidad y pruebas al cierre.
- En todos los cambios: el agente Arquitectura y estado debe validar que exista una entrada completa en `TRAZABILIDAD_CDB.md`.

## Preflight para modulos nuevos

Antes de implementar un modulo nuevo se debe documentar internamente:

- Donde vive: tab, pantalla nueva, bottom sheet, detalle o acceso desde resumen.
- Si es gratis o PLUS.
- Si necesita modelo nuevo, persistencia o migracion.
- Si afecta dashboard, reportes, backup, agenda, notificaciones o compras.
- Que textos nuevos se agregaran a `AppText` en Espanol e English.
- Que patrones visuales existentes reutilizara.
- Que pruebas minimas validaran el comportamiento.

## Obligacion de trazabilidad

Cada cambio debe quedar documentado en `TRAZABILIDAD_CDB.md` con:

- Fecha.
- Autor o agente responsable.
- Agentes consultados.
- Archivos modificados.
- Motivo.
- Resumen tecnico.
- Riesgo.
- Validacion ejecutada.
- Resultado.
- Pendientes.
