import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../services/account_repository.dart';
import '../services/admin_repository.dart';
import '../services/auth_repository.dart';
import '../services/block_repository.dart';
import '../services/chat_repository.dart';
import '../services/discovery_repository.dart';
import '../services/location_service.dart';
import '../services/match_repository.dart';
import '../services/report_repository.dart';
import '../services/storage_repository.dart';
import '../services/swipe_repository.dart';
import '../services/user_repository.dart';
import 'firebase_providers.dart';

part 'repository_providers.g.dart';

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => AuthRepository(ref.watch(firebaseAuthProvider));

@Riverpod(keepAlive: true)
UserRepository userRepository(Ref ref) => UserRepository(ref.watch(firestoreProvider));

@Riverpod(keepAlive: true)
SwipeRepository swipeRepository(Ref ref) => SwipeRepository(ref.watch(firestoreProvider));

@Riverpod(keepAlive: true)
MatchRepository matchRepository(Ref ref) => MatchRepository(ref.watch(firestoreProvider));

@Riverpod(keepAlive: true)
ChatRepository chatRepository(Ref ref) => ChatRepository(ref.watch(firestoreProvider));

@Riverpod(keepAlive: true)
ReportRepository reportRepository(Ref ref) => ReportRepository(ref.watch(firestoreProvider));

@Riverpod(keepAlive: true)
BlockRepository blockRepository(Ref ref) => BlockRepository(ref.watch(firestoreProvider));

@Riverpod(keepAlive: true)
StorageRepository storageRepository(Ref ref) =>
    StorageRepository(ref.watch(firebaseStorageProvider));

@Riverpod(keepAlive: true)
AdminRepository adminRepository(Ref ref) => AdminRepository(
  ref.watch(firestoreProvider),
  ref.watch(firebaseFunctionsProvider),
  ref.watch(firebaseStorageProvider),
);

@Riverpod(keepAlive: true)
LocationService locationService(Ref ref) => LocationService();

@Riverpod(keepAlive: true)
DiscoveryRepository discoveryRepository(Ref ref) =>
    DiscoveryRepository(ref.watch(firestoreProvider));

@Riverpod(keepAlive: true)
AccountRepository accountRepository(Ref ref) =>
    AccountRepository(ref.watch(firebaseFunctionsProvider));
