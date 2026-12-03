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

      // Each person in the split owes their share.
      for (final participant in expense.splitBetween) {
        balances[participant.id]!.amount -= share;
      }

      // The payer gets credited for the full amount they paid.
      balances[expense.paidBy.id]!.amount += expense.amount;
    }

    for (final repayment in trip.repayments) {
      // The person who paid the repayment owes less.
      balances[repayment.paidBy.id]!.amount += repayment.amount;

      // The person who received the repayment should receive less.
      balances[repayment.paidTo.id]!.amount -= repayment.amount;
    }

    return balances.values.toList();
  }
}