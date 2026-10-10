import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/constants.dart';
import '../../../app/strings.dart';
import '../../../widgets/photo_grid.dart';
import '../application/edit_profile_controller.dart';

/// Edit photos (add, remove, reorder), bio, job, city and interests.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final EditProfileController _controller = ref.read(editProfileControllerProvider.notifier);
  late final _bio = TextEditingController(text: ref.read(editProfileControllerProvider).bio);
  late final _job = TextEditingController(text: ref.read(editProfileControllerProvider).job);
  late final _city = TextEditingController(text: ref.read(editProfileControllerProvider).city);
  bool _saved = false;

  @override
  void dispose() {
    // Leaving without saving drops photos uploaded for this edit.
    if (!_saved) _controller.discard();
    _bio.dispose();
    _job.dispose();
    _city.dispose();
    super.dispose();
  }

  static String _errorText(EditProfileError error) => switch (error) {
    EditProfileError.photoUploadFailed => Strings.errorPhotoUpload,
    EditProfileError.photoTooLarge => Strings.errorPhotoTooLarge,
    EditProfileError.saveFailed => Strings.errorSaveProfile,
  };

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    final saved = await _controller.save();
    if (!saved) return;
    _saved = true;
    if (navigator.canPop()) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(editProfileControllerProvider);

    ref.listen(editProfileControllerProvider.select((s) => s.error), (_, error) {
      if (error == null) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(_errorText(error))));
    });

    return Scaffold(
      appBar: AppBar(title: const Text(Strings.editProfile)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  const _Label(Strings.photosSection),
                  PhotoGrid(
                    photos: state.photos,
                    isUploading: state.isUploadingPhoto,
                    onAdd: _controller.addPhoto,
                    onRemove: (index) {
                      if (state.canRemovePhoto) {
                        _controller.removePhoto(index);
                      } else {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(const SnackBar(content: Text(Strings.minPhotosNotice)));
                      }
                    },
                    onMove: _controller.movePhoto,
                  ),
                  const SizedBox(height: 6),
                  Text(Strings.photosReorderHint, style: PairUpTextStyles.caption),
                  const _Label(Strings.bioLabel),
                  TextField(
                    controller: _bio,
                    minLines: 3,
                    maxLines: 6,
                    maxLength: AppRules.maxBioLength,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(hintText: Strings.bioHint),
                    onChanged: _controller.setBio,
                  ),
                  const _Label(Strings.jobLabel),
                  TextField(
                    controller: _job,
                    maxLength: 60,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(hintText: Strings.jobHint, counterText: ''),
                    onChanged: _controller.setJob,
                  ),
                  const _Label(Strings.cityLabel),
                  TextField(
                    controller: _city,
                    maxLength: 60,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(hintText: Strings.cityHint, counterText: ''),
                    onChanged: _controller.setCity,
                  ),
                  const _Label(Strings.interestsLabel),
                  Text(
                    Strings.interestsCount(
                      state.interests.length,
                      AppRules.minInterests,
                      AppRules.maxInterests,
                    ),
                    style: PairUpTextStyles.caption,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final interest in interestOptions)
                        PairUpChip(
                          label: interest,
                          selected: state.interests.contains(interest),
                          onTap: () => _controller.toggleInterest(interest),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: PairUpGradientButton(
                label: Strings.save,
                isLoading: state.isSaving,
                onPressed: state.canSave ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(text.toUpperCase(), style: PairUpTextStyles.overline),
    );
  }
}
