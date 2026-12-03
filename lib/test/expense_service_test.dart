import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_project/model/currency.dart';
import 'package:mobile_project/model/participant.dart';
import 'package:mobile_project/model/trip.dart';
import 'package:mobile_project/service/expense_service.dart';

void main() {
  group('ExpenseService', () {
    late ExpenseService expenseService;
    late Trip trip;
    late Participant tech;
    late Participant dara;

    setUp(() {
      expenseService = ExpenseService();
      tech = Participant(id: 'p1', name: 'Tech');
      dara = Participant(id: 'p2', name: 'Dara');

      trip = Trip(
        id: 't1',
        name: 'Weekend Dinner',
        currency: Currency.USD,
        participants: [tech, dara],
      );
    });

    test('adds and lists an expense', () {
      expenseService.addExpense(
        trip: trip,
        title: 'Dinner',
        amount: 30,
        paidBy: tech,
        splitBetween: [tech, dara],
      );

      expect(expenseService.getExpenses(trip), hasLength(1));
      expect(expenseService.getExpenses(trip).first.title, 'Dinner');
    });

    test('updates an expense', () {
      final expense = expenseService.addExpense(
        trip: trip,
        title: 'Dinner',
        amount: 30,
        paidBy: tech,
        splitBetween: [tech, dara],
      );

      expenseService.updateExpense(
        trip: trip,
        expenseId: expense.id,
        title: 'Lunch',
        amount: 20,
        paidBy: dara,
        splitBetween: [tech, dara],
        date: DateTime(2026, 1, 2),
      );

      expect(expense.title, 'Lunch');
      expect(expense.amount, 20);
      expect(expense.paidBy, dara);
    });

    test('rejects an expense with an invalid amount', () {
      expect(
        () => expenseService.addExpense(
          trip: trip,
          title: 'Dinner',
          amount: 0,
          paidBy: tech,
          splitBetween: [tech, dara],
        ),
        throwsArgumentError,
      );

      expect(expenseService.getExpenses(trip), isEmpty);
    });

    test('rejects an expense paid by someone outside the trip', () {
      final outsider = Participant(id: 'p3', name: 'Alex');

      expect(
        () => expenseService.addExpense(
          trip: trip,
          title: 'Dinner',
          amount: 30,
          paidBy: outsider,
          splitBetween: [tech, dara],
        ),
        throwsArgumentError,
      );
    });

    test('deletes an expense', () {
      final expense = expenseService.addExpense(
        trip: trip,
        title: 'Dinner',
        amount: 30,
        paidBy: tech,
        splitBetween: [tech, dara],
      );

      expenseService.deleteExpense(trip, expense.id);

      expect(expenseService.getExpenses(trip), isEmpty);
    });
  });
}