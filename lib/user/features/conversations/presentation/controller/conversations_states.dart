import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/domain/entities/chat_screen_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/page_cursor.dart';

class ConversationsStates extends Equatable {
  final LoadingState loadingState;
  final bool isIdsStreamConnected;
  final List<String> conversationIds;
  final Map<String, ChatScreenEntity> chatScreensById;
  final bool isLoadingMore;
  final bool hasMore;
  final ChatPaginationCursor? nextCursor;
  final String searchQuery;

  const ConversationsStates({
    required this.loadingState,
    required this.isIdsStreamConnected,
    required this.conversationIds,
    required this.chatScreensById,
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
      chatScreensById: const <String, ChatScreenEntity>{},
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
    Map<String, ChatScreenEntity>? chatScreensById,
    bool? isLoadingMore,
    bool? hasMore,
    ChatPaginationCursor? nextCursor,
    String? searchQuery,
  }) {
    return ConversationsStates(
      loadingState: loadingState ?? this.loadingState,
      isIdsStreamConnected: isIdsStreamConnected ?? this.isIdsStreamConnected,
      conversationIds: conversationIds ?? this.conversationIds,
      chatScreensById: chatScreensById ?? this.chatScreensById,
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
    chatScreensById,
    isLoadingMore,
    hasMore,
    nextCursor,
    searchQuery,
  ];
}
