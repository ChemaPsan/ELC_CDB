import 'package:cuentas_de_bolsillo/data/database/local_storage_service.dart';
import 'package:cuentas_de_bolsillo/features/dashboard/dashboard_screen.dart';
import 'package:cuentas_de_bolsillo/models/calendar_record.dart';
import 'package:cuentas_de_bolsillo/models/catalog_item_record.dart';
import 'package:cuentas_de_bolsillo/models/debt_record.dart';
import 'package:cuentas_de_bolsillo/models/movement_record.dart';
import 'package:cuentas_de_bolsillo/models/profile_settings.dart';
import 'package:cuentas_de_bolsillo/models/savings_plan_record.dart';
import 'package:cuentas_de_bolsillo/services/entitlement_service.dart';
import 'package:cuentas_de_bolsillo/state/app_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeStorageService extends LocalStorageService {
  @override
  Future<PersistedAppState> loadState() async => PersistedAppState(
    movements: const [],
    debts: const [],
    savingsPlans: const [],
    calendarEvents: const [],
    calendarNotes: const [],
    calendarChecklists: const [],
    catalogItems: const [],
    profile: ProfileSettings(
      name: ProfileSettings.defaultName,
      language: ProfileSettings.spanish,
    ),
  );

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
  }) async {}
}

Future<void> _pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({
    'cdb_quick_guide_seen_v1': true,
    'cdb_plus_lifetime_unlocked': true,
  });
  debugDefaultTargetPlatformOverride = TargetPlatform.linux;

  final store = AppStore(storage: _FakeStorageService());
  final entitlement = EntitlementService();
  await entitlement.initialize();
  debugDefaultTargetPlatformOverride = null;

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppStore>.value(value: store),
        ChangeNotifierProvider<EntitlementService>.value(value: entitlement),
      ],
      child: const MaterialApp(home: DashboardScreen()),
    ),
  );

  await tester.pumpAndSettle();
}

void main() {
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('opens catalog from the modules menu', (tester) async {
    await _pumpApp(tester);

    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Catálogo'), findsWidgets);
    await tester.tap(find.text('Catálogo').last);
    await tester.pumpAndSettle();

    expect(find.text('Agregar producto/servicio'), findsOneWidget);
    expect(find.text('Exportar catálogo PDF'), findsOneWidget);
    expect(find.text('Enviar PDF'), findsOneWidget);
  });
}
