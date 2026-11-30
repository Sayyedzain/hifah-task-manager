import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hifah_task_manager/widgets/home_summary_card.dart';

void main() {
  testWidgets('more button is hit-testable and opens project details', (tester) async {
    var opened = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 350,
              child: HomeSummaryCard(
                onViewTasks: () {},
                onMore: () => opened = true,
                progress: .85,
              ),
            ),
          ),
        ),
      ),
    );

    final moreButton = find.byTooltip('More project details');
    expect(moreButton, findsOneWidget);

    await tester.tap(moreButton);
    await tester.pump();

    expect(opened, isTrue);
  });
}
