import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import 'progress_ring.dart';

class HomeSummaryCard extends StatelessWidget {
  const HomeSummaryCard({
    super.key,
    required this.onViewTasks,
    required this.onMore,
    required this.progress,
  });

  final VoidCallback onViewTasks;
  final VoidCallback onMore;
  final double progress;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          // Keep enough room for the message on narrow phones while retaining
          // the original centered-right position of the progress indicator.
          final compact = constraints.maxWidth < 370;
          final progressAreaWidth = compact ? 124.0 : 150.0;
          final ringLeft = compact ? 0.0 : 3.0;

          return Container(
            padding: const EdgeInsets.all(23),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: .18),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Your today’s task\nalmost done!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextButton(
                        onPressed: onViewTasks,
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFFF1EAFE),
                          foregroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 19,
                            vertical: 11,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: const Text(
                          'View Task',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: progressAreaWidth,
                  height: 100,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: ringLeft,
                        top: 9,
                        child: ProgressRing(
                          progress: progress,
                          size: 82,
                          stroke: 7,
                          color: Colors.white,
                          labelColor: Colors.white,
                        ),
                      ),
                      // Keep the complete tap target inside the Stack bounds.
                      // Overflowing Positioned controls can paint outside their
                      // parent, but taps in that overflow area are not reliably
                      // hit-tested and may fall through to widgets underneath.
                      Positioned(
                        top: 0,
                        right: 0,
                        child: SizedBox(
                          width: 40,
                          height: 40,
                          child: Material(
                            color: Colors.transparent,
                            shape: const CircleBorder(),
                            child: IconButton(
                              onPressed: onMore,
                              tooltip: 'More project details',
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.standard,
                              constraints: const BoxConstraints.tightFor(
                                width: 40,
                                height: 40,
                              ),
                              splashRadius: 20,
                              icon: const Icon(
                                Icons.more_horiz_rounded,
                                color: Colors.white,
                                size: 25,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
}
