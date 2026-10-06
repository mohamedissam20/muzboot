import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/error_mapper.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/sse_service/firebase_streaming_mapper.dart';
import 'package:shopping/user/core/services/remote/sse_service/sse_parser.dart';
import 'package:shopping/user/features/conversations/data/models/chat_screen_model.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';
import 'package:shopping/user/features/conversations/domain/entities/chat_screen_entity.dart';

import '../data_source/conversations_remote_data_source_abstraction.dart';

class ConversationsRepositoryImplementation implements ConversationsRepositoryAbstraction{
  final ConversationsRemoteDataSourceAbstraction remoteDataSource;
  const ConversationsRepositoryImplementation({required this.remoteDataSource});

  @override
  Future<Either<Failure, Stream<Map<String, ChatScreenEntity>>>> listen({required String userId, required CancelToken cancelToken}) async {
    final Either<Failure,Response<ResponseBody>> result = await remoteDataSource.listen(userId: userId, cancelToken: cancelToken);
    if (result.isLeft()) {
      return Left(result.swap().getOrElse(() => throw Exception()));
    }
    final Response<ResponseBody> response = result.getOrElse(() => throw Exception());
    final ResponseBody? responseBody = response.data;
    if (responseBody == null) {
      return Left(NullArgumentFailure(rawError: null, stackTrace: null));
    }

    final Stream<SseEventModel> sseStream = SseParser.parse(responseBody.stream);
    final Stream<FirebaseStreamEvent> idsFirebaseStream = FirebaseStreamingMapper.fromSseEvent(sseStream);

    final Stream<Map<String, ChatScreenEntity>> combinedStream = Stream<Map<String, ChatScreenEntity>>.multi((controller) async {
      final Map<String, StreamSubscription<FirebaseStreamEvent>> conversationSubscriptions = <String, StreamSubscription<FirebaseStreamEvent>>{};
      final Map<String, CancelToken> conversationCancelTokens = <String, CancelToken>{};
      final Map<String, ChatScreenEntity> currentById = <String, ChatScreenEntity>{};

      Future<void> closeConversation(String id) async {
        conversationCancelTokens[id]?.cancel();
        conversationCancelTokens.remove(id);
        await conversationSubscriptions.remove(id)?.cancel();
        if (currentById.remove(id) != null) {
          controller.add(Map<String, ChatScreenEntity>.from(currentById));
        }
      }

      Future<void> openConversation(String id) async {
        final CancelToken conversationToken = CancelToken();
        conversationCancelTokens[id] = conversationToken;

        final Either<Failure, Response<ResponseBody>> conversationResult = await remoteDataSource.listenToConversation(
          conversationId: id,
          cancelToken: conversationToken,
        );

        if (conversationResult.isLeft()) {
          controller.addError(conversationResult.swap().getOrElse(() => throw Exception()));
          return;
        }

        final Response<ResponseBody> conversationResponse = conversationResult.getOrElse(() => throw Exception());
        final ResponseBody? conversationResponseBody = conversationResponse.data;
        if (conversationResponseBody == null) {
          controller.addError(NullArgumentFailure(rawError: null, stackTrace: null));
          return;
        }

        final Stream<SseEventModel> conversationSseStream = SseParser.parse(conversationResponseBody.stream);
        final Stream<FirebaseStreamEvent> conversationFirebaseStream = FirebaseStreamingMapper.fromSseEvent(conversationSseStream);

        conversationSubscriptions[id] = conversationFirebaseStream.listen(
          (event) {
            if (event.data is! Map<String, dynamic>) {
              return;
            }
            final Map<String, dynamic> conversationJson = Map<String, dynamic>.from(event.data as Map<String, dynamic>);
            conversationJson['id'] = id;
            currentById[id] = ChatScreenModel.fromJson(<String, dynamic>{'conversation': conversationJson}).toEntity();
            controller.add(Map<String, ChatScreenEntity>.from(currentById));
          },
          onError: controller.addError,
        );
      }

      late final StreamSubscription<FirebaseStreamEvent> idsSubscription;
      idsSubscription = idsFirebaseStream.listen(
        (event) async {
          final dynamic data = event.data;
          List<String> ids = <String>[];
          if (data is List) {
            ids = data.map((id) => id.toString()).where((id) => id.isNotEmpty).toList();
          } else if (data is Map) {
            ids = data.values.map((id) => id.toString()).where((id) => id.isNotEmpty).toList();
          }

          final Set<String> next = ids.toSet();
          final Set<String> current = conversationSubscriptions.keys.toSet();

          for (final id in current.difference(next)) {
            await closeConversation(id);
          }
          for (final id in next.difference(current)) {
            await openConversation(id);
          }
        },
        onError: controller.addError,
        onDone: () async {
          for (final id in conversationSubscriptions.keys.toList()) {
            await closeConversation(id);
          }
          await controller.close();
        },
      );

      controller.onCancel = () async {
        await idsSubscription.cancel();
        for (final id in conversationSubscriptions.keys.toList()) {
          await closeConversation(id);
        }
      };
    });

    return Right(combinedStream);
  }

  // @override
  // Future<Either<Failure, Unit>> switchMethod({required Map<String,dynamic> data}) async{
  //   final Either<Failure,Response> result = await remoteDataSource.switchMethod(data: data);
  //   if(result.isLeft()){
  //     final Failure failure = result.swap().getOrElse(() => throw Exception());
  //     return Left(failure);
  //   }
  //   return const Right(unit);
  // }


}