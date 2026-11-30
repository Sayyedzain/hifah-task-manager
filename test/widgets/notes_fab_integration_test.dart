import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:hifah_task_manager/models/task_group.dart';
import 'package:hifah_task_manager/models/task_item.dart';
import 'package:hifah_task_manager/providers/notification_provider.dart';
import 'package:hifah_task_manager/providers/notes_provider.dart';
import 'package:hifah_task_manager/providers/profile_provider.dart';
import 'package:hifah_task_manager/providers/task_provider.dart';
import 'package:hifah_task_manager/repositories/task_repository.dart';
import 'package:hifah_task_manager/screens/app_shell.dart';

void main() {
  testWidgets('the shared bottom plus button opens the note composer on Notes', (tester) async {
    // Use a phone-sized viewport and an empty task repository so overdue
    // sample reminders cannot cover the Notes screen during this navigation test.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => TaskProvider(repository: const _EmptyTaskRepository())),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
          ChangeNotifierProvider(create: (_) => NotificationProvider()),
          ChangeNotifierProvider(create: (_) => NotesProvider()),
        ],
        child: const MaterialApp(home: AppShell()),
      ),
    );
    expect(tester.takeException(), isNull, reason: 'The welcome screen should build without exceptions.');

    await tester.tap(find.text('Let’s Start'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'The app shell should build after starting.');

    await tester.tap(find.bySemanticsLabel('Notes'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Switching to Notes should not throw.');

    // There is no separate Add note control at the top of the Notes screen.
    expect(find.text('Add note'), findsNothing);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Create a note'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(tester.takeException(), isNull, reason: 'Opening the Notes composer should not throw.');
  });
}

class _EmptyTaskRepository implements TaskRepository {
  const _EmptyTaskRepository();
  @override
  List<TaskItem> loadTasks() => const <TaskItem>[];

  @override
  List<TaskGroup> loadGroups() => const <TaskGroup>[];
}
