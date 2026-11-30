import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hifah_task_manager/widgets/responsive_details_dialog.dart';

void main() {
  testWidgets('details dialog stays within tablet dimensions', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showResponsiveDetailsDialog<void>(
                  context: context,
                  maxWidth: 760,
                  maxHeight: 820,
                  builder: (_) => const ColoredBox(
                    key: Key('responsive-dialog-content'),
                    color: Colors.white,
                  ),
                ),
                child: const Text('Open details'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open details'));
    await tester.pumpAndSettle();

    final contentSize = tester.getSize(find.byKey(const Key('responsive-dialog-content')));
    expect(contentSize.width, lessThanOrEqualTo(760));
    expect(contentSize.height, lessThanOrEqualTo(704));
    expect(contentSize.width, greaterThan(500));
  });
}
