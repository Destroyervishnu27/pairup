import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/strings.dart';
import '../../safety/presentation/safety_actions.dart';

/// Another user's full profile: photo carousel, bio, interests and distance.
class ProfileDetailScreen extends ConsumerWidget {
  const ProfileDetailScreen({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider(uid));

    return Scaffold(
      body: profile.when(
        loading: () => const LoadingView(),
        error: (_, _) => ErrorView(
          message: Strings.profileLoadError,
          retryLabel: Strings.tryAgain,
          onRetry: () => ref.invalidate(userProfileProvider(uid)),
        ),
        data: (user) {
          if (user == null || user.isBanned) {
            return const SafeArea(
              child: EmptyView(
                title: Strings.profileUnavailable,
                icon: Icons.person_off_outlined,
              ),
            );
          }
          return _ProfileBody(user: user, viewer: ref.watch(currentUserProfileProvider).value);
        },
      ),
    );
  }
}

enum _ProfileAction { report, block }

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.user, required this.viewer});

  final AppUser user;
  final AppUser? viewer;

  /// Rounded distance from the viewer, or null when either has no location.
  String? get _distanceLabel {
    final from = viewer?.geopoint;
    final to = user.geopoint;
    if (from == null || to == null || viewer?.id == user.id) return null;
    final km = LocationService.distanceKm(from, to);
    return Strings.kmAway(km < 1 ? 1 : km.round());
  }

  static double _headerHeight(Size screen) {
    final portrait = screen.width * 1.2;
    final limit = screen.height * 0.6;
    return portrait < limit ? portrait : limit;
  }

  Future<void> _onAction(BuildContext context, WidgetRef ref, _ProfileAction action) async {
    switch (action) {
      case _ProfileAction.report:
        await showReportSheet(context, reportedId: user.id);
      case _ProfileAction.block:
        final navigator = Navigator.of(context);
        final blocked = await confirmAndBlock(context, ref, blockedId: user.id, name: user.name);
        // A blocked profile is gone for this user; leave it.
        if (blocked && navigator.canPop()) navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOwnProfile = viewer?.id == user.id;
    final details = [
      if (user.job != null && user.job!.isNotEmpty) user.job!,
      if (user.city != null && user.city!.isNotEmpty) user.city!,
      ?_distanceLabel,
    ].join(' · ');

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          // Portrait photo header, but never so tall that it hides the details
          // on wide or short screens.
          expandedHeight: _headerHeight(MediaQuery.sizeOf(context)),
          actions: [
            if (!isOwnProfile)
              PopupMenuButton<_ProfileAction>(
                tooltip: Strings.more,
                onSelected: (action) => _onAction(context, ref, action),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: _ProfileAction.report, child: Text(Strings.report)),
                  PopupMenuItem(value: _ProfileAction.block, child: Text(Strings.block)),
                ],
              ),
          ],
          flexibleSpace: FlexibleSpaceBar(background: _PhotoCarousel(photos: user.photos)),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          sliver: SliverList.list(
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text('${user.name}, ${user.age}', style: PairUpTextStyles.heading),
                  ),
                  if (user.isVerified) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.verified_rounded, color: PairUpColors.secondary),
                  ],
                ],
              ),
              if (details.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(details, style: PairUpTextStyles.bodyMuted),
              ],
              if (user.bio.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(Strings.aboutSection.toUpperCase(), style: PairUpTextStyles.overline),
                const SizedBox(height: 8),
                Text(user.bio, style: PairUpTextStyles.body),
              ],
              if (user.interests.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(Strings.interestsLabel.toUpperCase(), style: PairUpTextStyles.overline),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final interest in user.interests) PairUpChip(label: interest)],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Swipeable photos with a page indicator.
class _PhotoCarousel extends StatefulWidget {
  const _PhotoCarousel({required this.photos});

  final List<String> photos;

  @override
  State<_PhotoCarousel> createState() => _PhotoCarouselState();
}

class _PhotoCarouselState extends State<_PhotoCarousel> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    if (photos.isEmpty) return const GradientBackground();

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: photos.length,
          onPageChanged: (page) => setState(() => _page = page),
          itemBuilder: (_, index) => CachedNetworkImage(
            imageUrl: photos[index],
            fit: BoxFit.cover,
            placeholder: (_, _) => const ColoredBox(color: PairUpColors.tint),
            errorWidget: (_, _, _) => const GradientBackground(),
          ),
        ),
        if (photos.length > 1)
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < photos.length; i++)
                  Container(
                    width: i == _page ? 18 : 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: PairUpColors.onBrand.withValues(alpha: i == _page ? 1 : 0.5),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
