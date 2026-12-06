
import 'service_exception.dart';

class SplitCalculator {

  // Private constructor.
  const SplitCalculator._();

  // Split an expense equally between members.
  static Map<String, int> equally(
    int total,
    List<String> memberIds,
  ) {

    // Check whether the total amount is valid.
    checkTotal(total);

    // Check whether at least one member is selected.
    if (memberIds.isEmpty) {
      throw const ServiceException(
        'Select at least one member',
      );
    }

    // Check whether a member is selected more than once.
    Set<String> uniqueMembers = memberIds.toSet();

    if (uniqueMembers.length != memberIds.length) {
      throw const ServiceException(
        'A member was selected twice',
      );
    }

    // Calculate the basic share for each member.
    int memberCount = memberIds.length;

    int baseAmount = total ~/ memberCount;

    // Calculate the remaining amount.
    int extraAmount = total % memberCount;

    // Store each member's share.
    Map<String, int> shares = {};

    // Divide the money between members.
    for (int i = 0; i < memberIds.length; i++) {

      int memberShare = baseAmount;

      // Give one extra sen to the first members.
      if (i < extraAmount) {
        memberShare = memberShare + 1;
      }

      // Save the member's share.
      shares[memberIds[i]] = memberShare;
    }

    return shares;
  }

  // Split an expense using specific amounts.
  static Map<String, int> byAmount(
    int total,
    Map<String, int> amounts,
  ) {

    // Check the total amount.
    checkTotal(total);

    // Check whether the provided amounts are valid.
    checkValues(amounts);

    // Calculate the sum of all member amounts.
    int totalShares = 0;

    for (var amount in amounts.values) {
      totalShares = totalShares + amount;
    }

    // Check whether all shares equal the expense total.
    if (totalShares != total) {
      throw const ServiceException(
        'Amounts must add up to the total',
      );
    }

    // Return the member amounts.
    return Map<String, int>.from(amounts);
  }

  // Split an expense using percentages.
  static Map<String, int> byPercentage(
    int total,
    Map<String, int> percentages,
  ) {

    // Check the total amount.
    checkTotal(total);

    // Check whether the percentages are valid.
    checkValues(percentages);

    // Calculate the total percentage.
    int totalPercentage = 0;

    for (var percentage in percentages.values) {
      totalPercentage = totalPercentage + percentage;
    }

    // 10000 represents 100%.
    if (totalPercentage != 10000) {
      throw const ServiceException(
        'Percentages must add up to 100%',
      );
    }

    // Store each member's calculated share.
    Map<String, int> shares = {};

    // Store the remaining decimal parts.
    Map<String, int> remainders = {};

    // Calculate each member's share.
    for (var memberId in percentages.keys) {

      int percentage = percentages[memberId]!;

      // Multiply the total by the member's percentage.
      int calculatedAmount = total * percentage;

      // Get the whole-number amount.
      int memberShare = calculatedAmount ~/ 10000;

      // Get the remaining part.
      int remainder = calculatedAmount % 10000;

      // Save the member's share.
      shares[memberId] = memberShare;

      // Save the remainder for later.
      remainders[memberId] = remainder;
    }

    // Calculate how much money is left.
    int totalShares = 0;

    for (var share in shares.values) {
      totalShares = totalShares + share;
    }

    int leftover = total - totalShares;

    // Give leftover sen to members with the largest remainders.
    while (leftover > 0) {

      String? selectedMember;
      int largestRemainder = -1;

      // Find the member with the largest remaining fraction.
      for (var memberId in remainders.keys) {

        int currentRemainder = remainders[memberId]!;

        if (currentRemainder > largestRemainder) {
          largestRemainder = currentRemainder;
          selectedMember = memberId;
        } else if (currentRemainder == largestRemainder) {

          // If remainders are equal, use alphabetical ID order.
          if (selectedMember == null ||
              memberId.compareTo(selectedMember) < 0) {
            selectedMember = memberId;
          }
        }
      }

      // Give one extra sen to the selected member.
      if (selectedMember != null) {
        shares[selectedMember] = shares[selectedMember]! + 1;

        // Do not select the same member again.
        remainders.remove(selectedMember);

        leftover--;
      } else {
        break;
      }
    }

    return shares;
  }

  // Check whether the total amount is greater than zero.
  static void checkTotal(int total) {

    if (total <= 0) {
      throw const ServiceException(
        'Amount must be greater than zero',
      );
    }
  }

  // Check whether the provided values are valid.
  static void checkValues(Map<String, int> values) {

    // Check whether at least one member is selected.
    if (values.isEmpty) {
      throw const ServiceException(
        'Select at least one member',
      );
    }

    // Check whether any value is negative.
    for (var value in values.values) {

      if (value < 0) {
        throw const ServiceException(
          'Values cannot be negative',
        );
      }
    }
  }
}
