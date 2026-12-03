import 'currency.dart';
import 'participant.dart';

class Balance {
  final Participant participant;
  double amount;
  final Currency currency;

  Balance({
    required this.participant,
    required this.amount,
    required this.currency,
  });

  bool get shouldReceive => amount > 0;
  bool get owesMoney => amount < 0;
  bool get isSettled => amount == 0;
}