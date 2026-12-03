import '../model/balance.dart';
import '../model/trip.dart';

class BalanceService {
  List<Balance> calculateBalances(Trip trip) {
    final balances = <String, Balance>{};

    // Start everyone at zero, including participants with no expenses.
    for (final participant in trip.participants) {
      balances[participant.id] = Balance(
        participant: participant,
        amount: 0,
        currency: trip.currency,
      );
    }

    for (final expense in trip.expenses) {
      final share = expense.amount / expense.splitBetween.length;

      for (final participant in expense.splitBetween) {
        balances[participant.id]!.amount -= share;
      }

      balances[expense.paidBy.id]!.amount += expense.amount;
    }

    for (final repayment in trip.repayments) {
      balances[repayment.paidBy.id]!.amount += repayment.amount;

      balances[repayment.paidTo.id]!.amount -= repayment.amount;
    }

    return balances.values.toList();
  }
}