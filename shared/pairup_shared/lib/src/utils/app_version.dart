/// Compares dotted version numbers such as `1.4.0` for the app version gate.
abstract final class AppVersion {
  /// The numeric parts of [version]; a build suffix (`+7`) and anything that is
  /// not a number count as nothing.
  static List<int> _parts(String version) => [
    for (final part in version.split('+').first.split('.')) int.tryParse(part.trim()) ?? 0,
  ];

  /// Whether [current] is older than [minimum].
  ///
  /// An empty [minimum] means there is no gate, so nothing is ever below it.
  static bool isBelow(String current, String minimum) {
    if (minimum.trim().isEmpty) return false;
    final a = _parts(current);
    final b = _parts(minimum);
    final length = a.length > b.length ? a.length : b.length;
    for (var i = 0; i < length; i++) {
      final left = i < a.length ? a[i] : 0;
      final right = i < b.length ? b[i] : 0;
      if (left != right) return left < right;
    }
    return false;
  }
}
