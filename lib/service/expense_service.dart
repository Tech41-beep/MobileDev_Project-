
import '../model/expense.dart';
import '../model/participant.dart';
import '../model/trip.dart';

class ExpenseService {
  int nextId = 1;

  // 1. Add a new expense
  Expense addExpense({
    required Trip trip,
    required String title,
    required double amount,
    required Participant paidBy,
    required List<Participant> splitBetween,
    DateTime? date,
  }) {
    final expense = Expense(
      id: 'expense-${nextId++}',
      title: title,
      amount: amount,
      paidBy: paidBy,
      splitBetween: splitBetween,
      date: date,
    );

    trip.addExpense(expense);
    return expense;
  }

  // 2. Get all expenses
  List<Expense> getExpenses(Trip trip) {
    return trip.expenses;
  }

  // 3. Update an expense
  void updateExpense({
    required Trip trip,
    required String expenseId,
    required String title,
    required double amount,
    required Participant paidBy,
    required List<Participant> splitBetween,
    required DateTime date,
  }) {
    final expense = trip.expenses.firstWhere(
      (e) => e.id == expenseId,
    );

    expense.update(
      title: title,
      amount: amount,
      paidBy: paidBy,
      splitBetween: splitBetween,
      date: date,
    );
  }

  // 4. Delete an expense
  void deleteExpense(Trip trip, String expenseId) {
    trip.expenses.removeWhere(
      (expense) => expense.id == expenseId,
    );
  }
}
