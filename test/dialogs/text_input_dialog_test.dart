import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:organista/dialogs/text_input_dialog.dart';
import 'package:organista/l10n/app_localizations.dart';
import 'package:organista/l10n/app_localizations_sk.dart';

void main() {
  group('showTextInputDialog', () {
    const tileCount = 30;
    const openerTile = 'sheet 9';
    const actionLabel = 'Rename';
    const keyboardHeight = 400.0;
    final cancelLabel = AppLocalizationsSk().cancel;

    late Future<String?> dialogResult;

    /// A list whose tiles open the dialog with their own context, as the repository and playlist tiles do.
    Future<void> openDialogFromListTile(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('sk'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListView.builder(
              itemCount: tileCount,
              itemBuilder: (_, index) => Builder(
                builder: (tileContext) => ListTile(
                  title: Text('sheet $index'),
                  onTap: () => dialogResult = showTextInputDialog(
                    context: tileContext,
                    title: 'Rename music sheet',
                    actionLabel: actionLabel,
                    labelText: 'Name',
                    hintText: 'Enter a name',
                    initialText: 'old name',
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text(openerTile));
      await tester.pumpAndSettle();
    }

    /// The soft keyboard shrinks the list, so a tile near the bottom of the screen is unmounted while its
    /// dialog is still open (ORGANISTA-7G).
    Future<void> showKeyboard(WidgetTester tester) async {
      tester.view.viewInsets = FakeViewPadding(bottom: keyboardHeight * tester.view.devicePixelRatio);
      addTearDown(tester.view.reset);
      await tester.pumpAndSettle();
      expect(find.text(openerTile, skipOffstage: false), findsNothing, reason: 'the opener tile must be unmounted');
    }

    testWidgets('returns the entered text', (tester) async {
      await openDialogFromListTile(tester);

      await tester.enterText(find.byType(TextField), 'new name');
      await tester.tap(find.text(actionLabel));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(await dialogResult, 'new name');
    });

    testWidgets('cancel closes the dialog after the tile that opened it is unmounted', (tester) async {
      await openDialogFromListTile(tester);
      await showKeyboard(tester);

      await tester.tap(find.text(cancelLabel));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(await dialogResult, isNull);
    });

    testWidgets('returns the entered text after the tile that opened it is unmounted', (tester) async {
      await openDialogFromListTile(tester);
      await showKeyboard(tester);

      await tester.enterText(find.byType(TextField), 'new name');
      await tester.tap(find.text(actionLabel));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(await dialogResult, 'new name');
    });

    testWidgets('reports an empty name after the tile that opened it is unmounted', (tester) async {
      await openDialogFromListTile(tester);
      await showKeyboard(tester);

      await tester.enterText(find.byType(TextField), '  ');
      await tester.tap(find.text(actionLabel));
      await tester.pumpAndSettle();

      expect(find.text(AppLocalizationsSk().inputCannotBeEmpty), findsOneWidget);
    });
  });
}
