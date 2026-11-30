import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hifah_task_manager/widgets/app_back_button.dart';

void main() {
  testWidgets('custom arrow back button invokes its callback', (tester) async {
    var wasPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: AppBackButton(onPressed: () => wasPressed = true),
          ),
        ),
      ),
    );

    expect(find.byTooltip('Go back'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.color, isNull);

    // Tinting is applied by the surrounding ColorFiltered widget, not Image.
    final tint = tester.widget<ColorFiltered>(find.byType(ColorFiltered));
    expect(
      tint.colorFilter,
      const ColorFilter.mode(Colors.black, BlendMode.srcIn),
    );
    final buttonMaterialFinder = find.descendant(
      of: find.byType(AppBackButton),
      matching: find.byType(Material),
    );
    expect(buttonMaterialFinder, findsOneWidget);
    final material = tester.widget<Material>(buttonMaterialFinder);
    expect(material.type, MaterialType.transparency);
    expect(material.color, isNull);

    await tester.tap(find.byTooltip('Go back'));
    await tester.pump();

    expect(wasPressed, isTrue);
    expect(tester.takeException(), isNull);
  });
}
