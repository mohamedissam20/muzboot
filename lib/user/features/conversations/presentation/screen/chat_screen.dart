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
import 'widgets/chat_jump_to_bottom_button.dart';
import 'widgets/message_bubble_widget.dart';
import 'widgets/typing_indicator_bubble.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  bool _hasPositionedAtLatestMessage = false;
  bool _showJumpToLatest = false;
  bool _paginationBlockedUntilScroll = false;
  int _unreadCountWhileScrolledUp = 0;
  int _lastKnownMessageCount = 0;
  int _messageCountBeforePagination = 0;
  double? _scrollExtentBeforePagination;
  double? _scrollPixelsBeforePagination;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_onScroll);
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
      final position = _scrollController.position;
      final isAtLatest = position.maxScrollExtent - position.pixels <= 160;
      context.read<ChatCubit>().updateViewingLatest(isAtLatest);
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    final shouldShowJumpButton =
        position.maxScrollExtent - position.pixels > 160;
    context.read<ChatCubit>().updateViewingLatest(!shouldShowJumpButton);

    if (_paginationBlockedUntilScroll && position.pixels > 150) {
      _paginationBlockedUntilScroll = false;
    }

    if (!shouldShowJumpButton) {
      if ((_showJumpToLatest || _unreadCountWhileScrolledUp > 0) && mounted) {
        setState(() {
          _showJumpToLatest = false;
          _unreadCountWhileScrolledUp = 0;
        });
      }
    } else if (!_showJumpToLatest && mounted) {
      setState(() => _showJumpToLatest = true);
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
      _lastKnownMessageCount = state.messages.length;
    });
  }

  void _scrollToBottom({bool initialPosition = false}) {
    if (mounted && (_showJumpToLatest || _unreadCountWhileScrolledUp > 0)) {
      setState(() {
        _showJumpToLatest = false;
        _unreadCountWhileScrolledUp = 0;
      });
    }

    if (initialPosition) {
      _positionAtLatestMessage();
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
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
      if (mounted) {
        _lastKnownMessageCount =
            context.read<ChatCubit>().state.messages.length;
      }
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
          _lastKnownMessageCount = 0;
          return;
        }

        if (!_hasPositionedAtLatestMessage) {
          _lastKnownMessageCount = state.messages.length;
          _scrollToBottom(initialPosition: true);
          return;
        }

        if (state.isOtherUserTyping) {
          final isNearBottom =
              _scrollController.hasClients &&
              _scrollController.position.maxScrollExtent -
                      _scrollController.position.pixels <=
                  160;
          if (isNearBottom) {
            _scrollToBottom();
          }
        }

        final currentUserId = AppConstants.user?.id ?? '';
        final isOwnMessage = state.messages.last.senderId == currentUserId;
        final isNearLatest =
            _scrollController.hasClients &&
            _scrollController.position.maxScrollExtent -
                    _scrollController.position.pixels <=
                160;

        // نحافظ على موضع القراءة أثناء تصفح القديم، ونتبع رسائل المستخدم نفسه.
        if (isOwnMessage || isNearLatest) {
          _lastKnownMessageCount = state.messages.length;
          _scrollToBottom();
        } else {
          var newIncomingCount = 0;
          if (state.messages.length > _lastKnownMessageCount &&
              _lastKnownMessageCount > 0) {
            for (var i = _lastKnownMessageCount; i < state.messages.length; i++) {
              if (state.messages[i].senderId != currentUserId) {
                newIncomingCount++;
              }
            }
          } else if (state.messages.last.senderId != currentUserId) {
            newIncomingCount = 1;
          }

          _lastKnownMessageCount = state.messages.length;

          if (mounted) {
            setState(() {
              _showJumpToLatest = true;
              _unreadCountWhileScrolledUp += newIncomingCount;
            });
          }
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
              child: Stack(
                children: [
                  BlocSelector<ChatCubit, ChatStates, _ChatMessagesData>(
                    selector: (state) => _ChatMessagesData(
                      loadingState: state.loadingState,
                      messages: state.messages,
                    ),
                    builder: (context, data) {
                      return _buildMessagesBody(
                        context,
                        data.loadingState,
                        data.messages,
                        cubit,
                      );
                    },
                  ),
                  Positioned(
                    right: 16.w,
                    bottom: 12.h,
                    child: ChatJumpToBottomButton(
                      isVisible: _showJumpToLatest,
                      unreadCount: _unreadCountWhileScrolledUp,
                      onPressed: _scrollToBottom,
                    ),
                  ),
                ],
              ),
            ),
            ChatInputBar(
              onSend: (text) => cubit.sendMessage(content: text),
              onChanged: cubit.updateTyping,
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
        final title = data.otherUserName ??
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

  const _ChatMessagesData({
    required this.loadingState,
    required this.messages,
  });

  @override
  List<Object?> get props => [loadingState, messages];
}
