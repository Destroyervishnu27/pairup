import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_shared/pairup_shared.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) {
    return tester.pumpWidget(
      MaterialApp(
        theme: PairUpTheme.light(),
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  group('PairUpLogo', () {
    testWidgets('paints the mark at the requested size', (tester) async {
      await pump(tester, const PairUpLogo(size: 80));

      final paint = find.descendant(
        of: find.byType(PairUpLogo),
        matching: find.byType(CustomPaint),
      );
      expect(tester.getSize(paint), const Size.square(80));
      expect(find.text('Pair'), findsNothing);
    });

    testWidgets('shows the wordmark when asked', (tester) async {
      await pump(tester, const PairUpLogo(showWordmark: true));

      expect(find.text('Pair'), findsOneWidget);
      expect(find.text('Up'), findsOneWidget);
    });
  });

  group('PairUpGradientButton', () {
    testWidgets('calls onPressed when tapped', (tester) async {
      var taps = 0;
      await pump(tester, PairUpGradientButton(label: 'Next', onPressed: () => taps++));

      await tester.tap(find.text('Next'));
      expect(taps, 1);
      expect(tester.getSize(find.byType(PairUpGradientButton)).height, 48);
    });

    testWidgets('shows a spinner and ignores taps while loading', (tester) async {
      var taps = 0;
      await pump(
        tester,
        PairUpGradientButton(label: 'Next', onPressed: () => taps++, isLoading: true),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Next'), findsNothing);
      await tester.tap(find.byType(PairUpGradientButton));
      expect(taps, 0);
    });

    testWidgets('ignores taps when disabled', (tester) async {
      await pump(tester, const PairUpGradientButton(label: 'Next', onPressed: null));

      await tester.tap(find.text('Next'));
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('PairUpOutlineButton calls onPressed', (tester) async {
    var taps = 0;
    await pump(tester, PairUpOutlineButton(label: 'Keep swiping', onPressed: () => taps++));

    await tester.tap(find.text('Keep swiping'));
    expect(taps, 1);
  });

  group('PairUpAvatar', () {
    testWidgets('falls back to the first letter of the name', (tester) async {
      await pump(tester, const PairUpAvatar(name: 'aanya', size: 60));

      expect(find.text('A'), findsOneWidget);
      expect(tester.getSize(find.byType(PairUpAvatar)), const Size.square(60));
    });

    testWidgets('shows a question mark without a name', (tester) async {
      await pump(tester, const PairUpAvatar());

      expect(find.text('?'), findsOneWidget);
    });

    testWidgets('the ring makes the avatar larger than the photo', (tester) async {
      await pump(tester, const PairUpAvatar(name: 'Riya', size: 60, showRing: true));

      expect(tester.getSize(find.byType(PairUpAvatar)).width, greaterThan(60));
    });
  });

  testWidgets('PairUpChip toggles through onTap', (tester) async {
    var taps = 0;
    await pump(tester, PairUpChip(label: 'Travel', onTap: () => taps++));

    await tester.tap(find.text('Travel'));
    expect(taps, 1);
  });

  group('state views', () {
    testWidgets('LoadingView shows a spinner and message', (tester) async {
      await pump(tester, const LoadingView(message: 'Finding people'));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Finding people'), findsOneWidget);
    });

    testWidgets('ErrorView retries', (tester) async {
      var retries = 0;
      await pump(tester, ErrorView(message: 'Something went wrong', onRetry: () => retries++));

      expect(find.text('Something went wrong'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      expect(retries, 1);
    });

    testWidgets('ErrorView hides the button without onRetry', (tester) async {
      await pump(tester, const ErrorView(message: 'Something went wrong'));

      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('EmptyView shows title, message and action', (tester) async {
      var actions = 0;
      await pump(
        tester,
        EmptyView(
          title: 'Out of people nearby',
          message: 'Widen your distance',
          actionLabel: 'Open filters',
          onAction: () => actions++,
        ),
      );

      expect(find.text('Out of people nearby'), findsOneWidget);
      expect(find.text('Widen your distance'), findsOneWidget);
      await tester.tap(find.text('Open filters'));
      expect(actions, 1);
    });
  });
}
