class SavingsContributionRecord {
  final String id;
  final double amount;
  final DateTime date;
  final String? note;

  const SavingsContributionRecord({
    required this.id,
    required this.amount,
    required this.date,
    this.note,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'date': date.toIso8601String(),
    'note': note,
  };

  factory SavingsContributionRecord.fromJson(Map<String, dynamic> json) {
    return SavingsContributionRecord(
      id: json['id'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      note: json['note'] as String?,
    );
  }
}

class SavingsPlanRecord {
  final String id;
  String title;
  double targetAmount;
  DateTime targetDate;
  final List<SavingsContributionRecord> contributions;

  SavingsPlanRecord({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.targetDate,
    List<SavingsContributionRecord>? contributions,
  }) : contributions = contributions ?? [];

  double get savedAmount {
    double total = 0;
    for (final c in contributions) {
      total += c.amount;
    }
    return total;
  }

  double get remainingAmount {
    final value = targetAmount - savedAmount;
    return value < 0 ? 0 : value;
  }

  double get progress {
    if (targetAmount <= 0) return 0;
    final value = savedAmount / targetAmount;
    if (value < 0) return 0;
    if (value > 1) return 1;
    return value;
  }

  bool get isCompleted {
    return savedAmount >= targetAmount;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'targetAmount': targetAmount,
    'targetDate': targetDate.toIso8601String(),
    'contributions': contributions.map((c) => c.toJson()).toList(),
  };

  factory SavingsPlanRecord.fromJson(Map<String, dynamic> json) {
    final contributionsJson =
        json['contributions'] as List<dynamic>? ?? const [];
    return SavingsPlanRecord(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      targetAmount: (json['targetAmount'] as num?)?.toDouble() ?? 0,
      targetDate:
          DateTime.tryParse(json['targetDate'] as String? ?? '') ??
          DateTime.now(),
      contributions: contributionsJson
          .map(
            (item) => SavingsContributionRecord.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }
}
