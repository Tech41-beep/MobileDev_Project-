import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../service/service_exception.dart';
import '../models/circle.dart';
import '../models/member.dart';

class CreateCircleForm extends StatefulWidget {
  const CreateCircleForm({super.key, this.circle});

  final Circle? circle;

  @override
  State<CreateCircleForm> createState() => _CreateCircleFormState();
}

class _CreateCircleFormState extends State<CreateCircleForm> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final memberController = TextEditingController();

  String emoji = '✈️';
  String purpose = 'Travel';

  DateTime? startDate;
  DateTime? endDate;

  List<String> members = [];

  final emojis = ['✈️', '🍕', '🏠', '🎓', '🎮', '🛍️', '🎉', '🏕️'];

  final purposes = [
    'Travel',
    'Food & Dining',
    'Household',
    'Study / Project',
    'Shopping',
    'Entertainment',
    'Other',
  ];

  // Theme colors
  static const cardColor = Color(0xFFE6D9FC);
  static const primary = Color(0xFFE6D9FC);
  static const textColor = Colors.black;
  static const hintColor = Colors.black;

  @override
  void initState() {
    super.initState();

    final circle = widget.circle;
    if (circle == null) return;

    nameController.text = circle.name;
    descriptionController.text = circle.description;
    emoji = circle.emoji;
    purpose = circle.purpose;
    startDate = circle.startDate;
    endDate = circle.endDate;

    members = [
      for (final member in circle.members)
        if (member.id != circle.ownerId) member.name,
    ];

    if (!emojis.contains(emoji)) emojis.add(emoji);
    if (!purposes.contains(purpose)) purposes.add(purpose);
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    memberController.dispose();
    super.dispose();
  }

  // Select start or end date
  Future<void> selectDate(bool isStart) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (date == null) return;

    setState(() {
      if (isStart) {
        startDate = date;
      } else {
        endDate = date;
      }
    });
  }

  // Add member
  void addMember() {
    final name = memberController.text.trim();

    if (name.isEmpty || members.contains(name)) return;

    setState(() {
      members.add(name);
      memberController.clear();
    });
  }

  // Create circle using CircleService
  void saveCircle() {
    if (!formKey.currentState!.validate()) return;

    // The end date cannot be before the start date.
    if (startDate != null && endDate != null && endDate!.isBefore(startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End date must be after start date')),
      );
      return;
    }

    try {
      final existing = widget.circle;

      if (existing != null) {
        final updated = _saveEditedCircle(existing.id);
        Navigator.pop(context, updated);
        return;
      }

      final circle = AppScope.of(context).circles.create(
        name: nameController.text,
        ownerName: 'You',
        description: descriptionController.text,
        emoji: emoji,
        purpose: purpose,
        startDate: startDate,
        endDate: endDate,
        memberNames: members,
      );

      Navigator.pop(context, circle);
    } on ServiceException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Circle _saveEditedCircle(String circleId) {
    final services = AppScope.of(context);
    final current = services.circles.getById(circleId);

    final owner = current.members.firstWhere(
      (member) => member.id == current.ownerId,
    );

    final existingByName = {
      for (final member in current.members) member.name.toLowerCase(): member,
    };

    final selectedNames = {owner.name.toLowerCase()};
    final updatedMembers = [owner];

    for (final name in members) {
      final cleanName = name.trim();
      final key = cleanName.toLowerCase();

      if (!selectedNames.add(key)) {
        throw ServiceException('$cleanName is already in this circle');
      }

      final existing = existingByName[key];

      updatedMembers.add(
        existing?.copyWith(name: cleanName) ??
            Member(id: services.circles.generateId('member'), name: cleanName),
      );
    }

    final expenses = services.expenses.getByCircle(circleId);
    final settlements = services.settlements.getByCircle(circleId);

    for (final member in current.members) {
      if (selectedNames.contains(member.name.toLowerCase())) continue;

      final hasExpense = expenses.any((expense) => expense.involves(member.id));
      final hasSettlement = settlements.any(
        (payment) =>
            payment.payerId == member.id || payment.receiverId == member.id,
      );

      if (hasExpense || hasSettlement) {
        throw const ServiceException('This member has expenses or settlements');
      }
    }

    return services.circles.save(
      Circle(
        id: current.id,
        ownerId: current.ownerId,
        createdAt: current.createdAt,
        color: current.color,
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
        emoji: emoji,
        purpose: purpose,
        startDate: startDate,
        endDate: endDate,
        members: updatedMembers,
      ),
    );
  }

  // Reusable input decoration
  InputDecoration decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: hintColor),
      filled: true,
      fillColor: cardColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }

  // Reusable section
  Widget section(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: const TextStyle(color: textColor)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  // Reusable dropdown
  Widget dropdown(
    String value,
    List<String> items,
    Function(String) onChanged, {
    double fontSize = 14,
    bool isEmoji = false,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      dropdownColor: cardColor,
      style: TextStyle(color: textColor, fontSize: fontSize),
      decoration: decoration(''),
      items: items.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(
            item,
            style: TextStyle(
              fontSize: isEmoji ? 25 : fontSize,
              color: textColor,
            ),
          ),
        );
      }).toList(),
      onChanged: (newValue) {
        if (newValue != null) {
          setState(() => onChanged(newValue));
        }
      },
    );
  }

  // Date selection button
  Widget dateButton(String title, DateTime? date, bool isStart) {
    return Expanded(
      child: ElevatedButton(
        onPressed: () => selectDate(isStart),
        style: ElevatedButton.styleFrom(
          backgroundColor: cardColor,
          foregroundColor: textColor,
          padding: const EdgeInsets.all(15),
        ),
        child: Column(
          children: [
            Text(title),
            const SizedBox(height: 8),
            Text(
              date == null
                  ? 'Select date'
                  : '${date.day}/${date.month}/${date.year}',
            ),
            const Icon(Icons.calendar_month),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(color: textColor);

    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Create your circle',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Bring your friends together and split expenses.',
            style: TextStyle(color: hintColor),
          ),

          const SizedBox(height: 25),

          // Circle name
          section(
            'Circle name',
            TextFormField(
              controller: nameController,
              style: style,
              decoration: decoration('Enter circle name'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Please enter a circle name'
                  : null,
            ),
          ),

          section(
            'Circle emoji',
            dropdown(
              emoji,
              emojis,
              (value) => emoji = value,
              fontSize: 25,
              isEmoji: true,
            ),
          ),

          // Description
          section(
            'Description (Optional)',
            TextField(
              controller: descriptionController,
              maxLines: 2,
              style: style,
              decoration: decoration('What is this circle about?'),
            ),
          ),

          // Circle type
          section(
            'Circle type',
            dropdown(purpose, purposes, (value) => purpose = value),
          ),

          // Circle duration
          section(
            'Circle duration',
            Row(
              children: [
                dateButton('Start date', startDate, true),
                const SizedBox(width: 10),
                dateButton('End date', endDate, false),
              ],
            ),
          ),

          // Add members
          section(
            'Add members',
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: memberController,
                    style: style,
                    decoration: decoration('Enter member name'),
                    onSubmitted: (_) => addMember(),
                  ),
                ),
                IconButton(
                  onPressed: addMember,
                  icon: const Icon(Icons.add_circle, color: primary, size: 32),
                ),
              ],
            ),
          ),

          // Display members
          for (final name in members)
            Card(
              color: cardColor,
              child: ListTile(
                leading: const Icon(Icons.person, color: textColor),
                title: Text(name, style: style),
                trailing: IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  onPressed: () {
                    setState(() => members.remove(name));
                  },
                ),
              ),
            ),

          const SizedBox(height: 25),

          // Create button
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: saveCircle,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: textColor,
              ),
              child: const Text('Create Circle'),
            ),
          ),

          const SizedBox(height: 10),

          // Cancel button
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(foregroundColor: textColor),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
