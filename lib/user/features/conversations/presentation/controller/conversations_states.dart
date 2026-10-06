import 'package:equatable/equatable.dart';
import 'package:shopping/user/features/conversations/domain/entities/chat_screen_entity.dart';

class ConversationsStates extends Equatable {
  final bool isIdsStreamConnected;
  final List<String> conversationIds;
  final Map<String, ChatScreenEntity> chatScreensById;

  const ConversationsStates({
    required this.isIdsStreamConnected,
    required this.conversationIds,
    required this.chatScreensById,
  });

  factory ConversationsStates.initial(){
    return const ConversationsStates(
      isIdsStreamConnected: false,
      conversationIds: <String>[],
      chatScreensById: <String, ChatScreenEntity>{},
    );
  }

  ConversationsStates copyWith({
    bool? isIdsStreamConnected,
    List<String>? conversationIds,
    Map<String, ChatScreenEntity>? chatScreensById,
  }) {
    return ConversationsStates(
      isIdsStreamConnected: isIdsStreamConnected ?? this.isIdsStreamConnected,
      conversationIds: conversationIds ?? this.conversationIds,
      chatScreensById: chatScreensById ?? this.chatScreensById,
    );
  }

  @override
  List<Object?> get props => [
    isIdsStreamConnected,
    conversationIds,
    chatScreensById,
  ];
}
