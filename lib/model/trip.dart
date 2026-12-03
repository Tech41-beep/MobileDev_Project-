import 'currency.dart';
import 'expense.dart';
import 'participant.dart';
import 'repayment.dart';

class Trip {
  final String id;
  String name;
  Currency currency;
  final List<Participant> participants;
  final List<Expense> expenses;
  final List<Repayment> repayments;

  Trip({
    required this.id,
    required String name,
    required this.currency,
    List<Participant>? participants,
    List<Expense>? expenses,
    List<Repayment>? repayments,
  })  : name = name.trim(),
        participants = participants ?? [],
        expenses = expenses ?? [],
        repayments = repayments ?? [] {
    if (this.name.isEmpty) {
      throw ArgumentError('Trip name cannot be empty');
    }
  }

  void updateName(String newName) {
    if (newName.trim().isEmpty) {
      throw ArgumentError('Trip name cannot be empty');
    }

    name = newName.trim();
  }

  void addParticipant(Participant participant) {
    if (participants.any((current) => current.id == participant.id)) {
      throw ArgumentError('This participant is already in the trip');
    }

    participants.add(participant);
  }

  void removeParticipant(String participantId) {
    final isUsedByExpense = expenses.any(
      (expense) =>
          expense.paidBy.id == participantId ||
          expense.splitBetween.any((person) => person.id == participantId),
    );

    final isUsedByRepayment = repayments.any(
      (repayment) =>
          repayment.paidBy.id == participantId ||
          repayment.paidTo.id == participantId,
    );

    if (isUsedByExpense || isUsedByRepayment) {
      throw StateError(
        'Cannot remove a participant who is used in an expense or repayment',
      );
    }

    participants.removeWhere(
      (participant) => participant.id == participantId,
    );
  }

  void addExpense(Expense expense) {
    if (expenses.any((current) => current.id == expense.id)) {
      throw ArgumentError('This expense is already in the trip');
    }

    final payerIsInTrip =
        participants.any((person) => person.id == expense.paidBy.id);

    final splitMembersAreInTrip = expense.splitBetween.every(
      (splitMember) =>
          participants.any((person) => person.id == splitMember.id),
    );

    if (!payerIsInTrip || !splitMembersAreInTrip) {
      throw ArgumentError(
        'The payer and split participants must belong to this trip',
      );
    }

    expenses.add(expense);
  }

  void removeExpense(String expenseId) {
    final exists = expenses.any((expense) => expense.id == expenseId);

    if (!exists) {
      throw ArgumentError('Expense was not found in this trip');
    }

    expenses.removeWhere((expense) => expense.id == expenseId);
  }

  void addRepayment(Repayment repayment) {
    if (repayments.any((current) => current.id == repayment.id)) {
      throw ArgumentError('This repayment is already in the trip');
    }

    final payerIsInTrip =
        participants.any((person) => person.id == repayment.paidBy.id);

    final receiverIsInTrip =
        participants.any((person) => person.id == repayment.paidTo.id);

    if (!payerIsInTrip || !receiverIsInTrip) {
      throw ArgumentError(
        'Both participants must belong to this trip',
      );
    }

    repayments.add(repayment);
  }

  void removeRepayment(String repaymentId) {
    final exists = repayments.any(
      (repayment) => repayment.id == repaymentId,
    );

    if (!exists) {
      throw ArgumentError('Repayment was not found in this trip');
    }

    repayments.removeWhere(
      (repayment) => repayment.id == repaymentId,
    );
  }
}