import 'package:flutter/foundation.dart';

import '../data/database/local_storage_service.dart';
import '../models/calendar_record.dart';
import '../models/catalog_item_record.dart';
import '../models/debt_record.dart';
import '../models/movement_record.dart';
import '../models/profile_settings.dart';
import '../models/savings_plan_record.dart';
import '../models/statement_report.dart';
import '../services/reminder_notification_service.dart';
import '../utils/money_format.dart';

class PeriodExpenseItem {
  final String id;
  final MovementType type;
  final String concept;
  final String person;
  final double amount;
  final DateTime date;
  final String? relatedId;
  final bool isEditable;

  const PeriodExpenseItem({
    required this.id,
    required this.type,
    required this.concept,
    required this.person,
    required this.amount,
    required this.date,
    this.relatedId,
    required this.isEditable,
  });
}

class ScheduledDebtAgendaItem {
  final String id;
  final DebtKind kind;
  final String concept;
  final String person;
  final double amount;
  final DateTime dueDate;
  final String debtId;
  final String chargeId;
  final double pendingAmount;

  const ScheduledDebtAgendaItem({
    required this.id,
    required this.kind,
    required this.concept,
    required this.person,
    required this.amount,
    required this.dueDate,
    required this.debtId,
    required this.chargeId,
    required this.pendingAmount,
  });
}

class AppStore extends ChangeNotifier {
  AppStore({
    LocalStorageService? storage,
    ReminderNotificationService? notificationService,
  }) : _storage = storage ?? LocalStorageService(),
       _notificationService =
           notificationService ??
           (storage == null
               ? LocalReminderNotificationService()
               : const NoopReminderNotificationService()) {
    _initialize();
  }

  final LocalStorageService _storage;
  final ReminderNotificationService _notificationService;
  final List<MovementRecord> _movements = [];
  final List<DebtRecord> _debts = [];
  final List<SavingsPlanRecord> _savingsPlans = [];
  final List<CalendarEventRecord> _calendarEvents = [];
  final List<CalendarNoteRecord> _calendarNotes = [];
  final List<CalendarChecklistRecord> _calendarChecklists = [];
  final List<CatalogItemRecord> _catalogItems = [];

  bool _isInitialized = false;
  bool _isSaving = false;

  ProfileSettings _profile = ProfileSettings(
    name: ProfileSettings.defaultName,
    language: ProfileSettings.spanish,
    themeMode: ProfileSettings.themeSystem,
    currencyCode: CdbCurrencies.defaultCode,
  );

  bool get isInitialized => _isInitialized;
  bool get isSaving => _isSaving;

  List<MovementRecord> get movements => List.unmodifiable(_movements);
  List<DebtRecord> get debts => List.unmodifiable(_debts);
  List<SavingsPlanRecord> get savingsPlans => List.unmodifiable(_savingsPlans);
  List<CalendarEventRecord> get calendarEvents =>
      List.unmodifiable(_calendarEvents);
  List<CalendarNoteRecord> get calendarNotes =>
      List.unmodifiable(_calendarNotes);
  List<CalendarChecklistRecord> get calendarChecklists =>
      List.unmodifiable(_calendarChecklists);
  List<CatalogItemRecord> get catalogItems => List.unmodifiable(_catalogItems);
  ProfileSettings get profile => _profile;

  void _setProfile(ProfileSettings profile) {
    _profile = profile;
    CdbCurrencies.setCurrent(profile.currencyCode);
  }

  String _id() => DateTime.now().microsecondsSinceEpoch.toString();

  int _debtIndexById(String debtId) => _debts.indexWhere((d) => d.id == debtId);

  List<ScheduledPaymentRecord> _buildMonthlyPaymentPlan({
    required double amount,
    required DateTime firstDueDate,
    required int installments,
  }) {
    final count = installments <= 0 ? 1 : installments;
    final totalCents = (amount * 100).round();
    final baseCents = totalCents ~/ count;
    final remainderCents = totalCents - (baseCents * count);

    return List.generate(count, (index) {
      final isLast = index == count - 1;
      final cents = baseCents + (isLast ? remainderCents : 0);
      return ScheduledPaymentRecord(
        id: _id(),
        amount: cents / 100,
        dueDate: DateTime(
          firstDueDate.year,
          firstDueDate.month + index,
          firstDueDate.day,
        ),
      );
    });
  }

  DebtChargeRecord _buildDebtCharge({
    required String id,
    required String concept,
    required double amount,
    required DateTime date,
    required DateTime nextDueDate,
    required int installments,
    List<ScheduledPaymentRecord>? paymentPlan,
  }) {
    return DebtChargeRecord(
      id: id,
      concept: concept,
      amount: amount,
      date: date,
      paymentPlan: paymentPlan == null || paymentPlan.isEmpty
          ? _buildMonthlyPaymentPlan(
              amount: amount,
              firstDueDate: nextDueDate,
              installments: installments,
            )
          : paymentPlan,
    );
  }

  void _recalculateDebtPlanSummary(DebtRecord debt) {
    if (debt.charges.isEmpty) return;

    debt.totalInstallments = debt.scheduledInstallments;

    var nextDueDate = debt.charges.first.firstDueDate;
    for (final charge in debt.charges.skip(1)) {
      if (charge.firstDueDate.isBefore(nextDueDate)) {
        nextDueDate = charge.firstDueDate;
      }
    }
    debt.nextDueDate = nextDueDate;
  }

  bool _isLinkedDebtMovement(MovementRecord movement) {
    return movement.type == MovementType.saleCredit ||
        movement.type == MovementType.receivableCreated ||
        movement.type == MovementType.expenseCredit ||
        movement.type == MovementType.debtPaymentReceived ||
        movement.type == MovementType.payablePaymentMade;
  }

  bool _isRealIncomeMovement(MovementType type) {
    return type == MovementType.saleCash ||
        type == MovementType.incomeDaily ||
        type == MovementType.incomeOther ||
        type == MovementType.debtPaymentReceived;
  }

  bool _isReceivableOriginMovement(MovementType type) {
    return type == MovementType.saleCredit ||
        type == MovementType.receivableCreated;
  }

  bool _isDebtOriginMovement(MovementType type) {
    return _isReceivableOriginMovement(type) ||
        type == MovementType.expenseCredit;
  }

  bool _isSaleMovement(MovementType type) {
    return type == MovementType.saleCash || type == MovementType.saleCredit;
  }

  void _adjustDebtTotal(String debtId, double delta) {
    final debtIndex = _debtIndexById(debtId);
    if (debtIndex == -1) return;

    final debt = _debts[debtIndex];
    debt.totalAmount += delta;

    if (debt.totalAmount < debt.paidAmount) {
      debt.totalAmount = debt.paidAmount;
    }
  }

  void _removeDebtCharge(String debtId, String chargeId) {
    final debtIndex = _debtIndexById(debtId);
    if (debtIndex == -1) return;

    final debt = _debts[debtIndex];
    debt.charges.removeWhere((charge) => charge.id == chargeId);
    _recalculateDebtPlanSummary(debt);
  }

  void _removeDebtAndRelatedData(String debtId) {
    _debts.removeWhere((d) => d.id == debtId);
    _movements.removeWhere(
      (m) => _isLinkedDebtMovement(m) && m.relatedId == debtId,
    );
  }

  Future<void> _initialize() async {
    final state = await _storage.loadState();

    _movements
      ..clear()
      ..addAll(state.movements);
    _debts
      ..clear()
      ..addAll(state.debts);
    _savingsPlans
      ..clear()
      ..addAll(state.savingsPlans);
    _calendarEvents
      ..clear()
      ..addAll(state.calendarEvents);
    _calendarNotes
      ..clear()
      ..addAll(state.calendarNotes);
    _calendarChecklists
      ..clear()
      ..addAll(state.calendarChecklists);
    _catalogItems
      ..clear()
      ..addAll(state.catalogItems);
    _setProfile(state.profile);

    _isInitialized = true;
    notifyListeners();
    await _syncNotifications();
  }

  Future<void> _persist() async {
    _isSaving = true;
    notifyListeners();

    await _storage.saveState(
      movements: _movements,
      debts: _debts,
      savingsPlans: _savingsPlans,
      calendarEvents: _calendarEvents,
      calendarNotes: _calendarNotes,
      calendarChecklists: _calendarChecklists,
      catalogItems: _catalogItems,
      profile: _profile,
    );

    _isSaving = false;
    notifyListeners();
    await _syncNotifications();
  }

  PersistedAppState exportState() {
    return PersistedAppState(
      movements: List<MovementRecord>.from(_movements),
      debts: List<DebtRecord>.from(_debts),
      savingsPlans: List<SavingsPlanRecord>.from(_savingsPlans),
      calendarEvents: List<CalendarEventRecord>.from(_calendarEvents),
      calendarNotes: List<CalendarNoteRecord>.from(_calendarNotes),
      calendarChecklists: List<CalendarChecklistRecord>.from(
        _calendarChecklists,
      ),
      catalogItems: List<CatalogItemRecord>.from(_catalogItems),
      profile: _profile,
    );
  }

  Future<void> replaceState(PersistedAppState state) async {
    _movements
      ..clear()
      ..addAll(state.movements);
    _debts
      ..clear()
      ..addAll(state.debts);
    _savingsPlans
      ..clear()
      ..addAll(state.savingsPlans);
    _calendarEvents
      ..clear()
      ..addAll(state.calendarEvents);
    _calendarNotes
      ..clear()
      ..addAll(state.calendarNotes);
    _calendarChecklists
      ..clear()
      ..addAll(state.calendarChecklists);
    _catalogItems
      ..clear()
      ..addAll(state.catalogItems);
    _setProfile(state.profile);

    notifyListeners();
    await _persist();
  }

  Future<void> _syncNotifications() async {
    try {
      await _notificationService.syncReminders(
        debts: List.unmodifiable(_debts),
        calendarEvents: List.unmodifiable(_calendarEvents),
        isEnglish: _profile.isEnglish,
      );
    } catch (error) {
      if (kDebugMode) {
        debugPrint('REMINDER NOTIFICATION ERROR: $error');
      }
    }
  }

  Future<void> seedDemoData() async {
    if (_movements.isNotEmpty ||
        _debts.isNotEmpty ||
        _savingsPlans.isNotEmpty) {
      return;
    }

    _movements.addAll([
      MovementRecord(
        id: _id(),
        type: MovementType.incomeDaily,
        concept: 'Venta del día',
        person: 'Mostrador',
        amount: 1250,
        date: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      MovementRecord(
        id: _id(),
        type: MovementType.incomeOther,
        concept: 'Cobro parcial',
        person: 'Juan Pérez',
        amount: 800,
        date: DateTime.now().subtract(const Duration(days: 1)),
      ),
      MovementRecord(
        id: _id(),
        type: MovementType.expenseCash,
        concept: 'Papelería',
        person: 'Proveedor local',
        amount: 280,
        date: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      MovementRecord(
        id: _id(),
        type: MovementType.expenseCredit,
        concept: 'Compra a crédito',
        person: 'Tarjeta BBVA',
        amount: 450,
        date: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ]);

    _debts.addAll([
      DebtRecord(
        id: 'cxc_1',
        kind: DebtKind.receivable,
        person: 'Juan Pérez',
        concept: 'Venta de producto',
        totalAmount: 4200,
        nextDueDate: DateTime.now().add(const Duration(days: 10)),
        totalInstallments: 4,
        charges: [
          _buildDebtCharge(
            id: _id(),
            concept: 'Venta de producto',
            amount: 4200,
            date: DateTime.now().subtract(const Duration(days: 4)),
            nextDueDate: DateTime.now().add(const Duration(days: 10)),
            installments: 4,
          ),
        ],
        payments: [
          PaymentRecord(
            id: _id(),
            amount: 1000,
            date: DateTime.now().subtract(const Duration(days: 4)),
          ),
        ],
      ),
      DebtRecord(
        id: 'cxp_1',
        kind: DebtKind.payable,
        person: 'Tarjeta BBVA',
        concept: 'Laptop',
        totalAmount: 6000,
        nextDueDate: DateTime.now().add(const Duration(days: 20)),
        totalInstallments: 12,
        charges: [
          _buildDebtCharge(
            id: _id(),
            concept: 'Laptop',
            amount: 6000,
            date: DateTime.now().subtract(const Duration(days: 15)),
            nextDueDate: DateTime.now().add(const Duration(days: 20)),
            installments: 12,
          ),
        ],
        payments: [
          PaymentRecord(
            id: _id(),
            amount: 500,
            date: DateTime.now().subtract(const Duration(days: 15)),
          ),
        ],
      ),
    ]);

    _savingsPlans.add(
      SavingsPlanRecord(
        id: 'sav_1',
        title: 'Laptop nueva',
        targetAmount: 18000,
        targetDate: DateTime.now().add(const Duration(days: 120)),
        contributions: [
          SavingsContributionRecord(
            id: _id(),
            amount: 2500,
            date: DateTime.now().subtract(const Duration(days: 20)),
            note: 'Primer ahorro',
          ),
        ],
      ),
    );

    notifyListeners();
    await _persist();
  }

  Future<void> registerIncome({
    required bool isDaily,
    required double amount,
    required String concept,
    required String person,
    required DateTime date,
  }) async {
    _movements.add(
      MovementRecord(
        id: _id(),
        type: isDaily ? MovementType.incomeDaily : MovementType.incomeOther,
        concept: concept,
        person: person,
        amount: amount,
        date: date,
      ),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> registerSale({
    required bool isCredit,
    required double amount,
    required String concept,
    required String customer,
    required DateTime date,
    DateTime? nextDueDate,
    int installments = 1,
  }) async {
    final effectiveConcept = concept.trim().isEmpty ? 'Venta' : concept.trim();
    final effectiveCustomer = customer.trim().isEmpty
        ? effectiveConcept
        : customer.trim();

    if (isCredit) {
      await createReceivable(
        amount: amount,
        concept: effectiveConcept,
        debtor: effectiveCustomer,
        date: date,
        nextDueDate: nextDueDate ?? date.add(const Duration(days: 30)),
        installments: installments <= 0 ? 1 : installments,
        originType: MovementType.saleCredit,
      );
      return;
    }

    _movements.add(
      MovementRecord(
        id: _id(),
        type: MovementType.saleCash,
        concept: effectiveConcept,
        person: effectiveCustomer,
        amount: amount,
        date: date,
      ),
    );
    notifyListeners();
    await _persist();
  }

  List<CatalogItemRecord> catalogItemsSorted({bool activeOnly = false}) {
    final list = _catalogItems
        .where((item) => !activeOnly || item.isActive)
        .toList();
    list.sort((a, b) {
      if (a.isActive != b.isActive) {
        return a.isActive ? -1 : 1;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return list;
  }

  int get activeCatalogItemCount =>
      _catalogItems.where((item) => item.isActive).length;

  int get catalogProductCount => _catalogItems
      .where((item) => item.type == CatalogItemType.product && item.isActive)
      .length;

  int get catalogServiceCount => _catalogItems
      .where((item) => item.type == CatalogItemType.service && item.isActive)
      .length;

  Future<void> createCatalogItem({
    required CatalogItemType type,
    required String name,
    required double price,
    String description = '',
    String unit = '',
    bool isActive = true,
    String? imagePath,
  }) async {
    final now = DateTime.now();
    _catalogItems.add(
      CatalogItemRecord(
        id: _id(),
        type: type,
        name: name.trim(),
        price: price,
        description: description.trim(),
        unit: unit.trim(),
        isActive: isActive,
        createdAt: now,
        updatedAt: now,
        imagePath: imagePath,
      ),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> updateCatalogItem({
    required String itemId,
    required CatalogItemType type,
    required String name,
    required double price,
    String description = '',
    String unit = '',
    required bool isActive,
    String? imagePath,
  }) async {
    final index = _catalogItems.indexWhere((item) => item.id == itemId);
    if (index == -1) return;

    _catalogItems[index] = _catalogItems[index].copyWith(
      type: type,
      name: name.trim(),
      price: price,
      description: description.trim(),
      unit: unit.trim(),
      isActive: isActive,
      updatedAt: DateTime.now(),
      imagePath: imagePath,
      clearImagePath: imagePath == null,
    );
    notifyListeners();
    await _persist();
  }

  Future<void> setCatalogItemActive({
    required String itemId,
    required bool isActive,
  }) async {
    final index = _catalogItems.indexWhere((item) => item.id == itemId);
    if (index == -1) return;

    _catalogItems[index] = _catalogItems[index].copyWith(
      isActive: isActive,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> deleteCatalogItem(String itemId) async {
    _catalogItems.removeWhere((item) => item.id == itemId);
    notifyListeners();
    await _persist();
  }

  Future<void> registerExpense({
    required bool isCash,
    required double amount,
    required String concept,
    required String person,
    required DateTime date,
    String? payableDebtId,
    DateTime? nextDueDate,
    int installments = 1,
    List<ScheduledPaymentRecord>? paymentPlan,
  }) async {
    final chargeId = !isCash && payableDebtId != null ? _id() : null;

    _movements.add(
      MovementRecord(
        id: _id(),
        type: isCash ? MovementType.expenseCash : MovementType.expenseCredit,
        concept: concept,
        person: person,
        amount: amount,
        date: date,
        relatedId: payableDebtId,
        debtChargeId: chargeId,
      ),
    );

    if (!isCash && payableDebtId != null) {
      final index = _debts.indexWhere((d) => d.id == payableDebtId);
      if (index != -1) {
        final debt = _debts[index];
        debt.totalAmount += amount;
        debt.charges.add(
          _buildDebtCharge(
            id: chargeId!,
            concept: concept,
            amount: amount,
            date: date,
            nextDueDate: nextDueDate ?? date.add(const Duration(days: 30)),
            installments: installments,
            paymentPlan: paymentPlan,
          ),
        );
        _recalculateDebtPlanSummary(debt);
      }
    }

    notifyListeners();
    await _persist();
  }

  Future<void> createReceivable({
    required double amount,
    required String concept,
    required String debtor,
    required DateTime date,
    required DateTime nextDueDate,
    required int installments,
    String? receivableDebtId,
    List<ScheduledPaymentRecord>? paymentPlan,
    MovementType originType = MovementType.receivableCreated,
  }) async {
    String debtId;
    final chargeId = _id();

    if (receivableDebtId != null && receivableDebtId.isNotEmpty) {
      final index = _debts.indexWhere(
        (d) => d.id == receivableDebtId && d.kind == DebtKind.receivable,
      );

      if (index != -1) {
        final debt = _debts[index];
        debt.totalAmount += amount;
        debt.nextDueDate = nextDueDate;
        debt.charges.add(
          _buildDebtCharge(
            id: chargeId,
            concept: concept,
            amount: amount,
            date: date,
            nextDueDate: nextDueDate,
            installments: installments,
            paymentPlan: paymentPlan,
          ),
        );
        _recalculateDebtPlanSummary(debt);

        debtId = debt.id;
      } else {
        debtId = _id();

        _debts.add(
          DebtRecord(
            id: debtId,
            kind: DebtKind.receivable,
            person: debtor,
            concept: concept,
            totalAmount: amount,
            nextDueDate: nextDueDate,
            totalInstallments: installments,
            charges: [
              _buildDebtCharge(
                id: chargeId,
                concept: concept,
                amount: amount,
                date: date,
                nextDueDate: nextDueDate,
                installments: installments,
                paymentPlan: paymentPlan,
              ),
            ],
          ),
        );
      }
    } else {
      debtId = _id();

      _debts.add(
        DebtRecord(
          id: debtId,
          kind: DebtKind.receivable,
          person: debtor,
          concept: concept,
          totalAmount: amount,
          nextDueDate: nextDueDate,
          totalInstallments: installments,
          charges: [
            _buildDebtCharge(
              id: chargeId,
              concept: concept,
              amount: amount,
              date: date,
              nextDueDate: nextDueDate,
              installments: installments,
              paymentPlan: paymentPlan,
            ),
          ],
        ),
      );
    }

    _movements.add(
      MovementRecord(
        id: _id(),
        type: originType,
        concept: concept,
        person: debtor,
        amount: amount,
        date: date,
        relatedId: debtId,
        debtChargeId: chargeId,
      ),
    );

    notifyListeners();
    await _persist();
  }

  Future<void> applyDebtPayment({
    required String debtId,
    required double amount,
    required DateTime date,
    String? note,
    List<PaymentAllocationRecord>? allocations,
  }) async {
    final index = _debts.indexWhere((d) => d.id == debtId);
    if (index == -1) return;

    final debt = _debts[index];

    final paymentId = _id();
    final paymentNumber = debt.payments.length + 1;

    final effectiveAllocations = allocations == null || allocations.isEmpty
        ? _defaultPaymentAllocations(debt: debt, amount: amount)
        : allocations;

    debt.payments.add(
      PaymentRecord(
        id: paymentId,
        amount: amount,
        date: date,
        note: note,
        allocations: effectiveAllocations,
      ),
    );

    final paymentConcept = (note != null && note.trim().isNotEmpty)
        ? note.trim()
        : debt.kind == DebtKind.receivable
        ? 'Cobro $paymentNumber'
        : 'Pago $paymentNumber';

    final allocationNote = _paymentAllocationNote(debt, effectiveAllocations);
    final movementNote = [
      if (note != null && note.trim().isNotEmpty) note.trim(),
      if (allocationNote.isNotEmpty) allocationNote,
    ].join(' · ');

    _movements.add(
      MovementRecord(
        id: _id(),
        type: debt.kind == DebtKind.receivable
            ? MovementType.debtPaymentReceived
            : MovementType.payablePaymentMade,
        concept: paymentConcept,
        person: debt.person,
        amount: amount,
        date: date,
        relatedId: debt.id,
        note: movementNote.isEmpty ? null : movementNote,
      ),
    );

    notifyListeners();
    await _persist();
  }

  List<PaymentAllocationRecord> _defaultPaymentAllocations({
    required DebtRecord debt,
    required double amount,
  }) {
    var remaining = amount;
    final allocations = <PaymentAllocationRecord>[];

    for (final charge in debt.charges) {
      if (remaining <= 0) break;

      final pending = debt.pendingAmountForCharge(charge.id);
      if (pending <= 0) continue;

      final applied = remaining < pending ? remaining : pending;
      allocations.add(
        PaymentAllocationRecord(chargeId: charge.id, amount: applied),
      );
      remaining -= applied;
    }

    return allocations;
  }

  String _paymentAllocationNote(
    DebtRecord debt,
    List<PaymentAllocationRecord> allocations,
  ) {
    final parts = <String>[];

    for (final allocation in allocations) {
      final matches = debt.charges
          .where((charge) => charge.id == allocation.chargeId)
          .toList();
      if (matches.isEmpty) continue;

      parts.add(
        '${matches.first.concept}: ${allocation.amount.toStringAsFixed(2)}',
      );
    }

    return parts.isEmpty ? '' : 'Asignado a ${parts.join(', ')}';
  }

  Future<void> addSavingsContribution({
    required String planId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    final index = _savingsPlans.indexWhere((p) => p.id == planId);
    if (index == -1) return;

    _savingsPlans[index].contributions.add(
      SavingsContributionRecord(
        id: _id(),
        amount: amount,
        date: date,
        note: note,
      ),
    );

    _movements.add(
      MovementRecord(
        id: _id(),
        type: MovementType.savingContribution,
        concept: _savingsPlans[index].title,
        person: 'Ahorro',
        amount: amount,
        date: date,
        relatedId: planId,
        note: note,
      ),
    );

    notifyListeners();
    await _persist();
  }

  Future<void> updateProfile({
    required String name,
    required String language,
    required String themeMode,
    required String currencyCode,
  }) async {
    _setProfile(
      ProfileSettings(
        name: name,
        language: ProfileSettings.normalizeLanguage(language),
        themeMode: ProfileSettings.normalizeThemeMode(themeMode),
        currencyCode: ProfileSettings.normalizeCurrencyCode(currencyCode),
      ),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> clearIncomeHistory() async {
    _movements.removeWhere(
      (m) =>
          m.type == MovementType.saleCash ||
          m.type == MovementType.incomeDaily ||
          m.type == MovementType.incomeOther,
    );

    notifyListeners();
    await _persist();
  }

  Future<void> clearCashExpenseHistory() async {
    _movements.removeWhere((m) => m.type == MovementType.expenseCash);

    notifyListeners();
    await _persist();
  }

  Future<void> clearReceivableHistory() async {
    final receivableIds = _debts
        .where((d) => d.kind == DebtKind.receivable)
        .map((d) => d.id)
        .toSet();

    _debts.removeWhere((d) => d.kind == DebtKind.receivable);
    _movements.removeWhere(
      (m) =>
          _isReceivableOriginMovement(m.type) ||
          m.type == MovementType.debtPaymentReceived ||
          (m.relatedId != null && receivableIds.contains(m.relatedId)),
    );

    notifyListeners();
    await _persist();
  }

  Future<void> clearPayableHistory() async {
    final payableIds = _debts
        .where((d) => d.kind == DebtKind.payable)
        .map((d) => d.id)
        .toSet();

    _debts.removeWhere((d) => d.kind == DebtKind.payable);
    _movements.removeWhere(
      (m) =>
          m.type == MovementType.expenseCredit ||
          m.type == MovementType.payablePaymentMade ||
          (m.relatedId != null && payableIds.contains(m.relatedId)),
    );

    notifyListeners();
    await _persist();
  }

  Future<void> clearAllData() async {
    _movements.clear();
    _debts.clear();
    _savingsPlans.clear();

    notifyListeners();
    await _persist();
  }

  double get totalReceivablePending {
    double total = 0;
    for (final d in _debts.where((e) => e.kind == DebtKind.receivable)) {
      total += d.pendingAmount;
    }
    return total;
  }

  double get totalPayablePending {
    double total = 0;
    for (final d in _debts.where((e) => e.kind == DebtKind.payable)) {
      total += d.pendingAmount;
    }
    return total;
  }

  double get totalSaved {
    double total = 0;
    for (final p in _savingsPlans) {
      total += p.savedAmount;
    }
    return total;
  }

  double get totalIncome {
    double total = 0;
    for (final m in _movements) {
      if (_isRealIncomeMovement(m.type)) {
        total += m.amount;
      }
    }
    return total;
  }

  double get totalExpense {
    double total = 0;
    for (final m in _movements) {
      if (m.type == MovementType.expenseCash) {
        total += m.amount;
      }
    }
    for (final debt in _debts.where((d) => d.kind == DebtKind.payable)) {
      for (final charge in debt.charges) {
        for (final installment in charge.paymentPlan) {
          total += installment.amount;
        }
      }
    }
    return total;
  }

  double get estimatedProfit => totalIncome - totalExpense;

  List<MovementRecord> get incomeDailyItems {
    final list = _movements
        .where(
          (m) =>
              m.type == MovementType.saleCash ||
              m.type == MovementType.incomeDaily,
        )
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<MovementRecord> get incomeOtherItems {
    final list = _movements
        .where(
          (m) =>
              m.type == MovementType.incomeOther ||
              m.type == MovementType.debtPaymentReceived,
        )
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<MovementRecord> get expenseCashItems {
    final list = _movements
        .where((m) => m.type == MovementType.expenseCash)
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<MovementRecord> get expenseCreditItems {
    final list = _movements
        .where((m) => m.type == MovementType.expenseCredit)
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<DebtRecord> get receivables =>
      _debts.where((d) => d.kind == DebtKind.receivable).toList();

  List<DebtRecord> get payables =>
      _debts.where((d) => d.kind == DebtKind.payable).toList();

  List<CalendarEventRecord> calendarEventsForDay(DateTime day) {
    final list = _calendarEvents
        .where((event) => _isSameDay(event.eventDate, day))
        .toList();
    list.sort((a, b) {
      final aTime = a.eventTime ?? a.eventDate;
      final bTime = b.eventTime ?? b.eventDate;
      return aTime.compareTo(bTime);
    });
    return list;
  }

  List<CalendarNoteRecord> calendarNotesForDay(DateTime day) {
    final list = _calendarNotes
        .where((note) => _isSameDay(note.noteDate, day))
        .toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  List<CalendarChecklistRecord> calendarChecklistsForDay(DateTime day) {
    final list = _calendarChecklists
        .where((checklist) => _isSameDay(checklist.checklistDate, day))
        .toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  bool hasCalendarActivity(DateTime day) {
    if (_calendarEvents.any((event) => _isSameDay(event.eventDate, day))) {
      return true;
    }
    if (_calendarNotes.any((note) => _isSameDay(note.noteDate, day))) {
      return true;
    }
    if (_calendarChecklists.any(
      (checklist) => _isSameDay(checklist.checklistDate, day),
    )) {
      return true;
    }
    if (_movements.any((movement) => _isSameDay(movement.date, day))) {
      return true;
    }
    for (final debt in _debts) {
      for (final charge in debt.charges) {
        if (charge.paymentPlan.any((p) => _isSameDay(p.dueDate, day))) {
          return true;
        }
      }
    }
    return false;
  }

  bool hasCalendarActivityInMonth(DateTime month) {
    bool sameMonth(DateTime date) => _isSameMonth(date, month);

    if (_calendarEvents.any((event) => sameMonth(event.eventDate))) {
      return true;
    }
    if (_calendarNotes.any((note) => sameMonth(note.noteDate))) {
      return true;
    }
    if (_calendarChecklists.any(
      (checklist) => sameMonth(checklist.checklistDate),
    )) {
      return true;
    }
    if (_movements.any((movement) => sameMonth(movement.date))) {
      return true;
    }
    for (final debt in _debts) {
      for (final charge in debt.charges) {
        if (charge.paymentPlan.any((p) => sameMonth(p.dueDate))) {
          return true;
        }
      }
    }
    return false;
  }

  Future<void> createCalendarEvent({
    required String title,
    required String description,
    required DateTime eventDate,
    DateTime? eventTime,
    required bool notificationEnabled,
  }) async {
    final now = DateTime.now();
    _calendarEvents.add(
      CalendarEventRecord(
        id: _id(),
        title: title,
        description: description,
        eventDate: DateTime(eventDate.year, eventDate.month, eventDate.day),
        eventTime: eventTime,
        notificationEnabled: notificationEnabled,
        createdAt: now,
        updatedAt: now,
      ),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> updateCalendarEvent({
    required String eventId,
    required String title,
    required String description,
    required DateTime eventDate,
    DateTime? eventTime,
    required bool notificationEnabled,
  }) async {
    final index = _calendarEvents.indexWhere((event) => event.id == eventId);
    if (index == -1) return;

    _calendarEvents[index] = _calendarEvents[index].copyWith(
      title: title,
      description: description,
      eventDate: DateTime(eventDate.year, eventDate.month, eventDate.day),
      eventTime: eventTime,
      clearEventTime: eventTime == null,
      notificationEnabled: notificationEnabled,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> deleteCalendarEvent(String eventId) async {
    _calendarEvents.removeWhere((event) => event.id == eventId);
    notifyListeners();
    await _persist();
  }

  Future<void> createCalendarNote({
    required String title,
    required String content,
    required DateTime noteDate,
  }) async {
    final now = DateTime.now();
    _calendarNotes.add(
      CalendarNoteRecord(
        id: _id(),
        title: title,
        content: content,
        noteDate: DateTime(noteDate.year, noteDate.month, noteDate.day),
        createdAt: now,
        updatedAt: now,
      ),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> updateCalendarNote({
    required String noteId,
    required String title,
    required String content,
  }) async {
    final index = _calendarNotes.indexWhere((note) => note.id == noteId);
    if (index == -1) return;

    _calendarNotes[index] = _calendarNotes[index].copyWith(
      title: title,
      content: content,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> deleteCalendarNote(String noteId) async {
    _calendarNotes.removeWhere((note) => note.id == noteId);
    notifyListeners();
    await _persist();
  }

  Future<void> createCalendarChecklist({
    required String title,
    required DateTime checklistDate,
    required List<String> items,
  }) async {
    final now = DateTime.now();
    _calendarChecklists.add(
      CalendarChecklistRecord(
        id: _id(),
        title: title,
        checklistDate: DateTime(
          checklistDate.year,
          checklistDate.month,
          checklistDate.day,
        ),
        items: List.generate(
          items.length,
          (index) => CalendarChecklistItemRecord(
            id: '${_id()}_$index',
            text: items[index],
            isCompleted: false,
          ),
        ),
        createdAt: now,
        updatedAt: now,
      ),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> updateCalendarChecklist({
    required String checklistId,
    required String title,
    required List<CalendarChecklistItemRecord> items,
  }) async {
    final index = _calendarChecklists.indexWhere(
      (checklist) => checklist.id == checklistId,
    );
    if (index == -1) return;

    _calendarChecklists[index] = _calendarChecklists[index].copyWith(
      title: title,
      items: items,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> toggleCalendarChecklistItem({
    required String checklistId,
    required int itemIndex,
    required bool isCompleted,
  }) async {
    final index = _calendarChecklists.indexWhere(
      (checklist) => checklist.id == checklistId,
    );
    if (index == -1) return;

    final checklist = _calendarChecklists[index];
    if (itemIndex < 0 || itemIndex >= checklist.items.length) return;

    final updatedItems = List<CalendarChecklistItemRecord>.from(
      checklist.items,
    );
    updatedItems[itemIndex] = updatedItems[itemIndex].copyWith(
      isCompleted: isCompleted,
    );

    _calendarChecklists[index] = checklist.copyWith(
      items: updatedItems,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> deleteCalendarChecklist(String checklistId) async {
    _calendarChecklists.removeWhere((checklist) => checklist.id == checklistId);
    notifyListeners();
    await _persist();
  }

  bool _isSameMonth(DateTime a, DateTime month) {
    return a.year == month.year && a.month == month.month;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isWithinRange(DateTime date, DateTime from, DateTime to) {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day, 23, 59, 59, 999);
    return !date.isBefore(start) && !date.isAfter(end);
  }

  DateTime? _firstInstallmentDateInRange(
    DebtChargeRecord charge,
    DateTime from,
    DateTime to,
  ) {
    DateTime? selected;
    for (final installment in charge.paymentPlan) {
      if (!_isWithinRange(installment.dueDate, from, to)) continue;
      if (selected == null || installment.dueDate.isBefore(selected)) {
        selected = installment.dueDate;
      }
    }
    return selected;
  }

  String _statementTypeLabel(MovementType type, {required bool english}) {
    switch (type) {
      case MovementType.saleCash:
        return english ? 'Cash sale' : 'Venta de contado';
      case MovementType.saleCredit:
        return english ? 'Credit sale' : 'Venta a crédito';
      case MovementType.incomeDaily:
        return english ? 'Daily income' : 'Ingreso del día';
      case MovementType.incomeOther:
        return english ? 'Other income' : 'Otro ingreso';
      case MovementType.expenseCash:
        return english ? 'Cash expense' : 'Gasto contado';
      case MovementType.expenseCredit:
        return english ? 'Payable created' : 'Cuenta por pagar creada';
      case MovementType.receivableCreated:
        return english ? 'Receivable' : 'Cuenta por cobrar';
      case MovementType.debtPaymentReceived:
        return english ? 'Payment received' : 'Cobro recibido';
      case MovementType.payableCreated:
        return english ? 'Payable' : 'Cuenta por pagar';
      case MovementType.payablePaymentMade:
        return english ? 'Payment made' : 'Pago realizado';
      case MovementType.savingContribution:
        return english ? 'Savings contribution' : 'Aportación ahorro';
    }
  }

  StatementItemDirection _statementDirection(MovementType type) {
    switch (type) {
      case MovementType.saleCash:
      case MovementType.incomeDaily:
      case MovementType.incomeOther:
      case MovementType.debtPaymentReceived:
        return StatementItemDirection.income;
      case MovementType.expenseCash:
      case MovementType.payablePaymentMade:
        return StatementItemDirection.expense;
      case MovementType.saleCredit:
      case MovementType.receivableCreated:
      case MovementType.payableCreated:
      case MovementType.expenseCredit:
      case MovementType.savingContribution:
        return StatementItemDirection.transfer;
    }
  }

  List<StatementItem> statementItems(
    DateTime from,
    DateTime to, {
    bool english = false,
  }) {
    final items = _movements
        .where((m) => _isWithinRange(m.date, from, to))
        .map(
          (m) => StatementItem(
            id: m.id,
            date: m.date,
            typeLabel: _statementTypeLabel(m.type, english: english),
            concept: m.concept,
            person: m.person,
            amount: m.amount,
            note: m.note,
            relatedId: m.relatedId,
            direction: _statementDirection(m.type),
            isSale: _isSaleMovement(m.type),
          ),
        )
        .toList();

    for (final debt in _debts) {
      for (final charge in debt.charges) {
        final scheduledAmount = charge.scheduledAmountInRange(from, to);
        if (scheduledAmount <= 0) continue;

        final dueDate = _firstInstallmentDateInRange(charge, from, to);
        final chargePaid = debt.paidAmountForCharge(charge.id);
        final chargePending = debt.pendingAmountForCharge(charge.id);
        items.add(
          StatementItem(
            id: 'scheduled_${debt.id}_${charge.id}',
            date: dueDate ?? debt.nextDueDate,
            typeLabel: debt.kind == DebtKind.receivable
                ? (english
                      ? 'Scheduled receivable payment'
                      : 'Abono por cobrar programado')
                : (english
                      ? 'Scheduled credit payment'
                      : 'Pago a crédito programado'),
            concept: charge.concept,
            person: debt.person,
            amount: scheduledAmount,
            note: english
                ? 'Record: ${charge.amount.toStringAsFixed(2)} · Paid record: ${chargePaid.toStringAsFixed(2)} · Pending record: ${chargePending.toStringAsFixed(2)} · Account total: ${debt.totalAmount.toStringAsFixed(2)} · Account balance: ${debt.pendingAmount.toStringAsFixed(2)}'
                : 'Registro: ${charge.amount.toStringAsFixed(2)} · Pagado registro: ${chargePaid.toStringAsFixed(2)} · Pendiente registro: ${chargePending.toStringAsFixed(2)} · Cuenta total: ${debt.totalAmount.toStringAsFixed(2)} · Saldo cuenta: ${debt.pendingAmount.toStringAsFixed(2)}',
            relatedId: debt.id,
            direction: debt.kind == DebtKind.receivable
                ? StatementItemDirection.income
                : StatementItemDirection.expense,
            section: debt.kind == DebtKind.receivable
                ? StatementItemSection.receivableDue
                : StatementItemSection.payableDue,
            isPending: chargePending > 0.00001,
            isSettled: chargePending <= 0.00001,
          ),
        );
      }
    }

    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  StatementSummary statementSummary(DateTime from, DateTime to) {
    double totalIncome = 0;
    double totalExpense = 0;
    double savingContributions = 0;
    double debtPaymentsReceived = 0;
    double payablePaymentsMade = 0;
    double cashSales = 0;
    double creditSales = 0;
    final receivableDueInPeriod = _debts
        .where((debt) => debt.kind == DebtKind.receivable)
        .fold<double>(
          0,
          (total, debt) => total + debt.scheduledAmountInRange(from, to),
        );
    final payableDueInPeriod = _debts
        .where((debt) => debt.kind == DebtKind.payable)
        .fold<double>(
          0,
          (total, debt) => total + debt.scheduledAmountInRange(from, to),
        );

    for (final movement in _movements.where(
      (m) => _isWithinRange(m.date, from, to),
    )) {
      switch (movement.type) {
        case MovementType.saleCash:
          totalIncome += movement.amount;
          cashSales += movement.amount;
          break;
        case MovementType.saleCredit:
          creditSales += movement.amount;
          break;
        case MovementType.incomeDaily:
        case MovementType.incomeOther:
          totalIncome += movement.amount;
          break;
        case MovementType.debtPaymentReceived:
          totalIncome += movement.amount;
          debtPaymentsReceived += movement.amount;
          break;
        case MovementType.expenseCash:
          totalExpense += movement.amount;
          break;
        case MovementType.expenseCredit:
          break;
        case MovementType.payablePaymentMade:
          totalExpense += movement.amount;
          payablePaymentsMade += movement.amount;
          break;
        case MovementType.savingContribution:
          savingContributions += movement.amount;
          break;
        case MovementType.receivableCreated:
        case MovementType.payableCreated:
          break;
      }
    }

    return StatementSummary(
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      netResult: totalIncome - totalExpense,
      savingContributions: savingContributions,
      debtPaymentsReceived: debtPaymentsReceived,
      payablePaymentsMade: payablePaymentsMade,
      receivableDueInPeriod: receivableDueInPeriod,
      payableDueInPeriod: payableDueInPeriod,
      currentReceivablePending: totalReceivablePending,
      currentPayablePending: totalPayablePending,
      cashSales: cashSales,
      creditSales: creditSales,
      totalSales: cashSales + creditSales,
      movementCount: statementItems(from, to).length,
    );
  }

  List<MovementRecord> incomeItemsForMonth(DateTime month) {
    final list = _movements.where((m) {
      final isIncome = _isRealIncomeMovement(m.type);
      return isIncome && _isSameMonth(m.date, month);
    }).toList();

    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double totalIncomeForMonth(DateTime month) {
    return incomeItemsForMonth(
      month,
    ).fold<double>(0, (total, movement) => total + movement.amount);
  }

  List<MovementRecord> incomeItemsForDay(DateTime day) {
    final list = _movements.where((m) {
      final isIncome = _isRealIncomeMovement(m.type);
      return isIncome && _isSameDay(m.date, day);
    }).toList();

    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  int incomeRecordCountForDay(DateTime day) => incomeItemsForDay(day).length;

  int expenseRecordCountForDay(DateTime day) {
    return _movements.where((m) {
      final isExpense =
          m.type == MovementType.expenseCash ||
          m.type == MovementType.expenseCredit;
      return isExpense && _isSameDay(m.date, day);
    }).length;
  }

  int receivableRecordCountForDay(DateTime day) {
    return _movements.where((m) {
      return _isReceivableOriginMovement(m.type) && _isSameDay(m.date, day);
    }).length;
  }

  List<ScheduledDebtAgendaItem> _scheduledDebtItemsForDay(
    DateTime day,
    DebtKind kind,
  ) {
    final items = <ScheduledDebtAgendaItem>[];

    for (final debt in _debts.where((d) => d.kind == kind)) {
      for (final charge in debt.charges) {
        final pendingAmount = debt.pendingAmountForCharge(charge.id);
        if (pendingAmount <= 0.00001) continue;

        for (final installment in charge.paymentPlan) {
          if (!_isSameDay(installment.dueDate, day)) continue;

          items.add(
            ScheduledDebtAgendaItem(
              id: 'agenda_${debt.id}_${charge.id}_${installment.id}',
              kind: kind,
              concept: charge.concept,
              person: debt.person,
              amount: installment.amount,
              dueDate: installment.dueDate,
              debtId: debt.id,
              chargeId: charge.id,
              pendingAmount: pendingAmount,
            ),
          );
        }
      }
    }

    items.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return items;
  }

  List<ScheduledDebtAgendaItem> receivableDueItemsForDay(DateTime day) {
    return _scheduledDebtItemsForDay(day, DebtKind.receivable);
  }

  List<ScheduledDebtAgendaItem> payableDueItemsForDay(DateTime day) {
    return _scheduledDebtItemsForDay(day, DebtKind.payable);
  }

  bool hasReceivableDueForDay(DateTime day) {
    return receivableDueItemsForDay(day).isNotEmpty;
  }

  bool hasPayableDueForDay(DateTime day) {
    return payableDueItemsForDay(day).isNotEmpty;
  }

  List<MovementRecord> salesItemsForMonth(DateTime month) {
    final list = _movements
        .where((m) => _isSaleMovement(m.type) && _isSameMonth(m.date, month))
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double totalSalesForMonth(DateTime month) {
    return salesItemsForMonth(
      month,
    ).fold<double>(0, (total, movement) => total + movement.amount);
  }

  double cashSalesForMonth(DateTime month) {
    return salesItemsForMonth(month)
        .where((movement) => movement.type == MovementType.saleCash)
        .fold<double>(0, (total, movement) => total + movement.amount);
  }

  double creditSalesForMonth(DateTime month) {
    return salesItemsForMonth(month)
        .where((movement) => movement.type == MovementType.saleCredit)
        .fold<double>(0, (total, movement) => total + movement.amount);
  }

  List<PeriodExpenseItem> _payableScheduleItemsInRange(
    DateTime from,
    DateTime to,
  ) {
    final items = <PeriodExpenseItem>[];

    for (final debt in _debts.where((d) => d.kind == DebtKind.payable)) {
      for (final charge in debt.charges) {
        for (final installment in charge.paymentPlan) {
          if (!_isWithinRange(installment.dueDate, from, to)) continue;

          items.add(
            PeriodExpenseItem(
              id: 'scheduled_${debt.id}_${charge.id}_${installment.id}',
              type: MovementType.expenseCredit,
              concept: charge.concept,
              person: debt.person,
              amount: installment.amount,
              date: installment.dueDate,
              relatedId: debt.id,
              isEditable: false,
            ),
          );
        }
      }
    }

    return items;
  }

  List<PeriodExpenseItem> expenseItemsForMonth(DateTime month) {
    final from = DateTime(month.year, month.month, 1);
    final to = DateTime(month.year, month.month + 1, 0, 23, 59, 59, 999);
    final list = _movements
        .where((m) {
          return m.type == MovementType.expenseCash &&
              _isSameMonth(m.date, month);
        })
        .map((m) {
          return PeriodExpenseItem(
            id: m.id,
            type: m.type,
            concept: m.concept,
            person: m.person,
            amount: m.amount,
            date: m.date,
            relatedId: m.relatedId,
            isEditable: true,
          );
        })
        .toList();

    list.addAll(_payableScheduleItemsInRange(from, to));

    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double totalExpenseForMonth(DateTime month) {
    return expenseItemsForMonth(
      month,
    ).fold<double>(0, (total, item) => total + item.amount);
  }

  double estimatedProfitForMonth(DateTime month) {
    return totalIncomeForMonth(month) - totalExpenseForMonth(month);
  }

  List<PeriodExpenseItem> expenseItemsForDay(DateTime day) {
    final from = DateTime(day.year, day.month, day.day);
    final to = DateTime(day.year, day.month, day.day, 23, 59, 59, 999);
    final list = _movements
        .where((m) {
          return m.type == MovementType.expenseCash && _isSameDay(m.date, day);
        })
        .map((m) {
          return PeriodExpenseItem(
            id: m.id,
            type: m.type,
            concept: m.concept,
            person: m.person,
            amount: m.amount,
            date: m.date,
            relatedId: m.relatedId,
            isEditable: true,
          );
        })
        .toList();

    list.addAll(_payableScheduleItemsInRange(from, to));

    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> createPayable({
    required double amount,
    required String concept,
    required String creditor,
    required DateTime date,
    required DateTime nextDueDate,
    required int installments,
    List<ScheduledPaymentRecord>? paymentPlan,
  }) async {
    final debtId = _id();
    final chargeId = _id();

    _debts.add(
      DebtRecord(
        id: debtId,
        kind: DebtKind.payable,
        person: creditor,
        concept: concept,
        totalAmount: amount,
        nextDueDate: nextDueDate,
        totalInstallments: installments,
        charges: [
          _buildDebtCharge(
            id: chargeId,
            concept: concept,
            amount: amount,
            date: date,
            nextDueDate: nextDueDate,
            installments: installments,
            paymentPlan: paymentPlan,
          ),
        ],
      ),
    );

    _movements.add(
      MovementRecord(
        id: _id(),
        type: MovementType.expenseCredit,
        concept: concept,
        person: creditor,
        amount: amount,
        date: date,
        relatedId: debtId,
        debtChargeId: chargeId,
      ),
    );

    notifyListeners();
    await _persist();
  }

  Future<void> updateMovement({
    required String movementId,
    required String concept,
    required String person,
    required double amount,
    required DateTime date,
  }) async {
    final index = _movements.indexWhere((m) => m.id == movementId);
    if (index == -1) return;

    final old = _movements[index];

    if (_isDebtOriginMovement(old.type) &&
        old.relatedId != null &&
        old.relatedId!.isNotEmpty) {
      final delta = amount - old.amount;
      _adjustDebtTotal(old.relatedId!, delta);

      if (old.debtChargeId != null && old.debtChargeId!.isNotEmpty) {
        final debtIndex = _debtIndexById(old.relatedId!);
        if (debtIndex != -1) {
          final debt = _debts[debtIndex];
          final chargeIndex = debt.charges.indexWhere(
            (charge) => charge.id == old.debtChargeId,
          );

          if (chargeIndex != -1) {
            debt.charges[chargeIndex].concept = concept;
            debt.charges[chargeIndex].amount = amount;
            debt.charges[chargeIndex].date = date;
            _recalculateDebtPlanSummary(debt);
          }
        }
      }
    }

    _movements[index] = MovementRecord(
      id: old.id,
      type: old.type,
      concept: concept,
      person: person,
      amount: amount,
      date: date,
      relatedId: old.relatedId,
      debtChargeId: old.debtChargeId,
      note: old.note,
    );

    notifyListeners();
    await _persist();
  }

  Future<void> deleteMovement(String movementId) async {
    final index = _movements.indexWhere((m) => m.id == movementId);

    if (index == -1) return;

    final movement = _movements[index];

    _movements.removeAt(index);

    if (movement.relatedId != null && movement.relatedId!.isNotEmpty) {
      if (_isDebtOriginMovement(movement.type)) {
        _adjustDebtTotal(movement.relatedId!, -movement.amount);
        if (movement.debtChargeId != null &&
            movement.debtChargeId!.isNotEmpty) {
          _removeDebtCharge(movement.relatedId!, movement.debtChargeId!);
        }
      }

      if (_isReceivableOriginMovement(movement.type)) {
        final debtIndex = _debtIndexById(movement.relatedId!);
        if (debtIndex != -1) {
          final debt = _debts[debtIndex];
          final hasOriginMovements = _movements.any(
            (m) =>
                _isReceivableOriginMovement(m.type) &&
                m.relatedId == movement.relatedId,
          );

          if (!hasOriginMovements && debt.totalAmount <= debt.paidAmount) {
            _removeDebtAndRelatedData(movement.relatedId!);
          }
        }
      }
    }

    notifyListeners();
    await _persist();
  }

  List<MovementRecord> debtMovements(String debtId) {
    final list = _movements.where((m) {
      final isDebtMovement =
          _isReceivableOriginMovement(m.type) ||
          m.type == MovementType.expenseCredit ||
          m.type == MovementType.debtPaymentReceived ||
          m.type == MovementType.payablePaymentMade;

      return isDebtMovement && m.relatedId == debtId;
    }).toList();

    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> updateDebt({
    required String debtId,
    required String person,
    required String concept,
    required double totalAmount,
    required DateTime nextDueDate,
    required int totalInstallments,
    bool recalculatePaymentPlan = false,
  }) async {
    final index = _debts.indexWhere((d) => d.id == debtId);
    if (index == -1) return;

    final debt = _debts[index];
    debt.person = person;
    debt.concept = concept;
    debt.totalAmount = totalAmount;
    debt.nextDueDate = nextDueDate;
    debt.totalInstallments = totalInstallments;

    if (recalculatePaymentPlan && debt.charges.length == 1) {
      final charge = debt.charges.first;
      charge.concept = concept;
      charge.amount = totalAmount;
      charge.paymentPlan
        ..clear()
        ..addAll(
          _buildMonthlyPaymentPlan(
            amount: totalAmount,
            firstDueDate: nextDueDate,
            installments: totalInstallments,
          ),
        );
      _recalculateDebtPlanSummary(debt);
    }

    for (var i = 0; i < _movements.length; i++) {
      final movement = _movements[i];
      if (movement.relatedId != debtId) continue;

      final updatedConcept =
          _isReceivableOriginMovement(movement.type) ||
              movement.type == MovementType.expenseCredit
          ? concept
          : movement.concept;
      final shouldSyncSingleChargeAmount =
          recalculatePaymentPlan &&
          debt.charges.length == 1 &&
          movement.debtChargeId == debt.charges.first.id &&
          _isDebtOriginMovement(movement.type);

      _movements[i] = MovementRecord(
        id: movement.id,
        type: movement.type,
        concept: updatedConcept,
        person: person,
        amount: shouldSyncSingleChargeAmount ? totalAmount : movement.amount,
        date: movement.date,
        relatedId: movement.relatedId,
        debtChargeId: movement.debtChargeId,
        note: movement.note,
      );
    }

    notifyListeners();
    await _persist();
  }

  Future<void> createSavingsPlan({
    required String title,
    required double targetAmount,
    required DateTime targetDate,
  }) async {
    _savingsPlans.add(
      SavingsPlanRecord(
        id: _id(),
        title: title,
        targetAmount: targetAmount,
        targetDate: targetDate,
        contributions: [],
      ),
    );

    notifyListeners();
    await _persist();
  }

  Future<void> updateSavingsPlan({
    required String planId,
    required String title,
    required double targetAmount,
    required DateTime targetDate,
  }) async {
    final index = _savingsPlans.indexWhere((p) => p.id == planId);
    if (index == -1) return;

    _savingsPlans[index].title = title;
    _savingsPlans[index].targetAmount = targetAmount;
    _savingsPlans[index].targetDate = targetDate;

    for (var i = 0; i < _movements.length; i++) {
      final movement = _movements[i];
      if (movement.type != MovementType.savingContribution ||
          movement.relatedId != planId) {
        continue;
      }

      _movements[i] = MovementRecord(
        id: movement.id,
        type: movement.type,
        concept: title,
        person: movement.person,
        amount: movement.amount,
        date: movement.date,
        relatedId: movement.relatedId,
        debtChargeId: movement.debtChargeId,
        note: movement.note,
      );
    }

    notifyListeners();
    await _persist();
  }

  Future<void> deleteSavingsPlan(String planId) async {
    _savingsPlans.removeWhere((p) => p.id == planId);

    _movements.removeWhere(
      (m) => m.type == MovementType.savingContribution && m.relatedId == planId,
    );

    notifyListeners();
    await _persist();
  }
}
