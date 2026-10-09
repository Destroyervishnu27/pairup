import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_app/app/app.dart';
import 'package:pairup_app/app/strings.dart';
import 'package:pairup_shared/pairup_shared.dart';

void main() {
  testWidgets('app starts on the design preview with the PairUp theme', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PairUpApp()));
    await tester.pump();

    expect(find.text(Strings.designPreviewTitle), findsOneWidget);
    expect(find.byType(PairUpLogo), findsWidgets);

    final theme = Theme.of(tester.element(find.byType(Scaffold)));
    expect(theme.colorScheme.primary, PairUpColors.primary);
    expect(theme.scaffoldBackgroundColor, PairUpColors.background);
  });
}
