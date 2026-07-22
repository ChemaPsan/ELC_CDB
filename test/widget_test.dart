import 'package:cuentas_de_bolsillo/data/database/local_storage_service.dart';
import 'package:cuentas_de_bolsillo/models/calendar_record.dart';
import 'package:cuentas_de_bolsillo/models/catalog_item_record.dart';
import 'package:cuentas_de_bolsillo/models/debt_record.dart';
import 'package:cuentas_de_bolsillo/models/movement_record.dart';
import 'package:cuentas_de_bolsillo/models/profile_settings.dart';
import 'package:cuentas_de_bolsillo/models/savings_plan_record.dart';
import 'package:cuentas_de_bolsillo/models/statement_report.dart';
import 'package:cuentas_de_bolsillo/services/backup_transfer_service.dart';
import 'package:cuentas_de_bolsillo/state/app_store.dart';
import 'package:cuentas_de_bolsillo/utils/money_format.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeStorageService extends LocalStorageService {
  PersistedAppState _state;

  _FakeStorageService(this._state);

  @override
  Future<PersistedAppState> loadState() async => _state;

  @override
  Future<void> saveState({
    required List<MovementRecord> movements,
    required List<DebtRecord> debts,
    required List<SavingsPlanRecord> savingsPlans,
    required List<CalendarEventRecord> calendarEvents,
    required List<CalendarNoteRecord> calendarNotes,
    required List<CalendarChecklistRecord> calendarChecklists,
    required List<CatalogItemRecord> catalogItems,
    required ProfileSettings profile,
  }) async {
    _state = PersistedAppState(
      movements: List<MovementRecord>.from(movements),
      debts: List<DebtRecord>.from(debts),
      savingsPlans: List<SavingsPlanRecord>.from(savingsPlans),
      calendarEvents: List<CalendarEventRecord>.from(calendarEvents),
      calendarNotes: List<CalendarNoteRecord>.from(calendarNotes),
      calendarChecklists: List<CalendarChecklistRecord>.from(
        calendarChecklists,
      ),
      catalogItems: List<CatalogItemRecord>.from(catalogItems),
      profile: profile,
    );
  }
}

PersistedAppState _emptyState() {
  return PersistedAppState(
    movements: const [],
    debts: const [],
    savingsPlans: const [],
    calendarEvents: const [],
    calendarNotes: const [],
    calendarChecklists: const [],
    catalogItems: const [],
    profile: ProfileSettings(
      name: ProfileSettings.defaultName,
      language: 'Espa\u00f1ol',
    ),
  );
}

Future<void> _waitForInit(AppStore store) async {
  while (!store.isInitialized) {
    await Future<void>.delayed(const Duration(milliseconds: 1));
  }
}

void main() {
  test('deleting a receivable creation removes orphan debt history', () async {
    final storage = _FakeStorageService(_emptyState());
    final store = AppStore(storage: storage);
    await _waitForInit(store);

    final date = DateTime(2026, 4, 22);
    await store.createReceivable(
      amount: 1200,
      concept: 'Venta fiada',
      debtor: 'Cliente demo',
      date: date,
      nextDueDate: date.add(const Duration(days: 30)),
      installments: 3,
    );

    final debtId = store.receivables.single.id;
    final creationMovementId = store.movements
        .singleWhere((m) => m.type == MovementType.receivableCreated)
        .id;

    await store.applyDebtPayment(
      debtId: debtId,
      amount: 200,
      date: date.add(const Duration(days: 1)),
    );

    expect(store.debtMovements(debtId), hasLength(2));

    await store.deleteMovement(creationMovementId);

    expect(store.receivables, isEmpty);
    expect(store.movements.where((m) => m.relatedId == debtId), isEmpty);
  });

  test('updating a receivable creation keeps debt total in sync', () async {
    final storage = _FakeStorageService(_emptyState());
    final store = AppStore(storage: storage);
    await _waitForInit(store);

    final date = DateTime(2026, 4, 22);
    await store.createReceivable(
      amount: 1000,
      concept: 'Venta a cr\u00e9dito',
      debtor: 'Cliente demo',
      date: date,
      nextDueDate: date.add(const Duration(days: 15)),
      installments: 2,
    );

    final movement = store.movements.singleWhere(
      (m) => m.type == MovementType.receivableCreated,
    );

    await store.updateMovement(
      movementId: movement.id,
      concept: movement.concept,
      person: movement.person,
      amount: 1450,
      date: movement.date,
    );

    expect(store.receivables.single.totalAmount, 1450);
  });

  test(
    'updating a savings plan title syncs contribution movement labels',
    () async {
      final storage = _FakeStorageService(_emptyState());
      final store = AppStore(storage: storage);
      await _waitForInit(store);

      final date = DateTime(2026, 4, 22);
      await store.createSavingsPlan(
        title: 'Laptop',
        targetAmount: 5000,
        targetDate: date.add(const Duration(days: 60)),
      );

      final planId = store.savingsPlans.single.id;
      await store.addSavingsContribution(
        planId: planId,
        amount: 350,
        date: date,
        note: 'Primer abono',
      );

      await store.updateSavingsPlan(
        planId: planId,
        title: 'Laptop oficina',
        targetAmount: 5000,
        targetDate: date.add(const Duration(days: 60)),
      );

      final movement = store.movements.singleWhere(
        (m) => m.type == MovementType.savingContribution,
      );
      expect(movement.concept, 'Laptop oficina');
    },
  );

  test(
    'statement summary aggregates period movements without changing persistence',
    () async {
      final storage = _FakeStorageService(_emptyState());
      final store = AppStore(storage: storage);
      await _waitForInit(store);

      final april = DateTime(2026, 4, 10);
      final aprilLater = DateTime(2026, 4, 11);
      final march = DateTime(2026, 3, 28);

      await store.registerIncome(
        isDaily: true,
        amount: 1000,
        concept: 'Venta mostrador',
        person: 'Caja',
        date: april,
      );
      await store.registerExpense(
        isCash: true,
        amount: 300,
        concept: 'Papeleria',
        person: 'Proveedor',
        date: aprilLater,
      );
      await store.registerIncome(
        isDaily: false,
        amount: 900,
        concept: 'Fuera de rango',
        person: 'Otro',
        date: march,
      );

      final summary = store.statementSummary(
        DateTime(2026, 4, 1),
        DateTime(2026, 4, 30),
      );
      final items = store.statementItems(
        DateTime(2026, 4, 1),
        DateTime(2026, 4, 30),
      );

      expect(summary.totalIncome, 1000);
      expect(summary.totalExpense, 300);
      expect(summary.netResult, 700);
      expect(summary.movementCount, 2);
      expect(items, hasLength(2));
      expect(items.first.date.isAfter(items.last.date), isTrue);
    },
  );

  test('daily and monthly lists respect the selected dates', () async {
    final storage = _FakeStorageService(_emptyState());
    final store = AppStore(storage: storage);
    await _waitForInit(store);

    final aprilTen = DateTime(2026, 4, 10, 9);
    final aprilEleven = DateTime(2026, 4, 11, 9);
    final mayOne = DateTime(2026, 5, 1, 9);

    await store.registerIncome(
      isDaily: true,
      amount: 100,
      concept: 'Venta 10',
      person: 'Caja',
      date: aprilTen,
    );
    await store.registerIncome(
      isDaily: false,
      amount: 200,
      concept: 'Venta 11',
      person: 'Caja',
      date: aprilEleven,
    );
    await store.registerExpense(
      isCash: true,
      amount: 50,
      concept: 'Gasto mayo',
      person: 'Proveedor',
      date: mayOne,
    );

    expect(store.incomeItemsForDay(aprilTen), hasLength(1));
    expect(store.incomeItemsForDay(aprilEleven), hasLength(1));
    expect(store.incomeItemsForMonth(DateTime(2026, 4, 1)), hasLength(2));
    expect(store.expenseItemsForMonth(DateTime(2026, 4, 1)), isEmpty);
    expect(store.expenseItemsForMonth(DateTime(2026, 5, 1)), hasLength(1));
  });

  test('catalog items persist through exported app state', () async {
    final storage = _FakeStorageService(_emptyState());
    final store = AppStore(storage: storage);
    await _waitForInit(store);

    await store.createCatalogItem(
      type: CatalogItemType.product,
      name: 'Café molido',
      price: 120,
      description: 'Bolsa de 500g',
      unit: 'bolsa',
    );
    await store.createCatalogItem(
      type: CatalogItemType.service,
      name: 'Instalación',
      price: 350,
      isActive: false,
    );

    final exported = store.exportState();

    expect(exported.catalogItems, hasLength(2));
    expect(store.catalogProductCount, 1);
    expect(store.catalogServiceCount, 0);

    final restoredStorage = _FakeStorageService(exported);
    final restoredStore = AppStore(storage: restoredStorage);
    await _waitForInit(restoredStore);

    expect(restoredStore.catalogItemsSorted(), hasLength(2));
    expect(restoredStore.catalogItemsSorted(activeOnly: true), hasLength(1));
    expect(
      restoredStore.catalogItemsSorted(activeOnly: true).single.name,
      'Café molido',
    );
  });

  test('credit purchases count as scheduled expenses by period', () async {
    final storage = _FakeStorageService(_emptyState());
    final store = AppStore(storage: storage);
    await _waitForInit(store);

    final date = DateTime(2026, 4, 10);
    await store.createPayable(
      amount: 1200,
      concept: 'Laptop',
      creditor: 'Tarjeta',
      date: date,
      nextDueDate: DateTime(2026, 5, 10),
      installments: 3,
    );

    expect(store.expenseItemsForMonth(DateTime(2026, 4, 1)), isEmpty);
    expect(store.expenseItemsForDay(DateTime(2026, 5, 10)), hasLength(1));
    expect(store.expenseItemsForDay(DateTime(2026, 5, 10)).single.amount, 400);
    expect(store.expenseItemsForMonth(DateTime(2026, 5, 1)), hasLength(1));
    expect(store.expenseItemsForMonth(DateTime(2026, 5, 1)).single.amount, 400);
    expect(store.totalExpense, 1200);
    expect(store.totalPayablePending, 1200);

    await store.applyDebtPayment(
      debtId: store.payables.single.id,
      amount: 400,
      date: DateTime(2026, 4, 12),
    );

    expect(store.expenseItemsForMonth(DateTime(2026, 4, 1)), isEmpty);
    expect(store.totalExpense, 1200);
    expect(store.totalPayablePending, 800);
  });

  test('agenda exposes receivable and payable due items by due date', () async {
    final storage = _FakeStorageService(_emptyState());
    final store = AppStore(storage: storage);
    await _waitForInit(store);

    final createdDate = DateTime(2026, 4, 10);
    final dueDate = DateTime(2026, 5, 10);

    await store.createReceivable(
      amount: 900,
      concept: 'Factura mayo',
      debtor: 'Cliente A',
      date: createdDate,
      nextDueDate: dueDate,
      installments: 3,
    );
    await store.createPayable(
      amount: 1200,
      concept: 'Equipo',
      creditor: 'Proveedor B',
      date: createdDate,
      nextDueDate: dueDate,
      installments: 3,
    );

    expect(store.receivableDueItemsForDay(createdDate), isEmpty);
    expect(store.payableDueItemsForDay(createdDate), isEmpty);
    expect(store.hasReceivableDueForDay(createdDate), isFalse);
    expect(store.hasPayableDueForDay(createdDate), isFalse);

    final receivableDue = store.receivableDueItemsForDay(dueDate);
    final payableDue = store.payableDueItemsForDay(dueDate);

    expect(receivableDue, hasLength(1));
    expect(receivableDue.single.amount, 300);
    expect(receivableDue.single.person, 'Cliente A');
    expect(payableDue, hasLength(1));
    expect(payableDue.single.amount, 400);
    expect(payableDue.single.person, 'Proveedor B');
    expect(store.hasReceivableDueForDay(dueDate), isTrue);
    expect(store.hasPayableDueForDay(dueDate), isTrue);
    expect(store.hasCalendarActivity(dueDate), isTrue);
  });

  test(
    'monthly estimated profit matches monthly income minus expenses',
    () async {
      final storage = _FakeStorageService(_emptyState());
      final store = AppStore(storage: storage);
      await _waitForInit(store);

      await store.registerIncome(
        isDaily: true,
        amount: 1000,
        concept: 'Venta abril',
        person: 'Caja',
        date: DateTime(2026, 4, 10),
      );
      await store.registerExpense(
        isCash: true,
        amount: 250,
        concept: 'Gasto abril',
        person: 'Proveedor',
        date: DateTime(2026, 4, 11),
      );
      await store.registerIncome(
        isDaily: true,
        amount: 900,
        concept: 'Venta mayo',
        person: 'Caja',
        date: DateTime(2026, 5, 2),
      );

      final april = DateTime(2026, 4, 1);

      expect(store.totalIncomeForMonth(april), 1000);
      expect(store.totalExpenseForMonth(april), 250);
      expect(store.estimatedProfitForMonth(april), 750);
    },
  );

  test('partial debt payments are assigned to the selected record', () async {
    final storage = _FakeStorageService(_emptyState());
    final store = AppStore(storage: storage);
    await _waitForInit(store);

    final date = DateTime(2026, 4, 10);
    await store.createReceivable(
      amount: 900,
      concept: 'Pedido A',
      debtor: 'Cliente',
      date: date,
      nextDueDate: DateTime(2026, 5, 10),
      installments: 3,
    );

    final debt = store.receivables.single;
    final chargeId = debt.charges.single.id;

    await store.applyDebtPayment(
      debtId: debt.id,
      amount: 300,
      date: DateTime(2026, 4, 12),
      allocations: [PaymentAllocationRecord(chargeId: chargeId, amount: 300)],
    );

    expect(store.receivables.single.paidAmountForCharge(chargeId), 300);
    expect(store.receivables.single.pendingAmountForCharge(chargeId), 600);
    expect(store.totalIncome, 300);
    expect(store.incomeItemsForDay(DateTime(2026, 4, 10)), isEmpty);
    expect(store.incomeItemsForDay(DateTime(2026, 4, 12)), hasLength(1));
    expect(store.incomeItemsForMonth(DateTime(2026, 4, 1)), hasLength(1));
    expect(store.incomeOtherItems, hasLength(1));
  });

  test(
    'updating a single-record debt can recalculate its payment plan',
    () async {
      final storage = _FakeStorageService(_emptyState());
      final store = AppStore(storage: storage);
      await _waitForInit(store);

      final date = DateTime(2026, 4, 10);
      await store.createPayable(
        amount: 900,
        concept: 'Equipo',
        creditor: 'Tarjeta',
        date: date,
        nextDueDate: DateTime(2026, 5, 10),
        installments: 3,
      );

      final debtId = store.payables.single.id;
      await store.updateDebt(
        debtId: debtId,
        person: 'Tarjeta',
        concept: 'Equipo actualizado',
        totalAmount: 1000,
        nextDueDate: DateTime(2026, 6, 15),
        totalInstallments: 4,
        recalculatePaymentPlan: true,
      );

      final debt = store.payables.single;
      expect(debt.totalAmount, 1000);
      expect(debt.charges.single.amount, 1000);
      expect(debt.charges.single.paymentPlan, hasLength(4));
      expect(
        debt.charges.single.paymentPlan.first.dueDate,
        DateTime(2026, 6, 15),
      );
      expect(
        debt.charges.single.paymentPlan.fold<double>(0, (s, p) => s + p.amount),
        1000,
      );

      final origin = store.movements.singleWhere(
        (movement) => movement.type == MovementType.expenseCredit,
      );
      expect(origin.amount, 1000);
      expect(origin.concept, 'Equipo actualizado');
    },
  );

  test(
    'account statement includes payable installments due in the month',
    () async {
      final storage = _FakeStorageService(_emptyState());
      final store = AppStore(storage: storage);
      await _waitForInit(store);

      await store.createPayable(
        amount: 1200,
        concept: 'Laptop',
        creditor: 'Tarjeta',
        date: DateTime(2026, 4, 10),
        nextDueDate: DateTime(2026, 5, 5),
        installments: 3,
      );

      final aprilItems = store.statementItems(
        DateTime(2026, 4, 1),
        DateTime(2026, 4, 30),
      );
      final mayItems = store.statementItems(
        DateTime(2026, 5, 1),
        DateTime(2026, 5, 31),
      );
      final mayPayables = mayItems
          .where((item) => item.section == StatementItemSection.payableDue)
          .toList();
      final maySummary = store.statementSummary(
        DateTime(2026, 5, 1),
        DateTime(2026, 5, 31),
      );

      expect(
        aprilItems.where(
          (item) => item.section == StatementItemSection.payableDue,
        ),
        isEmpty,
      );
      expect(mayPayables, hasLength(1));
      expect(mayPayables.single.concept, 'Laptop');
      expect(mayPayables.single.amount, 400);
      expect(maySummary.payableDueInPeriod, 400);
    },
  );

  test(
    'encrypted backup can restore app data with the right password',
    () async {
      final storage = _FakeStorageService(_emptyState());
      final store = AppStore(storage: storage);
      await _waitForInit(store);

      await store.registerIncome(
        isDaily: true,
        amount: 500,
        concept: 'Venta',
        person: 'Caja',
        date: DateTime(2026, 5, 1),
      );

      final service = BackupTransferService();
      final bytes = await service.createBackupBytes(
        state: store.exportState(),
        password: '1234',
        appVersion: 'test',
      );
      final restored = await service.restoreBackupBytes(
        bytes: bytes,
        password: '1234',
      );

      expect(restored.movements, hasLength(1));
      expect(restored.movements.single.concept, 'Venta');
      expect(restored.profile.name, ProfileSettings.defaultName);
    },
  );

  test(
    'profile currency defaults to MXN and updates money formatting',
    () async {
      final storage = _FakeStorageService(_emptyState());
      final store = AppStore(storage: storage);
      await _waitForInit(store);

      expect(store.profile.currencyCode, 'MXN');
      expect(cdbFormatMoney(1250), r'$1,250.00 MXN');

      await store.updateProfile(
        name: 'Demo',
        language: ProfileSettings.spanish,
        themeMode: ProfileSettings.themeSystem,
        currencyCode: 'USD',
      );

      expect(store.profile.currencyCode, 'USD');
      expect(cdbFormatMoney(1250), r'$1,250.00 USD');
    },
  );

  test('encrypted backup rejects a wrong password', () async {
    final service = BackupTransferService();
    final bytes = await service.createBackupBytes(
      state: _emptyState(),
      password: '1234',
      appVersion: 'test',
    );

    expect(
      () => service.restoreBackupBytes(bytes: bytes, password: '9999'),
      throwsA(isA<BackupTransferException>()),
    );
  });

  test('sales route cash to income and credit to receivables', () async {
    final storage = _FakeStorageService(_emptyState());
    final store = AppStore(storage: storage);
    await _waitForInit(store);

    final cashDate = DateTime(2026, 6, 8);
    final creditDate = DateTime(2026, 6, 9);

    await store.registerSale(
      isCredit: false,
      amount: 800,
      concept: 'Venta mostrador',
      customer: '',
      date: cashDate,
    );

    await store.registerSale(
      isCredit: true,
      amount: 1200,
      concept: 'Venta a credito',
      customer: 'Cliente demo',
      date: creditDate,
      nextDueDate: creditDate.add(const Duration(days: 15)),
      installments: 2,
    );

    expect(
      store.movements.where((m) => m.type == MovementType.saleCash),
      hasLength(1),
    );
    expect(
      store.movements.where((m) => m.type == MovementType.saleCredit),
      hasLength(1),
    );
    expect(store.receivables.single.person, 'Cliente demo');
    expect(store.totalIncomeForMonth(DateTime(2026, 6, 1)), 800);
    expect(store.totalSalesForMonth(DateTime(2026, 6, 1)), 2000);

    final summary = store.statementSummary(
      DateTime(2026, 6, 1),
      DateTime(2026, 6, 30),
    );
    final saleItems = store
        .statementItems(DateTime(2026, 6, 1), DateTime(2026, 6, 30))
        .where((item) => item.isSale)
        .toList();

    expect(summary.cashSales, 800);
    expect(summary.creditSales, 1200);
    expect(summary.totalSales, 2000);
    expect(saleItems, hasLength(2));
  });
}
