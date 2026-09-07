import 'package:shopping/user/features/chat/data/model/member_model.dart';
import 'package:shopping/user/features/chat/data/model/message_model.dart';
import 'package:shopping/user/features/chat/domain/entity/conversation_entity.dart';

class ConversationModel extends ConversationEntity {
  static const String idEndPoint = 'id';
  static const String typeEndPoint = 'type';
  static const String createdAtEndPoint = 'created_at';
  static const String createdByEndPoint = 'created_by';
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
    final membersJson = json[membersEndPoint] as List? ?? const [];
    final messagesJson = json[messagesEndPoint] as List? ?? const [];
    final typingJson = json[typingEndPoint] as Map? ?? const {};

    return ConversationModel(
      id: json[idEndPoint]?.toString() ?? '',
      type: json[typeEndPoint]?.toString() ?? '',
      createdAt: _parseDateTime(json[createdAtEndPoint]),
      createdBy: json[createdByEndPoint]?.toString() ?? '',
      members: membersJson
          .map((member) => MemberModel.fromJson(Map<String, dynamic>.from(member)))
          .toList(),
      messages: messagesJson
          .map((message) => MessageModel.fromJson(Map<String, dynamic>.from(message)))
          .toList(),
      typing: typingJson.map(
        (key, value) => MapEntry(key.toString(), value == true),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      idEndPoint: id,
      typeEndPoint: type,
      createdAtEndPoint: createdAt.toIso8601String(),
      createdByEndPoint: createdBy,
      membersEndPoint: members
          .map((member) => MemberModel.fromEntity(member).toMap())
          .toList(),
      messagesEndPoint: messages
          .map((message) => MessageModel.fromEntity(message).toMap())
          .toList(),
      typingEndPoint: typing.map((key, value) => MapEntry(key, value)),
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
