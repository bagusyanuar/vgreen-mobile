import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/features/onboarding/domain/entities/onboarding_slide.dart';
import 'package:vgreen_mobile/features/onboarding/presentation/widgets/onboarding_visuals.dart';

/// Visual slide card styled with varied Bento compositions for onboarding.
class OnboardingSlideCard extends StatelessWidget {
  const OnboardingSlideCard({required this.slide, super.key});

  final OnboardingSlide slide;

  Widget _visualForSlide(String id) {
    return switch (id) {
      'mapping' => const OnboardingMappingVisual(),
      'lifecycle' => const OnboardingLifecycleVisual(),
      _ => const OnboardingBentoMosaicVisual(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _visualForSlide(slide.id),
          const SizedBox(height: 22),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                slide.badge,
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            slide.title,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            slide.description,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
