import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../models/circle.dart';
import '../app_scope.dart';
import 'add_expense_screen.dart';
import '../service/service_exception.dart';
import 'createCircle_form.dart';

enum _CircleAction {edit, delete}

class CircleDetailScreen extends StatefulWidget {
  const CircleDetailScreen({super.key, required this.circle});

  final Circle circle;

  // Theme colors
  static const cardColor = Color(0xFFE6D9FC);
  static const primary = Color(0xFFE6D9FC);
  static const textColor = Colors.black;
  static const hintColor = Colors.black;

  @override
  State<CircleDetailScreen> createState() => _CircleDetailScreenState();
}

class _CircleDetailScreenState extends State<CircleDetailScreen> {
  late Circle _circle = widget.circle;
  // Show an amount with a currency sign, e.g. 300 -> $300.
  String formatAmount(int amount) => '\$$amount';

  Future<void> _editCircle() async {
    final updated = await showDialog<Circle>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: SizedBox(
          width: 520,
          height: MediaQuery.sizeOf(dialogContext).height * 0.8,
          child: CreateCircleForm(circle: _circle),
        ),
      ),
    );

    if (updated == null || !mounted) return;

    setState(() => _circle = updated);
  }

  Future<void> _deleteCircle() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete circle?'),
        content: Text(
          'Delete "${_circle.name}" and all its expenses and settlements?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      AppScope.of(context).circles.delete(_circle.id);
      Navigator.pop(context);
    } on ServiceException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }  

  Future<void> settleDebt(
    String debtorId,
    String creditorId,
    int amount,
  ) async {
    // Ask before recording the payment, so one wrong tap does nothing.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Settle this debt?'),
        content: Text('Record a payment of ${formatAmount(amount)}?'),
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
        circleId: widget.circle.id,
        payerId: debtorId,
        receiverId: creditorId,
        amount: amount,
        note: 'Debt settlement',
      );

      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment recorded successfully!')),
      );
    } on ServiceException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Widget buildBalanceCard() {
    final debts = AppScope.of(context).balances.debts(widget.circle.id);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: CircleDetailScreen.cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Balances',
            style: TextStyle(
              color: CircleDetailScreen.textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          if (debts.isEmpty)
            const Text(
              'Everyone is settled up!',
              style: TextStyle(color: CircleDetailScreen.hintColor),
            )
          else
            ...debts.map((debt) {
              final debtor = widget.circle.members.firstWhere(
                (member) => member.id == debt.fromId,
              );

              final creditor = widget.circle.members.firstWhere(
                (member) => member.id == debt.toId,
              );

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    // Debtor and creditor names
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${debtor.name} owes ${creditor.name}',
                            style: const TextStyle(
                              color: CircleDetailScreen.textColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Outstanding balance',
                            style: TextStyle(
                              color: CircleDetailScreen.hintColor,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Amount and Settle button
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatAmount(debt.amount),
                          style: const TextStyle(
                            color: CircleDetailScreen.textColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () {
                            settleDebt(debt.fromId, debt.toId, debt.amount);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CircleDetailScreen.primary,
                            foregroundColor: CircleDetailScreen.textColor,
                          ),
                          child: const Text('Settle'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget buildExpenseSummary(List<Expense> expenses) {
    final total = expenses.fold<int>(0, (sum, expense) => sum + expense.amount);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: CircleDetailScreen.cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Expenses',
            style: TextStyle(color: CircleDetailScreen.hintColor, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            formatAmount(total),
            style: const TextStyle(
              color: CircleDetailScreen.textColor,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${expenses.length} expenses recorded',
            style: const TextStyle(color: CircleDetailScreen.hintColor),
          ),
        ],
      ),
    );
  }

  Widget buildExpenseItem(Expense expense) {
    // Find the member who paid for this expense.
    final payer = widget.circle.members.firstWhere(
      (member) => member.id == expense.paidById,
      orElse: () => widget.circle.members.first,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CircleDetailScreen.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // Expense category icon
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: CircleDetailScreen.primary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              getCategoryIcon(expense.category),
              color: CircleDetailScreen.textColor,
            ),
          ),

          const SizedBox(width: 12),

          // Expense details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  style: const TextStyle(
                    color: CircleDetailScreen.textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Paid by ${payer.name}',
                  style: const TextStyle(
                    color: CircleDetailScreen.hintColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Expense amount
          Text(
            formatAmount(expense.amount),
            style: const TextStyle(
              color: CircleDetailScreen.textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  IconData getCategoryIcon(ExpenseCategory category) => switch (category) {
    ExpenseCategory.food => Icons.restaurant,
    ExpenseCategory.bills => Icons.receipt_long,
    ExpenseCategory.travel => Icons.flight,
    ExpenseCategory.others => Icons.category,
  };

  Widget buildExpenseList(List<Expense> expenses) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Expenses',
          style: TextStyle(
            color: CircleDetailScreen.textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),

        if (expenses.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No expenses yet.',
                style: TextStyle(color: CircleDetailScreen.hintColor),
              ),
            ),
          )
        else
          ...expenses.map(buildExpenseItem),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final expenses = AppScope.of(context).expenses
        .getByCircle(widget.circle.id);

    return Scaffold(
      backgroundColor: const Color(0xFFE6D9FC),

      appBar: AppBar(
        backgroundColor: const Color(0xFFE6D9FC),
        foregroundColor: CircleDetailScreen.textColor,
        title: Text(widget.circle.name),
        actions: [
          PopupMenuButton<_CircleAction>(
            icon: const Icon(Icons.more_vert),
            tooltip: 'Circle options',
            onSelected: (action) async {
              switch (action) {
                case _CircleAction.edit:
                  await _editCircle();
                case _CircleAction.delete:
                  await _deleteCircle();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _CircleAction.edit,
                child: Text('Edit'),
              ),
              PopupMenuItem(
                value: _CircleAction.delete,
                child: Text('Delete'),
              ),
            ],
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Circle information
          buildBalanceCard(),
          const SizedBox(height: 16),

          buildExpenseSummary(expenses),
          const SizedBox(height: 16),
          buildExpenseList(expenses),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: CircleDetailScreen.primary,
        foregroundColor: CircleDetailScreen.textColor,
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddExpenseScreen(circle: widget.circle),
            ),
          );

          if (!mounted) return;

          setState(() {});
        },
      ),
    );
  }
}
