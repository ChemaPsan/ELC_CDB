enum AppFeature { agenda, savings, receivables, statements, backup }

class EntitlementService {
  const EntitlementService._();

  static const bool isPlusUnlocked = false;

  static bool canUse(AppFeature feature) {
    return switch (feature) {
      AppFeature.agenda ||
      AppFeature.savings ||
      AppFeature.receivables ||
      AppFeature.statements ||
      AppFeature.backup => isPlusUnlocked,
    };
  }

  static bool get requiresPlus => !isPlusUnlocked;
}
