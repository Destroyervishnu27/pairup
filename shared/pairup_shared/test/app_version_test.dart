import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_shared/pairup_shared.dart';

void main() {
  group('AppVersion.isBelow', () {
    test('an empty minimum means no gate', () {
      expect(AppVersion.isBelow('1.0.0', ''), isFalse);
      expect(AppVersion.isBelow('0.0.1', '  '), isFalse);
    });

    test('compares each part as a number, not as text', () {
      expect(AppVersion.isBelow('1.0.0', '1.0.1'), isTrue);
      expect(AppVersion.isBelow('1.9.0', '1.10.0'), isTrue);
      expect(AppVersion.isBelow('2.0.0', '1.10.0'), isFalse);
      expect(AppVersion.isBelow('1.2.3', '1.2.3'), isFalse);
    });

    test('treats missing parts as zero and ignores the build number', () {
      expect(AppVersion.isBelow('1.2', '1.2.0'), isFalse);
      expect(AppVersion.isBelow('1.2', '1.2.1'), isTrue);
      expect(AppVersion.isBelow('1.2.0+7', '1.2.0'), isFalse);
    });
  });
}
