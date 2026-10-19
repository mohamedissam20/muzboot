import 'package:shopping/user/features/conversations/data/models/member_model.dart';
import 'package:shopping/user/features/conversations/data/models/message_model.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';

class ConversationModel extends ConversationEntity {
  static const String idEndPoint = 'id';
  static const String typeEndPoint = 'type';
  static const String createdAtEndPoint = 'createdAt';
  static const String createdByEndPoint = 'createdBy';
  static const String membersEndPoint = 'members';
  static const String messagesEndPoint = 'messages';
  static const String typingEndPoint = 'typing';

  const ConversationModel({
    required super.id,
    required super.type,
    required super.createdAt,
    required super.createdBy,
    required super.members,
    required super.messages,
    required super.typing,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    final membersJson = Map<String, dynamic>.from(
      json[membersEndPoint] as Map? ?? const {},
    );

    final rawMessagesJson = Map<String, dynamic>.from(
      json[messagesEndPoint] as Map? ?? const {},
    );

    final messages = <String, MessageModel>{};
    for (final entry in rawMessagesJson.entries) {
      if (entry.value is! Map) continue;

      final value = Map<String, dynamic>.from(entry.value as Map);
      if (value.containsKey(MessageModel.contentEndPoint)) {
        // Legacy layout: messages/{messageId}.
        value.putIfAbsent(MessageModel.idEndPoint, () => entry.key);
        messages[entry.key] = MessageModel.fromJson(value);
        continue;
      }

      // Current layout: messages/{senderId}/{messageId}.
      for (final child in value.entries) {
        if (child.value is! Map) continue;
        final messageData = Map<String, dynamic>.from(child.value as Map)
          ..putIfAbsent(MessageModel.idEndPoint, () => child.key)
          ..putIfAbsent(MessageModel.senderIdEndPoint, () => entry.key);
        messages[child.key] = MessageModel.fromJson(messageData);
      }
    }

    final typingJson = Map<String, bool>.from(
      json[typingEndPoint] as Map? ?? const {},
    );

    return ConversationModel(
      id: json[idEndPoint]?.toString() ?? '',
      type: json[typeEndPoint]?.toString() ?? '',
      createdAt: _parseDateTime(json[createdAtEndPoint]),
      createdBy: json[createdByEndPoint]?.toString() ?? '',

      members: membersJson.map(
        (userId, member) => MapEntry(
          userId,
          MemberModel.fromJson(Map<String, dynamic>.from(member as Map)),
        ),
      ),

      messages: messages,

      typing: typingJson.map((userId, isTyping) => MapEntry(userId, isTyping)),
    );
  }
  Map<String, dynamic> toMap() {
    return {
      idEndPoint: id,
      typeEndPoint: type,
      createdAtEndPoint: createdAt.toIso8601String(),
      createdByEndPoint: createdBy,

      membersEndPoint: members.map(
        (userId, member) =>
            MapEntry(userId, MemberModel.fromEntity(member).toMap()),
      ),

      messagesEndPoint: _groupMessagesBySender(messages),

      typingEndPoint: typing.map(
        (userId, isTyping) => MapEntry(userId, isTyping),
      ),
    };
  }

  factory ConversationModel.fromEntity(ConversationEntity entity) {
    return ConversationModel(
      id: entity.id,
      type: entity.type,
      createdAt: entity.createdAt,
      createdBy: entity.createdBy,
      members: entity.members,
      messages: entity.messages,
      typing: entity.typing,
    );
  }

  ConversationEntity toEntity() {
    return ConversationEntity(
      id: id,
      type: type,
      createdAt: createdAt,
      createdBy: createdBy,
      members: members,
      messages: messages,
      typing: typing,
    );
  }

  static Map<String, dynamic> _groupMessagesBySender(
    Map<String, MessageEntity> messages,
  ) {
    final grouped = <String, Map<String, dynamic>>{};
    for (final entry in messages.entries) {
      final senderId = entry.value.senderId;
      grouped.putIfAbsent(senderId, () => <String, dynamic>{})[entry.key] =
          MessageModel.fromEntity(entry.value).toMap();
    }
    return grouped;
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
    }
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}
