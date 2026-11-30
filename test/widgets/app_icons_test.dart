import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:hifah_task_manager/core/theme/app_colors.dart';
import 'package:hifah_task_manager/core/theme/app_dimensions.dart';
import 'package:hifah_task_manager/models/task_item.dart';
import 'package:hifah_task_manager/providers/notification_provider.dart';
import 'package:hifah_task_manager/widgets/app_bottom_navigation.dart';
import 'package:hifah_task_manager/widgets/notification_bell_button.dart';
import 'package:hifah_task_manager/widgets/project_type_icon.dart';

void main() {
  testWidgets('bottom navigation icons are supplied assets at 24x24', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppBottomNavigation(
            selectedIndex: 0,
            onSelect: _noop,
            showFab: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final suppliedIcons = tester.widgetList<Image>(find.byType(Image));
    final assetPaths = suppliedIcons
        .map((image) => (image.image as AssetImage).assetName)
        .toList();

    expect(assetPaths, contains('assets/icons/task_bar/home.png'));
    expect(assetPaths, contains('assets/icons/task_bar/calendar.png'));
    expect(assetPaths, contains('assets/icons/task_bar/document-text.png'));
    expect(assetPaths, contains('assets/icons/task_bar/profile-2user.png'));

    for (final image in suppliedIcons) {
      expect(image.width, 24);
      expect(image.height, 24);
    }
  });

  testWidgets('bottom navigation uses the lavender surface and icon drop shadows', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppBottomNavigation(
            selectedIndex: 0,
            onSelect: _noop,
            showFab: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final bottomBar = tester.widget<BottomAppBar>(find.byType(BottomAppBar));
    expect(bottomBar.color, const Color(0xFFEEE9FF));

    // The former gradient beneath the FAB is intentionally removed.
    final gradients = find.byWidgetPredicate(
      (widget) => widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).gradient is RadialGradient,
    );
    expect(gradients, findsNothing);

    // Each supplied navigation icon has a blurred alpha-silhouette shadow.
    expect(find.byType(ImageFiltered), findsNWidgets(4));

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppBottomNavigation(
            selectedIndex: 3,
            onSelect: _noop,
            showFab: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(gradients, findsNothing);
    expect(find.byType(ImageFiltered), findsNWidgets(4));
  });

  testWidgets('selected navigation icon is filled without a tile background', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppBottomNavigation(
            selectedIndex: 0,
            onSelect: _noop,
            showFab: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Navigation items should not draw a selected-state tile behind the icon.
    expect(find.byType(AnimatedContainer), findsNothing);

    final filters = tester.widgetList<ColorFiltered>(find.byType(ColorFiltered)).toList();
    // Each navigation item has one tinted shadow image followed by its
    // visible foreground icon. The foreground filter is the second in each pair.
    expect(filters, hasLength(8));
    expect(
      filters[1].colorFilter,
      const ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
    );
  });

  testWidgets('named project groups use their supplied 20x20 icons', (
    tester,
  ) async {
    const cases = <String, String>{
      'Office Project': 'assets/icons/projects/briefcase.png',
      'Daily Study': 'assets/icons/projects/book.png',
      'Personal Project': 'assets/icons/projects/user-octagon.png',
    };

    for (final entry in cases.entries) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectTypeIcon(
              groupName: entry.key,
              fallbackIcon: Icons.folder_rounded,
              fallbackColor: AppColors.primary,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final image = tester.widget<Image>(find.byType(Image));
      expect((image.image as AssetImage).assetName, entry.value);
      expect(image.width, AppDimensions.icon);
      expect(image.height, AppDimensions.icon);
    }
  });

  testWidgets('notification icon is displayed at 20x20', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => NotificationProvider(),
        child: const MaterialApp(
          home: Scaffold(
            body: NotificationBellButton(onPressed: _noopVoid),
          ),
        ),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as AssetImage).assetName,
      'assets/icons/task_bar/notification.png',
    );
    expect(image.width, AppDimensions.icon);
    expect(image.height, AppDimensions.icon);
  });

  testWidgets('notification badge stays inside the bell icon bounds', (
    tester,
  ) async {
    final provider = NotificationProvider();
    final now = DateTime(2026, 11, 30, 12);
    provider.checkTaskDeadlines(
      [
        TaskItem(
          id: 'overdue-task',
          project: 'Office Project',
          title: 'Prepare presentation',
          group: 'Office Project',
          dueAt: now.subtract(const Duration(minutes: 1)),
        ),
      ],
      now: now,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<NotificationProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: Scaffold(
            body: NotificationBellButton(onPressed: _noopVoid),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final stackFinder = find.descendant(
      of: find.byType(NotificationBellButton),
      matching: find.byType(Stack),
    );
    expect(stackFinder, findsOneWidget);
    final stack = tester.widget<Stack>(stackFinder);
    expect(stack.clipBehavior, Clip.hardEdge);
    expect(tester.getSize(stackFinder), const Size(24, 24));

    final badgePositionFinder = find.descendant(
      of: stackFinder,
      matching: find.byWidgetPredicate(
        (widget) => widget is Positioned && widget.right == 6 && widget.top == 3,
      ),
    );
    expect(badgePositionFinder, findsOneWidget);

    final badgeFinder = find.descendant(
      of: badgePositionFinder,
      matching: find.byType(Container),
    );
    expect(badgeFinder, findsOneWidget);
    final iconRect = tester.getRect(stackFinder);
    final badgeRect = tester.getRect(badgeFinder);
    expect(iconRect.contains(badgeRect.topLeft), isTrue);
    expect(iconRect.contains(badgeRect.bottomRight), isTrue);
  });

  testWidgets('custom project groups retain a Material fallback icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ProjectTypeIcon(
            groupName: 'University Assignment',
            fallbackIcon: Icons.folder_rounded,
            fallbackColor: AppColors.primary,
          ),
        ),
      ),
    );

    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.folder_rounded), findsOneWidget);
  });
}

void _noop(int _) {}

void _noopVoid() {}
