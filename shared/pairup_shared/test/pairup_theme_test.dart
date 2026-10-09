import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_shared/pairup_shared.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PairUpTheme.light', () {
    late ThemeData theme;

    setUp(() => theme = PairUpTheme.light());

    test('uses the brand colours', () {
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.primary, PairUpColors.primary);
      expect(theme.colorScheme.secondary, PairUpColors.secondary);
      expect(theme.colorScheme.error, PairUpColors.error);
      expect(theme.scaffoldBackgroundColor, PairUpColors.background);
    });

    test('uses Poppins in ink', () {
      expect(theme.textTheme.bodyMedium?.fontFamily, contains('Poppins'));
      expect(theme.textTheme.bodyMedium?.color, PairUpColors.ink);
    });

    test('shapes cards and inputs to the spec', () {
      final card = theme.cardTheme.shape! as RoundedRectangleBorder;
      expect(card.borderRadius, BorderRadius.circular(18));

      final focused = theme.inputDecorationTheme.focusedBorder! as OutlineInputBorder;
      expect(focused.borderRadius, BorderRadius.circular(14));
      expect(focused.borderSide.color, PairUpColors.primary);
    });

    testWidgets('builds a screen with pill buttons 48 high', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Center(child: FilledButton(onPressed: () {}, child: const Text('Next'))),
          ),
        ),
      );

      expect(tester.getSize(find.byType(FilledButton)).height, 48);
      final material = tester.widget<Material>(
        find.descendant(of: find.byType(FilledButton), matching: find.byType(Material)),
      );
      expect(material.shape, RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)));
    });
  });

  test('brandGradient runs pink to violet, top-left to bottom-right', () {
    const gradient = PairUpColors.brandGradient;
    expect(gradient.colors, [PairUpColors.primary, PairUpColors.secondary]);
    expect(gradient.begin, Alignment.topLeft);
    expect(gradient.end, Alignment.bottomRight);
  });
}
