import 'package:equatable/equatable.dart';

enum MessageType { text, image, video, audio, file }

class MessageEntity extends Equatable {
  final String id;
  final DateTime? deliveredAt;
  final String content;
  final MessageType type;
  final DateTime createdAt;
  final DateTime submittedAt;
  final String senderId;
  final bool isSeen;
  final bool isPending;
  final bool isFailed;

  const MessageEntity({
    required this.id,
    required this.deliveredAt,
    required this.content,
    required this.type,
    required this.createdAt,
    required this.submittedAt,
    required this.senderId,
    required this.isSeen,
    this.isPending = false,
    this.isFailed = false,
  });

  MessageEntity copyWith({
    DateTime? deliveredAt,
    DateTime? createdAt,
    DateTime? submittedAt,
    String? content,
    MessageType? type,
    bool? isSeen,
    bool? isPending,
    bool? isFailed,
  }) {
    return MessageEntity(
      id: id,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      content: content ?? this.content,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      submittedAt: submittedAt ?? this.submittedAt,
      senderId: senderId,
      isSeen: isSeen ?? this.isSeen,
      isPending: isPending ?? this.isPending,
      isFailed: isFailed ?? this.isFailed,
    );
  }

  @override
  List<Object?> get props => [
    id,
    deliveredAt,
    content,
    type,
    createdAt,
    submittedAt,
    senderId,
    isSeen,
    isPending,
    isFailed,
  ];
}
