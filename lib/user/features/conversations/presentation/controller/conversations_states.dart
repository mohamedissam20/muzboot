import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_summary_entity.dart';

class ConversationsStates extends Equatable {
  final LoadingState loadingState;
  final Map<String, ConversationSummaryEntity> summariesById;
  final bool isLoadingMore;
  final String searchQuery;

  const ConversationsStates({
    required this.loadingState,
    required this.summariesById,
    required this.isLoadingMore,
    this.searchQuery = '',
  });

  factory ConversationsStates.initial() {
    return ConversationsStates(
      loadingState: Loading(),
      summariesById: const <String, ConversationSummaryEntity>{},
      isLoadingMore: false,
      searchQuery: '',
    );
  }

  ConversationsStates copyWith({
    LoadingState? loadingState,
    Map<String, ConversationSummaryEntity>? summariesById,
    bool? isLoadingMore,
    String? searchQuery,
  }) {
    return ConversationsStates(
      loadingState: loadingState ?? this.loadingState,
      summariesById: summariesById ?? this.summariesById,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
    loadingState,
    summariesById,
    isLoadingMore,
    searchQuery,
  ];
}
