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
