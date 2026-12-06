enum ExpenseCategory { food, bills, travel, others }

enum SplitType { equally, byAmount, byPercentage }

class Expense {
  Expense({
    required this.id,
    required this.circleId,
    required this.title,
    required this.amount,
    required this.paidById,
    required this.date,
    required this.splitType,
    required Map<String, int> shares,
    this.category = ExpenseCategory.others,
  }) : shares = Map.unmodifiable(shares);

  final String id;
  final String circleId;
  final String title;

  /// Total in sen.
  final int amount;
  final String paidById;
  final DateTime date;
  final ExpenseCategory category;
  final SplitType splitType;

  /// Member id to the amount (sen) that member owes. Sums to [amount].
  final Map<String, int> shares;

  bool involves(String memberId) =>
      paidById == memberId || shares.containsKey(memberId);

  Map<String, dynamic> toJson() => {
    'id': id,
    'circleId': circleId,
    'title': title,
    'amount': amount,
    'paidById': paidById,
    'date': date.toIso8601String(),
    'category': category.name,
    'splitType': splitType.name,
    'shares': shares,
  };


}
