import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_project/service/service_exception.dart';
import 'package:mobile_project/service/split_calculator.dart';

void main() {
  // Note: all amounts are in sen (100 sen = 1.00).

  // Test 1
  test('Split equally: 100 sen between 3 people is 34, 33, 33', () {
    final shares = SplitCalculator.equally(100, ['kim', 'lay', 'dara']);

    // The first person gets the 1 extra sen.
    expect(shares['kim'], 34);
    expect(shares['lay'], 33);
    expect(shares['dara'], 33);
  });

  // Test 2
  test('Split by amount: each person pays their own amount', () {
    final shares = SplitCalculator.byAmount(100, {'kim': 60, 'lay': 40});

    expect(shares['kim'], 60);
    expect(shares['lay'], 40);
  });

  // Test 3
  test(
    'Split by amount: amounts that do not add up to the total throw an error',
    () {
      // 60 + 30 = 90, but the total is 100.
      expect(
        () => SplitCalculator.byAmount(100, {'kim': 60, 'lay': 30}),
        throwsA(isA<ServiceException>()),
      );
    },
  );

  // Test 4
  test('Split by percentage: 50% and 50% of 1000 sen is 500 each', () {
    // 5000 means 50% (10000 means 100%).
    final shares = SplitCalculator.byPercentage(1000, {
      'kim': 5000,
      'lay': 5000,
    });

    expect(shares['kim'], 500);
    expect(shares['lay'], 500);
  });

  // Test 5
  test('A total of zero throws an error', () {
    expect(
      () => SplitCalculator.equally(0, ['kim', 'lay']),
      throwsA(isA<ServiceException>()),
    );
  });
}
