import 'member.dart';

enum CircleColor { purple, pink, orange, green, blue }

class Circle {
  Circle({
    required this.id,
    required this.name,
    required this.ownerId,
    required List<Member> members,
    required this.createdAt,
    this.description = '',
    this.color = CircleColor.purple,
    this.emoji = '👥',
    this.purpose = 'Other',
    this.startDate,
    this.endDate,
  }) : members = List.unmodifiable(members);

  final String id;
  final String name;
  final String description;
  final CircleColor color;

  /// Shown as the circle's logo.
  final String emoji;

  /// What the circle is for, e.g. 'Travel' or 'Household'.
  final String purpose;

  /// Optional period the circle covers (e.g. trip dates).
  final DateTime? startDate;
  final DateTime? endDate;

  /// The member who created the circle (shown with a crown).
  final String ownerId;
  final List<Member> members;
  final DateTime createdAt;

  bool hasMember(String memberId) => members.any((m) => m.id == memberId);

  Circle copyWith({
    String? name,
    String? description,
    CircleColor? color,
    String? emoji,
    String? purpose,
    List<Member>? members,
  }) => Circle(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    color: color ?? this.color,
    emoji: emoji ?? this.emoji,
    purpose: purpose ?? this.purpose,
    startDate: startDate,
    endDate: endDate,
    ownerId: ownerId,
    members: members ?? this.members,
    createdAt: createdAt,
  );
}
