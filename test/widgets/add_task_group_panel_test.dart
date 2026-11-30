import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hifah_task_manager/providers/task_provider.dart';
import 'package:hifah_task_manager/widgets/add_task_group_panel.dart';

class _PanelHost extends StatefulWidget {
  const _PanelHost({required this.provider});

  final TaskProvider provider;

  @override
  State<_PanelHost> createState() => _PanelHostState();
}

class _PanelHostState extends State<_PanelHost> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Stack(
          children: [
            Center(
              child: FilledButton(
                onPressed: () => setState(() => _visible = true),
                child: const Text('Add group'),
              ),
            ),
            Positioned.fill(
              child: Offstage(
                offstage: !_visible,
                child: AddTaskGroupPanel(
                  onCreateGroup: widget.provider.addGroup,
                  onCancel: () => setState(() => _visible = false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  testWidgets('creates a task group without pushing or popping a route', (tester) async {
    final provider = TaskProvider();
    await tester.pumpWidget(_PanelHost(provider: provider));

    await tester.tap(find.text('Add group'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'University Work');
    await tester.tap(find.text('Create group'));
    await tester.pumpAndSettle();

    expect(provider.groups.any((group) => group.title == 'University Work'), isTrue);
    expect(find.text('Create task group'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('canceling the add-group panel leaves group state unchanged', (tester) async {
    final provider = TaskProvider();
    final initialGroups = List.of(provider.groups);
    await tester.pumpWidget(_PanelHost(provider: provider));

    await tester.tap(find.text('Add group'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Should Not Be Added');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(provider.groups, equals(initialGroups));
    expect(find.text('Create task group'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty group name displays validation without closing panel', (tester) async {
    final provider = TaskProvider();
    await tester.pumpWidget(_PanelHost(provider: provider));

    await tester.tap(find.text('Add group'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create group'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a group name.'), findsOneWidget);
    expect(find.text('Create task group'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('duplicate group name displays a validation message', (tester) async {
    final provider = TaskProvider();
    final existingName = provider.groups.first.title;
    await tester.pumpWidget(_PanelHost(provider: provider));

    await tester.tap(find.text('Add group'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), existingName);
    await tester.tap(find.text('Create group'));
    await tester.pumpAndSettle();

    expect(find.text('A group with this name already exists.'), findsOneWidget);
    expect(find.text('Create task group'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
