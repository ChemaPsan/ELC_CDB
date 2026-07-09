part of 'dashboard_screen.dart';

class _SalesScreen extends StatelessWidget {
  final DateTime selectedMonth;

  const _SalesScreen({required this.selectedMonth});

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);

    return Scaffold(
      backgroundColor: CdbColors.pageOf(context),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: CdbColors.brand.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.point_of_sale,
                color: CdbColors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text.sales,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: CdbColors.appBackgroundGradientOf(context),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.all(_cdbPagePadding(context)),
            child: Container(
              padding: EdgeInsets.all(_cdbPanelPadding(context)),
              decoration: BoxDecoration(
                gradient: CdbColors.panelGradientOf(context),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: CdbColors.lineOf(context)),
                boxShadow: [
                  BoxShadow(
                    color: CdbColors.black.withValues(alpha: 0.08),
                    blurRadius: 22,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: _SalesTab(selectedMonth: selectedMonth),
            ),
          ),
        ),
      ),
    );
  }
}

class _SalesTab extends StatelessWidget {
  final DateTime selectedMonth;

  const _SalesTab({required this.selectedMonth});

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final text = AppText.of(context);
    final sales = store.salesItemsForMonth(selectedMonth);
    final totalSales = store.totalSalesForMonth(selectedMonth);
    final cashSales = store.cashSalesForMonth(selectedMonth);
    final creditSales = store.creditSalesForMonth(selectedMonth);
    final canRegisterSales = _canUseFeature(context, AppFeature.sales);

    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: CdbColors.panelOf(context),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: CdbColors.brand.withValues(alpha: 0.14)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.045),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: CdbColors.brand.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.point_of_sale,
                      color: CdbColors.brand,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          text.sales,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: CdbColors.textStrongOf(context),
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          text.salesHint,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: CdbColors.textMutedOf(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _ActionBtn(
                color: CdbColors.brand,
                icon: Icons.add,
                label: text.registerSale,
                isPlus: !canRegisterSales,
                onTap: () => _guardPlusFeature(
                  context,
                  AppFeature.sales,
                  () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => const _SalesSheet(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ResumenCard(
          titulo: text.salesThisMonth,
          monto: cdbFormatMoney(totalSales),
          color: CdbColors.brand,
          icon: Icons.sell_outlined,
          subtitle: text.salesDetailReport,
        ),
        const SizedBox(height: 12),
        _cdbResponsiveActions(
          children: [
            ResumenCard(
              titulo: text.cashSales,
              monto: cdbFormatMoney(cashSales),
              color: CdbColors.income,
              icon: Icons.payments_outlined,
            ),
            ResumenCard(
              titulo: text.creditSales,
              monto: cdbFormatMoney(creditSales),
              color: CdbColors.warning,
              icon: Icons.credit_score,
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (sales.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CdbColors.fieldOf(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: CdbColors.lineOf(context)),
            ),
            child: Text(
              text.noSalesMonth,
              style: TextStyle(
                color: CdbColors.textMutedOf(context),
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        else
          ...sales.map((sale) {
            final isCredit = sale.type == MovementType.saleCredit;
            final color = isCredit ? CdbColors.warning : CdbColors.income;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LineItem(
                label: sale.concept,
                value: cdbFormatMoney(sale.amount),
                valueColor: color,
                icon: isCredit ? Icons.credit_score : Icons.point_of_sale,
                subtitle:
                    '${isCredit ? text.addedToReceivable : text.addedToIncome} · ${sale.person} · ${_fmtDate(sale.date)}',
              ),
            );
          }),
      ],
    );
  }
}

class _SalesSheet extends StatefulWidget {
  const _SalesSheet();

  @override
  State<_SalesSheet> createState() => _SalesSheetState();
}

class _SalesSheetState extends State<_SalesSheet> {
  final _amountCtrl = TextEditingController();
  final _conceptCtrl = TextEditingController();
  final _customerCtrl = TextEditingController();
  final _installmentsCtrl = TextEditingController(text: '1');

  late DateTime _date;
  late DateTime _nextDueDate;
  bool _isCredit = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _date = DateTime(now.year, now.month, now.day);
    _nextDueDate = _date.add(const Duration(days: 30));
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _conceptCtrl.dispose();
    _customerCtrl.dispose();
    _installmentsCtrl.dispose();
    super.dispose();
  }

  double _parseAmount(String value) {
    return double.tryParse(value.replaceAll(',', '.').trim()) ?? 0;
  }

  int _parseInstallments(String value) {
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed <= 0) return 1;
    return parsed;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDate: _date,
    );
    if (picked == null) return;
    setState(() {
      _date = DateTime(picked.year, picked.month, picked.day);
      if (_nextDueDate.isBefore(_date)) {
        _nextDueDate = _date.add(const Duration(days: 30));
      }
    });
  }

  Future<void> _pickNextDueDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: _date,
      lastDate: DateTime(2100),
      initialDate: _nextDueDate.isBefore(_date) ? _date : _nextDueDate,
    );
    if (picked == null) return;
    setState(() {
      _nextDueDate = DateTime(picked.year, picked.month, picked.day);
    });
  }

  Future<void> _save() async {
    final text = AppText.read(context);
    final amount = _parseAmount(_amountCtrl.text);
    final concept = _conceptCtrl.text.trim();
    final customer = _customerCtrl.text.trim();

    if (amount <= 0) {
      _showCdbNotice(context, text.validAmountRequired);
      return;
    }

    if (_isCredit && customer.isEmpty) {
      _showCdbNotice(context, text.customerRequired);
      return;
    }

    await context.read<AppStore>().registerSale(
      isCredit: _isCredit,
      amount: amount,
      concept: concept.isEmpty ? text.saleDefaultConcept : concept,
      customer: customer,
      date: _date,
      nextDueDate: _isCredit ? _nextDueDate : null,
      installments: _parseInstallments(_installmentsCtrl.text),
    );

    if (!mounted) return;
    _showCdbNotice(context, text.saleSaved, type: AppNoticeType.success);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    final sheetPadding = _cdbPagePadding(context);

    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: CdbColors.panelOf(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(
          sheetPadding,
          12,
          sheetPadding,
          sheetPadding + bottomPadding,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: _cdbSheetMaxHeight(context)),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: CdbColors.lineOf(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: CdbColors.brandGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.point_of_sale,
                        color: CdbColors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        text.registerSale,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: CdbColors.textStrongOf(context),
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  text.saleType,
                  style: TextStyle(
                    color: CdbColors.textStrongOf(context),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                _cdbResponsiveActions(
                  children: [
                    _SaleTypeButton(
                      selected: !_isCredit,
                      color: CdbColors.income,
                      icon: Icons.payments_outlined,
                      label: text.cashSale,
                      onTap: () => setState(() => _isCredit = false),
                    ),
                    _SaleTypeButton(
                      selected: _isCredit,
                      color: CdbColors.warning,
                      icon: Icons.credit_score,
                      label: text.creditSale,
                      onTap: () => setState(() => _isCredit = true),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _Field(
                  label: text.amount,
                  controller: _amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                const SizedBox(height: 12),
                _Field(
                  label: text.saleDetailOptional,
                  controller: _conceptCtrl,
                ),
                const SizedBox(height: 12),
                _Field(
                  label: _isCredit ? text.customer : text.customerOptional,
                  controller: _customerCtrl,
                ),
                const SizedBox(height: 12),
                _DatePickerRow(label: text.date, date: _date, onTap: _pickDate),
                if (_isCredit) ...[
                  const SizedBox(height: 12),
                  _DatePickerRow(
                    label: text.nextCollectionDate,
                    date: _nextDueDate,
                    onTap: _pickNextDueDate,
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    label: text.installments,
                    controller: _installmentsCtrl,
                    keyboardType: TextInputType.number,
                    helper: text.totalInstallmentsHint,
                  ),
                ],
                const SizedBox(height: 18),
                _PrimaryButton(
                  accent: CdbColors.brand,
                  label: text.saveSale,
                  icon: Icons.check,
                  onTap: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SaleTypeButton extends StatelessWidget {
  final bool selected;
  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SaleTypeButton({
    required this.selected,
    required this.color,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color : CdbColors.fieldOf(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? color.withValues(alpha: 0.20)
                : CdbColors.lineOf(context),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? CdbColors.white : color, size: 18),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected
                      ? CdbColors.white
                      : CdbColors.textStrongOf(context),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
