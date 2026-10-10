import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/strings.dart';

/// Sends a push to every active user or to a segment (city, gender, age).
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _city = TextEditingController();
  final _minAge = TextEditingController();
  final _maxAge = TextEditingController();
  Gender? _gender;
  bool _sending = false;
  String? _error;
  BroadcastResult? _result;

  static const _minimumAge = 18;

  @override
  void dispose() {
    for (final controller in [_title, _body, _city, _minAge, _maxAge]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Parses an optional age field; returns -1 when the text is not a valid age.
  static int? _age(String text) {
    if (text.trim().isEmpty) return null;
    final value = int.tryParse(text.trim());
    return value == null || value < _minimumAge ? -1 : value;
  }

  Future<void> _send() async {
    final minAge = _age(_minAge.text);
    final maxAge = _age(_maxAge.text);
    String? error;
    if (_title.text.trim().isEmpty || _body.text.trim().isEmpty) {
      error = Strings.pushMissing;
    } else if (minAge == -1 || maxAge == -1 || (minAge != null && maxAge != null && minAge > maxAge)) {
      error = Strings.pushAgeInvalid;
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }

    final hasSegment =
        _city.text.trim().isNotEmpty || _gender != null || minAge != null || maxAge != null;
    final confirmed = await confirmAdminAction(
      context,
      title: Strings.pushConfirmTitle,
      message: hasSegment ? Strings.pushConfirmSegment : Strings.pushConfirmEveryone,
      action: Strings.send,
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _sending = true;
      _error = null;
      _result = null;
    });
    try {
      final result = await ref
          .read(adminRepositoryProvider)
          .broadcastPush(
            title: _title.text,
            body: _body.text,
            city: _city.text,
            gender: _gender,
            minAge: minAge,
            maxAge: maxAge,
          );
      if (mounted) setState(() => _result = result);
    } on Exception {
      if (mounted) setState(() => _error = Strings.pushError);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final digits = [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const AdminPageHeader(
          title: Strings.notifications,
          subtitle: Strings.notificationsSubtitle,
        ),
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
                    controller: _title,
                    maxLength: 60,
                    decoration: const InputDecoration(labelText: Strings.pushTitle),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _body,
                    maxLength: 200,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: Strings.pushBody),
                  ),
                  const SizedBox(height: 12),
                  Text(Strings.segment.toUpperCase(), style: PairUpTextStyles.overline),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _city,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: Strings.city),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<Gender?>(
                    initialValue: _gender,
                    decoration: const InputDecoration(labelText: Strings.gender),
                    items: const [
                      DropdownMenuItem(child: Text(Strings.anyGender)),
                      DropdownMenuItem(value: Gender.man, child: Text(Strings.man)),
                      DropdownMenuItem(value: Gender.woman, child: Text(Strings.woman)),
                      DropdownMenuItem(value: Gender.other, child: Text(Strings.other)),
                    ],
                    onChanged: (gender) => setState(() => _gender = gender),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _minAge,
                          keyboardType: TextInputType.number,
                          inputFormatters: digits,
                          decoration: const InputDecoration(labelText: Strings.minAge),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _maxAge,
                          keyboardType: TextInputType.number,
                          inputFormatters: digits,
                          decoration: const InputDecoration(labelText: Strings.maxAge),
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: PairUpTextStyles.caption.copyWith(color: PairUpColors.error),
                    ),
                  ],
                  if (result != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      Strings.pushResult(result.users, result.delivered, result.failed),
                      style: PairUpTextStyles.body.copyWith(color: PairUpColors.success),
                    ),
                  ],
                  const SizedBox(height: 18),
                  PairUpGradientButton(
                    label: Strings.sendPush,
                    icon: Icons.send_rounded,
                    isLoading: _sending,
                    onPressed: _send,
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
