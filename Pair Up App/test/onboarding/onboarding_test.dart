import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_app/app/constants.dart';
import 'package:pairup_app/app/strings.dart';
import 'package:pairup_app/features/onboarding/application/location_controller.dart';
import 'package:pairup_app/features/onboarding/application/onboarding_controller.dart';
import 'package:pairup_app/features/onboarding/presentation/location_permission_screen.dart';
import 'package:pairup_app/features/onboarding/presentation/onboarding_screen.dart';
import 'package:pairup_app/features/profile/application/photo_picker.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../fakes.dart';

class FakePhotoPicker implements PhotoPicker {
  String? nextPath = '/tmp/photo.jpg';

  @override
  Future<String?> pickAndCrop() async => nextPath;
}

class FakeStorageRepository implements StorageRepository {
  PhotoUploadFailureReason? nextFailure;
  final deleted = <String>[];
  int _count = 0;

  @override
  Future<String> uploadProfilePhoto({required String uid, required String filePath}) async {
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw PhotoUploadFailure(failure);
    return 'https://example.com/$uid/${++_count}.jpg';
  }

  @override
  Future<void> deletePhoto(String downloadUrl) async => deleted.add(downloadUrl);
}

class FakeLocationService implements LocationService {
  LocationFailureReason? failure;
  int appSettingsOpened = 0;
  int locationSettingsOpened = 0;

  @override
  Future<UserLocation> currentLocation() async {
    if (failure != null) throw LocationFailure(failure!);
    return UserLocation.from(latitude: 26.9124, longitude: 75.7873);
  }

  @override
  Future<bool> openAppSettings() async {
    appSettingsOpened++;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    locationSettingsOpened++;
    return true;
  }
}

void main() {
  late FakeFirebaseFirestore db;
  late FakePhotoPicker picker;
  late FakeStorageRepository storage;
  late FakeLocationService location;
  late UserRepository users;

  final adultDob = DateTime(DateTime.now().year - 26, 1, 1);
  final minorDob = DateTime(DateTime.now().year - 17, 1, 1);

  setUp(() {
    db = FakeFirebaseFirestore();
    picker = FakePhotoPicker();
    storage = FakeStorageRepository();
    location = FakeLocationService();
    users = UserRepository(db);
  });

  ProviderContainer container({AppUser? savedProfile}) {
    final container = ProviderContainer(
      overrides: [
        currentUidProvider.overrideWithValue('u1'),
        currentUserProfileProvider.overrideWithValue(AsyncData(savedProfile)),
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        userRepositoryProvider.overrideWithValue(users),
        storageRepositoryProvider.overrideWithValue(storage),
        photoPickerProvider.overrideWithValue(picker),
        locationServiceProvider.overrideWithValue(location),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// Fills every step and stops on the last one, ready to save.
  Future<OnboardingController> fillAllSteps(ProviderContainer c) async {
    final controller = c.read(onboardingControllerProvider.notifier)
      ..setName('Aanya')
      ..setDob(adultDob);
    await controller.next();
    controller
      ..setGender(Gender.woman)
      ..toggleInterestedIn(Gender.man);
    await controller.next();
    await controller.addPhoto();
    await controller.addPhoto();
    await controller.next();
    controller.setBio('Hello');
    for (final interest in interestOptions.take(3)) {
      controller.toggleInterest(interest);
    }
    return controller;
  }

  group('OnboardingController', () {
    test('step 1 needs a name and an adult date of birth', () {
      final c = container();
      final controller = c.read(onboardingControllerProvider.notifier);
      OnboardingState state() => c.read(onboardingControllerProvider);

      expect(state().canContinue, isFalse);
      controller.setName('A');
      controller.setDob(adultDob);
      expect(state().canContinue, isFalse, reason: 'name is too short');

      controller.setName('Aanya');
      expect(state().canContinue, isTrue);
    });

    test('blocks signup for anyone under 18', () async {
      final c = container();
      final controller = c.read(onboardingControllerProvider.notifier)
        ..setName('Aanya')
        ..setDob(minorDob);

      expect(c.read(onboardingControllerProvider).isUnderage, isTrue);
      expect(c.read(onboardingControllerProvider).canContinue, isFalse);
      expect(await controller.next(), isFalse);
      expect(c.read(onboardingControllerProvider).step, OnboardingStep.nameAndDob);
    });

    test('step 2 needs a gender and at least one preference', () async {
      final c = container();
      final controller = c.read(onboardingControllerProvider.notifier)
        ..setName('Aanya')
        ..setDob(adultDob);
      await controller.next();
      expect(c.read(onboardingControllerProvider).step, OnboardingStep.gender);

      controller.setGender(Gender.woman);
      expect(c.read(onboardingControllerProvider).canContinue, isFalse);
      controller.toggleInterestedIn(Gender.man);
      expect(c.read(onboardingControllerProvider).canContinue, isTrue);
      controller.toggleInterestedIn(Gender.man);
      expect(c.read(onboardingControllerProvider).canContinue, isFalse);
    });

    test('step 3 needs two photos and stops at six', () async {
      final c = container();
      final controller = c.read(onboardingControllerProvider.notifier)
        ..setName('Aanya')
        ..setDob(adultDob);
      await controller.next();
      controller
        ..setGender(Gender.woman)
        ..toggleInterestedIn(Gender.man);
      await controller.next();

      await controller.addPhoto();
      expect(c.read(onboardingControllerProvider).canContinue, isFalse);
      await controller.addPhoto();
      expect(c.read(onboardingControllerProvider).canContinue, isTrue);

      for (var i = 0; i < 10; i++) {
        await controller.addPhoto();
      }
      expect(c.read(onboardingControllerProvider).photos, hasLength(AppRules.maxPhotos));
    });

    test('a cancelled pick adds nothing and a failed upload reports an error', () async {
      final c = container();
      final controller = c.read(onboardingControllerProvider.notifier);

      picker.nextPath = null;
      await controller.addPhoto();
      expect(c.read(onboardingControllerProvider).photos, isEmpty);
      expect(c.read(onboardingControllerProvider).error, isNull);

      picker.nextPath = '/tmp/photo.jpg';
      storage.nextFailure = PhotoUploadFailureReason.tooLarge;
      await controller.addPhoto();
      expect(c.read(onboardingControllerProvider).photos, isEmpty);
      expect(c.read(onboardingControllerProvider).error, OnboardingError.photoTooLarge);
      expect(c.read(onboardingControllerProvider).isUploadingPhoto, isFalse);
    });

    test('photos can be reordered and removed', () async {
      final c = container();
      final controller = c.read(onboardingControllerProvider.notifier);
      await controller.addPhoto();
      await controller.addPhoto();
      await controller.addPhoto();
      final original = c.read(onboardingControllerProvider).photos;

      controller.movePhoto(2, 0);
      expect(c.read(onboardingControllerProvider).photos, [
        original[2],
        original[0],
        original[1],
      ]);

      await controller.removePhoto(0);
      expect(c.read(onboardingControllerProvider).photos, [original[0], original[1]]);
      expect(storage.deleted, [original[2]]);
    });

    test('interests are capped at five and need at least three', () async {
      final c = container();
      final controller = await fillAllSteps(c);
      expect(c.read(onboardingControllerProvider).canContinue, isTrue);

      for (final interest in interestOptions.skip(3).take(5)) {
        controller.toggleInterest(interest);
      }
      expect(c.read(onboardingControllerProvider).interests, hasLength(AppRules.maxInterests));

      for (final interest in interestOptions.take(3)) {
        controller.toggleInterest(interest);
      }
      expect(c.read(onboardingControllerProvider).canContinue, isFalse);
    });

    test('back returns to the previous step and keeps the answers', () async {
      final c = container();
      final controller = c.read(onboardingControllerProvider.notifier)
        ..setName('Aanya')
        ..setDob(adultDob);
      await controller.next();
      controller.back();

      expect(c.read(onboardingControllerProvider).step, OnboardingStep.nameAndDob);
      expect(c.read(onboardingControllerProvider).name, 'Aanya');
    });

    test('the last step saves the profile but leaves it incomplete', () async {
      final c = container();
      final controller = await fillAllSteps(c);

      expect(await controller.next(), isTrue);

      final saved = (await users.getUser('u1'))!;
      expect(saved.name, 'Aanya');
      expect(saved.gender, Gender.woman);
      expect(saved.interestedIn, [Gender.man]);
      expect(saved.photos, hasLength(2));
      expect(saved.interests, hasLength(3));
      expect(saved.age, UserRepository.ageFromDob(adultDob));
      expect(saved.profileComplete, isFalse);
      expect((await users.getPrivate('u1'))!.dob, adultDob);
    });

    test('resumes from a profile that was saved earlier', () {
      final c = container(
        savedProfile: const AppUser(
          id: 'u1',
          name: 'Aanya',
          gender: Gender.woman,
          interestedIn: [Gender.man],
          photos: ['a.jpg', 'b.jpg'],
          interests: ['Coffee', 'Travel', 'Music'],
        ),
      );
      final state = c.read(onboardingControllerProvider);

      expect(state.name, 'Aanya');
      expect(state.photos, ['a.jpg', 'b.jpg']);
      expect(state.interests, {'Coffee', 'Travel', 'Music'});
    });
  });

  group('LocationController', () {
    Future<void> saveProfile() => users.saveOnboardingProfile(
      uid: 'u1',
      name: 'Aanya',
      dob: adultDob,
      gender: Gender.woman,
      interestedIn: const [Gender.man],
      photos: const ['a.jpg', 'b.jpg'],
      bio: '',
      interests: const ['Coffee', 'Travel', 'Music'],
    );

    test('stores a rounded public position and completes the profile', () async {
      await saveProfile();
      final c = container();

      expect(await c.read(locationControllerProvider.notifier).enableLocation(), isTrue);

      final user = (await users.getUser('u1'))!;
      expect(user.profileComplete, isTrue);
      expect(user.geopoint!.latitude, 26.91);
      expect(user.geopoint!.longitude, 75.79);
      expect(user.geohash, isNotEmpty);
      final exact = (await users.getPrivate('u1'))!.exactLocation!;
      expect(exact.latitude, 26.9124);
    });

    test('a denied permission leaves the profile incomplete', () async {
      await saveProfile();
      location.failure = LocationFailureReason.permissionDenied;
      final c = container();

      expect(await c.read(locationControllerProvider.notifier).enableLocation(), isFalse);

      final state = c.read(locationControllerProvider);
      expect(state.failure, LocationFailureReason.permissionDenied);
      expect(state.needsSettings, isFalse);
      expect((await users.getUser('u1'))!.profileComplete, isFalse);
    });

    test('opens the right settings screen for each failure', () async {
      await saveProfile();
      final c = container();
      final controller = c.read(locationControllerProvider.notifier);

      location.failure = LocationFailureReason.permissionDeniedForever;
      await controller.enableLocation();
      expect(c.read(locationControllerProvider).needsSettings, isTrue);
      await controller.openSettings();
      expect(location.appSettingsOpened, 1);

      location.failure = LocationFailureReason.serviceDisabled;
      await controller.enableLocation();
      await controller.openSettings();
      expect(location.locationSettingsOpened, 1);
    });
  });

  group('onboarding screens', () {
    Widget wrap(Widget screen) {
      return ProviderScope(
        overrides: [
          currentUidProvider.overrideWithValue('u1'),
          currentUserProfileProvider.overrideWithValue(const AsyncData(null)),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          userRepositoryProvider.overrideWithValue(users),
          storageRepositoryProvider.overrideWithValue(storage),
          photoPickerProvider.overrideWithValue(picker),
          locationServiceProvider.overrideWithValue(location),
        ],
        child: MaterialApp(theme: PairUpTheme.light(), home: screen),
      );
    }

    testWidgets('Next stays disabled until step 1 is valid', (tester) async {
      await tester.pumpWidget(wrap(const OnboardingScreen()));

      expect(find.text(Strings.stepOf(1, 4)), findsOneWidget);
      await tester.tap(find.text(Strings.next));
      await tester.pump();
      expect(find.text(Strings.nameDobTitle), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Aanya');
      final element = tester.element(find.byType(OnboardingScreen));
      ProviderScope.containerOf(element).read(onboardingControllerProvider.notifier).setDob(adultDob);
      await tester.pump();
      await tester.tap(find.text(Strings.next));
      await tester.pumpAndSettle();

      expect(find.text(Strings.stepOf(2, 4)), findsOneWidget);
      expect(find.text(Strings.genderTitle), findsOneWidget);
    });

    testWidgets('shows the 18+ message for a minor', (tester) async {
      await tester.pumpWidget(wrap(const OnboardingScreen()));
      final element = tester.element(find.byType(OnboardingScreen));
      ProviderScope.containerOf(element).read(onboardingControllerProvider.notifier).setDob(minorDob);
      await tester.pump();

      expect(find.text(Strings.underageMessage), findsOneWidget);
    });

    testWidgets('location screen explains a permanent denial and offers settings', (
      tester,
    ) async {
      location.failure = LocationFailureReason.permissionDeniedForever;
      await tester.pumpWidget(wrap(const LocationPermissionScreen()));

      expect(find.text(Strings.locationHeadline), findsOneWidget);
      expect(find.text(Strings.openSettings), findsNothing);

      await tester.tap(find.text(Strings.allowLocation));
      await tester.pumpAndSettle();

      expect(find.text(Strings.locationDeniedForever), findsOneWidget);
      await tester.tap(find.text(Strings.openSettings));
      expect(location.appSettingsOpened, 1);
    });
  });
}
