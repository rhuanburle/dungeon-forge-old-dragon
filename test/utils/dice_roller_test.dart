// test/utils/dice_roller_test.dart

import 'package:test/test.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:dungeon_forge/enums/dice_enums.dart';

void main() {
  group('DiceRoll', () {
    test('should create dice roll with correct properties', () {
      final diceRoll = DiceRoll(type: DiceType.d20, quantity: 2, modifier: 5);
      expect(diceRoll.type, equals(DiceType.d20));
      expect(diceRoll.quantity, equals(2));
      expect(diceRoll.modifier, equals(5));
    });

    test('should calculate min and max values correctly', () {
      final diceRoll = DiceRoll(type: DiceType.d6, quantity: 3, modifier: 2);
      expect(diceRoll.min, equals(5)); // 3 * 1 + 2
      expect(diceRoll.max, equals(20)); // 3 * 6 + 2
    });

    test('should convert to string correctly', () {
      expect(DiceRoll(type: DiceType.d6).toString(), equals('1d6'));
      expect(
        DiceRoll(type: DiceType.d20, quantity: 2).toString(),
        equals('2d20'),
      );
      expect(
        DiceRoll(type: DiceType.d8, quantity: 3, modifier: 5).toString(),
        equals('3d8+5'),
      );
    });
  });

  group('DiceRoller', () {
    late DiceRoller roller;

    setUp(() {
      roller = DiceRoller();
    });

    test('should roll single dice correctly', () {
      final diceRoll = DiceRoll(type: DiceType.d20);
      for (int i = 0; i < 100; i++) {
        final result = roller.roll(diceRoll);
        expect(result, greaterThanOrEqualTo(1));
        expect(result, lessThanOrEqualTo(20));
      }
    });

    test('should roll multiple dice correctly', () {
      final diceRoll = DiceRoll(type: DiceType.d6, quantity: 3);
      for (int i = 0; i < 100; i++) {
        final result = roller.roll(diceRoll);
        expect(result, greaterThanOrEqualTo(3));
        expect(result, lessThanOrEqualTo(18));
      }
    });

    test('should apply modifier correctly', () {
      final diceRoll = DiceRoll(type: DiceType.d8, quantity: 2, modifier: 5);
      for (int i = 0; i < 100; i++) {
        final result = roller.roll(diceRoll);
        expect(result, greaterThanOrEqualTo(7)); // 2 + 5
        expect(result, lessThanOrEqualTo(21)); // 16 + 5
      }
    });

    test('should work with seed for reproducible results', () {
      final seededRoller1 = DiceRoller.withSeed(42);
      final seededRoller2 = DiceRoller.withSeed(42);
      final diceRoll = DiceRoll(type: DiceType.d20);
      final result1 = seededRoller1.roll(diceRoll);
      final result2 = seededRoller2.roll(diceRoll);
      expect(result1, equals(result2));
    });
  });

  group('DiceRoller.rollDice', () {
    test('soma os dados e fica no intervalo', () {
      final roller = DiceRoller.withSeed(5);
      for (int i = 0; i < 100; i++) {
        expect(roller.rollDice(2, 6), inInclusiveRange(2, 12));
      }
    });

    test('dado que não existe é erro', () {
      expect(() => DiceRoller().rollDice(1, 7), throwsArgumentError);
    });
  });
}
