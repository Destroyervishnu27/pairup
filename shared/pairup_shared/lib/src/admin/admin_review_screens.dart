import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/moderation.dart';
import '../providers/admin_providers.dart';
import '../providers/repository_providers.dart';
import '../providers/session_providers.dart';
import '../theme/pairup_colors.dart';
import '../theme/pairup_text_styles.dart';
import '../widgets/state_views.dart';
import 'admin_strings.dart';
import 'admin_user_detail_screen.dart';
import 'admin_widgets.dart';

/// Pending selfie verification requests: compare the selfie with the profile
/// photo, then approve (gives the verified badge) or reject.
class AdminVerificationsScreen extends ConsumerWidget {
  const AdminVerificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requests = ref.watch(pendingVerificationsProvider);
    final canModerate = ref.watch(adminRoleProvider).value?.canModerate ?? false;

    return _QueueLayout(
      title: AdminStrings.verifications,
      child: requests.when(
        loading: () => const LoadingView(),
        error: (_, _) => const ErrorView(message: AdminStrings.verificationsError),
        data: (list) => list.isEmpty
            ? const EmptyView(
                title: AdminStrings.verificationsEmpty,
                icon: Icons.verified_outlined,
              )
            : _QueueList(
                itemCount: list.length,
                itemBuilder: (index) =>
                    _VerificationCard(request: list[index], canModerate: canModerate),
              ),
      ),
    );
  }
}

class _VerificationCard extends ConsumerWidget {
  const _VerificationCard({required this.request, required this.canModerate});

  final Verification request;
  final bool canModerate;

  Future<void> _decide(BuildContext context, WidgetRef ref, {required bool approved}) async {
    final moderatorId = ref.read(currentUidProvider);
    if (moderatorId == null) return;
    await runAdminAction(
      context,
      () => ref
          .read(adminRepositoryProvider)
          .decideVerification(request.uid, approved: approved, handledBy: moderatorId),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProfileProvider(request.uid)).value;

    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _UserLink(uid: request.uid, name: user?.name, createdAt: request.createdAt),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _LabelledImage(label: AdminStrings.selfie, url: request.selfieUrl)),
              const SizedBox(width: 12),
              Expanded(
                child: _LabelledImage(label: AdminStrings.profilePhoto, url: user?.primaryPhoto),
              ),
            ],
          ),
          if (canModerate) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: [
                AdminActionButton(
                  label: AdminStrings.approve,
                  color: PairUpColors.success,
                  filled: true,
                  onPressed: () => _decide(context, ref, approved: true),
                ),
                AdminActionButton(
                  label: AdminStrings.reject,
                  color: PairUpColors.error,
                  onPressed: () => _decide(context, ref, approved: false),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Photos SafeSearch flagged: approve to put a photo back on the profile, or
/// remove it for good.
class AdminPhotoReviewScreen extends ConsumerWidget {
  const AdminPhotoReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews = ref.watch(pendingPhotoReviewsProvider);
    final canModerate = ref.watch(adminRoleProvider).value?.canModerate ?? false;

    return _QueueLayout(
      title: AdminStrings.photoReview,
      child: reviews.when(
        loading: () => const LoadingView(),
        error: (_, _) => const ErrorView(message: AdminStrings.photoReviewError),
        data: (list) => list.isEmpty
            ? const EmptyView(
                title: AdminStrings.photoReviewEmpty,
                icon: Icons.photo_library_outlined,
              )
            : _QueueList(
                itemCount: list.length,
                itemBuilder: (index) =>
                    _PhotoReviewCard(review: list[index], canModerate: canModerate),
              ),
      ),
    );
  }
}

class _PhotoReviewCard extends ConsumerWidget {
  const _PhotoReviewCard({required this.review, required this.canModerate});

  final PhotoReview review;
  final bool canModerate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProfileProvider(review.uid)).value;
    final moderatorId = ref.watch(currentUidProvider);
    final admin = ref.read(adminRepositoryProvider);

    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _UserLink(uid: review.uid, name: user?.name, createdAt: review.createdAt),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: _LabelledImage(label: AdminStrings.flaggedSignals(review), url: review.photoUrl),
          ),
          if (canModerate && moderatorId != null) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: [
                AdminActionButton(
                  label: AdminStrings.approve,
                  color: PairUpColors.success,
                  filled: true,
                  onPressed: () => runAdminAction(
                    context,
                    () => admin.approvePhoto(review, handledBy: moderatorId),
                  ),
                ),
                AdminActionButton(
                  label: AdminStrings.remove,
                  color: PairUpColors.error,
                  onPressed: () => runAdminAction(
                    context,
                    () => admin.removePhoto(review, handledBy: moderatorId),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _QueueLayout extends StatelessWidget {
  const _QueueLayout({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: AdminPageHeader(title: title),
        ),
        Expanded(child: child),
      ],
    );
  }
}

class _QueueList extends StatelessWidget {
  const _QueueList({required this.itemCount, required this.itemBuilder});

  final int itemCount;
  final Widget Function(int index) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, index) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: itemBuilder(index),
        ),
      ),
    );
  }
}

/// The user's name and how long ago the item was created; opens their profile.
class _UserLink extends StatelessWidget {
  const _UserLink({required this.uid, required this.name, required this.createdAt});

  final String uid;
  final String? name;
  final DateTime? createdAt;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => AdminUserDetailScreen(uid: uid))),
      child: Row(
        children: [
          Expanded(
            child: Text(name ?? uid, style: PairUpTextStyles.title.copyWith(fontSize: 16)),
          ),
          Text(AdminStrings.ago(createdAt), style: PairUpTextStyles.caption),
          const Icon(Icons.chevron_right_rounded, color: PairUpColors.muted),
        ],
      ),
    );
  }
}

class _LabelledImage extends StatelessWidget {
  const _LabelledImage({required this.label, required this.url});

  final String label;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 4 / 5,
            child: imageUrl == null || imageUrl.isEmpty
                ? const ColoredBox(
                    color: PairUpColors.tint,
                    child: Icon(Icons.image_not_supported_outlined, color: PairUpColors.muted),
                  )
                : CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => const ColoredBox(color: PairUpColors.tint),
                    errorWidget: (_, _, _) => const ColoredBox(color: PairUpColors.tint),
                  ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: PairUpTextStyles.caption),
      ],
    );
  }
}
