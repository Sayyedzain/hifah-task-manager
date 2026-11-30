import 'package:material_ui/material_ui.dart';

/// Reusable back control using the supplied arrow PNG.
/// The source PNG points right, so it is flipped to point left and tinted black.
/// The image has no colored circular background; the larger transparent
/// touch target remains comfortable on mobile screens.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, required this.onPressed, this.tooltip = 'Go back'});

  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: tooltip,
        child: Tooltip(
          message: tooltip,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: Transform.flip(
                    flipX: true,
                    child: ColorFiltered(
                      colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
                      child: Image.asset(
                        'assets/images/arrow_button.png',
                        width: 23,
                        height: 23,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
