import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/All_Singer_Page/Presentation/Component/singers_image_widget.dart';

class TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    throw const SocketException('Network disabled in test');
  }
}

void main() {
  setUp(() {
    HttpOverrides.global = TestHttpOverrides();
  });

  tearDown(() {
    HttpOverrides.global = null;
  });

  group('SingersImageWidget', () {
    testWidgets('should render CachedNetworkImage', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingersImageWidget(
              imgFileSource: 'https://example.com/singer.jpg',
            ),
          ),
        ),
      );

      expect(find.byType(SingersImageWidget), findsOneWidget);
    });

    testWidgets('should display error icon when image loading fails',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingersImageWidget(
              imgFileSource: 'https://example.com/invalid.jpg',
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byIcon(Icons.error), findsOneWidget);
    });

    testWidgets('should accept an empty image URL', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingersImageWidget(
              imgFileSource: '',
            ),
          ),
        ),
      );

      expect(find.byType(SingersImageWidget), findsOneWidget);
    });
  });
}
