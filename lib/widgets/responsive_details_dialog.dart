import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Presents a details surface in a centered, bounded dialog on tablets.
/// Phone layouts should continue using their existing draggable bottom sheet.
Future<T?> showResponsiveDetailsDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double maxWidth = 760,
  double maxHeight = 820,
}) {
  final size = MediaQuery.sizeOf(context);
  final width = math.max(0.0, math.min(size.width - 64, maxWidth));
  final height = math.max(0.0, math.min(size.height - 64, maxHeight));

  return showDialog<T>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
      constraints: BoxConstraints(maxWidth: maxWidth),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: SizedBox(
        width: width,
        height: height,
        child: builder(dialogContext),
      ),
    ),
  );
}
