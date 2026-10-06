import 'package:shopping/user/features/conversations/data/models/conversation_model.dart';
import 'package:shopping/user/features/conversations/domain/entities/chat_screen_entity.dart';

class ChatScreenModel extends ChatScreenEntity {
  static const String conversationEndPoint = 'conversation';

  const ChatScreenModel({
    required super.conversation,
  });

  factory ChatScreenModel.fromJson(Map<String, dynamic> json) {
    return ChatScreenModel(
      conversation: ConversationModel.fromJson(
        Map<String, dynamic>.from(json[conversationEndPoint] ?? {}),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      conversationEndPoint: ConversationModel.fromEntity(conversation).toMap(),
    };
  }

  factory ChatScreenModel.fromEntity(ChatScreenEntity entity) {
    return ChatScreenModel(
      conversation: entity.conversation,
    );
  }

  ChatScreenEntity toEntity() {
    return ChatScreenEntity(
      conversation: conversation,
    );
  }
}
