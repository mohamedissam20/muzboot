import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/core/services/remote/sse_service/firebase_streaming_mapper.dart';
import 'package:shopping/user/core/services/remote/sse_service/sse_streaming_method.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

import '../../domain/entities/conversation_summary_entity.dart';
import '../../domain/entities/conversation_search_result_entity.dart';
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
      request: (attemptToken) => remoteDataSource.listenConversations(
        userId: userId,
        cancelToken: attemptToken,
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
      request: (attemptToken) => remoteDataSource.listenMessages(
        viewerId: viewerId,
        conversationId: conversationId,
        senderId: senderId,
        cancelToken: attemptToken,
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
      request: (attemptToken) => remoteDataSource.listenTyping(
        conversationId: conversationId,
        cancelToken: attemptToken,
      ),
      mapper: FirebaseStreamingMapper.toSnapshots,
    );
  }

  @override
  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>>
  listenPresence({required String userId, required CancelToken cancelToken}) {
    return SseStreamingMethod.listen<Map<String, dynamic>>(
      cancelToken: cancelToken,
      request: (attemptToken) => remoteDataSource.listenPresence(
        userId: userId,
        cancelToken: attemptToken,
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
    final Either<Failure, Response> result = await remoteDataSource
        .getConversationSummary(
          userId: userId,
          conversationId: conversationId,
          cancelToken: cancelToken,
        );
    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a conversation summary failure'),
        ),
      );
    }
    final Response response = result.getOrElse(
      () => throw StateError('Expected a conversation summary response'),
    );

    try {
      final Object? data = response.data;
      if (data is! Map) {
        throw const FormatException('Conversation summary is missing.');
      }

      return Right(
        ConversationSummaryModel.fromJson(
          id: conversationId,
          json: Map<String, dynamic>.from(data),
        ),
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, List<ConversationSearchResultEntity>>>
  searchConversationsByName({
    required String userId,
    required String searchText,
    required CancelToken cancelToken,
  }) async {
    final List<String> nameParts = searchText.trim().split(RegExp(r'\s+'));
    final String firstNameQuery = nameParts.first;
    final String lastNameQuery = nameParts.length > 1
        ? nameParts.skip(1).join(' ')
        : searchText;
    final List<Either<Failure, Response<dynamic>>> nameSearchResults =
        await Future.wait(<Future<Either<Failure, Response<dynamic>>>>[
          remoteDataSource.searchUsersByName(
            searchText: firstNameQuery,
            fieldPath: UserModel.firstnameEndPoint,
            cancelToken: cancelToken,
          ),
          remoteDataSource.searchUsersByName(
            searchText: lastNameQuery,
            fieldPath: UserModel.lastnameEndPoint,
            cancelToken: cancelToken,
          ),
        ]);

    if (cancelToken.isCancelled) return const Right([]);

    late final Map<String, UserEntity> usersById;
    try {
      final List<Map<String, UserEntity>> usersByNameField =
          <Map<String, UserEntity>>[
            <String, UserEntity>{},
            <String, UserEntity>{},
          ];
      for (int index = 0; index < nameSearchResults.length; index++) {
        final Either<Failure, Response<dynamic>> result =
            nameSearchResults[index];
        if (result.isLeft()) {
          return Left(
            result.swap().getOrElse(() => throw StateError('No failure')),
          );
        }

        final Response<dynamic> response = result.getOrElse(
          () => throw StateError('No response'),
        );
        final Object? documents = response.data;
        if (documents is! List) {
          throw const FormatException('Invalid user search response.');
        }

        for (final Object? row in documents) {
          if (row is! Map || row['document'] is! Map) continue;
          final Map<String, dynamic> document = Map<String, dynamic>.from(
            row['document'] as Map,
          );
          final Object? rawFields = document['fields'];
          if (rawFields is! Map) continue;

          final Map<String, dynamic> fields =
              Map<String, dynamic>.from(rawFields).map(
                (key, value) => MapEntry(
                  key,
                  value is Map
                      ? FirestoreMapper.fromFirestoreValue(
                          Map<String, dynamic>.from(value),
                        )
                      : null,
                ),
              );
          final String? documentId = document['name']
              ?.toString()
              .split('/')
              .last;
          final String participantId =
              fields[UserModel.idEndPoint]?.toString().trim().isNotEmpty == true
              ? fields[UserModel.idEndPoint].toString()
              : documentId ?? '';
          if (participantId.isEmpty || participantId == userId) continue;

          usersByNameField[index].putIfAbsent(
            participantId,
            () => UserEntity(
              id: participantId,
              firstname: fields[UserModel.firstnameEndPoint]?.toString() ?? '',
              lastname: fields[UserModel.lastnameEndPoint]?.toString() ?? '',
              image: fields[UserModel.imageEndPoint]?.toString(),
              phone: '',
              email: '',
              lat: null,
              lng: null,
              writtenLocation: '',
              pin: null,
              countryKey: '',
              countryCode: '',
            ),
          );
        }
      }

      usersById = <String, UserEntity>{};
      if (nameParts.length == 1) {
        usersById
          ..addAll(usersByNameField[0])
          ..addAll(usersByNameField[1]);
      } else {
        for (final entry in usersByNameField[0].entries) {
          final UserEntity participant = entry.value;
          if (!usersByNameField[1].containsKey(entry.key)) continue;
          if (!participant.firstname.toLowerCase().startsWith(
                firstNameQuery.toLowerCase(),
              ) ||
              !participant.lastname.toLowerCase().startsWith(
                lastNameQuery.toLowerCase(),
              )) {
            continue;
          }
          usersById[entry.key] = participant;
        }
      }
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }

    if (cancelToken.isCancelled || usersById.isEmpty) return const Right([]);

    final Either<Failure, Response<dynamic>> conversationsResult =
        await remoteDataSource.getConversationSummariesForUser(
          userId: userId,
          cancelToken: cancelToken,
        );
    if (cancelToken.isCancelled) return const Right([]);
    if (conversationsResult.isLeft()) {
      return Left(
        conversationsResult.swap().getOrElse(
          () => throw StateError('No failure'),
        ),
      );
    }

    final Response<dynamic> conversationsResponse = conversationsResult
        .getOrElse(() => throw StateError('No response'));
    final Object? conversations = conversationsResponse.data;
    if (conversations is! Map) return const Right([]);

    final List<ConversationSearchResultEntity> searchResults =
        <ConversationSearchResultEntity>[];
    for (final MapEntry<Object?, Object?> entry in conversations.entries) {
      if (entry.value is! Map) continue;
      try {
        final ConversationSummaryEntity summary =
            ConversationSummaryModel.fromJson(
              id: entry.key.toString(),
              json: Map<String, dynamic>.from(entry.value as Map),
            );
        final UserEntity? participant = usersById[summary.otherUserId];
        if (participant == null) continue;
        searchResults.add(
          ConversationSearchResultEntity(
            summary: summary,
            participant: participant,
          ),
        );
      } catch (_) {
        // نتجاوز السجل غير السليم ونكمل عرض بقية نتائج البحث.
      }
    }

    searchResults.sort(
      (a, b) => b.summary.lastActivityAt.compareTo(a.summary.lastActivityAt),
    );
    return Right(searchResults);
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
    int pageSize = _pageSize,
    required CancelToken cancelToken,
  }) {
    const supportedFields = {
      MessageModel.createdAtEndPoint,
      MessageModel.deliveredAtEndPoint,
      MessageModel.submittedAtEndPoint,
    };
    if (!supportedFields.contains(orderBy)) {
      return _invalidOrderBy(orderBy);
    }

    return _loadPage(
      cursor: cursor,
      timestampField: orderBy,
      pageSize: pageSize,
      request: () => remoteDataSource.getMessagesPage(
        messageOwnerId: messageOwnerId,
        conversationId: conversationId,
        senderId: senderId,
        orderBy: orderBy,
        cursor: cursor,
        pageSize: pageSize,
        cancelToken: cancelToken,
      ),
    );
  }

  @override
  Future<Either<Failure, ChatPage>> getNewerMessagesPage({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required ChatPaginationCursor cursor,
    required CancelToken cancelToken,
  }) {
    return _loadPage(
      cursor: cursor,
      timestampField: MessageModel.submittedAtEndPoint,
      pageSize: _pageSize,
      newestFirst: false,
      request: () => remoteDataSource.getNewerMessagesPage(
        messageOwnerId: messageOwnerId,
        conversationId: conversationId,
        senderId: senderId,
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
    required DateTime? deliveredAt,
    required bool markSeen,
    required CancelToken cancelToken,
  }) async {
    final messagePath =
        'userChats/$viewerId/$conversationId/messages/$senderId/$messageId';
    final updates = <String, dynamic>{};
    if (markDeliveredAt) {
      if (deliveredAt == null) {
        return Left(
          FailureMapper.fromObject(
            ArgumentError('deliveredAt is required when marking delivery.'),
            StackTrace.current,
          ),
        );
      }
      updates['$messagePath/deliveredAt'] = deliveredAt.millisecondsSinceEpoch;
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
  Future<Either<Failure, bool>> clearConversationUnreadCount({
    required String viewerId,
    required String conversationId,
    required CancelToken cancelToken,
  }) async {
    final result = await remoteDataSource.patchChatData(
      data: {'conversationsByUser/$viewerId/$conversationId/unreadCount': 0},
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
    final identifiers = {
      'conversationId': conversationId,
      'senderId': senderId,
      'recipientId': recipientId,
      'messageId': message.id,
    };
    final invalidIdentifiers = identifiers.entries
        .where((entry) => !_isValidFirebaseKey(entry.value))
        .toList(growable: false);
    if (invalidIdentifiers.isNotEmpty) {
      final invalidIdentifier = invalidIdentifiers.first;
      return Left(
        FailureMapper.fromObject(
          ArgumentError.value(
            invalidIdentifier.value,
            invalidIdentifier.key,
            'A valid Firebase key is required.',
          ),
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

    // يمنع إعادة المحاولة المتتابعة من تكرار آثار الإرسال إذا وصل الطلب السابق للخادم.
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
      final existingMessage = MessageModel.fromJson(data);
      final hasSameContent =
          existingMessage.content == message.content &&
          existingMessage.type == message.type &&
          existingMessage.createdAt == message.createdAt;
      if (!hasSameContent) {
        return Left(
          FailureMapper.fromObject(
            ArgumentError.value(
              message.id,
              'message.id',
              'Already used by another message.',
            ),
            StackTrace.current,
          ),
        );
      }
      return Right(existingMessage.toEntity());
    }

    final messageModel = MessageModel.fromEntity(message);
    final messageData = messageModel.toMap()
      ..[MessageModel.submittedAtEndPoint] = _serverTimestamp;
    final lastMessage = {
      'content': messageModel.content,
      'senderId': senderId,
      // نحافظ على تطابق وقت آخر رسالة في الملخص مع وقت الرسالة نفسها.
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

    // نخزن نسخة واحدة عند المستلم، ويعرض المرسل نسخته المؤقتة ويحمل سجلها من المسار نفسه.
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
    bool newestFirst = true,
    required Future<Either<Failure, Response<dynamic>>> Function() request,
  }) async {
    final Either<Failure, Response<dynamic>> result = await request();
    try {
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
          if (rawTimestamp is! num) {
            throw FormatException(
              'Missing or invalid $timestampField for item ${entry.key}.',
            );
          }

          final timestamp = rawTimestamp.toInt();
          final key = entry.key.toString();

          // استعلام endAt يعيد عنصر المؤشر، لذلك نستبعده قبل تكوين الصفحة.
          if (cursor != null &&
              key == cursor.key &&
              timestamp == cursor.timestamp) {
            continue;
          }

          entries.add(
            _TimestampedChatItem(id: key, timestamp: timestamp, data: data),
          );
        }

        // نرتب عناصر RTDB صراحةً قبل تكوين الصفحة.
        entries.sort((a, b) {
          final timestampComparison = a.timestamp.compareTo(b.timestamp);
          final comparison = timestampComparison != 0
              ? timestampComparison
              : a.id.compareTo(b.id);
          return newestFirst ? -comparison : comparison;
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

  bool _isValidFirebaseKey(String value) {
    return value.isNotEmpty &&
        !RegExp(r'[.#$\[\]/\x00-\x1F\x7F]').hasMatch(value);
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
