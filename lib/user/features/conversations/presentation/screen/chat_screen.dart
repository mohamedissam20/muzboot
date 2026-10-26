import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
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
  final GlobalKey _messagesViewportKey = GlobalKey();
  final GlobalKey _latestMessageKey = GlobalKey();
  final GlobalKey _composerLayoutKey = GlobalKey();
  bool _hasPositionedAtLatestMessage = false;
  bool _paginationBlockedUntilScroll = false;
  int _messageCountBeforePagination = 0;
  double? _scrollExtentBeforePagination;
  double? _scrollPixelsBeforePagination;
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

    // Capture visibility before Flutter lays out the resized chat viewport.
    // Later keyboard animation frames reuse this decision, because the bubble
    // may already have moved behind the composer by then.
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
    final messageContext = _latestMessageKey.currentContext;
    final viewportContext = _messagesViewportKey.currentContext;
    final composerContext = _composerLayoutKey.currentContext;
    if (messageContext == null ||
        viewportContext == null ||
        composerContext == null) {
      return false;
    }

    final messageObject = messageContext.findRenderObject();
    final viewportObject = viewportContext.findRenderObject();
    final composerObject = composerContext.findRenderObject();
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

    final visibleArea = Rect.fromLTRB(
      viewportRect.left,
      viewportRect.top,
      viewportRect.right,
      visibleBottom,
    );
    final visiblePart = messageRect.intersect(visibleArea);
    return visiblePart.width > 0 && visiblePart.height > 0;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final chatCubit = context.read<ChatCubit>();
    if (state != AppLifecycleState.resumed) {
      chatCubit.updateViewingLatest(false);
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      context.read<ChatCubit>().updateViewingLatest(_isAtLatestEdge);
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    final shouldShowJumpButton = !_isAtLatestEdge;
    context.read<ChatCubit>().updateViewingLatest(!shouldShowJumpButton);

    if (_paginationBlockedUntilScroll && position.pixels > 150) {
      _paginationBlockedUntilScroll = false;
    }

    if (_hasPositionedAtLatestMessage &&
        !_paginationBlockedUntilScroll &&
        position.pixels <= 100) {
      _paginationBlockedUntilScroll = true;
      _messageCountBeforePagination = context
          .read<ChatCubit>()
          .state
          .messages
          .length;
      _scrollExtentBeforePagination = position.maxScrollExtent;
      _scrollPixelsBeforePagination = position.pixels;
      context.read<ChatCubit>().loadOlderMessages();
    }
  }

  void _preservePositionAfterPagination(ChatStates state) {
    if (!_paginationBlockedUntilScroll ||
        state.isLoadingOlder ||
        state.messages.length <= _messageCountBeforePagination) {
      return;
    }

    final oldExtent = _scrollExtentBeforePagination;
    final oldPixels = _scrollPixelsBeforePagination;
    _scrollExtentBeforePagination = null;
    _scrollPixelsBeforePagination = null;
    if (oldExtent == null || oldPixels == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final position = _scrollController.position;
      final addedExtent = position.maxScrollExtent - oldExtent;
      final target = (oldPixels + addedExtent)
          .clamp(position.minScrollExtent, position.maxScrollExtent)
          .toDouble();
      position.jumpTo(target);
    });
  }

  void _scrollToBottom({bool initialPosition = false}) {
    if (initialPosition) {
      _positionAtLatestMessage();
      return;
    }

    if (_isAtLatestEdge) {
      return;
    }

    _animateToLatestEdge();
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

  void _positionAtLatestMessage({int attempt = 0, double? previousExtent}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      final position = _scrollController.position;
      final currentExtent = position.maxScrollExtent;
      position.jumpTo(currentExtent);

      final extentHasStabilized =
          previousExtent != null && (currentExtent - previousExtent).abs() < 1;
      if (!extentHasStabilized && attempt < 5) {
        _positionAtLatestMessage(
          attempt: attempt + 1,
          previousExtent: currentExtent,
        );
        return;
      }

      _hasPositionedAtLatestMessage = true;
    });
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

    return BlocListener<ChatCubit, ChatStates>(
      listenWhen: (previous, current) =>
          previous.messages.length != current.messages.length ||
          previous.isLoadingOlder != current.isLoadingOlder ||
          previous.isOtherUserTyping != current.isOtherUserTyping ||
          (previous.messages.isNotEmpty &&
              current.messages.isNotEmpty &&
              previous.messages.last.id != current.messages.last.id),
      listener: (context, state) {
        if (_paginationBlockedUntilScroll) {
          _preservePositionAfterPagination(state);
          return;
        }

        if (state.messages.isEmpty) {
          return;
        }

        if (!_hasPositionedAtLatestMessage) {
          _scrollToBottom(initialPosition: true);
          return;
        }

        if (state.isOtherUserTyping) {
          if (_isAtLatestEdge) {
            _scrollToBottom();
          }
        }

        final isAtLatestEdge = _isAtLatestEdge;

        // Keep the current reading position for incoming updates while browsing
        // older messages. Explicit sends scroll in _sendMessage.
        if (isAtLatestEdge) {
          _scrollToBottom();
        }
      },
      child: Scaffold(
        appBar: _ChatAppBar(conversationId: cubit.conversationId),
        body: Column(
          children: [
            const ChatConnectionBanner(),
            BlocSelector<ChatCubit, ChatStates, bool>(
              selector: (state) => state.isLoadingOlder,
              builder: (context, isLoadingOlder) {
                if (!isLoadingOlder) return const SizedBox.shrink();
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: SizedBox(
                    height: 18.r,
                    width: 18.r,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              },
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

    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(vertical: 12.h),
      itemCount: messages.length + 1,
      itemBuilder: (context, index) {
        if (index == messages.length) {
          return const TypingIndicatorBubble();
        }
        final message = messages[index];
        return MessageBubbleWidget(
          key: ValueKey('${message.senderId}/${message.id}'),
          bubbleKey: index == messages.length - 1 ? _latestMessageKey : null,
          message: message,
          onRetry: () => cubit.retryMessage(message),
        );
      },
    );
  }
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
