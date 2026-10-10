import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../../app/strings.dart';
import '../../../../widgets/photo_grid.dart';
import '../../application/onboarding_controller.dart';

/// Onboarding step 3: two to six photos, cropped, compressed and uploaded.
class PhotosStep extends ConsumerWidget {
  const PhotosStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        Text(Strings.photosTitle, style: PairUpTextStyles.heading),
        const SizedBox(height: 8),
        Text(Strings.photosSubtitle, style: PairUpTextStyles.bodyMuted),
        const SizedBox(height: 24),
        PhotoGrid(
          photos: state.photos,
          isUploading: state.isUploadingPhoto,
          onAdd: controller.addPhoto,
          onRemove: controller.removePhoto,
          onMove: controller.movePhoto,
        ),
      ],
    );
  }
}
