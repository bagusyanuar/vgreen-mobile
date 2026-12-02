import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';

/// Brand emblem with pulsing EV aura, title, and tagline for the splash screen.
class SplashBrandSection extends StatelessWidget {
  const SplashBrandSection({
    required this.fadeAnimation,
    required this.scaleAnimation,
    required this.pulseAnimation,
    super.key,
  });

  final Animation<double> fadeAnimation;
  final Animation<double> scaleAnimation;
  final Animation<double> pulseAnimation;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return FadeTransition(
      opacity: fadeAnimation,
      child: ScaleTransition(
        scale: scaleAnimation,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 148,
              height: 148,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  _PulseRing(
                    animation: pulseAnimation,
                    maxScale: 1.5,
                    color: colorScheme.primary,
                    maxOpacity: 0.22,
                  ),
                  _PulseRing(
                    animation: CurvedAnimation(
                      parent: pulseAnimation,
                      curve: const Interval(0.25, 1.0, curve: Curves.easeOut),
                    ),
                    maxScale: 1.32,
                    color: colorScheme.primary,
                    maxOpacity: 0.16,
                  ),
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(
                        BentoTokens.cardRadius + 4,
                      ),
                      border: Border.all(
                        color: colorScheme.primary.withValues(alpha: 0.25),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      Icons.ev_station_rounded,
                      size: 48,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'vgreen',
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'EV Charging Survey',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulseRing extends StatelessWidget {
  const _PulseRing({
    required this.animation,
    required this.maxScale,
    required this.color,
    required this.maxOpacity,
  });

  final Animation<double> animation;
  final double maxScale;
  final Color color;
  final double maxOpacity;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        final scale = 1.0 + (maxScale - 1.0) * t;
        final opacity = (1.0 - t) * maxOpacity;

        return Transform.scale(
          scale: scale,
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(BentoTokens.cardRadius + 4),
              border: Border.all(
                color: color.withValues(alpha: opacity),
                width: 2,
              ),
              color: color.withValues(alpha: opacity * 0.45),
            ),
          ),
        );
      },
    );
  }
}
