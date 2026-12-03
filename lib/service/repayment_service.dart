
import '../model/participant.dart';
import '../model/repayment.dart';
import '../model/trip.dart';

class RepaymentService {
  int nextId = 1;

  // 1. Record a repayment
  Repayment recordRepayment({
    required Trip trip,
    required String title,
    required double amount,
    required Participant paidBy,
    required Participant paidTo,
    DateTime? date,
  }) {
    final repayment = Repayment(
      id: 'repayment-${nextId++}',
      title: title,
      amount: amount,
      paidBy: paidBy,
      paidTo: paidTo,
      date: date,
    );

    trip.addRepayment(repayment);
    return repayment;
  }

  // 2. Get all repayments
  List<Repayment> getRepayments(Trip trip) {
    return trip.repayments;
  }

  // 3. Delete a repayment
  void deleteRepayment(Trip trip, String repaymentId) {
    trip.repayments.removeWhere(
      (repayment) => repayment.id == repaymentId,
    );
  }
}
