// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The last seven days of totals, oldest first.

@ProviderFor(dailyStats)
final dailyStatsProvider = DailyStatsProvider._();

/// The last seven days of totals, oldest first.

final class DailyStatsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DailyStats>>,
          List<DailyStats>,
          Stream<List<DailyStats>>
        >
    with $FutureModifier<List<DailyStats>>, $StreamProvider<List<DailyStats>> {
  /// The last seven days of totals, oldest first.
  DailyStatsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyStatsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyStatsHash();

  @$internal
  @override
  $StreamProviderElement<List<DailyStats>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<DailyStats>> create(Ref ref) {
    return dailyStats(ref);
  }
}

String _$dailyStatsHash() => r'e1f4f242957dd75c13d8f7e821e0b1011284d88b';

@ProviderFor(dashboardSummary)
final dashboardSummaryProvider = DashboardSummaryProvider._();

final class DashboardSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<DashboardSummary>,
          DashboardSummary,
          FutureOr<DashboardSummary>
        >
    with $FutureModifier<DashboardSummary>, $FutureProvider<DashboardSummary> {
  DashboardSummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dashboardSummaryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dashboardSummaryHash();

  @$internal
  @override
  $FutureProviderElement<DashboardSummary> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<DashboardSummary> create(Ref ref) {
    return dashboardSummary(ref);
  }
}

String _$dashboardSummaryHash() => r'2f6be45fd07a5804e2e85b58ea91f51eee616d22';

@ProviderFor(recentReports)
final recentReportsProvider = RecentReportsProvider._();

final class RecentReportsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Report>>,
          List<Report>,
          Stream<List<Report>>
        >
    with $FutureModifier<List<Report>>, $StreamProvider<List<Report>> {
  RecentReportsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentReportsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentReportsHash();

  @$internal
  @override
  $StreamProviderElement<List<Report>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Report>> create(Ref ref) {
    return recentReports(ref);
  }
}

String _$recentReportsHash() => r'e6e9a0a357809b12d58b7dea92f5f453049287cc';

@ProviderFor(reportsByStatus)
final reportsByStatusProvider = ReportsByStatusFamily._();

final class ReportsByStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Report>>,
          List<Report>,
          Stream<List<Report>>
        >
    with $FutureModifier<List<Report>>, $StreamProvider<List<Report>> {
  ReportsByStatusProvider._({
    required ReportsByStatusFamily super.from,
    required ReportStatus super.argument,
  }) : super(
         retry: null,
         name: r'reportsByStatusProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reportsByStatusHash();

  @override
  String toString() {
    return r'reportsByStatusProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Report>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Report>> create(Ref ref) {
    final argument = this.argument as ReportStatus;
    return reportsByStatus(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ReportsByStatusProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reportsByStatusHash() => r'a6f6acfb01bb72ec26c3de1d820e8a43ee8bb98e';

final class ReportsByStatusFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Report>>, ReportStatus> {
  ReportsByStatusFamily._()
    : super(
        retry: null,
        name: r'reportsByStatusProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ReportsByStatusProvider call(ReportStatus status) =>
      ReportsByStatusProvider._(argument: status, from: this);

  @override
  String toString() => r'reportsByStatusProvider';
}

/// Newest users, for the admin Users list.

@ProviderFor(adminUsers)
final adminUsersProvider = AdminUsersProvider._();

/// Newest users, for the admin Users list.

final class AdminUsersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AppUser>>,
          List<AppUser>,
          Stream<List<AppUser>>
        >
    with $FutureModifier<List<AppUser>>, $StreamProvider<List<AppUser>> {
  /// Newest users, for the admin Users list.
  AdminUsersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminUsersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminUsersHash();

  @$internal
  @override
  $StreamProviderElement<List<AppUser>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<AppUser>> create(Ref ref) {
    return adminUsers(ref);
  }
}

String _$adminUsersHash() => r'675ef0d96222936d41e6a98df81fc9c4daa7fad6';

@ProviderFor(adminUserSearch)
final adminUserSearchProvider = AdminUserSearchFamily._();

final class AdminUserSearchProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AppUser>>,
          List<AppUser>,
          FutureOr<List<AppUser>>
        >
    with $FutureModifier<List<AppUser>>, $FutureProvider<List<AppUser>> {
  AdminUserSearchProvider._({
    required AdminUserSearchFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'adminUserSearchProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$adminUserSearchHash();

  @override
  String toString() {
    return r'adminUserSearchProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<AppUser>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AppUser>> create(Ref ref) {
    final argument = this.argument as String;
    return adminUserSearch(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AdminUserSearchProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$adminUserSearchHash() => r'e5838450c5460e49bd485f7664be117e2644eb89';

final class AdminUserSearchFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<AppUser>>, String> {
  AdminUserSearchFamily._()
    : super(
        retry: null,
        name: r'adminUserSearchProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AdminUserSearchProvider call(String query) =>
      AdminUserSearchProvider._(argument: query, from: this);

  @override
  String toString() => r'adminUserSearchProvider';
}

@ProviderFor(pendingPhotoReviews)
final pendingPhotoReviewsProvider = PendingPhotoReviewsProvider._();

final class PendingPhotoReviewsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PhotoReview>>,
          List<PhotoReview>,
          Stream<List<PhotoReview>>
        >
    with
        $FutureModifier<List<PhotoReview>>,
        $StreamProvider<List<PhotoReview>> {
  PendingPhotoReviewsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingPhotoReviewsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingPhotoReviewsHash();

  @$internal
  @override
  $StreamProviderElement<List<PhotoReview>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<PhotoReview>> create(Ref ref) {
    return pendingPhotoReviews(ref);
  }
}

String _$pendingPhotoReviewsHash() =>
    r'5500a93551f7ad582a4aebded6f2ff83ad73d16a';

@ProviderFor(pendingVerifications)
final pendingVerificationsProvider = PendingVerificationsProvider._();

final class PendingVerificationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Verification>>,
          List<Verification>,
          Stream<List<Verification>>
        >
    with
        $FutureModifier<List<Verification>>,
        $StreamProvider<List<Verification>> {
  PendingVerificationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingVerificationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingVerificationsHash();

  @$internal
  @override
  $StreamProviderElement<List<Verification>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Verification>> create(Ref ref) {
    return pendingVerifications(ref);
  }
}

String _$pendingVerificationsHash() =>
    r'10989aaaba0429f72c1afccc597309d6f2b7b1dc';

@ProviderFor(adminAccounts)
final adminAccountsProvider = AdminAccountsProvider._();

final class AdminAccountsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AdminAccount>>,
          List<AdminAccount>,
          FutureOr<List<AdminAccount>>
        >
    with
        $FutureModifier<List<AdminAccount>>,
        $FutureProvider<List<AdminAccount>> {
  AdminAccountsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminAccountsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminAccountsHash();

  @$internal
  @override
  $FutureProviderElement<List<AdminAccount>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AdminAccount>> create(Ref ref) {
    return adminAccounts(ref);
  }
}

String _$adminAccountsHash() => r'3e5c430e17d9a38f5885bd99a93ffcaa0bec40ca';
