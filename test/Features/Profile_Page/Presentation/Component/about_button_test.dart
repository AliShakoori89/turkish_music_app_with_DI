
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Profile_Page/Presentation/Component/about_button.dart';

void main() {
  Widget createTestWidget({
    required Future<String> Function() versionProvider,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: AboutButton(
          versionProvider: versionProvider,
        ),
      ),
    );
  }

  group('AboutButton', () {
    testWidgets('should display About button', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          versionProvider: () async => '1.1.1',
        ),
      );

      expect(find.text('About'), findsOneWidget);
    });

    testWidgets('should display app information and version',
            (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              versionProvider: () async => '1.1.1',
            ),
          );

          await tester.tap(find.text('About'));
          await tester.pumpAndSettle();

          expect(find.text('About Ritim'), findsOneWidget);
          expect(find.text('App version'), findsOneWidget);
          expect(find.text('1.1.1'), findsOneWidget);
          expect(find.text('Developed by'), findsOneWidget);
          expect(find.text('A. Shakoori'), findsOneWidget);
          expect(find.text('P. Pourhakim'), findsOneWidget);
          expect(find.text('Close'), findsOneWidget);
        });

    testWidgets('should display loading while fetching version',
            (tester) async {
          final completer = Completer<String>();

          await tester.pumpWidget(
            createTestWidget(
              versionProvider: () => completer.future,
            ),
          );

          await tester.tap(find.text('About'));
          await tester.pump();

          expect(find.text('Loading...'), findsOneWidget);

          completer.complete('1.1.1');
          await tester.pumpAndSettle();

          expect(find.text('1.1.1'), findsOneWidget);
          expect(find.text('Loading...'), findsNothing);
        });

    testWidgets('should close dialog when Close is tapped',
            (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              versionProvider: () async => '1.1.1',
            ),
          );

          await tester.tap(find.text('About'));
          await tester.pumpAndSettle();

          expect(find.text('About Ritim'), findsOneWidget);

          await tester.tap(find.text('Close'));
          await tester.pumpAndSettle();

          expect(find.text('About Ritim'), findsNothing);
        });
  });
}
