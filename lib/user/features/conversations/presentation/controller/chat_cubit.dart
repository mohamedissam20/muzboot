import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/conversations/data/data_source/pending_messages_local_data_source.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_older_massages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_newer_messages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_conversation_summary_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_messages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_presence_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_typing_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/set_typing_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/send_message_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/update_message_receipt_use_case.dart';
import 'package:shopping/user/features/conversations/services/conversation_clock.dart';

import 'chat_states.dart';
import 'handlers/chat_handler.dart';

class ChatCubit extends Cubit<ChatStates> {
  final String conversationId;
  final String? otherUserId;
  final String? otherUserName;
  final String? otherUserImage;

  late final ChatHandler chatHandler;

  ChatCubit({
    required this.conversationId,
    this.otherUserId,
    this.otherUserName,
    this.otherUserImage,
    required ListenMessagesUseCase listenMessagesUseCase,
    required GetConversationSummaryUseCase getConversationSummaryUseCase,
    required ListenTypingUseCase listenTypingUseCase,
    required ListenPresenceUseCase listenPresenceUseCase,
    required SetTypingUseCase setTypingUseCase,
    required GetOlderMessagesUseCase getOlderMessagesUseCase,
    required GetNewerMessagesUseCase getNewerMessagesUseCase,
    required SendMessageUseCase sendMessageUseCase,
    required UpdateMessageReceiptUseCase updateMessageReceiptUseCase,
    required PendingMessagesLocalDataSource pendingMessagesLocalDataSource,
    required ConversationClock conversationClock,
  }) : super(
         ChatStates.initial(
           conversationId: conversationId,
           otherUserName: otherUserName,
           otherUserImage: otherUserImage,
         ),
       ) {
    chatHandler = ChatHandler(
      this,
      getConversationSummaryUseCase: getConversationSummaryUseCase,
      listenMessagesUseCase: listenMessagesUseCase,
      listenTypingUseCase: listenTypingUseCase,
      listenPresenceUseCase: listenPresenceUseCase,
      setTypingUseCase: setTypingUseCase,
      getOlderMessagesUseCase: getOlderMessagesUseCase,
      getNewerMessagesUseCase: getNewerMessagesUseCase,
      sendMessageUseCase: sendMessageUseCase,
      updateMessageReceiptUseCase: updateMessageReceiptUseCase,
      pendingMessagesLocalDataSource: pendingMessagesLocalDataSource,
      conversationClock: conversationClock,
    );
  }

  @override
  void emit(ChatStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    await chatHandler.dispose();
    await super.close();
  }

  Future<void> start() => chatHandler.start();

  Future<void> reconnect() => chatHandler.reconnect();

  Future<void> loadOlderMessages() => chatHandler.loadOlderMessages();

  Future<void> sendMessage({
    required String content,
    MessageType type = MessageType.text,
  }) => chatHandler.sendMessage(content: content, type: type);

  void retryMessage(MessageEntity message) => chatHandler.retryMessage(message);

  void updateViewingLatest(bool isViewingLatest) =>
      chatHandler.updateViewingLatest(isViewingLatest);

  void updateTyping(String value) => chatHandler.updateTyping(value);
}
