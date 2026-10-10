import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:shopping/user/features/conversations/domain/entities/page_cursor.dart';

class ChatStates extends Equatable {
  final LoadingState loadingState;
  final String conversationId;
  final List<MessageEntity> messages;
  final bool isStreamConnected;
  final bool isLoadingOlder;
  final bool hasMore;
  final ChatPaginationCursor? nextCursor;
  final bool isSending;
  final String? otherUserName;
  final String? otherUserImage;

  const ChatStates({
    required this.loadingState,
    required this.conversationId,
    required this.messages,
    required this.isStreamConnected,
    required this.isLoadingOlder,
    required this.hasMore,
    this.nextCursor,
    required this.isSending,
    this.otherUserName,
    this.otherUserImage,
  });

  factory ChatStates.initial({required String conversationId, String? otherUserName, String? otherUserImage}) {
    return ChatStates(
      loadingState: Loading(),
      conversationId: conversationId,
      messages: const <MessageEntity>[],
      isStreamConnected: false,
      isLoadingOlder: false,
      hasMore: false,
      nextCursor: null,
      isSending: false,
      otherUserName: otherUserName,
      otherUserImage: otherUserImage,
    );
  }

  ChatStates copyWith({
    LoadingState? loadingState,
    String? conversationId,
    List<MessageEntity>? messages,
    bool? isStreamConnected,
    bool? isLoadingOlder,
    bool? hasMore,
    ChatPaginationCursor? nextCursor,
    bool? isSending,
    String? otherUserName,
    String? otherUserImage,
  }) {
    return ChatStates(
      loadingState: loadingState ?? this.loadingState,
      conversationId: conversationId ?? this.conversationId,
      messages: messages ?? this.messages,
      isStreamConnected: isStreamConnected ?? this.isStreamConnected,
      isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
      hasMore: hasMore ?? this.hasMore,
      nextCursor: nextCursor ?? this.nextCursor,
      isSending: isSending ?? this.isSending,
      otherUserName: otherUserName ?? this.otherUserName,
      otherUserImage: otherUserImage ?? this.otherUserImage,
    );
  }

  @override
  List<Object?> get props => [
    loadingState,
    conversationId,
    messages,
    isStreamConnected,
    isLoadingOlder,
    hasMore,
    nextCursor,
    isSending,
    otherUserName,
    otherUserImage,
  ];
}
