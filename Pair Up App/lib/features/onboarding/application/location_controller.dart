import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/analytics.dart';

/// State of the location permission step.
class LocationStepState {
  const LocationStepState({this.isBusy = false, this.failure});

  final bool isBusy;

  /// Why the last attempt failed; null before the first attempt and on success.
  final LocationFailureReason? failure;

  /// The user must change a system setting before trying again.
  bool get needsSettings =>
      failure == LocationFailureReason.permissionDeniedForever ||
      failure == LocationFailureReason.serviceDisabled;
}

/// Reads the position, stores it and finishes onboarding (step 5).
class LocationController extends Notifier<LocationStepState> {
  @override
  LocationStepState build() => const LocationStepState();

  /// Returns true when the location was saved and the profile is complete;
  /// the router then moves on to Discover by itself.
  Future<bool> enableLocation() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null || state.isBusy) return false;

    state = const LocationStepState(isBusy: true);
    try {
      final location = await ref.read(locationServiceProvider).currentLocation();
      final users = ref.read(userRepositoryProvider);
      await users.updateLocation(
        uid,
        geohash: location.geohash,
        approximate: location.approximate,
        exact: location.exact,
      );
      await users.completeProfile(uid);
      ref.read(analyticsProvider).profileComplete();
      state = const LocationStepState();
      return true;
    } on LocationFailure catch (e) {
      state = LocationStepState(failure: e.reason);
      return false;
    } on Exception {
      state = const LocationStepState(failure: LocationFailureReason.unavailable);
      return false;
    }
  }

  /// Opens the system screen that can fix the current failure.
  Future<void> openSettings() async {
    final service = ref.read(locationServiceProvider);
    if (state.failure == LocationFailureReason.serviceDisabled) {
      await service.openLocationSettings();
    } else {
      await service.openAppSettings();
    }
  }
}

final locationControllerProvider = NotifierProvider<LocationController, LocationStepState>(
  LocationController.new,
);
