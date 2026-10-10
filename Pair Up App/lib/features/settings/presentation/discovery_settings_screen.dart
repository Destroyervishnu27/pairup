import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/constants.dart';
import '../../../app/strings.dart';
import '../../onboarding/presentation/steps/gender_step.dart';

/// Distance, age range and "show me" filters for Discover.
///
/// Sliders save when the thumb is released; Discover reloads by itself.
class DiscoverySettingsScreen extends ConsumerStatefulWidget {
  const DiscoverySettingsScreen({super.key});

  @override
  ConsumerState<DiscoverySettingsScreen> createState() => _DiscoverySettingsScreenState();
}

class _DiscoverySettingsScreenState extends ConsumerState<DiscoverySettingsScreen> {
  // Values being dragged; null means "show what is saved".
  double? _distance;
  RangeValues? _ages;

  Future<void> _save({AgeRange? ageRange, int? maxDistanceKm, List<Gender>? interestedIn}) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(userRepositoryProvider)
          .updateDiscoverySettings(
            uid,
            ageRange: ageRange,
            maxDistanceKm: maxDistanceKm,
            interestedIn: interestedIn,
          );
    } on Exception {
      messenger.showSnackBar(const SnackBar(content: Text(Strings.settingsSaveError)));
    } finally {
      if (mounted) {
        setState(() {
          _distance = null;
          _ages = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(currentUserProfileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(Strings.discoverySettingsTitle)),
      body: profile.when(
        loading: () => const LoadingView(),
        error: (_, _) => const ErrorView(message: Strings.genericError),
        data: (user) {
          if (user == null) return const ErrorView(message: Strings.genericError);

          final distance = _distance ?? user.maxDistanceKm.toDouble();
          final ages =
              _ages ??
              RangeValues(
                user.ageRange.min.clamp(AppRules.minAge, AppRules.maxDiscoveryAge).toDouble(),
                user.ageRange.max.clamp(AppRules.minAge, AppRules.maxDiscoveryAge).toDouble(),
              );

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              _SectionHeader(
                label: Strings.maxDistance,
                value: Strings.km(distance.round()),
              ),
              Slider(
                value: distance.clamp(
                  AppRules.minDistanceKm.toDouble(),
                  AppRules.maxDistanceKm.toDouble(),
                ),
                min: AppRules.minDistanceKm.toDouble(),
                max: AppRules.maxDistanceKm.toDouble(),
                onChanged: (value) => setState(() => _distance = value),
                onChangeEnd: (value) => _save(maxDistanceKm: value.round()),
              ),
              const SizedBox(height: 12),
              _SectionHeader(
                label: Strings.ageRange,
                value: Strings.ageRangeValue(ages.start.round(), ages.end.round()),
              ),
              RangeSlider(
                values: ages,
                min: AppRules.minAge.toDouble(),
                max: AppRules.maxDiscoveryAge.toDouble(),
                divisions: AppRules.maxDiscoveryAge - AppRules.minAge,
                onChanged: (values) => setState(() => _ages = values),
                onChangeEnd: (values) => _save(
                  ageRange: AgeRange(min: values.start.round(), max: values.end.round()),
                ),
              ),
              const SizedBox(height: 12),
              const _SectionHeader(label: Strings.interestedInLabel),
              for (final gender in Gender.values)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(GenderStep.showMeLabel(gender), style: PairUpTextStyles.body),
                  value: user.interestedIn.contains(gender),
                  onChanged: (checked) {
                    final next = {...user.interestedIn};
                    checked ?? false ? next.add(gender) : next.remove(gender);
                    // At least one must stay selected, or Discover would be empty.
                    if (next.isEmpty) return;
                    _save(interestedIn: [for (final g in Gender.values) if (next.contains(g)) g]);
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label, this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Row(
        children: [
          Expanded(child: Text(label.toUpperCase(), style: PairUpTextStyles.overline)),
          if (value != null)
            Text(value!, style: PairUpTextStyles.body.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
