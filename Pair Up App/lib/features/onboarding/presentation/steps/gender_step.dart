import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../../app/strings.dart';
import '../../application/onboarding_controller.dart';

/// Onboarding step 2: the user's gender and who they want to see.
class GenderStep extends ConsumerWidget {
  const GenderStep({super.key});

  static String genderLabel(Gender gender) => switch (gender) {
    Gender.man => Strings.genderMan,
    Gender.woman => Strings.genderWoman,
    Gender.other => Strings.genderOther,
  };

  static String showMeLabel(Gender gender) => switch (gender) {
    Gender.man => Strings.showMen,
    Gender.woman => Strings.showWomen,
    Gender.other => Strings.showOther,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        Text(Strings.genderTitle, style: PairUpTextStyles.heading),
        const SizedBox(height: 28),
        Text(Strings.genderLabel.toUpperCase(), style: PairUpTextStyles.overline),
        const SizedBox(height: 10),
        for (final gender in Gender.values)
          _ChoiceTile(
            label: genderLabel(gender),
            selected: state.gender == gender,
            onTap: () => controller.setGender(gender),
          ),
        const SizedBox(height: 20),
        Text(Strings.interestedInLabel.toUpperCase(), style: PairUpTextStyles.overline),
        const SizedBox(height: 10),
        for (final gender in Gender.values)
          _ChoiceTile(
            label: showMeLabel(gender),
            selected: state.interestedIn.contains(gender),
            multiSelect: true,
            onTap: () => controller.toggleInterestedIn(gender),
          ),
      ],
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.multiSelect = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool multiSelect;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(PairUpTheme.inputRadius);
    final IconData icon;
    if (multiSelect) {
      icon = selected ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded;
    } else {
      icon = selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? PairUpColors.tint : PairUpColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? PairUpColors.primary : PairUpColors.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: PairUpTextStyles.body.copyWith(
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
                Icon(icon, size: 22, color: selected ? PairUpColors.primary : PairUpColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
