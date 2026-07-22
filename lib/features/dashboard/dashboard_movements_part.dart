part of 'dashboard_screen.dart';

/// ------------------------------
/// Bottom Sheet: Registrar movimiento
/// ------------------------------
enum RegisterMovementType { income, expense, receivable }

enum IncomeRegisterType { ingresosDia, otrosIngresos }

enum ExpenseRegisterType { gastoContado, gastoCredito }

class _AddMovementSheet extends StatefulWidget {
  final RegisterMovementType? initialType;
  final DateTime? initialDate;

  const _AddMovementSheet({this.initialType, this.initialDate});

  @override
  State<_AddMovementSheet> createState() => _AddMovementSheetState();
}

class _AddMovementSheetState extends State<_AddMovementSheet> {
  RegisterMovementType _type = RegisterMovementType.income;
  IncomeRegisterType _incomeType = IncomeRegisterType.ingresosDia;
  ExpenseRegisterType _expenseType = ExpenseRegisterType.gastoContado;

  final _amountCtrl = TextEditingController();
  final _conceptCtrl = TextEditingController();
  final _personCtrl = TextEditingController();
  final _debtorCtrl = TextEditingController();
  final _installmentsCtrl = TextEditingController(text: '1');
  List<ScheduledPaymentRecord>? _customPaymentPlan;

  DateTime _date = DateTime.now();
  DateTime _nextDueDate = DateTime.now().add(const Duration(days: 30));

  String? _selectedPayableId;
  String? _selectedReceivableId;

  @override
  void initState() {
    super.initState();

    final initialDate = widget.initialDate;
    if (initialDate != null) {
      _date = DateTime(initialDate.year, initialDate.month, initialDate.day);
      _nextDueDate = _date;
    }

    final initialType = widget.initialType;
    if (initialType != null) {
      _type =
          initialType == RegisterMovementType.receivable &&
              !_canUseFeature(context, AppFeature.receivables, listen: false)
          ? RegisterMovementType.income
          : initialType;
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _conceptCtrl.dispose();
    _personCtrl.dispose();
    _debtorCtrl.dispose();
    _installmentsCtrl.dispose();
    super.dispose();
  }

  String _fmtMoney(double value) => cdbFormatMoney(value);

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  double _parseAmount(String s) {
    final cleaned = s.replaceAll(',', '').replaceAll('\$', '').trim();
    return double.tryParse(cleaned) ?? 0;
  }

  void _onChangeMovementType(RegisterMovementType next) {
    if (next == RegisterMovementType.receivable &&
        !_canUseFeature(context, AppFeature.receivables, listen: false)) {
      _showPlusUnlockSheet(context, AppFeature.receivables);
      return;
    }

    setState(() {
      _type = next;
      _customPaymentPlan = null;

      if (_type != RegisterMovementType.expense ||
          _expenseType != ExpenseRegisterType.gastoCredito) {
        _selectedPayableId = null;
      }

      if (_type != RegisterMovementType.receivable) {
        _selectedReceivableId = null;
      }
    });
  }

  String _sheetTitle(AppText text) {
    if (_type == RegisterMovementType.income) return text.addIncome;
    if (_type == RegisterMovementType.expense) return text.addExpense;
    return text.addReceivable;
  }

  String _saveLabel(AppText text) {
    if (_type == RegisterMovementType.income) return text.saveIncome;
    if (_type == RegisterMovementType.expense) return text.saveExpense;
    return text.saveReceivable;
  }

  String _whoLabel(AppText text) {
    if (_type == RegisterMovementType.income) {
      return _incomeType == IncomeRegisterType.ingresosDia
          ? text.sourceClient
          : text.whoPaidSource;
    }

    if (_type == RegisterMovementType.expense) {
      return _expenseType == ExpenseRegisterType.gastoContado
          ? text.providerDestination
          : text.creditorProvider;
    }

    return text.debtor;
  }

  String _conceptHint(AppText text) {
    if (_type == RegisterMovementType.income) {
      return _incomeType == IncomeRegisterType.ingresosDia
          ? (text.english
                ? 'Income concept or detail'
                : 'Concepto o detalle del ingreso')
          : (text.english ? 'Other income detail' : 'Detalle del otro ingreso');
    }

    if (_type == RegisterMovementType.expense) {
      return _expenseType == ExpenseRegisterType.gastoContado
          ? (text.english
                ? 'Expense concept or detail'
                : 'Concepto o detalle del gasto')
          : (text.english
                ? 'Credit expense concept'
                : 'Concepto del gasto a crédito');
    }

    return text.english
        ? 'Receivable detail'
        : 'Detalle de la cuenta por cobrar';
  }

  bool get _requiresPayableAccount =>
      _type == RegisterMovementType.expense &&
      _expenseType == ExpenseRegisterType.gastoCredito;

  Future<void> _openPaymentPlanBuilder() async {
    final text = AppText.read(context);
    final amount = _parseAmount(_amountCtrl.text);
    final installments = int.tryParse(_installmentsCtrl.text.trim()) ?? 0;

    if (amount <= 0 || installments <= 0) {
      _showCdbNotice(
        context,
        text.english
            ? 'Enter amount and installments before customizing.'
            : 'Ingresa monto y parcialidades antes de personalizar.',
      );
      return;
    }

    final plan = await showModalBottomSheet<List<ScheduledPaymentRecord>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PaymentPlanSheet(
        totalAmount: amount,
        installments: installments,
        firstDueDate: _nextDueDate,
        initialPlan: _customPaymentPlan,
        fmtMoney: _fmtMoney,
        fmtDate: _fmtDate,
      ),
    );

    if (plan == null) return;

    setState(() {
      _customPaymentPlan = plan;
      _installmentsCtrl.text = plan.length.toString();
      if (plan.isNotEmpty) {
        _nextDueDate = plan.first.dueDate;
      }
    });
  }

  Future<void> _save() async {
    final text = AppText.read(context);
    final store = context.read<AppStore>();
    final amount = _parseAmount(_amountCtrl.text);
    final concept = _conceptCtrl.text.trim();
    final person = _personCtrl.text.trim();
    final debtor = _debtorCtrl.text.trim();
    final installments =
        _customPaymentPlan?.length ??
        int.tryParse(_installmentsCtrl.text.trim()) ??
        0;

    if (amount <= 0) {
      _showCdbNotice(context, text.validAmountRequired);
      return;
    }

    if (concept.isEmpty) {
      _showCdbNotice(context, text.movementConceptRequired);
      return;
    }

    if (_type == RegisterMovementType.receivable) {
      final effectiveDebtor =
          (_selectedReceivableId != null && _selectedReceivableId!.isNotEmpty)
          ? store.receivables
                .firstWhere((d) => d.id == _selectedReceivableId)
                .person
          : debtor;

      if (effectiveDebtor.isEmpty) {
        _showCdbNotice(context, text.debtorRequired);
        return;
      }

      if (installments <= 0) {
        _showCdbNotice(context, text.installmentsRequired);
        return;
      }

      await store.createReceivable(
        amount: amount,
        concept: concept,
        debtor: effectiveDebtor,
        date: _date,
        nextDueDate: _nextDueDate,
        installments: installments,
        receivableDebtId: _selectedReceivableId,
        paymentPlan: _customPaymentPlan,
      );

      if (!mounted) return;
      Navigator.pop(context);
      return;
    }

    final needsPerson =
        _type == RegisterMovementType.expense &&
        _expenseType == ExpenseRegisterType.gastoCredito &&
        (_selectedPayableId == null || _selectedPayableId!.isEmpty);

    if (needsPerson && person.isEmpty) {
      _showCdbNotice(context, text.enterField(_whoLabel(text)));
      return;
    }

    if (_type == RegisterMovementType.income) {
      final effectivePerson = person.isEmpty ? concept : person;
      await store.registerIncome(
        isDaily: _incomeType == IncomeRegisterType.ingresosDia,
        amount: amount,
        concept: concept,
        person: effectivePerson,
        date: _date,
      );

      if (!mounted) return;
      Navigator.pop(context);
      return;
    }

    if (_type == RegisterMovementType.expense) {
      if (_expenseType == ExpenseRegisterType.gastoCredito) {
        if (installments <= 0) {
          _showCdbNotice(context, text.installmentsRequired);
          return;
        }

        if (_selectedPayableId != null && _selectedPayableId!.isNotEmpty) {
          final selectedDebt = store.payables.firstWhere(
            (d) => d.id == _selectedPayableId,
          );

          await store.registerExpense(
            isCash: false,
            amount: amount,
            concept: concept,
            person: selectedDebt.person,
            date: _date,
            payableDebtId: _selectedPayableId,
            nextDueDate: _nextDueDate,
            installments: installments,
            paymentPlan: _customPaymentPlan,
          );
        } else {
          await store.createPayable(
            amount: amount,
            concept: concept,
            creditor: person,
            date: _date,
            nextDueDate: _nextDueDate,
            installments: installments,
            paymentPlan: _customPaymentPlan,
          );
        }

        if (!mounted) return;
        Navigator.pop(context);
        return;
      }

      final effectivePerson = person.isEmpty ? concept : person;
      await store.registerExpense(
        isCash: true,
        amount: amount,
        concept: concept,
        person: effectivePerson,
        date: _date,
      );

      if (!mounted) return;
      Navigator.pop(context);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    final sheetPadding = _cdbPagePadding(context);
    final accent = CdbColors.brand;
    final store = context.watch<AppStore>();
    final payableAccounts = store.payables;
    final receivableAccounts = store.receivables;
    final text = AppText.of(context);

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
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 46,
                  height: 5,
                  decoration: BoxDecoration(
                    color: CdbColors.textMutedOf(
                      context,
                    ).withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      text.addMovement,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: CdbColors.fieldOf(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: CdbColors.lineOf(context)),
                  ),
                  child: Column(
                    children: [
                      _cdbResponsiveActions(
                        breakpoint: 360,
                        spacing: 8,
                        children: [
                          _pill(
                            context: context,
                            label: text.income,
                            selected: _type == RegisterMovementType.income,
                            onTap: () => _onChangeMovementType(
                              RegisterMovementType.income,
                            ),
                          ),
                          _pill(
                            context: context,
                            label: text.expenses,
                            selected: _type == RegisterMovementType.expense,
                            onTap: () => _onChangeMovementType(
                              RegisterMovementType.expense,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _pill(
                              context: context,
                              label: text.receivable,
                              isPlus: true,
                              selected:
                                  _type == RegisterMovementType.receivable,
                              onTap: () => _onChangeMovementType(
                                RegisterMovementType.receivable,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _SectionCard(
                  title: _sheetTitle(text),
                  child: Column(
                    children: [
                      if (_type == RegisterMovementType.income) ...[
                        _Label(
                          text.english ? 'Income type' : 'Tipo de ingreso',
                        ),
                        const SizedBox(height: 6),
                        _cdbResponsiveActions(
                          breakpoint: 360,
                          spacing: 8,
                          children: [
                            _pill(
                              context: context,
                              label: text.dailyIncome,
                              selected:
                                  _incomeType == IncomeRegisterType.ingresosDia,
                              onTap: () {
                                setState(() {
                                  _incomeType = IncomeRegisterType.ingresosDia;
                                });
                              },
                            ),
                            _pill(
                              context: context,
                              label: text.otherIncome,
                              selected:
                                  _incomeType ==
                                  IncomeRegisterType.otrosIngresos,
                              onTap: () {
                                setState(() {
                                  _incomeType =
                                      IncomeRegisterType.otrosIngresos;
                                });
                              },
                            ),
                          ],
                        ),
                      ] else if (_type == RegisterMovementType.expense) ...[
                        _Label(text.english ? 'Expense type' : 'Tipo de gasto'),
                        const SizedBox(height: 6),
                        _cdbResponsiveActions(
                          breakpoint: 360,
                          spacing: 8,
                          children: [
                            _pill(
                              context: context,
                              label: text.cashExpense,
                              selected:
                                  _expenseType ==
                                  ExpenseRegisterType.gastoContado,
                              onTap: () {
                                setState(() {
                                  _expenseType =
                                      ExpenseRegisterType.gastoContado;
                                  _selectedPayableId = null;
                                });
                              },
                            ),
                            _pill(
                              context: context,
                              label: text.creditExpense,
                              selected:
                                  _expenseType ==
                                  ExpenseRegisterType.gastoCredito,
                              onTap: () {
                                setState(() {
                                  _expenseType =
                                      ExpenseRegisterType.gastoCredito;
                                });
                              },
                            ),
                          ],
                        ),
                      ] else ...[
                        _Label(
                          text.english
                              ? 'New receivable'
                              : 'Nueva cuenta por cobrar',
                        ),
                        const SizedBox(height: 6),
                        Text(
                          text.english
                              ? 'Register who owes you, how much, and when you expect to collect.'
                              : 'Registra quien te debe, cuanto y cuando esperas cobrar.',
                          style: TextStyle(
                            color: CdbColors.textMutedOf(context),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      TextField(
                        controller: _amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _fieldDecoration(
                          context: context,
                          label: text.amount,
                          hint: '0.00',
                          prefixText: '\$ ',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _conceptCtrl,
                        decoration: _fieldDecoration(
                          context: context,
                          label: text.concept,
                          hint: _conceptHint(text),
                        ),
                      ),
                      if (_type != RegisterMovementType.receivable &&
                          !(_type == RegisterMovementType.expense &&
                              _expenseType ==
                                  ExpenseRegisterType.gastoCredito &&
                              _selectedPayableId != null &&
                              _selectedPayableId!.isNotEmpty)) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _personCtrl,
                          decoration: _fieldDecoration(
                            context: context,
                            label: _whoLabel(text),
                            hint: _whoLabel(text),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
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

                          setState(() {
                            _date = DateTime(
                              picked.year,
                              picked.month,
                              picked.day,
                              _date.hour,
                              _date.minute,
                            );
                          });
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: CdbColors.fieldOf(context),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: CdbColors.lineOf(context),
                            ),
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
                            ],
                          ),
                        ),
                      ),
                      if (_type == RegisterMovementType.receivable) ...[
                        if (_selectedReceivableId == null ||
                            _selectedReceivableId!.isEmpty) ...[
                          const SizedBox(height: 12),
                          TextField(
                            controller: _debtorCtrl,
                            decoration: _fieldDecoration(
                              context: context,
                              label: text.debtor,
                              hint: text.english
                                  ? 'Name of who owes you'
                                  : 'Nombre de quien te debe',
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                              initialDate: _nextDueDate,
                            );
                            if (picked != null) {
                              setState(() {
                                _nextDueDate = picked;
                                _customPaymentPlan = null;
                              });
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: CdbColors.fieldOf(context),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: CdbColors.lineOf(context),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.event,
                                  size: 18,
                                  color: CdbColors.textMutedOf(context),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${text.english ? 'Next payment' : 'Próximo pago'}: ${_fmtDate(_nextDueDate)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: CdbColors.textStrongOf(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedReceivableId,
                          decoration: _fieldDecoration(
                            context: context,
                            label: text.english
                                ? 'Affect receivable account'
                                : 'Afectar cuenta por cobrar',
                            hint: text.english
                                ? 'Select an existing account (optional)'
                                : 'Selecciona una cuenta existente (opcional)',
                          ),
                          items: [
                            DropdownMenuItem<String>(
                              value: '',
                              child: Text(
                                text.english
                                    ? 'Create new receivable'
                                    : 'Crear nueva cuenta por cobrar',
                              ),
                            ),
                            ...receivableAccounts.map(
                              (e) => DropdownMenuItem<String>(
                                value: e.id,
                                child: Text(
                                  '${e.person} · ${_fmtMoney(e.pendingAmount)}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (v) {
                            setState(() {
                              _selectedReceivableId = (v == null || v.isEmpty)
                                  ? null
                                  : v;

                              if (_selectedReceivableId != null) {
                                _debtorCtrl.clear();
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _installmentsCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) =>
                              setState(() => _customPaymentPlan = null),
                          decoration: _fieldDecoration(
                            context: context,
                            label: text.totalInstallments,
                            hint: 'Ej. 4',
                          ),
                        ),
                        const SizedBox(height: 10),
                        _PlanButton(
                          label: _customPaymentPlan == null
                              ? text.customizePaymentPlan
                              : text.customPlan(_customPaymentPlan!.length),
                          onTap: _openPaymentPlanBuilder,
                        ),
                      ],
                      if (_requiresPayableAccount) ...[
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedPayableId,
                          decoration: _fieldDecoration(
                            context: context,
                            label: text.english
                                ? 'Affect payable account'
                                : 'Afectar cuenta por pagar',
                            hint: text.english
                                ? 'Select an existing account (optional)'
                                : 'Selecciona una cuenta existente (opcional)',
                          ),
                          items: [
                            DropdownMenuItem<String>(
                              value: '',
                              child: Text(
                                text.english
                                    ? 'Create new payable'
                                    : 'Crear nueva cuenta por pagar',
                              ),
                            ),
                            ...payableAccounts.map(
                              (e) => DropdownMenuItem<String>(
                                value: e.id,
                                child: Text(
                                  '${e.person} · ${e.concept} · ${_fmtMoney(e.pendingAmount)}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (v) {
                            setState(() {
                              _selectedPayableId = (v == null || v.isEmpty)
                                  ? null
                                  : v;
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                              initialDate: _nextDueDate,
                            );
                            if (picked != null) {
                              setState(() {
                                _nextDueDate = picked;
                                _customPaymentPlan = null;
                              });
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: CdbColors.fieldOf(context),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: CdbColors.lineOf(context),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.event,
                                  size: 18,
                                  color: CdbColors.textMutedOf(context),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${text.firstPayment}: ${_fmtDate(_nextDueDate)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: CdbColors.textStrongOf(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _installmentsCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) =>
                              setState(() => _customPaymentPlan = null),
                          decoration: _fieldDecoration(
                            context: context,
                            label: text.installmentsForRecord,
                            hint: 'Ej. 12',
                          ),
                        ),
                        const SizedBox(height: 10),
                        _PlanButton(
                          label: _customPaymentPlan == null
                              ? text.customizePaymentPlan
                              : text.customPlan(_customPaymentPlan!.length),
                          onTap: _openPaymentPlanBuilder,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _saveLabel(text),
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CdbColors.panelOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CdbColors.lineOf(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          color: CdbColors.textStrongOf(context),
        ),
      ),
    );
  }
}

InputDecoration _fieldDecoration({
  required BuildContext context,
  required String label,
  String? hint,
  String? prefixText,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixText: prefixText,
    filled: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: CdbColors.lineOf(context)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: CdbColors.lineOf(context)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: CdbColors.brand),
    ),
  );
}

Widget _pill({
  required BuildContext context,
  required String label,
  required bool selected,
  required VoidCallback onTap,
  bool isPlus = false,
}) {
  final selectedBackground = CdbColors.isDark(context)
      ? CdbColors.brand
      : CdbColors.violetDark;
  final selectedText = CdbColors.white;
  final unselectedText = CdbColors.isDark(context)
      ? CdbColors.darkTextMuted
      : CdbColors.brandIntense;

  return InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: selected ? selectedBackground : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected
              ? selectedBackground
              : CdbColors.lineOf(context).withValues(alpha: 0.65),
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: selectedBackground.withValues(alpha: 0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: [
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                  color: selected ? selectedText : unselectedText,
                ),
              ),
              if (isPlus) _plusBadge(context, compact: true),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PlanButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PlanButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        decoration: BoxDecoration(
          color: CdbColors.fieldOf(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: CdbColors.purpleBorder.withValues(alpha: 0.55),
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.edit_calendar, color: CdbColors.brand, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: CdbColors.brand,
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

class _PaymentPlanSheet extends StatefulWidget {
  final double totalAmount;
  final int installments;
  final DateTime firstDueDate;
  final List<ScheduledPaymentRecord>? initialPlan;
  final String Function(double) fmtMoney;
  final String Function(DateTime) fmtDate;

  const _PaymentPlanSheet({
    required this.totalAmount,
    required this.installments,
    required this.firstDueDate,
    required this.initialPlan,
    required this.fmtMoney,
    required this.fmtDate,
  });

  @override
  State<_PaymentPlanSheet> createState() => _PaymentPlanSheetState();
}

class _PaymentPlanSheetState extends State<_PaymentPlanSheet> {
  late final List<TextEditingController> _amountControllers;
  late final List<DateTime> _dates;

  @override
  void initState() {
    super.initState();

    final initialPlan = widget.initialPlan;
    if (initialPlan != null && initialPlan.isNotEmpty) {
      _amountControllers = initialPlan
          .map((p) => TextEditingController(text: cdbMoneyInput(p.amount)))
          .toList();
      _dates = initialPlan.map((p) => p.dueDate).toList();
      return;
    }

    final totalCents = (widget.totalAmount * 100).round();
    final baseCents = totalCents ~/ widget.installments;
    final remainderCents = totalCents - (baseCents * widget.installments);
    _amountControllers = List.generate(widget.installments, (index) {
      final isLast = index == widget.installments - 1;
      final amount = (baseCents + (isLast ? remainderCents : 0)) / 100;
      return TextEditingController(text: cdbMoneyInput(amount));
    });
    _dates = List.generate(widget.installments, (index) {
      return DateTime(
        widget.firstDueDate.year,
        widget.firstDueDate.month + index,
        widget.firstDueDate.day,
      );
    });
  }

  @override
  void dispose() {
    for (final controller in _amountControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  double _parseAmount(String value) {
    final cleaned = value.replaceAll(',', '').replaceAll('\$', '').trim();
    return double.tryParse(cleaned) ?? 0;
  }

  double get _currentTotal => _amountControllers.fold<double>(
    0,
    (total, controller) => total + _parseAmount(controller.text),
  );

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final totalDiff = (_currentTotal - widget.totalAmount).abs();

    return Padding(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
      ),
      child: Material(
        color: CdbColors.panelOf(context),
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: _cdbSheetMaxHeight(context)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.edit_calendar, color: CdbColors.brand),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        text.paymentPlan,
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
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${text.totalAmount}: ${widget.fmtMoney(widget.totalAmount)}',
                      style: TextStyle(
                        color: CdbColors.textMutedOf(context),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      text.planTotal(widget.fmtMoney(_currentTotal)),
                      style: TextStyle(
                        color: totalDiff <= 0.01
                            ? CdbColors.settled
                            : CdbColors.expense,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    itemCount: _amountControllers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final datePicker = InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2100),
                                initialDate: _dates[index],
                              );
                              if (picked != null) {
                                setState(() => _dates[index] = picked);
                              }
                            },
                            child: Container(
                              width: constraints.maxWidth < 360
                                  ? double.infinity
                                  : 118,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 15,
                              ),
                              decoration: BoxDecoration(
                                color: CdbColors.fieldOf(context),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: CdbColors.lineOf(context),
                                ),
                              ),
                              child: Text(
                                widget.fmtDate(_dates[index]),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          );
                          final amountField = TextField(
                            controller: _amountControllers[index],
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: text.installmentNumber(index + 1),
                              prefixText: '\$ ',
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          );

                          if (constraints.maxWidth < 360) {
                            return Column(
                              children: [
                                amountField,
                                const SizedBox(height: 8),
                                datePicker,
                              ],
                            );
                          }

                          return Row(
                            children: [
                              Expanded(child: amountField),
                              const SizedBox(width: 8),
                              datePicker,
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: totalDiff > 0.01
                        ? null
                        : () {
                            final now = DateTime.now().microsecondsSinceEpoch;
                            final plan = List.generate(
                              _amountControllers.length,
                              (index) => ScheduledPaymentRecord(
                                id: '${now}_$index',
                                amount: _parseAmount(
                                  _amountControllers[index].text,
                                ),
                                dueDate: _dates[index],
                              ),
                            );
                            Navigator.pop(context, plan);
                          },
                    icon: const Icon(Icons.check),
                    label: Text(text.useThisPlan),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CdbColors.brand,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey[300],
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum MovementDetailType { porCobrar, porPagar }

class PaymentItem {
  final String id;
  final double amount;
  final DateTime date;
  final String? note;
  final List<PaymentAllocationRecord> allocations;

  PaymentItem({
    required this.id,
    required this.amount,
    required this.date,
    this.note,
    List<PaymentAllocationRecord>? allocations,
  }) : allocations = allocations ?? const [];
}

class DebtItem {
  String persona;
  String concepto;

  /// Monto original de la cuenta por cobrar/pagar
  double montoTotal;

  /// Próxima fecha de pago (la que muestras como "Próx: ...")
  DateTime proximoPago;

  /// Parcialidades planeadas (Y)
  int parcialidadesTotales;

  /// Historial real de pagos aplicados
  final List<PaymentItem> pagos;

  DebtItem({
    required this.persona,
    required this.concepto,
    required this.montoTotal,
    required this.proximoPago,
    required this.parcialidadesTotales,
    List<PaymentItem>? pagos,
  }) : pagos = pagos ?? [];

  double get totalPagado => pagos.fold<double>(0, (sum, p) => sum + p.amount);

  double get saldoPendiente =>
      (montoTotal - totalPagado).clamp(0, double.infinity);

  int get parcialidadesPagadas => pagos.length;

  bool get liquidada => saldoPendiente <= 0.00001;
}

class MovementsDetailScreen extends StatefulWidget {
  final MovementDetailType type;
  const MovementsDetailScreen({super.key, required this.type});

  @override
  State<MovementsDetailScreen> createState() => _MovementsDetailScreenState();
}

class _MovementsDetailScreenState extends State<MovementsDetailScreen> {
  String _title(AppText text) => widget.type == MovementDetailType.porCobrar
      ? text.receivable
      : text.payable;

  String _subtitle(AppText text) => widget.type == MovementDetailType.porCobrar
      ? (text.english
            ? 'Who owes you and how much remains'
            : 'Quién te debe y cuánto falta')
      : (text.english
            ? 'Who you owe and how much remains'
            : 'A quién le debes y cuánto falta');

  Color _accent() => widget.type == MovementDetailType.porCobrar
      ? const Color(0xFF16A34A)
      : const Color(0xFFEF4444);

  IconData _icon() => widget.type == MovementDetailType.porCobrar
      ? Icons.trending_up
      : Icons.trending_down;

  List<DebtRecord> _itemsFromStore(BuildContext context) {
    final store = context.watch<AppStore>();

    if (widget.type == MovementDetailType.porCobrar) {
      return store.receivables;
    }

    return store.payables;
  }

  String _fmtMoney(double value) => cdbFormatMoney(value);

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _statusLabel(DebtRecord debt, AppText text) {
    if (debt.isSettled) return text.statusSettled;

    final today = DateTime.now();
    final dueDate = DateTime(
      debt.nextDueDate.year,
      debt.nextDueDate.month,
      debt.nextDueDate.day,
    );
    final currentDay = DateTime(today.year, today.month, today.day);

    if (_isSameDay(dueDate, currentDay)) return text.statusDueToday;
    if (dueDate.isBefore(currentDay)) return text.statusOverdue;
    return text.statusScheduled;
  }

  Color _statusColor(DebtRecord debt) {
    if (debt.isSettled) return CdbColors.settled;

    final today = DateTime.now();
    final dueDate = DateTime(
      debt.nextDueDate.year,
      debt.nextDueDate.month,
      debt.nextDueDate.day,
    );
    final currentDay = DateTime(today.year, today.month, today.day);

    if (_isSameDay(dueDate, currentDay)) return CdbColors.warning;
    if (dueDate.isBefore(currentDay)) return CdbColors.expense;
    return CdbColors.scheduled;
  }

  Widget _statusChip(DebtRecord debt, AppText text) {
    final color = _statusColor(debt);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Text(
        _statusLabel(debt, text),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w900,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _miniMetric(
    BuildContext context,
    String label,
    String value, {
    Color? color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: CdbColors.panelOf(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CdbColors.lineOf(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: CdbColors.textMutedOf(context),
              fontWeight: FontWeight.w700,
              fontSize: 10.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: color ?? CdbColors.textStrongOf(context),
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.type == MovementDetailType.porCobrar &&
        !_canUseFeature(context, AppFeature.receivables)) {
      return const _PlusLockedScaffold(feature: AppFeature.receivables);
    }

    final items = _itemsFromStore(context);
    final total = items.fold<double>(0, (sum, e) => sum + e.pendingAmount);
    final text = AppText.of(context);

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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _title(text),
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                Text(
                  _subtitle(text),
                  style: TextStyle(
                    fontSize: 12,
                    color: CdbColors.white.withValues(alpha: 0.76),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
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
                child: ListView.separated(
                  padding: const EdgeInsets.all(14),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final it = items[i];
                    final progreso =
                        '${it.paidInstallments}/${it.scheduledInstallments}';
                    final paidLabel =
                        widget.type == MovementDetailType.porCobrar
                        ? text.collected
                        : text.paid;

                    return InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => _DebtAccountDetailSheet(
                            debt: it,
                            accent: _accent(),
                            isReceivable:
                                widget.type == MovementDetailType.porCobrar,
                            fmtMoney: _fmtMoney,
                            fmtDate: _fmtDate,
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: CdbColors.fieldOf(context),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: CdbColors.lineOf(context)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: _accent().withValues(
                                alpha: 0.12,
                              ),
                              child: Text(
                                _initials(it.person),
                                style: TextStyle(
                                  color: _accent(),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          it.person,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 14,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      _statusChip(it, text),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    it.concept,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: CdbColors.textMutedOf(context),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _miniMetric(
                                        context,
                                        text.originalTotal,
                                        _fmtMoney(it.totalAmount),
                                      ),
                                      _miniMetric(
                                        context,
                                        paidLabel,
                                        _fmtMoney(it.paidAmount),
                                      ),
                                      _miniMetric(
                                        context,
                                        text.pending,
                                        _fmtMoney(it.pendingAmount),
                                        color: _accent(),
                                      ),
                                      _miniMetric(
                                        context,
                                        text.nextDueDate,
                                        _fmtDate(it.nextDueDate),
                                      ),
                                      _miniMetric(
                                        context,
                                        text.installments,
                                        progreso,
                                      ),
                                    ],
                                  ),
                                ],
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

class _DebtAccountDetailSheet extends StatelessWidget {
  final DebtRecord debt;
  final Color accent;
  final bool isReceivable;
  final String Function(double) fmtMoney;
  final String Function(DateTime) fmtDate;

  const _DebtAccountDetailSheet({
    required this.debt,
    required this.accent,
    required this.isReceivable,
    required this.fmtMoney,
    required this.fmtDate,
  });

  String _movementLabel(MovementType type, AppText text) {
    switch (type) {
      case MovementType.saleCredit:
        return text.creditSale;
      case MovementType.saleCash:
        return text.cashSale;
      case MovementType.receivableCreated:
        return text.english ? 'Charge' : 'Cargo';
      case MovementType.expenseCredit:
        return text.english ? 'Charge' : 'Cargo';
      case MovementType.debtPaymentReceived:
        return text.english ? 'Payment received' : 'Pago recibido';
      case MovementType.payablePaymentMade:
        return text.english ? 'Payment made' : 'Pago realizado';
      default:
        return text.english ? 'Movement' : 'Movimiento';
    }
  }

  bool _isPayment(MovementType type) {
    return type == MovementType.debtPaymentReceived ||
        type == MovementType.payablePaymentMade;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _statusLabel(DebtRecord debt, AppText text) {
    if (debt.isSettled) return text.statusSettled;

    final today = DateTime.now();
    final dueDate = DateTime(
      debt.nextDueDate.year,
      debt.nextDueDate.month,
      debt.nextDueDate.day,
    );
    final currentDay = DateTime(today.year, today.month, today.day);

    if (_isSameDay(dueDate, currentDay)) return text.statusDueToday;
    if (dueDate.isBefore(currentDay)) return text.statusOverdue;
    return text.statusScheduled;
  }

  Color _statusColor(DebtRecord debt) {
    if (debt.isSettled) return CdbColors.settled;

    final today = DateTime.now();
    final dueDate = DateTime(
      debt.nextDueDate.year,
      debt.nextDueDate.month,
      debt.nextDueDate.day,
    );
    final currentDay = DateTime(today.year, today.month, today.day);

    if (_isSameDay(dueDate, currentDay)) return CdbColors.warning;
    if (dueDate.isBefore(currentDay)) return CdbColors.expense;
    return CdbColors.scheduled;
  }

  Widget _statusChip(DebtRecord debt, AppText text) {
    final color = _statusColor(debt);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Text(
        _statusLabel(debt, text),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w900,
          fontSize: 11,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final store = context.watch<AppStore>();
    final movements = store.debtMovements(debt.id);

    return Padding(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
      ),
      child: Material(
        color: CdbColors.panelOf(context),
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: _cdbSheetMaxHeight(context)),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          isReceivable
                              ? Icons.trending_up
                              : Icons.trending_down,
                          color: accent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              debt.person,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 6),
                            _statusChip(debt, text),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _debtKpiRow(
                    context,
                    text.originalTotal,
                    fmtMoney(debt.totalAmount),
                  ),
                  _debtKpiRow(
                    context,
                    isReceivable ? text.collected : text.paid,
                    fmtMoney(debt.paidAmount),
                  ),
                  _debtKpiRow(
                    context,
                    text.pending,
                    fmtMoney(debt.pendingAmount),
                    valueColor: accent,
                  ),
                  _debtKpiRow(
                    context,
                    text.nextDueDate,
                    fmtDate(debt.nextDueDate),
                  ),
                  _debtKpiRow(context, text.status, _statusLabel(debt, text)),
                  _debtKpiRow(
                    context,
                    text.installments,
                    '${debt.paidInstallments}/${debt.scheduledInstallments}',
                  ),
                  _debtKpiRow(
                    context,
                    text.recordsLabel,
                    '${debt.charges.length}',
                  ),
                  const SizedBox(height: 14),
                  _cdbResponsiveActions(
                    children: [
                      _ActionBtn(
                        color: accent,
                        icon: Icons.payments,
                        label: isReceivable
                            ? text.applyCollection
                            : text.applyPayment,
                        onTap: () async {
                          final result =
                              await showModalBottomSheet<PaymentItem>(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => _ApplyPaymentAllocationSheet(
                                  accent: accent,
                                  maxAmount: debt.pendingAmount,
                                  debt: debt,
                                  isReceivable: isReceivable,
                                  fmtMoney: fmtMoney,
                                  fmtDate: fmtDate,
                                ),
                              );

                          if (result != null) {
                            if (!context.mounted) return;
                            context.read<AppStore>().applyDebtPayment(
                              debtId: debt.id,
                              amount: result.amount,
                              date: result.date,
                              note: result.note,
                              allocations: result.allocations,
                            );
                          }
                        },
                      ),
                      _GhostBtn(
                        icon: Icons.edit,
                        label: text.edit,
                        onTap: () async {
                          final edited =
                              await showModalBottomSheet<_DebtEditPayload>(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => _EditDebtSheet(
                                  accent: accent,
                                  payload: _DebtEditPayload.fromDebtRecord(
                                    debt,
                                  ),
                                ),
                              );

                          if (edited == null) return;
                          if (!context.mounted) return;

                          if (edited.montoTotal + 0.00001 < debt.paidAmount) {
                            _showCdbNotice(
                              context,
                              text.totalCannotBeLessThanPaid,
                            );
                            return;
                          }

                          context.read<AppStore>().updateDebt(
                            debtId: debt.id,
                            person: edited.persona,
                            concept: edited.concepto,
                            totalAmount: edited.montoTotal,
                            nextDueDate: edited.proximoPago,
                            totalInstallments: edited.parcialidadesTotales,
                            recalculatePaymentPlan:
                                edited.recalculatePaymentPlan,
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      text.accountMovements,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: CdbColors.textStrongOf(context),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (movements.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: CdbColors.fieldOf(context),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: CdbColors.lineOf(context)),
                      ),
                      child: Text(
                        text.noAccountMovements,
                        style: TextStyle(
                          color: CdbColors.textMutedOf(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: _cdbSheetMaxHeight(context, 0.46),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: movements.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final m = movements[i];
                          final isPayment = _isPayment(m.type);
                          final matchingCharges = m.debtChargeId == null
                              ? <DebtChargeRecord>[]
                              : debt.charges
                                    .where(
                                      (charge) => charge.id == m.debtChargeId,
                                    )
                                    .toList();
                          final charge = matchingCharges.isEmpty
                              ? null
                              : matchingCharges.first;

                          return InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: isPayment
                                ? null
                                : () async {
                                    final updated =
                                        await showModalBottomSheet<
                                          ExpenseDetailItem
                                        >(
                                          context: context,
                                          isScrollControlled: true,
                                          backgroundColor: Colors.transparent,
                                          builder: (_) => _EditExpenseItemSheet(
                                            accent: accent,
                                            movementId: m.id,
                                            item: ExpenseDetailItem(
                                              titulo: m.concept,
                                              subtitle: m.person,
                                              monto: m.amount,
                                              fecha: m.date,
                                            ),
                                          ),
                                        );

                                    if (updated != null) {
                                      context.read<AppStore>().updateMovement(
                                        movementId: m.id,
                                        concept: updated.titulo,
                                        person: updated.subtitle,
                                        amount: updated.monto,
                                        date: updated.fecha,
                                      );
                                    }
                                  },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: CdbColors.fieldOf(context),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: CdbColors.lineOf(context),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      isPayment
                                          ? Icons.payments
                                          : Icons.receipt_long,
                                      color: accent,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          m.concept,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _movementLabel(m.type, text),
                                          style: TextStyle(
                                            color: CdbColors.textMutedOf(
                                              context,
                                            ),
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          fmtDate(m.date),
                                          style: TextStyle(
                                            color: CdbColors.textMutedOf(
                                              context,
                                            ),
                                            fontWeight: FontWeight.w700,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                        if (charge != null) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            text.planFirstPayment(
                                              charge.paymentPlan.length,
                                              fmtDate(charge.firstDueDate),
                                            ),
                                            style: TextStyle(
                                              color: CdbColors.textMutedOf(
                                                context,
                                              ),
                                              fontWeight: FontWeight.w700,
                                              fontSize: 11.5,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            text.paidForRecord(
                                              fmtMoney(
                                                debt.paidAmountForCharge(
                                                  charge.id,
                                                ),
                                              ),
                                              fmtMoney(
                                                debt.pendingAmountForCharge(
                                                  charge.id,
                                                ),
                                              ),
                                            ),
                                            style: TextStyle(
                                              color: CdbColors.textMutedOf(
                                                context,
                                              ),
                                              fontWeight: FontWeight.w700,
                                              fontSize: 11.5,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    fmtMoney(m.amount),
                                    style: TextStyle(
                                      color: accent,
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
        ),
      ),
    );
  }

  Widget _debtKpiRow(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: CdbColors.textMutedOf(context),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: valueColor ?? CdbColors.textStrongOf(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _DebtDetailSheet extends StatelessWidget {
  final Color accent;
  final String Function(double) fmtMoney;
  final String Function(DateTime) fmtDate;

  final DebtItem item;
  final void Function(PaymentItem) onApplyPayment;
  final void Function(_DebtEditPayload) onEdit;

  const _DebtDetailSheet({
    required this.accent,
    required this.fmtMoney,
    required this.fmtDate,
    required this.item,
    required this.onApplyPayment,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final radius = BorderRadius.circular(22);

    return Padding(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
        top: 12,
      ),
      child: Material(
        color: CdbColors.panelOf(context),
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // header
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.receipt_long, color: accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.persona,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.concepto,
                          style: TextStyle(
                            color: CdbColors.textMutedOf(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              Divider(height: 1, color: CdbColors.lineOf(context)),
              const SizedBox(height: 12),

              _kv(context, text.originalAmount, fmtMoney(item.montoTotal)),
              _kv(context, text.paid, fmtMoney(item.totalPagado)),
              _kv(
                context,
                text.pending,
                fmtMoney(item.saldoPendiente),
                valueColor: accent,
              ),
              _kv(context, text.nextPayment, fmtDate(item.proximoPago)),
              _kv(
                context,
                text.installments,
                '${item.parcialidadesPagadas}/${item.parcialidadesTotales}',
              ),

              const SizedBox(height: 14),

              // acciones
              Row(
                children: [
                  Expanded(
                    child: _PrimaryButton(
                      accent: accent,
                      label: text.applyPayment,
                      icon: Icons.check_circle,
                      onTap: () async {
                        final p = await showModalBottomSheet<PaymentItem>(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => _ApplyPaymentSheet(
                            accent: accent,
                            maxAmount: item.saldoPendiente,
                            fmtMoney: fmtMoney,
                          ),
                        );

                        if (p != null) {
                          onApplyPayment(p);
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  _SecondaryButton(
                    label: text.edit,
                    icon: Icons.edit,
                    onTap: () async {
                      final edited =
                          await showModalBottomSheet<_DebtEditPayload>(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => _EditDebtSheet(
                              accent: accent,
                              payload: _DebtEditPayload.fromDebt(item),
                            ),
                          );

                      if (edited != null) {
                        // validación: montoTotal >= pagado
                        if (edited.montoTotal + 0.00001 < item.totalPagado) {
                          _showCdbNotice(
                            context,
                            text.totalCannotBeLessThanPaid,
                          );
                          return;
                        }
                        onEdit(edited);
                        Navigator.pop(context);
                      }
                    },
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // historial
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  text.paymentHistory,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: CdbColors.textStrongOf(context),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              if (item.pagos.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: CdbColors.fieldOf(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: CdbColors.lineOf(context)),
                  ),
                  child: Text(
                    text.noPaymentsRegistered,
                    style: TextStyle(
                      color: CdbColors.textMutedOf(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: _cdbSheetMaxHeight(context, 0.34),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: item.pagos.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final p = item.pagos[item.pagos.length - 1 - i];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: CdbColors.fieldOf(context),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: CdbColors.lineOf(context)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.payments,
                                color: accent,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    fmtMoney(p.amount),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    fmtDate(p.date),
                                    style: TextStyle(
                                      color: CdbColors.textMutedOf(context),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                  if (p.note != null &&
                                      p.note!.trim().isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      p.note!,
                                      style: TextStyle(
                                        color: CdbColors.textMutedOf(context),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(BuildContext context, String k, String v, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              k,
              style: TextStyle(
                color: CdbColors.textMutedOf(context),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            v,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: valueColor ?? CdbColors.textStrongOf(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplyPaymentSheet extends StatefulWidget {
  final Color accent;
  final double maxAmount;
  final String Function(double) fmtMoney;

  const _ApplyPaymentSheet({
    required this.accent,
    required this.maxAmount,
    required this.fmtMoney,
  });

  @override
  State<_ApplyPaymentSheet> createState() => _ApplyPaymentSheetState();
}

class _ApplyPaymentAllocationSheet extends StatefulWidget {
  final Color accent;
  final double maxAmount;
  final DebtRecord debt;
  final bool isReceivable;
  final String Function(double) fmtMoney;
  final String Function(DateTime) fmtDate;

  const _ApplyPaymentAllocationSheet({
    required this.accent,
    required this.maxAmount,
    required this.debt,
    required this.isReceivable,
    required this.fmtMoney,
    required this.fmtDate,
  });

  @override
  State<_ApplyPaymentAllocationSheet> createState() =>
      _ApplyPaymentAllocationSheetState();
}

class _ApplyPaymentAllocationSheetState
    extends State<_ApplyPaymentAllocationSheet> {
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  late final Map<String, TextEditingController> _allocationCtrls;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    _amountCtrl.text = cdbMoneyInput(widget.maxAmount);
    _allocationCtrls = {
      for (final charge in widget.debt.charges)
        charge.id: TextEditingController(),
    };
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _distributeAutomatically();
    });
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    for (final controller in _allocationCtrls.values) {
      controller.dispose();
    }
    super.dispose();
  }

  double _parseAmount(String s) {
    final cleaned = s.replaceAll(',', '').replaceAll('\$', '').trim();
    return double.tryParse(cleaned) ?? 0;
  }

  double get _allocationTotal => _allocationCtrls.values.fold<double>(
    0,
    (total, controller) => total + _parseAmount(controller.text),
  );

  void _distributeAutomatically() {
    var remaining = _parseAmount(_amountCtrl.text);

    for (final charge in widget.debt.charges) {
      final pending = widget.debt.pendingAmountForCharge(charge.id);
      final applied = remaining <= 0
          ? 0.0
          : remaining < pending
          ? remaining
          : pending;
      _allocationCtrls[charge.id]?.text = applied <= 0
          ? ''
          : cdbMoneyInput(applied);
      remaining -= applied;
    }

    setState(() {});
  }

  List<PaymentAllocationRecord> _allocations() {
    return widget.debt.charges
        .map(
          (charge) => PaymentAllocationRecord(
            chargeId: charge.id,
            amount: _parseAmount(_allocationCtrls[charge.id]?.text ?? ''),
          ),
        )
        .where((allocation) => allocation.amount > 0)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final amount = _parseAmount(_amountCtrl.text);
    final allocationTotal = _allocationTotal;
    final allocationDiff = (allocationTotal - amount).abs();

    return Padding(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
        top: 12,
      ),
      child: Material(
        color: CdbColors.panelOf(context),
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: _cdbSheetMaxHeight(context)),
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
                      child: Icon(Icons.check_circle, color: widget.accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.isReceivable
                            ? text.applyCollection
                            : text.applyPayment,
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
                _Field(
                  label: text.amount,
                  controller: _amountCtrl,
                  keyboardType: TextInputType.number,
                  helper: text.pendingAmount(widget.fmtMoney(widget.maxAmount)),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        text.assignToRecords,
                        style: TextStyle(
                          color: CdbColors.textStrongOf(context),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _distributeAutomatically,
                      icon: const Icon(Icons.auto_fix_high, size: 16),
                      label: const Text('Auto'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: widget.debt.charges.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final charge = widget.debt.charges[index];
                      final pending = widget.debt.pendingAmountForCharge(
                        charge.id,
                      );
                      final paid = widget.debt.paidAmountForCharge(charge.id);

                      return Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: CdbColors.fieldOf(context),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: CdbColors.lineOf(context)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    charge.concept,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    text.dueOn(
                                      widget.fmtDate(charge.firstDueDate),
                                    ),
                                    style: TextStyle(
                                      color: CdbColors.textMutedOf(context),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    text.paidPending(
                                      widget.fmtMoney(paid),
                                      widget.fmtMoney(pending),
                                    ),
                                    style: TextStyle(
                                      color: CdbColors.textMutedOf(context),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 96,
                              child: TextField(
                                controller: _allocationCtrls[charge.id],
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  prefixText: '\$ ',
                                  filled: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 10,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    text.assignedAmount(widget.fmtMoney(allocationTotal)),
                    style: TextStyle(
                      color: allocationDiff <= 0.01
                          ? CdbColors.settled
                          : CdbColors.expense,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _DatePickerRow(
                  label: text.date,
                  date: _date,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                      initialDate: _date,
                    );
                    if (picked != null) setState(() => _date = picked);
                  },
                ),
                const SizedBox(height: 10),
                _Field(
                  label: text.optionalNote,
                  controller: _noteCtrl,
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 14),
                _PrimaryButton(
                  accent: widget.accent,
                  label: widget.isReceivable
                      ? text.confirmCollection
                      : text.confirmPayment,
                  icon: Icons.done_all,
                  onTap: () {
                    final amount = _parseAmount(_amountCtrl.text);
                    final allocations = _allocations();
                    final allocationTotal = allocations.fold<double>(
                      0,
                      (total, allocation) => total + allocation.amount,
                    );

                    if (amount <= 0) {
                      _showCdbNotice(context, text.amountGreaterThanZero);
                      return;
                    }
                    if (amount - widget.maxAmount > 0.00001) {
                      _showCdbNotice(context, text.cannotPayMoreThanPending);
                      return;
                    }
                    if ((allocationTotal - amount).abs() > 0.01) {
                      _showCdbNotice(context, text.assignedMustMatchAmount);
                      return;
                    }
                    for (final allocation in allocations) {
                      final pending = widget.debt.pendingAmountForCharge(
                        allocation.chargeId,
                      );
                      if (allocation.amount - pending > 0.00001) {
                        _showCdbNotice(
                          context,
                          text.cannotAssignMoreThanPendingRecord,
                        );
                        return;
                      }
                    }

                    final p = PaymentItem(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      amount: amount,
                      date: _date,
                      note: _noteCtrl.text.trim().isEmpty
                          ? null
                          : _noteCtrl.text.trim(),
                      allocations: allocations,
                    );
                    Navigator.pop(context, p);
                  },
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ApplyPaymentSheetState extends State<_ApplyPaymentSheet> {
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    _amountCtrl.text = cdbMoneyInput(widget.maxAmount);
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  double _parseAmount(String s) {
    final cleaned = s.replaceAll(',', '').replaceAll('\$', '').trim();
    return double.tryParse(cleaned) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final radius = BorderRadius.circular(22);

    return Padding(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
        top: 12,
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
                    child: Icon(Icons.check_circle, color: widget.accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      text.applyPayment,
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
              _Field(
                label: text.paymentAmountMaxPending,
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                helper: text.pendingAmount(widget.fmtMoney(widget.maxAmount)),
              ),
              const SizedBox(height: 10),
              _DatePickerRow(
                label: text.date,
                date: _date,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    initialDate: _date,
                  );
                  if (picked != null) setState(() => _date = picked);
                },
              ),
              const SizedBox(height: 10),
              _Field(
                label: text.optionalNote,
                controller: _noteCtrl,
                keyboardType: TextInputType.text,
              ),
              const SizedBox(height: 14),
              _PrimaryButton(
                accent: widget.accent,
                label: text.confirmPayment,
                icon: Icons.done_all,
                onTap: () {
                  final amount = _parseAmount(_amountCtrl.text);
                  if (amount <= 0) {
                    _showCdbNotice(context, text.amountGreaterThanZero);
                    return;
                  }
                  if (amount - widget.maxAmount > 0.00001) {
                    _showCdbNotice(context, text.cannotPayMoreThanPending);
                    return;
                  }

                  final p = PaymentItem(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    amount: amount,
                    date: _date,
                    note: _noteCtrl.text.trim().isEmpty
                        ? null
                        : _noteCtrl.text.trim(),
                  );
                  Navigator.pop(context, p);
                },
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}

class _DebtEditPayload {
  String persona;
  String concepto;
  double montoTotal;
  DateTime proximoPago;
  int parcialidadesTotales;
  bool recalculatePaymentPlan;
  int recordCount;

  _DebtEditPayload({
    required this.persona,
    required this.concepto,
    required this.montoTotal,
    required this.proximoPago,
    required this.parcialidadesTotales,
    this.recalculatePaymentPlan = false,
    this.recordCount = 1,
  });

  factory _DebtEditPayload.fromDebt(DebtItem d) => _DebtEditPayload(
    persona: d.persona,
    concepto: d.concepto,
    montoTotal: d.montoTotal,
    proximoPago: d.proximoPago,
    parcialidadesTotales: d.parcialidadesTotales,
  );

  factory _DebtEditPayload.fromDebtRecord(DebtRecord debt) => _DebtEditPayload(
    persona: debt.person,
    concepto: debt.concept,
    montoTotal: debt.totalAmount,
    proximoPago: debt.nextDueDate,
    parcialidadesTotales: debt.scheduledInstallments,
    recordCount: debt.charges.length,
  );
}

class _EditDebtSheet extends StatefulWidget {
  final Color accent;
  final _DebtEditPayload payload;

  const _EditDebtSheet({required this.accent, required this.payload});

  @override
  State<_EditDebtSheet> createState() => _EditDebtSheetState();
}

class _EditDebtSheetState extends State<_EditDebtSheet> {
  late final TextEditingController _personaCtrl;
  late final TextEditingController _conceptoCtrl;
  late final TextEditingController _montoCtrl;
  late final TextEditingController _parcialidadesCtrl;

  late DateTime _date;

  @override
  void initState() {
    super.initState();
    _personaCtrl = TextEditingController(text: widget.payload.persona);
    _conceptoCtrl = TextEditingController(text: widget.payload.concepto);
    _montoCtrl = TextEditingController(
      text: cdbMoneyInput(widget.payload.montoTotal),
    );
    _parcialidadesCtrl = TextEditingController(
      text: widget.payload.parcialidadesTotales.toString(),
    );
    _date = widget.payload.proximoPago;
  }

  @override
  void dispose() {
    _personaCtrl.dispose();
    _conceptoCtrl.dispose();
    _montoCtrl.dispose();
    _parcialidadesCtrl.dispose();
    super.dispose();
  }

  double _parseAmount(String s) {
    final cleaned = s.replaceAll(',', '').replaceAll('\$', '').trim();
    return double.tryParse(cleaned) ?? 0;
  }

  int _parseInt(String s) => int.tryParse(s.trim()) ?? 0;

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _planSensitiveFieldsChanged(double monto, int parc) {
    return (monto - widget.payload.montoTotal).abs() > 0.00001 ||
        !_sameDay(_date, widget.payload.proximoPago) ||
        parc != widget.payload.parcialidadesTotales;
  }

  Future<bool> _askRecalculatePlan(AppText text) async {
    if (widget.payload.recordCount != 1) {
      _showCdbNotice(context, text.multipleRecordsKeepPlan);
      return false;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(text.recalculatePlanQuestion),
          content: Text(text.recalculatePlanHelp),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(text.keepCurrentPlan),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(text.recalculateInstallments),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  Future<void> _save() async {
    final text = AppText.read(context);
    final persona = _personaCtrl.text.trim();
    final concepto = _conceptoCtrl.text.trim();
    final monto = _parseAmount(_montoCtrl.text);
    final parc = _parseInt(_parcialidadesCtrl.text);

    if (persona.isEmpty || concepto.isEmpty) {
      _showCdbNotice(context, text.debtorAndDetailRequired);
      return;
    }
    if (monto <= 0) {
      _showCdbNotice(context, text.amountGreaterThanZero);
      return;
    }
    if (parc <= 0) {
      _showCdbNotice(context, text.totalInstallmentsGreaterThanZero);
      return;
    }

    final recalculate = _planSensitiveFieldsChanged(monto, parc)
        ? await _askRecalculatePlan(text)
        : false;

    if (!mounted) return;
    Navigator.pop(
      context,
      _DebtEditPayload(
        persona: persona,
        concepto: concepto,
        montoTotal: monto,
        proximoPago: _date,
        parcialidadesTotales: parc,
        recalculatePaymentPlan: recalculate,
        recordCount: widget.payload.recordCount,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final radius = BorderRadius.circular(22);

    return Padding(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
        top: 12,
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
                      text.edit,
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
              _Field(label: text.debtor, controller: _personaCtrl),
              const SizedBox(height: 10),
              _Field(label: text.detail, controller: _conceptoCtrl),
              const SizedBox(height: 10),
              _Field(
                label: text.originalAmount,
                controller: _montoCtrl,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              _DatePickerRow(
                label: text.nextPayment,
                date: _date,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    initialDate: _date,
                  );
                  if (picked != null) setState(() => _date = picked);
                },
              ),
              const SizedBox(height: 10),
              _Field(
                label: text.totalInstallments,
                controller: _parcialidadesCtrl,
                keyboardType: TextInputType.number,
                helper: text.totalInstallmentsHint,
              ),
              const SizedBox(height: 14),
              _PrimaryButton(
                accent: widget.accent,
                label: text.saveChanges,
                icon: Icons.save,
                onTap: _save,
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- UI helpers ----------

class _PrimaryButton extends StatelessWidget {
  final Color accent;
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _PrimaryButton({
    required this.accent,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
        decoration: BoxDecoration(
          color: accent,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.18),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _SecondaryButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
        decoration: BoxDecoration(
          color: CdbColors.fieldOf(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: CdbColors.lineOf(context)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: CdbColors.textMutedOf(context)),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: CdbColors.textStrongOf(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final String? helper;

  const _Field({
    required this.label,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.helper,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: CdbColors.textStrongOf(context),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: label,
            helperText: helper,
            filled: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: CdbColors.lineOf(context)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: CdbColors.lineOf(context)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: CdbColors.brand),
            ),
          ),
        ),
      ],
    );
  }
}

class _DatePickerRow extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;

  const _DatePickerRow({
    required this.label,
    required this.date,
    required this.onTap,
  });

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                '$label: ${_fmt(date)}',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: CdbColors.textStrongOf(context),
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: CdbColors.textMutedOf(context)),
          ],
        ),
      ),
    );
  }
}
