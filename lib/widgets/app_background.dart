import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';

class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.mint, Colors.white, AppColors.paleYellow, AppColors.paleBlue],
          ),
        ),
        child: child,
      );
}
