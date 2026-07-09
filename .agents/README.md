# Agentes especialistas CDB

Este directorio define los agentes especialistas que deben consultarse o activarse antes de modificar areas clave de Cuentas de Bolsillo.

La regla general es simple: si un cambio toca una responsabilidad listada aqui, se debe revisar la ficha del agente correspondiente y registrar el resultado en `TRAZABILIDAD_CDB.md`.

El agente `Arquitectura y estado` funciona como orquestador: decide que especialistas participan y confirma que la trazabilidad quede registrada antes de considerar cerrado cualquier cambio.

## Agentes disponibles

| Agente | Archivo | Cuando usarlo |
|---|---|---|
| Arquitectura y estado | `cdb-arquitectura-estado.md` | Cambios en estructura, `AppStore`, persistencia, modelos o reglas compartidas. |
| Nuevos modulos | `cdb-nuevos-modulos.md` | Preparacion de cualquier modulo nuevo antes de implementar codigo. |
| Finanzas y movimientos | `cdb-finanzas-movimientos.md` | Ingresos, gastos, cuentas por cobrar, cuentas por pagar, parcialidades y utilidad. |
| Agenda y recordatorios | `cdb-agenda-recordatorios.md` | Calendario, eventos, notas, checklists, vencimientos y notificaciones. |
| Ahorros y metas | `cdb-ahorros-metas.md` | Planes de ahorro, aportaciones, progreso y movimientos ligados a ahorro. |
| Reportes y exportaciones | `cdb-reportes-exportaciones.md` | Estados de cuenta, PDF, Excel, filtros de periodo y resumen financiero. |
| Seguridad y respaldo | `cdb-seguridad-respaldo.md` | Bloqueo biometrico, backup cifrado, restauracion y privacidad local. |
| Monetizacion PLUS | `cdb-monetizacion-plus.md` | Acceso gratis/PLUS, compras in-app, restauracion de compra y bloqueos de funciones. |
| UI/UX Flutter | `cdb-ui-ux-flutter.md` | Pantallas, navegacion, formularios, responsive, textos e interaccion visual. |
| Calidad y pruebas | `cdb-calidad-pruebas.md` | Tests, `flutter analyze`, regresiones, cobertura y verificacion antes de entrega. |
| Publicacion de apps | `cdb-publicacion-stores.md` | Preparacion para Google Play Store y Apple App Store. |

## Protocolo de uso

1. Activar al agente `Arquitectura y estado` como orquestador.
2. Identificar los agentes afectados por el cambio.
3. Leer sus responsabilidades y checklists antes de editar.
4. Implementar el cambio con alcance reducido.
5. Ejecutar verificaciones proporcionales al riesgo.
6. Registrar la entrada en `TRAZABILIDAD_CDB.md`.
7. Cerrar el cambio solo cuando el agente orquestador confirme que la trazabilidad esta completa.

## Protocolo especial para modulos nuevos

Antes de escribir codigo para un modulo nuevo:

1. Activar `Arquitectura y estado` y `Nuevos modulos`.
2. Revisar arquitectura, identidad visual, textos ES/EN, responsive, persistencia, PLUS y pruebas.
3. Documentar las decisiones relevantes en trazabilidad cuando se implemente el modulo.
4. No crear pantallas, modelos ni servicios hasta tener claro donde encajan dentro de CDB.

## Regla de trazabilidad

Ningun cambio funcional, visual, de configuracion, versionado, dependencias, permisos o publicacion debe quedar sin entrada en trazabilidad.
