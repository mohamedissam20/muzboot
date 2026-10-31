import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_summary_entity.dart';

class ConversationSearchResultEntity extends Equatable {
  final ConversationSummaryEntity summary;
  final UserEntity participant;

  const ConversationSearchResultEntity({
    required this.summary,
    required this.participant,
  });

  @override
  List<Object?> get props => [summary, participant];
}
