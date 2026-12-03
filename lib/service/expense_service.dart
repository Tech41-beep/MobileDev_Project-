import '../model/expense.dart';
import '../model/participant.dart';
import '../model/trip.dart';

class ExpenseService {
  int _nextExpenseId = 1;

  Expense addExpense({
    required Trip trip,
    required String title,
    required double amount,
    required Participant paidBy,
    required List<Participant> splitBetween,
    DateTime? date,
  }) {
    final expense = Expense(
      id: 'expense-${_nextExpenseId++}',
      title: title,
      amount: amount,
      paidBy: paidBy,
      splitBetween: splitBetween,
      date: date,
    );

    trip.addExpense(expense);
    return expense;
  }

  List<Expense> getExpenses(Trip trip) {
    return List<Expense>.from(trip.expenses);
  }

  void updateExpense({
    required Trip trip,
    required String expenseId,
    required String title,
    required double amount,
    required Participant paidBy,
    required List<Participant> splitBetween,
    required DateTime date,
  }) {
    final expense = _findExpense(trip, expenseId);

    expense.update(
      title: title,
      amount: amount,
      paidBy: paidBy,
      splitBetween: splitBetween,
      date: date,
    );
  }

  void deleteExpense(Trip trip, String expenseId) {
    final expense = _findExpense(trip, expenseId);
    trip.expenses.remove(expense);
  }

  Expense _findExpense(Trip trip, String expenseId) {
    for (final expense in trip.expenses) {
      if (expense.id == expenseId) {
        return expense;
      }
    }

    throw ArgumentError('Expense was not found');
  }
}