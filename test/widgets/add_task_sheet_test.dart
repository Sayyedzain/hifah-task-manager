import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hifah_task_manager/providers/task_provider.dart';
import 'package:hifah_task_manager/widgets/add_task_panel.dart';

class _TaskPanelHost extends StatefulWidget {
  const _TaskPanelHost({required this.provider});

  final TaskProvider provider;

  @override
  State<_TaskPanelHost> createState() => _TaskPanelHostState();
}

class _TaskPanelHostState extends State<_TaskPanelHost> {
  bool _visible = false;

  void _createTask({
    required String title,
    required String project,
    required String group,
    required DateTime dueAt,
  }) {
    widget.provider.addTask(
      title: title,
      project: project,
      group: group,
      dueAt: dueAt,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: PopScope<Object?>(
        canPop: !_visible,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && _visible) setState(() => _visible = false);
        },
        child: Scaffold(
          body: Stack(
            children: [
              Center(
                child: FilledButton(
                  onPressed: () => setState(() => _visible = true),
                  child: const Text('Open task form'),
                ),
              ),
              Positioned.fill(
                child: Offstage(
                  offstage: !_visible,
                  child: AddTaskPanel(
                    groups: widget.provider.groups,
                    initialDate: widget.provider.selectedDate,
                    isVisible: _visible,
                    onCreateTask: _createTask,
                    onCancel: () => setState(() => _visible = false),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets(
    'creating a task in a custom group updates task state',
    (tester) async {
      final provider = TaskProvider();
      expect(provider.addGroup('New Group'), isTrue);
      final initialCount = provider.tasks.length;

      await tester.pumpWidget(_TaskPanelHost(provider: provider));
      await tester.tap(find.text('Open task form'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).first,
        'Prepare deliverables',
      );

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New Group').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Create task'));
      await tester.pumpAndSettle();

      expect(provider.tasks, hasLength(initialCount + 1));
      expect(provider.tasks.last.title, 'Prepare deliverables');
      expect(provider.tasks.last.group, 'New Group');
      expect(find.text('Add a new task'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'canceling task creation does not change task state',
    (tester) async {
      final provider = TaskProvider();
      final initialTasks = List.of(provider.tasks);

      await tester.pumpWidget(_TaskPanelHost(provider: provider));
      await tester.tap(find.text('Open task form'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).first,
        'Discard this task',
      );

      // This form is an in-tree panel, not a pushed route. pageBack() looks
      // for a CupertinoNavigationBarBackButton and therefore is not valid
      // here. Ask the test binding to dispatch the platform system-back event
      // so PopScope can dismiss the panel without popping the app route.
      // ignore: invalid_use_of_protected_member
      final backWasHandled = await tester.binding.handlePopRoute();
      expect(backWasHandled, isTrue);
      await tester.pumpAndSettle();

      expect(provider.tasks, equals(initialTasks));
      expect(find.text('Add a new task'), findsNothing);
      expect(tester.takeException(), isNull);

      // Reopening the retained panel starts with an empty draft.
      await tester.tap(find.text('Open task form'));
      await tester.pumpAndSettle();
      final titleField = tester.widget<TextField>(find.byType(TextField).first);
      expect(titleField.controller?.text, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Cancel button closes task form without changing task state',
    (tester) async {
      final provider = TaskProvider();
      final initialTasks = List.of(provider.tasks);

      await tester.pumpWidget(_TaskPanelHost(provider: provider));
      await tester.tap(find.text('Open task form'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Do not save');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(provider.tasks, equals(initialTasks));
      expect(find.text('Add a new task'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'empty task title stays in the panel and shows validation',
    (tester) async {
      final provider = TaskProvider();
      final initialCount = provider.tasks.length;

      await tester.pumpWidget(_TaskPanelHost(provider: provider));
      await tester.tap(find.text('Open task form'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create task'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a task title.'), findsOneWidget);
      expect(find.text('Add a new task'), findsOneWidget);
      expect(provider.tasks, hasLength(initialCount));
      expect(tester.takeException(), isNull);
    },
  );
}
