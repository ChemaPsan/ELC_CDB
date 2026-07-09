part of 'dashboard_screen.dart';

class MonthlyIncomeEntry {
  final IncomeDetailType
  source; // ingresosDia / otrosIngresos (o ventasRegistradas/cobrosRecibidos si aún no migras)
  IncomeDetailItem item;

  MonthlyIncomeEntry({required this.source, required this.item});
}

class MonthlyIncomeScreen extends StatelessWidget {
  final DateTime month;

  const MonthlyIncomeScreen({super.key, required this.month});

  Color get _accent => const Color(0xFF16A34A);

  String _fmtMoney(double value) => cdbFormatMoney(value);

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final hh = d.hour.toString().padLeft(2, '0');
    final mi = d.minute.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year} · $hh:$mi';
  }

  String _monthLabel(DateTime d, AppText text) {
    final months = text.english
        ? const [
            'Jan',
            'Feb',
            'Mar',
            'Apr',
            'May',
            'Jun',
            'Jul',
            'Aug',
            'Sep',
            'Oct',
            'Nov',
            'Dec',
          ]
        : const [
            'Ene',
            'Feb',
            'Mar',
            'Abr',
            'May',
            'Jun',
            'Jul',
            'Ago',
            'Sep',
            'Oct',
            'Nov',
            'Dic',
          ];
    return '${months[d.month - 1]} ${d.year}';
  }

  IconData _entryIcon(MovementType type) {
    if (type == MovementType.saleCash) return Icons.point_of_sale;
    if (type == MovementType.incomeDaily) return Icons.storefront;
    return Icons.payments;
  }

  String _entryTag(MovementType type, AppText text) {
    if (type == MovementType.saleCash) return text.cashSale;
    if (type == MovementType.incomeDaily) return text.income;
    return text.otherIncome;
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final text = AppText.of(context);
    final entries = store.incomeItemsForMonth(month);
    final total = entries.fold<double>(0, (sum, e) => sum + e.amount);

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
                color: _accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.bar_chart, color: _accent, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text.totalIncome,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  Text(
                    text.english
                        ? 'Month movements · ${_monthLabel(month, text)}'
                        : 'Movimientos del mes · ${_monthLabel(month, text)}',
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
                            color: _accent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _accent.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'MXN',
                            style: TextStyle(
                              color: _accent,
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
                child: entries.isEmpty
                    ? Center(
                        child: Text(
                          text.english
                              ? 'No records this month yet.'
                              : 'Aún no hay registros este mes.',
                          style: TextStyle(
                            color: CdbColors.textMutedOf(context),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(14),
                        itemCount: entries.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final it = entries[i];
                          final isEditable =
                              it.type == MovementType.saleCash ||
                              it.type == MovementType.incomeDaily ||
                              it.type == MovementType.incomeOther;

                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: isEditable
                                ? () async {
                                    await showModalBottomSheet<
                                      IncomeDetailItem
                                    >(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (_) => _EditIncomeItemSheet(
                                        accent: _accent,
                                        movementId: it.id,
                                        item: IncomeDetailItem(
                                          titulo: it.concept,
                                          subtitle: it.person,
                                          monto: it.amount,
                                          fecha: it.date,
                                        ),
                                      ),
                                    );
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
                                    backgroundColor: _accent.withValues(
                                      alpha: 0.12,
                                    ),
                                    child: Icon(
                                      _entryIcon(it.type),
                                      color: _accent,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                it.concept,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 14,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 5,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: CdbColors.panelOf(
                                                  context,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                                border: Border.all(
                                                  color: CdbColors.lineOf(
                                                    context,
                                                  ),
                                                ),
                                              ),
                                              child: Text(
                                                _entryTag(it.type, text),
                                                style: TextStyle(
                                                  color: CdbColors.textMutedOf(
                                                    context,
                                                  ),
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ),
                                          ],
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
                                        if (it.type ==
                                                MovementType.expenseCredit &&
                                            it.relatedId != null &&
                                            it.relatedId!.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Builder(
                                            builder: (_) {
                                              final matches = store.payables
                                                  .where(
                                                    (d) => d.id == it.relatedId,
                                                  );
                                              if (matches.isEmpty)
                                                return const SizedBox.shrink();

                                              final debt = matches.first;

                                              return Text(
                                                '${text.installments}: ${debt.paidInstallments}/${debt.totalInstallments}',
                                                style: TextStyle(
                                                  color: CdbColors.textMutedOf(
                                                    context,
                                                  ),
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 11.5,
                                                ),
                                              );
                                            },
                                          ),
                                        ],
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
                                      color: _accent,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.chevron_right,
                                    color: CdbColors.textMutedOf(context),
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

class MonthlyExpenseEntry {
  final ExpenseDetailType source;
  ExpenseDetailItem item;

  MonthlyExpenseEntry({required this.source, required this.item});
}

class MonthlyExpenseScreen extends StatelessWidget {
  final DateTime month;

  const MonthlyExpenseScreen({super.key, required this.month});

  Color get _accent => const Color(0xFFFF5A5A);

  String _fmtMoney(double value) => cdbFormatMoney(value);

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final hh = d.hour.toString().padLeft(2, '0');
    final mi = d.minute.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year} · $hh:$mi';
  }

  String _monthLabel(DateTime d, AppText text) {
    final months = text.english
        ? const [
            'Jan',
            'Feb',
            'Mar',
            'Apr',
            'May',
            'Jun',
            'Jul',
            'Aug',
            'Sep',
            'Oct',
            'Nov',
            'Dec',
          ]
        : const [
            'Ene',
            'Feb',
            'Mar',
            'Abr',
            'May',
            'Jun',
            'Jul',
            'Ago',
            'Sep',
            'Oct',
            'Nov',
            'Dic',
          ];
    return '${months[d.month - 1]} ${d.year}';
  }

  IconData _entryIcon(MovementType type) {
    if (type == MovementType.expenseCash) return Icons.receipt_long;
    return Icons.credit_card;
  }

  String _entryTag(MovementType type, AppText text) {
    if (type == MovementType.expenseCash) {
      return text.english ? 'Cash' : 'Contado';
    }
    return text.english ? 'Credit' : 'Crédito';
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final text = AppText.of(context);
    final entries = store.expenseItemsForMonth(month);
    final total = entries.fold<double>(0, (sum, e) => sum + e.amount);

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
                color: _accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.trending_down, color: _accent, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text.totalExpenses,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  Text(
                    text.english
                        ? 'Month movements · ${_monthLabel(month, text)}'
                        : 'Movimientos del mes · ${_monthLabel(month, text)}',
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
                            color: _accent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _accent.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'MXN',
                            style: TextStyle(
                              color: _accent,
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
                child: entries.isEmpty
                    ? Center(
                        child: Text(
                          text.english
                              ? 'No records this month yet.'
                              : 'Aún no hay registros este mes.',
                          style: TextStyle(
                            color: CdbColors.textMutedOf(context),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(14),
                        itemCount: entries.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final it = entries[i];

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

                              await showModalBottomSheet<ExpenseDetailItem>(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => _EditExpenseItemSheet(
                                  accent: _accent,
                                  movementId: it.id,
                                  item: ExpenseDetailItem(
                                    titulo: it.concept,
                                    subtitle: it.person,
                                    monto: it.amount,
                                    fecha: it.date,
                                  ),
                                ),
                              );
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
                                    backgroundColor: _accent.withValues(
                                      alpha: 0.12,
                                    ),
                                    child: Icon(
                                      _entryIcon(it.type),
                                      color: _accent,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                it.concept,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 5,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: CdbColors.panelOf(
                                                  context,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                                border: Border.all(
                                                  color: CdbColors.lineOf(
                                                    context,
                                                  ),
                                                ),
                                              ),
                                              child: Text(
                                                _entryTag(it.type, text),
                                                style: TextStyle(
                                                  color: CdbColors.textMutedOf(
                                                    context,
                                                  ),
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ),
                                          ],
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
                                      color: _accent,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.chevron_right,
                                    color: CdbColors.textMutedOf(context),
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
