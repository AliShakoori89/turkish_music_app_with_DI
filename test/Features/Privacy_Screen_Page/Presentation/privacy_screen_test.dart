import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ritim/Features/Authentication_Page/Presentation/authenticate_page.dart';
import 'package:ritim/Features/Privacy_Screen_Page/Domain/repositories/privacy_repository.dart';
import 'package:ritim/Features/Privacy_Screen_Page/Domain/useCases/accept_privacy_policy.dart';
import 'package:ritim/Features/Privacy_Screen_Page/Presentation/privacy_screen.dart';

class FakePrivacyRepository implements PrivacyRepository {
  FakePrivacyRepository({this.error});

  final Object? error;
  int acceptCallCount = 0;

  @override
  Future<bool> getPrivacyAgreement() async => false;

  @override
  Future<void> acceptPrivacyPolicy() async {
    acceptCallCount++;

    if (error != null) {
      throw error!;
    }
  }
}

void main() {
  late FakePrivacyRepository repository;
  late GoRouter router;

  setUp(() {
    repository = FakePrivacyRepository();

    router = GoRouter(
      initialLocation: '/privacy',
      routes: [
        GoRoute(
          path: '/privacy',
          builder: (context, state) => TermsAndConditionsPage(
            acceptPrivacyPolicy: AcceptPrivacyPolicy(repository),
          ),
        ),
        GoRoute(
          path: '/${AuthenticatePage.routeName}',
          builder: (context, state) => const Scaffold(
            body: Text('Authentication Screen'),
          ),
        ),
      ],
    );
  });

  tearDown(() {
    router.dispose();
  });

  Widget createApp() {
    return MaterialApp.router(
      routerConfig: router,
    );
  }

  group('TermsAndConditionsPage', () {
    testWidgets('should show unchecked checkbox and disabled button',
        (tester) async {
      await tester.pumpWidget(createApp());

      final checkbox = tester.widget<Checkbox>(
        find.byType(Checkbox),
      );
      final button = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton),
      );

      expect(checkbox.value, isFalse);
      expect(button.onPressed, isNull);
      expect(repository.acceptCallCount, 0);
    });

    testWidgets('should enable button after checking checkbox', (tester) async {
      await tester.pumpWidget(createApp());

      await tester.ensureVisible(find.byType(Checkbox));
      await tester.tap(find.byType(Checkbox));
      await tester.pump();

      final checkbox = tester.widget<Checkbox>(
        find.byType(Checkbox),
      );
      final button = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton),
      );

      expect(checkbox.value, isTrue);
      expect(button.onPressed, isNotNull);
      expect(repository.acceptCallCount, 0);
    });

    testWidgets('should accept policy and navigate to authentication',
        (tester) async {
      await tester.pumpWidget(createApp());

      await tester.ensureVisible(find.byType(Checkbox));
      await tester.tap(find.byType(Checkbox));
      await tester.pump();

      await tester.ensureVisible(find.text('I agree'));
      await tester.tap(find.text('I agree'));
      await tester.pumpAndSettle();

      expect(repository.acceptCallCount, 1);
      expect(find.text('Authentication Screen'), findsOneWidget);
    });

    testWidgets('should not navigate when accepting policy fails',
        (tester) async {
      repository = FakePrivacyRepository(
        error: Exception('Failed to save privacy agreement'),
      );

      router.dispose();

      router = GoRouter(
        initialLocation: '/privacy',
        routes: [
          GoRoute(
            path: '/privacy',
            builder: (context, state) => TermsAndConditionsPage(
              acceptPrivacyPolicy: AcceptPrivacyPolicy(repository),
            ),
          ),
          GoRoute(
            path: '/${AuthenticatePage.routeName}',
            builder: (context, state) => const Scaffold(
              body: Text('Authentication Screen'),
            ),
          ),
        ],
      );

      await tester.pumpWidget(createApp());

      await tester.ensureVisible(find.byType(Checkbox));
      await tester.tap(find.byType(Checkbox));
      await tester.pump();

      await tester.ensureVisible(find.text('I agree'));
      await tester.tap(find.text('I agree'));
      await tester.pump();
      await tester.pump();

      expect(repository.acceptCallCount, 1);
      expect(find.text('Authentication Screen'), findsNothing);
      expect(find.text('I agree'), findsOneWidget);
      expect(
        find.text(
          'Could not save your privacy agreement. Please try again.',
        ),
        findsOneWidget,
      );
    });
  });
}
