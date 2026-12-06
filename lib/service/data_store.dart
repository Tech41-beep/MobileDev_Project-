import '../models/circle.dart';
import '../models/expense.dart';
import '../models/receipt.dart';
import '../models/settlement.dart';

/// In-memory storage shared by the services. Data is lost when the app closes.
/// Swap this for a database (sqflite, Hive, Firebase) later.
class DataStore {
  final Map<String, Circle> circles = {};
  final Map<String, Expense> expenses = {};

  /// Keyed by expense id: one receipt per expense.
  final Map<String, Receipt> receipts = {};
  final Map<String, Settlement> settlements = {};
}
