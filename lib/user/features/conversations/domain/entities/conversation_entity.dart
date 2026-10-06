import 'package:equatable/equatable.dart';

import 'member_entity.dart';
import 'message_entity.dart';

enum ConversationType { direct, group}

class ConversationEntity extends Equatable {
  final String id;
  final String type;
  final DateTime createdAt;
  final String createdBy;
  final Map<String, MemberEntity> members;
  final Map<String, MessageEntity> messages;
  final Map<String, bool> typing;

  const ConversationEntity({
    required this.id,
    required this.type,
    required this.createdAt,
    required this.createdBy,
    required this.members,
    required this.messages,
    required this.typing,
  });

  @override
  List<Object?> get props => [
    id,
    type,
    createdAt,
    createdBy,
    members,
    messages,
    typing,
  ];
}