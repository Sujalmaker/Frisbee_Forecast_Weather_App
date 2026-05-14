import '../models/home_summary.dart';

class HomeViewModel {
  const HomeViewModel();

  HomeSummary get summary => const HomeSummary(
    headline: 'Weather & Score',
    subheadline: 'Wind, rain, and match-readiness at a glance.',
  );
}
