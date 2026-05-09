enum DebtKind { receivable, payable }

class ScheduledPaymentRecord {
  final String id;
  final double amount;
  final DateTime dueDate;

  const ScheduledPaymentRecord({
    required this.id,
    required this.amount,
    required this.dueDate,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'dueDate': dueDate.toIso8601String(),
  };

  factory ScheduledPaymentRecord.fromJson(Map<String, dynamic> json) {
    return ScheduledPaymentRecord(
      id: json['id'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      dueDate:
          DateTime.tryParse(json['dueDate'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class PaymentRecord {
  final String id;
  final double amount;
  final DateTime date;
  final String? note;
  final List<PaymentAllocationRecord> allocations;

  const PaymentRecord({
    required this.id,
    required this.amount,
    required this.date,
    this.note,
    List<PaymentAllocationRecord>? allocations,
  }) : allocations = allocations ?? const [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'date': date.toIso8601String(),
    'note': note,
    'allocations': allocations.map((a) => a.toJson()).toList(),
  };

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    final allocationsJson = json['allocations'] as List<dynamic>? ?? const [];

    return PaymentRecord(
      id: json['id'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      note: json['note'] as String?,
      allocations: allocationsJson
          .map(
            (item) => PaymentAllocationRecord.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }
}

class PaymentAllocationRecord {
  final String chargeId;
  final double amount;

  const PaymentAllocationRecord({required this.chargeId, required this.amount});

  Map<String, dynamic> toJson() => {'chargeId': chargeId, 'amount': amount};

  factory PaymentAllocationRecord.fromJson(Map<String, dynamic> json) {
    return PaymentAllocationRecord(
      chargeId: json['chargeId'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
    );
  }
}

class DebtChargeRecord {
  final String id;
  String concept;
  double amount;
  DateTime date;
  final List<ScheduledPaymentRecord> paymentPlan;

  DebtChargeRecord({
    required this.id,
    required this.concept,
    required this.amount,
    required this.date,
    List<ScheduledPaymentRecord>? paymentPlan,
  }) : paymentPlan = paymentPlan ?? [];

  DateTime get firstDueDate {
    if (paymentPlan.isEmpty) return date;

    var first = paymentPlan.first.dueDate;
    for (final installment in paymentPlan.skip(1)) {
      if (installment.dueDate.isBefore(first)) {
        first = installment.dueDate;
      }
    }
    return first;
  }

  double scheduledAmountInRange(DateTime from, DateTime to) {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day, 23, 59, 59, 999);

    return paymentPlan.fold<double>(0, (total, installment) {
      final dueDate = installment.dueDate;
      if (dueDate.isBefore(start) || dueDate.isAfter(end)) return total;
      return total + installment.amount;
    });
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'concept': concept,
    'amount': amount,
    'date': date.toIso8601String(),
    'paymentPlan': paymentPlan.map((p) => p.toJson()).toList(),
  };

  factory DebtChargeRecord.fromJson(Map<String, dynamic> json) {
    final planJson = json['paymentPlan'] as List<dynamic>? ?? const [];

    return DebtChargeRecord(
      id: json['id'] as String? ?? '',
      concept: json['concept'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      paymentPlan: planJson
          .map(
            (item) => ScheduledPaymentRecord.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }
}

class DebtRecord {
  final String id;
  final DebtKind kind;
  String person;
  String concept;
  double totalAmount;
  DateTime nextDueDate;
  int totalInstallments;
  final List<PaymentRecord> payments;
  final List<DebtChargeRecord> charges;

  DebtRecord({
    required this.id,
    required this.kind,
    required this.person,
    required this.concept,
    required this.totalAmount,
    required this.nextDueDate,
    required this.totalInstallments,
    List<PaymentRecord>? payments,
    List<DebtChargeRecord>? charges,
  }) : payments = payments ?? [],
       charges = charges ?? [];

  double get paidAmount {
    double total = 0;
    for (final p in payments) {
      total += p.amount;
    }
    return total;
  }

  int get scheduledInstallments {
    if (charges.isEmpty) return totalInstallments;
    return charges.fold<int>(0, (total, charge) {
      final count = charge.paymentPlan.length;
      return total + (count == 0 ? 1 : count);
    });
  }

  double paidAmountForCharge(String chargeId) {
    return payments.fold<double>(0, (total, payment) {
      return total +
          payment.allocations
              .where((allocation) => allocation.chargeId == chargeId)
              .fold<double>(0, (sum, allocation) => sum + allocation.amount);
    });
  }

  double pendingAmountForCharge(String chargeId) {
    final matches = charges.where((charge) => charge.id == chargeId).toList();
    if (matches.isEmpty) return 0;

    final value = matches.first.amount - paidAmountForCharge(chargeId);
    return value < 0 ? 0 : value;
  }

  double scheduledAmountInRange(DateTime from, DateTime to) {
    return charges.fold<double>(
      0,
      (total, charge) => total + charge.scheduledAmountInRange(from, to),
    );
  }

  double get pendingAmount {
    final value = totalAmount - paidAmount;
    return value < 0 ? 0 : value;
  }

  int get paidInstallments => payments.length;

  bool get isSettled => pendingAmount <= 0.00001;

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'person': person,
    'concept': concept,
    'totalAmount': totalAmount,
    'nextDueDate': nextDueDate.toIso8601String(),
    'totalInstallments': totalInstallments,
    'payments': payments.map((p) => p.toJson()).toList(),
    'charges': charges.map((c) => c.toJson()).toList(),
  };

  factory DebtRecord.fromJson(Map<String, dynamic> json) {
    final kindName = (json['kind'] as String?) ?? DebtKind.receivable.name;
    final paymentsJson = json['payments'] as List<dynamic>? ?? const [];
    final chargesJson = json['charges'] as List<dynamic>? ?? const [];
    final totalAmount = (json['totalAmount'] as num?)?.toDouble() ?? 0;
    final nextDueDate =
        DateTime.tryParse(json['nextDueDate'] as String? ?? '') ??
        DateTime.now();
    final totalInstallments = (json['totalInstallments'] as num?)?.toInt() ?? 0;

    final charges = chargesJson
        .map(
          (item) =>
              DebtChargeRecord.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();

    if (charges.isEmpty && totalAmount > 0) {
      charges.add(
        DebtChargeRecord(
          id: json['id'] as String? ?? '',
          concept: json['concept'] as String? ?? '',
          amount: totalAmount,
          date: nextDueDate,
          paymentPlan: _legacyPaymentPlan(
            totalAmount: totalAmount,
            nextDueDate: nextDueDate,
            totalInstallments: totalInstallments,
          ),
        ),
      );
    }

    return DebtRecord(
      id: json['id'] as String? ?? '',
      kind: DebtKind.values.firstWhere(
        (value) => value.name == kindName,
        orElse: () => DebtKind.receivable,
      ),
      person: json['person'] as String? ?? '',
      concept: json['concept'] as String? ?? '',
      totalAmount: totalAmount,
      nextDueDate: nextDueDate,
      totalInstallments: totalInstallments,
      payments: paymentsJson
          .map(
            (item) =>
                PaymentRecord.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      charges: charges,
    );
  }

  static List<ScheduledPaymentRecord> _legacyPaymentPlan({
    required double totalAmount,
    required DateTime nextDueDate,
    required int totalInstallments,
  }) {
    final installments = totalInstallments <= 0 ? 1 : totalInstallments;
    final totalCents = (totalAmount * 100).round();
    final baseCents = totalCents ~/ installments;
    final remainderCents = totalCents - (baseCents * installments);

    return List.generate(installments, (index) {
      final isLast = index == installments - 1;
      final cents = baseCents + (isLast ? remainderCents : 0);

      return ScheduledPaymentRecord(
        id: 'legacy_${index + 1}',
        amount: cents / 100,
        dueDate: DateTime(
          nextDueDate.year,
          nextDueDate.month + index,
          nextDueDate.day,
        ),
      );
    });
  }
}
