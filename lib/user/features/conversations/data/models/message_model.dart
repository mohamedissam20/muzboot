import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  static const String idEndPoint = 'id';
  static const String deliveredAtEndPoint = 'delivered_at';
  static const String contentEndPoint = 'content';
  static const String typeEndPoint = 'type';
  static const String createdAtEndPoint = 'created_at';
  static const String submittedAtEndPoint = 'submitted_at';
  static const String senderIdEndPoint = 'sender_id';
  static const String isSeenEndPoint = 'is_seen';

  const MessageModel({
    required super.id,
    required super.deliveredAt,
    required super.content,
    required super.type,
    required super.createdAt,
    required super.submittedAt,
    required super.senderId,
    required super.isSeen,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json[idEndPoint]?.toString() ?? '',
      deliveredAt: _parseNullableDateTime(json[deliveredAtEndPoint]),
      content: json[contentEndPoint]?.toString() ?? '',
      type: _parseMessageType(json[typeEndPoint]),
      createdAt: _parseDateTime(json[createdAtEndPoint]),
      submittedAt: _parseDateTime(json[submittedAtEndPoint]),
      senderId: json[senderIdEndPoint]?.toString() ?? '',
      isSeen: json[isSeenEndPoint] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      idEndPoint: id,
      deliveredAtEndPoint: deliveredAt?.toIso8601String(),
      contentEndPoint: content,
      typeEndPoint: type.name,
      createdAtEndPoint: createdAt.toIso8601String(),
      submittedAtEndPoint: submittedAt.toIso8601String(),
      senderIdEndPoint: senderId,
      isSeenEndPoint: isSeen,
    };
  }

  factory MessageModel.fromEntity(MessageEntity entity) {
    return MessageModel(
      id: entity.id,
      deliveredAt: entity.deliveredAt,
      content: entity.content,
      type: entity.type,
      createdAt: entity.createdAt,
      submittedAt: entity.submittedAt,
      senderId: entity.senderId,
      isSeen: entity.isSeen,
    );
  }

  MessageEntity toEntity() {
    return MessageEntity(
      id: id,
      deliveredAt: deliveredAt,
      content: content,
      type: type,
      createdAt: createdAt,
      submittedAt: submittedAt,
      senderId: senderId,
      isSeen: isSeen,
    );
  }

  static MessageType _parseMessageType(dynamic value) {
    if (value is MessageType) {
      return value;
    }
    final typeName = value?.toString();
    return MessageType.values.firstWhere(
      (messageType) => messageType.name == typeName,
      orElse: () => MessageType.text,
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

  static DateTime? _parseNullableDateTime(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }
    return null;
  }
}
