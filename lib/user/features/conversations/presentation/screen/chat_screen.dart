import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:shopping/user/features/conversations/presentation/controller/chat_cubit.dart';
import 'package:shopping/user/features/conversations/presentation/controller/chat_states.dart';
import 'widgets/chat_app_bar.dart';
import 'widgets/chat_connection_banner.dart';
import 'widgets/chat_input_bar.dart';
import 'widgets/guest_conversations_view.dart';
import 'widgets/message_bubble_widget.dart';
import 'widgets/typing_indicator_bubble.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  static const double _latestEdgeTolerance = 0.5;

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _timelineCenterKey = GlobalKey();
  final GlobalKey _messagesViewportKey = GlobalKey();
  final GlobalKey _latestMessageKey = GlobalKey();
  final GlobalKey _composerLayoutKey = GlobalKey();
  String? _timelinePivotIdentity;
  String? _lastObservedLatestIdentity;
  bool _initialTimelineReady = false;
  bool _hasObservedInitialLoad = false;
  bool _paginationBlockedUntilScroll = false;
  bool _lastObservedTyping = false;
  double _lastKeyboardInset = 0;
  bool? _followLatestDuringKeyboardAnimation;

  bool get _isAtLatestEdge =>
      _scrollController.hasClients &&
      _scrollController.position.extentAfter <= _latestEdgeTolerance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeMetrics() {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return;

    final keyboardInset = views.first.viewInsets.bottom;
    if (keyboardInset == _lastKeyboardInset) return;

    final keyboardIsOpening = keyboardInset > _lastKeyboardInset;
    final keyboardIsClosing = keyboardInset == 0;
    if (keyboardIsOpening && _lastKeyboardInset == 0) {
      _followLatestDuringKeyboardAnimation =
          _isAnyPartOfLatestMessageVisibleAboveComposer;
    }
    _lastKeyboardInset = keyboardInset;

    if (keyboardIsClosing) {
      _followLatestDuringKeyboardAnimation = null;
      return;
    }
    if (!keyboardIsOpening || _followLatestDuringKeyboardAnimation != true) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final position = _scrollController.position;
      position.jumpTo(position.maxScrollExtent);
    });
  }

  bool get _isAnyPartOfLatestMessageVisibleAboveComposer {
    final messageObject = _latestMessageKey.currentContext?.findRenderObject();
    final viewportObject = _messagesViewportKey.currentContext
        ?.findRenderObject();
    final composerObject = _composerLayoutKey.currentContext
        ?.findRenderObject();
    if (messageObject is! RenderBox ||
        viewportObject is! RenderBox ||
        composerObject is! RenderBox ||
        !messageObject.hasSize ||
        !viewportObject.hasSize ||
        !composerObject.hasSize) {
      return false;
    }

    final messageRect =
        messageObject.localToGlobal(Offset.zero) & messageObject.size;
    final viewportRect =
        viewportObject.localToGlobal(Offset.zero) & viewportObject.size;
    final composerRect =
        composerObject.localToGlobal(Offset.zero) & composerObject.size;
    final visibleBottom = viewportRect.bottom < composerRect.top
        ? viewportRect.bottom
        : composerRect.top;
    if (visibleBottom <= viewportRect.top) return false;

    final visiblePart = messageRect.intersect(
      Rect.fromLTRB(
        viewportRect.left,
        viewportRect.top,
        viewportRect.right,
        visibleBottom,
      ),
    );
    return visiblePart.width > 0 && visiblePart.height > 0;
  }

  void _followLatestIfVisible() {
    if (!_isAnyPartOfLatestMessageVisibleAboveComposer) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Let the new message or typing bubble finish layout before reading
      // maxScrollExtent; otherwise this can target the previous content size.
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) await _animateToLatestEdge();
    });
  }

  void _observeLatestMessageAndTyping(ChatStates state) {
    final latestIdentity = state.messages.isEmpty
        ? null
        : _messageIdentity(state.messages.last);

    if (!_hasObservedInitialLoad) {
      if (state.loadingState is Loading) {
        _lastObservedLatestIdentity = latestIdentity;
        _lastObservedTyping = state.isOtherUserTyping;
        return;
      }
      _hasObservedInitialLoad = true;
      _lastObservedLatestIdentity = latestIdentity;
      _lastObservedTyping = state.isOtherUserTyping;
      return;
    }

    final latestMessageChanged =
        latestIdentity != null && latestIdentity != _lastObservedLatestIdentity;
    final typingStarted = state.isOtherUserTyping && !_lastObservedTyping;
    _lastObservedLatestIdentity = latestIdentity;
    _lastObservedTyping = state.isOtherUserTyping;

    if (latestMessageChanged || typingStarted) {
      _followLatestIfVisible();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cubit = context.read<ChatCubit>();
    if (state != AppLifecycleState.resumed) {
      cubit.updateViewingLatest(false);
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) cubit.updateViewingLatest(_isAtLatestEdge);
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    final cubit = context.read<ChatCubit>();
    final isLoadingOlder = cubit.state.isLoadingOlder;
    cubit.updateViewingLatest(_isAtLatestEdge);

    if (_paginationBlockedUntilScroll &&
        !isLoadingOlder &&
        position.extentBefore > 150) {
      _paginationBlockedUntilScroll = false;
    }

    if (_initialTimelineReady &&
        !_paginationBlockedUntilScroll &&
        !isLoadingOlder &&
        position.extentBefore <= 100) {
      _paginationBlockedUntilScroll = true;
      unawaited(cubit.loadOlderMessages());
    }
  }

  void _sendMessage(ChatCubit cubit, String text) {
    cubit.sendMessage(content: text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _animateToLatestEdge();
    });
  }

  Future<void> _animateToLatestEdge({int attempt = 0}) async {
    if (!mounted || !_scrollController.hasClients) return;

    final position = _scrollController.position;
    await position.animateTo(
      position.maxScrollExtent,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );

    if (!mounted || !_scrollController.hasClients || _isAtLatestEdge) return;
    if (attempt >= 3) return;

    await WidgetsBinding.instance.endOfFrame;
    await _animateToLatestEdge(attempt: attempt + 1);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChatCubit>();

    if (AppConstants.user == null) {
      return Scaffold(
        appBar: _ChatAppBar(conversationId: cubit.conversationId),
        body: const GuestConversationsView(),
      );
    }

    return BlocListener<ChatCubit, ChatStates>(
      listenWhen: (previous, current) =>
          previous.messages.length != current.messages.length ||
          previous.loadingState != current.loadingState ||
          previous.isLoadingOlder != current.isLoadingOlder ||
          previous.isOtherUserTyping != current.isOtherUserTyping ||
          (previous.messages.isNotEmpty &&
              current.messages.isNotEmpty &&
              _messageIdentity(previous.messages.last) !=
                  _messageIdentity(current.messages.last)),
      listener: (context, state) {
        if (state.loadingState is Loading && state.messages.isEmpty) {
          _timelinePivotIdentity = null;
          _initialTimelineReady = false;
          _paginationBlockedUntilScroll = false;
        }

        _observeLatestMessageAndTyping(state);

        if (_paginationBlockedUntilScroll &&
            !state.isLoadingOlder &&
            _scrollController.hasClients &&
            _scrollController.position.extentBefore > 150) {
          _paginationBlockedUntilScroll = false;
        }

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.read<ChatCubit>().updateViewingLatest(_isAtLatestEdge);
          }
        });
      },
      child: Scaffold(
        appBar: _ChatAppBar(conversationId: cubit.conversationId),
        body: Column(
          children: [
            const ChatConnectionBanner(),
            Center(
              child: BlocSelector<ChatCubit, ChatStates, bool>(
                selector: (state) => state.isLoadingOlder,
                builder: (context, isLoading) {
                  if (!isLoading) return const SizedBox.shrink();
                  return IgnorePointer(
                    child: SizedBox(
                      height: 18.r,
                      width: 18.r,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: BlocSelector<ChatCubit, ChatStates, _ChatMessagesData>(
                selector: (state) => _ChatMessagesData(
                  loadingState: state.loadingState,
                  messages: state.messages,
                ),
                builder: (context, data) {
                  return SizedBox.expand(
                    key: _messagesViewportKey,
                    child: _buildMessagesBody(
                      context,
                      data.loadingState,
                      data.messages,
                      cubit,
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              key: _composerLayoutKey,
              child: ChatInputBar(
                onSend: (text) => _sendMessage(cubit, text),
                onChanged: cubit.updateTyping,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessagesBody(
    BuildContext context,
    LoadingState loadingState,
    List<MessageEntity> messages,
    ChatCubit cubit,
  ) {
    if (loadingState is! Loading) {
      _initialTimelineReady = true;
    }

    if (loadingState is Loading && messages.isEmpty) {
      return Center(
        child: SizedBox(
          width: 32.r,
          height: 32.r,
          child: CircularProgressIndicator(
            color: ColorManager.appMainColor(context: context),
            strokeWidth: 3,
          ),
        ),
      );
    }

    if (loadingState is FailureLoading && messages.isEmpty) {
      final msg = loadingState.message;
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 48.r,
                color: ColorManager.error(context: context),
              ),
              SizedBox(height: 12.h),
              Text(
                msg,
                style: TextStyles.font14Regular(context: context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.h),
              OutlinedButton.icon(
                onPressed: () => cubit.start(),
                icon: Icon(Icons.refresh_rounded, size: 18.r),
                label: Text(
                  'Retry',
                  style: TextStyles.font14Regular(context: context),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (messages.isEmpty) {
      return Stack(
        children: [
          Center(
            child: Text(
              'Say hello to start the conversation 👋',
              style: TextStyles.font14Regular(context: context).copyWith(
                color: ColorManager.themeReverseColor(
                  context: context,
                ).withValues(alpha: 0.5),
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: TypingIndicatorBubble(),
          ),
        ],
      );
    }

    final latestIdentity = _messageIdentity(messages.last);
    final pivotIndex = messages.lastIndexWhere(
      (message) => _messageIdentity(message) == _timelinePivotIdentity,
    );
    if (_timelinePivotIdentity == null ||
        loadingState is Loading ||
        pivotIndex == -1) {
      _timelinePivotIdentity = latestIdentity;
    }
    final resolvedPivotIndex = messages.lastIndexWhere(
      (message) => _messageIdentity(message) == _timelinePivotIdentity,
    );
    final messagesBeforeCenter = messages
        .take(resolvedPivotIndex + 1)
        .toList(growable: false)
        .reversed
        .toList(growable: false);
    final messagesAfterCenter = messages
        .skip(resolvedPivotIndex + 1)
        .toList(growable: false);

    return CustomScrollView(
      controller: _scrollController,
      center: _timelineCenterKey,
      anchor: 1,
      slivers: [
        _buildMessageSliver(
          messagesBeforeCenter,
          cubit,
          latestIdentity: latestIdentity,
        ),
        SliverToBoxAdapter(
          key: _timelineCenterKey,
          child: const SizedBox.shrink(),
        ),
        _buildMessageSliver(
          messagesAfterCenter,
          cubit,
          latestIdentity: latestIdentity,
        ),
        const SliverToBoxAdapter(child: TypingIndicatorBubble()),
      ],
    );
  }

  SliverList _buildMessageSliver(
    List<MessageEntity> messages,
    ChatCubit cubit, {
    required String latestIdentity,
  }) {
    final childIndexByKey = <Key, int>{};
    for (var index = 0; index < messages.length; index++) {
      childIndexByKey[ValueKey<String>(_messageIdentity(messages[index]))] =
          index;
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final message = messages[index];
          return MessageBubbleWidget(
            key: ValueKey<String>(_messageIdentity(message)),
            bubbleKey: _messageIdentity(message) == latestIdentity
                ? _latestMessageKey
                : null,
            message: message,
            onRetry: () => cubit.retryMessage(message),
          );
        },
        childCount: messages.length,
        findChildIndexCallback: (key) => childIndexByKey[key],
      ),
    );
  }

  String _messageIdentity(MessageEntity message) =>
      '${message.senderId}/${message.id}';
}

class _ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String conversationId;

  const _ChatAppBar({required this.conversationId});

  @override
  Size get preferredSize => Size.fromHeight(60.h);

  @override
  Widget build(BuildContext context) {
    return BlocSelector<ChatCubit, ChatStates, _ChatAppBarData>(
      selector: (state) => _ChatAppBarData(
        otherUserId: state.otherUserId,
        otherUserName: state.otherUserName,
        otherUserImage: state.otherUserImage,
        isOtherUserOnline: state.isOtherUserOnline,
        isOtherUserTyping: state.isOtherUserTyping,
        otherUserLastSeenAt: state.otherUserLastSeenAt,
        isPresenceStreamConnected: state.isPresenceStreamConnected,
      ),
      builder: (context, data) {
        final otherUserId = data.otherUserId;
        final shortOtherUserId = otherUserId == null
            ? null
            : (otherUserId.length > 8
                  ? otherUserId.substring(0, 8)
                  : otherUserId);
        final title =
            data.otherUserName ??
            (shortOtherUserId == null
                ? 'Chat #$conversationId'
                : 'User: $shortOtherUserId');

        return ChatAppBar(
          title: title,
          imageUrl: data.otherUserImage,
          isOtherUserOnline: data.isOtherUserOnline,
          isOtherUserTyping: data.isOtherUserTyping,
          lastSeenAt: data.otherUserLastSeenAt,
          isPresenceConnected: data.isPresenceStreamConnected,
        );
      },
    );
  }
}

class _ChatAppBarData extends Equatable {
  final String? otherUserId;
  final String? otherUserName;
  final String? otherUserImage;
  final bool isOtherUserOnline;
  final bool isOtherUserTyping;
  final int? otherUserLastSeenAt;
  final bool isPresenceStreamConnected;

  const _ChatAppBarData({
    this.otherUserId,
    this.otherUserName,
    this.otherUserImage,
    required this.isOtherUserOnline,
    required this.isOtherUserTyping,
    this.otherUserLastSeenAt,
    required this.isPresenceStreamConnected,
  });

  @override
  List<Object?> get props => [
    otherUserId,
    otherUserName,
    otherUserImage,
    isOtherUserOnline,
    isOtherUserTyping,
    otherUserLastSeenAt,
    isPresenceStreamConnected,
  ];
}

class _ChatMessagesData extends Equatable {
  final LoadingState loadingState;
  final List<MessageEntity> messages;

  const _ChatMessagesData({required this.loadingState, required this.messages});

  @override
  List<Object?> get props => [loadingState, messages];
}
