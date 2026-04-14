import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_slicer/presentation/widgets/page_card.dart';
import 'package:pdf_slicer/presentation/widgets/page_grid.dart';

void main() {
  group('PageGrid', () {
    final thumbnails = List.generate(5, (i) => 'data:image/jpeg;base64,thumb$i');

    testWidgets('renders one PageCard per thumbnail', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 600,
              height: 800,
              child: PageGrid(
                thumbnails: thumbnails,
                selectedPages: const {},
                sortedSelection: const [],
                onTogglePage: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(find.byType(PageCard), findsNWidgets(5));
    });

    testWidgets('marks selected cards correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 600,
              height: 800,
              child: PageGrid(
                thumbnails: thumbnails,
                selectedPages: const {2, 4},
                sortedSelection: const [2, 4],
                onTogglePage: (_) {},
              ),
            ),
          ),
        ),
      );

      // Pages 2 and 4 should have visible badge numbers "1" and "2".
      // Page numbers 1-5 are always visible.
      // Badge "1" is the order for page 2, badge "2" for page 4.
      final cards = tester.widgetList<PageCard>(find.byType(PageCard)).toList();
      expect(cards[1].isSelected, isTrue); // page 2 (index 1)
      expect(cards[1].selectionOrder, 1);
      expect(cards[3].isSelected, isTrue); // page 4 (index 3)
      expect(cards[3].selectionOrder, 2);
      expect(cards[0].isSelected, isFalse);
      expect(cards[2].isSelected, isFalse);
      expect(cards[4].isSelected, isFalse);
    });

    testWidgets('calls onTogglePage with correct page number', (tester) async {
      int? toggledPage;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 600,
              height: 800,
              child: PageGrid(
                thumbnails: thumbnails,
                selectedPages: const {},
                sortedSelection: const [],
                onTogglePage: (page) => toggledPage = page,
              ),
            ),
          ),
        ),
      );

      // Tap the third card (page 3).
      final cards = find.byType(PageCard);
      await tester.tap(cards.at(2));
      expect(toggledPage, 3);
    });

    testWidgets('renders empty grid when no thumbnails', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 600,
              height: 800,
              child: PageGrid(
                thumbnails: const [],
                selectedPages: const {},
                sortedSelection: const [],
                onTogglePage: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(find.byType(PageCard), findsNothing);
    });
  });
}
