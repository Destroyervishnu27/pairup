/// User-facing strings for the PairUp app.
abstract final class Strings {
  static const appName = 'PairUp';
  static const tagline = 'Find your pair. Level up love.';
  static const comingSoon = 'This screen is on its way.';
  static const tryAgain = 'Try again';
  static const genericError = 'Something went wrong. Please try again.';

  // Tabs
  static const tabDiscover = 'Discover';
  static const tabMatches = 'Matches';
  static const tabProfile = 'Profile';

  // Login
  static const continueWithPhone = 'Continue with Phone';
  static const continueWithGoogle = 'Continue with Google';
  static const continueWithApple = 'Continue with Apple';
  static const termsPrefix = '18+ only · By continuing you agree to our ';
  static const terms = 'Terms';
  static const termsJoin = ' & ';
  static const privacyPolicy = 'Privacy Policy';
  static const bannedMessage =
      'This account has been banned for breaking our community rules.';

  // Phone
  static const phoneTitle = 'What\'s your number?';
  static const phoneSubtitle = 'We\'ll text you a 6-digit code to verify it.';
  static const phoneCountryCode = '+91';
  static const phoneHint = '98765 43210';
  static const phoneInvalid = 'Enter a valid 10-digit mobile number.';
  static const sendCode = 'Send code';

  // OTP
  static const otpTitle = 'Enter the code';
  static String otpSubtitle(String phone) => 'Sent to $phone';
  static const verify = 'Verify';
  static const resendCode = 'Resend code';
  static String resendIn(int seconds) => 'Resend code in ${seconds}s';
  static const codeResent = 'A new code is on its way.';

  // Auth errors
  static const errorInvalidPhone = 'That phone number doesn\'t look right.';
  static const errorInvalidCode = 'That code is incorrect. Check it and try again.';
  static const errorCodeExpired = 'That code has expired. Request a new one.';
  static const errorTooManyRequests = 'Too many attempts. Please wait a while and try again.';
  static const errorNetwork = 'No internet connection. Check your network and try again.';
  static const errorUserDisabled = 'This account has been disabled.';
  static const errorWrongCredentials = 'Those sign-in details are not correct.';

  // Screens built in later tasks
  static const onboardingTitle = 'Set up your profile';
  static const locationTitle = 'Enable location';
  static const discoverTitle = 'Discover';
  static const matchesTitle = 'Matches';
  static const profileTitle = 'Profile';
  static const profileDetailTitle = 'Profile';
  static const matchTitle = 'It\'s a Match!';
  static const chatTitle = 'Chat';
  static const discoverySettingsTitle = 'Discovery settings';
  static const accountSettingsTitle = 'Account settings';
  static const logOut = 'Log out';
}
