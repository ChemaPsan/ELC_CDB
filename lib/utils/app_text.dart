import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../state/app_store.dart';

class AppText {
  final bool english;

  const AppText(this.english);

  static AppText of(BuildContext context) {
    final profile = context.watch<AppStore>().profile;
    return AppText(profile.isEnglish);
  }

  static AppText read(BuildContext context) {
    final profile = context.read<AppStore>().profile;
    return AppText(profile.isEnglish);
  }

  String get appSubtitle =>
      english ? 'Simple, clear control' : 'Control simple y claro';
  String get register => english ? 'Register' : 'Registrar';
  String get summary => english ? 'Summary' : 'Resumen';
  String get modules => english ? 'Modules' : 'Módulos';
  String get moreModules => english ? 'More modules' : 'Más módulos';
  String get sales => english ? 'Sales' : 'Ventas';
  String get catalog => english ? 'Catalog' : 'Catálogo';
  String get catalogHint => english
      ? 'Create a simple list of products and services to share as PDF.'
      : 'Crea una lista simple de productos y servicios para compartir en PDF.';
  String get addCatalogItem =>
      english ? 'Add item' : 'Agregar producto/servicio';
  String get editCatalogItem => english ? 'Edit item' : 'Editar elemento';
  String get saveCatalogItem => english ? 'Save item' : 'Guardar elemento';
  String get exportCatalogPdf =>
      english ? 'Export catalog PDF' : 'Exportar catálogo PDF';
  String get sendCatalogPdf => english ? 'Send PDF' : 'Enviar PDF';
  String get catalogProducts => english ? 'Products' : 'Productos';
  String get catalogServices => english ? 'Services' : 'Servicios';
  String get catalogProduct => english ? 'Product' : 'Producto';
  String get catalogService => english ? 'Service' : 'Servicio';
  String get catalogItemType => english ? 'Item type' : 'Tipo de elemento';
  String get catalogPhoto => english ? 'Photo' : 'Foto';
  String get catalogPhotoHint => english
      ? 'Stored locally and optimized to save space.'
      : 'Se guarda localmente y se optimiza para ocupar menos espacio.';
  String get takePhoto => english ? 'Camera' : 'Cámara';
  String get choosePhoto => english ? 'Gallery' : 'Galería';
  String get removePhoto => english ? 'Remove photo' : 'Quitar foto';
  String get catalogImageError => english
      ? 'Could not process the image.'
      : 'No se pudo procesar la imagen.';
  String get catalogItemName => english ? 'Name' : 'Nombre';
  String get price => english ? 'Price' : 'Precio';
  String get catalogUnit => english ? 'Unit' : 'Unidad';
  String get catalogUnitOptional =>
      english ? 'Unit (optional)' : 'Unidad (opcional)';
  String get descriptionOptional =>
      english ? 'Description (optional)' : 'Descripción (opcional)';
  String get catalogActive =>
      english ? 'Visible in catalog' : 'Visible en catálogo';
  String get catalogInactive => english ? 'Inactive' : 'Inactivo';
  String get noCatalogItems => english
      ? 'Add your first product or service to build your catalog.'
      : 'Agrega tu primer producto o servicio para crear tu catálogo.';
  String get catalogNoActiveItems => english
      ? 'There are no active catalog items to export.'
      : 'No hay elementos activos del catálogo para exportar.';
  String get catalogNameRequired =>
      english ? 'Enter the item name.' : 'Ingresa el nombre del elemento.';
  String get catalogItemSaved =>
      english ? 'Catalog item saved.' : 'Elemento de catálogo guardado.';
  String get catalogItemDeleted =>
      english ? 'Catalog item deleted.' : 'Elemento de catálogo eliminado.';
  String get deleteCatalogItem =>
      english ? 'Delete catalog item' : 'Eliminar elemento';
  String get deleteCatalogItemQuestion => english
      ? 'This item will be removed from your catalog.'
      : 'Este elemento se quitará de tu catálogo.';
  String get markCatalogInactive =>
      english ? 'Mark inactive' : 'Marcar inactivo';
  String get markCatalogActive => english ? 'Mark active' : 'Marcar activo';
  String get catalogPdfTitle => english
      ? 'Products and services catalog'
      : 'Catálogo de productos y servicios';
  String get catalogActiveItems =>
      english ? 'Active items' : 'Elementos activos';
  String get catalogPdfError => english
      ? 'Could not generate the catalog PDF.'
      : 'No se pudo generar el PDF del catálogo.';
  String get catalogShareText => english
      ? 'I am sharing my products and services catalog.'
      : 'Te comparto mi catálogo de productos y servicios.';
  String get catalogFilePrefix => english ? 'CDB catalog' : 'Catalogo CDB';
  String get more => english ? 'More' : 'Más';
  String get cancel => english ? 'Cancel' : 'Cancelar';
  String get sale => english ? 'Sale' : 'Venta';
  String get registerSale => english ? 'Register sale' : 'Registrar venta';
  String get saveSale => english ? 'Save sale' : 'Guardar venta';
  String get saleDetail => english ? 'Sale detail' : 'Detalle de venta';
  String get saleDetailOptional =>
      english ? 'Sale detail (optional)' : 'Detalle de venta (opcional)';
  String get saleDefaultConcept => english ? 'Sale' : 'Venta';
  String get saleType => english ? 'Sale type' : 'Tipo de venta';
  String get cashSale => english ? 'Cash sale' : 'Venta de contado';
  String get creditSale => english ? 'Credit sale' : 'Venta a crédito';
  String get customer => english ? 'Customer' : 'Cliente';
  String get customerOptional =>
      english ? 'Customer (optional)' : 'Cliente (opcional)';
  String get customerRequired =>
      english ? 'Enter the customer.' : 'Ingresa el cliente.';
  String get nextCollectionDate =>
      english ? 'Next collection date' : 'Próxima fecha de cobro';
  String get saleSaved => english ? 'Sale saved.' : 'Venta guardada.';
  String get salesHint => english
      ? 'Register cash sales as income or credit sales as receivables.'
      : 'Registra ventas de contado como ingresos o ventas a crédito como cuentas por cobrar.';
  String get salesThisMonth =>
      english ? 'Sales this month' : 'Ventas de este mes';
  String get cashSales => english ? 'Cash sales' : 'Ventas de contado';
  String get creditSales => english ? 'Credit sales' : 'Ventas a crédito';
  String get salesDetailReport =>
      english ? 'Sales detail' : 'Detalle de ventas';
  String get noSales =>
      english ? 'No sales in this period.' : 'No hay ventas en este periodo.';
  String get noSalesMonth =>
      english ? 'No sales for this month.' : 'No hay ventas este mes.';
  String get addedToIncome =>
      english ? 'Added to income' : 'Agregada a ingresos';
  String get addedToReceivable =>
      english ? 'Added to receivables' : 'Agregada a cuentas por cobrar';
  String get income => english ? 'Income' : 'Ingresos';
  String get expenses => english ? 'Expenses' : 'Gastos';
  String get agenda => english ? 'Agenda' : 'Agenda';
  String get calendar => english ? 'Calendar' : 'Calendario';
  String get day => english ? 'Day' : 'Día';
  String get month => english ? 'Month' : 'Mes';
  String get year => english ? 'Year' : 'Año';
  String get events => english ? 'Events' : 'Eventos';
  String get noEvents =>
      english ? 'No events for this day.' : 'No hay eventos para este día.';
  String get notes => english ? 'Notes' : 'Notas';
  String get noNotes =>
      english ? 'No notes for this day.' : 'No hay notas para este día.';
  String get checklists => english ? 'Checklists' : 'Listas';
  String get noChecklists =>
      english ? 'No checklists for this day.' : 'No hay listas para este día.';
  String get addEvent => english ? 'Add event' : 'Agregar evento';
  String get saveEvent => english ? 'Save event' : 'Guardar evento';
  String get eventTitle => english ? 'Event title' : 'Título del evento';
  String get eventDescription =>
      english ? 'Description (optional)' : 'Descripción (opcional)';
  String get eventTime =>
      english ? 'Event time (optional)' : 'Hora del evento (opcional)';
  String get notification => english ? 'Notification' : 'Notificación';
  String get notifyAtNine => english
      ? 'Notify at 9:00 AM on the event day.'
      : 'Notificar a las 9:00 AM del día del evento.';
  String get titleRequired => english ? 'Enter a title.' : 'Ingresa un título.';
  String get addNote => english ? 'Add note' : 'Agregar nota';
  String get saveNote => english ? 'Save note' : 'Guardar nota';
  String get noteTitle => english ? 'Note title' : 'Título de la nota';
  String get noteContent => english ? 'Note content' : 'Contenido de la nota';
  String get noteRequired => english ? 'Enter a note.' : 'Ingresa una nota.';
  String get addChecklist => english ? 'Add checklist' : 'Agregar checklist';
  String get saveChecklist => english ? 'Save checklist' : 'Guardar lista';
  String get checklistTitle =>
      english ? 'Checklist title' : 'Título de la lista';
  String get checklistItems => english ? 'Items' : 'Elementos';
  String get checklistItemHint =>
      english ? 'Task or pending item' : 'Tarea o pendiente';
  String get checklistItemRequired =>
      english ? 'Add at least one item.' : 'Agrega al menos un elemento.';
  String get quickActions => english ? 'Quick actions' : 'Acciones rápidas';
  String get selectedDate => english ? 'Selected date' : 'Fecha seleccionada';
  String get previous => english ? 'Previous' : 'Anterior';
  String get next => english ? 'Next' : 'Siguiente';
  String get delete => english ? 'Delete' : 'Eliminar';
  String get eventSaved => english ? 'Event saved.' : 'Evento guardado.';
  String get noteSaved => english ? 'Note saved.' : 'Nota guardada.';
  String get checklistSaved => english ? 'Checklist saved.' : 'Lista guardada.';
  String get agendaHint => english
      ? 'Events, notes, checklists and financial actions for the selected date.'
      : 'Eventos, notas, listas y acciones financieras para la fecha seleccionada.';
  String get scheduledCollections =>
      english ? 'Scheduled collections' : 'Cobros programados';
  String get scheduledPayments =>
      english ? 'Scheduled payments' : 'Pagos programados';
  String get noScheduledCollections => english
      ? 'No scheduled collections for this day.'
      : 'No hay cobros programados para este día.';
  String get noScheduledPayments => english
      ? 'No scheduled payments for this day.'
      : 'No hay pagos programados para este día.';
  String get receivable => english ? 'Receivables' : 'Por cobrar';
  String get payable => english ? 'Payables' : 'Por pagar';
  String get pendingToReceive =>
      english ? 'Pending to receive' : 'Pendiente de recibir';
  String get pendingToPay =>
      english ? 'Pending to settle' : 'Pendiente de liquidar';
  String get savings => english ? 'Savings' : 'Ahorros';
  String get goalsAndProgress =>
      english ? 'Goals and progress' : 'Metas y progreso';
  String get estimatedProfit => english ? 'Monthly profit' : 'Utilidad del mes';
  String get historicalProfit =>
      english ? 'Historical profit' : 'Utilidad Historica';
  String get incomeMinusExpenses =>
      english ? 'Income - expenses' : 'Ingresos - gastos';
  String get statements => english ? 'Statements' : 'Estados de cuenta';
  String get exportPdfExcel =>
      english ? 'Export PDF or Excel' : 'Exportar PDF o Excel';
  String get backupAndTransfer =>
      english ? 'Backup and transfer' : 'Respaldo y transferencia';
  String get unlockPlus => english ? 'Unlock PLUS' : 'Desbloquear PLUS';
  String get plusIncludes => english ? 'PLUS includes' : 'PLUS incluye';
  String get plusOneTimeDescription => english
      ? 'PLUS unlocks all premium features with a one-time Google Play purchase.'
      : 'PLUS desbloquea todas las funciones premium con un pago único en Google Play.';
  String get plusGooglePlayUnavailable => english
      ? 'Google Play purchase unavailable'
      : 'Compra de Google Play no disponible';
  String get buyPlus => english ? 'Buy PLUS' : 'Comprar PLUS';
  String buyPlusWithPrice(String price) =>
      english ? 'Buy PLUS · $price' : 'Comprar PLUS · $price';
  String get restorePurchase =>
      english ? 'Restore purchase' : 'Restaurar compra';
  String get plusUnlocked => english ? 'PLUS unlocked' : 'PLUS desbloqueado';
  String get plusUnlockedMessage => english
      ? 'All PLUS features are now available.'
      : 'Todas las funciones PLUS ya estan disponibles.';
  String plusRequiredFor(String feature) =>
      english ? '$feature is part of PLUS.' : '$feature forma parte de PLUS.';
  String get plusBenefitAgenda => english
      ? 'Agenda: calendar, events, notes and checklists.'
      : 'Agenda: calendario, eventos, notas y listas.';
  String get plusBenefitSavings => english
      ? 'Savings: goals and progress tracking.'
      : 'Ahorros: metas y seguimiento de progreso.';
  String get plusBenefitReceivables => english
      ? 'Receivables: accounts and pending collections.'
      : 'Cuentas por cobrar: cuentas y cobros pendientes.';
  String get plusBenefitSales => english
      ? 'Sales: cash and credit sales connected to income and receivables.'
      : 'Ventas: ventas de contado y crédito conectadas a ingresos y cuentas por cobrar.';
  String get plusBenefitCatalog => english
      ? 'Catalog: products and services with photos and PDF export.'
      : 'Catálogo: productos y servicios con fotos y exportación PDF.';
  String get plusBenefitStatements => english
      ? 'Statements: reports and PDF or Excel exports.'
      : 'Estados de cuenta: reportes y exportación PDF o Excel.';
  String get plusBenefitBackup => english
      ? 'Backup: protected export and restore.'
      : 'Respaldo: exportación y restauración protegida.';
  String get news => english ? 'News' : 'Noticias';
  String get comingSoon => english ? 'Coming soon' : 'Próximamente';
  String get today => english ? 'Today' : 'Hoy';
  String get thisMonth => english ? 'This month' : 'Este mes';
  String get dailyIncome => english ? 'Daily income' : 'Ingresos del día';
  String get otherIncome => english ? 'Other income' : 'Otros ingresos';
  String get totalIncome => english ? 'Total income' : 'Ingresos totales';
  String get monthlyTotal => english ? 'Monthly total' : 'Acumulado mensual';
  String get cashExpense => english ? 'Cash expense' : 'Gasto contado';
  String get paidToday => english ? 'Paid today' : 'Pagado hoy';
  String get creditExpense => english ? 'Credit expense' : 'Gasto a credito';
  String get financedPurchases =>
      english ? 'Scheduled credit installments' : 'Parcialidades programadas';
  String get totalExpenses => english ? 'Total expenses' : 'Gastos totales';
  String get addMovement =>
      english ? 'Register movement' : 'Registrar movimiento';
  String get addIncome => english ? 'Register income' : 'Registrar ingreso';
  String get addExpense => english ? 'Register expense' : 'Registrar gasto';
  String get addReceivable =>
      english ? 'Register receivable' : 'Registrar cuenta por cobrar';
  String get saveIncome => english ? 'Save income' : 'Guardar ingreso';
  String get saveExpense => english ? 'Save expense' : 'Guardar gasto';
  String get saveReceivable =>
      english ? 'Save receivable' : 'Guardar cuenta por cobrar';
  String get amount => english ? 'Amount' : 'Monto';
  String get concept => english ? 'Concept' : 'Concepto';
  String get date => english ? 'Date' : 'Fecha';
  String get debtor => english ? 'Debtor' : 'Deudor';
  String get creditorProvider =>
      english ? 'Creditor / provider' : 'Acreedor / proveedor';
  String get providerDestination =>
      english ? 'Provider / destination' : 'Proveedor / destino';
  String get sourceClient => english ? 'Source / client' : 'Origen / cliente';
  String get whoPaidSource =>
      english ? 'Who paid / source' : 'Quién pagó / origen';
  String get movementConceptRequired => english
      ? 'Enter the movement concept.'
      : 'Ingresa el concepto del movimiento.';
  String get validAmountRequired =>
      english ? 'Enter a valid amount.' : 'Ingresa un monto válido.';
  String get debtorRequired =>
      english ? 'Enter the debtor.' : 'Ingresa el deudor.';
  String get installmentsRequired => english
      ? 'Enter the total installments.'
      : 'Ingresa las parcialidades totales.';
  String enterField(String field) => english
      ? 'Enter ${field.toLowerCase()}.'
      : 'Ingresa ${field.toLowerCase()}.';
  String get paymentPlan => english ? 'Payment plan' : 'Plan de pagos';
  String get customizePaymentPlan =>
      english ? 'Customize payment plan' : 'Personalizar plan de pagos';
  String customPlan(int count) => english
      ? 'Custom plan · $count installments'
      : 'Plan personalizado · $count parcialidades';
  String get firstPayment =>
      english ? 'First payment for this record' : 'Primer pago del registro';
  String get accountStatement =>
      english ? 'Account statements' : 'Estados de cuenta';
  String get selectDateRange =>
      english ? 'Select a date range' : 'Selecciona un rango de fechas';
  String get range => english ? 'Range' : 'Rango';
  String get from => english ? 'From' : 'Desde';
  String get to => english ? 'To' : 'Hasta';
  String get periodSummary =>
      english ? 'Period summary' : 'Resumen del periodo';
  String get net => english ? 'Net' : 'Neto';
  String get periodSavings => english ? 'Period savings' : 'Ahorro periodo';
  String get receivedPayments =>
      english ? 'Payments received' : 'Cobros recibidos';
  String get paymentsMade => english ? 'Payments made' : 'Pagos realizados';
  String get receivablePeriod =>
      english ? 'Receivable period' : 'Por cobrar periodo';
  String get payablePeriod => english ? 'Payable period' : 'Por pagar periodo';
  String get currentReceivable =>
      english ? 'Current receivable' : 'Por cobrar actual';
  String get currentPayable => english ? 'Current payable' : 'Por pagar actual';
  String get exportExcel => english ? 'Export to Excel' : 'Exportar a Excel';
  String get exportPdf => english ? 'Export to PDF' : 'Exportar a PDF';
  String get generatingExcel =>
      english ? 'Generating Excel...' : 'Generando Excel...';
  String get generatingPdf =>
      english ? 'Generating PDF...' : 'Generando PDF...';
  String get periodMovements =>
      english ? 'Period movements' : 'Movimientos del periodo';
  String records(int count) => english ? '$count records' : '$count registros';
  String get noMovements => english
      ? 'No movements in this range.'
      : 'No hay movimientos en este rango.';
  String get payableDueSection => english
      ? 'Payables due in the period'
      : 'Por pagar: qué se debe pagar en el periodo';
  String get noPayableDue => english
      ? 'No scheduled payable payments in this period.'
      : 'No hay pagos programados por pagar en este periodo.';
  String get receivableDueSection => english
      ? 'Receivables due in the period'
      : 'Por cobrar: qué se debe cobrar en el periodo';
  String get noReceivableDue => english
      ? 'No scheduled receivable payments in this period.'
      : 'No hay cobros programados por cobrar en este periodo.';
  String get accountStatementTitle =>
      english ? 'Account statement' : 'Estado de cuenta';
  String get profile => english ? 'Profile' : 'Perfil';
  String get period => english ? 'Period' : 'Periodo';
  String get indicator => english ? 'Indicator' : 'Indicador';
  String get value => english ? 'Value' : 'Valor';
  String get totalRecords => english ? 'Total records' : 'Total de registros';
  String get recordsLabel => english ? 'Records' : 'Registros';
  String get type => english ? 'Type' : 'Tipo';
  String get person => english ? 'Person' : 'Persona';
  String get note => english ? 'Note' : 'Nota';
  String get direction => english ? 'Direction' : 'Dirección';
  String get transfer => english ? 'Transfer' : 'Transferencia';
  String get totalAmount => english ? 'Total amount' : 'Monto total';
  String get originalAmount => english ? 'Original amount' : 'Monto original';
  String get paid => english ? 'Paid' : 'Pagado';
  String get collected => english ? 'Collected' : 'Cobrado';
  String get pending => english ? 'Pending' : 'Pendiente';
  String get nextPayment => english ? 'Next payment' : 'Próximo pago';
  String get installments => english ? 'Installments' : 'Parcialidades';
  String get accountMovements =>
      english ? 'Account movements' : 'Movimientos de la cuenta';
  String get noAccountMovements => english
      ? 'This account does not have movements yet.'
      : 'Esta cuenta aún no tiene movimientos.';
  String get applyPayment => english ? 'Apply payment' : 'Aplicar pago';
  String get applyCollection => english ? 'Apply collection' : 'Aplicar cobro';
  String get paymentHistory =>
      english ? 'Payment history' : 'Historial de pagos';
  String get noPaymentsRegistered =>
      english ? 'No payments registered yet.' : 'Aún no hay pagos registrados.';
  String get useThisPlan => english ? 'Use this plan' : 'Usar este plan';
  String installmentNumber(int number) =>
      english ? 'Installment $number' : 'Parcialidad $number';
  String planTotal(String amount) =>
      english ? 'Plan: $amount' : 'Plan: $amount';
  String dueOn(String date) => english ? 'Due: $date' : 'Vence: $date';
  String paidPending(String paidAmount, String pendingAmount) => english
      ? 'Paid: $paidAmount · Pending: $pendingAmount'
      : 'Pagado: $paidAmount · Pendiente: $pendingAmount';
  String planFirstPayment(int count, String date) => english
      ? 'Plan: $count installments · First payment: $date'
      : 'Plan: $count parcialidades · Primer pago: $date';
  String paidForRecord(String paidAmount, String pendingAmount) => english
      ? 'Record paid: $paidAmount · pending: $pendingAmount'
      : 'Registro pagado: $paidAmount · pendiente: $pendingAmount';
  String get assignToRecords =>
      english ? 'Assign to records' : 'Asignar a registros';
  String assignedAmount(String amount) =>
      english ? 'Assigned: $amount' : 'Asignado: $amount';
  String pendingAmount(String amount) =>
      english ? 'Pending: $amount' : 'Pendiente: $amount';
  String get optionalNote => english ? 'Note (optional)' : 'Nota (opcional)';
  String get confirmPayment => english ? 'Confirm payment' : 'Confirmar pago';
  String get confirmCollection =>
      english ? 'Confirm collection' : 'Confirmar cobro';
  String get paymentAmountMaxPending => english
      ? 'Payment amount (max. pending)'
      : 'Monto a pagar (máx. pendiente)';
  String get edit => english ? 'Edit' : 'Editar';
  String get detail => english ? 'Detail' : 'Detalle';
  String get totalInstallments =>
      english ? 'Total installments' : 'Parcialidades totales';
  String get installmentsForRecord => english
      ? 'Installments for this record'
      : 'Parcialidades de este registro';
  String get totalInstallmentsHint =>
      english ? 'Ex: 4 (to show 1/4)' : 'Ej: 4 (para mostrar 1/4)';
  String get saveChanges => english ? 'Save changes' : 'Guardar cambios';
  String get amountGreaterThanZero => english
      ? 'The amount must be greater than 0.'
      : 'El monto debe ser mayor a 0.';
  String get cannotPayMoreThanPending => english
      ? 'You cannot pay more than the pending amount.'
      : 'No puedes pagar más de lo pendiente.';
  String get assignedMustMatchAmount => english
      ? 'The assigned sum must match the amount.'
      : 'La suma asignada debe coincidir con el monto.';
  String get cannotAssignMoreThanPendingRecord => english
      ? 'You cannot assign more than the pending amount for a record.'
      : 'No puedes asignar más de lo pendiente en un registro.';
  String get debtorAndDetailRequired => english
      ? 'Debtor and detail are required.'
      : 'Deudor y detalle son obligatorios.';
  String get totalInstallmentsGreaterThanZero => english
      ? 'Total installments must be greater than 0.'
      : 'Parcialidades totales debe ser mayor a 0.';
  String get totalCannotBeLessThanPaid => english
      ? 'The total amount cannot be less than what has already been paid.'
      : 'El monto total no puede ser menor a lo ya pagado.';

  String get viewToday => english ? 'Today' : 'Hoy';
  String get viewDay => english ? 'Other day' : 'Otro día';
  String get viewMonth => english ? 'Monthly' : 'Mensual';
  String get selectedDay => english ? 'Selected day' : 'Día seleccionado';
  String get selectedMonth => english ? 'Selected month' : 'Mes seleccionado';
  String get dayTotal => english ? 'Day total' : 'Total del día';
  String get monthTotal => english ? 'Month total' : 'Total del mes';
  String get chooseDay => english ? 'Choose day' : 'Elegir día';
  String get chooseMonth => english ? 'Choose month' : 'Elegir mes';

  String get status => english ? 'Status' : 'Estado';
  String get statusPending => english ? 'Pending' : 'Pendiente';
  String get statusDueToday => english ? 'Due today' : 'Vence hoy';
  String get statusOverdue => english ? 'Overdue' : 'Vencido';
  String get statusSettled => english ? 'Settled' : 'Liquidado';
  String get statusScheduled => english ? 'Scheduled' : 'Programado';
  String get nextDueDate => english ? 'Next due date' : 'Próximo vencimiento';
  String get originalTotal => english ? 'Original total' : 'Total original';

  String get filterAll => english ? 'All' : 'Todo';
  String get filterReal => english ? 'Real movements' : 'Movimientos reales';
  String get filterScheduled => english ? 'Scheduled' : 'Programados';
  String get filterPending => english ? 'Pending' : 'Pendientes';
  String get filterSettled => english ? 'Settled' : 'Liquidados';
  String get whatAlreadyHappened =>
      english ? 'What already happened' : 'Lo que ya pasó';
  String get whatIsScheduled =>
      english ? 'What is scheduled' : 'Lo que está programado';
  String get whatStillPending =>
      english ? 'What is still pending' : 'Lo que sigue pendiente';
  String get noPastItems => english
      ? 'No real movements for this filter.'
      : 'No hay movimientos reales para este filtro.';
  String get noScheduledItems => english
      ? 'No scheduled items for this filter.'
      : 'No hay programados para este filtro.';
  String get noPendingItems => english
      ? 'No pending items for this filter.'
      : 'No hay pendientes para este filtro.';

  String get recalculatePlanQuestion => english
      ? 'Do you want to recalculate the payment plan?'
      : '¿Quieres recalcular el plan de pagos?';
  String get recalculatePlanHelp => english
      ? 'Useful when amount, due date, or installments changed.'
      : 'Útil cuando cambiaste monto, fecha o parcialidades.';
  String get keepCurrentPlan =>
      english ? 'Keep current plan' : 'Mantener plan actual';
  String get recalculateInstallments =>
      english ? 'Recalculate installments' : 'Recalcular parcialidades';
  String get multipleRecordsKeepPlan => english
      ? 'This account has several records, so the current plans were kept.'
      : 'Esta cuenta tiene varios registros, por eso se mantuvieron los planes actuales.';

  String get appLocked => english ? 'CDB locked' : 'CDB bloqueada';
  String get unlockApp => english ? 'Unlock' : 'Desbloquear';
  String get unlockReason =>
      english ? 'Unlock CDB to continue' : 'Desbloquea CDB para continuar';
  String get unlockHelp => english
      ? 'Use fingerprint, face, or your device passcode to continue.'
      : 'Usa huella, rostro o el código de tu dispositivo para continuar.';
  String get accountStatementFor =>
      english ? 'Account statement for' : 'Estado de cuenta de';
  String get accountStatementFrom =>
      english ? 'Account statement from' : 'Estado de cuenta del';
  String get couldNotGenerateExcel => english
      ? 'Could not generate the Excel file.'
      : 'No se pudo generar el archivo de Excel.';
  String get statementFilePrefix =>
      english ? 'CDB account statement' : 'Estado de cuenta CDB';
  String periodConnector() => english ? 'to' : 'al';
}
