part of 'dashboard_screen.dart';

//Pantalla de ahorros//

class SavingsPlansScreen extends StatelessWidget {
  const SavingsPlansScreen({super.key});

  Color get _accent => CdbColors.savings;

  String _fmtMoney(double value) => cdbFormatMoney(value);

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  Future<void> _createPlan(BuildContext context) async {
    final created = await showModalBottomSheet<_SavingsPlanFormResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditSavingsPlanSheet(accent: _accent),
    );

    if (created != null) {
      context.read<AppStore>().createSavingsPlan(
        title: created.title,
        targetAmount: created.targetAmount,
        targetDate: created.targetDate,
      );
    }
  }

  Future<void> _openPlan(BuildContext context, SavingsPlanRecord plan) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SavingsPlanDetailSheet(
        accent: _accent,
        plan: plan,
        fmtMoney: _fmtMoney,
        fmtDate: _fmtDate,
        onRegisterSaving: (contribution) {
          context.read<AppStore>().addSavingsContribution(
            planId: plan.id,
            amount: contribution.amount,
            date: contribution.date,
            note: contribution.note,
          );
        },
        onEditPlan: (edited) {
          context.read<AppStore>().updateSavingsPlan(
            planId: plan.id,
            title: edited.title,
            targetAmount: edited.targetAmount,
            targetDate: edited.targetDate,
          );
        },
        onDeletePlan: () {
          context.read<AppStore>().deleteSavingsPlan(plan.id);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_canUseFeature(context, AppFeature.savings)) {
      return const _PlusLockedScaffold(feature: AppFeature.savings);
    }

    final store = context.watch<AppStore>();
    final plans = store.savingsPlans;
    final totalSaved = store.totalSaved;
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
                color: _accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.savings, color: _accent, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text.savings,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                  Text(
                    text.goalsAndProgress,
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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _accent,
        onPressed: () => _createPlan(context),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          text.english ? 'New goal' : 'Nueva meta',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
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
                      text.english ? 'Total saved' : 'Total ahorrado',
                      style: TextStyle(
                        color: CdbColors.textMutedOf(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          _fmtMoney(totalSaved),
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
                child: plans.isEmpty
                    ? Center(
                        child: Text(
                          text.english
                              ? 'You do not have savings goals yet'
                              : 'Aún no tienes metas de ahorro',
                          style: TextStyle(
                            color: CdbColors.textMutedOf(context),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(14),
                        itemCount: plans.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final p = plans[i];
                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => _openPlan(context, p),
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
                                      Icons.flag,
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
                                                p.title,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                            if (p.isCompleted)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 5,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: _accent.withValues(
                                                    alpha: 0.10,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        999,
                                                      ),
                                                ),
                                                child: Text(
                                                  text.english
                                                      ? 'Complete'
                                                      : 'Cumplida',
                                                  style: TextStyle(
                                                    color: _accent,
                                                    fontWeight: FontWeight.w900,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          text.english
                                              ? 'Goal: ${_fmtMoney(p.targetAmount)} · Date: ${_fmtDate(p.targetDate)}'
                                              : 'Meta: ${_fmtMoney(p.targetAmount)} · Fecha: ${_fmtDate(p.targetDate)}',
                                          style: TextStyle(
                                            color: CdbColors.textMutedOf(
                                              context,
                                            ),
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          child: LinearProgressIndicator(
                                            value: p.progress,
                                            minHeight: 8,
                                            backgroundColor: _accent.withValues(
                                              alpha: 0.10,
                                            ),
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  _accent,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          text.english
                                              ? 'Saved: ${_fmtMoney(p.savedAmount)} · Remaining: ${_fmtMoney(p.remainingAmount)}'
                                              : 'Ahorrado: ${_fmtMoney(p.savedAmount)} · Falta: ${_fmtMoney(p.remainingAmount)}',
                                          style: TextStyle(
                                            color: CdbColors.textMutedOf(
                                              context,
                                            ),
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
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

class _SavingsPlanDetailSheet extends StatelessWidget {
  final Color accent;
  final SavingsPlanRecord plan;
  final String Function(double) fmtMoney;
  final String Function(DateTime) fmtDate;
  final void Function(SavingsContributionRecord) onRegisterSaving;
  final void Function(_SavingsPlanFormResult) onEditPlan;
  final VoidCallback onDeletePlan;

  const _SavingsPlanDetailSheet({
    required this.accent,
    required this.plan,
    required this.fmtMoney,
    required this.fmtDate,
    required this.onRegisterSaving,
    required this.onEditPlan,
    required this.onDeletePlan,
  });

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
                      color: accent.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.savings, color: accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      plan.title,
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
              _kv(
                context,
                text.english ? 'Goal' : 'Meta',
                fmtMoney(plan.targetAmount),
              ),
              _kv(
                context,
                text.english ? 'Saved' : 'Ahorrado',
                fmtMoney(plan.savedAmount),
                valueColor: accent,
              ),
              _kv(
                context,
                text.english ? 'Remaining' : 'Falta',
                fmtMoney(plan.remainingAmount),
              ),
              _kv(
                context,
                text.english ? 'Target date' : 'Fecha objetivo',
                fmtDate(plan.targetDate),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _ActionBtn(
                      color: accent,
                      icon: Icons.add_circle,
                      label: text.english
                          ? 'Register saving'
                          : 'Registrar ahorro',
                      onTap: () async {
                        final contribution =
                            await showModalBottomSheet<
                              SavingsContributionRecord
                            >(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) =>
                                  _RegisterSavingSheet(accent: accent),
                            );

                        if (contribution != null) {
                          onRegisterSaving(contribution);
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _GhostBtn(
                      icon: Icons.edit,
                      label: text.english ? 'Edit goal' : 'Editar meta',
                      onTap: () async {
                        final edited =
                            await showModalBottomSheet<_SavingsPlanFormResult>(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => _EditSavingsPlanSheet(
                                accent: accent,
                                existing: plan,
                              ),
                            );

                        if (edited != null) {
                          onEditPlan(edited);
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _GhostBtn(
                icon: Icons.delete_outline,
                label: text.english ? 'Delete goal' : 'Eliminar meta',
                onTap: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(
                        text.english ? 'Delete goal' : 'Eliminar meta',
                      ),
                      content: Text(
                        text.english
                            ? 'Are you sure you want to delete this goal and its history?'
                            : '¿Seguro que quieres eliminar esta meta y su historial?',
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
                    ),
                  );

                  if (confirmed == true) {
                    onDeletePlan();
                    Navigator.pop(context);
                  }
                },
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  text.english ? 'Savings history' : 'Historial de ahorros',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: CdbColors.textStrongOf(context),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (plan.contributions.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: CdbColors.fieldOf(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: CdbColors.lineOf(context)),
                  ),
                  child: Text(
                    text.english
                        ? 'No savings registered yet.'
                        : 'Aún no hay ahorros registrados.',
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
                    itemCount: plan.contributions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final c =
                          plan.contributions[plan.contributions.length - 1 - i];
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
                                Icons.savings,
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
                                    fmtMoney(c.amount),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    fmtDate(c.date),
                                    style: TextStyle(
                                      color: CdbColors.textMutedOf(context),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                  if (c.note != null &&
                                      c.note!.trim().isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      c.note!,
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

class _SavingsPlanFormResult {
  final String title;
  final double targetAmount;
  final DateTime targetDate;

  const _SavingsPlanFormResult({
    required this.title,
    required this.targetAmount,
    required this.targetDate,
  });
}

class _EditSavingsPlanSheet extends StatefulWidget {
  final Color accent;
  final SavingsPlanRecord? existing;

  const _EditSavingsPlanSheet({required this.accent, this.existing});

  @override
  State<_EditSavingsPlanSheet> createState() => _EditSavingsPlanSheetState();
}

class _EditSavingsPlanSheetState extends State<_EditSavingsPlanSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _targetCtrl;
  late DateTime _targetDate;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _targetCtrl = TextEditingController(
      text: widget.existing == null
          ? ''
          : cdbMoneyInput(widget.existing!.targetAmount),
    );
    _targetDate =
        widget.existing?.targetDate ??
        DateTime.now().add(const Duration(days: 30));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  double _parseAmount(String s) {
    final cleaned = s.replaceAll(',', '').replaceAll('\$', '').trim();
    return double.tryParse(cleaned) ?? 0;
  }

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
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
                    child: Icon(Icons.flag, color: widget.accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.existing == null
                          ? (text.english
                                ? 'New savings goal'
                                : 'Nueva meta de ahorro')
                          : (text.english ? 'Edit goal' : 'Editar meta'),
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
                decoration: _sheetDecoration(text.english ? 'Goal' : 'Meta'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _targetCtrl,
                keyboardType: TextInputType.number,
                decoration: _sheetDecoration(
                  text.english ? 'Target amount' : 'Monto objetivo',
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    initialDate: _targetDate,
                  );
                  if (picked != null) {
                    setState(() => _targetDate = picked);
                  }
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
                          '${text.english ? 'Target date' : 'Fecha objetivo'}: ${_fmtDate(_targetDate)}',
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
              const SizedBox(height: 14),
              _ActionBtn(
                color: widget.accent,
                icon: Icons.save,
                label: text.english ? 'Save goal' : 'Guardar meta',
                onTap: () {
                  final title = _titleCtrl.text.trim();
                  final target = _parseAmount(_targetCtrl.text);

                  if (title.isEmpty) {
                    _showCdbNotice(
                      context,
                      text.english
                          ? 'Goal is required.'
                          : 'La meta es obligatoria.',
                    );
                    return;
                  }

                  if (target <= 0) {
                    _showCdbNotice(
                      context,
                      text.english
                          ? 'Target amount must be greater than 0.'
                          : 'El monto objetivo debe ser mayor a 0.',
                    );
                    return;
                  }

                  Navigator.pop(
                    context,
                    _SavingsPlanFormResult(
                      title: title,
                      targetAmount: target,
                      targetDate: _targetDate,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RegisterSavingSheet extends StatefulWidget {
  final Color accent;

  const _RegisterSavingSheet({required this.accent});

  @override
  State<_RegisterSavingSheet> createState() => _RegisterSavingSheetState();
}

class _RegisterSavingSheetState extends State<_RegisterSavingSheet> {
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  DateTime _date = DateTime.now();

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

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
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
                    child: Icon(Icons.add_circle, color: widget.accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      text.english ? 'Register saving' : 'Registrar ahorro',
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
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                decoration: _sheetDecoration(text.amount),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _noteCtrl,
                decoration: _sheetDecoration(
                  text.english ? 'Note (optional)' : 'Nota (opcional)',
                ),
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
                  if (picked != null) {
                    setState(() => _date = picked);
                  }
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _ActionBtn(
                color: widget.accent,
                icon: Icons.done,
                label: text.english ? 'Save saving' : 'Guardar ahorro',
                onTap: () {
                  final amount = _parseAmount(_amountCtrl.text);
                  if (amount <= 0) {
                    _showCdbNotice(
                      context,
                      text.english
                          ? 'Amount must be greater than 0.'
                          : 'El monto debe ser mayor a 0.',
                    );
                    return;
                  }

                  Navigator.pop(
                    context,
                    SavingsContributionRecord(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      amount: amount,
                      date: _date,
                      note: _noteCtrl.text.trim().isEmpty
                          ? null
                          : _noteCtrl.text.trim(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPlus;

  const _ActionBtn({
    required this.color,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPlus = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.18),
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
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            if (isPlus) ...[
              const SizedBox(width: 8),
              _plusBadge(context, compact: true),
            ],
          ],
        ),
      ),
    );
  }
}

class _GhostBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _GhostBtn({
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
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
        decoration: BoxDecoration(
          color: CdbColors.fieldOf(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: CdbColors.lineOf(context)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: CdbColors.textMutedOf(context)),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: CdbColors.textStrongOf(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

InputDecoration _sheetDecoration(String hint) => InputDecoration(
  hintText: hint,
  filled: true,
  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
);

// Datos del perfil //
class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet();

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameCtrl;
  late String _language;
  late String _themeMode;
  late String _currencyCode;
  final List<String> _themeModes = const [
    ProfileSettings.themeSystem,
    ProfileSettings.themeLight,
    ProfileSettings.themeDark,
  ];

  final List<String> _languages = const ['Español', 'English'];

  @override
  void initState() {
    super.initState();
    final profile = context.read<AppStore>().profile;
    _nameCtrl = TextEditingController(text: profile.name);
    _themeMode = ProfileSettings.normalizeThemeMode(profile.themeMode);
    _currencyCode = ProfileSettings.normalizeCurrencyCode(profile.currencyCode);
    _language = profile.language == 'Espa?ol' ? 'Español' : profile.language;
    if (!_languages.contains(_language)) {
      _language = 'Español';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  String _themeModeLabel(String value, bool isEnglish) {
    switch (value) {
      case ProfileSettings.themeLight:
        return isEnglish ? 'Light' : 'Claro';
      case ProfileSettings.themeDark:
        return isEnglish ? 'Dark' : 'Oscuro';
      default:
        return isEnglish ? 'System' : 'Sistema';
    }
  }

  String _currencyLabel(String value, bool isEnglish) {
    return CdbCurrencies.byCode(value).label(isEnglish);
  }

  Future<void> _confirmAndClear({
    required String title,
    required String message,
    required String successMessage,
    required Future<void> Function(AppStore store) action,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_language == 'English' ? 'Cancel' : 'Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(_language == 'English' ? 'Delete' : 'Borrar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await action(context.read<AppStore>());
    if (!mounted) return;

    _showCdbNotice(context, successMessage, type: AppNoticeType.success);
  }

  Widget _resetOption({
    required IconData icon,
    required String label,
    required String description,
    required VoidCallback onTap,
    bool danger = false,
    bool isPlus = false,
  }) {
    final color = danger ? Colors.red.shade700 : CdbColors.brandIntense;
    final background = danger ? Colors.red.shade50 : CdbColors.panelTint;
    final borderColor = danger
        ? Colors.red.shade100
        : CdbColors.purpleBorder.withValues(alpha: 0.46);
    final iconBackground = danger
        ? Colors.red.shade100
        : CdbColors.subtlePurple.withValues(alpha: 0.70);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 19),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      if (isPlus) ...[
                        const SizedBox(width: 8),
                        _plusBadge(context),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: const TextStyle(
                      color: CdbColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: color, size: 18),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = CdbColors.brand;
    final isEnglish = _language == 'English';
    final panelColor = CdbColors.panelOf(context);

    return Padding(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
      ),
      child: Material(
        color: panelColor,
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
                        child: Icon(Icons.person, color: accent),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isEnglish ? 'Profile' : 'Perfil',
                          style: TextStyle(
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
                    controller: _nameCtrl,
                    decoration: _sheetDecoration(isEnglish ? 'Name' : 'Nombre'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _language,
                    decoration: _sheetDecoration(
                      isEnglish ? 'Language' : 'Idioma',
                    ),
                    items: _languages
                        .map(
                          (e) => DropdownMenuItem<String>(
                            value: e,
                            child: Text(e),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _language = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _themeMode,
                    decoration: _sheetDecoration(
                      isEnglish ? 'Appearance' : 'Apariencia',
                    ),
                    items: _themeModes
                        .map(
                          (mode) => DropdownMenuItem<String>(
                            value: mode,
                            child: Text(_themeModeLabel(mode, isEnglish)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _themeMode = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _currencyCode,
                    decoration: _sheetDecoration(
                      isEnglish ? 'Currency' : 'Moneda',
                    ),
                    items: CdbCurrencies.supported
                        .map(
                          (currency) => DropdownMenuItem<String>(
                            value: currency.code,
                            child: Text(
                              _currencyLabel(currency.code, isEnglish),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setState(() {
                          _currencyCode = ProfileSettings.normalizeCurrencyCode(
                            v,
                          );
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  _ActionBtn(
                    color: accent,
                    icon: Icons.save,
                    label: isEnglish ? 'Save profile' : 'Guardar perfil',
                    onTap: () {
                      final name = _nameCtrl.text.trim();

                      if (name.isEmpty) {
                        _showCdbNotice(
                          context,
                          isEnglish
                              ? 'Name is required.'
                              : 'El nombre es obligatorio.',
                        );
                        return;
                      }

                      context.read<AppStore>().updateProfile(
                        name: name,
                        language: _language,
                        themeMode: _themeMode,
                        currencyCode: _currencyCode,
                      );

                      Navigator.pop(context);

                      _showCdbNotice(
                        context,
                        isEnglish
                            ? 'Profile updated: $name - $_language - $_currencyCode'
                            : 'Perfil actualizado: $name - $_language - $_currencyCode',
                        type: AppNoticeType.success,
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      AppText(isEnglish).backupAndTransfer,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _resetOption(
                    icon: Icons.enhanced_encryption_outlined,
                    label: AppText(isEnglish).backupAndTransfer,
                    isPlus: true,
                    description: isEnglish
                        ? 'Export or restore your CDB data with a protected file.'
                        : 'Exporta o restaura tus datos de CDB con un archivo protegido.',
                    onTap: () {
                      _guardPlusFeature(context, AppFeature.backup, () {
                        final navigator = Navigator.of(context);
                        navigator.pop();
                        navigator.push(
                          MaterialPageRoute(
                            builder: (_) => const BackupTransferScreen(),
                          ),
                        );
                      });
                    },
                  ),
                  const SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      isEnglish ? 'Reset data' : 'Reiniciar datos',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _resetOption(
                    icon: Icons.trending_up,
                    label: isEnglish
                        ? 'Income history'
                        : 'Historial de ingresos',
                    description: isEnglish
                        ? 'Deletes daily and other income.'
                        : 'Borra ingresos diarios y otros ingresos.',
                    onTap: () => _confirmAndClear(
                      title: isEnglish ? 'Delete income?' : 'Borrar ingresos?',
                      message: isEnglish
                          ? 'This will delete your income records. Receivable accounts will remain.'
                          : 'Esto borrara tus ingresos registrados. Las cuentas por cobrar se conservaran.',
                      successMessage: isEnglish
                          ? 'Income history deleted.'
                          : 'Historial de ingresos borrado.',
                      action: (store) => store.clearIncomeHistory(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _resetOption(
                    icon: Icons.payments_outlined,
                    label: isEnglish ? 'Cash expenses' : 'Gastos de contado',
                    description: isEnglish
                        ? 'Deletes cash expense movements.'
                        : 'Borra movimientos de gastos pagados de contado.',
                    onTap: () => _confirmAndClear(
                      title: isEnglish
                          ? 'Delete cash expenses?'
                          : 'Borrar gastos de contado?',
                      message: isEnglish
                          ? 'This will delete only cash expense records.'
                          : 'Esto borrara solo los gastos de contado.',
                      successMessage: isEnglish
                          ? 'Cash expenses deleted.'
                          : 'Gastos de contado borrados.',
                      action: (store) => store.clearCashExpenseHistory(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _resetOption(
                    icon: Icons.call_received,
                    label: isEnglish
                        ? 'Receivable accounts'
                        : 'Cuentas por cobrar',
                    description: isEnglish
                        ? 'Deletes receivable accounts and related payments.'
                        : 'Borra cuentas por cobrar y sus cobros relacionados.',
                    onTap: () => _confirmAndClear(
                      title: isEnglish
                          ? 'Delete receivable accounts?'
                          : 'Borrar cuentas por cobrar?',
                      message: isEnglish
                          ? 'This will delete all receivable accounts, charges and payment history.'
                          : 'Esto borrara todas las cuentas por cobrar, registros y cobros.',
                      successMessage: isEnglish
                          ? 'Receivable accounts deleted.'
                          : 'Cuentas por cobrar borradas.',
                      action: (store) => store.clearReceivableHistory(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _resetOption(
                    icon: Icons.call_made,
                    label: isEnglish
                        ? 'Credit expenses / payables'
                        : 'Gastos a crédito / cuentas por pagar',
                    description: isEnglish
                        ? 'Deletes payable accounts and related payments.'
                        : 'Borra cuentas por pagar y sus pagos relacionados.',
                    onTap: () => _confirmAndClear(
                      title: isEnglish
                          ? 'Delete payables?'
                          : 'Borrar cuentas por pagar?',
                      message: isEnglish
                          ? 'This will delete all credit expense accounts, charges and payment history.'
                          : 'Esto borrará todos los gastos a crédito, cuentas por pagar y pagos.',
                      successMessage: isEnglish
                          ? 'Payable accounts deleted.'
                          : 'Cuentas por pagar borradas.',
                      action: (store) => store.clearPayableHistory(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _resetOption(
                    icon: Icons.delete_forever_outlined,
                    label: isEnglish ? 'Delete everything' : 'Borrar todo',
                    description: isEnglish
                        ? 'Deletes movements, accounts and savings plans. Profile stays.'
                        : 'Borra movimientos, cuentas y planes de ahorro. El perfil se queda.',
                    danger: true,
                    onTap: () => _confirmAndClear(
                      title: isEnglish ? 'Delete everything?' : 'Borrar todo?',
                      message: isEnglish
                          ? 'This action cannot be undone. Your profile name, language and currency will stay.'
                          : 'Esta accion no se puede deshacer. Se conserva el nombre, idioma y moneda del perfil.',
                      successMessage: isEnglish
                          ? 'All data deleted.'
                          : 'Todos los datos fueron borrados.',
                      action: (store) => store.clearAllData(),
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
}

// Respaldo y transferencia //

class BackupTransferScreen extends StatefulWidget {
  const BackupTransferScreen({super.key});

  @override
  State<BackupTransferScreen> createState() => _BackupTransferScreenState();
}

class _BackupTransferScreenState extends State<BackupTransferScreen> {
  final BackupTransferService _backupService = const BackupTransferService();
  bool _isExporting = false;
  bool _isImporting = false;

  String _fileName() {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    return 'cdb_backup_${now.year}-${two(now.month)}-${two(now.day)}_${two(now.hour)}${two(now.minute)}.cdb';
  }

  String _errorMessage(String code, AppText text) {
    switch (code) {
      case 'weakPassword':
        return text.english
            ? 'Use at least 4 characters for the backup password.'
            : 'Usa al menos 4 caracteres para la contrasena del respaldo.';
      case 'wrongPassword':
        return text.english
            ? 'The password does not match this backup. Check and try again.'
            : 'La contrasena no coincide con este respaldo. Verifica e intenta de nuevo.';
      case 'unsupportedVersion':
        return text.english
            ? 'This backup version is not compatible with this app.'
            : 'La version de este respaldo no es compatible con esta app.';
      case 'passwordRequired':
        return text.english
            ? 'Enter the backup password.'
            : 'Ingresa la contrasena del respaldo.';
      default:
        return text.english
            ? 'This file does not look like a valid CDB backup.'
            : 'Este archivo no parece ser un respaldo valido de CDB.';
    }
  }

  Future<String?> _askPassword({
    required AppText text,
    required bool exportMode,
  }) async {
    final passwordCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 12,
            right: 12,
            top: 12,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 12,
          ),
          child: Material(
            color: CdbColors.panelOf(sheetContext),
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: CdbColors.brand.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.lock_outline,
                          color: CdbColors.brand,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          exportMode
                              ? (text.english
                                    ? 'Protect backup'
                                    : 'Proteger respaldo')
                              : (text.english
                                    ? 'Restore backup'
                                    : 'Restaurar respaldo'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    exportMode
                        ? (text.english
                              ? 'Create a password to protect your backup. CDB does not save it.'
                              : 'Crea una contrasena para proteger tu respaldo. CDB no la guarda.')
                        : (text.english
                              ? 'Enter the password used when this backup was created.'
                              : 'Ingresa la contrasena usada cuando se creo este respaldo.'),
                    style: TextStyle(
                      color: CdbColors.textMutedOf(sheetContext),
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordCtrl,
                    obscureText: true,
                    decoration: _sheetDecoration(
                      text.english ? 'Password or PIN' : 'Contrasena o PIN',
                    ),
                  ),
                  if (exportMode) ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: confirmCtrl,
                      obscureText: true,
                      decoration: _sheetDecoration(
                        text.english
                            ? 'Confirm password'
                            : 'Confirmar contrasena',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      text.english
                          ? 'If you forget it, this backup cannot be recovered.'
                          : 'Si la olvidas, este respaldo no se podra recuperar.',
                      style: TextStyle(
                        color: CdbColors.warning,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  _ActionBtn(
                    color: CdbColors.brand,
                    icon: exportMode
                        ? Icons.enhanced_encryption
                        : Icons.lock_open,
                    label: exportMode
                        ? (text.english ? 'Create backup' : 'Crear respaldo')
                        : (text.english ? 'Continue' : 'Continuar'),
                    onTap: () {
                      final password = passwordCtrl.text.trim();
                      if (password.length < 4) {
                        _showCdbNotice(
                          sheetContext,
                          _errorMessage('weakPassword', text),
                        );
                        return;
                      }
                      if (exportMode && password != confirmCtrl.text.trim()) {
                        _showCdbNotice(
                          sheetContext,
                          text.english
                              ? 'Passwords do not match.'
                              : 'Las contrasenas no coinciden.',
                        );
                        return;
                      }
                      Navigator.pop(sheetContext, password);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    passwordCtrl.dispose();
    confirmCtrl.dispose();
    return result;
  }

  Future<bool> _confirmReplace(AppText text) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          text.english ? 'Replace current data?' : 'Reemplazar datos actuales?',
        ),
        content: Text(
          text.english
              ? 'This will replace all current CDB data on this device with the selected backup.'
              : 'Esto reemplazara todos los datos actuales de CDB en este celular con el respaldo seleccionado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(text.english ? 'Cancel' : 'Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(text.english ? 'Replace data' : 'Reemplazar datos'),
          ),
        ],
      ),
    );

    return result == true;
  }

  Future<void> _exportBackup(AppText text) async {
    if (_isExporting) return;

    final password = await _askPassword(text: text, exportMode: true);
    if (password == null) return;

    setState(() => _isExporting = true);

    try {
      final bytes = await _backupService.createBackupBytes(
        state: context.read<AppStore>().exportState(),
        password: password,
        appVersion: '1.2.0+12',
      );
      final fileName = _fileName();
      await SharePlus.instance.share(
        ShareParams(
          title: text.english ? 'CDB backup' : 'Respaldo CDB',
          subject: text.english ? 'CDB backup' : 'Respaldo CDB',
          text: text.english
              ? 'Keep this protected backup in a safe place.'
              : 'Guarda este respaldo protegido en un lugar seguro.',
          files: [
            XFile.fromData(
              bytes,
              name: fileName,
              mimeType: 'application/octet-stream',
            ),
          ],
          fileNameOverrides: [fileName],
        ),
      );

      if (!mounted) return;
      _showCdbNotice(
        context,
        text.english
            ? 'Your backup was generated. Keep it in a safe place.'
            : 'Tu respaldo fue generado. Guardalo en un lugar seguro.',
        type: AppNoticeType.success,
      );
    } on BackupTransferException catch (error) {
      if (!mounted) return;
      _showCdbNotice(context, _errorMessage(error.code, text));
    } catch (_) {
      if (!mounted) return;
      _showCdbNotice(
        context,
        text.english
            ? 'Could not generate the backup.'
            : 'No se pudo generar el respaldo.',
        type: AppNoticeType.error,
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _importBackup(AppText text) async {
    if (_isImporting) return;

    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['cdb'],
      withData: true,
    );
    if (picked == null || picked.files.isEmpty) return;

    final password = await _askPassword(text: text, exportMode: false);
    if (password == null) return;

    setState(() => _isImporting = true);

    try {
      final file = picked.files.single;
      final bytes =
          file.bytes ??
          (file.path == null ? null : await File(file.path!).readAsBytes());
      if (bytes == null) {
        throw const BackupTransferException('invalidFile');
      }
      final restoredState = await _backupService.restoreBackupBytes(
        bytes: bytes,
        password: password,
      );

      if (!mounted) return;
      final replace = await _confirmReplace(text);
      if (!replace) return;

      if (!mounted) return;
      await context.read<AppStore>().replaceState(restoredState);

      if (!mounted) return;
      _showCdbNotice(
        context,
        text.english
            ? 'Your data was restored successfully.'
            : 'Tus datos fueron restaurados correctamente.',
        type: AppNoticeType.success,
      );
    } on BackupTransferException catch (error) {
      if (!mounted) return;
      _showCdbNotice(
        context,
        _errorMessage(error.code, text),
        type: AppNoticeType.error,
      );
    } catch (_) {
      if (!mounted) return;
      _showCdbNotice(
        context,
        text.english
            ? 'Could not import this backup.'
            : 'No se pudo importar este respaldo.',
        type: AppNoticeType.error,
      );
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  Widget _infoBox(BuildContext context, AppText text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CdbColors.fieldOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CdbColors.lineOf(context)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.security, color: CdbColors.brand, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text.english
                  ? 'Your data stays local. CDB does not store your backup password, so keep it safe.'
                  : 'Tus datos se quedan locales. CDB no guarda la contrasena del respaldo, asi que conservala bien.',
              style: TextStyle(
                color: CdbColors.textMutedOf(context),
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_canUseFeature(context, AppFeature.backup)) {
      return const _PlusLockedScaffold(feature: AppFeature.backup);
    }

    final text = AppText.of(context);

    return Scaffold(
      backgroundColor: CdbColors.pageOf(context),
      appBar: AppBar(
        backgroundColor: CdbColors.violetDark,
        title: Text(
          text.english ? 'Backup and transfer' : 'Respaldo y transferencia',
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(_cdbPagePadding(context)),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: CdbColors.panelOf(context),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: CdbColors.lineOf(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.phonelink_lock_outlined,
                  color: CdbColors.brand,
                  size: 34,
                ),
                const SizedBox(height: 12),
                Text(
                  text.english
                      ? 'Move your CDB data to another phone'
                      : 'Mueve tus datos de CDB a otro celular',
                  style: TextStyle(
                    color: CdbColors.textStrongOf(context),
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  text.english
                      ? 'Generate a protected .cdb file with your local information, then share it by Drive, iCloud, WhatsApp, AirDrop, email or any file app.'
                      : 'Genera un archivo .cdb protegido con tu informacion local y compartelo por Drive, iCloud, WhatsApp, AirDrop, correo o cualquier app de archivos.',
                  style: TextStyle(
                    color: CdbColors.textMutedOf(context),
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 16),
                _ActionBtn(
                  color: CdbColors.brand,
                  icon: _isExporting ? Icons.hourglass_top : Icons.upload_file,
                  label: _isExporting
                      ? (text.english ? 'Generating...' : 'Generando...')
                      : (text.english ? 'Export backup' : 'Exportar respaldo'),
                  onTap: () => _exportBackup(text),
                ),
                const SizedBox(height: 10),
                _ActionBtn(
                  color: CdbColors.settled,
                  icon: _isImporting
                      ? Icons.hourglass_top
                      : Icons.download_for_offline_outlined,
                  label: _isImporting
                      ? (text.english ? 'Restoring...' : 'Restaurando...')
                      : (text.english ? 'Import backup' : 'Importar respaldo'),
                  onTap: () => _importBackup(text),
                ),
                const SizedBox(height: 14),
                _infoBox(context, text),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

//Estados de cuenta//

enum _StatementFilter { all, real, scheduled, pending, settled }

class AccountStatementScreen extends StatefulWidget {
  const AccountStatementScreen({super.key});

  @override
  State<AccountStatementScreen> createState() => _AccountStatementScreenState();
}

class _AccountStatementScreenState extends State<AccountStatementScreen> {
  final Color _accent = CdbColors.brand;
  final StatementPdfService _pdfService = const StatementPdfService();
  final StatementExcelService _excelService = const StatementExcelService();
  late DateTime _from;
  late DateTime _to;
  bool _isExportingPdf = false;
  bool _isExportingExcel = false;
  _StatementFilter _filter = _StatementFilter.all;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _from = DateTime(now.year, now.month, 1);
    _to = DateTime(now.year, now.month + 1, 0);
  }

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  String _fmtMoney(double value) => cdbFormatMoney(value);

  Future<void> _pickFrom() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDate: _from,
    );
    if (picked != null) {
      setState(() {
        _from = picked;
        if (_from.isAfter(_to)) {
          _to = _from;
        }
      });
    }
  }

  Future<void> _pickTo() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDate: _to,
    );
    if (picked != null) {
      setState(() {
        _to = picked;
        if (_to.isBefore(_from)) {
          _from = _to;
        }
      });
    }
  }

  Future<void> _exportExcel(
    StatementSummary summary,
    List<StatementItem> items,
    AppText text,
  ) async {
    if (_isExportingExcel) return;

    setState(() {
      _isExportingExcel = true;
    });

    try {
      await _excelService.shareStatementExcel(
        profileName: context.read<AppStore>().profile.name,
        from: _from,
        to: _to,
        summary: summary,
        items: items,
        english: text.english,
      );
    } catch (e) {
      if (!mounted) return;
      _showCdbNotice(
        context,
        text.english
            ? 'Could not generate the Excel file: $e'
            : 'No se pudo generar el Excel: $e',
        type: AppNoticeType.error,
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isExportingExcel = false;
      });
    }
  }

  Future<void> _exportPdf(
    StatementSummary summary,
    List<StatementItem> items,
    AppText text,
  ) async {
    if (_isExportingPdf) return;

    setState(() {
      _isExportingPdf = true;
    });

    try {
      await _pdfService.openStatementPdf(
        profileName: context.read<AppStore>().profile.name,
        from: _from,
        to: _to,
        summary: summary,
        items: items,
        english: text.english,
      );
    } catch (e) {
      if (!mounted) return;
      _showCdbNotice(
        context,
        text.english
            ? 'Could not generate the PDF file: $e'
            : 'No se pudo generar el PDF: $e',
        type: AppNoticeType.error,
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isExportingPdf = false;
      });
    }
  }

  Color _itemColor(StatementItemDirection direction) {
    switch (direction) {
      case StatementItemDirection.income:
        return CdbColors.income;
      case StatementItemDirection.expense:
        return CdbColors.expense;
      case StatementItemDirection.transfer:
        return CdbColors.savings;
    }
  }

  IconData _itemIcon(StatementItemDirection direction) {
    switch (direction) {
      case StatementItemDirection.income:
        return Icons.arrow_downward_rounded;
      case StatementItemDirection.expense:
        return Icons.arrow_upward_rounded;
      case StatementItemDirection.transfer:
        return Icons.sync_alt_rounded;
    }
  }

  String _filterLabel(_StatementFilter filter, AppText text) {
    switch (filter) {
      case _StatementFilter.all:
        return text.filterAll;
      case _StatementFilter.real:
        return text.filterReal;
      case _StatementFilter.scheduled:
        return text.filterScheduled;
      case _StatementFilter.pending:
        return text.filterPending;
      case _StatementFilter.settled:
        return text.filterSettled;
    }
  }

  bool _passesFilter(StatementItem item) {
    switch (_filter) {
      case _StatementFilter.all:
        return true;
      case _StatementFilter.real:
        return !item.isScheduled;
      case _StatementFilter.scheduled:
        return item.isScheduled;
      case _StatementFilter.pending:
        return item.isPending;
      case _StatementFilter.settled:
        return item.isSettled;
    }
  }

  Widget _filterChips(AppText text) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in _StatementFilter.values) ...[
            _filterChip(filter, text),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  Widget _filterChip(_StatementFilter filter, AppText text) {
    final selected = _filter == filter;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => setState(() => _filter = filter),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? _accent : CdbColors.fieldOf(context),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? _accent.withValues(alpha: 0.20)
                : CdbColors.lineOf(context),
          ),
        ),
        child: Text(
          _filterLabel(filter, text),
          style: TextStyle(
            color: selected ? Colors.white : CdbColors.textStrongOf(context),
            fontWeight: FontWeight.w900,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  String _statusLabel(StatementItem item, AppText text) {
    if (item.isPending) return text.statusPending;
    if (item.isScheduled) return text.statusScheduled;
    return text.statusSettled;
  }

  Color _statusColor(StatementItem item) {
    if (item.isPending) return CdbColors.warning;
    if (item.isScheduled) return CdbColors.scheduled;
    return CdbColors.settled;
  }

  Widget _statementItemTile(StatementItem item) {
    final color = _itemColor(item.direction);
    final text = AppText.of(context);
    final statusColor = _statusColor(item);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CdbColors.fieldOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CdbColors.lineOf(context)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_itemIcon(item.direction), color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.concept,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.typeLabel} · ${item.person}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: CdbColors.textMutedOf(context),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Text(
                        _statusLabel(item, text),
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _fmtDate(item.date),
                  style: TextStyle(
                    color: CdbColors.textMutedOf(context),
                    fontSize: 12,
                  ),
                ),
                if (item.note != null && item.note!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.note!,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: CdbColors.textMutedOf(context),
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            _fmtMoney(item.amount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  Widget _statementSection({
    required String title,
    required String emptyLabel,
    required List<StatementItem> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: CdbColors.textStrongOf(context),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${items.length}',
              style: TextStyle(
                color: CdbColors.textMutedOf(context),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: CdbColors.fieldOf(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: CdbColors.lineOf(context)),
            ),
            child: Text(
              emptyLabel,
              style: TextStyle(
                color: CdbColors.textMutedOf(context),
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        else
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _statementItemTile(item),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_canUseFeature(context, AppFeature.statements)) {
      return const _PlusLockedScaffold(feature: AppFeature.statements);
    }

    final store = context.watch<AppStore>();
    final text = AppText.of(context);
    final summary = store.statementSummary(_from, _to);
    final allItems = store.statementItems(_from, _to, english: text.english);
    final items = allItems.where(_passesFilter).toList();
    final pendingItems = items.where((item) => item.isPending).toList();
    final scheduledItems = items
        .where((item) => item.isScheduled && !item.isPending)
        .toList();
    final movementItems = items.where((item) => !item.isScheduled).toList();
    final saleItems = allItems.where((item) => item.isSale).toList();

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
              child: Icon(Icons.description_outlined, color: _accent, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text.accountStatement,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  Text(
                    text.selectDateRange,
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
          padding: const EdgeInsets.all(16),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text.range,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: CdbColors.textStrongOf(context),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _pickFrom,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: CdbColors.fieldOf(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: CdbColors.lineOf(context)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.date_range,
                        color: CdbColors.textMutedOf(context),
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${text.from}: ${_fmtDate(_from)}',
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
              const SizedBox(height: 10),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _pickTo,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: CdbColors.fieldOf(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: CdbColors.lineOf(context)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.date_range,
                        color: CdbColors.textMutedOf(context),
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${text.to}: ${_fmtDate(_to)}',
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
              const SizedBox(height: 18),
              Text(
                text.periodSummary,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: CdbColors.textStrongOf(context),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 124,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _StatementSummaryCard(
                      title: text.sales,
                      value: _fmtMoney(summary.totalSales),
                      color: CdbColors.brand,
                      icon: Icons.point_of_sale,
                    ),
                    _StatementSummaryCard(
                      title: text.cashSales,
                      value: _fmtMoney(summary.cashSales),
                      color: CdbColors.income,
                      icon: Icons.payments_outlined,
                    ),
                    _StatementSummaryCard(
                      title: text.creditSales,
                      value: _fmtMoney(summary.creditSales),
                      color: CdbColors.warning,
                      icon: Icons.credit_score,
                    ),
                    _StatementSummaryCard(
                      title: text.income,
                      value: _fmtMoney(summary.totalIncome),
                      color: CdbColors.income,
                      icon: Icons.south_west_rounded,
                    ),
                    _StatementSummaryCard(
                      title: text.expenses,
                      value: _fmtMoney(summary.totalExpense),
                      color: CdbColors.expense,
                      icon: Icons.north_east_rounded,
                    ),
                    _StatementSummaryCard(
                      title: text.net,
                      value: _fmtMoney(summary.netResult),
                      color: summary.netResult >= 0
                          ? CdbColors.settled
                          : CdbColors.expense,
                      icon: Icons.balance_rounded,
                    ),
                    _StatementSummaryCard(
                      title: text.periodSavings,
                      value: _fmtMoney(summary.savingContributions),
                      color: CdbColors.savings,
                      icon: Icons.savings_outlined,
                    ),
                    _StatementSummaryCard(
                      title: text.receivedPayments,
                      value: _fmtMoney(summary.debtPaymentsReceived),
                      color: CdbColors.income,
                      icon: Icons.payments_outlined,
                    ),
                    _StatementSummaryCard(
                      title: text.paymentsMade,
                      value: _fmtMoney(summary.payablePaymentsMade),
                      color: CdbColors.warning,
                      icon: Icons.account_balance_wallet_outlined,
                    ),
                    _StatementSummaryCard(
                      title: text.receivablePeriod,
                      value: _fmtMoney(summary.receivableDueInPeriod),
                      color: CdbColors.settled,
                      icon: Icons.event_available_outlined,
                    ),
                    _StatementSummaryCard(
                      title: text.payablePeriod,
                      value: _fmtMoney(summary.payableDueInPeriod),
                      color: CdbColors.warning,
                      icon: Icons.event_busy_outlined,
                    ),
                    _StatementSummaryCard(
                      title: text.currentReceivable,
                      value: _fmtMoney(summary.currentReceivablePending),
                      color: CdbColors.income,
                      icon: Icons.trending_up,
                    ),
                    _StatementSummaryCard(
                      title: text.currentPayable,
                      value: _fmtMoney(summary.currentPayablePending),
                      color: CdbColors.expense,
                      icon: Icons.trending_down,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _cdbResponsiveActions(
                children: [
                  _ActionBtn(
                    color: CdbColors.income,
                    icon: _isExportingExcel
                        ? Icons.hourglass_top
                        : Icons.table_view_rounded,
                    label: _isExportingExcel
                        ? text.generatingExcel
                        : text.exportExcel,
                    onTap: () => _exportExcel(summary, allItems, text),
                  ),
                  _ActionBtn(
                    color: CdbColors.expense,
                    icon: _isExportingPdf
                        ? Icons.hourglass_top
                        : Icons.picture_as_pdf,
                    label: _isExportingPdf
                        ? text.generatingPdf
                        : text.exportPdf,
                    onTap: () {
                      _exportPdf(summary, allItems, text);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _filterChips(text),
              const SizedBox(height: 18),
              Expanded(
                child: ListView(
                  children: [
                    _statementSection(
                      title: text.salesDetailReport,
                      emptyLabel: text.noSales,
                      items: saleItems,
                    ),
                    const SizedBox(height: 18),
                    _statementSection(
                      title: text.whatStillPending,
                      emptyLabel: text.noPendingItems,
                      items: pendingItems,
                    ),
                    const SizedBox(height: 18),
                    _statementSection(
                      title: text.whatIsScheduled,
                      emptyLabel: text.noScheduledItems,
                      items: scheduledItems,
                    ),
                    const SizedBox(height: 18),
                    _statementSection(
                      title: text.whatAlreadyHappened,
                      emptyLabel: text.noPastItems,
                      items: movementItems,
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        text.records(items.length),
                        style: TextStyle(
                          color: CdbColors.textMutedOf(context),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatementSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;

  const _StatementSummaryCard({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CdbColors.panelOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: CdbColors.textMutedOf(context),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}
