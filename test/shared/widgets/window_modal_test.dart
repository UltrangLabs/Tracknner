import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/shared/widgets/window_modal.dart';

const String _modalText = 'Contenido del modal';
const Key _openButton = Key('openModal');

Future<void> _openModal(
  WidgetTester tester, {
  required bool barrierDismissible,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              key: _openButton,
              onPressed: () => WindowModal.show<void>(
                context: context,
                barrierDismissible: barrierDismissible,
                child: const Text(_modalText),
              ),
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(_openButton));
  await tester.pumpAndSettle();
}

/// Un toque en la esquina, fuera de la ventana del modal.
Future<void> _tapOutside(WidgetTester tester) async {
  await tester.tapAt(const Offset(5, 5));
  await tester.pumpAndSettle();
}

Future<void> _pressBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  group('WindowModal not dismissible', () {
    testWidgets('stays open after a tap outside', (tester) async {
      await _openModal(tester, barrierDismissible: false);

      await _tapOutside(tester);

      expect(find.text(_modalText), findsOneWidget);
    });

    testWidgets('stays open after the back button', (tester) async {
      await _openModal(tester, barrierDismissible: false);

      await _pressBack(tester);

      expect(find.text(_modalText), findsOneWidget);
    });

    testWidgets('closes when its content pops it', (tester) async {
      await _openModal(tester, barrierDismissible: false);

      Navigator.of(tester.element(find.text(_modalText))).pop();
      await tester.pumpAndSettle();

      expect(find.text(_modalText), findsNothing);
    });
  });

  group('WindowModal dismissible', () {
    testWidgets('closes after a tap outside', (tester) async {
      await _openModal(tester, barrierDismissible: true);

      await _tapOutside(tester);

      expect(find.text(_modalText), findsNothing);
    });

    testWidgets('closes after the back button', (tester) async {
      await _openModal(tester, barrierDismissible: true);

      await _pressBack(tester);

      expect(find.text(_modalText), findsNothing);
    });
  });
}
