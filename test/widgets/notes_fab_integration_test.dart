import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:hifah_task_manager/providers/notification_provider.dart';
import 'package:hifah_task_manager/providers/notes_provider.dart';
import 'package:hifah_task_manager/providers/profile_provider.dart';
import 'package:hifah_task_manager/providers/task_provider.dart';
import 'package:hifah_task_manager/screens/app_shell.dart';

void main() {
  testWidgets('the shared bottom plus button opens the note composer on Notes', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => TaskProvider()),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
          ChangeNotifierProvider(create: (_) => NotificationProvider()),
          ChangeNotifierProvider(create: (_) => NotesProvider()),
        ],
        child: const MaterialApp(home: AppShell()),
      ),
    );

    await tester.tap(find.text('Let’s Start'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Notes'));
    await tester.pumpAndSettle();

    // There is no separate Add note control at the top of the Notes screen.
    expect(find.text('Add note'), findsNothing);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('Create a note'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
