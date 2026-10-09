import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin_settings.freezed.dart';
part 'admin_settings.g.dart';

/// App-wide settings stored at `adminSettings/app`, edited from the admin web panel.
@freezed
abstract class AdminSettings with _$AdminSettings {
  const factory AdminSettings({
    /// Likes a free user may send per 24 hours; enforced by the swipe Function.
    @Default(50) int dailyLikeLimit,
    @Default(18) int minAge,
    @Default(<String>[]) List<String> bannedWords,

    /// Oldest app version allowed to run, e.g. "1.0.0". Empty means no gate.
    @Default('') String minAppVersion,
  }) = _AdminSettings;

  factory AdminSettings.fromJson(Map<String, dynamic> json) => _$AdminSettingsFromJson(json);

  /// Document id of the single settings document.
  static const docId = 'app';
}
