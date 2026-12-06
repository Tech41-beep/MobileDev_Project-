
class Debt {
  const Debt({required this.fromId, required this.toId, required this.amount});

  final String fromId;
  final String toId;
  final int amount;

  @override
  bool operator ==(Object other) =>
      other is Debt &&
      other.fromId == fromId &&
      other.toId == toId &&
      other.amount == amount;

  @override
  int get hashCode => Object.hash(fromId, toId, amount);

  @override
  String toString() => 'Debt($fromId -> $toId: $amount)';
}

/// Figures for the "Circle Summary" card on the dashboard.
class CircleSummary {
  const CircleSummary({
    required this.totalSpent,
    required this.yourShare,
    required this.netBalance,
  });

  final int totalSpent;
  final int yourShare;

  /// Positive: you will receive money. Negative: you owe money.
  final int netBalance;

  bool get isSettled => netBalance == 0;
}
