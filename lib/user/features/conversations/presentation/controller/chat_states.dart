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
  final ChatPaginationCursor? ownCursor;
  final ChatPaginationCursor? incomingCursor;
  final bool hasMoreOwn;
  final bool hasMoreIncoming;
  final bool isSending;
  final String? otherUserName;
  final String? otherUserImage;
  final String? otherUserId;
  final bool isOtherUserOnline;
  final bool isOtherUserTyping;
  final int? otherUserLastSeenAt;
  final bool isTypingStreamConnected;
  final bool isPresenceStreamConnected;

  const ChatStates({
    required this.loadingState,
    required this.conversationId,
    required this.messages,
    required this.isStreamConnected,
    required this.isLoadingOlder,
    required this.hasMore,
    this.ownCursor,
    this.incomingCursor,
    required this.hasMoreOwn,
    required this.hasMoreIncoming,
    required this.isSending,
    this.otherUserName,
    this.otherUserImage,
    this.otherUserId,
    this.isOtherUserOnline = false,
    this.isOtherUserTyping = false,
    this.otherUserLastSeenAt,
    this.isTypingStreamConnected = false,
    this.isPresenceStreamConnected = false,
  });

  factory ChatStates.initial({
    required String conversationId,
    String? otherUserName,
    String? otherUserImage,
  }) {
    return ChatStates(
      loadingState: Loading(),
      conversationId: conversationId,
      messages: const <MessageEntity>[],
      isStreamConnected: false,
      isLoadingOlder: false,
      hasMore: false,
      ownCursor: null,
      incomingCursor: null,
      hasMoreOwn: false,
      hasMoreIncoming: false,
      isSending: false,
      otherUserName: otherUserName,
      otherUserImage: otherUserImage,
      otherUserId: null,
    );
  }

  ChatStates copyWith({
    LoadingState? loadingState,
    String? conversationId,
    List<MessageEntity>? messages,
    bool? isStreamConnected,
    bool? isLoadingOlder,
    bool? hasMore,
    ChatPaginationCursor? ownCursor,
    ChatPaginationCursor? incomingCursor,
    bool clearCursors = false,
    bool? hasMoreOwn,
    bool? hasMoreIncoming,
    bool? isSending,
    String? otherUserName,
    String? otherUserImage,
    String? otherUserId,
    bool? isOtherUserOnline,
    bool? isOtherUserTyping,
    int? otherUserLastSeenAt,
    bool clearOtherUserLastSeenAt = false,
    bool? isTypingStreamConnected,
    bool? isPresenceStreamConnected,
  }) {
    return ChatStates(
      loadingState: loadingState ?? this.loadingState,
      conversationId: conversationId ?? this.conversationId,
      messages: messages ?? this.messages,
      isStreamConnected: isStreamConnected ?? this.isStreamConnected,
      isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
      hasMore: hasMore ?? this.hasMore,
      ownCursor: clearCursors ? null : (ownCursor ?? this.ownCursor),
      incomingCursor: clearCursors
          ? null
          : (incomingCursor ?? this.incomingCursor),
      hasMoreOwn: hasMoreOwn ?? this.hasMoreOwn,
      hasMoreIncoming: hasMoreIncoming ?? this.hasMoreIncoming,
      isSending: isSending ?? this.isSending,
      otherUserName: otherUserName ?? this.otherUserName,
      otherUserImage: otherUserImage ?? this.otherUserImage,
      otherUserId: otherUserId ?? this.otherUserId,
      isOtherUserOnline: isOtherUserOnline ?? this.isOtherUserOnline,
      isOtherUserTyping: isOtherUserTyping ?? this.isOtherUserTyping,
      otherUserLastSeenAt: clearOtherUserLastSeenAt
          ? null
          : (otherUserLastSeenAt ?? this.otherUserLastSeenAt),
      isTypingStreamConnected:
          isTypingStreamConnected ?? this.isTypingStreamConnected,
      isPresenceStreamConnected:
          isPresenceStreamConnected ?? this.isPresenceStreamConnected,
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
    ownCursor,
    incomingCursor,
    hasMoreOwn,
    hasMoreIncoming,
    isSending,
    otherUserName,
    otherUserImage,
    otherUserId,
    isOtherUserOnline,
    isOtherUserTyping,
    otherUserLastSeenAt,
    isTypingStreamConnected,
    isPresenceStreamConnected,
  ];
}
