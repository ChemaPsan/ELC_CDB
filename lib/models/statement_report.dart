enum StatementItemDirection { income, expense, transfer }

enum StatementItemSection { movement, receivableDue, payableDue }

class StatementItem {
  final String id;
  final DateTime date;
  final String typeLabel;
  final String concept;
  final String person;
  final double amount;
  final String? note;
  final String? relatedId;
  final StatementItemDirection direction;
  final StatementItemSection section;
  final bool isPending;
  final bool isSettled;

  const StatementItem({
    required this.id,
    required this.date,
    required this.typeLabel,
    required this.concept,
    required this.person,
    required this.amount,
    required this.direction,
    this.section = StatementItemSection.movement,
    this.isPending = false,
    this.isSettled = true,
    this.note,
    this.relatedId,
  });

  bool get isScheduled => section != StatementItemSection.movement;
}

class StatementSummary {
  final double totalIncome;
  final double totalExpense;
  final double netResult;
  final double savingContributions;
  final double debtPaymentsReceived;
  final double payablePaymentsMade;
  final double receivableDueInPeriod;
  final double payableDueInPeriod;
  final double currentReceivablePending;
  final double currentPayablePending;
  final int movementCount;

  const StatementSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.netResult,
    required this.savingContributions,
    required this.debtPaymentsReceived,
    required this.payablePaymentsMade,
    required this.receivableDueInPeriod,
    required this.payableDueInPeriod,
    required this.currentReceivablePending,
    required this.currentPayablePending,
    required this.movementCount,
  });
}
