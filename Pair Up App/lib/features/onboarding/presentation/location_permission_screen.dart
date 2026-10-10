import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/router.dart';
import '../../../app/strings.dart';
import '../application/location_controller.dart';

/// Onboarding step 5: explains why location is needed, asks for it, then
/// marks the profile complete so the router opens Discover.
class LocationPermissionScreen extends ConsumerWidget {
  const LocationPermissionScreen({super.key});

  static String _failureText(LocationFailureReason reason) => switch (reason) {
    LocationFailureReason.permissionDenied => Strings.locationDenied,
    LocationFailureReason.permissionDeniedForever => Strings.locationDeniedForever,
    LocationFailureReason.serviceDisabled => Strings.locationServiceOff,
    LocationFailureReason.unavailable => Strings.locationUnavailable,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(locationControllerProvider);
    final controller = ref.read(locationControllerProvider.notifier);
    final failure = state.failure;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: Strings.back,
          onPressed: () => context.go(Routes.onboarding),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 140,
                height: 140,
                decoration: const BoxDecoration(color: PairUpColors.tint, shape: BoxShape.circle),
                child: const Icon(Icons.location_on_rounded, size: 68, color: PairUpColors.primary),
              ),
              const SizedBox(height: 32),
              Text(
                Strings.locationHeadline,
                style: PairUpTextStyles.heading,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                Strings.locationBody,
                style: PairUpTextStyles.bodyMuted,
                textAlign: TextAlign.center,
              ),
              if (failure != null) ...[
                const SizedBox(height: 20),
                Text(
                  _failureText(failure),
                  style: PairUpTextStyles.body.copyWith(color: PairUpColors.error),
                  textAlign: TextAlign.center,
                ),
              ],
              const Spacer(flex: 2),
              PairUpGradientButton(
                label: Strings.allowLocation,
                icon: Icons.near_me_rounded,
                isLoading: state.isBusy,
                onPressed: controller.enableLocation,
              ),
              if (state.needsSettings) ...[
                const SizedBox(height: 12),
                PairUpOutlineButton(label: Strings.openSettings, onPressed: controller.openSettings),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
