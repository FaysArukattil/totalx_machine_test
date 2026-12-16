import 'package:flutter_test/flutter_test.dart';
import 'package:totalx_machine_test/core/utils/validators.dart';

void main() {
  group('Validators.name', () {
    test('returns error for empty, short, or numbers-only name', () {
      expect(Validators.name(null), isNotNull);
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('   '), isNotNull);
      expect(Validators.name('A'), isNotNull);
      expect(Validators.name('12345'), isNotNull);
      expect(Validators.name('123 456'), isNotNull);
    });

    test('returns null for valid name with spaces or letters+numbers', () {
      expect(Validators.name('Sam Curren'), isNull);
      expect(Validators.name('John 2'), isNull);
      expect(Validators.name("O'Connor"), isNull);
    });
  });

  group('Validators.phone', () {
    test('returns error for invalid or short phone', () {
      expect(Validators.phone(null), isNotNull);
      expect(Validators.phone('12345'), isNotNull);
      expect(Validators.phone('12345678901'), isNotNull);
      expect(Validators.phone('98765abc10'), isNotNull);
    });

    test('returns null for any 10 digit number', () {
      expect(Validators.phone('9876543210'), isNull);
      expect(Validators.phone('1234567890'), isNull);
    });
  });

  group('Validators.age', () {
    test('returns error for invalid age', () {
      expect(Validators.age(null), isNotNull);
      expect(Validators.age(''), isNotNull);
      expect(Validators.age('abc'), isNotNull);
      expect(Validators.age('0'), isNotNull);
      expect(Validators.age('007'), isNotNull);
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
