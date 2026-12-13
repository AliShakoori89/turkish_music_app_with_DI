import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import 'package:ritim/Features/All_Singer_Page/Presentation/Component/alphabet_widget.dart';
import 'package:ritim/Features/Singer_Page/Domain/entities/singer_entity.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AlphabetWidget', () {
    late ItemScrollController itemScrollController;
    late ItemPositionsListener itemPositionsListener;
    late List<SingerEntity> singers;

    setUp(() {
      itemScrollController = ItemScrollController();
      itemPositionsListener = ItemPositionsListener.create();

      singers = List.generate(
        40,
        (index) => SingerEntity(
          id: index,
          name: 'Singer $index',
        ),
      );

      // Ø­Ø±Ù C Ø¯Ø± Ù…ÙˆÙ‚Ø¹ÛŒØª 30 Ù‚Ø±Ø§Ø± Ù…ÛŒâ€ŒÚ¯ÛŒØ±Ø¯.
      singers[30] = SingerEntity(
        id: 30,
        name: 'Charlie',
      );
    });

    Widget buildTestWidget() {
      return MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              Expanded(
                child: ScrollablePositionedList.builder(
                  itemCount: singers.length,
                  itemScrollController: itemScrollController,
                  itemPositionsListener: itemPositionsListener,
                  itemBuilder: (context, index) {
                    return SizedBox(
                      height: 50,
                      child: Text(singers[index].name!),
                    );
                  },
                ),
              ),
              SizedBox(
                width: 60,
                child: AlphabetWidget(
                  itemScrollController: itemScrollController,
                  allSinger: singers,
                ),
              ),
            ],
          ),
        ),
      );
    }

    testWidgets('should display all English alphabet letters', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      for (var code = 65; code <= 90; code++) {
        final letter = String.fromCharCode(code);

        expect(find.text(letter), findsOneWidget);
      }
    });

    testWidgets('should highlight selected alphabet letter', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      await tester.tap(find.text('C'));
      await tester.pump();

      final selectedLetter = tester.widget<Text>(
        find.text('C'),
      );

      expect(selectedLetter.style?.fontSize, 30);
      expect(selectedLetter.style?.color, Colors.purple);
    });

    testWidgets('should jump to the first singer matching selected letter', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      await tester.tap(find.text('C'));
      await tester.pumpAndSettle();

      final visibleItems = itemPositionsListener.itemPositions.value;

      expect(
        visibleItems.any(
          (position) => position.index == 30,
        ),
        isTrue,
      );
    });

    testWidgets(
      'should not throw when selected letter has no matching singer',
      (tester) async {
        // Ø§ÙØ²Ø§ÛŒØ´ Ø§Ø±ØªÙØ§Ø¹ ØµÙØ­Ù‡ Ø¨Ø±Ø§ÛŒ Ù‚Ø§Ø¨Ù„ Ù…Ø´Ø§Ù‡Ø¯Ù‡ Ø¨ÙˆØ¯Ù† ØªÙ…Ø§Ù… Ø­Ø±ÙˆÙ
        tester.view.physicalSize = const Size(800, 1000);
        tester.view.devicePixelRatio = 1;

        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(buildTestWidget());

        expect(find.text('Z'), findsOneWidget);

        await tester.tap(find.text('Z'));
        await tester.pump();

        final selectedLetter = tester.widget<Text>(
          find.text('Z'),
        );

        expect(selectedLetter.style?.fontSize, 30);
        expect(selectedLetter.style?.color, Colors.purple);
      },
    );
  });
}

