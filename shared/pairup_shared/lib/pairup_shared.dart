/// Shared code for the PairUp apps: models, services, providers, theme,
/// widgets and the admin screens reused by admin mobile and admin web.
///
/// Export the public API of each folder under `src/` from this file.
library;

// Models — src/models/
export 'src/models/admin_settings.dart';
export 'src/models/app_user.dart';
export 'src/models/block.dart';
export 'src/models/daily_stats.dart';
export 'src/models/match.dart';
export 'src/models/message.dart';
export 'src/models/moderation.dart';
export 'src/models/private_profile.dart';
export 'src/models/report.dart';
export 'src/models/swipe.dart';

// Services and repositories — src/services/
export 'src/services/account_repository.dart';
export 'src/services/admin_repository.dart';
export 'src/services/auth_repository.dart';
export 'src/services/block_repository.dart';
export 'src/services/chat_repository.dart';
export 'src/services/discovery_repository.dart';
export 'src/services/firestore_paths.dart';
export 'src/services/location_service.dart';
export 'src/services/match_repository.dart';
export 'src/services/report_repository.dart';
export 'src/services/storage_repository.dart';
export 'src/services/swipe_repository.dart';
export 'src/services/user_repository.dart';

// Riverpod providers — src/providers/
export 'src/providers/admin_providers.dart';
export 'src/providers/firebase_providers.dart';
export 'src/providers/repository_providers.dart';
export 'src/providers/session_providers.dart';

// Theme — src/theme/
export 'src/theme/pairup_colors.dart';
export 'src/theme/pairup_text_styles.dart';
export 'src/theme/pairup_theme.dart';

// Widgets — src/widgets/
export 'src/widgets/gradient_background.dart';
export 'src/widgets/pairup_avatar.dart';
export 'src/widgets/pairup_chip.dart';
export 'src/widgets/pairup_gradient_button.dart';
export 'src/widgets/pairup_logo.dart';
export 'src/widgets/pairup_outline_button.dart';
export 'src/widgets/profile_card.dart';
export 'src/widgets/state_views.dart';

// Shared admin screens — src/admin/
export 'src/admin/admin_dashboard_screen.dart';
export 'src/admin/admin_login_screen.dart';
export 'src/admin/admin_reports_screen.dart';
export 'src/admin/admin_review_screens.dart';
export 'src/admin/admin_strings.dart';
export 'src/admin/admin_user_detail_screen.dart';
export 'src/admin/admin_users_screen.dart';
export 'src/admin/admin_widgets.dart';

// Utilities — src/utils/
export 'src/utils/app_version.dart';
export 'src/utils/converters.dart';
export 'src/utils/match_id.dart';
