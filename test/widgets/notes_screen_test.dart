import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:hifah_task_manager/providers/notes_provider.dart';
import 'package:hifah_task_manager/screens/notes_screen.dart';

void main() {
  testWidgets('a note can be created and deleted from the Notes screen', (tester) async {
    final notesProvider = NotesProvider();
    final notesScreenKey = GlobalKey<NotesScreenState>();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: notesProvider,
        child: MaterialApp(
          home: Scaffold(body: NotesScreen(key: notesScreenKey)),
        ),
      ),
    );

    expect(find.text('Add note'), findsNothing);
    notesScreenKey.currentState!.openComposer();
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), 'Sprint planning');
    await tester.enterText(fields.at(1), 'Review open tasks and assign owners.');
    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();

    expect(notesProvider.notes, hasLength(1));
    expect(find.text('Sprint planning'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete note'));
    await tester.pumpAndSettle();

    expect(notesProvider.notes, isEmpty);
    expect(find.text('Sprint planning'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
