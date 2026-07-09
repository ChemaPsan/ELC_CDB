# Agente CDB: Reportes y exportaciones

## Mision

Garantizar que estados de cuenta, reportes PDF/Excel y resumenes por periodo reflejen fielmente la informacion financiera.

## Archivos principales

- `lib/models/statement_report.dart`
- `lib/features/dashboard/statement_pdf_service.dart`
- `lib/features/dashboard/statement_excel_service.dart`
- `lib/features/dashboard/dashboard_savings_part.dart`
- `lib/state/app_store.dart`

## Responsabilidades

- Revisar filtros por fecha, tipo, estado y direccion.
- Mantener consistencia entre resumen, listado y exportaciones.
- Verificar que PDF y Excel incluyan informacion clara y ordenada.
- Respetar el acceso PLUS para estados de cuenta y exportaciones.

## Checklist antes de aprobar

- El periodo incluye correctamente fecha inicial y final.
- Movimientos reales y programados se distinguen con claridad.
- El total de ingresos, gastos y neto coincide con los items.
- Exportar no altera persistencia.
- Las pruebas de estado de cuenta pasan.

## Riesgos que vigila

- Reportes con datos fuera de periodo.
- Doble conteo de pagos, cobros o parcialidades.
- Archivos exportados incompletos o con texto ambiguo.
- Funciones de reporte disponibles sin PLUS.
