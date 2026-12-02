/// Represents a single slide in the onboarding carousel.
class OnboardingSlide {
  const OnboardingSlide({
    required this.id,
    required this.badge,
    required this.title,
    required this.description,
    required this.metricLabel,
    required this.metricValue,
  });

  final String id;
  final String badge;
  final String title;
  final String description;
  final String metricLabel;
  final String metricValue;
}
