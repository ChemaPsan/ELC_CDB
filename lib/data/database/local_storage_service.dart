import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/debt_record.dart';
import '../../models/movement_record.dart';
import '../../models/profile_settings.dart';
import '../../models/savings_plan_record.dart';

class PersistedAppState {
  final List<MovementRecord> movements;
  final List<DebtRecord> debts;
  final List<SavingsPlanRecord> savingsPlans;
  final ProfileSettings profile;

  const PersistedAppState({
    required this.movements,
    required this.debts,
    required this.savingsPlans,
    required this.profile,
  });

  Map<String, dynamic> toJson() => {
    'movements': movements.map((item) => item.toJson()).toList(),
    'debts': debts.map((item) => item.toJson()).toList(),
    'savingsPlans': savingsPlans.map((item) => item.toJson()).toList(),
    'profile': profile.toJson(),
  };

  factory PersistedAppState.fromJson(Map<String, dynamic> json) {
    final movementItems = json['movements'] as List<dynamic>? ?? const [];
    final debtItems = json['debts'] as List<dynamic>? ?? const [];
    final savingItems = json['savingsPlans'] as List<dynamic>? ?? const [];
    final profileJson = json['profile'] as Map<String, dynamic>?;

    return PersistedAppState(
      movements: movementItems
          .map(
            (item) => MovementRecord.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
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
      profile: profileJson == null
          ? ProfileSettings(
              name: ProfileSettings.defaultName,
              language: ProfileSettings.spanish,
              themeMode: ProfileSettings.themeSystem,
            )
          : ProfileSettings.fromJson(profileJson),
    );
  }
}

class LocalStorageService {
  static const _movementsKey = 'cdb_movements_v1';
  static const _debtsKey = 'cdb_debts_v1';
  static const _savingsPlansKey = 'cdb_savings_plans_v1';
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

    final profileRaw = prefs.getString(_profileKey);
    final profile = profileRaw == null || profileRaw.isEmpty
        ? ProfileSettings(
            name: ProfileSettings.defaultName,
            language: ProfileSettings.spanish,
            themeMode: ProfileSettings.themeSystem,
          )
        : ProfileSettings.fromJson(
            Map<String, dynamic>.from(jsonDecode(profileRaw) as Map),
          );

    return PersistedAppState(
      movements: movementItems,
      debts: debtItems,
      savingsPlans: savingsItems,
      profile: profile,
    );
  }

  Future<void> saveState({
    required List<MovementRecord> movements,
    required List<DebtRecord> debts,
    required List<SavingsPlanRecord> savingsPlans,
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
