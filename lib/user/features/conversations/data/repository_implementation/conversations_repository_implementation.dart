import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/sse_service/firebase_streaming_mapper.dart';
import 'package:shopping/user/core/services/remote/sse_service/sse_streaming_method.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

import '../../domain/entities/conversation_summary_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/entities/page_cursor.dart';
import '../data_source/conversations_remote_data_source_abstraction.dart';
import '../models/conversation_summary_model.dart';
import '../models/message_model.dart';

class ConversationsRepositoryImplementation
    implements ConversationsRepositoryAbstraction {
  static const int _pageSize = 50;
  static const String _lastActivityAtField = 'lastActivityAt';
  static const Map<String, dynamic> _serverTimestamp = {'.sv': 'timestamp'};
  static const Map<String, dynamic> _incrementUnreadCount = {
    '.sv': {'increment': 1},
  };

  final ConversationsRemoteDataSourceAbstraction remoteDataSource;

  const ConversationsRepositoryImplementation({required this.remoteDataSource});

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenConversations({
    required String userId,
    required CancelToken cancelToken,
  }) {
    return SseStreamingMethod.listen<Map<String, dynamic>>(
      cancelToken: cancelToken,
      request: () => remoteDataSource.listenConversations(
        userId: userId,
        cancelToken: cancelToken,
      ),
      mapper: FirebaseStreamingMapper.toSnapshots,
    );
  }

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenMessages({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required CancelToken cancelToken,
  }) {
    return SseStreamingMethod.listen<Map<String, dynamic>>(
      cancelToken: cancelToken,
      request: () => remoteDataSource.listenMessages(
        viewerId: viewerId,
        conversationId: conversationId,
        senderId: senderId,
        cancelToken: cancelToken,
      ),
      mapper: FirebaseStreamingMapper.toSnapshots,
    );
  }

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenTyping({
    required String conversationId,
    required CancelToken cancelToken,
  }) {
    return SseStreamingMethod.listen<Map<String, dynamic>>(
      cancelToken: cancelToken,
      request: () => remoteDataSource.listenTyping(
        conversationId: conversationId,
        cancelToken: cancelToken,
      ),
      mapper: FirebaseStreamingMapper.toSnapshots,
    );
  }

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenPresence({required String userId, required CancelToken cancelToken}) {
    return SseStreamingMethod.listen<Map<String, dynamic>>(
      cancelToken: cancelToken,
      request: () => remoteDataSource.listenPresence(
        userId: userId,
        cancelToken: cancelToken,
      ),
      mapper: FirebaseStreamingMapper.toSnapshots,
    );
  }

  @override
  Future<Either<Failure, ConversationSummaryEntity>> getConversationSummary({
    required String userId,
    required String conversationId,
    required CancelToken cancelToken,
  }) async {
    try {
      final result = await remoteDataSource.getConversationSummary(
        userId: userId,
        conversationId: conversationId,
        cancelToken: cancelToken,
      );

      return result.fold<Either<Failure, ConversationSummaryEntity>>(Left.new, (
        response,
      ) {
        final data = response.data;
        if (data is! Map) {
          throw const FormatException('Conversation summary is missing.');
        }

        return Right(
          ConversationSummaryModel.fromJson(
            id: conversationId,
            json: Map<String, dynamic>.from(data),
          ),
        );
      });
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, ChatPage>> getOlderConversations({
    required String userId,
    required ChatPaginationCursor cursor,
    required CancelToken cancelToken,
  }) {
    return _loadPage(
      cursor: cursor,
      timestampField: _lastActivityAtField,
      pageSize: _pageSize,
      request: () => remoteDataSource.getOlderConversations(
        userId: userId,
        cursor: cursor,
        pageSize: _pageSize,
        cancelToken: cancelToken,
      ),
    );
  }

  @override
  Future<Either<Failure, ChatPage>> getMessagesPage({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required String orderBy,
    ChatPaginationCursor? cursor,
    required CancelToken cancelToken,
  }) {
    const supportedFields = {
      MessageModel.createdAtEndPoint,
      MessageModel.deliveredAtEndPoint,
    };
    if (!supportedFields.contains(orderBy)) {
      return _invalidOrderBy(orderBy);
    }

    return _loadPage(
      cursor: cursor,
      timestampField: orderBy,
      pageSize: _pageSize,
      request: () => remoteDataSource.getMessagesPage(
        messageOwnerId: messageOwnerId,
        conversationId: conversationId,
        senderId: senderId,
        orderBy: orderBy,
        cursor: cursor,
        pageSize: _pageSize,
        cancelToken: cancelToken,
      ),
    );
  }

  @override
  Future<Either<Failure, bool>> updateMessageReceipt({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required String messageId,
    required bool markDeliveredAt,
    required bool markSeen,
    required CancelToken cancelToken,
  }) async {
    final messagePath =
        'userChats/$viewerId/$conversationId/messages/$senderId/$messageId';
    final updates = <String, dynamic>{};
    if (markDeliveredAt) {
      updates['$messagePath/deliveredAt'] = _serverTimestamp;
    }
    if (markSeen) {
      updates['$messagePath/isSeen'] = true;
      updates['conversationsByUser/$viewerId/$conversationId/unreadCount'] = 0;
    }
    if (updates.isEmpty) return const Right(true);

    final result = await remoteDataSource.patchChatData(
      data: updates,
      cancelToken: cancelToken,
    );

    return result.fold(Left.new, (_) => const Right(true));
  }

  @override
  Future<Either<Failure, bool>> setTyping({
    required String conversationId,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final result = await remoteDataSource.putChatData(
      path: 'chats/conversations/$conversationId/typing/$userId',
      data: {'lastTypingAt': _serverTimestamp},
      cancelToken: cancelToken,
    );

    return result.fold(Left.new, (_) => const Right(true));
  }

  @override
  Future<Either<Failure, bool>> updatePresence({
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final result = await remoteDataSource.putChatData(
      path: 'chats/presence/$userId',
      data: {'lastSeen': _serverTimestamp},
      cancelToken: cancelToken,
    );

    return result.fold(Left.new, (_) => const Right(true));
  }

  @override
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String conversationId,
    required String senderId,
    required String recipientId,
    required MessageEntity message,
    required CancelToken cancelToken,
  }) async {
    if (senderId.isEmpty || recipientId.isEmpty || message.id.isEmpty) {
      return Left(
        FailureMapper.fromObject(
          ArgumentError('Sender, recipient, and message IDs are required.'),
          StackTrace.current,
        ),
      );
    }
    if (message.senderId != senderId) {
      return Left(
        FailureMapper.fromObject(
          ArgumentError.value(
            message.senderId,
            'message.senderId',
            'Must match senderId.',
          ),
          StackTrace.current,
        ),
      );
    }

    // A timed-out request may already have committed on Firebase. Reuse that
    // canonical record so retrying cannot reset read receipts or increment the
    // recipient's unread count a second time.
    final existingMessageResult = await remoteDataSource.getMessage(
      messageOwnerId: recipientId,
      conversationId: conversationId,
      senderId: senderId,
      messageId: message.id,
      cancelToken: cancelToken,
    );
    Response<dynamic>? existingMessageResponse;
    Failure? lookupFailure;
    existingMessageResult.fold(
      (failure) => lookupFailure = failure,
      (response) => existingMessageResponse = response,
    );
    if (lookupFailure != null) return Left(lookupFailure!);

    final existingData = existingMessageResponse?.data;
    if (existingData != null) {
      if (existingData is! Map) {
        return Left(
          FailureMapper.fromObject(
            const FormatException('Invalid existing Firebase message.'),
            StackTrace.current,
          ),
        );
      }
      final data = Map<String, dynamic>.from(existingData)
        ..[MessageModel.idEndPoint] = message.id
        ..putIfAbsent(MessageModel.senderIdEndPoint, () => senderId);
      return Right(MessageModel.fromJson(data).toEntity());
    }

    final messageModel = MessageModel.fromEntity(message);
    final messageData = messageModel.toMap()
      ..[MessageModel.submittedAtEndPoint] = _serverTimestamp;
    final lastMessage = {
      'content': messageModel.content,
      'senderId': senderId,
      // Keep the summary's message time aligned with the stored message.
      'createdAt': messageModel.createdAt.millisecondsSinceEpoch,
    };

    final updates = <String, dynamic>{
      'userChats/$recipientId/$conversationId/messages/$senderId/${messageModel.id}':
          messageData,
      'conversationsByUser/$senderId/$conversationId/lastActivityAt':
          _serverTimestamp,
      'conversationsByUser/$senderId/$conversationId/otherUserId': recipientId,
      'conversationsByUser/$senderId/$conversationId/lastMessage': lastMessage,
      'conversationsByUser/$recipientId/$conversationId/lastActivityAt':
          _serverTimestamp,
      'conversationsByUser/$recipientId/$conversationId/otherUserId': senderId,
      'conversationsByUser/$recipientId/$conversationId/lastMessage':
          lastMessage,
      'conversationsByUser/$recipientId/$conversationId/unreadCount':
          _incrementUnreadCount,
    };

    // The message has one canonical copy in the recipient's inbox. The
    // sender displays its optimistic copy and pages it from that inbox too.
    final result = await remoteDataSource.patchChatData(
      data: updates,
      cancelToken: cancelToken,
    );

    return result.fold(
      Left.new,
      (_) => Right(
        MessageModel(
          id: messageModel.id,
          content: messageModel.content,
          type: messageModel.type,
          senderId: messageModel.senderId,
          createdAt: messageModel.createdAt,
          submittedAt: messageModel.submittedAt,
          deliveredAt: messageModel.deliveredAt,
          isSeen: messageModel.isSeen,
        ).toEntity(),
      ),
    );
  }

  Future<Either<Failure, ChatPage>> _loadPage({
    required ChatPaginationCursor? cursor,
    required String timestampField,
    required int pageSize,
    required Future<Either<Failure, Response<dynamic>>> Function() request,
  }) async {
    try {
      final result = await request();

      return result.fold<Either<Failure, ChatPage>>(Left.new, (response) {
        final rawData = response.data;
        if (rawData == null) {
          return const Right(
            ChatPage(items: [], nextCursor: null, hasMore: false),
          );
        }
        if (rawData is! Map) {
          throw const FormatException('Invalid Firebase pagination data.');
        }

        final entries = <_TimestampedChatItem>[];
        for (final entry in rawData.entries) {
          if (entry.value is! Map) {
            throw FormatException(
              'Invalid item in Firebase response: ${entry.key}',
            );
          }

          final data = Map<String, dynamic>.from(entry.value as Map);
          final rawTimestamp = data[timestampField];
          final isUndeliveredMessage =
              timestampField == MessageModel.deliveredAtEndPoint &&
              rawTimestamp == null;

          if (rawTimestamp is! num && !isUndeliveredMessage) {
            throw FormatException(
              'Missing or invalid $timestampField for item ${entry.key}.',
            );
          }

          final timestamp = rawTimestamp is num ? rawTimestamp.toInt() : 0;
          final key = entry.key.toString();

          // Firebase's endAt query includes its cursor item.
          if (cursor != null &&
              key == cursor.key &&
              timestamp == cursor.timestamp) {
            continue;
          }

          entries.add(
            _TimestampedChatItem(id: key, timestamp: timestamp, data: data),
          );
        }

        // RTDB returns an object keyed by IDs; sort explicitly before paging.
        entries.sort((a, b) {
          final timestampComparison = b.timestamp.compareTo(a.timestamp);
          return timestampComparison != 0
              ? timestampComparison
              : b.id.compareTo(a.id);
        });

        final hasMore = entries.length > pageSize;
        final pageEntries = entries.take(pageSize).toList(growable: false);
        final items = pageEntries
            .map((entry) => ChatPageItem(id: entry.id, data: entry.data))
            .toList(growable: false);
        final lastItem = pageEntries.isEmpty ? null : pageEntries.last;

        return Right(
          ChatPage(
            items: items,
            nextCursor: lastItem == null
                ? null
                : ChatPaginationCursor(
                    timestamp: lastItem.timestamp,
                    key: lastItem.id,
                  ),
            hasMore: hasMore,
          ),
        );
      });
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  Future<Either<Failure, ChatPage>> _invalidOrderBy(String orderBy) async {
    return Left(
      FailureMapper.fromObject(
        ArgumentError.value(orderBy, 'orderBy', 'Unsupported message field.'),
        StackTrace.current,
      ),
    );
  }
}

class _TimestampedChatItem {
  final String id;
  final int timestamp;
  final Map<String, dynamic> data;

  const _TimestampedChatItem({
    required this.id,
    required this.timestamp,
    required this.data,
  });
}
