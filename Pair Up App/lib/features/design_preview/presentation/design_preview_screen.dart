import 'package:flutter/material.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/strings.dart';

/// Temporary screen (task 1.4) that shows the design system so it can be compared
/// with `docs/assets/pairup-app-screens.png`. Removed once the real screens exist.
class DesignPreviewScreen extends StatelessWidget {
  const DesignPreviewScreen({super.key});

  static const _swatches = <(String, Color)>[
    ('primary', PairUpColors.primary),
    ('secondary', PairUpColors.secondary),
    ('ink', PairUpColors.ink),
    ('muted', PairUpColors.muted),
    ('background', PairUpColors.background),
    ('surface', PairUpColors.surface),
    ('line', PairUpColors.line),
    ('tint', PairUpColors.tint),
    ('superLike', PairUpColors.superLike),
    ('success', PairUpColors.success),
    ('error', PairUpColors.error),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.designPreviewTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const _Section(Strings.previewLogo),
          const Align(alignment: Alignment.centerLeft, child: PairUpLogo(showWordmark: true)),
          const SizedBox(height: 12),
          const SizedBox(
            height: 120,
            child: GradientBackground(
              borderRadius: BorderRadius.all(Radius.circular(18)),
              child: Center(child: PairUpLogo(showWordmark: true, onGradient: true)),
            ),
          ),
          const _Section(Strings.previewButtons),
          PairUpGradientButton(
            label: Strings.previewPrimaryButton,
            icon: Icons.phone_iphone_rounded,
            onPressed: () {},
          ),
          const SizedBox(height: 12),
          PairUpOutlineButton(label: Strings.previewSecondaryButton, onPressed: () {}),
          const SizedBox(height: 12),
          PairUpGradientButton(
            label: Strings.previewPrimaryButton,
            onPressed: () {},
            isLoading: true,
          ),
          const _Section(Strings.previewChips),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PairUpChip(label: 'Coffee', icon: Icons.coffee_rounded),
              PairUpChip(label: 'Travel', icon: Icons.flight_rounded),
              PairUpChip(label: 'Music', selected: true),
            ],
          ),
          const _Section(Strings.previewAvatars),
          const Row(
            children: [
              PairUpAvatar(name: 'Aanya', size: 56, showRing: true),
              SizedBox(width: 12),
              PairUpAvatar(name: 'Riya', size: 56),
              SizedBox(width: 12),
              PairUpAvatar(size: 56),
            ],
          ),
          const _Section(Strings.previewInput),
          const TextField(decoration: InputDecoration(hintText: Strings.previewInputHint)),
          const _Section(Strings.previewText),
          Text('Heading', style: PairUpTextStyles.heading),
          Text('Title', style: PairUpTextStyles.title),
          Text('Body text', style: PairUpTextStyles.body),
          Text('Muted body text', style: PairUpTextStyles.bodyMuted),
          Text('OVERLINE', style: PairUpTextStyles.overline),
          const _Section(Strings.previewColors),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [for (final (name, color) in _swatches) _Swatch(name: name, color: color)],
          ),
          const _Section(Strings.previewStates),
          const SizedBox(height: 120, child: LoadingView(message: Strings.previewLoading)),
          SizedBox(
            height: 260,
            child: EmptyView(
              title: Strings.previewEmptyTitle,
              message: Strings.previewEmptyMessage,
              actionLabel: Strings.previewEmptyAction,
              onAction: () {},
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: Text(label.toUpperCase(), style: PairUpTextStyles.overline),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: Column(
        children: [
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: PairUpColors.line),
            ),
          ),
          const SizedBox(height: 4),
          Text(name, style: PairUpTextStyles.caption, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
