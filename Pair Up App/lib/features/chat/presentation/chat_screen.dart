import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/router.dart';
import '../../../app/strings.dart';
import '../../../app/time_format.dart';
import '../../matches/application/matches_providers.dart';
import '../../safety/presentation/safety_actions.dart';
import '../application/chat_providers.dart';

enum _ChatAction { viewProfile, deleteChat, unmatch, report, block }

/// Real-time 1:1 chat with read receipts and a typing indicator.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.matchId});

  final String matchId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  /// Someone counts as online if they were active this recently.
  static const _onlineWindow = Duration(minutes: 5);

  String get _matchId => widget.matchId;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_loadOlderWhenNearTop);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _input.dispose();
    super.dispose();
  }

  void _loadOlderWhenNearTop() {
    // The list is reversed, so the oldest messages are at the far end.
    if (_scroll.position.pixels < _scroll.position.maxScrollExtent - 200) return;
    final loaded = ref.read(messagesProvider(_matchId)).value?.length ?? 0;
    final limit = ref.read(chatPageLimitProvider(_matchId));
    if (loaded >= limit) ref.read(chatPageLimitProvider(_matchId).notifier).loadMore();
  }

  Future<void> _send() async {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    _input.clear();
    setState(() {});

    final sent = await ref.read(chatActionsProvider).send(_matchId, text);
    if (!sent && mounted) {
      _input.text = text;
      messenger.showSnackBar(const SnackBar(content: Text(Strings.messageNotSent)));
    }
  }

  Future<void> _onAction(_ChatAction action, AppUser other) async {
    final navigator = Navigator.of(context);
    switch (action) {
      case _ChatAction.viewProfile:
        await context.push(Routes.userDetail(other.id));
      case _ChatAction.deleteChat:
        await _deleteChat(other.name);
      case _ChatAction.report:
        await showReportSheet(context, reportedId: other.id, matchId: _matchId);
      case _ChatAction.unmatch:
        final done = await confirmAndUnmatch(context, ref, matchId: _matchId, name: other.name);
        if (done && navigator.canPop()) navigator.pop();
      case _ChatAction.block:
        final done = await confirmAndBlock(context, ref, blockedId: other.id, name: other.name);
        if (done && navigator.canPop()) navigator.pop();
    }
  }

  Future<void> _deleteChat(String name) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await _confirm(
      title: Strings.deleteChatTitle,
      message: Strings.deleteChatMessage(name),
      action: Strings.delete,
    );
    if (!confirmed) return;

    final done = await ref.read(chatActionsProvider).deleteChat(_matchId);
    messenger.showSnackBar(
      SnackBar(content: Text(done ? Strings.chatDeleted : Strings.deleteFailed)),
    );
    if (done && navigator.canPop()) navigator.pop();
  }

  /// Long-press options for one message.
  Future<void> _onMessageLongPress(Message message, String uid) async {
    final canDeleteForEveryone = message.canDeleteForEveryone(uid);
    final choice = await showModalBottomSheet<_MessageAction>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text(Strings.deleteForMe),
              onTap: () => Navigator.of(context).pop(_MessageAction.deleteForMe),
            ),
            if (canDeleteForEveryone)
              ListTile(
                leading: const Icon(Icons.delete_forever_outlined, color: PairUpColors.error),
                title: Text(
                  Strings.deleteForEveryone,
                  style: PairUpTextStyles.body.copyWith(color: PairUpColors.error),
                ),
                onTap: () => Navigator.of(context).pop(_MessageAction.deleteForEveryone),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(chatActionsProvider);
    bool done;
    switch (choice) {
      case _MessageAction.deleteForMe:
        done = await actions.deleteForMe(_matchId, message);
      case _MessageAction.deleteForEveryone:
        final confirmed = await _confirm(
          title: Strings.deleteForEveryoneTitle,
          message: Strings.deleteForEveryoneMessage,
          action: Strings.delete,
        );
        if (!confirmed) return;
        done = await actions.deleteForEveryone(_matchId, message);
    }
    if (!done) messenger.showSnackBar(const SnackBar(content: Text(Strings.deleteFailed)));
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(Strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: PairUpColors.error),
            child: Text(action),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(currentUidProvider);
    final matchState = ref.watch(matchProvider(_matchId));
    final match = matchState.value;
    final messages = ref.watch(messagesProvider(_matchId));
    final otherUid = uid == null ? null : match?.otherUid(uid);
    final other = otherUid == null || otherUid.isEmpty
        ? null
        : ref.watch(userProfileProvider(otherUid)).value;

    // Opening the chat, and every new message while it is open, counts as read.
    ref.listen(messagesProvider(_matchId), (_, next) {
      final list = next.value;
      final current = ref.read(matchProvider(_matchId)).value;
      if (list != null && current != null) ref.read(chatActionsProvider).markRead(current, list);
    });

    final isOnline =
        other?.lastActive != null &&
        DateTime.now().difference(other!.lastActive!).abs() < _onlineWindow;
    final isActive = match?.isActive ?? false;

    return Scaffold(
      backgroundColor: PairUpColors.surface,
      appBar: AppBar(
        backgroundColor: PairUpColors.surface,
        titleSpacing: 0,
        shape: const Border(bottom: BorderSide(color: PairUpColors.line)),
        title: Row(
          children: [
            PairUpAvatar(imageUrl: other?.primaryPhoto, name: other?.name, size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    other?.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PairUpTextStyles.title.copyWith(fontSize: 16),
                  ),
                  if (isOnline)
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: PairUpColors.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          Strings.online,
                          style: PairUpTextStyles.caption.copyWith(color: PairUpColors.success),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (other != null)
            PopupMenuButton<_ChatAction>(
              tooltip: Strings.more,
              onSelected: (action) => _onAction(action, other),
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: _ChatAction.viewProfile,
                  child: Text(Strings.viewProfile),
                ),
                const PopupMenuItem(value: _ChatAction.deleteChat, child: Text(Strings.deleteChat)),
                if (isActive)
                  const PopupMenuItem(value: _ChatAction.unmatch, child: Text(Strings.unmatch)),
                const PopupMenuItem(value: _ChatAction.report, child: Text(Strings.report)),
                const PopupMenuItem(value: _ChatAction.block, child: Text(Strings.block)),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ColoredBox(
              color: PairUpColors.background,
              child: messages.when(
                loading: () => const LoadingView(),
                error: (_, _) => ErrorView(
                  message: Strings.chatError,
                  retryLabel: Strings.tryAgain,
                  onRetry: () => ref.invalidate(messagesProvider(_matchId)),
                ),
                data: (list) => _MessageList(
                  controller: _scroll,
                  // Messages deleted for me, or sent before I deleted the chat, are hidden.
                  messages: [
                    for (final message in list)
                      if (uid != null &&
                          message.isVisibleTo(uid) &&
                          (match == null || match.isAfterClearFor(uid, message)))
                        message,
                  ],
                  uid: uid ?? '',
                  otherUid: otherUid ?? '',
                  matchedAt: match?.createdAt,
                  // The whole conversation is loaded when it is shorter than the page,
                  // and the "Matched" line only makes sense if the chat was never deleted.
                  showMatchedHeader:
                      list.length < ref.watch(chatPageLimitProvider(_matchId)) &&
                      !(match?.clearedAt.containsKey(uid) ?? false),
                  onLongPress: uid == null ? null : (message) => _onMessageLongPress(message, uid),
                ),
              ),
            ),
          ),
          if (match != null && otherUid != null && match.isTyping(otherUid))
            Container(
              width: double.infinity,
              color: PairUpColors.background,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                Strings.isTyping(other?.name ?? ''),
                style: PairUpTextStyles.caption.copyWith(fontStyle: FontStyle.italic),
              ),
            ),
          if (matchState.hasValue && !isActive)
            const _EndedBar()
          else
            _InputBar(
              controller: _input,
              onChanged: (_) {
                setState(() {});
                ref.read(chatActionsProvider).typing(_matchId);
              },
              onSend: _input.text.trim().isEmpty ? null : _send,
            ),
        ],
      ),
    );
  }
}

/// Messages newest at the bottom, with day separators and the "Seen" receipt.
class _MessageList extends StatelessWidget {
  const _MessageList({
    required this.controller,
    required this.messages,
    required this.uid,
    required this.otherUid,
    required this.matchedAt,
    required this.showMatchedHeader,
    required this.onLongPress,
  });

  final ScrollController controller;

  /// Newest first.
  final List<Message> messages;
  final String uid;
  final String otherUid;
  final DateTime? matchedAt;
  final bool showMatchedHeader;
  final ValueChanged<Message>? onLongPress;

  @override
  Widget build(BuildContext context) {
    // Only the latest message the user sent carries the "Seen" receipt.
    final lastSentIndex = messages.indexWhere((m) => m.senderId == uid);
    final matched = matchedAt;
    final hasHeader = showMatchedHeader && matched != null;

    return ListView.builder(
      controller: controller,
      reverse: true,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      itemCount: messages.length + (hasHeader ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == messages.length) {
          return _Separator(
            '${Strings.matchedOn(TimeFormat.day(matched!).toLowerCase())} · ${TimeFormat.clock(matched)}',
          );
        }

        final message = messages[index];
        final sentAt = message.createdAt;
        final older = index + 1 < messages.length ? messages[index + 1].createdAt : null;
        // A separator goes above the first message of each day.
        final startsDay =
            sentAt != null &&
            (index == messages.length - 1 ||
                (older != null && !TimeFormat.isSameDay(sentAt, older)));
        final isMine = message.senderId == uid;

        return Column(
          children: [
            if (startsDay && !(hasHeader && index == messages.length - 1))
              _Separator(TimeFormat.day(sentAt)),
            GestureDetector(
              onLongPress: onLongPress == null || message.id.isEmpty
                  ? null
                  : () => onLongPress!(message),
              child: _Bubble(message: message, isMine: isMine),
            ),
            if (index == lastSentIndex && message.isReadBy(otherUid))
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 2, right: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        Strings.seen,
                        style: PairUpTextStyles.caption.copyWith(color: PairUpColors.secondary),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.done_all_rounded, size: 14, color: PairUpColors.secondary),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Separator extends StatelessWidget {
  const _Separator(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(child: Text(label, style: PairUpTextStyles.caption)),
    );
  }
}

/// Sent bubbles are gradient; received ones are white with a thin border.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.isMine});

  final Message message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    const round = Radius.circular(18);
    const tail = Radius.circular(4);
    final deleted = message.deletedForEveryone;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.74),
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          // A deleted message keeps its place but loses its colour on both sides.
          gradient: isMine && !deleted ? PairUpColors.brandGradient : null,
          color: isMine && !deleted ? null : PairUpColors.surface,
          border: isMine && !deleted ? null : Border.all(color: PairUpColors.line),
          borderRadius: BorderRadius.only(
            topLeft: round,
            topRight: round,
            bottomLeft: isMine ? round : tail,
            bottomRight: isMine ? tail : round,
          ),
        ),
        child: deleted
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.block_rounded, size: 16, color: PairUpColors.muted),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      Strings.messageDeleted,
                      style: PairUpTextStyles.body.copyWith(
                        color: PairUpColors.muted,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              )
            : Text(
                message.text,
                style: PairUpTextStyles.body.copyWith(
                  color: isMine ? PairUpColors.onBrand : PairUpColors.ink,
                ),
              ),
      ),
    );
  }
}

enum _MessageAction { deleteForMe, deleteForEveryone }

class _InputBar extends StatelessWidget {
  const _InputBar({required this.controller, required this.onChanged, required this.onSend});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  /// Null while there is nothing to send.
  final VoidCallback? onSend;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: PairUpColors.surface,
        border: Border(top: BorderSide(color: PairUpColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: Message.maxLength,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: onChanged,
                  decoration: InputDecoration(
                    hintText: Strings.messageHint,
                    counterText: '',
                    fillColor: PairUpColors.background,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    border: _border,
                    enabledBorder: _border,
                    focusedBorder: _border.copyWith(
                      borderSide: const BorderSide(color: PairUpColors.primary),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Opacity(
                opacity: onSend == null ? 0.5 : 1,
                child: Material(
                  color: Colors.transparent,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: Ink(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      gradient: PairUpColors.brandGradient,
                      shape: BoxShape.circle,
                    ),
                    child: InkWell(
                      onTap: onSend,
                      child: const Icon(
                        Icons.send_rounded,
                        color: PairUpColors.onBrand,
                        size: 20,
                        semanticLabel: Strings.send,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static final _border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(22),
    borderSide: const BorderSide(color: PairUpColors.line),
  );
}

/// Replaces the input once the match has been ended.
class _EndedBar extends StatelessWidget {
  const _EndedBar();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          Strings.conversationEnded,
          textAlign: TextAlign.center,
          style: PairUpTextStyles.bodyMuted,
        ),
      ),
    );
  }
}
