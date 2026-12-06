/// A payment already made from one member to another.
class Settlement {
  const Settlement({
    required this.id,
    required this.circleId,
    required this.payerId,
    required this.receiverId,
    required this.amount,
    required this.settledAt,
    this.note = '',
  });

  final String id;
  final String circleId;
  final String payerId;
  final String receiverId;

  /// Amount in sen.
  final int amount;
  final DateTime settledAt;
  final String note;

  Map<String, dynamic> toJson() => {
    'id': id,
    'circleId': circleId,
    'payerId': payerId,
    'receiverId': receiverId,
    'amount': amount,
    'settledAt': settledAt.toIso8601String(),
    'note': note,
  };

  
}
