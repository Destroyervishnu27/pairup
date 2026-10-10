import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../../app/constants.dart';
import '../../../../app/strings.dart';
import '../../application/onboarding_controller.dart';

/// Onboarding step 4: an optional bio and three to five interests.
class AboutStep extends ConsumerStatefulWidget {
  const AboutStep({super.key});

  @override
  ConsumerState<AboutStep> createState() => _AboutStepState();
}

class _AboutStepState extends ConsumerState<AboutStep> {
  late final _bioController = TextEditingController(
    text: ref.read(onboardingControllerProvider).bio,
  );

  @override
  void dispose() {
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        Text(Strings.aboutTitle, style: PairUpTextStyles.heading),
        const SizedBox(height: 28),
        Text(Strings.bioLabel.toUpperCase(), style: PairUpTextStyles.overline),
        const SizedBox(height: 8),
        TextField(
          controller: _bioController,
          minLines: 3,
          maxLines: 6,
          maxLength: AppRules.maxBioLength,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: Strings.bioHint),
          onChanged: controller.setBio,
        ),
        const SizedBox(height: 16),
        Text(Strings.interestsLabel.toUpperCase(), style: PairUpTextStyles.overline),
        const SizedBox(height: 4),
        Text(
          Strings.interestsCount(
            state.interests.length,
            AppRules.minInterests,
            AppRules.maxInterests,
          ),
          style: PairUpTextStyles.caption,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final interest in interestOptions)
              PairUpChip(
                label: interest,
                selected: state.interests.contains(interest),
                onTap: () => controller.toggleInterest(interest),
              ),
          ],
        ),
      ],
    );
  }
}
