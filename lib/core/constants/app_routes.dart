/// Named routes and section anchor targets for Astromett navigation.
abstract final class AppRoutes {
  static const String home = '/';
  static const String privacyPolicy = '/privacy-policy';
  static const String termsAndConditions = '/terms-and-conditions';
}

/// Sections on the home page that header or external links can scroll to.
enum HomeSectionTarget {
  top,
  waitlistForm,
  howItWorks,
  about,
}
