
import '../models/expense.dart';
import 'data_store.dart';
import 'service_exception.dart';
import 'split_calculator.dart';

class ExpenseService {

  // Constructor
  ExpenseService(this.store);

  // Access the data store.
  final DataStore store;

  // Counter for generating expense IDs.
  int idCounter = 0;

  // Generate a unique expense ID.
  String generateId() {
    idCounter++;

    return 'expense_${DateTime.now().millisecondsSinceEpoch}_$idCounter';
  }

  // Find an expense using its ID.
  Expense getById(String expenseId) {

    Expense? expense = store.expenses[expenseId];

    if (expense == null) {
      throw const ServiceException('Expense not found');
    }

    return expense;
  }

  // Get all expenses from a circle.
  // Newest expenses appear first.
  List<Expense> getByCircle(
    String circleId, {
    ExpenseCategory? category,
  }) {

    // Create an empty list.
    List<Expense> expenseList = [];

    // Get all expenses.
    for (var expense in store.expenses.values) {

      // Check whether the expense belongs to this circle.
      if (expense.circleId == circleId) {

        // Check the category.
        if (category == null || expense.category == category) {
          expenseList.add(expense);
        }
      }
    }

    // Sort expenses by date (newest first).
    expenseList.sort((a, b) {
      return b.date.compareTo(a.date);
    });

    return expenseList;
  }

  // Add a new expense.
  Expense add({
    required String circleId,
    required String title,
    required int amount,
    required String paidById,
    required DateTime date,
    ExpenseCategory category = ExpenseCategory.others,
    SplitType splitType = SplitType.equally,
    List<String> memberIds = const [],
    Map<String, int> values = const {},
  }) {

    // Generate a new expense ID.
    String expenseId = generateId();

    // Create the expense.
    Expense newExpense = buildExpense(
      expenseId,
      circleId,
      title,
      amount,
      paidById,
      date,
      category,
      splitType,
      memberIds,
      values,
    );

    // Save and return the expense.
    return save(newExpense);
  }

  // Update an existing expense.
  Expense update(
    String expenseId, {
    required String title,
    required int amount,
    required String paidById,
    required DateTime date,
    ExpenseCategory category = ExpenseCategory.others,
    SplitType splitType = SplitType.equally,
    List<String> memberIds = const [],
    Map<String, int> values = const {},
  }) {

    // Find the existing expense.
    Expense oldExpense = getById(expenseId);

    // Keep the original circle ID.
    String circleId = oldExpense.circleId;

    // Create the updated expense.
    Expense updatedExpense = buildExpense(
      expenseId,
      circleId,
      title,
      amount,
      paidById,
      date,
      category,
      splitType,
      memberIds,
      values,
    );

    // Save and return the updated expense.
    return save(updatedExpense);
  }

  // Delete an expense.
  void delete(String expenseId) {

    // Check whether the expense exists.
    getById(expenseId);

    // Remove the expense.
    store.expenses.remove(expenseId);

    // Remove its receipt.
    store.receipts.remove(expenseId);
  }

  // Build an expense with its calculated shares.
  Expense buildExpense(
    String id,
    String circleId,
    String title,
    int amount,
    String paidById,
    DateTime date,
    ExpenseCategory category,
    SplitType splitType,
    List<String> memberIds,
    Map<String, int> values,
  ) {

    // Find the circle.
    var circle = store.circles[circleId];

    if (circle == null) {
      throw const ServiceException('Circle not found');
    }

    // Check whether the expense title is empty.
    if (title.trim().isEmpty) {
      throw const ServiceException('Expense title is required');
    }

    // Calculate each member's share.
    Map<String, int> shares;

    if (splitType == SplitType.equally) {

      // Divide the expense equally.
      shares = SplitCalculator.equally(
        amount,
        memberIds,
      );

    } else if (splitType == SplitType.byAmount) {

      // Divide the expense using specific amounts.
      shares = SplitCalculator.byAmount(
        amount,
        values,
      );

    } else {

      // Divide the expense using percentages.
      shares = SplitCalculator.byPercentage(
        amount,
        values,
      );
    }

    // Check whether the payer belongs to the circle.
    if (!circle.hasMember(paidById)) {
      throw const ServiceException(
        'Everyone must be a member of the circle',
      );
    }

    // Check whether all members receiving shares belong to the circle.
    for (var memberId in shares.keys) {

      if (!circle.hasMember(memberId)) {
        throw const ServiceException(
          'Everyone must be a member of the circle',
        );
      }
    }

    // Create the expense object.
    Expense expense = Expense(
      id: id,
      circleId: circleId,
      title: title.trim(),
      amount: amount,
      paidById: paidById,
      date: date,
      category: category,
      splitType: splitType,
      shares: shares,
    );

    return expense;
  }

  // Save an expense to the data store.
  Expense save(Expense expense) {

    store.expenses[expense.id] = expense;

    return expense;
  }
}
