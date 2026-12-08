import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/shared/utils/debouncer.dart';

void main() {
  test('runs once after the window with the last action', () {
    fakeAsync((async) {
      final debouncer = Debouncer(duration: const Duration(milliseconds: 300));
      var runs = 0;

      debouncer.run(() => runs++);
      debouncer.run(() => runs += 10);
      debouncer.run(() => runs += 100);

      expect(runs, 0);
      async.elapse(const Duration(milliseconds: 299));
      expect(runs, 0);
      async.elapse(const Duration(milliseconds: 1));
      expect(runs, 100);

      debouncer.cancel();
    });
  });

  test('flush runs the pending action immediately', () {
    fakeAsync((async) {
      final debouncer = Debouncer(duration: const Duration(milliseconds: 300));
      var runs = 0;

      debouncer.run(() => runs++);
      debouncer.flush();

      expect(runs, 1);
      async.elapse(const Duration(milliseconds: 300));
      expect(runs, 1);

      debouncer.cancel();
    });
  });

  test('cancel drops the pending action', () {
    fakeAsync((async) {
      final debouncer = Debouncer(duration: const Duration(milliseconds: 300));
      var runs = 0;

      debouncer.run(() => runs++);
      expect(debouncer.isPending, isTrue);
      debouncer.cancel();
      async.elapse(const Duration(seconds: 1));

      expect(runs, 0);
      expect(debouncer.isPending, isFalse);
    });
  });
}
