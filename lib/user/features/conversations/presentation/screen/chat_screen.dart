import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/conversations/presentation/controller/chat_cubit.dart';
import 'package:shopping/user/features/conversations/presentation/controller/chat_states.dart';
import 'widgets/chat_app_bar.dart';
import 'widgets/chat_input_bar.dart';
import 'widgets/message_bubble_widget.dart';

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

    if (_showJumpToLatest != shouldShowJumpButton && mounted) {
      setState(() => _showJumpToLatest = shouldShowJumpButton);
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

    return BlocConsumer<ChatCubit, ChatStates>(
      listenWhen: (previous, current) =>
          previous.messages.length != current.messages.length ||
          previous.isLoadingOlder != current.isLoadingOlder ||
          (previous.messages.isNotEmpty &&
              current.messages.isNotEmpty &&
              previous.messages.last.id != current.messages.last.id),
      listener: (context, state) {
        if (_paginationBlockedUntilScroll) {
          _preservePositionAfterPagination(state);
          return;
        }

        if (state.messages.isEmpty) return;
        if (!_hasPositionedAtLatestMessage) {
          _scrollToBottom(initialPosition: true);
          return;
        }

        final isOwnMessage =
            state.messages.last.senderId == (AppConstants.user?.id ?? '');
        final isNearLatest =
            _scrollController.hasClients &&
            _scrollController.position.maxScrollExtent -
                    _scrollController.position.pixels <=
                160;

        // Keep the reader's position when an incoming message arrives while
        // they are browsing history. Always follow messages they send.
        if (isOwnMessage || isNearLatest) {
          _scrollToBottom();
        } else if (!_showJumpToLatest && mounted) {
          setState(() => _showJumpToLatest = true);
        }
      },
      builder: (context, state) {
        final otherUserId = state.otherUserId;
        final shortOtherUserId = otherUserId == null
            ? null
            : (otherUserId.length > 8
                  ? otherUserId.substring(0, 8)
                  : otherUserId);
        final title =
            state.otherUserName ??
            (shortOtherUserId == null
                ? 'Chat #${cubit.conversationId}'
                : 'User: $shortOtherUserId');

        return Scaffold(
          appBar: ChatAppBar(
            title: title,
            imageUrl: state.otherUserImage,
            isOtherUserOnline: state.isOtherUserOnline,
            isOtherUserTyping: state.isOtherUserTyping,
            lastSeenAt: state.otherUserLastSeenAt,
            isPresenceConnected: state.isPresenceStreamConnected,
          ),
          body: Column(
            children: [
              if (state.isLoadingOlder)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: SizedBox(
                    height: 18.r,
                    width: 18.r,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              Expanded(
                child: Stack(
                  children: [
                    _buildMessagesBody(context, state, cubit),
                    if (_showJumpToLatest && state.messages.isNotEmpty)
                      Positioned(
                        right: 16.w,
                        bottom: 12.h,
                        child: FloatingActionButton.small(
                          heroTag: 'chat-jump-to-latest',
                          tooltip: 'Jump to latest message',
                          onPressed: _scrollToBottom,
                          child: const Icon(Icons.keyboard_arrow_down_rounded),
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
        );
      },
    );
  }

  Widget _buildMessagesBody(
    BuildContext context,
    ChatStates state,
    ChatCubit cubit,
  ) {
    if (state.loadingState is Loading && state.messages.isEmpty) {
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

    if (state.loadingState is FailureLoading && state.messages.isEmpty) {
      final msg = (state.loadingState as FailureLoading).message;
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded, size: 48.r, color: Colors.red),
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

    if (state.messages.isEmpty) {
      return Center(
        child: Text(
          'Say hello to start the conversation 👋',
          style: TextStyles.font14Regular(context: context).copyWith(
            color: ColorManager.themeReverseColor(
              context: context,
            ).withValues(alpha: 0.5),
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(vertical: 12.h),
      itemCount: state.messages.length,
      itemBuilder: (context, index) {
        final message = state.messages[index];
        return MessageBubbleWidget(
          key: ValueKey('${message.senderId}/${message.id}'),
          message: message,
          onRetry: () => cubit.retryMessage(message),
        );
      },
    );
  }
}
