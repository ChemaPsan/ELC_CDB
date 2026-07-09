part of 'dashboard_screen.dart';

/// ------------------------------
/// Detalles de Ingresos (Ingresos del día / Otros ingresos)
/// ------------------------------
enum IncomeDetailType { ingresosDia, otrosIngresos }

class IncomeDetailItem {
  String titulo;
  String subtitle;
  double monto;
  DateTime fecha;

  IncomeDetailItem({
    required this.titulo,
    required this.subtitle,
    required this.monto,
    required this.fecha,
  });

  IncomeDetailItem copy() => IncomeDetailItem(
    titulo: titulo,
    subtitle: subtitle,
    monto: monto,
    fecha: fecha,
  );
}

class IncomeDetailScreen extends StatelessWidget {
  final IncomeDetailType type;
  final DateTime? day;

  const IncomeDetailScreen({super.key, required this.type, this.day});

  Color _accent() => const Color(0xFF16A34A);

  String _title(AppText text) => type == IncomeDetailType.ingresosDia
      ? text.dailyIncome
      : text.otherIncome;

  String _subtitle(AppText text) => type == IncomeDetailType.ingresosDia
      ? (text.english
            ? 'Daily income concepts'
            : 'Conceptos de ingresos del día')
      : (text.english
            ? 'Other daily income concepts'
            : 'Conceptos de otros ingresos del día');

  IconData _icon() =>
      type == IncomeDetailType.ingresosDia ? Icons.storefront : Icons.payments;

  String _fmtMoney(double value) => cdbFormatMoney(value);

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final hh = d.hour.toString().padLeft(2, '0');
    final mi = d.minute.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year} · $hh:$mi';
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final text = AppText.of(context);
    final activeDay = day ?? DateTime.now();

    final todayItems = store.incomeItemsForDay(activeDay);

    final items = type == IncomeDetailType.ingresosDia
        ? todayItems
              .where(
                (e) =>
                    e.type == MovementType.saleCash ||
                    e.type == MovementType.incomeDaily,
              )
              .toList()
        : todayItems
              .where(
                (e) =>
                    e.type == MovementType.incomeOther ||
                    e.type == MovementType.debtPaymentReceived,
              )
              .toList();

    final total = items.fold<double>(0, (sum, e) => sum + e.amount);

    return Scaffold(
      backgroundColor: CdbColors.pageOf(context),
      appBar: AppBar(
        backgroundColor: CdbColors.violetDark,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _accent().withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_icon(), color: _accent(), size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _title(text),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  Text(
                    _subtitle(text),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: CdbColors.white.withValues(alpha: 0.76),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(_cdbPagePadding(context)),
        child: Container(
          decoration: BoxDecoration(
            color: CdbColors.panelOf(context),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: CdbColors.lineOf(context)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 22,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(
                        color: CdbColors.textMutedOf(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          _fmtMoney(total),
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                            color: _accent(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _accent().withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'MXN',
                            style: TextStyle(
                              color: _accent(),
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: CdbColors.lineOf(context)),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Text(
                          text.english
                              ? 'No records yet.'
                              : 'Aún no hay registros.',
                          style: TextStyle(
                            color: CdbColors.textMutedOf(context),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(14),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final it = items[i];

                          final isEditable =
                              it.type == MovementType.saleCash ||
                              it.type == MovementType.incomeDaily ||
                              it.type == MovementType.incomeOther;

                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: isEditable
                                ? () async {
                                    final updated =
                                        await showModalBottomSheet<
                                          IncomeDetailItem
                                        >(
                                          context: context,
                                          isScrollControlled: true,
                                          backgroundColor: Colors.transparent,
                                          builder: (_) => _EditIncomeItemSheet(
                                            accent: _accent(),
                                            movementId: it.id,
                                            item: IncomeDetailItem(
                                              titulo: it.concept,
                                              subtitle: it.person,
                                              monto: it.amount,
                                              fecha: it.date,
                                            ),
                                          ),
                                        );

                                    if (updated != null) {
                                      context.read<AppStore>().updateMovement(
                                        movementId: it.id,
                                        concept: updated.titulo,
                                        person: updated.subtitle,
                                        amount: updated.monto,
                                        date: updated.fecha,
                                      );
                                    }
                                  }
                                : null,
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: CdbColors.fieldOf(context),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: CdbColors.lineOf(context),
                                ),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: _accent().withValues(
                                      alpha: 0.12,
                                    ),
                                    child: Icon(
                                      _icon(),
                                      color: _accent(),
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          it.concept,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          it.person,
                                          style: TextStyle(
                                            color: CdbColors.textMutedOf(
                                              context,
                                            ),
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          _fmtDate(it.date),
                                          style: TextStyle(
                                            color: CdbColors.textMutedOf(
                                              context,
                                            ),
                                            fontWeight: FontWeight.w700,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    _fmtMoney(it.amount),
                                    style: TextStyle(
                                      color: _accent(),
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditIncomeItemSheet extends StatefulWidget {
  final Color accent;
  final String movementId;
  final IncomeDetailItem item;

  const _EditIncomeItemSheet({
    required this.accent,
    required this.movementId,
    required this.item,
  });

  @override
  State<_EditIncomeItemSheet> createState() => _EditIncomeItemSheetState();
}

class _EditIncomeItemSheetState extends State<_EditIncomeItemSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _subtitleCtrl;
  late final TextEditingController _amountCtrl;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.item.titulo);
    _subtitleCtrl = TextEditingController(text: widget.item.subtitle);
    _amountCtrl = TextEditingController(text: cdbMoneyInput(widget.item.monto));
    _date = widget.item.fecha;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subtitleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  double _parseAmount(String s) {
    final cleaned = s.replaceAll(',', '').replaceAll('\$', '').trim();
    return double.tryParse(cleaned) ?? 0;
  }

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final hh = d.hour.toString().padLeft(2, '0');
    final mi = d.minute.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year} · $hh:$mi';
  }

  InputDecoration _dec(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Theme.of(context).dividerColor),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Theme.of(context).dividerColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: CdbColors.brand),
    ),
  );

  Future<void> _delete() async {
    final text = AppText.read(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(text.english ? 'Delete income' : 'Eliminar ingreso'),
          content: Text(
            text.english
                ? 'Are you sure you want to delete this record?'
                : '¿Seguro que quieres eliminar este registro?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(text.english ? 'Cancel' : 'Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(text.english ? 'Delete' : 'Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    context.read<AppStore>().deleteMovement(widget.movementId);

    Navigator.pop(context);

    _showCdbNotice(
      context,
      text.english ? 'Income deleted.' : 'Ingreso eliminado.',
      type: AppNoticeType.success,
    );
  }

  void _save() {
    final text = AppText.read(context);
    final title = _titleCtrl.text.trim();
    final sub = _subtitleCtrl.text.trim();
    final amount = _parseAmount(_amountCtrl.text);

    if (title.isEmpty) {
      _showCdbNotice(
        context,
        text.english ? 'Title is required.' : 'El titulo es obligatorio.',
      );
      return;
    }
    if (sub.isEmpty) {
      _showCdbNotice(
        context,
        text.english ? 'Person is required.' : 'La persona es obligatoria.',
      );
      return;
    }
    if (amount <= 0) {
      _showCdbNotice(
        context,
        text.english
            ? 'Amount must be greater than 0.'
            : 'El monto debe ser mayor a 0.',
      );
      return;
    }

    context.read<AppStore>().updateMovement(
      movementId: widget.movementId,
      concept: title,
      person: sub,
      amount: amount,
      date: _date,
    );

    Navigator.pop(context);

    _showCdbNotice(
      context,
      text.english ? 'Income updated.' : 'Ingreso actualizado.',
      type: AppNoticeType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    final text = AppText.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
      ),
      child: Material(
        color: CdbColors.panelOf(context),
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: widget.accent.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.edit, color: widget.accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      text.english ? 'Edit income' : 'Editar ingreso',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _titleCtrl,
                decoration: _dec(text.english ? 'Title' : 'Título'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _subtitleCtrl,
                decoration: _dec(
                  text.english ? 'Person / detail' : 'Persona / detalle',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                decoration: _dec(text.amount),
              ),
              const SizedBox(height: 10),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    initialDate: _date,
                  );
                  if (picked == null) return;

                  final t = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(
                      hour: _date.hour,
                      minute: _date.minute,
                    ),
                  );

                  setState(() {
                    _date = DateTime(
                      picked.year,
                      picked.month,
                      picked.day,
                      t?.hour ?? _date.hour,
                      t?.minute ?? _date.minute,
                    );
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: CdbColors.fieldOf(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: CdbColors.lineOf(context)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_month,
                        size: 18,
                        color: CdbColors.textMutedOf(context),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${text.date}: ${_fmtDate(_date)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: CdbColors.textStrongOf(context),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: CdbColors.textMutedOf(context),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _ActionBtn(
                color: widget.accent,
                icon: Icons.save,
                label: text.english ? 'Save changes' : 'Guardar cambios',
                onTap: _save,
              ),
              const SizedBox(height: 10),
              _GhostBtn(
                icon: Icons.delete_outline,
                label: text.english ? 'Delete record' : 'Eliminar registro',
                onTap: _delete,
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}

/// ------------------------------
/// Detalles de Gastos (Gasto contado / Gasto a crédito)
/// ------------------------------
enum ExpenseDetailType { gastoContado, gastoCredito }

class ExpenseDetailItem {
  String titulo;
  String subtitle;
  double monto;
  DateTime fecha;

  ExpenseDetailItem({
    required this.titulo,
    required this.subtitle,
    required this.monto,
    required this.fecha,
  });

  ExpenseDetailItem copy() => ExpenseDetailItem(
    titulo: titulo,
    subtitle: subtitle,
    monto: monto,
    fecha: fecha,
  );
}

class ExpenseDetailScreen extends StatelessWidget {
  final ExpenseDetailType type;
  final DateTime? day;

  const ExpenseDetailScreen({super.key, required this.type, this.day});

  Color _accent() => const Color(0xFFFF5A5A);

  String _title(AppText text) => type == ExpenseDetailType.gastoContado
      ? text.cashExpense
      : text.creditExpense;

  String _subtitle(AppText text) => type == ExpenseDetailType.gastoContado
      ? (text.english
            ? 'Concepts paid immediately'
            : 'Conceptos pagados al momento')
      : (text.english
            ? 'Financed or pending concepts'
            : 'Conceptos financiados o pendientes');

  IconData _icon() => type == ExpenseDetailType.gastoContado
      ? Icons.receipt_long
      : Icons.credit_card;

  String _fmtMoney(double value) => cdbFormatMoney(value);

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final hh = d.hour.toString().padLeft(2, '0');
    final mi = d.minute.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year} · $hh:$mi';
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final text = AppText.of(context);
    final activeDay = day ?? DateTime.now();

    final todayItems = store.expenseItemsForDay(activeDay);

    final items = type == ExpenseDetailType.gastoContado
        ? todayItems.where((e) => e.type == MovementType.expenseCash).toList()
        : todayItems
              .where((e) => e.type == MovementType.expenseCredit)
              .toList();

    final total = items.fold<double>(0, (sum, e) => sum + e.amount);

    return Scaffold(
      backgroundColor: CdbColors.pageOf(context),
      appBar: AppBar(
        backgroundColor: CdbColors.violetDark,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _accent().withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_icon(), color: _accent(), size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _title(text),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  Text(
                    _subtitle(text),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: CdbColors.white.withValues(alpha: 0.76),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(_cdbPagePadding(context)),
        child: Container(
          decoration: BoxDecoration(
            color: CdbColors.panelOf(context),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: CdbColors.lineOf(context)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 22,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(
                        color: CdbColors.textMutedOf(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          _fmtMoney(total),
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                            color: _accent(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _accent().withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'MXN',
                            style: TextStyle(
                              color: _accent(),
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: CdbColors.lineOf(context)),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Text(
                          text.english
                              ? 'No records yet.'
                              : 'Aún no hay registros.',
                          style: TextStyle(
                            color: CdbColors.textMutedOf(context),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(14),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final it = items[i];

                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () async {
                              if (!it.isEditable) {
                                _showCdbNotice(
                                  context,
                                  text.english
                                      ? 'Credit expenses must be adjusted from Payables.'
                                      : 'Los gastos a credito deben ajustarse desde Cuentas por pagar.',
                                  type: AppNoticeType.warning,
                                );
                                return;
                              }

                              final appStore = context.read<AppStore>();
                              final updated =
                                  await showModalBottomSheet<ExpenseDetailItem>(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (_) => _EditExpenseItemSheet(
                                      accent: _accent(),
                                      movementId: it.id,
                                      item: ExpenseDetailItem(
                                        titulo: it.concept,
                                        subtitle: it.person,
                                        monto: it.amount,
                                        fecha: it.date,
                                      ),
                                    ),
                                  );

                              if (updated != null) {
                                appStore.updateMovement(
                                  movementId: it.id,
                                  concept: updated.titulo,
                                  person: updated.subtitle,
                                  amount: updated.monto,
                                  date: updated.fecha,
                                );
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: CdbColors.fieldOf(context),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: CdbColors.lineOf(context),
                                ),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: _accent().withValues(
                                      alpha: 0.12,
                                    ),
                                    child: Icon(
                                      _icon(),
                                      color: _accent(),
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          it.concept,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          it.person,
                                          style: TextStyle(
                                            color: CdbColors.textMutedOf(
                                              context,
                                            ),
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          _fmtDate(it.date),
                                          style: TextStyle(
                                            color: CdbColors.textMutedOf(
                                              context,
                                            ),
                                            fontWeight: FontWeight.w700,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    _fmtMoney(it.amount),
                                    style: TextStyle(
                                      color: _accent(),
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditExpenseItemSheet extends StatefulWidget {
  final Color accent;
  final String movementId;
  final ExpenseDetailItem item;

  const _EditExpenseItemSheet({
    required this.accent,
    required this.movementId,
    required this.item,
  });

  @override
  State<_EditExpenseItemSheet> createState() => _EditExpenseItemSheetState();
}

class _EditExpenseItemSheetState extends State<_EditExpenseItemSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _subtitleCtrl;
  late final TextEditingController _amountCtrl;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.item.titulo);
    _subtitleCtrl = TextEditingController(text: widget.item.subtitle);
    _amountCtrl = TextEditingController(text: cdbMoneyInput(widget.item.monto));
    _date = widget.item.fecha;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subtitleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  double _parseAmount(String s) {
    final cleaned = s.replaceAll(',', '').replaceAll('\$', '').trim();
    return double.tryParse(cleaned) ?? 0;
  }

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final hh = d.hour.toString().padLeft(2, '0');
    final mi = d.minute.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year} · $hh:$mi';
  }

  InputDecoration _dec(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Theme.of(context).dividerColor),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Theme.of(context).dividerColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: CdbColors.brand),
    ),
  );

  Future<void> _delete() async {
    final text = AppText.read(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(text.english ? 'Delete expense' : 'Eliminar gasto'),
          content: Text(
            text.english
                ? 'Are you sure you want to delete this record?'
                : '¿Seguro que quieres eliminar este registro?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(text.english ? 'Cancel' : 'Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(text.english ? 'Delete' : 'Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    context.read<AppStore>().deleteMovement(widget.movementId);

    Navigator.pop(context);

    _showCdbNotice(
      context,
      text.english ? 'Expense deleted.' : 'Gasto eliminado.',
      type: AppNoticeType.success,
    );
  }

  void _save() {
    final text = AppText.read(context);
    final title = _titleCtrl.text.trim();
    final sub = _subtitleCtrl.text.trim();
    final amount = _parseAmount(_amountCtrl.text);

    if (title.isEmpty) {
      _showCdbNotice(
        context,
        text.english ? 'Title is required.' : 'El titulo es obligatorio.',
      );
      return;
    }
    if (sub.isEmpty) {
      _showCdbNotice(
        context,
        text.english ? 'Person is required.' : 'La persona es obligatoria.',
      );
      return;
    }
    if (amount <= 0) {
      _showCdbNotice(
        context,
        text.english
            ? 'Amount must be greater than 0.'
            : 'El monto debe ser mayor a 0.',
      );
      return;
    }

    context.read<AppStore>().updateMovement(
      movementId: widget.movementId,
      concept: title,
      person: sub,
      amount: amount,
      date: _date,
    );

    Navigator.pop(context);

    _showCdbNotice(
      context,
      text.english ? 'Expense updated.' : 'Gasto actualizado.',
      type: AppNoticeType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    final text = AppText.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
      ),
      child: Material(
        color: CdbColors.panelOf(context),
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: widget.accent.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.edit, color: widget.accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      text.english ? 'Edit expense' : 'Editar gasto',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _titleCtrl,
                decoration: _dec(text.english ? 'Title' : 'Título'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _subtitleCtrl,
                decoration: _dec(
                  text.english ? 'Person / detail' : 'Persona / detalle',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                decoration: _dec(text.amount),
              ),
              const SizedBox(height: 10),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    initialDate: _date,
                  );
                  if (picked == null) return;

                  final t = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(
                      hour: _date.hour,
                      minute: _date.minute,
                    ),
                  );

                  setState(() {
                    _date = DateTime(
                      picked.year,
                      picked.month,
                      picked.day,
                      t?.hour ?? _date.hour,
                      t?.minute ?? _date.minute,
                    );
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: CdbColors.fieldOf(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: CdbColors.lineOf(context)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_month,
                        size: 18,
                        color: CdbColors.textMutedOf(context),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${text.date}: ${_fmtDate(_date)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: CdbColors.textStrongOf(context),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: CdbColors.textMutedOf(context),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _ActionBtn(
                color: widget.accent,
                icon: Icons.save,
                label: text.english ? 'Save changes' : 'Guardar cambios',
                onTap: _save,
              ),
              const SizedBox(height: 10),
              _GhostBtn(
                icon: Icons.delete_outline,
                label: text.english ? 'Delete record' : 'Eliminar registro',
                onTap: _delete,
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}
