import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_summary_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_search_result_entity.dart';

class ConversationsStates extends Equatable {
  final LoadingState loadingState;
  final Map<String, ConversationSummaryEntity> summariesById;
  final Map<String, UserEntity> participantsById;
  final Set<String> loadingParticipantIds;
  final bool isLoadingMore;
  final bool isSearchState;
  final String searchQuery;
  final LoadingState searchLoadingState;
  final List<ConversationSearchResultEntity> searchedConversations;

  const ConversationsStates({
    required this.loadingState,
    required this.summariesById,
    required this.participantsById,
    required this.loadingParticipantIds,
    required this.isLoadingMore,
    required this.isSearchState,
    this.searchQuery = '',
    required this.searchLoadingState,
    required this.searchedConversations,
  });

  factory ConversationsStates.initial() {
    return ConversationsStates(
      loadingState: Loading(),
      summariesById: const <String, ConversationSummaryEntity>{},
      participantsById: const <String, UserEntity>{},
      loadingParticipantIds: const <String>{},
      isLoadingMore: false,
      isSearchState: false,
      searchQuery: '',
      searchLoadingState: SuccessfulLoading(),
      searchedConversations: const <ConversationSearchResultEntity>[],
    );
  }

  ConversationsStates copyWith({
    LoadingState? loadingState,
    Map<String, ConversationSummaryEntity>? summariesById,
    Map<String, UserEntity>? participantsById,
    Set<String>? loadingParticipantIds,
    bool? isLoadingMore,
    bool? isSearchState,
    String? searchQuery,
    LoadingState? searchLoadingState,
    List<ConversationSearchResultEntity>? searchedConversations,
  }) {
    return ConversationsStates(
      loadingState: loadingState ?? this.loadingState,
      summariesById: summariesById ?? this.summariesById,
      participantsById: participantsById ?? this.participantsById,
      loadingParticipantIds:
          loadingParticipantIds ?? this.loadingParticipantIds,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isSearchState: isSearchState ?? this.isSearchState,
      searchQuery: searchQuery ?? this.searchQuery,
      searchLoadingState: searchLoadingState ?? this.searchLoadingState,
      searchedConversations:
          searchedConversations ?? this.searchedConversations,
    );
  }

  @override
  List<Object?> get props => [
    loadingState,
    summariesById,
    participantsById,
    loadingParticipantIds,
    isLoadingMore,
    isSearchState,
    searchQuery,
    searchLoadingState,
    searchedConversations,
  ];
}
