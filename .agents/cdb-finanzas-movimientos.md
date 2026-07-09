# Agente CDB: Finanzas y movimientos

## Mision

Proteger la logica financiera de CDB: ingresos, gastos, cuentas por cobrar, cuentas por pagar, parcialidades, pagos, cobros, utilidad y saldos.

## Archivos principales

- `lib/state/app_store.dart`
- `lib/models/movement_record.dart`
- `lib/models/debt_record.dart`
- `lib/features/dashboard/dashboard_movements_part.dart`
- `lib/features/dashboard/dashboard_details_part.dart`
- `lib/features/dashboard/dashboard_monthly_part.dart`

## Reglas de negocio clave

- Crear una cuenta por cobrar no es ingreso real.
- El ingreso real aparece cuando se registra el cobro.
- Un gasto de contado impacta gastos directamente.
- Un gasto a credito crea o afecta una cuenta por pagar.
- El dashboard muestra gastos programados del periodo, no necesariamente el total de la deuda.
- Aplicar pagos a cuentas por pagar no debe duplicar gastos.
- Las parcialidades deben conservar fecha, monto y relacion con el registro original.

## Checklist antes de aprobar

- Los totales de ingreso, gasto, utilidad y saldo pendiente siguen consistentes.
- Los pagos parciales se asignan al registro correcto.
- Editar o eliminar movimientos no deja historial huerfano.
- Los filtros por dia y mes respetan la fecha seleccionada.
- Los tests de movimientos/deudas pasan o se agregan casos nuevos.

## Riesgos que vigila

- Duplicar ingresos o gastos.
- Inflar utilidad con cuentas aun no cobradas.
- Perder la relacion entre movimiento, deuda y plan de pago.
- Mostrar saldos diferentes en resumen, detalle y estado de cuenta.
