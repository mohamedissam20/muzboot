import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  static const String idEndPoint = 'id';
  static const String deliveredAtEndPoint = 'deliveredAt';
  static const String contentEndPoint = 'content';
  static const String typeEndPoint = 'type';
  static const String createdAtEndPoint = 'createdAt';
  static const String postedAtEndPoint = 'postedAt';
  static const String senderIdEndPoint = 'senderId';
  static const String isSeenEndPoint = 'isSeen';

  const MessageModel({
    required super.id,
    required super.deliveredAt,
    required super.content,
    required super.type,
    required super.createdAt,
    required super.postedAt,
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
      // الرسائل القديمة قد لا تحتوي postedAt.
      postedAt:
          _parseNullableDateTime(json[postedAtEndPoint]) ?? createdAt,
      senderId: json[senderIdEndPoint]?.toString() ?? '',
      isSeen: json[isSeenEndPoint] as bool? ?? false,
      isPending: false,
      isFailed: false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (deliveredAt != null)
        deliveredAtEndPoint: deliveredAt!.toUtc().millisecondsSinceEpoch,
      contentEndPoint: content,
      typeEndPoint: type.name,
      createdAtEndPoint: createdAt.toUtc().millisecondsSinceEpoch,
      postedAtEndPoint: postedAt.toUtc().millisecondsSinceEpoch,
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
      postedAt: entity.postedAt,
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
      postedAt: postedAt,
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
      return value.toUtc();
    }
    if (value is String) {
      final DateTime? parsed = DateTime.tryParse(value);
      return parsed == null
          ? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true)
          : normalizeUtc(parsed);
    }
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt(), isUtc: true);
    }
    return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  }

  static DateTime? _parseNullableDateTime(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is DateTime) {
      return value.toUtc();
    }
    if (value is String) {
      final DateTime? parsed = DateTime.tryParse(value);
      return parsed == null ? null : normalizeUtc(parsed);
    }
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt(), isUtc: true);
    }
    return null;
  }

  static DateTime normalizeUtc(DateTime value) {
    if (value.isUtc) return value;
    return DateTime.utc(
      value.year,
      value.month,
      value.day,
      value.hour,
      value.minute,
      value.second,
      value.millisecond,
      value.microsecond,
    );
  }
}
