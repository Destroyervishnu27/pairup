import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/strings.dart';

/// Lets the user choose a photo and crop it to the profile card shape.
class PhotoPicker {
  PhotoPicker({ImagePicker? picker, ImageCropper? cropper})
    : _picker = picker ?? ImagePicker(),
      _cropper = cropper ?? ImageCropper();

  final ImagePicker _picker;
  final ImageCropper _cropper;

  /// Returns the path of the cropped image, or null when the user backs out.
  Future<String?> pickAndCrop() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return null;

    final cropped = await _cropper.cropImage(
      sourcePath: picked.path,
      // Profile cards are portrait, 4:5.
      aspectRatio: const CropAspectRatio(ratioX: 4, ratioY: 5),
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: Strings.cropPhotoTitle,
          toolbarColor: PairUpColors.surface,
          toolbarWidgetColor: PairUpColors.ink,
          activeControlsWidgetColor: PairUpColors.primary,
          lockAspectRatio: true,
          hideBottomControls: true,
        ),
        IOSUiSettings(title: Strings.cropPhotoTitle, aspectRatioLockEnabled: true),
      ],
    );
    return cropped?.path;
  }
}

final photoPickerProvider = Provider<PhotoPicker>((ref) => PhotoPicker());
