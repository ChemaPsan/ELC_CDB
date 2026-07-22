part of 'dashboard_screen.dart';

enum _AgendaViewMode { month, year }

class _AgendaTab extends StatefulWidget {
  final ValueChanged<DateTime> onFinancialDaySelected;

  const _AgendaTab({required this.onFinancialDaySelected});

  @override
  State<_AgendaTab> createState() => _AgendaTabState();
}

class _AgendaTabState extends State<_AgendaTab> {
  _AgendaViewMode _mode = _AgendaViewMode.month;
  DateTime _selectedDay = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );
  DateTime _visibleMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );
  int _visibleYear = DateTime.now().year;

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  String _monthName(DateTime d, AppText text) {
    final months = text.english
        ? const [
            'January',
            'February',
            'March',
            'April',
            'May',
            'June',
            'July',
            'August',
            'September',
            'October',
            'November',
            'December',
          ]
        : const [
            'Enero',
            'Febrero',
            'Marzo',
            'Abril',
            'Mayo',
            'Junio',
            'Julio',
            'Agosto',
            'Septiembre',
            'Octubre',
            'Noviembre',
            'Diciembre',
          ];
    return months[d.month - 1];
  }

  void _selectDay(DateTime day) {
    setState(() {
      _selectedDay = DateTime(day.year, day.month, day.day);
      _visibleMonth = DateTime(day.year, day.month, 1);
      _visibleYear = day.year;
      _mode = _AgendaViewMode.month;
    });
  }

  void _openMovement(RegisterMovementType type) {
    void openSheet() {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) =>
            _AddMovementSheet(initialType: type, initialDate: _selectedDay),
      );
    }

    if (type == RegisterMovementType.income ||
        type == RegisterMovementType.expense) {
      openSheet();
      return;
    }

    _guardAgendaAction(openSheet);
  }

  void _openExistingFinancialRecords(RegisterMovementType type) {
    if (type == RegisterMovementType.receivable) {
      _guardPlusFeature(
        context,
        AppFeature.receivables,
        () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const MovementsDetailScreen(type: MovementDetailType.porCobrar),
          ),
        ),
      );
      return;
    }

    widget.onFinancialDaySelected(_selectedDay);
    DefaultTabController.of(
      context,
    ).animateTo(type == RegisterMovementType.income ? 1 : 2);
  }

  Future<void> _openEventSheet([CalendarEventRecord? event]) async {
    if (!_canUseFeature(context, AppFeature.agenda, listen: false)) {
      _showPlusUnlockSheet(context, AppFeature.agenda);
      return;
    }

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _AgendaEventSheet(selectedDate: _selectedDay, event: event),
    );
    if (!mounted || saved != true) return;
    _showCdbNotice(context, AppText.read(context).eventSaved);
  }

  Future<void> _openNoteSheet([CalendarNoteRecord? note]) async {
    if (!_canUseFeature(context, AppFeature.agenda, listen: false)) {
      _showPlusUnlockSheet(context, AppFeature.agenda);
      return;
    }

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AgendaNoteSheet(selectedDate: _selectedDay, note: note),
    );
    if (!mounted || saved != true) return;
    _showCdbNotice(context, AppText.read(context).noteSaved);
  }

  Future<void> _openChecklistSheet([CalendarChecklistRecord? checklist]) async {
    if (!_canUseFeature(context, AppFeature.agenda, listen: false)) {
      _showPlusUnlockSheet(context, AppFeature.agenda);
      return;
    }

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AgendaChecklistSheet(
        selectedDate: _selectedDay,
        checklist: checklist,
      ),
    );
    if (!mounted || saved != true) return;
    _showCdbNotice(context, AppText.read(context).checklistSaved);
  }

  void _guardAgendaAction(VoidCallback action) {
    _guardPlusFeature(context, AppFeature.agenda, action);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final store = context.watch<AppStore>();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 92),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AgendaHeader(selectedDate: _fmtDate(_selectedDay)),
          const SizedBox(height: 10),
          _AgendaModeSelector(
            mode: _mode,
            onChanged: (mode) => setState(() => _mode = mode),
          ),
          const SizedBox(height: 10),
          if (_mode == _AgendaViewMode.year)
            _YearNavigator(
              year: _visibleYear,
              monthName: (month) =>
                  _monthName(DateTime(_visibleYear, month, 1), text),
              hasActivity: (month) => store.hasCalendarActivityInMonth(
                DateTime(_visibleYear, month, 1),
              ),
              onPrevious: () => setState(() => _visibleYear--),
              onNext: () => setState(() => _visibleYear++),
              onMonthTap: (month) {
                setState(() {
                  _visibleMonth = DateTime(_visibleYear, month, 1);
                  _selectedDay = DateTime(_visibleYear, month, 1);
                  _mode = _AgendaViewMode.month;
                });
              },
            )
          else ...[
            _MonthNavigator(
              label: '${_monthName(_visibleMonth, text)} ${_visibleMonth.year}',
              onPrevious: () => setState(() {
                _visibleMonth = DateTime(
                  _visibleMonth.year,
                  _visibleMonth.month - 1,
                  1,
                );
                _visibleYear = _visibleMonth.year;
              }),
              onNext: () => setState(() {
                _visibleMonth = DateTime(
                  _visibleMonth.year,
                  _visibleMonth.month + 1,
                  1,
                );
                _visibleYear = _visibleMonth.year;
              }),
            ),
            const SizedBox(height: 12),
            _MonthGrid(
              visibleMonth: _visibleMonth,
              selectedDay: _selectedDay,
              hasActivity: store.hasCalendarActivity,
              hasReceivableDue: store.hasReceivableDueForDay,
              hasPayableDue: store.hasPayableDueForDay,
              onSelect: _selectDay,
            ),
          ],
          if (_mode != _AgendaViewMode.year) ...[
            const SizedBox(height: 14),
            _DayDetail(
              selectedDay: _selectedDay,
              fmtDate: _fmtDate,
              onAddEvent: () => _openEventSheet(),
              onAddNote: () => _openNoteSheet(),
              onAddChecklist: () => _openChecklistSheet(),
              onRegisterExpense: () =>
                  _openMovement(RegisterMovementType.expense),
              onRegisterIncome: () =>
                  _openMovement(RegisterMovementType.income),
              onRegisterReceivable: () =>
                  _openMovement(RegisterMovementType.receivable),
              onOpenIncomeRecords: () =>
                  _openExistingFinancialRecords(RegisterMovementType.income),
              onOpenExpenseRecords: () =>
                  _openExistingFinancialRecords(RegisterMovementType.expense),
              onOpenReceivableRecords: () => _openExistingFinancialRecords(
                RegisterMovementType.receivable,
              ),
              onEditEvent: _openEventSheet,
              onEditNote: _openNoteSheet,
              onEditChecklist: _openChecklistSheet,
            ),
          ],
        ],
      ),
    );
  }
}

class _AgendaHeader extends StatelessWidget {
  final String selectedDate;

  const _AgendaHeader({required this.selectedDate});

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: CdbColors.fieldOf(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CdbColors.lineOf(context)),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_today, color: CdbColors.brand, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text.selectedDate,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: CdbColors.textMutedOf(context),
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
          Text(
            selectedDate,
            style: TextStyle(
              color: CdbColors.textStrongOf(context),
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _AgendaModeSelector extends StatelessWidget {
  final _AgendaViewMode mode;
  final ValueChanged<_AgendaViewMode> onChanged;

  const _AgendaModeSelector({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Container(
      height: 42,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: CdbColors.fieldOf(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CdbColors.lineOf(context)),
      ),
      child: Row(
        children: [
          _AgendaModeButton(
            label: text.month,
            selected: mode == _AgendaViewMode.month,
            onTap: () => onChanged(_AgendaViewMode.month),
          ),
          _AgendaModeButton(
            label: text.year,
            selected: mode == _AgendaViewMode.year,
            onTap: () => onChanged(_AgendaViewMode.year),
          ),
        ],
      ),
    );
  }
}

class _AgendaModeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AgendaModeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final selectedColor = CdbColors.isDark(context)
        ? CdbColors.brand
        : CdbColors.violetDark;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? selectedColor : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected
                  ? CdbColors.white
                  : CdbColors.textMutedOf(context),
              fontWeight: selected ? FontWeight.w900 : FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthNavigator extends StatelessWidget {
  final String label;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _MonthNavigator({
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: CdbColors.panelOf(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CdbColors.lineOf(context)),
      ),
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: CdbColors.textStrongOf(context),
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  final DateTime visibleMonth;
  final DateTime selectedDay;
  final bool Function(DateTime day) hasActivity;
  final bool Function(DateTime day) hasReceivableDue;
  final bool Function(DateTime day) hasPayableDue;
  final ValueChanged<DateTime> onSelect;

  const _MonthGrid({
    required this.visibleMonth,
    required this.selectedDay,
    required this.hasActivity,
    required this.hasReceivableDue,
    required this.hasPayableDue,
    required this.onSelect,
  });

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final weekdays = text.english
        ? const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
        : const ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    final first = DateTime(visibleMonth.year, visibleMonth.month, 1);
    final firstOffset = first.weekday - 1;
    final daysInMonth = DateTime(
      visibleMonth.year,
      visibleMonth.month + 1,
      0,
    ).day;
    final cells = firstOffset + daysInMonth;
    final rows = (cells / 7).ceil();

    return _AgendaPanel(
      child: Column(
        children: [
          Row(
            children: weekdays
                .map(
                  (day) => Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: TextStyle(
                          color: CdbColors.textMutedOf(context),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: rows * 7,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: .92,
            ),
            itemBuilder: (context, index) {
              final dayNumber = index - firstOffset + 1;
              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const SizedBox.shrink();
              }
              final day = DateTime(
                visibleMonth.year,
                visibleMonth.month,
                dayNumber,
              );
              final selected = _sameDay(day, selectedDay);
              final active = hasActivity(day);
              final receivableDue = hasReceivableDue(day);
              final payableDue = hasPayableDue(day);
              final markerColors = <Color>[
                if (receivableDue) CdbColors.income,
                if (payableDue) CdbColors.expense,
                if (active && !receivableDue && !payableDue)
                  CdbColors.accentPink,
              ];
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onSelect(day),
                child: Container(
                  decoration: BoxDecoration(
                    color: selected
                        ? CdbColors.brand
                        : CdbColors.fieldOf(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? CdbColors.brand
                          : CdbColors.lineOf(context),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNumber',
                        style: TextStyle(
                          color: selected
                              ? CdbColors.white
                              : CdbColors.textStrongOf(context),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 6,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (final color in markerColors.take(3)) ...[
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: selected ? CdbColors.white : color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 3),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _YearNavigator extends StatelessWidget {
  final int year;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final String Function(int month) monthName;
  final bool Function(int month) hasActivity;
  final ValueChanged<int> onMonthTap;

  const _YearNavigator({
    required this.year,
    required this.onPrevious,
    required this.onNext,
    required this.monthName,
    required this.hasActivity,
    required this.onMonthTap,
  });

  @override
  Widget build(BuildContext context) {
    return _AgendaPanel(
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onPrevious,
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  '$year',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: CdbColors.textStrongOf(context),
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ),
              IconButton(
                onPressed: onNext,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 12,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.8,
            ),
            itemBuilder: (context, index) {
              final month = index + 1;
              final active = hasActivity(month);
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onMonthTap(month),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: CdbColors.fieldOf(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: CdbColors.lineOf(context)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        monthName(month),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: CdbColors.textStrongOf(context),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: active
                              ? CdbColors.accentPink
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DayDetail extends StatelessWidget {
  final DateTime selectedDay;
  final String Function(DateTime) fmtDate;
  final VoidCallback onAddEvent;
  final VoidCallback onAddNote;
  final VoidCallback onAddChecklist;
  final VoidCallback onRegisterExpense;
  final VoidCallback onRegisterIncome;
  final VoidCallback onRegisterReceivable;
  final VoidCallback onOpenIncomeRecords;
  final VoidCallback onOpenExpenseRecords;
  final VoidCallback onOpenReceivableRecords;
  final ValueChanged<CalendarEventRecord> onEditEvent;
  final ValueChanged<CalendarNoteRecord> onEditNote;
  final ValueChanged<CalendarChecklistRecord> onEditChecklist;

  const _DayDetail({
    required this.selectedDay,
    required this.fmtDate,
    required this.onAddEvent,
    required this.onAddNote,
    required this.onAddChecklist,
    required this.onRegisterExpense,
    required this.onRegisterIncome,
    required this.onRegisterReceivable,
    required this.onOpenIncomeRecords,
    required this.onOpenExpenseRecords,
    required this.onOpenReceivableRecords,
    required this.onEditEvent,
    required this.onEditNote,
    required this.onEditChecklist,
  });

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final store = context.watch<AppStore>();
    final events = store.calendarEventsForDay(selectedDay);
    final notes = store.calendarNotesForDay(selectedDay);
    final checklists = store.calendarChecklistsForDay(selectedDay);
    final receivableDueItems = store.receivableDueItemsForDay(selectedDay);
    final payableDueItems = store.payableDueItemsForDay(selectedDay);
    final incomeCount = store.incomeRecordCountForDay(selectedDay);
    final expenseCount =
        store.expenseRecordCountForDay(selectedDay) + payableDueItems.length;
    final receivableCount =
        store.receivableRecordCountForDay(selectedDay) +
        receivableDueItems.length;
    final canUseAgenda = _canUseFeature(context, AppFeature.agenda);

    return _AgendaPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuickActions(
            onRegisterExpense: onRegisterExpense,
            onRegisterIncome: onRegisterIncome,
            onRegisterReceivable: onRegisterReceivable,
            onOpenIncomeRecords: onOpenIncomeRecords,
            onOpenExpenseRecords: onOpenExpenseRecords,
            onOpenReceivableRecords: onOpenReceivableRecords,
            onAddEvent: onAddEvent,
            onAddNote: onAddNote,
            onAddChecklist: onAddChecklist,
            incomeCount: incomeCount,
            expenseCount: expenseCount,
            receivableCount: receivableCount,
            isLocked: !canUseAgenda,
          ),
          const SizedBox(height: 16),
          _AgendaSectionTitle(
            icon: Icons.trending_up,
            title: text.scheduledCollections,
            color: CdbColors.income,
          ),
          const SizedBox(height: 8),
          if (receivableDueItems.isEmpty)
            _EmptyAgendaLine(text.noScheduledCollections)
          else
            ...receivableDueItems.map(
              (item) => _ScheduledDebtTile(item: item, color: CdbColors.income),
            ),
          const SizedBox(height: 14),
          _AgendaSectionTitle(
            icon: Icons.trending_down,
            title: text.scheduledPayments,
            color: CdbColors.expense,
          ),
          const SizedBox(height: 8),
          if (payableDueItems.isEmpty)
            _EmptyAgendaLine(text.noScheduledPayments)
          else
            ...payableDueItems.map(
              (item) =>
                  _ScheduledDebtTile(item: item, color: CdbColors.expense),
            ),
          const SizedBox(height: 14),
          _AgendaSectionTitle(icon: Icons.event, title: text.events),
          const SizedBox(height: 8),
          if (events.isEmpty)
            _EmptyAgendaLine(text.noEvents)
          else
            ...events.map(
              (event) => _EventTile(
                event: event,
                onTap: () => onEditEvent(event),
                onDelete: () => _guardPlusFeature(
                  context,
                  AppFeature.agenda,
                  () => store.deleteCalendarEvent(event.id),
                ),
              ),
            ),
          const SizedBox(height: 14),
          _AgendaSectionTitle(icon: Icons.sticky_note_2, title: text.notes),
          const SizedBox(height: 8),
          if (notes.isEmpty)
            _EmptyAgendaLine(text.noNotes)
          else
            ...notes.map(
              (note) => _NoteTile(
                note: note,
                onTap: () => onEditNote(note),
                onDelete: () => _guardPlusFeature(
                  context,
                  AppFeature.agenda,
                  () => store.deleteCalendarNote(note.id),
                ),
              ),
            ),
          const SizedBox(height: 14),
          _AgendaSectionTitle(icon: Icons.checklist, title: text.checklists),
          const SizedBox(height: 8),
          if (checklists.isEmpty)
            _EmptyAgendaLine(text.noChecklists)
          else
            ...checklists.map(
              (checklist) => _ChecklistTile(
                checklist: checklist,
                onTap: () => onEditChecklist(checklist),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final VoidCallback onRegisterExpense;
  final VoidCallback onRegisterIncome;
  final VoidCallback onRegisterReceivable;
  final VoidCallback onOpenIncomeRecords;
  final VoidCallback onOpenExpenseRecords;
  final VoidCallback onOpenReceivableRecords;
  final VoidCallback onAddEvent;
  final VoidCallback onAddNote;
  final VoidCallback onAddChecklist;
  final int incomeCount;
  final int expenseCount;
  final int receivableCount;
  final bool isLocked;

  const _QuickActions({
    required this.onRegisterExpense,
    required this.onRegisterIncome,
    required this.onRegisterReceivable,
    required this.onOpenIncomeRecords,
    required this.onOpenExpenseRecords,
    required this.onOpenReceivableRecords,
    required this.onAddEvent,
    required this.onAddNote,
    required this.onAddChecklist,
    required this.incomeCount,
    required this.expenseCount,
    required this.receivableCount,
    required this.isLocked,
  });

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AgendaSectionTitle(icon: Icons.bolt, title: text.quickActions),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _ActionChipButton(
              icon: Icons.arrow_downward,
              label: text.addIncome,
              color: CdbColors.income,
              onTap: onRegisterIncome,
              count: incomeCount,
              onCountTap: onOpenIncomeRecords,
            ),
            _ActionChipButton(
              icon: Icons.arrow_upward,
              label: text.addExpense,
              color: CdbColors.expense,
              onTap: onRegisterExpense,
              count: expenseCount,
              onCountTap: onOpenExpenseRecords,
            ),
            _ActionChipButton(
              icon: Icons.request_quote,
              label: text.addReceivable,
              color: CdbColors.brand,
              onTap: onRegisterReceivable,
              count: receivableCount,
              onCountTap: onOpenReceivableRecords,
              isLocked: isLocked,
            ),
            _ActionChipButton(
              icon: Icons.event,
              label: text.addEvent,
              color: CdbColors.scheduled,
              onTap: onAddEvent,
              isLocked: isLocked,
            ),
            _ActionChipButton(
              icon: Icons.sticky_note_2,
              label: text.addNote,
              color: CdbColors.warning,
              onTap: onAddNote,
              isLocked: isLocked,
            ),
            _ActionChipButton(
              icon: Icons.checklist,
              label: text.addChecklist,
              color: CdbColors.settled,
              onTap: onAddChecklist,
              isLocked: isLocked,
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionChipButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final int count;
  final VoidCallback? onCountTap;
  final bool isLocked;

  const _ActionChipButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.count = 0,
    this.onCountTap,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: CdbColors.isDark(context) ? .22 : .10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: .35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 17),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.w900),
            ),
            if (isLocked) ...[
              const SizedBox(width: 6),
              _plusBadge(context, compact: true),
            ],
            if (count > 0) ...[
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: onCountTap,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 22),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: .22),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    '$count',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: CdbColors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  final CalendarEventRecord event;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _EventTile({
    required this.event,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final time = event.eventTime == null
        ? null
        : TimeOfDay.fromDateTime(event.eventTime!).format(context);
    final subtitleParts = <String>[];
    if (time != null) subtitleParts.add(time);
    if (event.description.trim().isNotEmpty) {
      subtitleParts.add(event.description.trim());
    }
    if (event.notificationEnabled) subtitleParts.add(text.notifyAtNine);

    return _AgendaItemTile(
      icon: Icons.event_available,
      title: event.title,
      subtitle: subtitleParts.join(' · '),
      onTap: onTap,
      onDelete: onDelete,
    );
  }
}

class _NoteTile extends StatelessWidget {
  final CalendarNoteRecord note;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _NoteTile({
    required this.note,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return _AgendaItemTile(
      icon: Icons.notes,
      title: note.title,
      subtitle: note.content,
      onTap: onTap,
      onDelete: onDelete,
    );
  }
}

class _ChecklistTile extends StatelessWidget {
  final CalendarChecklistRecord checklist;
  final VoidCallback onTap;

  const _ChecklistTile({required this.checklist, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    final done = checklist.items.where((item) => item.isCompleted).length;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CdbColors.fieldOf(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CdbColors.lineOf(context)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.checklist, color: CdbColors.brand, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: onTap,
                  child: Text(
                    checklist.title.isEmpty
                        ? AppText.of(context).checklists
                        : checklist.title,
                    style: TextStyle(
                      color: CdbColors.textStrongOf(context),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              Text(
                '$done/${checklist.items.length}',
                style: TextStyle(
                  color: CdbColors.textMutedOf(context),
                  fontWeight: FontWeight.w900,
                ),
              ),
              IconButton(
                onPressed: onTap,
                icon: const Icon(Icons.edit, size: 18),
              ),
            ],
          ),
          for (var i = 0; i < checklist.items.length; i++)
            CheckboxListTile(
              key: ValueKey('${checklist.id}_${checklist.items[i].id}_$i'),
              value: checklist.items[i].isCompleted,
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                checklist.items[i].text,
                style: TextStyle(
                  color: CdbColors.textStrongOf(context),
                  decoration: checklist.items[i].isCompleted
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
              ),
              onChanged: (value) {
                _guardPlusFeature(
                  context,
                  AppFeature.agenda,
                  () => store.toggleCalendarChecklistItem(
                    checklistId: checklist.id,
                    itemIndex: i,
                    isCompleted: value ?? false,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _ScheduledDebtTile extends StatelessWidget {
  final ScheduledDebtAgendaItem item;
  final Color color;

  const _ScheduledDebtTile({required this.item, required this.color});

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final isReceivable = item.kind == DebtKind.receivable;
    final subtitleParts = [
      item.person,
      text.pendingAmount(cdbFormatMoney(item.pendingAmount)),
    ].where((part) => part.trim().isNotEmpty).join(' · ');

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: CdbColors.isDark(context) ? .18 : .08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: .28)),
      ),
      child: ListTile(
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            isReceivable ? Icons.call_received : Icons.call_made,
            color: color,
            size: 20,
          ),
        ),
        title: Text(
          item.concept,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: CdbColors.textStrongOf(context),
            fontWeight: FontWeight.w900,
          ),
        ),
        subtitle: Text(
          subtitleParts,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: CdbColors.textMutedOf(context),
            fontWeight: FontWeight.w700,
          ),
        ),
        trailing: Text(
          cdbFormatMoney(item.amount),
          style: TextStyle(color: color, fontWeight: FontWeight.w900),
        ),
      ),
    );
  }
}

class _AgendaItemTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _AgendaItemTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: CdbColors.fieldOf(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CdbColors.lineOf(context)),
      ),
      child: ListTile(
        leading: Icon(icon, color: CdbColors.brand),
        title: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: CdbColors.textStrongOf(context),
            fontWeight: FontWeight.w900,
          ),
        ),
        subtitle: subtitle.isEmpty
            ? null
            : Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
        onTap: onTap,
        trailing: IconButton(
          tooltip: AppText.of(context).delete,
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline, color: CdbColors.expense),
        ),
      ),
    );
  }
}

class _AgendaSectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color? color;

  const _AgendaSectionTitle({
    required this.icon,
    required this.title,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color ?? CdbColors.brand, size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: CdbColors.textStrongOf(context),
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _EmptyAgendaLine extends StatelessWidget {
  final String text;

  const _EmptyAgendaLine(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CdbColors.fieldOf(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CdbColors.lineOf(context)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: CdbColors.textMutedOf(context),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AgendaPanel extends StatelessWidget {
  final Widget child;

  const _AgendaPanel({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CdbColors.panelOf(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CdbColors.lineOf(context)),
      ),
      child: child,
    );
  }
}

class _AgendaEventSheet extends StatefulWidget {
  final DateTime selectedDate;
  final CalendarEventRecord? event;

  const _AgendaEventSheet({required this.selectedDate, this.event});

  @override
  State<_AgendaEventSheet> createState() => _AgendaEventSheetState();
}

class _AgendaEventSheetState extends State<_AgendaEventSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descriptionCtrl;
  late DateTime _eventDate;
  TimeOfDay? _eventTime;
  late bool _notify;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    _titleCtrl = TextEditingController(text: event?.title ?? '');
    _descriptionCtrl = TextEditingController(text: event?.description ?? '');
    _eventDate = event?.eventDate ?? widget.selectedDate;
    _eventTime = event?.eventTime == null
        ? null
        : TimeOfDay.fromDateTime(event!.eventTime!);
    _notify = event?.notificationEnabled ?? true;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  String _fmtDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  Future<void> _save() async {
    final text = AppText.read(context);
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      _showCdbNotice(context, text.titleRequired);
      return;
    }

    final eventTime = _eventTime == null
        ? null
        : DateTime(
            _eventDate.year,
            _eventDate.month,
            _eventDate.day,
            _eventTime!.hour,
            _eventTime!.minute,
          );

    final store = context.read<AppStore>();
    final event = widget.event;
    if (event == null) {
      await store.createCalendarEvent(
        title: title,
        description: _descriptionCtrl.text.trim(),
        eventDate: _eventDate,
        eventTime: eventTime,
        notificationEnabled: _notify,
      );
    } else {
      await store.updateCalendarEvent(
        eventId: event.id,
        title: title,
        description: _descriptionCtrl.text.trim(),
        eventDate: _eventDate,
        eventTime: eventTime,
        notificationEnabled: _notify,
      );
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return _AgendaFormShell(
      title: text.addEvent,
      icon: Icons.event,
      child: Column(
        children: [
          TextField(
            controller: _titleCtrl,
            decoration: _fieldDecoration(
              context: context,
              label: text.eventTitle,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descriptionCtrl,
            minLines: 2,
            maxLines: 4,
            decoration: _fieldDecoration(
              context: context,
              label: text.eventDescription,
            ),
          ),
          const SizedBox(height: 12),
          _AgendaPickerTile(
            icon: Icons.calendar_month,
            label: '${text.date}: ${_fmtDate(_eventDate)}',
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
                initialDate: _eventDate,
              );
              if (picked == null) return;
              setState(() => _eventDate = picked);
            },
          ),
          const SizedBox(height: 12),
          _AgendaPickerTile(
            icon: Icons.schedule,
            label: _eventTime == null
                ? text.eventTime
                : '${text.eventTime}: ${_eventTime!.format(context)}',
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: _eventTime ?? TimeOfDay.now(),
              );
              if (picked == null) return;
              setState(() => _eventTime = picked);
            },
          ),
          SwitchListTile(
            value: _notify,
            contentPadding: EdgeInsets.zero,
            title: Text(
              text.notification,
              style: TextStyle(
                color: CdbColors.textStrongOf(context),
                fontWeight: FontWeight.w900,
              ),
            ),
            subtitle: Text(text.notifyAtNine),
            onChanged: (value) => setState(() => _notify = value),
          ),
          const SizedBox(height: 10),
          _AgendaSaveButton(label: text.saveEvent, onTap: _save),
        ],
      ),
    );
  }
}

class _AgendaNoteSheet extends StatefulWidget {
  final DateTime selectedDate;
  final CalendarNoteRecord? note;

  const _AgendaNoteSheet({required this.selectedDate, this.note});

  @override
  State<_AgendaNoteSheet> createState() => _AgendaNoteSheetState();
}

class _AgendaNoteSheetState extends State<_AgendaNoteSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _contentCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.note?.title ?? '');
    _contentCtrl = TextEditingController(text: widget.note?.content ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = AppText.read(context);
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();
    if (title.isEmpty) {
      _showCdbNotice(context, text.titleRequired);
      return;
    }

    if (content.isEmpty) {
      _showCdbNotice(context, text.noteRequired);
      return;
    }

    final store = context.read<AppStore>();
    final note = widget.note;
    if (note == null) {
      await store.createCalendarNote(
        title: title,
        content: content,
        noteDate: widget.selectedDate,
      );
    } else {
      await store.updateCalendarNote(
        noteId: note.id,
        title: title,
        content: content,
      );
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return _AgendaFormShell(
      title: text.addNote,
      icon: Icons.sticky_note_2,
      child: Column(
        children: [
          TextField(
            controller: _titleCtrl,
            decoration: _fieldDecoration(
              context: context,
              label: text.noteTitle,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contentCtrl,
            minLines: 4,
            maxLines: 8,
            decoration: _fieldDecoration(
              context: context,
              label: text.noteContent,
            ),
          ),
          const SizedBox(height: 12),
          _AgendaSaveButton(label: text.saveNote, onTap: _save),
        ],
      ),
    );
  }
}

class _AgendaChecklistSheet extends StatefulWidget {
  final DateTime selectedDate;
  final CalendarChecklistRecord? checklist;

  const _AgendaChecklistSheet({required this.selectedDate, this.checklist});

  @override
  State<_AgendaChecklistSheet> createState() => _AgendaChecklistSheetState();
}

class _AgendaChecklistSheetState extends State<_AgendaChecklistSheet> {
  late final TextEditingController _titleCtrl;
  late final List<TextEditingController> _itemCtrls;

  @override
  void initState() {
    super.initState();
    final checklist = widget.checklist;
    _titleCtrl = TextEditingController(text: checklist?.title ?? '');
    _itemCtrls = checklist == null || checklist.items.isEmpty
        ? [TextEditingController()]
        : checklist.items
              .map((item) => TextEditingController(text: item.text))
              .toList();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    for (final controller in _itemCtrls) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final text = AppText.read(context);
    final items = _itemCtrls
        .map((controller) => controller.text.trim())
        .where((value) => value.isNotEmpty)
        .toList();
    if (items.isEmpty) {
      _showCdbNotice(context, text.checklistItemRequired);
      return;
    }

    final store = context.read<AppStore>();
    final checklist = widget.checklist;
    if (checklist == null) {
      await store.createCalendarChecklist(
        title: _titleCtrl.text.trim(),
        checklistDate: widget.selectedDate,
        items: items,
      );
    } else {
      final updatedItems = <CalendarChecklistItemRecord>[];
      for (var i = 0; i < items.length; i++) {
        final existing = i < checklist.items.length ? checklist.items[i] : null;
        updatedItems.add(
          existing == null
              ? CalendarChecklistItemRecord(
                  id: '${DateTime.now().microsecondsSinceEpoch}_$i',
                  text: items[i],
                  isCompleted: false,
                )
              : existing.copyWith(text: items[i]),
        );
      }
      await store.updateCalendarChecklist(
        checklistId: checklist.id,
        title: _titleCtrl.text.trim(),
        items: updatedItems,
      );
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return _AgendaFormShell(
      title: text.addChecklist,
      icon: Icons.checklist,
      child: Column(
        children: [
          TextField(
            controller: _titleCtrl,
            decoration: _fieldDecoration(
              context: context,
              label: text.checklistTitle,
            ),
          ),
          const SizedBox(height: 12),
          _Label(text.checklistItems),
          const SizedBox(height: 8),
          for (var i = 0; i < _itemCtrls.length; i++) ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _itemCtrls[i],
                    decoration: _fieldDecoration(
                      context: context,
                      label: '${text.checklistItems} ${i + 1}',
                      hint: text.checklistItemHint,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _itemCtrls.length == 1
                      ? null
                      : () {
                          setState(() {
                            final controller = _itemCtrls.removeAt(i);
                            controller.dispose();
                          });
                        },
                  icon: const Icon(Icons.remove_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                setState(() => _itemCtrls.add(TextEditingController()));
              },
              icon: const Icon(Icons.add),
              label: Text(text.checklistItemHint),
            ),
          ),
          const SizedBox(height: 8),
          _AgendaSaveButton(label: text.saveChecklist, onTap: _save),
          if (widget.checklist != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () async {
                await context.read<AppStore>().deleteCalendarChecklist(
                  widget.checklist!.id,
                );
                if (!context.mounted) return;
                Navigator.pop(context, true);
              },
              icon: const Icon(Icons.delete_outline),
              label: Text(text.delete),
            ),
          ],
        ],
      ),
    );
  }
}

class _AgendaFormShell extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _AgendaFormShell({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: CdbColors.panelOf(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(
          _cdbPagePadding(context),
          12,
          _cdbPagePadding(context),
          MediaQuery.of(context).viewInsets.bottom + _cdbPagePadding(context),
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
                  children: [
                    Icon(icon, color: CdbColors.brand),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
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
                const SizedBox(height: 12),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AgendaPickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _AgendaPickerTile({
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: CdbColors.fieldOf(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: CdbColors.lineOf(context)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: CdbColors.textMutedOf(context)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: CdbColors.textStrongOf(context),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AgendaSaveButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _AgendaSaveButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          backgroundColor: CdbColors.brand,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
      ),
    );
  }
}
