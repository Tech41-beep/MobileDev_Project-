import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_project/model/currency.dart';
import 'package:mobile_project/model/participant.dart';
import 'package:mobile_project/model/trip.dart';
import 'package:mobile_project/service/repayment_service.dart';

void main() {
  group('RepaymentService', () {
    late RepaymentService repaymentService;
    late Trip trip;
    late Participant tech;
    late Participant dara;

    setUp(() {
      repaymentService = RepaymentService();
      tech = Participant(id: 'p1', name: 'Tech');
      dara = Participant(id: 'p2', name: 'Dara');

      trip = Trip(
        id: 't1',
        name: 'Weekend Dinner',
        currency: Currency.USD,
        participants: [tech, dara],
      );
    });

    test('records and lists a repayment', () {
      repaymentService.recordRepayment(
        trip: trip,
        title: 'Dinner repayment',
        amount: 10,
        paidBy: dara,
        paidTo: tech,
      );

      expect(repaymentService.getRepayments(trip), hasLength(1));
      expect(repaymentService.getRepayments(trip).first.amount, 10);
    });

    test('rejects a repayment with an invalid amount', () {
      expect(
        () => repaymentService.recordRepayment(
          trip: trip,
          title: 'Dinner repayment',
          amount: 0,
          paidBy: dara,
          paidTo: tech,
        ),
        throwsArgumentError,
      );

      expect(repaymentService.getRepayments(trip), isEmpty);
    });

    test('rejects a repayment involving someone outside the trip', () {
      final outsider = Participant(id: 'p3', name: 'Alex');

      expect(
        () => repaymentService.recordRepayment(
          trip: trip,
          title: 'Repayment',
          amount: 10,
          paidBy: outsider,
          paidTo: tech,
        ),
        throwsArgumentError,
      );
    });

    test('deletes a repayment', () {
      final repayment = repaymentService.recordRepayment(
        trip: trip,
        title: 'Dinner repayment',
        amount: 10,
        paidBy: dara,
        paidTo: tech,
      );

      repaymentService.deleteRepayment(trip, repayment.id);

      expect(repaymentService.getRepayments(trip), isEmpty);
    });
  });
}