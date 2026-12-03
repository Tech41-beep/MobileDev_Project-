import 'participant.dart';

class Expense {
  final String id;
  String title;
  double amount;
  Participant paidBy;
  List<Participant> splitBetween;
  DateTime date;
  
  Expense({
    required this.id,
    required String title,
    required this.amount,
    required this.paidBy,
    required List<Participant> splitBetween,
    DateTime? date,
  })  : title = title.trim(),
        splitBetween = List<Participant>.from(splitBetween),
        date = date ?? DateTime.now() {
    if (id.trim().isEmpty) {
      throw ArgumentError('Expense ID cannot be empty');
    }
    if (this.title.isEmpty) {
      throw ArgumentError('Expense title cannot be empty');
    }
    if (amount <= 0) {
      throw ArgumentError('Expense amount must be greater than zero');
    }
    if (this.splitBetween.isEmpty) {
      throw ArgumentError('Choose at least one participant to split with');
    }
  }

  double get amountPerPerson => amount / splitBetween.length;

  void update({
    required String title,
    required double amount,
    required Participant paidBy,
    required List<Participant> splitBetween,
    required DateTime date,
  }) {
    final newTitle = title.trim();

    if (newTitle.isEmpty) {
      throw ArgumentError('Expense title cannot be empty');
    }
    if (amount <= 0) {
      throw ArgumentError('Expense amount must be greater than zero');
    }
    if (splitBetween.isEmpty) {
      throw ArgumentError('Choose at least one participant to split with');
    }

    this.title = newTitle;
    this.amount = amount;
    this.paidBy = paidBy;
    this.splitBetween = List<Participant>.from(splitBetween);
    this.date = date;
  }
}