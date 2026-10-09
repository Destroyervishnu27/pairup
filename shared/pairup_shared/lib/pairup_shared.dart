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
export 'src/models/private_profile.dart';
export 'src/models/report.dart';
export 'src/models/swipe.dart';

// Services and repositories — src/services/

// Riverpod providers — src/providers/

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
export 'src/widgets/state_views.dart';

// Shared admin screens — src/admin/

// Utilities — src/utils/
export 'src/utils/converters.dart';
export 'src/utils/match_id.dart';
