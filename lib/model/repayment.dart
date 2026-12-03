import 'participant.dart';

class Repayment {
  final String id;
  String title;
  double amount;
  Participant paidBy;
  Participant paidTo;
  DateTime date;

  Repayment({
    required this.id,
    required String title,
    required this.amount,
    required this.paidBy,
    required this.paidTo,
    DateTime? date,
  })  : title = title.trim(),
        date = date ?? DateTime.now() {
    if (id.trim().isEmpty) {
      throw ArgumentError('Repayment ID cannot be empty');
    }
    if (this.title.isEmpty) {
      throw ArgumentError('Repayment title cannot be empty');
    }
    if (amount <= 0) {
      throw ArgumentError('Repayment amount must be greater than zero');
    }
    if (paidBy.id == paidTo.id) {
      throw ArgumentError('A participant cannot repay themselves');
    }
  }
}