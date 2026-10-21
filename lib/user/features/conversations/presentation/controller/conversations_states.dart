import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_summary_entity.dart';

class ConversationsStates extends Equatable {
  final LoadingState loadingState;
  final Map<String, ConversationSummaryEntity> summariesById;
  final Map<String, UserEntity> participantsById;
  final Set<String> loadingParticipantIds;
  final bool isLoadingMore;
  final String searchQuery;

  const ConversationsStates({
    required this.loadingState,
    required this.summariesById,
    required this.participantsById,
    required this.loadingParticipantIds,
    required this.isLoadingMore,
    this.searchQuery = '',
  });

  factory ConversationsStates.initial() {
    return ConversationsStates(
      loadingState: Loading(),
      summariesById: const <String, ConversationSummaryEntity>{},
      participantsById: const <String, UserEntity>{},
      loadingParticipantIds: const <String>{},
      isLoadingMore: false,
      searchQuery: '',
    );
  }

  ConversationsStates copyWith({
    LoadingState? loadingState,
    Map<String, ConversationSummaryEntity>? summariesById,
    Map<String, UserEntity>? participantsById,
    Set<String>? loadingParticipantIds,
    bool? isLoadingMore,
    String? searchQuery,
  }) {
    return ConversationsStates(
      loadingState: loadingState ?? this.loadingState,
      summariesById: summariesById ?? this.summariesById,
      participantsById: participantsById ?? this.participantsById,
      loadingParticipantIds:
          loadingParticipantIds ?? this.loadingParticipantIds,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
    loadingState,
    summariesById,
    participantsById,
    loadingParticipantIds,
    isLoadingMore,
    searchQuery,
  ];
}
