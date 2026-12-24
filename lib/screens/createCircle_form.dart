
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
    'Travel', 'Food & Dining', 'Household',
    'Study / Project', 'Shopping', 'Entertainment', 'Other'
  ];

  static const purple = Color(0xFFE6D9FC);

  @override
  void initState() {
    super.initState();

    // Load existing circle when editing.
    if (widget.circle != null) {
      final circle = widget.circle!;

      nameController.text = circle.name;
      descriptionController.text = circle.description;
      emoji = circle.emoji;
      purpose = circle.purpose;
      startDate = circle.startDate;
      endDate = circle.endDate;

      for (final member in circle.members) {
        if (member.id != circle.ownerId) {
          members.add(member.name);
        }
      }

      if (!emojis.contains(emoji)) emojis.add(emoji);
      if (!purposes.contains(purpose)) purposes.add(purpose);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    memberController.dispose();
    super.dispose();
  }

  // Show a message.
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Select a date.
  Future<void> selectDate(bool isStart) async {
    final result = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (result == null) return;

    setState(() {
      if (isStart) {
        startDate = result;
      } else {
        endDate = result;
      }
    });
  }

  // Add a member.
  void addMember() {
    final name = memberController.text.trim();

    if (name.isEmpty || members.contains(name)) return;

    setState(() {
      members.add(name);
      memberController.clear();
    });
  }

  // Create or update circle.
  void saveCircle() {
    final name = nameController.text.trim();

    if (name.isEmpty) {
      showMessage('Please enter a circle name');
      return;
    }

    if (startDate != null &&
        endDate != null &&
        endDate!.isBefore(startDate!)) {
      showMessage('End date must be after start date');
      return;
    }

    try {
      // Editing existing circle.
      if (widget.circle != null) {
        final updated = updateCircle(widget.circle!.id);
        Navigator.pop(context, updated);
      } else {
        // Creating new circle.
        final circle = AppScope.of(context).circles.create(
          name: name,
          ownerName: 'You',
          description: descriptionController.text,
          emoji: emoji,
          purpose: purpose,
          startDate: startDate,
          endDate: endDate,
          memberNames: members,
        );

        Navigator.pop(context, circle);
      }
    } on ServiceException catch (e) {
      showMessage(e.message);
    }
  }

  // Update an existing circle.
  Circle updateCircle(String id) {
    final services = AppScope.of(context);
    final current = services.circles.getById(id);

    final owner = current.members.firstWhere(
      (member) => member.id == current.ownerId,
    );

    List<Member> updatedMembers = [owner];

    for (final name in members) {
      final cleanName = name.trim();

      final exists = current.members.any(
        (member) => member.name.toLowerCase() == cleanName.toLowerCase(),
      );

      if (updatedMembers.any(
        (member) => member.name.toLowerCase() == cleanName.toLowerCase(),
      )) {
        throw ServiceException('$cleanName is already in this circle');
      }

      if (exists) {
        updatedMembers.add(
          current.members.firstWhere(
            (member) => member.name.toLowerCase() == cleanName.toLowerCase(),
          ),
        );
      } else {
        updatedMembers.add(
          Member(
            id: services.circles.generateId('member'),
            name: cleanName,
          ),
        );
      }
    }

    // Check removed members.
    for (final member in current.members) {
      final stillExists = updatedMembers.any(
        (item) => item.id == member.id,
      );

      if (!stillExists) {
        final expenses = services.expenses.getByCircle(id);
        final settlements = services.settlements.getByCircle(id);

        final hasExpense = expenses.any(
          (expense) => expense.involves(member.id),
        );

        final hasPayment = settlements.any(
          (payment) =>
              payment.payerId == member.id ||
              payment.receiverId == member.id,
        );

        if (hasExpense || hasPayment) {
          throw const ServiceException(
            'This member has expenses or settlements',
          );
        }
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

  @override
  Widget build(BuildContext context) {
    return Form(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [

          Text(
            widget.circle == null ? 'Create your circle' : 'Edit your circle',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 20),

          // Circle name.
          const Text('Circle name'),
          TextFormField(
            controller: nameController,
            decoration: const InputDecoration(
              hintText: 'Enter circle name',
              filled: true,
              fillColor: purple,
            ),
          ),

          const SizedBox(height: 20),

          // Emoji.
          const Text('Circle emoji'),
          DropdownButtonFormField<String>(
            initialValue: emoji,
            items: emojis.map((item) {
              return DropdownMenuItem(value: item, child: Text(item));
            }).toList(),
            onChanged: (value) {
              if (value != null) setState(() => emoji = value);
            },
          ),

          const SizedBox(height: 20),

          // Description.
          const Text('Description'),
          TextField(
            controller: descriptionController,
            decoration: const InputDecoration(
              hintText: 'What is this circle about?',
            ),
          ),

          const SizedBox(height: 20),

          // Purpose.
          const Text('Circle type'),
          DropdownButtonFormField<String>(
            initialValue: purpose,
            items: purposes.map((item) {
              return DropdownMenuItem(value: item, child: Text(item));
            }).toList(),
            onChanged: (value) {
              if (value != null) setState(() => purpose = value);
            },
          ),

          const SizedBox(height: 20),

          // Dates.
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => selectDate(true),
                  child: Text(
                    startDate == null
                        ? 'Start date'
                        : '${startDate!.day}/${startDate!.month}/${startDate!.year}',
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: ElevatedButton(
                  onPressed: () => selectDate(false),
                  child: Text(
                    endDate == null
                        ? 'End date'
                        : '${endDate!.day}/${endDate!.month}/${endDate!.year}',
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Add members.
          const Text('Add members'),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: memberController,
                  decoration: const InputDecoration(
                    hintText: 'Member name',
                  ),
                  onSubmitted: (_) => addMember(),
                ),
              ),
              IconButton(
                onPressed: addMember,
                icon: const Icon(Icons.add),
              ),
            ],
          ),

          // Member list.
          for (final name in members)
            ListTile(
              title: Text(name),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () {
                  setState(() => members.remove(name));
                },
              ),
            ),

          const SizedBox(height: 25),

          // Save.
          ElevatedButton(
            onPressed: saveCircle,
            child: Text(widget.circle == null ? 'Save Circle' : 'Save Changes'),
          ),

          // Cancel.
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
