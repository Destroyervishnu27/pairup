/// Product rules of the PairUp app that are not user-facing strings.
abstract final class AppRules {
  /// Minimum age to use PairUp; enforced at signup.
  static const minAge = 18;

  static const minNameLength = 2;
  static const maxNameLength = 30;

  static const minPhotos = 2;
  static const maxPhotos = 6;

  static const maxBioLength = 500;

  static const minInterests = 3;
  static const maxInterests = 5;

  /// Discovery settings limits.
  static const minDistanceKm = 2;
  static const maxDistanceKm = 100;
  static const maxDiscoveryAge = 60;
}

/// Interests a user can pick from during onboarding and in Edit profile.
const interestOptions = <String>[
  'Coffee',
  'Travel',
  'Music',
  'Movies',
  'Cricket',
  'Food',
  'Coding',
  'Fitness',
  'Yoga',
  'Reading',
  'Photography',
  'Art',
  'Dancing',
  'Gaming',
  'Cooking',
  'Hiking',
  'Pets',
  'Fashion',
  'Football',
  'Startups',
  'Poetry',
  'Stand-up',
  'Road trips',
  'Street food',
];
