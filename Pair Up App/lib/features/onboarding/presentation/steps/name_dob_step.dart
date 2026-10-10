import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../../app/constants.dart';
import '../../../../app/strings.dart';
import '../../application/onboarding_controller.dart';

/// Onboarding step 1: first name and date of birth, with the 18+ check.
class NameDobStep extends ConsumerStatefulWidget {
  const NameDobStep({super.key});

  @override
  ConsumerState<NameDobStep> createState() => _NameDobStepState();
}

class _NameDobStepState extends ConsumerState<NameDobStep> {
  late final _nameController = TextEditingController(
    text: ref.read(onboardingControllerProvider).name,
  );

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickDob(DateTime? current) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      helpText: Strings.dobPickerHelp,
      initialDate: current ?? DateTime(now.year - 25, now.month, now.day),
      firstDate: DateTime(now.year - 100),
      lastDate: now,
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null) ref.read(onboardingControllerProvider.notifier).setDob(picked);
  }

  static String _formatDate(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final dob = state.dob;
    final age = state.age;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        Text(Strings.nameDobTitle, style: PairUpTextStyles.heading),
        const SizedBox(height: 8),
        Text(Strings.nameDobSubtitle, style: PairUpTextStyles.bodyMuted),
        const SizedBox(height: 28),
        Text(Strings.nameLabel.toUpperCase(), style: PairUpTextStyles.overline),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          maxLength: AppRules.maxNameLength,
          autofillHints: const [AutofillHints.givenName],
          decoration: const InputDecoration(hintText: Strings.nameHint, counterText: ''),
          onChanged: ref.read(onboardingControllerProvider.notifier).setName,
        ),
        const SizedBox(height: 20),
        Text(Strings.dobLabel.toUpperCase(), style: PairUpTextStyles.overline),
        const SizedBox(height: 8),
        InkWell(
          borderRadius: BorderRadius.circular(PairUpTheme.inputRadius),
          onTap: () => _pickDob(dob),
          child: InputDecorator(
            decoration: InputDecoration(
              suffixIcon: const Icon(Icons.calendar_today_rounded, size: 20),
              errorText: state.isUnderage ? Strings.underageMessage : null,
            ),
            child: Text(
              dob == null ? Strings.dobHint : _formatDate(dob),
              style: dob == null ? PairUpTextStyles.bodyMuted : PairUpTextStyles.body,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          age != null && !state.isUnderage
              ? '${Strings.ageLine(age)} · ${Strings.dobPrivacy}'
              : Strings.dobPrivacy,
          style: PairUpTextStyles.caption,
        ),
      ],
    );
  }
}
