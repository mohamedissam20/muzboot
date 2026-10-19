import 'package:shopping/user/features/conversations/domain/entities/conversation_summary_entity.dart';

class ConversationSummaryModel extends ConversationSummaryEntity {
  const ConversationSummaryModel({
    required super.id,
    required super.otherUserId,
    required super.lastActivityAt,
    required super.lastMessageContent,
    required super.lastMessageSenderId,
    required super.lastMessageCreatedAt,
    required super.unreadCount,
  });

  factory ConversationSummaryModel.fromJson({
    required String id,
    required Map<String, dynamic> json,
  }) {
    final lastMessage = json['lastMessage'] is Map
        ? Map<String, dynamic>.from(json['lastMessage'] as Map)
        : const <String, dynamic>{};

    return ConversationSummaryModel(
      id: id,
      otherUserId: json['otherUserId']?.toString() ?? '',
      lastActivityAt: _toInt(json['lastActivityAt']),
      lastMessageContent: lastMessage['content']?.toString(),
      lastMessageSenderId: lastMessage['senderId']?.toString(),
      lastMessageCreatedAt: _toNullableInt(lastMessage['createdAt']),
      unreadCount: _toInt(json['unreadCount']),
    );
  }

  static int _toInt(dynamic value) => _toNullableInt(value) ?? 0;

  static int? _toNullableInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }
}
