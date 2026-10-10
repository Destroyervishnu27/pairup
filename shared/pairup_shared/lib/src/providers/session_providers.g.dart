// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in Firebase user, or null when signed out.

@ProviderFor(authState)
final authStateProvider = AuthStateProvider._();

/// The signed-in Firebase user, or null when signed out.

final class AuthStateProvider
    extends $FunctionalProvider<AsyncValue<User?>, User?, Stream<User?>>
    with $FutureModifier<User?>, $StreamProvider<User?> {
  /// The signed-in Firebase user, or null when signed out.
  AuthStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authStateHash();

  @$internal
  @override
  $StreamProviderElement<User?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<User?> create(Ref ref) {
    return authState(ref);
  }
}

String _$authStateHash() => r'b95c14ac596ef569669af5c98963017db58dcd9e';

/// Uid of the signed-in user, or null when signed out or still loading.

@ProviderFor(currentUid)
final currentUidProvider = CurrentUidProvider._();

/// Uid of the signed-in user, or null when signed out or still loading.

final class CurrentUidProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// Uid of the signed-in user, or null when signed out or still loading.
  CurrentUidProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUidProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUidHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return currentUid(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$currentUidHash() => r'273859ab432628b4565d554a7b7a1acc27fa90bf';

/// Public profile of the signed-in user; null before onboarding has created it.

@ProviderFor(currentUserProfile)
final currentUserProfileProvider = CurrentUserProfileProvider._();

/// Public profile of the signed-in user; null before onboarding has created it.

final class CurrentUserProfileProvider
    extends
        $FunctionalProvider<AsyncValue<AppUser?>, AppUser?, Stream<AppUser?>>
    with $FutureModifier<AppUser?>, $StreamProvider<AppUser?> {
  /// Public profile of the signed-in user; null before onboarding has created it.
  CurrentUserProfileProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserProfileProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserProfileHash();

  @$internal
  @override
  $StreamProviderElement<AppUser?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<AppUser?> create(Ref ref) {
    return currentUserProfile(ref);
  }
}

String _$currentUserProfileHash() =>
    r'04e92f935738299c605e7ff985bd788980e8e8e8';

/// Admin role of the signed-in user, read from the id token; null for normal users.

@ProviderFor(adminRole)
final adminRoleProvider = AdminRoleProvider._();

/// Admin role of the signed-in user, read from the id token; null for normal users.

final class AdminRoleProvider
    extends
        $FunctionalProvider<
          AsyncValue<AdminRole?>,
          AdminRole?,
          FutureOr<AdminRole?>
        >
    with $FutureModifier<AdminRole?>, $FutureProvider<AdminRole?> {
  /// Admin role of the signed-in user, read from the id token; null for normal users.
  AdminRoleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminRoleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminRoleHash();

  @$internal
  @override
  $FutureProviderElement<AdminRole?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<AdminRole?> create(Ref ref) {
    return adminRole(ref);
  }
}

String _$adminRoleHash() => r'd1914f457785a4e5bd258707c3e8761a87a8a5b0';

/// Public profile of any user, for cards, match lists and chat headers.

@ProviderFor(userProfile)
final userProfileProvider = UserProfileFamily._();

/// Public profile of any user, for cards, match lists and chat headers.

final class UserProfileProvider
    extends
        $FunctionalProvider<AsyncValue<AppUser?>, AppUser?, Stream<AppUser?>>
    with $FutureModifier<AppUser?>, $StreamProvider<AppUser?> {
  /// Public profile of any user, for cards, match lists and chat headers.
  UserProfileProvider._({
    required UserProfileFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'userProfileProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$userProfileHash();

  @override
  String toString() {
    return r'userProfileProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<AppUser?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<AppUser?> create(Ref ref) {
    final argument = this.argument as String;
    return userProfile(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is UserProfileProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$userProfileHash() => r'6c2003a22d489dbe2c6b6127ca2705f40d2c5fe3';

/// Public profile of any user, for cards, match lists and chat headers.

final class UserProfileFamily extends $Family
    with $FunctionalFamilyOverride<Stream<AppUser?>, String> {
  UserProfileFamily._()
    : super(
        retry: null,
        name: r'userProfileProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Public profile of any user, for cards, match lists and chat headers.

  UserProfileProvider call(String uid) =>
      UserProfileProvider._(argument: uid, from: this);

  @override
  String toString() => r'userProfileProvider';
}

/// Private data of the signed-in user (like counter, FCM tokens); null when signed out.

@ProviderFor(currentPrivateProfile)
final currentPrivateProfileProvider = CurrentPrivateProfileProvider._();

/// Private data of the signed-in user (like counter, FCM tokens); null when signed out.

final class CurrentPrivateProfileProvider
    extends
        $FunctionalProvider<
          AsyncValue<PrivateProfile?>,
          PrivateProfile?,
          Stream<PrivateProfile?>
        >
    with $FutureModifier<PrivateProfile?>, $StreamProvider<PrivateProfile?> {
  /// Private data of the signed-in user (like counter, FCM tokens); null when signed out.
  CurrentPrivateProfileProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentPrivateProfileProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentPrivateProfileHash();

  @$internal
  @override
  $StreamProviderElement<PrivateProfile?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<PrivateProfile?> create(Ref ref) {
    return currentPrivateProfile(ref);
  }
}

String _$currentPrivateProfileHash() =>
    r'0defaecc4beb53407458ff0c20339c5e4c0864e1';

/// App-wide settings: daily like limit, minimum age, minimum app version.

@ProviderFor(appSettings)
final appSettingsProvider = AppSettingsProvider._();

/// App-wide settings: daily like limit, minimum age, minimum app version.

final class AppSettingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<AdminSettings>,
          AdminSettings,
          Stream<AdminSettings>
        >
    with $FutureModifier<AdminSettings>, $StreamProvider<AdminSettings> {
  /// App-wide settings: daily like limit, minimum age, minimum app version.
  AppSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appSettingsHash();

  @$internal
  @override
  $StreamProviderElement<AdminSettings> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<AdminSettings> create(Ref ref) {
    return appSettings(ref);
  }
}

String _$appSettingsHash() => r'063c538336251f807623726b2db688d09862ba87';

/// Drives the admin apps' routing. An account without an admin role is never
/// `ready`: `AuthRepository.signInAdmin` signs it out again.

@ProviderFor(adminSession)
final adminSessionProvider = AdminSessionProvider._();

/// Drives the admin apps' routing. An account without an admin role is never
/// `ready`: `AuthRepository.signInAdmin` signs it out again.

final class AdminSessionProvider
    extends
        $FunctionalProvider<
          AdminSessionStatus,
          AdminSessionStatus,
          AdminSessionStatus
        >
    with $Provider<AdminSessionStatus> {
  /// Drives the admin apps' routing. An account without an admin role is never
  /// `ready`: `AuthRepository.signInAdmin` signs it out again.
  AdminSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminSessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminSessionHash();

  @$internal
  @override
  $ProviderElement<AdminSessionStatus> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AdminSessionStatus create(Ref ref) {
    return adminSession(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AdminSessionStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AdminSessionStatus>(value),
    );
  }
}

String _$adminSessionHash() => r'f57c2432101f0915d93e05e47b4d78c8c5be1d90';
