import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/design_preview/presentation/design_preview_screen.dart';

/// Route paths of the PairUp app.
abstract final class Routes {
  static const designPreview = '/';
}

/// App router. The real routes and auth/onboarding redirects arrive in task 3.1.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Routes.designPreview,
    routes: [
      GoRoute(
        path: Routes.designPreview,
        builder: (context, state) => const DesignPreviewScreen(),
      ),
    ],
  );
});
