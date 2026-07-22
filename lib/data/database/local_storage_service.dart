import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/debt_record.dart';
import '../../models/calendar_record.dart';
import '../../models/catalog_item_record.dart';
import '../../models/movement_record.dart';
import '../../models/profile_settings.dart';
import '../../models/savings_plan_record.dart';

class PersistedAppState {
  final List<MovementRecord> movements;
  final List<DebtRecord> debts;
  final List<SavingsPlanRecord> savingsPlans;
  final List<CalendarEventRecord> calendarEvents;
  final List<CalendarNoteRecord> calendarNotes;
  final List<CalendarChecklistRecord> calendarChecklists;
  final List<CatalogItemRecord> catalogItems;
  final ProfileSettings profile;

  const PersistedAppState({
    required this.movements,
    required this.debts,
    required this.savingsPlans,
    required this.calendarEvents,
    required this.calendarNotes,
    required this.calendarChecklists,
    required this.catalogItems,
    required this.profile,
  });

  Map<String, dynamic> toJson() => {
    'movements': movements.map((item) => item.toJson()).toList(),
    'debts': debts.map((item) => item.toJson()).toList(),
    'savingsPlans': savingsPlans.map((item) => item.toJson()).toList(),
    'calendarEvents': calendarEvents.map((item) => item.toJson()).toList(),
    'calendarNotes': calendarNotes.map((item) => item.toJson()).toList(),
    'calendarChecklists': calendarChecklists
        .map((item) => item.toJson())
        .toList(),
    'catalogItems': catalogItems.map((item) => item.toJson()).toList(),
    'profile': profile.toJson(),
  };

  factory PersistedAppState.fromJson(Map<String, dynamic> json) {
    final movementItems = json['movements'] as List<dynamic>? ?? const [];
    final debtItems = json['debts'] as List<dynamic>? ?? const [];
    final savingItems = json['savingsPlans'] as List<dynamic>? ?? const [];
    final calendarEventItems =
        json['calendarEvents'] as List<dynamic>? ?? const [];
    final calendarNoteItems =
        json['calendarNotes'] as List<dynamic>? ?? const [];
    final calendarChecklistItems =
        json['calendarChecklists'] as List<dynamic>? ?? const [];
    final catalogItems = json['catalogItems'] as List<dynamic>? ?? const [];
    final profileJson = json['profile'] as Map<String, dynamic>?;

    return PersistedAppState(
      movements: movementItems
          .map(
            (item) =>
                MovementRecord.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      debts: debtItems
          .map(
            (item) =>
                DebtRecord.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      savingsPlans: savingItems
          .map(
            (item) => SavingsPlanRecord.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      calendarEvents: calendarEventItems
          .map(
            (item) => CalendarEventRecord.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      calendarNotes: calendarNoteItems
          .map(
            (item) => CalendarNoteRecord.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      calendarChecklists: calendarChecklistItems
          .map(
            (item) => CalendarChecklistRecord.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      catalogItems: catalogItems
          .map(
            (item) => CatalogItemRecord.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      profile: profileJson == null
          ? ProfileSettings(
              name: ProfileSettings.defaultName,
              language: ProfileSettings.spanish,
              themeMode: ProfileSettings.themeSystem,
              currencyCode: ProfileSettings.normalizeCurrencyCode(null),
            )
          : ProfileSettings.fromJson(profileJson),
    );
  }
}

class LocalStorageService {
  static const _movementsKey = 'cdb_movements_v1';
  static const _debtsKey = 'cdb_debts_v1';
  static const _savingsPlansKey = 'cdb_savings_plans_v1';
  static const _calendarEventsKey = 'cdb_calendar_events_v1';
  static const _calendarNotesKey = 'cdb_calendar_notes_v1';
  static const _calendarChecklistsKey = 'cdb_calendar_checklists_v1';
  static const _catalogItemsKey = 'cdb_catalog_items_v1';
  static const _profileKey = 'cdb_profile_v1';

  Future<PersistedAppState> loadState() async {
    final prefs = await SharedPreferences.getInstance();

    final movementItems = _decodeList(
      prefs.getString(_movementsKey),
    ).map((item) => MovementRecord.fromJson(item)).toList();

    final debtItems = _decodeList(
      prefs.getString(_debtsKey),
    ).map((item) => DebtRecord.fromJson(item)).toList();

    final savingsItems = _decodeList(
      prefs.getString(_savingsPlansKey),
    ).map((item) => SavingsPlanRecord.fromJson(item)).toList();

    final calendarEventItems = _decodeList(
      prefs.getString(_calendarEventsKey),
    ).map((item) => CalendarEventRecord.fromJson(item)).toList();

    final calendarNoteItems = _decodeList(
      prefs.getString(_calendarNotesKey),
    ).map((item) => CalendarNoteRecord.fromJson(item)).toList();

    final calendarChecklistItems = _decodeList(
      prefs.getString(_calendarChecklistsKey),
    ).map((item) => CalendarChecklistRecord.fromJson(item)).toList();

    final catalogItems = _decodeList(
      prefs.getString(_catalogItemsKey),
    ).map((item) => CatalogItemRecord.fromJson(item)).toList();

    final profileRaw = prefs.getString(_profileKey);
    final profile = profileRaw == null || profileRaw.isEmpty
        ? ProfileSettings(
            name: ProfileSettings.defaultName,
            language: ProfileSettings.spanish,
            themeMode: ProfileSettings.themeSystem,
            currencyCode: ProfileSettings.normalizeCurrencyCode(null),
          )
        : ProfileSettings.fromJson(
            Map<String, dynamic>.from(jsonDecode(profileRaw) as Map),
          );

    return PersistedAppState(
      movements: movementItems,
      debts: debtItems,
      savingsPlans: savingsItems,
      calendarEvents: calendarEventItems,
      calendarNotes: calendarNoteItems,
      calendarChecklists: calendarChecklistItems,
      catalogItems: catalogItems,
      profile: profile,
    );
  }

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
    final prefs = await SharedPreferences.getInstance();

    await Future.wait([
      prefs.setString(
        _movementsKey,
        jsonEncode(movements.map((e) => e.toJson()).toList()),
      ),
      prefs.setString(
        _debtsKey,
        jsonEncode(debts.map((e) => e.toJson()).toList()),
      ),
      prefs.setString(
        _savingsPlansKey,
        jsonEncode(savingsPlans.map((e) => e.toJson()).toList()),
      ),
      prefs.setString(
        _calendarEventsKey,
        jsonEncode(calendarEvents.map((e) => e.toJson()).toList()),
      ),
      prefs.setString(
        _calendarNotesKey,
        jsonEncode(calendarNotes.map((e) => e.toJson()).toList()),
      ),
      prefs.setString(
        _calendarChecklistsKey,
        jsonEncode(calendarChecklists.map((e) => e.toJson()).toList()),
      ),
      prefs.setString(
        _catalogItemsKey,
        jsonEncode(catalogItems.map((e) => e.toJson()).toList()),
      ),
      prefs.setString(_profileKey, jsonEncode(profile.toJson())),
    ]);
  }

  List<Map<String, dynamic>> _decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return const [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];

    return decoded
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }
}
