import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_older_massages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_conversation_summary_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_messages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_presence_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_typing_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/set_typing_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/send_message_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/update_message_receipt_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_pending_messages_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/save_pending_message_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/mark_pending_message_failed_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/delete_pending_message_use_case.dart';
import 'chat_states.dart';
import 'handlers/chat_handler.dart';

class ChatCubit extends Cubit<ChatStates> {
  final String conversationId;
  final String? otherUserId;
  final String? otherUserName;
  final String? otherUserImage;

  final ListenMessagesUseCase listenMessagesUseCase;
  final GetConversationSummaryUseCase getConversationSummaryUseCase;
  final ListenTypingUseCase listenTypingUseCase;
  final ListenPresenceUseCase listenPresenceUseCase;
  final SetTypingUseCase setTypingUseCase;
  final GetOlderMessagesUseCase getOlderMessagesUseCase;
  final SendMessageUseCase sendMessageUseCase;
  final UpdateMessageReceiptUseCase updateMessageReceiptUseCase;
  final GetPendingMessagesUseCase getPendingMessagesUseCase;
  final SavePendingMessageUseCase savePendingMessageUseCase;
  final MarkPendingMessageFailedUseCase markPendingMessageFailedUseCase;
  final DeletePendingMessageUseCase deletePendingMessageUseCase;

  late final ChatHandler chatHandler;

  ChatCubit({
    required this.conversationId,
    this.otherUserId,
    this.otherUserName,
    this.otherUserImage,
    required this.listenMessagesUseCase,
    required this.getConversationSummaryUseCase,
    required this.listenTypingUseCase,
    required this.listenPresenceUseCase,
    required this.setTypingUseCase,
    required this.getOlderMessagesUseCase,
    required this.sendMessageUseCase,
    required this.updateMessageReceiptUseCase,
    required this.getPendingMessagesUseCase,
    required this.savePendingMessageUseCase,
    required this.markPendingMessageFailedUseCase,
    required this.deletePendingMessageUseCase,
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
      sendMessageUseCase: sendMessageUseCase,
      updateMessageReceiptUseCase: updateMessageReceiptUseCase,
      getPendingMessagesUseCase: getPendingMessagesUseCase,
      savePendingMessageUseCase: savePendingMessageUseCase,
      markPendingMessageFailedUseCase: markPendingMessageFailedUseCase,
      deletePendingMessageUseCase: deletePendingMessageUseCase,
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
