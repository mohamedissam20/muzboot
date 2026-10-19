import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_summary_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/page_cursor.dart';

class ConversationsStates extends Equatable {
  final LoadingState loadingState;
  final bool isIdsStreamConnected;
  final List<String> conversationIds;
  final Map<String, ConversationSummaryEntity> summariesById;
  final bool isLoadingMore;
  final bool hasMore;
  final ChatPaginationCursor? nextCursor;
  final String searchQuery;

  const ConversationsStates({
    required this.loadingState,
    required this.isIdsStreamConnected,
    required this.conversationIds,
    required this.summariesById,
    required this.isLoadingMore,
    required this.hasMore,
    this.nextCursor,
    this.searchQuery = '',
  });

  factory ConversationsStates.initial() {
    return ConversationsStates(
      loadingState: Loading(),
      isIdsStreamConnected: false,
      conversationIds: const <String>[],
      summariesById: const <String, ConversationSummaryEntity>{},
      isLoadingMore: false,
      hasMore: false,
      nextCursor: null,
      searchQuery: '',
    );
  }

  ConversationsStates copyWith({
    LoadingState? loadingState,
    bool? isIdsStreamConnected,
    List<String>? conversationIds,
    Map<String, ConversationSummaryEntity>? summariesById,
    bool? isLoadingMore,
    bool? hasMore,
    ChatPaginationCursor? nextCursor,
    String? searchQuery,
  }) {
    return ConversationsStates(
      loadingState: loadingState ?? this.loadingState,
      isIdsStreamConnected: isIdsStreamConnected ?? this.isIdsStreamConnected,
      conversationIds: conversationIds ?? this.conversationIds,
      summariesById: summariesById ?? this.summariesById,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      nextCursor: nextCursor ?? this.nextCursor,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
    loadingState,
    isIdsStreamConnected,
    conversationIds,
    summariesById,
    isLoadingMore,
    hasMore,
    nextCursor,
    searchQuery,
  ];
}
