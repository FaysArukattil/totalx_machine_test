import 'package:flutter_test/flutter_test.dart';
import 'package:totalx_machine_test/core/utils/validators.dart';

void main() {
  test('phone validator requires 10 digits', () {
    expect(Validators.phone('12345'), isNotNull);
    expect(Validators.phone('9876543210'), isNull);
  });
}
