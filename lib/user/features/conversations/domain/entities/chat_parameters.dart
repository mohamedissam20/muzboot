import 'package:equatable/equatable.dart';

class ChatParameters extends Equatable {
  final String conversationId;
  final String? otherUserId;
  final String? otherUserName;
  final String? otherUserImage;

  const ChatParameters({
    required this.conversationId,
    this.otherUserId,
    this.otherUserName,
    this.otherUserImage,
  });

  @override
  List<Object?> get props => [
    conversationId,
    otherUserId,
    otherUserName,
    otherUserImage,
  ];
}
