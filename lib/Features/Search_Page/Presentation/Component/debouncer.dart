import 'dart:async';

class Debouncer {
  final int milliseconds;
  Timer? timer;

  Debouncer({required this.milliseconds});

  void run(void Function() action) {
    timer?.cancel();

    timer = Timer(
      Duration(milliseconds: milliseconds),
      () {
        timer = null;
        action();
      },
    );
  }

  void reset() {
    timer?.cancel();
    timer = null;
  }
}
