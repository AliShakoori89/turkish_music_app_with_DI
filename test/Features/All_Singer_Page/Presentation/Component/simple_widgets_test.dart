import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/All_Singer_Page/Presentation/Component/custom_divider.dart';
import 'package:ritim/Features/All_Singer_Page/Presentation/Component/singer_name_widget.dart';

void main() {
  group('SingerNameWidget', () {
    testWidgets('should display the provided singer name', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingerNameWidget(singerName: 'Ahmet'),
          ),
        ),
      );

      expect(find.text('Ahmet'), findsOneWidget);
    });

    testWidgets('should display an empty name when provided', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingerNameWidget(singerName: ''),
          ),
        ),
      );

      expect(find.text(''), findsOneWidget);
    });

    testWidgets('should use the expected text style', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingerNameWidget(singerName: 'Ahmet'),
          ),
        ),
      );

      final textWidget = tester.widget<Text>(find.text('Ahmet'));

      expect(textWidget.style?.fontSize, 15);
      expect(textWidget.style?.color, Colors.white);
    });
  });

  group('CustomDivider', () {
    testWidgets('should render a divider', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomDivider(),
          ),
        ),
      );

      expect(find.byType(Divider), findsOneWidget);
    });

    testWidgets('should use the expected divider properties', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomDivider(),
          ),
        ),
      );

      final divider = tester.widget<Divider>(find.byType(Divider));

      expect(divider.thickness, 0.2);
      expect(divider.color, Colors.grey);
    });
  });
}
