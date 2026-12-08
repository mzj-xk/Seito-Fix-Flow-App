import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/shared/utils/throttler.dart';

void main() {
  test('runs the first call and blocks calls inside the window', () {
    var now = DateTime.utc(2026, 12, 8, 10);
    final throttler = Throttler(
      interval: const Duration(milliseconds: 500),
      clock: () => now,
    );
    var runs = 0;

    expect(throttler.run(() => runs++), isTrue);
    expect(throttler.run(() => runs++), isFalse);
    expect(runs, 1);

    now = now.add(const Duration(milliseconds: 499));
    expect(throttler.run(() => runs++), isFalse);

    now = now.add(const Duration(milliseconds: 1));
    expect(throttler.run(() => runs++), isTrue);
    expect(runs, 2);
  });

  test('reset allows an immediate run', () {
    final throttler = Throttler(interval: const Duration(minutes: 1));
    var runs = 0;

    expect(throttler.run(() => runs++), isTrue);
    expect(throttler.run(() => runs++), isFalse);

    throttler.reset();
    expect(throttler.run(() => runs++), isTrue);
    expect(runs, 2);
  });
}
