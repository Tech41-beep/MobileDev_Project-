
import 'package:flutter/material.dart';

import '../models/circle.dart';
import '../models/expense.dart';
import '../app_scope.dart';
import '../service/service_exception.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key, required this.circle});

  final Circle circle;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {

  final titleController = TextEditingController();
  final amountController = TextEditingController();

  ExpenseCategory category = ExpenseCategory.others;
  String? payer;
  DateTime date = DateTime.now();

  Set<String> selectedMembers = {};

  @override
  void initState() {
    super.initState();

    // Select the first member as payer.
    if (widget.circle.members.isNotEmpty) {
      payer = widget.circle.members.first.id;
    }

    // Select all members.
    for (var member in widget.circle.members) {
      selectedMembers.add(member.id);
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  // Save expense.
  void saveExpense() {
    String title = titleController.text.trim();
    int? amount = int.tryParse(amountController.text);

    if (title.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid expense details')),
      );
      return;
    }

    if (payer == null || selectedMembers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select payer and members')),
      );
      return;
    }

    try {
      AppScope.of(context).expenses.add(
        circleId: widget.circle.id,
        title: title,
        amount: amount,
        paidById: payer!,
        date: date,
        category: category,
        splitType: SplitType.equally,
        memberIds: selectedMembers.toList(),
      );

      Navigator.pop(context);
    } on ServiceException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Expense')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Expense title.
            const Text('Expense Title'),
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                hintText: 'e.g. Dinner',
              ),
            ),

            const SizedBox(height: 20),

            // Expense amount.
            const Text('Amount'),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Enter amount',
              ),
            ),

            const SizedBox(height: 20),

            // Select category.
            const Text('Category'),
            DropdownButtonFormField<ExpenseCategory>(
              value: category,
              items: ExpenseCategory.values.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item.name.toUpperCase()),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => category = value);
                }
              },
            ),

            const SizedBox(height: 20),

            // Select payer.
            const Text('Paid by'),
            DropdownButtonFormField<String>(
              value: payer,
              items: widget.circle.members.map((member) {
                return DropdownMenuItem(
                  value: member.id,
                  child: Text(member.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => payer = value);
              },
            ),

            const SizedBox(height: 20),

            // Select date.
            OutlinedButton(
              onPressed: () async {
                final result = await showDatePicker(
                  context: context,
                  initialDate: date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );

                if (result != null) {
                  setState(() => date = result);
                }
              },
              child: Text(
                'Date: ${date.day}/${date.month}/${date.year}',
              ),
            ),

            const SizedBox(height: 20),

            // Select participants.
            const Text(
              'Who participated?',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            for (var member in widget.circle.members)
              CheckboxListTile(
                title: Text(member.name),
                value: selectedMembers.contains(member.id),

                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      selectedMembers.add(member.id);
                    } else {
                      selectedMembers.remove(member.id);
                    }
                  });
                },
              ),

            const SizedBox(height: 20),

            // Save button.
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveExpense,
                child: const Text('Save Expense'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
