import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:geolocator/geolocator.dart';

/// Why the device position could not be read.
enum LocationFailureReason {
  /// Location services are switched off on the device.
  serviceDisabled,

  /// The user declined this time; asking again is allowed.
  permissionDenied,

  /// The user declined for good; only the system settings can change it.
  permissionDeniedForever,
  unavailable,
}

class LocationFailure implements Exception {
  const LocationFailure(this.reason);

  final LocationFailureReason reason;

  @override
  String toString() => 'LocationFailure(${reason.name})';
}

/// A position ready to store: the exact point stays private, the coarse point
/// and its geohash go on the public profile.
class UserLocation {
  const UserLocation({required this.exact, required this.approximate, required this.geohash});

  factory UserLocation.from({required double latitude, required double longitude}) {
    final approximate = LocationService.approximate(latitude, longitude);
    return UserLocation(
      exact: GeoPoint(latitude, longitude),
      approximate: approximate,
      geohash: GeoFirePoint(approximate).geohash,
    );
  }

  final GeoPoint exact;
  final GeoPoint approximate;
  final String geohash;
}

/// Reads the device position and prepares it for storage.
class LocationService {
  /// Decimal places kept in the public position: two places is about 1.1 km.
  static const _publicPrecision = 100.0;

  /// Rounds a position so the public profile never holds the exact location.
  static GeoPoint approximate(double latitude, double longitude) => GeoPoint(
    (latitude * _publicPrecision).round() / _publicPrecision,
    (longitude * _publicPrecision).round() / _publicPrecision,
  );

  /// Distance between two points in kilometres.
  static double distanceKm(GeoPoint a, GeoPoint b) =>
      GeoFirePoint(a).distanceBetweenInKm(geopoint: b);

  /// Asks for permission if needed and returns the current position.
  ///
  /// Throws a [LocationFailure] when the position cannot be read.
  Future<UserLocation> currentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure(LocationFailureReason.serviceDisabled);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure(LocationFailureReason.permissionDeniedForever);
    }
    if (permission == LocationPermission.denied) {
      throw const LocationFailure(LocationFailureReason.permissionDenied);
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return UserLocation.from(latitude: position.latitude, longitude: position.longitude);
    } on Exception {
      throw const LocationFailure(LocationFailureReason.unavailable);
    }
  }

  /// Opens the app's page in system settings (after a permanent denial).
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  /// Opens the device location settings (when services are off).
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}
