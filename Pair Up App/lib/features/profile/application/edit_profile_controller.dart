import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/constants.dart';
import 'photo_picker.dart';

/// What went wrong while editing; the screen maps each value to a string.
enum EditProfileError { photoUploadFailed, photoTooLarge, saveFailed }

/// The profile as it is being edited, before it is saved.
class EditProfileState {
  const EditProfileState({
    this.photos = const [],
    this.bio = '',
    this.job = '',
    this.city = '',
    this.interests = const {},
    this.isUploadingPhoto = false,
    this.isSaving = false,
    this.error,
  });

  factory EditProfileState.from(AppUser? user) => EditProfileState(
    photos: user?.photos ?? const [],
    bio: user?.bio ?? '',
    job: user?.job ?? '',
    city: user?.city ?? '',
    interests: {...?user?.interests},
  );

  final List<String> photos;
  final String bio;
  final String job;
  final String city;
  final Set<String> interests;
  final bool isUploadingPhoto;
  final bool isSaving;
  final EditProfileError? error;

  bool get canAddPhoto => photos.length < AppRules.maxPhotos && !isUploadingPhoto;

  /// A profile always keeps at least two photos.
  bool get canRemovePhoto => photos.length > AppRules.minPhotos;

  bool get canAddInterest => interests.length < AppRules.maxInterests;

  bool get canSave =>
      !isSaving &&
      !isUploadingPhoto &&
      photos.length >= AppRules.minPhotos &&
      interests.length >= AppRules.minInterests &&
      bio.trim().length <= AppRules.maxBioLength;

  EditProfileState copyWith({
    List<String>? photos,
    String? bio,
    String? job,
    String? city,
    Set<String>? interests,
    bool? isUploadingPhoto,
    bool? isSaving,
    EditProfileError? Function()? error,
  }) {
    return EditProfileState(
      photos: photos ?? this.photos,
      bio: bio ?? this.bio,
      job: job ?? this.job,
      city: city ?? this.city,
      interests: interests ?? this.interests,
      isUploadingPhoto: isUploadingPhoto ?? this.isUploadingPhoto,
      isSaving: isSaving ?? this.isSaving,
      error: error == null ? this.error : error(),
    );
  }
}

/// Edits photos, bio, job, city and interests, and saves them together.
class EditProfileController extends Notifier<EditProfileState> {
  /// Photos uploaded in this session; removed again if the edit is abandoned.
  final _uploaded = <String>{};

  /// Photos taken off the profile; deleted from storage once the save succeeds.
  final _removed = <String>{};

  @override
  EditProfileState build() => EditProfileState.from(ref.read(currentUserProfileProvider).value);

  void setBio(String bio) => state = state.copyWith(bio: bio);

  void setJob(String job) => state = state.copyWith(job: job);

  void setCity(String city) => state = state.copyWith(city: city);

  void toggleInterest(String interest) {
    final next = {...state.interests};
    if (next.contains(interest)) {
      next.remove(interest);
    } else if (state.canAddInterest) {
      next.add(interest);
    }
    state = state.copyWith(interests: next);
  }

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
      _uploaded.add(url);
      state = state.copyWith(photos: [...state.photos, url], isUploadingPhoto: false);
    } on PhotoUploadFailure catch (e) {
      state = state.copyWith(
        isUploadingPhoto: false,
        error: () => e.reason == PhotoUploadFailureReason.tooLarge
            ? EditProfileError.photoTooLarge
            : EditProfileError.photoUploadFailed,
      );
    }
  }

  void removePhoto(int index) {
    if (!state.canRemovePhoto || index < 0 || index >= state.photos.length) return;
    _removed.add(state.photos[index]);
    state = state.copyWith(photos: [...state.photos]..removeAt(index));
  }

  void movePhoto(int from, int to) {
    final photos = [...state.photos];
    if (from == to || from < 0 || from >= photos.length || to < 0 || to >= photos.length) return;
    photos.insert(to, photos.removeAt(from));
    state = state.copyWith(photos: photos);
  }

  /// Saves the edit. Returns true when the screen can close.
  Future<bool> save() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null || !state.canSave) return false;

    state = state.copyWith(isSaving: true, error: () => null);
    try {
      await ref
          .read(userRepositoryProvider)
          .updateProfile(
            uid,
            photos: state.photos,
            bio: state.bio,
            job: state.job,
            city: state.city,
            interests: state.interests.toList(),
          );
    } on Exception {
      state = state.copyWith(isSaving: false, error: () => EditProfileError.saveFailed);
      return false;
    }

    // The profile no longer points at these files; clean them up.
    await _deleteFromStorage(_removed);
    _removed.clear();
    _uploaded.clear();
    state = state.copyWith(isSaving: false);
    return true;
  }

  /// Called when the screen closes without saving: drops photos uploaded for
  /// this edit so they do not stay in storage unused.
  Future<void> discard() async {
    await _deleteFromStorage(_uploaded);
    _uploaded.clear();
    _removed.clear();
  }

  Future<void> _deleteFromStorage(Set<String> urls) async {
    final storage = ref.read(storageRepositoryProvider);
    for (final url in urls) {
      try {
        await storage.deletePhoto(url);
      } on Exception {
        // A leftover file is harmless; the profile is already correct.
      }
    }
  }
}

final editProfileControllerProvider =
    NotifierProvider.autoDispose<EditProfileController, EditProfileState>(
      EditProfileController.new,
    );
