
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';
import 'package:ritim/Features/Profile_Page/Presentation/Component/share_button.dart';

class FakeSharePlatform extends SharePlatform {
  ShareParams? lastParams;
  int callCount = 0;

  @override
  Future<ShareResult> share(ShareParams params) async {
    callCount++;
    lastParams = params;

    return const ShareResult(
      'success',
      ShareResultStatus.success,
    );
  }
}

void main() {
  group('ShareButton Widget Tests', () {
    late FakeSharePlatform fakePlatform;
    late SharePlus fakeSharePlus;

    setUp(() {
      fakePlatform = FakeSharePlatform();
      fakeSharePlus = SharePlus.custom(fakePlatform);
    });

    testWidgets(
      'should display Share button',
          (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: ShareButton(),
            ),
          ),
        );

        expect(find.text('Share'), findsOneWidget);
        expect(find.byIcon(Icons.share), findsOneWidget);
      },
    );

    testWidgets(
      'should share app information when tapped',
          (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ShareButton(
                sharePlus: fakeSharePlus,
              ),
            ),
          ),
        );

        await tester.tap(find.text('Share'));
        await tester.pumpAndSettle();

        expect(fakePlatform.callCount, 1);

        expect(
          fakePlatform.lastParams?.text,
          'Discover Ritim, a Turkish music app! 🎵',
        );

        expect(
          fakePlatform.lastParams?.subject,
          'Ritim - Turkish Music',
        );
      },
    );
  });
}
