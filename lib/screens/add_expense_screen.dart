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
  // Colors
  static const backgroundColor = Color(0xFF171329);
  static const cardColor = Color(0xFF211B3A);
  static const primaryColor = Color(0xFF514078);
  static const textColor = Color(0xFFF0ECFA);
  static const hintColor = Color(0xFFBDB6D0);

  // Controllers
  final titleController = TextEditingController();
  final amountController = TextEditingController();

  // Expense values
  ExpenseCategory selectedCategory = ExpenseCategory.others;
  String? selectedPayer;

  DateTime selectedDate = DateTime.now();

  // Selected participants
  final Set<String> selectedMembers = {};

  @override
  void initState() {
    super.initState();

    // Default payer: first member
    if (widget.circle.members.isNotEmpty) {
      selectedPayer = widget.circle.members.first.id;
    }

    // Select all members by default
    for (final member in widget.circle.members) {
      selectedMembers.add(member.id);
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  // Show message
  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date != null && mounted) setState(() => selectedDate = date);
  }

  // Reusable text field
  Widget buildTextField(
    String label,
    String hint,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: textColor, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),

        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(color: textColor),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: hintColor),
            filled: true,
            fillColor: cardColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  // Category dropdown
  Widget buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Category',
          style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),

        DropdownButtonFormField<ExpenseCategory>(
          value: selectedCategory,
          dropdownColor: cardColor,
          style: const TextStyle(color: textColor),
          decoration: InputDecoration(
            filled: true,
            fillColor: cardColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          items: ExpenseCategory.values.map((category) {
            return DropdownMenuItem(
              value: category,
              child: Text(category.name.toUpperCase()),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              selectedCategory = value!;
            });
          },
        ),
      ],
    );
  }

  // Payer dropdown
  Widget buildPayerSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Paid by',
          style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),

        DropdownButtonFormField<String>(
          value: selectedPayer,
          dropdownColor: cardColor,
          style: const TextStyle(color: textColor),
          decoration: InputDecoration(
            filled: true,
            fillColor: cardColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          items: widget.circle.members.map((member) {
            return DropdownMenuItem(value: member.id, child: Text(member.name));
          }).toList(),
          onChanged: (value) {
            setState(() {
              selectedPayer = value;
            });
          },
        ),
      ],
    );
  }

  // Participant selection
  Widget buildParticipantSelector() {
    final members = widget.circle.members;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Who participated?',
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            Text(
              '${selectedMembers.length}/${members.length} selected',
              style: const TextStyle(color: hintColor, fontSize: 12),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: members.map((member) {
              return CheckboxListTile(
                value: selectedMembers.contains(member.id),
                activeColor: primaryColor,
                checkColor: Colors.white,
                controlAffinity: ListTileControlAffinity.leading,

                title: Text(
                  member.name,
                  style: const TextStyle(color: textColor, fontSize: 14),
                ),

                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      selectedMembers.add(member.id);
                    } else {
                      selectedMembers.remove(member.id);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // Save expense
  void saveExpense() {
    final title = titleController.text.trim();
    final amount = int.tryParse(amountController.text.trim());

    // Validate title
    if (title.isEmpty) {
      showMessage('Please enter expense title');
      return;
    }

    // Validate amount
    if (amount == null || amount <= 0) {
      showMessage('Please enter a valid amount');
      return;
    }

    // Validate payer and participants
    if (selectedPayer == null || selectedMembers.isEmpty) {
      showMessage('Please select payer and members');
      return;
    }

    try {
      AppScope.of(context).expenses.add(
        circleId: widget.circle.id,
        title: title,
        amount: amount,
        paidById: selectedPayer!,
        date: selectedDate,
        category: selectedCategory,
        splitType: SplitType.equally,
        memberIds: selectedMembers.toList(),
      );

      Navigator.pop(context);
    } on ServiceException catch (e) {
      showMessage(e.message);
    }
  }

  // Main screen
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: textColor,
        title: const Text('Add Expense'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildTextField('Expense title', 'e.g. Dinner', titleController),

            const SizedBox(height: 20),

            buildTextField(
              'Amount',
              'Enter amount (whole number)',
              amountController,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 20),

            buildCategorySelector(),

            const SizedBox(height: 20),

            buildPayerSelector(),

            const SizedBox(height: 20),

            OutlinedButton.icon(
              onPressed: selectDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(
                'Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
              ),
              style: OutlinedButton.styleFrom(foregroundColor: textColor),
            ),

            const SizedBox(height: 30),

            buildParticipantSelector(),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 52,

              child: ElevatedButton(
                onPressed: saveExpense,

                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: textColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                child: const Text(
                  'Save Expense',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
