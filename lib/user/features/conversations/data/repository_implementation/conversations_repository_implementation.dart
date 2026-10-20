import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/sse_service/firebase_streaming_mapper.dart';
import 'package:shopping/user/core/services/remote/sse_service/sse_parser.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

import '../../../../core/failures/failure_mapper.dart';
import '../../domain/entities/conversation_summary_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/entities/page_cursor.dart';
import '../data_source/conversations_remote_data_source_abstraction.dart';
import '../models/conversation_summary_model.dart';
import '../models/message_model.dart';

class ConversationsRepositoryImplementation
    implements ConversationsRepositoryAbstraction {
  final ConversationsRemoteDataSourceAbstraction remoteDataSource;

  const ConversationsRepositoryImplementation({required this.remoteDataSource});

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenConversations({
    required String userId,
    required CancelToken cancelToken,
  }) {
    return _listen(
      cancelToken: cancelToken,
      request: () => remoteDataSource.listenConversations(
        userId: userId,
        cancelToken: cancelToken,
      ),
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
    return _listen(
      cancelToken: cancelToken,
      request: () => remoteDataSource.listenMessages(
        viewerId: viewerId,
        conversationId: conversationId,
        senderId: senderId,
        cancelToken: cancelToken,
      ),
    );
  }

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenTyping({
    required String conversationId,
    required CancelToken cancelToken,
  }) {
    return _listen(
      cancelToken: cancelToken,
      request: () => remoteDataSource.listenTyping(
        conversationId: conversationId,
        cancelToken: cancelToken,
      ),
    );
  }

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenPresence({required String userId, required CancelToken cancelToken}) {
    return _listen(
      cancelToken: cancelToken,
      request: () => remoteDataSource.listenPresence(
        userId: userId,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  _listen({
    required Future<Either<Failure, Response<ResponseBody>>> Function() request,
    required CancelToken cancelToken,
  }) async {
    try {
      final result = await request();

      return result
          .fold<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>(
            (failure) => Left(failure),
            (response) => Right(
              _decodeResponse(response: response, cancelToken: cancelToken),
            ),
          );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  Stream<Either<Failure, Map<String, dynamic>>> _decodeResponse({
    required Response<ResponseBody> response,
    required CancelToken cancelToken,
  }) async* {
    final body = response.data;

    if (body == null) {
      yield Left(
        FailureMapper.fromObject(
          const FormatException('Firebase SSE response body is null.'),
          StackTrace.current,
        ),
      );
      return;
    }

    var snapshot = <String, dynamic>{};

    try {
      final events = FirebaseStreamingMapper.fromSseEvent(
        SseParser.parse(body.stream),
      );

      await for (final event in events) {
        if (cancelToken.isCancelled) {
          return;
        }

        // Firebase can terminate the stream because of permissions
        // or authentication problems.
        if (event.event == 'cancel' || event.event == 'auth_revoked') {
          yield Left(
            FailureMapper.fromObject(
              StateError(
                'Firebase SSE terminated: '
                '${event.event}; data: ${event.data}',
              ),
              StackTrace.current,
            ),
          );
          return;
        }

        // Only these event types modify the database snapshot.
        if (event.event != 'put' && event.event != 'patch') {
          continue;
        }

        // Copy before modifying so previously emitted snapshots
        // cannot be changed by future events.
        final nextSnapshot = _deepCopy(snapshot) as Map<String, dynamic>;

        if (event.event == 'put') {
          _applyPut(snapshot: nextSnapshot, path: event.path, data: event.data);
        } else {
          _applyPatch(
            snapshot: nextSnapshot,
            path: event.path,
            data: event.data,
          );
        }

        snapshot = nextSnapshot;

        yield Right(_deepCopy(snapshot) as Map<String, dynamic>);
      }
    } catch (error, stackTrace) {
      // Cancellation is expected when the caller closes the stream.
      if (cancelToken.isCancelled) {
        return;
      }

      // Parsing, transport and malformed Firebase-event errors
      // are exposed as data instead of escaping as stream errors.
      yield Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  void _applyPut({
    required Map<String, dynamic> snapshot,
    required String? path,
    required dynamic data,
  }) {
    final segments = _pathSegments(path);

    // An empty path means the entire queried snapshot is replaced.
    if (segments.isEmpty) {
      snapshot.clear();

      if (data == null) {
        return;
      }

      if (data is! Map) {
        throw const FormatException(
          'Expected a JSON object for the Firebase root snapshot.',
        );
      }

      snapshot.addAll(_toStringKeyedMap(data));
      return;
    }

    _setAtPath(snapshot: snapshot, segments: segments, value: data);
  }

  void _applyPatch({
    required Map<String, dynamic> snapshot,
    required String? path,
    required dynamic data,
  }) {
    if (data is! Map) {
      throw const FormatException(
        'Expected a JSON object for a Firebase patch event.',
      );
    }

    final baseSegments = _pathSegments(path);

    for (final entry in data.entries) {
      final relativeSegments = _pathSegments(entry.key.toString());

      if (relativeSegments.isEmpty) {
        continue;
      }

      _setAtPath(
        snapshot: snapshot,
        segments: [...baseSegments, ...relativeSegments],
        value: entry.value,
      );
    }
  }

  void _setAtPath({
    required Map<String, dynamic> snapshot,
    required List<String> segments,
    required dynamic value,
  }) {
    if (segments.isEmpty) {
      throw const FormatException(
        'Cannot update a Firebase value without a path.',
      );
    }

    var current = snapshot;

    for (var i = 0; i < segments.length - 1; i++) {
      final key = segments[i];
      final existing = current[key];

      if (existing is Map<String, dynamic>) {
        current = existing;
      } else if (existing is Map) {
        final child = _toStringKeyedMap(existing);
        current[key] = child;
        current = child;
      } else {
        final child = <String, dynamic>{};
        current[key] = child;
        current = child;
      }
    }

    final lastKey = segments.last;

    // In Firebase RTDB, null removes the value at that path.
    if (value == null) {
      current.remove(lastKey);
    } else {
      current[lastKey] = _deepCopy(value);
    }
  }

  List<String> _pathSegments(String? path) {
    if (path == null || path.isEmpty || path == '/') {
      return const [];
    }

    return path
        .split('/')
        .where((segment) => segment.isNotEmpty)
        .toList(growable: false);
  }

  Map<String, dynamic> _toStringKeyedMap(Map source) {
    return {
      for (final entry in source.entries)
        entry.key.toString(): _deepCopy(entry.value),
    };
  }

  dynamic _deepCopy(dynamic value) {
    if (value is Map) {
      return _toStringKeyedMap(value);
    }

    if (value is List) {
      return value.map(_deepCopy).toList();
    }

    return value;
  }

  @override
  Future<Either<Failure, ChatPage>> getOlderConversations({
    required String userId,
    required ChatPaginationCursor cursor,
    required CancelToken cancelToken,
  }) {
    return _loadPage(
      cursor: cursor,
      timestampField: 'lastActivityAt',
      cancelToken: cancelToken,
      request: () => remoteDataSource.getOlderConversations(
        userId: userId,
        cursor: cursor,
        pageSize: 50,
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
    return _loadPage(
      cursor: cursor,
      timestampField: orderBy,
      cancelToken: cancelToken,
      request: () => remoteDataSource.getMessagesPage(
        messageOwnerId: messageOwnerId,
        conversationId: conversationId,
        senderId: senderId,
        orderBy: orderBy,
        cursor: cursor,
        pageSize: 50,
        cancelToken: cancelToken,
      ),
    );
  }

  @override
  Future<Either<Failure, bool>> markMessageDelivered({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required String messageId,
    required CancelToken cancelToken,
  }) async {
    try {
      final result = await remoteDataSource.markMessageDelivered(
        viewerId: viewerId,
        conversationId: conversationId,
        senderId: senderId,
        messageId: messageId,
        cancelToken: cancelToken,
      );
      return result.fold((failure) => Left(failure), (_) => const Right(true));
    } catch (error, stackTrace) {
      if (cancelToken.isCancelled) rethrow;
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, bool>> setTyping({
    required String conversationId,
    required String userId,
    required bool isTyping,
    required CancelToken cancelToken,
  }) async {
    try {
      final result = await remoteDataSource.setTyping(
        conversationId: conversationId,
        userId: userId,
        isTyping: isTyping,
        cancelToken: cancelToken,
      );
      return result.fold((failure) => Left(failure), (_) => const Right(true));
    } catch (error, stackTrace) {
      if (cancelToken.isCancelled) rethrow;
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String conversationId,
    required String senderId,
    required String recipientId,
    required MessageEntity message,
    required CancelToken cancelToken,
  }) async {
    try {
      final messageModel = MessageModel.fromEntity(message);

      final result = await remoteDataSource.sendMessage(
        conversationId: conversationId,
        senderId: senderId,
        recipientId: recipientId,
        messageId: messageModel.id,
        messageData: messageModel.toMap()
          ..[MessageModel.submittedAtEndPoint] = {'.sv': 'timestamp'},
        cancelToken: cancelToken,
      );

      return result.fold((failure) => Left(failure), (_) {
        return Right(
          MessageModel(
            id: messageModel.id,
            content: messageModel.content,
            type: messageModel.type,
            senderId: messageModel.senderId,
            createdAt: messageModel.createdAt,
            submittedAt: messageModel.submittedAt,
            deliveredAt: messageModel.deliveredAt,
            isSeen: messageModel.isSeen,
          ),
        );
      });
    } catch (error, stackTrace) {
      if (cancelToken.isCancelled) rethrow;
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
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

      return result.fold((failure) => Left(failure), (response) {
        final data = response.data;
        if (data == null || data is! Map) {
          throw const FormatException('Conversation summary not found.');
        }
        return Right(
          ConversationSummaryModel.fromJson(
            id: conversationId,
            json: Map<String, dynamic>.from(data),
          ),
        );
      });
    } catch (error, stackTrace) {
      if (cancelToken.isCancelled) rethrow;
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  Future<Either<Failure, ChatPage>> _loadPage({
    required ChatPaginationCursor? cursor,
    required String timestampField,
    required CancelToken cancelToken,
    required Future<Either<Failure, Response<dynamic>>> Function() request,
  }) async {
    try {
      final result = await request();

      return result.fold((failure) => Left(failure), (response) {
        final rawData = response.data;

        if (rawData == null) {
          return const Right(
            ChatPage(items: [], nextCursor: null, hasMore: false),
          );
        }

        if (rawData is! Map) {
          throw const FormatException('Invalid Firebase pagination response.');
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

          if (rawTimestamp is! num &&
              !(timestampField == MessageModel.deliveredAtEndPoint &&
                  rawTimestamp == null)) {
            throw FormatException(
              'Missing or invalid $timestampField: ${entry.key}',
            );
          }

          final timestamp = rawTimestamp is num ? rawTimestamp.toInt() : 0;
          final key = entry.key.toString();

          // endAt includes the cursor itself.
          if (cursor != null &&
              key == cursor.key &&
              timestamp == cursor.timestamp) {
            continue;
          }

          entries.add(
            _TimestampedChatItem(id: key, timestamp: timestamp, data: data),
          );
        }

        // Firebase REST does not guarantee that JSON map entries
        // arrive in the desired order, so sort locally.
        entries.sort((a, b) {
          final timestampComparison = b.timestamp.compareTo(a.timestamp);

          if (timestampComparison != 0) {
            return timestampComparison;
          }

          return b.id.compareTo(a.id);
        });

        final hasMore = entries.length > 50;
        final pageEntries = entries.take(50).toList();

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
      if (cancelToken.isCancelled) {
        rethrow;
      }

      return Left(FailureMapper.fromObject(error, stackTrace));
    }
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
