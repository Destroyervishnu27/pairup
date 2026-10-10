import 'package:cloud_functions/cloud_functions.dart';

/// Account-level actions that run in Cloud Functions.
class AccountRepository {
  AccountRepository(this._functions);

  final FirebaseFunctions _functions;

  /// Permanently deletes the signed-in user's account: the Auth user, their
  /// Firestore documents and their photos. The user is signed out as a result.
  Future<void> deleteMyAccount() =>
      _functions.httpsCallable('deleteAccount').call<Object?>(const <String, Object?>{});
}
