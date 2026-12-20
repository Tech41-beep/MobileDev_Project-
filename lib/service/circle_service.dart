
import '../models/circle.dart';
import '../models/member.dart';
import 'data_store.dart';
import 'service_exception.dart';

class CircleService {

  // Constructor
  CircleService(this.store);

  // Access the data store.
  final DataStore store;

  // Counter for generating IDs.
  int idCounter = 0;

  // Generate a unique ID.
  String generateId(String type) {
    idCounter++;
    return '${type}_${DateTime.now().millisecondsSinceEpoch}_$idCounter';
  }

  // Get all circles.
  List<Circle> getAll() {
    return store.circles.values.toList();
  }

  // Find a circle using its ID.
  Circle getById(String circleId) {
    Circle? circle = store.circles[circleId];

    if (circle == null) {
      throw const ServiceException('Circle not found');
    }

    return circle;
  }

  // Create a new circle.
  Circle create({
    required String name,
    required String ownerName,
    String description = '',
    CircleColor color = CircleColor.purple,
    String emoji = '👥',
    String purpose = 'Other',
    DateTime? startDate,
    DateTime? endDate,
    List<String> memberNames = const [],
  }) {

    // Check the circle name and owner name.
    String cleanName = required(name, 'Circle name');
    String cleanOwnerName = required(ownerName, 'Your name');

    // Check the dates.
    if (startDate != null && endDate != null && endDate.isBefore(startDate)) {
      throw const ServiceException('End date cannot be before start date');
    }

    // Create the owner.
    Member owner = Member(
      id: generateId('member'),
      name: cleanOwnerName,
    );

    // Create the other members, with the same rules as addMember.
    // Everything is checked before saving, so a bad name never
    // leaves a half-created circle behind.
    List<Member> members = [owner];

    for (var memberName in memberNames) {
      String cleanMemberName = required(memberName, 'Member name');

      for (var member in members) {
        if (member.name.toLowerCase() == cleanMemberName.toLowerCase()) {
          throw ServiceException('$cleanMemberName is already in this circle');
        }
      }

      members.add(Member(id: generateId('member'), name: cleanMemberName));
    }

    // Create the circle.
    Circle circle = Circle(
      id: generateId('circle'),
      name: cleanName,
      description: description.trim(),
      color: color,
      emoji: emoji,
      purpose: purpose,
      startDate: startDate,
      endDate: endDate,
      ownerId: owner.id,
      members: members,
      createdAt: DateTime.now(),
    );

    // Save the circle.
    return save(circle);
  }

  // Update an existing circle.
  Circle update(
    String circleId, {
    String? name,
    String? description,
    CircleColor? color,
  }) {

    // Find the existing circle.
    Circle circle = getById(circleId);

    // Create an updated version.
    Circle updatedCircle = circle.copyWith(
      name: name == null ? null : required(name, 'Circle name'),
      description: description?.trim(),
      color: color,
    );

    // Save the updated circle.
    return save(updatedCircle);
  }

  // Add a new member to a circle.
  Member addMember(String circleId, String name) {

    // Find the circle.
    Circle circle = getById(circleId);

    // Check the member name.
    String cleanName = required(name, 'Member name');

    // Check whether the member already exists.
    for (var member in circle.members) {
      if (member.name.toLowerCase() == cleanName.toLowerCase()) {
        throw ServiceException('$cleanName is already in this circle');
      }
    }

    // Create a new member.
    Member newMember = Member(
      id: generateId('member'),
      name: cleanName,
    );

    // Add the member to the circle.
    List<Member> updatedMembers = [
      ...circle.members,
      newMember,
    ];

    // Save the updated circle.
    Circle updatedCircle = circle.copyWith(
      members: updatedMembers,
    );

    save(updatedCircle);

    return newMember;
  }

  // Remove a member from a circle.
  void removeMember(String circleId, String memberId) {

    // Find the circle.
    Circle circle = getById(circleId);

    // Check whether the member exists.
    if (!circle.hasMember(memberId)) {
      throw const ServiceException('Member not found');
    }

    // The owner cannot be removed.
    if (memberId == circle.ownerId) {
      throw const ServiceException(
        'The circle owner cannot be removed',
      );
    }

    // Check whether the member has expense history.
    bool hasExpense = store.expenses.values.any(
      (expense) =>
          expense.circleId == circleId &&
          expense.involves(memberId),
    );

    // Check whether the member has settlement history.
    bool hasSettlement = store.settlements.values.any(
      (settlement) =>
          settlement.circleId == circleId &&
          (settlement.payerId == memberId ||
              settlement.receiverId == memberId),
    );

    // Do not remove members with financial history.
    if (hasExpense || hasSettlement) {
      throw const ServiceException(
        'This member has expenses or settlements',
      );
    }

    // Create a new member list without the selected member.
    List<Member> updatedMembers = circle.members
        .where((member) => member.id != memberId)
        .toList();

    // Save the updated circle.
    Circle updatedCircle = circle.copyWith(
      members: updatedMembers,
    );

    save(updatedCircle);
  }

  // Delete a circle and its related data.
  void delete(String circleId) {

    // Check whether the circle exists.
    getById(circleId);

    // Find all expense IDs belonging to this circle.
    Set<String> expenseIds = store.expenses.values
        .where((expense) => expense.circleId == circleId)
        .map((expense) => expense.id)
        .toSet();

 

    // Delete expenses.
    store.expenses.removeWhere(
      (id, expense) => expense.circleId == circleId,
    );

    // Delete settlements.
    store.settlements.removeWhere(
      (id, settlement) => settlement.circleId == circleId,
    );

    // Delete the circle.
    store.circles.remove(circleId);
  }

  // Save a circle to the data store.
  Circle save(Circle circle) {
    store.circles[circle.id] = circle;

    return circle;
  }

  // Check whether a required text field is empty.
  String required(String value, String field) {

    String cleanValue = value.trim();

    if (cleanValue.isEmpty) {
      throw ServiceException('$field is required');
    }

    return cleanValue;
  }
}
