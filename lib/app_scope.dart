import 'package:flutter/widgets.dart';

import 'service/balance_service.dart';
import 'service/circle_service.dart';
import 'service/data_store.dart';
import 'service/expense_service.dart';

import 'service/settlement_service.dart';

/// One shared [DataStore] and every service that works on it.
class AppServices {
  AppServices([DataStore? store]) : this._(store ?? DataStore());

  AppServices._(this.store)
    : circles = CircleService(store),
      expenses = ExpenseService(store),
      balances = BalanceService(store),
      settlements = SettlementService(store);


  final DataStore store;
  final CircleService circles;
  final ExpenseService expenses;
  final BalanceService balances;
  final SettlementService settlements;

}

/// Gives every screen access to the same [AppServices].
/// Use: `AppScope.of(context).circles.getAll()`.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found above this widget');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => services != oldWidget.services;
}
