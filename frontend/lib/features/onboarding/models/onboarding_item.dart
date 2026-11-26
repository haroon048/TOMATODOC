class OnboardingItem {
  final String imagePath;
  final String title;
  final String description;
  final String? badgeLabel;

  const OnboardingItem({
    required this.imagePath,
    required this.title,
    required this.description,
    this.badgeLabel,
  });
}
