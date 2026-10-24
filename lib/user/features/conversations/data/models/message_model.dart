import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  static const String idEndPoint = 'id';
  static const String deliveredAtEndPoint = 'deliveredAt';
  static const String contentEndPoint = 'content';
  static const String typeEndPoint = 'type';
  static const String createdAtEndPoint = 'createdAt';
  static const String submittedAtEndPoint = 'submittedAt';
  static const String senderIdEndPoint = 'senderId';
  static const String isSeenEndPoint = 'isSeen';

  const MessageModel({
    required super.id,
    required super.deliveredAt,
    required super.content,
    required super.type,
    required super.createdAt,
    required super.submittedAt,
    required super.senderId,
    required super.isSeen,
    super.isPending = false,
    super.isFailed = false,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    final createdAt = _parseDateTime(json[createdAtEndPoint]);

    return MessageModel(
      id: json[idEndPoint]?.toString() ?? '',
      deliveredAt: _parseNullableDateTime(json[deliveredAtEndPoint]),
      content: json[contentEndPoint]?.toString() ?? '',
      type: _parseMessageType(json[typeEndPoint]),
      createdAt: createdAt,
      // الرسائل القديمة قد لا تحتوي submittedAt.
      submittedAt:
          _parseNullableDateTime(json[submittedAtEndPoint]) ?? createdAt,
      senderId: json[senderIdEndPoint]?.toString() ?? '',
      isSeen: json[isSeenEndPoint] as bool? ?? false,
      isPending: false,
      isFailed: false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (deliveredAt != null)
        deliveredAtEndPoint: deliveredAt!.millisecondsSinceEpoch,
      contentEndPoint: content,
      typeEndPoint: type.name,
      createdAtEndPoint: createdAt.millisecondsSinceEpoch,
      submittedAtEndPoint: submittedAt.millisecondsSinceEpoch,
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
      isPending: entity.isPending,
      isFailed: entity.isFailed,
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
      isPending: isPending,
      isFailed: isFailed,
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
