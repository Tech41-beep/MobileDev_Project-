import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_project/model/currency.dart';
import 'package:mobile_project/model/expense.dart';
import 'package:mobile_project/model/participant.dart';
import 'package:mobile_project/model/repayment.dart';
import 'package:mobile_project/model/trip.dart';
import 'package:mobile_project/service/balance_service.dart';

void main() {
  group('BalanceService', () {
    late BalanceService balanceService;
    late Participant tech;
    late Participant dara;
    late Trip trip;

    setUp(() {
      balanceService = BalanceService();
      tech = Participant(id: 'p1', name: 'Tech');
      dara = Participant(id: 'p2', name: 'Dara');

      trip = Trip(
        id: 't1',
        name: 'Weekend Dinner',
        currency: Currency.USD,
        participants: [tech, dara],
      );
    });


    test('starts with zero balances when there are no expenses', () {
      final balances = balanceService.calculateBalances(trip);

      expect(balances, hasLength(2));
      expect(balances.every((balance) => balance.amount == 0), isTrue);
    });

    test('calculates an equal expense split', () {
      trip.addExpense(
        Expense(
          id: 'e1',
          title: 'Dinner',
          amount: 30,
          paidBy: tech,
          splitBetween: [tech, dara],
          date: DateTime(2026, 1, 1),
        ),
      );

      final balances = balanceService.calculateBalances(trip);
      final techBalance =
          balances.firstWhere((balance) => balance.participant.id == 'p1');
      final daraBalance =
          balances.firstWhere((balance) => balance.participant.id == 'p2');

      expect(techBalance.amount, 15);
      expect(daraBalance.amount, -15);
    });

    test('applies a repayment to the balances', () {
      trip.addExpense(
        Expense(
          id: 'e1',
          title: 'Dinner',
          amount: 20,
          paidBy: tech,
          splitBetween: [tech, dara],
          date: DateTime(2026, 1, 1),
        ),
      );

      trip.addRepayment(
        Repayment(
          id: 'r1',
          title: 'Partial repayment',
          amount: 5,
          paidBy: dara,
          paidTo: tech,
          date: DateTime(2026, 1, 2),
        ),
      );

      final balances = balanceService.calculateBalances(trip);
      final techBalance =
          balances.firstWhere((balance) => balance.participant.id == 'p1');
      final daraBalance =
          balances.firstWhere((balance) => balance.participant.id == 'p2');

      expect(techBalance.amount, 5);
      expect(daraBalance.amount, -5);
    });

    test('returns balances using the trip currency', () {
      final khrTrip = Trip(
        id: 't2',
        name: 'Market Trip',
        currency: Currency.KHR,
        participants: [tech, dara],
      );

      final balances = balanceService.calculateBalances(khrTrip);

      expect(
        balances.every((balance) => balance.currency == Currency.KHR),
        isTrue,
      );
    });
  });
}