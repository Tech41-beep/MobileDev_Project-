import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_project/models/balance.dart';
import 'package:mobile_project/models/circle.dart';
import 'package:mobile_project/models/member.dart';
import 'package:mobile_project/models/settlement.dart';
import 'package:mobile_project/service/balance_service.dart';
import 'package:mobile_project/service/circle_service.dart';
import 'package:mobile_project/service/data_store.dart';
import 'package:mobile_project/service/expense_service.dart';

void main() {
  late DataStore store;
  late BalanceService balanceService;
  late Circle circle;
  late String kimId;
  late Member lay;
  late Member dara;

  // Before every test:
  // Kim pays 300 sen for dinner, split equally between Kim, Lay and Dara.
  // So each person's share is 100 sen.
  setUp(() {
    store = DataStore();
    final circleService = CircleService(store);
    final expenseService = ExpenseService(store);
    balanceService = BalanceService(store);

    circle = circleService.create(name: 'Trip', ownerName: 'Kim');
    kimId = circle.ownerId;
    lay = circleService.addMember(circle.id, 'Lay');
    dara = circleService.addMember(circle.id, 'Dara');

    expenseService.add(
      circleId: circle.id,
      title: 'Dinner',
      amount: 300,
      paidById: kimId,
      date: DateTime(2026, 12, 1),
      memberIds: [kimId, lay.id, dara.id],
    );
  });

  // Test 1
  test('The payer gets money back and the others owe money', () {
    final balances = balanceService.netBalances(circle.id);

    // Kim paid 300 but only used 100, so Kim should get 200 back.
    expect(balances[kimId], 200);
    // Lay and Dara each owe 100.
    expect(balances[lay.id], -100);
    expect(balances[dara.id], -100);
  });

  // Test 2
  test('All balances add up to zero', () {
    final balances = balanceService.netBalances(circle.id);

    int total = 0;
    for (var balance in balances.values) {
      total = total + balance;
    }

    expect(total, 0);
  });

  // Test 3
  test('Debts: Lay and Dara each pay Kim 100', () {
    final debts = balanceService.debts(circle.id);

    expect(debts.length, 2);
    expect(debts, contains(Debt(fromId: lay.id, toId: kimId, amount: 100)));
    expect(debts, contains(Debt(fromId: dara.id, toId: kimId, amount: 100)));
  });

  // Test 4
  test('After Lay pays Kim back, Lay is settled', () {
    // Lay gives Kim 100 sen.
    store.settlements['s1'] = Settlement(
      id: 's1',
      circleId: circle.id,
      payerId: lay.id,
      receiverId: kimId,
      amount: 100,
      settledAt: DateTime(2026, 12, 2),
    );

    final balances = balanceService.netBalances(circle.id);

    expect(balances[lay.id], 0);
    expect(balances[kimId], 100); // Kim is still waiting for Dara.
  });

  // Test 5
  test('Summary for Kim: total spent, share and balance', () {
    final summary = balanceService.summary(circle.id, kimId);

    expect(summary.totalSpent, 300);
    expect(summary.yourShare, 100);
    expect(summary.netBalance, 200);
  });
}
