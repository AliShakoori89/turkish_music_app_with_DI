import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('pump diagnostic', (tester) async {
    debugPrint('DIAG 1: before pumpWidget');

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AlertDialog(
            content: Row(
              children: [
                Icon(Icons.hourglass_empty),
                SizedBox(width: 12),
                Text('Logging out...'),
              ],
            ),
          ),
        ),
      ),
    );

    debugPrint('DIAG 2: after pumpWidget');

    await tester.pump(const Duration(milliseconds: 1));

    debugPrint('DIAG 3: after pump');

    expect(find.text('Logging out...'), findsOneWidget);
  });
}