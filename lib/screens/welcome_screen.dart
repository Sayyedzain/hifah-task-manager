import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      fit: StackFit.expand,
      children: [
        const WelcomePastelBackground(),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 700;
              return Padding(
                padding: EdgeInsets.fromLTRB(24, compact ? 8 : 14, 24, compact ? 18 : 26),
                child: Column(
                  children: [
                    Expanded(
                      child: WelcomeArtwork(compact: compact),
                    ),
                    SizedBox(height: compact ? 8 : 12),
                    Text(
                      'Task Management &\nTo-Do List',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: compact ? 24 : 27,
                        height: 1.22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    SizedBox(height: compact ? 13 : 19),
                    Text(
                      'This productive tool is designed to help\nyou better manage your task\nproject-wise conveniently!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: compact ? 14 : 15.5,
                        height: 1.4,
                        color: const Color(0xFF777481),
                      ),
                    ),
                    SizedBox(height: compact ? 22 : 38),
                    SizedBox(
                      width: double.infinity,
                      height: 57,
                      child: FilledButton(
                        onPressed: onStart,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 7,
                          shadowColor: AppColors.primary.withValues(alpha: .24),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                'Let’s Start',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Positioned(
                                right: 16,
                                child: Image.asset(
                                  'assets/images/arrow_button.png',
                                  width: 24,
                                  height: 24,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

/// Soft ambient pastel color fields matching the supplied onboarding reference.
class WelcomePastelBackground extends StatelessWidget {
  const WelcomePastelBackground({super.key});

  @override
  Widget build(BuildContext context) => const Stack(
    fit: StackFit.expand,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: [0, .34, .70, 1],
            colors: [
              Color(0xFFF5FFF9),
              Color(0xFFFFFFFF),
              Color(0xFFFFFEF7),
              Color(0xFFF5FBFF),
            ],
          ),
        ),
      ),
      Positioned(
        top: -150,
        left: -145,
        width: 410,
        height: 410,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [Color(0xBFE2F9EB), Color(0x00E2F9EB)],
            ),
          ),
        ),
      ),
      Positioned(
        top: -165,
        right: -170,
        width: 430,
        height: 430,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [Color(0xAFFFF9D9), Color(0x00FFF9D9)],
            ),
          ),
        ),
      ),
      Positioned(
        bottom: -185,
        left: -170,
        width: 440,
        height: 440,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [Color(0xA9E5F6FF), Color(0x00E5F6FF)],
            ),
          ),
        ),
      ),
      Positioned(
        right: -190,
        bottom: 80,
        width: 390,
        height: 390,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [Color(0x66FFF7D9), Color(0x00FFF7D9)],
            ),
          ),
        ),
      ),
    ],
  );
}

/// Decorative Figma PNGs are positioned proportionally so they scale on phones.
class WelcomeArtwork extends StatelessWidget {
  const WelcomeArtwork({super.key, required this.compact});
  final bool compact;

  Widget _asset(String name, {double? width, double? height}) => Image.asset(
    'assets/images/$name.png',
    width: width,
    height: height,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.high,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final w = constraints.maxWidth;
      final h = constraints.maxHeight;
      final figureWidth = (w * .43).clamp(132.0, 184.0).toDouble();
      final figureHeight = figureWidth * (184 / 159);
      final smallScale = compact ? .88 : 1.0;

      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: w * .245,
            top: h * .14,
            child: _asset('stopwatch', width: 40 * smallScale, height: 50 * smallScale),
          ),
          Positioned(
            right: w * .18,
            top: h * .30,
            child: _asset('calendar', width: 37 * smallScale, height: 33 * smallScale),
          ),
          Positioned(
            left: w * .19,
            top: h * .43,
            child: _asset('pie_chart', width: 29 * smallScale, height: 29 * smallScale),
          ),
          Positioned(
            left: w * .16,
            top: h * .73,
            child: _asset('vase_tulips', width: 42 * smallScale, height: 61 * smallScale),
          ),
          Positioned(
            right: w * .14,
            top: h * .55,
            child: _asset('notifications', width: 75 * smallScale, height: 51 * smallScale),
          ),
          Positioned(
            left: (w - figureWidth) / 2 + w * .025,
            top: h * .32,
            child: _asset('person_working', width: figureWidth, height: figureHeight),
          ),
          Positioned(right: w * .30, top: h * .16, child: _asset('dot_blue', width: 9, height: 9)),
          Positioned(right: w * .45, top: h * .21, child: _asset('dot_purple', width: 5, height: 5)),
          Positioned(right: w * .30, bottom: h * .08, child: _asset('dot_yellow', width: 10, height: 10)),
          Positioned(right: w * .21, bottom: h * .14, child: _asset('dot_mint', width: 5, height: 5)),
          Positioned(left: w * .43, bottom: h * .06, child: _asset('dot_pink', width: 9, height: 9)),
          Positioned(left: w * .54, bottom: h * .025, child: _asset('dot_cyan', width: 5, height: 5)),
        ],
      );
    },
  );
}
