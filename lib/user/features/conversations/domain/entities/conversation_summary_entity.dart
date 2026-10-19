import 'package:equatable/equatable.dart';

class ConversationSummaryEntity extends Equatable {
  final String id;
  final String otherUserId;
  final int lastActivityAt;
  final String? lastMessageContent;
  final String? lastMessageSenderId;
  final int? lastMessageCreatedAt;
  final int unreadCount;

  const ConversationSummaryEntity({
    required this.id,
    required this.otherUserId,
    required this.lastActivityAt,
    required this.lastMessageContent,
    required this.lastMessageSenderId,
    required this.lastMessageCreatedAt,
    required this.unreadCount,
  });

  @override
  List<Object?> get props => [
    id,
    otherUserId,
    lastActivityAt,
    lastMessageContent,
    lastMessageSenderId,
    lastMessageCreatedAt,
    unreadCount,
  ];
}
