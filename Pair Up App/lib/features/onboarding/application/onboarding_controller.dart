import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/analytics.dart';
import '../../../app/constants.dart';
import '../../profile/application/photo_picker.dart';

/// The four data steps of onboarding; location permission is a separate screen.
enum OnboardingStep { nameAndDob, gender, photos, about }

/// What went wrong in onboarding; the screen maps each value to a string.
enum OnboardingError { photoUploadFailed, photoTooLarge, saveFailed }

/// Everything the user has entered so far.
class OnboardingState {
  const OnboardingState({
    this.step = OnboardingStep.nameAndDob,
    this.name = '',
    this.dob,
    this.gender,
    this.interestedIn = const {},
    this.photos = const [],
    this.bio = '',
    this.interests = const {},
    this.isUploadingPhoto = false,
    this.isSaving = false,
    this.error,
  });

  final OnboardingStep step;
  final String name;
  final DateTime? dob;
  final Gender? gender;
  final Set<Gender> interestedIn;

  /// Download URLs of the uploaded photos; the first is the primary photo.
  final List<String> photos;
  final String bio;
  final Set<String> interests;
  final bool isUploadingPhoto;
  final bool isSaving;
  final OnboardingError? error;

  bool get isNameValid {
    final length = name.trim().length;
    return length >= AppRules.minNameLength && length <= AppRules.maxNameLength;
  }

  int? get age => dob == null ? null : UserRepository.ageFromDob(dob!);

  /// False once a date of birth under 18 has been entered; signup is blocked.
  bool get isUnderage => age != null && age! < AppRules.minAge;

  bool get canAddPhoto => photos.length < AppRules.maxPhotos && !isUploadingPhoto;

  bool get canAddInterest => interests.length < AppRules.maxInterests;

  /// Whether the current step is complete and Next may be pressed.
  bool get canContinue => switch (step) {
    OnboardingStep.nameAndDob => isNameValid && dob != null && !isUnderage,
    OnboardingStep.gender => gender != null && interestedIn.isNotEmpty,
    OnboardingStep.photos => photos.length >= AppRules.minPhotos && !isUploadingPhoto,
    OnboardingStep.about =>
      bio.trim().length <= AppRules.maxBioLength &&
          interests.length >= AppRules.minInterests &&
          interests.length <= AppRules.maxInterests,
  };

  bool get isLastStep => step == OnboardingStep.values.last;

  /// Progress through the steps, from 0 to 1.
  double get progress => (step.index + 1) / OnboardingStep.values.length;

  OnboardingState copyWith({
    OnboardingStep? step,
    String? name,
    DateTime? dob,
    Gender? gender,
    Set<Gender>? interestedIn,
    List<String>? photos,
    String? bio,
    Set<String>? interests,
    bool? isUploadingPhoto,
    bool? isSaving,
    OnboardingError? Function()? error,
  }) {
    return OnboardingState(
      step: step ?? this.step,
      name: name ?? this.name,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      interestedIn: interestedIn ?? this.interestedIn,
      photos: photos ?? this.photos,
      bio: bio ?? this.bio,
      interests: interests ?? this.interests,
      isUploadingPhoto: isUploadingPhoto ?? this.isUploadingPhoto,
      isSaving: isSaving ?? this.isSaving,
      error: error == null ? this.error : error(),
    );
  }
}

/// Collects the profile over four steps and writes it when the last one is done.
class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() {
    // Resume a profile that was saved but never finished (e.g. location was denied).
    final saved = ref.read(currentUserProfileProvider).value;
    if (saved == null) return const OnboardingState();
    return OnboardingState(
      name: saved.name,
      gender: saved.gender,
      interestedIn: saved.interestedIn.toSet(),
      photos: saved.photos,
      bio: saved.bio,
      interests: saved.interests.toSet(),
    );
  }

  void setName(String name) => state = state.copyWith(name: name);

  void setDob(DateTime dob) => state = state.copyWith(dob: dob);

  void setGender(Gender gender) => state = state.copyWith(gender: gender);

  void toggleInterestedIn(Gender gender) {
    final next = {...state.interestedIn};
    next.contains(gender) ? next.remove(gender) : next.add(gender);
    state = state.copyWith(interestedIn: next);
  }

  void setBio(String bio) => state = state.copyWith(bio: bio);

  void toggleInterest(String interest) {
    final next = {...state.interests};
    if (next.contains(interest)) {
      next.remove(interest);
    } else if (state.canAddInterest) {
      next.add(interest);
    }
    state = state.copyWith(interests: next);
  }

  /// Picks, crops, compresses and uploads one photo.
  Future<void> addPhoto() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null || !state.canAddPhoto) return;

    final path = await ref.read(photoPickerProvider).pickAndCrop();
    if (path == null) return;

    state = state.copyWith(isUploadingPhoto: true, error: () => null);
    try {
      final url = await ref
          .read(storageRepositoryProvider)
          .uploadProfilePhoto(uid: uid, filePath: path);
      state = state.copyWith(photos: [...state.photos, url], isUploadingPhoto: false);
    } on PhotoUploadFailure catch (e) {
      state = state.copyWith(
        isUploadingPhoto: false,
        error: () => e.reason == PhotoUploadFailureReason.tooLarge
            ? OnboardingError.photoTooLarge
            : OnboardingError.photoUploadFailed,
      );
    }
  }

  Future<void> removePhoto(int index) async {
    if (index < 0 || index >= state.photos.length) return;
    final url = state.photos[index];
    state = state.copyWith(photos: [...state.photos]..removeAt(index));
    try {
      await ref.read(storageRepositoryProvider).deletePhoto(url);
    } on Exception {
      // The photo is already out of the profile; a leftover file is harmless.
    }
  }

  /// Moves the photo at [from] to position [to]; position 0 is the primary photo.
  void movePhoto(int from, int to) {
    final photos = [...state.photos];
    if (from == to || from < 0 || from >= photos.length || to < 0 || to >= photos.length) return;
    photos.insert(to, photos.removeAt(from));
    state = state.copyWith(photos: photos);
  }

  void back() {
    if (state.step.index == 0) return;
    state = state.copyWith(step: OnboardingStep.values[state.step.index - 1], error: () => null);
  }

  /// Advances one step. On the last step it saves the profile and returns true,
  /// which tells the screen to open the location permission screen.
  Future<bool> next() async {
    if (!state.canContinue || state.isSaving) return false;
    if (!state.isLastStep) {
      state = state.copyWith(step: OnboardingStep.values[state.step.index + 1], error: () => null);
      return false;
    }

    final uid = ref.read(currentUidProvider);
    if (uid == null) return false;

    state = state.copyWith(isSaving: true, error: () => null);
    try {
      await ref
          .read(userRepositoryProvider)
          .saveOnboardingProfile(
            uid: uid,
            name: state.name,
            dob: state.dob!,
            gender: state.gender!,
            interestedIn: state.interestedIn.toList(),
            photos: state.photos,
            bio: state.bio,
            interests: state.interests.toList(),
            phone: ref.read(authRepositoryProvider).currentUser?.phoneNumber,
          );
      // Only the first save is a sign-up; resuming a saved profile is not.
      if (ref.read(currentUserProfileProvider).value == null) ref.read(analyticsProvider).signUp();
      state = state.copyWith(isSaving: false);
      return true;
    } on Exception {
      state = state.copyWith(isSaving: false, error: () => OnboardingError.saveFailed);
      return false;
    }
  }
}

final onboardingControllerProvider = NotifierProvider<OnboardingController, OnboardingState>(
  OnboardingController.new,
);
