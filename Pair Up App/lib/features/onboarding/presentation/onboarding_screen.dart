import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/router.dart';
import '../../../app/sign_out.dart';
import '../../../app/strings.dart';
import '../application/onboarding_controller.dart';
import 'steps/about_step.dart';
import 'steps/gender_step.dart';
import 'steps/name_dob_step.dart';
import 'steps/photos_step.dart';

/// Profile setup, steps 1–4: name and DOB, gender, photos, bio and interests.
/// Step 5 (location) is [Routes.location].
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  static String _errorText(OnboardingError error) => switch (error) {
    OnboardingError.photoUploadFailed => Strings.errorPhotoUpload,
    OnboardingError.photoTooLarge => Strings.errorPhotoTooLarge,
    OnboardingError.saveFailed => Strings.errorSaveProfile,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final isFirstStep = state.step.index == 0;

    ref.listen(onboardingControllerProvider.select((s) => s.error), (_, error) {
      if (error == null) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(_errorText(error))));
    });

    return PopScope(
      // The system back button steps back through onboarding before leaving it.
      canPop: isFirstStep,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.back();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: isFirstStep
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: Strings.back,
                  onPressed: controller.back,
                ),
          title: Text(
            Strings.stepOf(state.step.index + 1, OnboardingStep.values.length),
            style: PairUpTextStyles.caption,
          ),
          centerTitle: true,
          actions: [
            if (isFirstStep)
              TextButton(
                onPressed: () => ref.read(signOutProvider)(),
                child: const Text(Strings.logOut),
              ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _GradientProgressBar(value: state.progress),
            ),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: switch (state.step) {
                  OnboardingStep.nameAndDob => const NameDobStep(),
                  OnboardingStep.gender => const GenderStep(),
                  OnboardingStep.photos => const PhotosStep(),
                  OnboardingStep.about => const AboutStep(),
                },
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: PairUpGradientButton(
                  label: Strings.next,
                  isLoading: state.isSaving,
                  onPressed: state.canContinue
                      ? () async {
                          final saved = await controller.next();
                          if (saved && context.mounted) context.go(Routes.location);
                        }
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Thin progress bar filled with the brand gradient.
class _GradientProgressBar extends StatelessWidget {
  const _GradientProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        height: 6,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: PairUpColors.tint),
            AnimatedFractionallySizedBox(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              alignment: Alignment.centerLeft,
              widthFactor: value.clamp(0, 1),
              child: const DecoratedBox(
                decoration: BoxDecoration(gradient: PairUpColors.brandGradient),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
