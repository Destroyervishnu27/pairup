/// User-facing strings for the PairUp app.
abstract final class Strings {
  static const appName = 'PairUp';
  static const tagline = 'Find your pair. Level up love.';
  static const tryAgain = 'Try again';
  static const genericError = 'Something went wrong. Please try again.';

  // Version gate
  static const updateRequiredTitle = 'Time to update';
  static const updateRequiredMessage =
      'This version of PairUp is no longer supported. Update the app from the store to keep going.';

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

  // Onboarding
  static const next = 'Next';
  static const back = 'Back';
  static String stepOf(int step, int total) => 'Step $step of $total';
  static const nameDobTitle = 'Let\'s start with the basics';
  static const nameDobSubtitle = 'Your name and age are shown on your profile.';
  static const nameLabel = 'First name';
  static const nameHint = 'Your first name';
  static const dobLabel = 'Date of birth';
  static const dobHint = 'Select your date of birth';
  static const dobPickerHelp = 'Your date of birth';
  static const dobPrivacy = 'Only your age is shown. Your date of birth stays private.';
  static const underageMessage = 'You must be 18 or older to use PairUp.';
  static String ageLine(int age) => 'You are $age';
  static const genderTitle = 'Who are you, and who would you like to meet?';
  static const genderLabel = 'I am';
  static const interestedInLabel = 'Show me';
  static const genderMan = 'Man';
  static const genderWoman = 'Woman';
  static const genderOther = 'Non-binary';
  static const showMen = 'Men';
  static const showWomen = 'Women';
  static const showOther = 'Non-binary people';
  static const photosTitle = 'Add your photos';
  static const photosSubtitle =
      'Add at least 2 photos, up to 6. Hold and drag a photo to reorder; the first one is your main photo.';
  static const mainPhoto = 'Main';
  static const cropPhotoTitle = 'Crop photo';
  static const removePhoto = 'Remove photo';
  static const aboutTitle = 'Tell people about you';
  static const bioLabel = 'Bio';
  static const bioHint = 'A few lines about you (optional)';
  static const interestsLabel = 'Interests';
  static String interestsCount(int count, int min, int max) => 'Pick $min to $max · $count selected';
  static const errorPhotoUpload = 'That photo could not be uploaded. Please try again.';
  static const errorPhotoTooLarge = 'That photo is too large. Choose one under 5 MB.';
  static const errorSaveProfile = 'Your profile could not be saved. Please try again.';

  // Location permission
  static const locationHeadline = 'Find people near you';
  static const locationBody =
      'PairUp uses your location to show people nearby. Others only ever see a rounded distance, never where you are.';
  static const allowLocation = 'Allow location';
  static const openSettings = 'Open settings';
  static const locationDenied = 'PairUp needs your location to show people nearby.';
  static const locationDeniedForever =
      'Location is blocked for PairUp. Turn it on in your phone\'s settings, then come back.';
  static const locationServiceOff =
      'Location is turned off on your phone. Turn it on, then come back.';
  static const locationUnavailable = 'We could not get your location. Please try again.';

  // Discover
  static const discoverLoading = 'Finding people near you';
  static const discoverError = 'We could not load people nearby.';
  static const discoverEmptyTitle = 'Out of people nearby';
  static const discoverEmptyMessage = 'Try widening your distance or age range.';
  static const discoverEmptyAction = 'Open filters';
  static const discoverCheckAgain = 'Check again';
  static const pass = 'Pass';
  static const like = 'Like';
  static const superLike = 'Super like';
  static const likeLimitReached =
      'You\'ve reached today\'s like limit. Come back tomorrow for more.';
  static String kmAway(int km) => '$km km away';
  static String km(int km) => '$km km';

  // Profile detail
  static const profileLoadError = 'We could not load this profile.';
  static const profileUnavailable = 'This profile is no longer available';
  static const aboutSection = 'About';

  // Safety: report, block, unmatch
  static const cancel = 'Cancel';
  static const more = 'More';
  static const report = 'Report';
  static const block = 'Block';
  static const unmatch = 'Unmatch';
  static const reportTitle = 'Report this person';
  static const reportSubtitle = 'Your report is private. They won\'t know who sent it.';
  static const reportDetailsHint = 'Tell us what happened (optional)';
  static const sendReport = 'Send report';
  static const reportSent = 'Thanks. Our team will review your report.';
  static const reasonFakeProfile = 'Fake profile';
  static const reasonHarassment = 'Harassment';
  static const reasonSpam = 'Spam';
  static const reasonExplicitPhoto = 'Explicit photo';
  static const reasonUnderage = 'Under 18';
  static const reasonOther = 'Something else';
  static String blockTitle(String name) => 'Block $name?';
  static const blockMessage =
      'You won\'t see each other anywhere in PairUp, and any match between you will end.';
  static String blockedDone(String name) => '$name has been blocked.';
  static String unmatchTitle(String name) => 'Unmatch $name?';
  static const unmatchMessage = 'Your conversation will disappear for both of you.';

  // Discovery settings
  static const maxDistance = 'Maximum distance';
  static const ageRange = 'Age range';
  static String ageRangeValue(int min, int max) => '$min – $max';
  static const settingsSaveError = 'Your settings could not be saved. Please try again.';

  // It's a Match
  static const matchTitle = 'It\'s a Match!';
  static String matchSubtitle(String name) => 'You and $name liked each other';
  static const matchSubtitleGeneric = 'You liked each other';
  static const sendMessage = 'Send a message';
  static const keepSwiping = 'Keep swiping';

  // Matches list
  static const matchesTitle = 'Matches';
  static const newMatches = 'New matches';
  static const messages = 'Messages';
  static const noConversations = 'Say hi to a new match to start a conversation.';
  static const matchesError = 'We could not load your matches.';
  static const matchesEmptyTitle = 'No matches yet';
  static const matchesEmptyMessage = 'Keep swiping. When someone likes you back, they\'ll show up here.';
  static const matchesEmptyAction = 'Go to Discover';
  static const today = 'Today';
  static const yesterday = 'Yesterday';

  // Chat
  static const messageHint = 'Type a message…';
  static const send = 'Send';
  static const seen = 'Seen';
  static const online = 'Online';
  static String isTyping(String name) => '$name is typing…';
  static String matchedOn(String day) => 'Matched $day';
  static const viewProfile = 'View profile';
  static const chatError = 'We could not load this conversation.';
  static const messageNotSent = 'Your message could not be sent. Please try again.';
  static const conversationEnded = 'This conversation has ended.';
  static const messageDeleted = 'This message was deleted';
  static const deleteForMe = 'Delete for me';
  static const deleteForEveryone = 'Delete for everyone';
  static const deleteForEveryoneTitle = 'Delete for everyone?';
  static const deleteForEveryoneMessage = 'This message will be removed for both of you.';
  static const delete = 'Delete';
  static const deleteChat = 'Delete chat';
  static const deleteChatTitle = 'Delete this chat?';
  static String deleteChatMessage(String name) =>
      'The conversation is removed for you only. $name still sees it, and a new message brings the chat back.';
  static const chatDeleted = 'Chat deleted.';
  static const deleteFailed = 'That could not be deleted. Please try again.';

  // My profile and Edit profile
  static const profileTitle = 'Profile';
  static String percentComplete(int percent) => '$percent% complete';
  static const editProfile = 'Edit profile';
  static const addPhoto = 'Add photo';
  static const accountPaused = 'Account paused';
  static const photosSection = 'Photos';
  static const photosReorderHint = 'Hold and drag a photo to reorder. The first one is your main photo.';
  static const minPhotosNotice = 'Your profile needs at least 2 photos.';
  static const jobLabel = 'Job';
  static const jobHint = 'What do you do?';
  static const cityLabel = 'City';
  static const cityHint = 'Where do you live?';
  static const save = 'Save';

  // Push notifications
  static const notificationChannelName = 'Matches and messages';
  static const notificationChannelDescription = 'New matches, messages and super likes';

  // Account settings
  static const notifications = 'Notifications';
  static const notificationsHint = 'New matches and messages';
  static const pauseAccount = 'Pause my account';
  static const pauseAccountHint = 'Hide me from Discover. Your matches and chats stay.';
  static const policyComingSoon = 'Available soon';
  static const deleteAccount = 'Delete account';
  static const deleteAccountHint = 'Permanently removes your profile, matches and messages';
  static const deleteAccountTitle = 'Delete your account?';
  static const deleteAccountMessage =
      'This permanently deletes your profile, photos, matches and messages. It cannot be undone.';
  static const deleteAccountConfirm = 'Delete';
  static const deleteAccountError = 'Your account could not be deleted. Please try again.';
  static const discoverySettingsTitle = 'Discovery settings';
  static const accountSettingsTitle = 'Settings';
  static const logOut = 'Log out';
}
