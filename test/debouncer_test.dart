import 'package:flutter_test/flutter_test.dart';
import 'package:totalx_machine_test/core/utils/debouncer.dart';

void main() {
  test('Debouncer runs only the last scheduled action', () async {
    final debouncer = Debouncer(delay: const Duration(milliseconds: 50));
    final calls = <String>[];

    debouncer.run(() => calls.add('first'));
    debouncer.run(() => calls.add('second'));
    debouncer.run(() => calls.add('third'));

    expect(calls, isEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(calls, ['third']);

    debouncer.dispose();
  });
}
