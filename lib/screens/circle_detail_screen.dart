
import 'package:flutter/material.dart';

import '../models/circle.dart';
import '../models/expense.dart';
import '../app_scope.dart';
import '../service/service_exception.dart';

import 'add_expense_screen.dart';
import 'edit_circle_screen.dart';
import 'createCircle_remove.dart';

class CircleDetailScreen extends StatefulWidget {
  const CircleDetailScreen({super.key, required this.circle});

  final Circle circle;

  @override
  State<CircleDetailScreen> createState() => _CircleDetailScreenState();
}

class _CircleDetailScreenState extends State<CircleDetailScreen> {
  late Circle circle = widget.circle;

  // Format the expense amount.
  String formatAmount(int amount) => '\$$amount';

  // Edit circle.
  Future<void> editCircle() async {
    final updated = await openEditCircleDialog(context, circle);

    if (updated != null && mounted) {
      setState(() => circle = updated);
    }
  }

  // Delete circle.
  Future<void> deleteCircle() async {
    final deleted = await deleteCircleWithConfirm(context, circle);

    if (deleted && mounted) {
      Navigator.pop(context);
    }
  }

  // Settle a debt.
  Future<void> settleDebt(String debtorId, String creditorId, int amount) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Settle this debt?'),
        content: Text('Pay ${formatAmount(amount)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Settle'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      AppScope.of(context).settlements.record(
        circleId: circle.id,
        payerId: debtorId,
        receiverId: creditorId,
        amount: amount,
        note: 'Debt settlement',
      );

      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment recorded!')),
      );
    } on ServiceException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  // Show member balances.
  Widget balanceCard() {
    final debts = AppScope.of(context).balances.debts(circle.id);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Balances',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            if (debts.isEmpty)
              const Text('Everyone is settled up!'),

            for (final debt in debts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${circle.members.firstWhere((m) => m.id == debt.fromId).name} owes '
                  '${circle.members.firstWhere((m) => m.id == debt.toId).name}',
                ),
                subtitle: Text(formatAmount(debt.amount)),
                trailing: ElevatedButton(
                  onPressed: () => settleDebt(
                    debt.fromId,
                    debt.toId,
                    debt.amount,
                  ),
                  child: const Text('Settle'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Show total expenses.
  Widget expenseSummary(List<Expense> expenses) {
    int total = 0;

    for (final expense in expenses) {
      total += expense.amount;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Total Expenses'),
            Text(
              formatAmount(total),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text('${expenses.length} expenses recorded'),
          ],
        ),
      ),
    );
  }

  // Get icon based on expense category.
  IconData getCategoryIcon(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return Icons.restaurant;
      case ExpenseCategory.bills:
        return Icons.receipt_long;
      case ExpenseCategory.travel:
        return Icons.flight;
      case ExpenseCategory.others:
        return Icons.category;
    }
  }

  // Show one expense.
  Widget expenseItem(Expense expense) {
    final payer = circle.members.firstWhere(
      (member) => member.id == expense.paidById,
      orElse: () => circle.members.first,
    );

    return Card(
      child: ListTile(
        leading: Icon(getCategoryIcon(expense.category)),
        title: Text(expense.title),
        subtitle: Text('Paid by ${payer.name}'),
        trailing: Text(
          formatAmount(expense.amount),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // Show all expenses.
  Widget expenseList(List<Expense> expenses) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Expenses',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 10),

        if (expenses.isEmpty)
          const Center(child: Text('No expenses yet.')),

        for (final expense in expenses)
          expenseItem(expense),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final expenses = AppScope.of(context).expenses.getByCircle(circle.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(circle.name),
        actions: [
          PopupMenuButton(
            onSelected: (value) {
              if (value == 'edit') editCircle();
              if (value == 'delete') deleteCircle();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          balanceCard(),
          const SizedBox(height: 16),

          expenseSummary(expenses),
          const SizedBox(height: 16),

          expenseList(expenses),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddExpenseScreen(circle: circle),
            ),
          );

          if (mounted) setState(() {});
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
      ),
    );
  }
}
