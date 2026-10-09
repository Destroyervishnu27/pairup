import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

/// Converts a Firestore [Timestamp] to a [DateTime] and back.
///
/// Also accepts epoch milliseconds and ISO-8601 strings, so models can be built
/// from plain JSON (callable Function results, tests).
class TimestampConverter implements JsonConverter<DateTime, Object> {
  const TimestampConverter();

  @override
  DateTime fromJson(Object json) => switch (json) {
    Timestamp() => json.toDate(),
    DateTime() => json,
    int() => DateTime.fromMillisecondsSinceEpoch(json),
    String() => DateTime.parse(json),
    _ => throw ArgumentError.value(json, 'json', 'Cannot convert to DateTime'),
  };

  @override
  Object toJson(DateTime object) => Timestamp.fromDate(object);
}

/// Passes a Firestore [GeoPoint] through unchanged; json_serializable needs a
/// converter for types it does not know.
class GeoPointConverter implements JsonConverter<GeoPoint, Object> {
  const GeoPointConverter();

  @override
  GeoPoint fromJson(Object json) => switch (json) {
    GeoPoint() => json,
    {'latitude': final num latitude, 'longitude': final num longitude} => GeoPoint(
      latitude.toDouble(),
      longitude.toDouble(),
    ),
    _ => throw ArgumentError.value(json, 'json', 'Cannot convert to GeoPoint'),
  };

  @override
  Object toJson(GeoPoint object) => object;
}
