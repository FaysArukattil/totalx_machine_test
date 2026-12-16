import 'package:flutter_test/flutter_test.dart';
import 'package:totalx_machine_test/core/utils/validators.dart';

void main() {
  group('Validators.name', () {
    test('returns error for empty or whitespace name', () {
      expect(Validators.name(null), isNotNull);
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('   '), isNotNull);
    });

    test('returns null for valid name', () {
      expect(Validators.name('Sam Curren'), isNull);
    });
  });

  group('Validators.phone', () {
    test('returns error for short or non-10-digit phone', () {
      expect(Validators.phone(null), isNotNull);
      expect(Validators.phone('12345'), isNotNull);
      expect(Validators.phone('12345678901'), isNotNull);
      expect(Validators.phone('98765abc10'), isNotNull);
    });

    test('returns null for 10 digit phone', () {
      expect(Validators.phone('9876543210'), isNull);
    });
  });

  group('Validators.age', () {
    test('returns error for invalid age', () {
      expect(Validators.age(null), isNotNull);
      expect(Validators.age(''), isNotNull);
      expect(Validators.age('abc'), isNotNull);
      expect(Validators.age('0'), isNotNull);
      expect(Validators.age('-5'), isNotNull);
      expect(Validators.age('121'), isNotNull);
    });

    test('returns null for valid age', () {
      expect(Validators.age('1'), isNull);
      expect(Validators.age('60'), isNull);
      expect(Validators.age('120'), isNull);
    });
  });
}
