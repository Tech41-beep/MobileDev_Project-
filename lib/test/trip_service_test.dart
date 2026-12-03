import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_project/model/currency.dart';
import 'package:mobile_project/model/expense.dart';
import 'package:mobile_project/service/trip_service.dart';

void main() {
  group('TripService', () {
    late TripService tripService;

    setUp(() {
      tripService = TripService();
    });

    test('creates a trip with participants', () {
      final trip = tripService.createTrip(
        name: 'Weekend Dinner',
        currency: Currency.KHR,
        participantNames: ['Tech', 'Dara'],
      );

      expect(trip.name, 'Weekend Dinner');
      expect(trip.currency, Currency.KHR);
      expect(trip.participants.length, 2);
      expect(tripService.getAllTrips(), contains(trip));
    });

    test('rejects a blank trip name', () {
      expect(
        () => tripService.createTrip(
          name: '  ',
          currency: Currency.USD,
        ),
        throwsArgumentError,
      );

      expect(tripService.getAllTrips(), isEmpty);
    });

    test('adds a participant to a trip', () {
      final trip = tripService.createTrip(
        name: 'Weekend Dinner',
        currency: Currency.USD,
      );

      final participant = tripService.addParticipant(trip, 'Tech');

      expect(trip.participants, contains(participant));
    });

    test('rejects a blank participant name', () {
      final trip = tripService.createTrip(
        name: 'Weekend Dinner',
        currency: Currency.USD,
      );

      expect(
        () => tripService.addParticipant(trip, '  '),
        throwsArgumentError,
      );

      expect(trip.participants, isEmpty);
    });

    test('updates the trip name', () {
      final trip = tripService.createTrip(
        name: 'Old Name',
        currency: Currency.USD,
      );

      tripService.updateTripName(trip, 'New Name');

      expect(trip.name, 'New Name');
    });

    test('updates currency when the trip has no expenses', () {
      final trip = tripService.createTrip(
        name: 'Weekend Dinner',
        currency: Currency.USD,
      );

      tripService.updateTripCurrency(trip, Currency.KHR);

      expect(trip.currency, Currency.KHR);
    });

    test('does not change currency after an expense is added', () {
      final trip = tripService.createTrip(
        name: 'Weekend Dinner',
        currency: Currency.USD,
        participantNames: ['Tech'],
      );
      final participant = trip.participants.first;

      trip.addExpense(
        Expense(
          id: 'e1',
          title: 'Coffee',
          amount: 5,
          paidBy: participant,
          splitBetween: [participant],
          date: DateTime(2026, 1, 1),
        ),
      );

      expect(
        () => tripService.updateTripCurrency(trip, Currency.KHR),
        throwsStateError,
      );

      expect(trip.currency, Currency.USD);
    });

    test('deletes a trip', () {
      final trip = tripService.createTrip(
        name: 'Weekend Dinner',
        currency: Currency.USD,
      );

      tripService.deleteTrip(trip);

      expect(tripService.getAllTrips(), isEmpty);
    });
  });
}