import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_slicer/presentation/widgets/ghost_button.dart';

void main() {
  group('GhostButton', () {
    testWidgets('displays the label text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GhostButton(label: 'Click me', onTap: () {}),
          ),
        ),
      );

      expect(find.text('Click me'), findsOneWidget);
    });

    testWidgets('calls onTap when pressed', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GhostButton(
              label: 'Action',
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Action'));
      expect(tapped, isTrue);
    });
  });
}
