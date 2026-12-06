
import 'dart:math';

import '../models/balance.dart';
import 'data_store.dart';
import 'service_exception.dart';

/// This service calculates balances from expenses and settlements.
class BalanceService {
  // Constructor: receives the data store.
  BalanceService(this.store);

  // Store contains circles, expenses, and settlements.
  final DataStore store;

  // Calculate the balance of every member in a circle.
  Map<String, int> netBalances(String circleId) {

    // Find the circle using its ID.
    final circle = store.circles[circleId];

    // Check whether the circle exists.
    if (circle == null) {
      throw const ServiceException('Circle not found');
    }

    // Give every member an initial balance of zero.
    Map<String, int> balances = {};

    for (var member in circle.members) {
      balances[member.id] = 0;
    }

    // Calculate balances from expenses.
    for (var expense in store.expenses.values) {

      // Only calculate expenses belonging to this circle.
      if (expense.circleId == circleId) {

        // The person who paid gets a positive balance.
        balances[expense.paidById] =
            balances[expense.paidById]! + expense.amount;

        // Each member's share is deducted from their balance.
        expense.shares.forEach((memberId, share) {
          balances[memberId] = balances[memberId]! - share;
        });
      }
    }

    // Calculate balances from settlements.
    for (var settlement in store.settlements.values) {

      // Only calculate settlements belonging to this circle.
      if (settlement.circleId == circleId) {

        // The person who pays gets a positive balance.
        balances[settlement.payerId] =
            balances[settlement.payerId]! + settlement.amount;

        // The person who receives money gets a negative balance.
        balances[settlement.receiverId] =
            balances[settlement.receiverId]! - settlement.amount;
      }
    }

    // Return the final balances.
    return balances;
  }

  // Calculate who owes money to whom.
  List<Debt> debts(String circleId) {

    // Get the balance of every member.
    Map<String, int> balances = netBalances(circleId);

    // Create an empty list to store debts.
    List<Debt> debtList = [];

    // Continue until all debts are settled.
    while (true) {

      // Find the member with the lowest balance.
      String? debtorId;
      int lowestBalance = 0;

      for (var memberId in balances.keys) {
        if (balances[memberId]! < lowestBalance) {
          lowestBalance = balances[memberId]!;
          debtorId = memberId;
        }
      }

      // Find the member with the highest balance.
      String? creditorId;
      int highestBalance = 0;

      for (var memberId in balances.keys) {
        if (balances[memberId]! > highestBalance) {
          highestBalance = balances[memberId]!;
          creditorId = memberId;
        }
      }

      // Stop if nobody owes money or nobody should receive money.
      if (debtorId == null || creditorId == null) {
        break;
      }

      // Calculate the amount that should be paid.
      int paymentAmount = min(
        -lowestBalance,
        highestBalance,
      );

      // Add the debt information to the list.
      debtList.add(
        Debt(
          fromId: debtorId,
          toId: creditorId,
          amount: paymentAmount,
        ),
      );

      // Update the debtor's balance.
      balances[debtorId] = balances[debtorId]! + paymentAmount;

      // Update the creditor's balance.
      balances[creditorId] =
          balances[creditorId]! - paymentAmount;
    }

    // Return all payment instructions.
    return debtList;
  }

  // Get the financial summary for one member.
  CircleSummary summary(String circleId, String memberId) {

    // Get all members' balances.
    Map<String, int> balances = netBalances(circleId);

    // Check whether this member belongs to the circle.
    if (!balances.containsKey(memberId)) {
      throw const ServiceException('Member not found');
    }

    // Initialize total spending and personal share.
    int totalSpent = 0;
    int yourShare = 0;

    // Calculate spending information.
    for (var expense in store.expenses.values) {

      // Only use expenses from the selected circle.
      if (expense.circleId == circleId) {

        // Add the expense amount to total spending.
        totalSpent = totalSpent + expense.amount;

        // Add this member's share.
        yourShare = yourShare + (expense.shares[memberId] ?? 0);
      }
    }

    // Return the member's financial summary.
    return CircleSummary(
      totalSpent: totalSpent,
      yourShare: yourShare,
      netBalance: balances[memberId]!,
    );
  }
}
