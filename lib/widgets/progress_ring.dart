import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';

/// Animated progress ring shared by the dashboard and task groups.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 54,
    this.stroke = 4,
    this.color = AppColors.primary,
    this.labelColor,
    this.duration = const Duration(milliseconds: 650),
  });

  final double progress;
  final double size;
  final double stroke;
  final Color color;
  final Color? labelColor;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final target = progress.clamp(0.0, 1.0).toDouble();
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: target),
        duration: duration,
        curve: Curves.easeOutCubic,
        builder: (context, animatedProgress, child) => SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  value: animatedProgress,
                  strokeWidth: stroke,
                  backgroundColor: color.withValues(alpha: .15),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              Text(
                '${(animatedProgress * 100).round()}%',
                style: TextStyle(
                  fontSize: size < 60 ? 11 : 15,
                  fontWeight: FontWeight.w600,
                  color: labelColor ?? AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
