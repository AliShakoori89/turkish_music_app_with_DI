import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ritim/Features/All_Singer_Page/Presentation/all_singer_page.dart';
import 'package:ritim/Features/Singer_Page/Domain/entities/singer_entity.dart';

void main() {
  late GoRouter router;

  Future<void> pumpAllSingerPage(
    WidgetTester tester, {
    Object? extra,
  }) async {
    router = GoRouter(
      initialLocation: '/all-singers',
      routes: [
        GoRoute(
          path: '/all-singers',
          builder: (context, state) => const AllSingerPage(),
        ),
        GoRoute(
          path: '/SingerPage',
          builder: (context, state) {
            final singer = state.extra as SingerEntity;

            return Scaffold(
              body: Text('Selected singer: ${singer.name}'),
            );
          },
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
      ),
    );

    router.go('/all-singers', extra: extra);

    await tester.pumpAndSettle();
  }

  tearDown(() {
    router.dispose();
  });

  group('AllSingerPage', () {
    testWidgets(
      'should display singers in alphabetical order',
      (tester) async {
        final singers = [
          SingerEntity(
            id: 1,
            name: 'Zeynep',
            imageSource: '',
          ),
          SingerEntity(
            id: 2,
            name: 'Ahmet',
            imageSource: '',
          ),
          SingerEntity(
            id: 3,
            name: 'Mehmet',
            imageSource: '',
          ),
        ];

        await pumpAllSingerPage(
          tester,
          extra: singers,
        );

        final ahmetPosition = tester.getTopLeft(
          find.text('Ahmet'),
        );

        final mehmetPosition = tester.getTopLeft(
          find.text('Mehmet'),
        );

        final zeynepPosition = tester.getTopLeft(
          find.text('Zeynep'),
        );

        expect(
          ahmetPosition.dy,
          lessThan(mehmetPosition.dy),
        );

        expect(
          mehmetPosition.dy,
          lessThan(zeynepPosition.dy),
        );
      },
    );

    testWidgets(
      'should display empty message when singer list is empty',
      (tester) async {
        await pumpAllSingerPage(
          tester,
          extra: <SingerEntity>[],
        );

        expect(
          find.text('No singers found'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'should display empty message when extra is invalid',
      (tester) async {
        await pumpAllSingerPage(
          tester,
          extra: 'invalid data',
        );

        expect(
          find.text('No singers found'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'should navigate with selected singer as extra',
      (tester) async {
        final singers = [
          SingerEntity(
            id: 1,
            name: 'Zeynep',
            imageSource: '',
          ),
          SingerEntity(
            id: 2,
            name: 'Ahmet',
            imageSource: '',
          ),
        ];

        await pumpAllSingerPage(
          tester,
          extra: singers,
        );

        await tester.tap(
          find.text('Ahmet'),
        );

        await tester.pumpAndSettle();

        expect(
          find.text('Selected singer: Ahmet'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'should display Unknown when singer name is null',
      (tester) async {
        final singers = [
          SingerEntity(
            id: 1,
            name: null,
            imageSource: '',
          ),
        ];

        await pumpAllSingerPage(
          tester,
          extra: singers,
        );

        expect(
          find.text('Unknown'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'should not modify the original singer list',
      (tester) async {
        final singers = [
          SingerEntity(id: 1, name: 'Zeynep', imageSource: ''),
          SingerEntity(id: 2, name: 'Ahmet', imageSource: ''),
          SingerEntity(id: 3, name: 'Mehmet', imageSource: ''),
        ];

        final originalOrder = singers.map((singer) => singer.name).toList();

        await pumpAllSingerPage(
          tester,
          extra: singers,
        );

        expect(
          singers.map((singer) => singer.name).toList(),
          originalOrder,
        );
      },
    );

    testWidgets(
      'should sort singer names without case sensitivity',
      (tester) async {
        final singers = [
          SingerEntity(id: 1, name: 'zeynep', imageSource: ''),
          SingerEntity(id: 2, name: 'ahmet', imageSource: ''),
          SingerEntity(id: 3, name: 'Mehmet', imageSource: ''),
        ];

        await pumpAllSingerPage(
          tester,
          extra: singers,
        );

        final ahmetPosition = tester.getTopLeft(find.text('ahmet'));
        final mehmetPosition = tester.getTopLeft(find.text('Mehmet'));
        final zeynepPosition = tester.getTopLeft(find.text('zeynep'));

        expect(ahmetPosition.dy, lessThan(mehmetPosition.dy));
        expect(mehmetPosition.dy, lessThan(zeynepPosition.dy));
      },
    );
  });
}
