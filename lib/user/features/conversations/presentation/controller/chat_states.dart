import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';

class ChatStates extends Equatable {
  final LoadingState loadingState;
  final String conversationId;
  final List<MessageEntity> messages;
  final bool isLoadingOlder;
  final bool isSending;
  final String? otherUserName;
  final String? otherUserImage;
  final String? otherUserId;
  final bool isOtherUserOnline;
  final bool isOtherUserTyping;
  final int? otherUserLastSeenAt;
  final bool isPresenceStreamConnected;

  const ChatStates({
    required this.loadingState,
    required this.conversationId,
    required this.messages,
    required this.isLoadingOlder,
    required this.isSending,
    this.otherUserName,
    this.otherUserImage,
    this.otherUserId,
    this.isOtherUserOnline = false,
    this.isOtherUserTyping = false,
    this.otherUserLastSeenAt,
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
      isLoadingOlder: false,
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
    bool? isLoadingOlder,
    bool? isSending,
    String? otherUserName,
    String? otherUserImage,
    String? otherUserId,
    bool? isOtherUserOnline,
    bool? isOtherUserTyping,
    int? otherUserLastSeenAt,
    bool clearOtherUserLastSeenAt = false,
    bool? isPresenceStreamConnected,
  }) {
    return ChatStates(
      loadingState: loadingState ?? this.loadingState,
      conversationId: conversationId ?? this.conversationId,
      messages: messages ?? this.messages,
      isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
      isSending: isSending ?? this.isSending,
      otherUserName: otherUserName ?? this.otherUserName,
      otherUserImage: otherUserImage ?? this.otherUserImage,
      otherUserId: otherUserId ?? this.otherUserId,
      isOtherUserOnline: isOtherUserOnline ?? this.isOtherUserOnline,
      isOtherUserTyping: isOtherUserTyping ?? this.isOtherUserTyping,
      otherUserLastSeenAt: clearOtherUserLastSeenAt
          ? null
          : (otherUserLastSeenAt ?? this.otherUserLastSeenAt),
      isPresenceStreamConnected:
          isPresenceStreamConnected ?? this.isPresenceStreamConnected,
    );
  }

  @override
  List<Object?> get props => [
    loadingState,
    conversationId,
    messages,
    isLoadingOlder,
    isSending,
    otherUserName,
    otherUserImage,
    otherUserId,
    isOtherUserOnline,
    isOtherUserTyping,
    otherUserLastSeenAt,
    isPresenceStreamConnected,
  ];
}
