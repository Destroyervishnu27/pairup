import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_app/app/strings.dart';
import 'package:pairup_app/features/profile/application/edit_profile_controller.dart';
import 'package:pairup_app/features/profile/application/photo_picker.dart';
import 'package:pairup_app/features/profile/application/profile_completion.dart';
import 'package:pairup_app/features/profile/presentation/edit_profile_screen.dart';
import 'package:pairup_app/features/profile/presentation/my_profile_screen.dart';
import 'package:pairup_app/features/settings/application/account_controller.dart';
import 'package:pairup_app/features/settings/presentation/account_settings_screen.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../fakes.dart';

class FakeAccountRepository implements AccountRepository {
  bool fail = false;
  int deletions = 0;

  @override
  Future<void> deleteMyAccount() async {
    if (fail) throw Exception('network');
    deletions++;
  }
}

void main() {
  late FakeFirebaseFirestore db;
  late FakeStorageRepository storage;
  late FakePhotoPicker picker;
  late FakeAuthRepository auth;
  late FakeAccountRepository account;

  const me = AppUser(
    id: 'me',
    name: 'Vishnu',
    age: 27,
    bio: 'Building things.',
    job: 'Developer',
    city: 'Jaipur',
    photos: ['a.jpg', 'b.jpg', 'c.jpg'],
    interests: ['Coding', 'Cricket', 'Travel', 'Food'],
    profileComplete: true,
  );

  setUp(() async {
    db = FakeFirebaseFirestore();
    storage = FakeStorageRepository();
    picker = FakePhotoPicker();
    auth = FakeAuthRepository();
    account = FakeAccountRepository();
    await db.doc('users/me').set(me.toFirestore());
  });

  List<Override> overrides({AppUser profile = me, PrivateProfile? private}) => [
    firestoreProvider.overrideWithValue(db),
    currentUidProvider.overrideWithValue('me'),
    currentUserProfileProvider.overrideWithValue(AsyncData(profile)),
    currentPrivateProfileProvider.overrideWithValue(AsyncData(private ?? const PrivateProfile())),
    storageRepositoryProvider.overrideWithValue(storage),
    photoPickerProvider.overrideWithValue(picker),
    authRepositoryProvider.overrideWithValue(auth),
    accountRepositoryProvider.overrideWithValue(account),
  ];

  ProviderContainer container() {
    final container = ProviderContainer(overrides: overrides());
    addTearDown(container.dispose);
    // Keeps the auto-dispose controller alive for the length of the test.
    container.listen(editProfileControllerProvider, (_, _) {});
    return container;
  }

  Widget wrap(Widget screen, {AppUser profile = me, PrivateProfile? private}) {
    return ProviderScope(
      overrides: overrides(profile: profile, private: private),
      child: MaterialApp(theme: PairUpTheme.light(), home: screen),
    );
  }

  group('profileCompletion', () {
    test('a bare profile scores nothing and a full one scores 100', () {
      expect(profileCompletion(const AppUser(id: 'x')), 0);
      expect(
        profileCompletion(
          me.copyWith(photos: const ['1', '2', '3', '4'], isVerified: true),
        ),
        100,
      );
    });

    test('each part adds its share', () {
      const base = AppUser(id: 'x', photos: ['1', '2'], interests: ['a', 'b', 'c']);
      expect(profileCompletion(base), 45);
      expect(profileCompletion(base.copyWith(bio: 'Hi')), 65);
      expect(profileCompletion(base.copyWith(bio: 'Hi', job: 'Dev', city: 'Jaipur')), 85);
    });
  });

  group('EditProfileController', () {
    test('starts from the saved profile', () {
      final state = container().read(editProfileControllerProvider);
      expect(state.photos, me.photos);
      expect(state.bio, me.bio);
      expect(state.job, 'Developer');
      expect(state.interests, me.interests.toSet());
    });

    test('saves the edited fields and deletes removed photos afterwards', () async {
      final c = container();
      final controller = c.read(editProfileControllerProvider.notifier)
        ..setBio('New bio')
        ..setJob('Engineer')
        ..setCity('Delhi')
        ..toggleInterest('Food')
        ..removePhoto(2)
        ..movePhoto(1, 0);

      expect(storage.deleted, isEmpty, reason: 'nothing is deleted before the save');
      expect(await controller.save(), isTrue);

      final saved = AppUser.fromDoc(await db.doc('users/me').get());
      expect(saved.bio, 'New bio');
      expect(saved.job, 'Engineer');
      expect(saved.city, 'Delhi');
      expect(saved.photos, ['b.jpg', 'a.jpg']);
      expect(saved.interests, ['Coding', 'Cricket', 'Travel']);
      expect(storage.deleted, ['c.jpg']);
    });

    test('never drops below two photos or three interests', () {
      final c = container();
      final controller = c.read(editProfileControllerProvider.notifier)
        ..removePhoto(0)
        ..removePhoto(0);
      expect(c.read(editProfileControllerProvider).photos, hasLength(2));

      controller
        ..toggleInterest('Food')
        ..toggleInterest('Travel');
      expect(c.read(editProfileControllerProvider).canSave, isFalse);
    });

    test('interests stop at five', () {
      final c = container();
      c.read(editProfileControllerProvider.notifier)
        ..toggleInterest('Music')
        ..toggleInterest('Yoga');
      expect(c.read(editProfileControllerProvider).interests, hasLength(5));
    });

    test('abandoning the edit removes photos uploaded for it', () async {
      final c = container();
      final controller = c.read(editProfileControllerProvider.notifier);
      await controller.addPhoto();
      final uploaded = c.read(editProfileControllerProvider).photos.last;

      await controller.discard();

      expect(storage.deleted, [uploaded]);
      expect(AppUser.fromDoc(await db.doc('users/me').get()).photos, me.photos);
    });

    test('a failed upload reports the reason', () async {
      final c = container();
      storage.nextFailure = PhotoUploadFailureReason.uploadFailed;
      await c.read(editProfileControllerProvider.notifier).addPhoto();

      final state = c.read(editProfileControllerProvider);
      expect(state.error, EditProfileError.photoUploadFailed);
      expect(state.photos, me.photos);
    });
  });

  group('AccountController', () {
    test('mutes notifications and pauses the account', () async {
      final c = ProviderContainer(overrides: overrides());
      addTearDown(c.dispose);
      final controller = c.read(accountControllerProvider.notifier);

      await controller.setNotificationsEnabled(false);
      await controller.setPaused(true);

      expect((await db.doc('users/me/private/data').get()).data()!['notificationsMuted'], isTrue);
      expect((await db.doc('users/me').get()).data()!['isActive'], isFalse);
    });

    test('deleting the account calls the Function and signs out', () async {
      final c = ProviderContainer(overrides: overrides());
      addTearDown(c.dispose);

      expect(await c.read(accountControllerProvider.notifier).deleteAccount(), isTrue);
      expect(account.deletions, 1);
      expect(auth.signOuts, 1);
      expect(c.read(accountControllerProvider), isFalse);
    });

    test('a failed deletion keeps the user signed in', () async {
      account.fail = true;
      final c = ProviderContainer(overrides: overrides());
      addTearDown(c.dispose);

      expect(await c.read(accountControllerProvider.notifier).deleteAccount(), isFalse);
      expect(auth.signOuts, 0);
    });
  });

  group('screens', () {
    // A tall phone-shaped window, so the whole scrolling page is laid out.
    setUp(() {
      final view = TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher.views.first;
      view.physicalSize = const Size(390, 1800);
      view.devicePixelRatio = 1;
      addTearDown(view.reset);
    });

    testWidgets('My profile shows the completion, details and interests', (tester) async {
      await tester.pumpWidget(wrap(const MyProfileScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Vishnu, 27'), findsOneWidget);
      expect(find.text('Developer · Jaipur'), findsOneWidget);
      expect(find.text(Strings.percentComplete(profileCompletion(me))), findsOneWidget);
      expect(find.text('Cricket'), findsOneWidget);
      expect(find.text('+1'), findsOneWidget, reason: 'the third photo is behind the last tile');
      expect(find.text(Strings.editProfile), findsOneWidget);
    });

    testWidgets('My profile says when the account is paused', (tester) async {
      await tester.pumpWidget(wrap(const MyProfileScreen(), profile: me.copyWith(isActive: false)));
      await tester.pumpAndSettle();

      expect(find.text(Strings.accountPaused), findsOneWidget);
    });

    testWidgets('Edit profile saves a changed bio', (tester) async {
      await tester.pumpWidget(wrap(const EditProfileScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Building things.'), 'Shipping PairUp.');
      await tester.tap(find.text(Strings.save));
      await tester.pumpAndSettle();

      expect((await db.doc('users/me').get()).data()!['bio'], 'Shipping PairUp.');
    });

    testWidgets('settings reflect the saved switches', (tester) async {
      await tester.pumpWidget(
        wrap(
          const AccountSettingsScreen(),
          profile: me.copyWith(isActive: false),
          private: const PrivateProfile(notificationsMuted: true),
        ),
      );
      await tester.pumpAndSettle();

      final notifications = tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, Strings.notifications),
      );
      final pause = tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, Strings.pauseAccount),
      );
      expect(notifications.value, isFalse);
      expect(pause.value, isTrue);
    });

    testWidgets('delete account asks first and does nothing on cancel', (tester) async {
      await tester.pumpWidget(wrap(const AccountSettingsScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text(Strings.deleteAccount));
      await tester.pumpAndSettle();
      expect(find.text(Strings.deleteAccountTitle), findsOneWidget);
      await tester.tap(find.text(Strings.cancel));
      await tester.pumpAndSettle();
      expect(account.deletions, 0);

      await tester.tap(find.text(Strings.deleteAccount));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.deleteAccountConfirm));
      await tester.pumpAndSettle();
      expect(account.deletions, 1);
      expect(auth.signOuts, 1);
    });

    testWidgets('log out signs the user out', (tester) async {
      await tester.pumpWidget(wrap(const AccountSettingsScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text(Strings.logOut));
      await tester.pumpAndSettle();
      expect(auth.signOuts, 1);
    });
  });
}
