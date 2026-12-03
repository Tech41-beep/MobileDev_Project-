import '../model/participant.dart';
import '../model/repayment.dart';
import '../model/trip.dart';

class RepaymentService {
  int _nextRepaymentId = 1;

  Repayment recordRepayment({
    required Trip trip,
    required String title,
    required double amount,
    required Participant paidBy,
    required Participant paidTo,
    DateTime? date,
  }) {
    final repayment = Repayment(
      id: 'repayment-${_nextRepaymentId++}',
      title: title,
      amount: amount,
      paidBy: paidBy,
      paidTo: paidTo,
      date: date,
    );

    trip.addRepayment(repayment);
    return repayment;
  }

  List<Repayment> getRepayments(Trip trip) {
    return List<Repayment>.from(trip.repayments);
  }

  void deleteRepayment(Trip trip, String repaymentId) {
    final repayment = trip.repayments.firstWhere(
      (item) => item.id == repaymentId,
      orElse: () => throw ArgumentError('Repayment was not found'),
    );

    trip.repayments.remove(repayment);
  }
}