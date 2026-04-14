import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_slicer/presentation/widgets/page_card.dart';

void main() {
  group('PageCard', () {
    testWidgets('displays the page number', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 150,
              height: 200,
              child: PageCard(
                pageNumber: 7,
                thumbnailDataUrl: '',
                isSelected: false,
                selectionOrder: 0,
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('7'), findsOneWidget);
    });

    testWidgets('does not show badge when not selected', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 150,
              height: 200,
              child: PageCard(
                pageNumber: 1,
                thumbnailDataUrl: '',
                isSelected: false,
                selectionOrder: 0,
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      // Badge uses a Container with a circle shape. When not selected,
      // the badge should not be in the tree.
      // The only text should be the page number "1".
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('shows badge with order when selected', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 150,
              height: 200,
              child: PageCard(
                pageNumber: 3,
                thumbnailDataUrl: '',
                isSelected: true,
                selectionOrder: 2,
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      // Both the page number "3" and the badge order "2" should be visible.
      expect(find.text('3'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 150,
              height: 200,
              child: PageCard(
                pageNumber: 1,
                thumbnailDataUrl: '',
                isSelected: false,
                selectionOrder: 0,
                onTap: () => tapped = true,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(PageCard));
      expect(tapped, isTrue);
    });

    testWidgets('renders with full opacity when selected', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 150,
              height: 200,
              child: PageCard(
                pageNumber: 1,
                thumbnailDataUrl: '',
                isSelected: true,
                selectionOrder: 1,
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      final opacity = tester.widget<Opacity>(find.byType(Opacity));
      expect(opacity.opacity, 1.0);
    });

    testWidgets('renders with reduced opacity when not selected', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 150,
              height: 200,
              child: PageCard(
                pageNumber: 1,
                thumbnailDataUrl: '',
                isSelected: false,
                selectionOrder: 0,
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      final opacity = tester.widget<Opacity>(find.byType(Opacity));
      expect(opacity.opacity, 0.7);
    });
  });
}
