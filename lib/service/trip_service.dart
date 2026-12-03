import '../model/currency.dart';
import '../model/participant.dart';
import '../model/trip.dart';

class TripService {
  final List<Trip> _trips = [];
  int _nextParticipantId = 1;
  int _nextTripId = 1;

  Trip createTrip({
    required String name,
    required Currency currency,
    List<String> participantNames = const [],
  }) {
    final trip = Trip(
      id: 'trip-${_nextTripId++}',
      name: name,
      currency: currency,
    );
    for (final participantName in participantNames) {
      addParticipant(trip, participantName);
    }

    _trips.add(trip);
    return trip;
  }

  List<Trip> getAllTrips() {
    return List<Trip>.from(_trips);
  }

  void updateTripName(Trip trip, String newName) {
    trip.updateName(newName);
  }

  void updateTripCurrency(Trip trip, Currency newCurrency) {
    if (trip.expenses.isNotEmpty || trip.repayments.isNotEmpty) {
      throw StateError(
        'Cannot change currency after adding expenses or repayments',
      );
    }

    trip.currency = newCurrency;
  }

  void deleteTrip(Trip trip) {
    _trips.remove(trip);
  }

  Participant addParticipant(Trip trip, String name) {
    final participant = Participant(
      id: 'participant-${_nextParticipantId++}',
      name: name,
    );

    trip.addParticipant(participant);
    return participant;
  }

  void removeParticipant(Trip trip, String participantId) {
    trip.removeParticipant(participantId);
  }
}