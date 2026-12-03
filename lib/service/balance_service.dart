
import '../model/balance.dart';
import '../model/trip.dart';

class BalanceService {

  List<Balance> calculateBalances(Trip trip) {

    // 1. Create balance for everyone
    final balances = <String, Balance>{};

    for (final person in trip.participants) {
      balances[person.id] = Balance(
        participant: person,
        amount: 0,
        currency: trip.currency,
      );
    }

    // 2. Calculate expense shares
    for (final expense in trip.expenses) {

      final share =
          expense.amount / expense.splitBetween.length;

      // Each person pays their share
      for (final person in expense.splitBetween) {
        balances[person.id]!.amount -= share;
      }

      // Add full expense to the person who paid
      balances[expense.paidBy.id]!.amount += expense.amount;
    }

    // 3. Calculate repayments
    for (final repayment in trip.repayments) {

      // Person sending money
      balances[repayment.paidBy.id]!.amount += repayment.amount;
      
      // Person receiving money
      balances[repayment.paidTo.id]!.amount -= repayment.amount;
    }

    // 4. Return all balances
    return balances.values.toList();
  }
}
