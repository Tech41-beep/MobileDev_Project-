import '../models/settlement.dart';
import 'data_store.dart';
import 'service_exception.dart';

class SettlementService {
  // Constructor
  SettlementService(this.store);

  // Access the data store.
  final DataStore store;

  // Counter for generating settlement IDs.
  int idCounter = 0;

  // Generate a unique settlement ID.
  String generateId() {
    idCounter++;

    return 'settlement_${DateTime.now().millisecondsSinceEpoch}_$idCounter';
  }

  // Find a settlement using its ID.
  Settlement getById(String settlementId) {
    Settlement? settlement = store.settlements[settlementId];

    if (settlement == null) {
      throw const ServiceException('Settlement not found');
    }

    return settlement;
  }

  // Get all settlements from a circle.
  // Newest settlements appear first.
  List<Settlement> getByCircle(String circleId) {
    // Create an empty list.
    List<Settlement> settlementList = [];

    // Keep only settlements that belong to this circle.
    for (var settlement in store.settlements.values) {
      if (settlement.circleId == circleId) {
        settlementList.add(settlement);
      }
    }

    // Sort settlements by date (newest first).
    settlementList.sort((a, b) {
      return b.settledAt.compareTo(a.settledAt);
    });

    return settlementList;
  }

  // Record a payment from one member to another.
  Settlement record({
    required String circleId,
    required String payerId,
    required String receiverId,
    required int amount,
    String note = '',
  }) {
    // Find the circle.
    var circle = store.circles[circleId];

    if (circle == null) {
      throw const ServiceException('Circle not found');
    }

    // Check whether the amount is valid.
    if (amount <= 0) {
      throw const ServiceException('Amount must be greater than zero');
    }

    // A member cannot pay themselves.
    if (payerId == receiverId) {
      throw const ServiceException('Payer and receiver must be different');
    }

    // Check whether both people belong to the circle.
    if (!circle.hasMember(payerId) || !circle.hasMember(receiverId)) {
      throw const ServiceException('Everyone must be a member of the circle');
    }

    // Create the settlement.
    Settlement settlement = Settlement(
      id: generateId(),
      circleId: circleId,
      payerId: payerId,
      receiverId: receiverId,
      amount: amount,
      settledAt: DateTime.now(),
      note: note.trim(),
    );

    // Save the settlement.
    store.settlements[settlement.id] = settlement;

    return settlement;
  }

  // Delete a settlement.
  void delete(String settlementId) {
    // Check whether the settlement exists.
    getById(settlementId);

    // Remove the settlement.
    store.settlements.remove(settlementId);
  }
}
