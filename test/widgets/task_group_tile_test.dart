import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hifah_task_manager/core/theme/app_dimensions.dart';
import 'package:hifah_task_manager/models/task_group.dart';
import 'package:hifah_task_manager/widgets/project_type_icon.dart';
import 'package:hifah_task_manager/widgets/task_group_tile.dart';

void main() {
  testWidgets('task group icon tile uses 34x34 geometry and 9px corners', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TaskGroupTile(
            group: TaskGroup(
              title: 'Office Project',
              count: 4,
              progress: .5,
              type: TaskGroupType.office,
            ),
            onTap: _noop,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final tileFinder = find.ancestor(
      of: find.byType(ProjectTypeIcon),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.constraints?.hasTightWidth == true &&
            widget.constraints?.maxWidth == AppDimensions.taskGroupIconTile &&
            widget.constraints?.hasTightHeight == true &&
            widget.constraints?.maxHeight == AppDimensions.taskGroupIconTile,
      ),
    );
    expect(tileFinder, findsOneWidget);

    final tile = tester.widget<Container>(tileFinder);
    expect(
      tester.getSize(tileFinder),
      const Size(
        AppDimensions.taskGroupIconTile,
        AppDimensions.taskGroupIconTile,
      ),
    );
    final decoration = tile.decoration! as BoxDecoration;
    expect(
      decoration.borderRadius,
      BorderRadius.circular(AppDimensions.taskGroupIconRadius),
    );

    final icon = tester.widget<Image>(find.byType(Image));
    expect(icon.width, AppDimensions.icon);
    expect(icon.height, AppDimensions.icon);
  });
}

void _noop() {}
