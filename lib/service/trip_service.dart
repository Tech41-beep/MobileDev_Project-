
import '../model/currency.dart';
import '../model/participant.dart';
import '../model/trip.dart';

class TripService {
  final List<Trip> trips = [];

  int nextTripId = 1;
  int nextParticipantId = 1;

  // 1. Create a new trip
  Trip createTrip({
    required String name,
    required Currency currency,
    List<String> participantNames = const [],
  }) {
    final trip = Trip(
      id: 'trip-${nextTripId++}',
      name: name,
      currency: currency,
    );

    for (final name in participantNames) {
      addParticipant(trip, name);
    }

    trips.add(trip);
    return trip;
  }

  // 2. Get all trips
  List<Trip> getAllTrips() {
    return List<Trip>.from(trips);
  }

  // 3. Update trip name
  void updateTripName(Trip trip, String newName) {
    trip.updateName(newName);
  }

  // 4. Update trip currency
  void updateTripCurrency(Trip trip, Currency newCurrency) {
    if (trip.expenses.isNotEmpty || trip.repayments.isNotEmpty) {
      throw StateError('Cannot change currency after adding transactions');
    }

    trip.currency = newCurrency;
  }

  // 5. Delete a trip
  void deleteTrip(Trip trip) {
    trips.remove(trip);
  }

  // 6. Add a participant
  Participant addParticipant(Trip trip, String name) {
    final participant = Participant(
      id: 'participant-${nextParticipantId++}',
      name: name,
    );

    trip.addParticipant(participant);
    return participant;
  }

  // 7. Remove a participant
  void removeParticipant(Trip trip, String participantId) {
    trip.removeParticipant(participantId);
  }
}
