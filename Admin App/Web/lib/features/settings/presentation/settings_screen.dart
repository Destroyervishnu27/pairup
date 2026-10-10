import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/strings.dart';

/// Edits `adminSettings/app`: daily like limit, minimum age, banned words and
/// the minimum app version.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);

    return settings.when(
      loading: () => const LoadingView(),
      error: (_, _) => const ErrorView(message: Strings.settingsError),
      // Keyed so the form reloads if someone else saves different settings.
      data: (value) => _SettingsForm(key: ValueKey(value), settings: value),
    );
  }
}

/// Parses the form into settings, or null when a value is not acceptable.
AdminSettings? parseSettings({
  required String dailyLikeLimit,
  required String minAge,
  required String minAppVersion,
  required String bannedWords,
}) {
  final limit = int.tryParse(dailyLikeLimit.trim());
  final age = int.tryParse(minAge.trim());
  final version = minAppVersion.trim();

  if (limit == null || limit < 0) return null;
  if (age == null || age < 18) return null;
  if (version.isNotEmpty && !RegExp(r'^\d+\.\d+\.\d+$').hasMatch(version)) return null;

  final words = {
    for (final line in bannedWords.split('\n'))
      if (line.trim().isNotEmpty) line.trim().toLowerCase(),
  };
  return AdminSettings(
    dailyLikeLimit: limit,
    minAge: age,
    minAppVersion: version,
    bannedWords: words.toList()..sort(),
  );
}

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm({super.key, required this.settings});

  final AdminSettings settings;

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  late final _limit = TextEditingController(text: '${widget.settings.dailyLikeLimit}');
  late final _minAge = TextEditingController(text: '${widget.settings.minAge}');
  late final _version = TextEditingController(text: widget.settings.minAppVersion);
  late final _words = TextEditingController(text: widget.settings.bannedWords.join('\n'));
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in [_limit, _minAge, _version, _words]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final settings = parseSettings(
      dailyLikeLimit: _limit.text,
      minAge: _minAge.text,
      minAppVersion: _version.text,
      bannedWords: _words.text,
    );
    if (settings == null) {
      setState(() => _error = Strings.settingsInvalid);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(adminRepositoryProvider).saveSettings(settings);
      messenger.showSnackBar(const SnackBar(content: Text(Strings.settingsSaved)));
    } on Exception {
      if (mounted) setState(() => _error = AdminStrings.genericError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final digits = [FilteringTextInputFormatter.digitsOnly];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const AdminPageHeader(title: Strings.settings, subtitle: Strings.settingsSubtitle),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: AdminCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _limit,
                    keyboardType: TextInputType.number,
                    inputFormatters: digits,
                    decoration: const InputDecoration(
                      labelText: Strings.dailyLikeLimit,
                      helperText: Strings.dailyLikeLimitHint,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _minAge,
                    keyboardType: TextInputType.number,
                    inputFormatters: digits,
                    decoration: const InputDecoration(
                      labelText: Strings.minAgeSetting,
                      helperText: Strings.minAgeHint,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _version,
                    decoration: const InputDecoration(
                      labelText: Strings.minAppVersion,
                      helperText: Strings.minAppVersionHint,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _words,
                    minLines: 4,
                    maxLines: 10,
                    decoration: const InputDecoration(
                      labelText: Strings.bannedWords,
                      helperText: Strings.bannedWordsHint,
                      alignLabelWithHint: true,
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: PairUpTextStyles.caption.copyWith(color: PairUpColors.error),
                    ),
                  ],
                  const SizedBox(height: 20),
                  PairUpGradientButton(
                    label: Strings.saveSettings,
                    isLoading: _saving,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
