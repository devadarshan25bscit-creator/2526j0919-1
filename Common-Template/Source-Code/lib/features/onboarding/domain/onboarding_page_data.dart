/// Identifies which bespoke illustration renders on an onboarding slide.
enum OnboardingIllustrationType { workspace, benefits, understand }

/// Immutable content model for a single Formly onboarding slide.
class OnboardingPageData {
  const OnboardingPageData({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.highlights,
    required this.illustration,
  });

  final String eyebrow;
  final String title;
  final String description;
  final List<String> highlights;
  final OnboardingIllustrationType illustration;
}

/// Curated 3-step onboarding journey for Formly.
const List<OnboardingPageData> formlyOnboardingPages = [
  OnboardingPageData(
    eyebrow: 'Welcome to Formly',
    title: 'Smart forms, cleanly organized',
    description:
        'Formly gives you one calm, structured workspace to create, label, '
        'and manage every form without clutter or guesswork.',
    highlights: ['Clean templates', 'Clear status', 'Built for mobile'],
    illustration: OnboardingIllustrationType.workspace,
  ),
  OnboardingPageData(
    eyebrow: 'Why Formly',
    title: 'Faster reviews, better clarity',
    description:
        'Track active forms, monitor incoming responses, and spot what needs '
        'attention in seconds so your team saves time every day.',
    highlights: ['Live metrics', 'Zero clutter', 'Trustworthy records'],
    illustration: OnboardingIllustrationType.benefits,
  ),
  OnboardingPageData(
    eyebrow: 'How it works',
    title: 'Understand every form at a glance',
    description:
        'Read each form card in one glance—status pills show readiness, '
        'field badges show length, and search filters bring the right form forward.',
    highlights: ['Status badges', 'Field counts', 'Instant search'],
    illustration: OnboardingIllustrationType.understand,
  ),
];
