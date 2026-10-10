import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/strings.dart';

/// User-facing message for a failed sign-in.
String authErrorText(AuthFailureReason reason) => switch (reason) {
  AuthFailureReason.invalidPhoneNumber => Strings.errorInvalidPhone,
  AuthFailureReason.invalidCode => Strings.errorInvalidCode,
  AuthFailureReason.codeExpired => Strings.errorCodeExpired,
  AuthFailureReason.tooManyRequests => Strings.errorTooManyRequests,
  AuthFailureReason.network => Strings.errorNetwork,
  AuthFailureReason.userDisabled => Strings.errorUserDisabled,
  AuthFailureReason.wrongCredentials => Strings.errorWrongCredentials,
  AuthFailureReason.cancelled ||
  AuthFailureReason.notAnAdmin ||
  AuthFailureReason.unknown => Strings.genericError,
};
