import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_project/models/circle.dart';
import 'package:mobile_project/models/member.dart';
import 'package:mobile_project/service/circle_service.dart';
import 'package:mobile_project/service/data_store.dart';
import 'package:mobile_project/service/service_exception.dart';
import 'package:mobile_project/service/settlement_service.dart';

void main() {
  late DataStore store;
  late SettlementService settlementService;
  late Circle circle;
  late String kimId;
  late Member lay;

  // Before every test: a circle "Trip" with Kim (owner) and Lay.
  setUp(() {
    store = DataStore();
    final circleService = CircleService(store);
    settlementService = SettlementService(store);

    circle = circleService.create(name: 'Trip', ownerName: 'Kim');
    kimId = circle.ownerId;
    lay = circleService.addMember(circle.id, 'Lay');
  });

  // Test 1
  test('Record a payment from Lay to Kim', () {
    final settlement = settlementService.record(
      circleId: circle.id,
      payerId: lay.id,
      receiverId: kimId,
      amount: 100,
    );

    expect(settlement.payerId, lay.id);
    expect(settlement.receiverId, kimId);
    expect(settlement.amount, 100);
  });

  // Test 2
  test('A payment of zero throws an error', () {
    expect(
      () => settlementService.record(
        circleId: circle.id,
        payerId: lay.id,
        receiverId: kimId,
        amount: 0,
      ),
      throwsA(isA<ServiceException>()),
    );
  });

  // Test 3
  test('A member cannot pay themselves', () {
    expect(
      () => settlementService.record(
        circleId: circle.id,
        payerId: kimId,
        receiverId: kimId,
        amount: 100,
      ),
      throwsA(isA<ServiceException>()),
    );
  });

  // Test 4
  test('Get all settlements of a circle', () {
    settlementService.record(
      circleId: circle.id,
      payerId: lay.id,
      receiverId: kimId,
      amount: 100,
    );
    settlementService.record(
      circleId: circle.id,
      payerId: lay.id,
      receiverId: kimId,
      amount: 50,
    );

    final list = settlementService.getByCircle(circle.id);

    expect(list.length, 2);
  });

  // Test 5
  test('Delete a settlement', () {
    final settlement = settlementService.record(
      circleId: circle.id,
      payerId: lay.id,
      receiverId: kimId,
      amount: 100,
    );

    settlementService.delete(settlement.id);

    expect(settlementService.getByCircle(circle.id), isEmpty);
  });
}
