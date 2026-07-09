enum MovementType {
  saleCash,
  saleCredit,
  incomeDaily,
  incomeOther,
  expenseCash,
  expenseCredit,
  receivableCreated,
  debtPaymentReceived,
  payableCreated,
  payablePaymentMade,
  savingContribution,
}

class MovementRecord {
  final String id;
  final MovementType type;
  final String concept;
  final String person;
  final double amount;
  final DateTime date;
  final String? relatedId;
  final String? debtChargeId;
  final String? note;

  const MovementRecord({
    required this.id,
    required this.type,
    required this.concept,
    required this.person,
    required this.amount,
    required this.date,
    this.relatedId,
    this.debtChargeId,
    this.note,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'concept': concept,
    'person': person,
    'amount': amount,
    'date': date.toIso8601String(),
    'relatedId': relatedId,
    'debtChargeId': debtChargeId,
    'note': note,
  };

  factory MovementRecord.fromJson(Map<String, dynamic> json) {
    final typeName = (json['type'] as String?) ?? MovementType.incomeOther.name;
    return MovementRecord(
      id: json['id'] as String? ?? '',
      type: MovementType.values.firstWhere(
        (value) => value.name == typeName,
        orElse: () => MovementType.incomeOther,
      ),
      concept: json['concept'] as String? ?? '',
      person: json['person'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      relatedId: json['relatedId'] as String?,
      debtChargeId: json['debtChargeId'] as String?,
      note: json['note'] as String?,
    );
  }
}
