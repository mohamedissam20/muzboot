import 'package:equatable/equatable.dart';

import 'conversation_entity.dart';

class ChatScreenEntity extends Equatable {
  final ConversationEntity conversation;

  const ChatScreenEntity({
    required this.conversation,
  });

  @override
  List<Object?> get props => [conversation];
}