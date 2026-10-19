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

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.pixels <= 100) {
      context.read<ChatCubit>().loadOlderMessages();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChatCubit>();

    return BlocConsumer<ChatCubit, ChatStates>(
      listenWhen: (previous, current) => previous.messages.isEmpty
          ? current.messages.isNotEmpty
          : current.messages.isNotEmpty &&
                previous.messages.last.id != current.messages.last.id,
      listener: (context, state) {
        _scrollToBottom();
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
              Expanded(child: _buildMessagesBody(context, state, cubit)),
              ChatInputBar(
                isSending: state.isSending,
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
        );
      },
    );
  }
}
