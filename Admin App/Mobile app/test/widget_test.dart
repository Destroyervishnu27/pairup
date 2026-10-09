import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_admin_mobile/app/app.dart';
import 'package:pairup_admin_mobile/app/strings.dart';

void main() {
  testWidgets('app starts and shows the app name', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PairUpAdminApp()));

    expect(find.text(Strings.appName), findsOneWidget);
  });
}
