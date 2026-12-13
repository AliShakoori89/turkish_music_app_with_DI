import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Search_Page/Presentation/Component/debouncer.dart';

void main() {
  group('Debouncer', () {
    test('should execute action after the specified delay', () async {
      final debouncer = Debouncer(milliseconds: 30);
      var executed = false;

      debouncer.run(() {
        executed = true;
      });

      expect(executed, isFalse);

      await Future.delayed(const Duration(milliseconds: 50));

      expect(executed, isTrue);
    });

    test('should execute only the latest action', () async {
      final debouncer = Debouncer(milliseconds: 30);
      var firstExecuted = false;
      var secondExecuted = false;

      debouncer.run(() {
        firstExecuted = true;
      });

      await Future.delayed(const Duration(milliseconds: 10));

      debouncer.run(() {
        secondExecuted = true;
      });

      await Future.delayed(const Duration(milliseconds: 50));

      expect(firstExecuted, isFalse);
      expect(secondExecuted, isTrue);
    });

    test('reset should cancel pending action', () async {
      final debouncer = Debouncer(milliseconds: 30);
      var executed = false;

      debouncer.run(() {
        executed = true;
      });

      debouncer.reset();

      await Future.delayed(const Duration(milliseconds: 50));

      expect(executed, isFalse);
    });

    test('should allow running a new action after reset', () async {
      final debouncer = Debouncer(milliseconds: 30);
      var executed = false;

      debouncer.run(() {});

      debouncer.reset();

      debouncer.run(() {
        executed = true;
      });

      await Future.delayed(const Duration(milliseconds: 50));

      expect(executed, isTrue);
    });
  });
}
