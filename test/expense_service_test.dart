import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_project/models/circle.dart';
import 'package:mobile_project/models/member.dart';
import 'package:mobile_project/service/circle_service.dart';
import 'package:mobile_project/service/data_store.dart';
import 'package:mobile_project/service/expense_service.dart';
import 'package:mobile_project/service/service_exception.dart';

void main() {
  late DataStore store;
  late ExpenseService expenseService;
  late Circle circle;
  late String kimId;
  late Member lay;
  late Member dara;

  // Before every test: a circle "Trip" with Kim (owner), Lay and Dara.
  setUp(() {
    store = DataStore();
    final circleService = CircleService(store);
    expenseService = ExpenseService(store);

    circle = circleService.create(name: 'Trip', ownerName: 'Kim');
    kimId = circle.ownerId;
    lay = circleService.addMember(circle.id, 'Lay');
    dara = circleService.addMember(circle.id, 'Dara');
  });

  // Test 1
  test('Add an expense split equally between 3 people', () {
    final expense = expenseService.add(
      circleId: circle.id,
      title: 'Dinner',
      amount: 300,
      paidById: kimId,
      date: DateTime(2026, 12, 1),
      memberIds: [kimId, lay.id, dara.id],
    );

    expect(expense.title, 'Dinner');
    expect(expense.shares[kimId], 100);
    expect(expense.shares[lay.id], 100);
    expect(expense.shares[dara.id], 100);
  });

  // Test 2
  test('An expense with an empty title throws an error', () {
    expect(
      () => expenseService.add(
        circleId: circle.id,
        title: '',
        amount: 300,
        paidById: kimId,
        date: DateTime(2026, 12, 1),
        memberIds: [kimId, lay.id],
      ),
      throwsA(isA<ServiceException>()),
    );
  });

  // Test 3
  test('A payer who is not in the circle throws an error', () {
    expect(
      () => expenseService.add(
        circleId: circle.id,
        title: 'Taxi',
        amount: 300,
        paidById: 'stranger',
        date: DateTime(2026, 12, 1),
        memberIds: [kimId, lay.id],
      ),
      throwsA(isA<ServiceException>()),
    );
  });

  // Test 4
  test('Expenses are listed newest first', () {
    expenseService.add(
      circleId: circle.id,
      title: 'Old expense',
      amount: 100,
      paidById: kimId,
      date: DateTime(2026, 12, 1),
      memberIds: [kimId],
    );
    expenseService.add(
      circleId: circle.id,
      title: 'New expense',
      amount: 100,
      paidById: kimId,
      date: DateTime(2026, 12, 10),
      memberIds: [kimId],
    );

    final list = expenseService.getByCircle(circle.id);

    expect(list.length, 2);
    expect(list.first.title, 'New expense');
  });

  // Test 5
  test('Delete an expense', () {
    final expense = expenseService.add(
      circleId: circle.id,
      title: 'Coffee',
      amount: 200,
      paidById: kimId,
      date: DateTime(2026, 12, 1),
      memberIds: [kimId, lay.id],
    );

    expenseService.delete(expense.id);

    // The expense is gone, so looking it up throws an error.
    expect(
      () => expenseService.getById(expense.id),
      throwsA(isA<ServiceException>()),
    );
  });
}
