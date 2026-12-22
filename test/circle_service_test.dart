import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_project/service/circle_service.dart';
import 'package:mobile_project/service/data_store.dart';
import 'package:mobile_project/service/service_exception.dart';

void main() {
  // These are created again before every test,
  // so each test starts with an empty store.
  late DataStore store;
  late CircleService circleService;

  setUp(() {
    store = DataStore();
    circleService = CircleService(store);
  });

  // Test 1
  test('Create a circle: the owner is the first member', () {
    final circle = circleService.create(name: 'Trip', ownerName: 'Kim');

    expect(circle.name, 'Trip');
    expect(circle.members.length, 1);
    expect(circle.members.first.name, 'Kim');
    expect(circle.ownerId, circle.members.first.id);
  });

  // Test 2
  test('Create a circle with an empty name throws an error', () {
    expect(
      () => circleService.create(name: '   ', ownerName: 'Kim'),
      throwsA(isA<ServiceException>()),
    );
  });

  // Test 3
  test('Add a new member to a circle', () {
    final circle = circleService.create(name: 'Trip', ownerName: 'Kim');

    circleService.addMember(circle.id, 'Lay');

    final updatedCircle = circleService.getById(circle.id);
    expect(updatedCircle.members.length, 2);
    expect(updatedCircle.members.last.name, 'Lay');
  });

  // Test 4
  test('Adding the same member name twice throws an error', () {
    final circle = circleService.create(name: 'Trip', ownerName: 'Kim');
    circleService.addMember(circle.id, 'Lay');

    expect(
      () => circleService.addMember(circle.id, 'lay'),
      throwsA(isA<ServiceException>()),
    );
  });

  // Test 5
  test('The circle owner cannot be removed', () {
    final circle = circleService.create(name: 'Trip', ownerName: 'Kim');

    expect(
      () => circleService.removeMember(circle.id, circle.ownerId),
      throwsA(isA<ServiceException>()),
    );
  });

  // Test 6
  test('Create a circle with members and details saves them all', () {
    final circle = circleService.create(
      name: 'Trip',
      ownerName: 'Kim',
      emoji: '🏕️',
      purpose: 'Travel',
      startDate: DateTime(2026, 1, 1),
      endDate: DateTime(2026, 1, 5),
      memberNames: ['Lay', ' Dara '],
    );

    expect(circle.members.map((m) => m.name), ['Kim', 'Lay', 'Dara']);
    expect(circle.emoji, '🏕️');
    expect(circle.purpose, 'Travel');
    expect(circle.endDate, DateTime(2026, 1, 5));
  });

  // Test 7
  test('Create a circle with a duplicate member saves nothing', () {
    expect(
      () => circleService.create(
        name: 'Trip',
        ownerName: 'Kim',
        memberNames: ['Lay', 'kim'],
      ),
      throwsA(isA<ServiceException>()),
    );
    expect(circleService.getAll(), isEmpty);
  });

  // Test 8
  test('Create a circle with the end date before the start date throws', () {
    expect(
      () => circleService.create(
        name: 'Trip',
        ownerName: 'Kim',
        startDate: DateTime(2026, 1, 5),
        endDate: DateTime(2026, 1, 1),
      ),
      throwsA(isA<ServiceException>()),
    );
  });
}
