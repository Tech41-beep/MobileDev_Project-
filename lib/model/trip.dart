
import 'currency.dart';
import 'expense.dart';
import 'participant.dart';
import 'repayment.dart';

class Trip {
  final String id;
  String name;
  Currency currency;

  final List<Participant> participants;
  final List<Expense> expenses;
  final List<Repayment> repayments;

  Trip({
    required this.id,
    required String name,
    required this.currency,
    List<Participant>? participants,
    List<Expense>? expenses,
    List<Repayment>? repayments,
  })  : name = name.trim(),
        participants = participants ?? [],
        expenses = expenses ?? [],
        repayments = repayments ?? [] {
    if (this.name.isEmpty) {
      throw ArgumentError('Trip name cannot be empty');
    }
  }

  // Update trip name
  void updateName(String newName) {
    if (newName.trim().isEmpty) {
      throw ArgumentError('Trip name cannot be empty');
    }
    name = newName.trim();
  }

  // Add participant
  void addParticipant(Participant person) {
    if (participants.any((p) => p.id == person.id)) {
      throw ArgumentError('Participant already exists');
    }
    participants.add(person);
  }

  // Remove participant
  void removeParticipant(String id) {
    participants.removeWhere((p) => p.id == id);
  }

  // Add expense
  void addExpense(Expense expense) {
    expenses.add(expense);
  }

  // Remove expense
  void removeExpense(String id) {
    if (!expenses.any((e) => e.id == id)) {
      throw ArgumentError('Expense not found');
    }
    expenses.removeWhere((e) => e.id == id);
  }

  // Add repayment
  void addRepayment(Repayment repayment) {
  
    repayments.add(repayment);
  }

  // Remove repayment
  void removeRepayment(String id) {
    if (!repayments.any((r) => r.id == id)) {
      throw ArgumentError('Repayment not found');
    }
    repayments.removeWhere((r) => r.id == id);
  }
}
