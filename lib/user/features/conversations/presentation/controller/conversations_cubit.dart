import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/domain/entities/chat_screen_entity.dart';
import 'package:shopping/user/features/conversations/presentation/controller/conversations_states.dart';
import '../../domain/use_cases/listen_use_case.dart';

class ConversationsCubit extends Cubit<ConversationsStates> {
  final ListenUseCase listenUseCase;
  // final SwitchMethodUseCase switchMethodUseCase;

  ConversationsCubit({required this.listenUseCase, /*required this.switchMethodUseCase*/}) : super(ConversationsStates.initial()) {
    print('🔥 ChatCubit CREATED');
    listenToChat();
    // initializeChatStructure();
  }

  CancelToken? listenCancelToken;
  CancelToken? switchCancelToken;

  @override
  void emit(ConversationsStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  StreamSubscription<Map<String, ChatScreenEntity>>? _subscription;

  @override
  Future<void> close() async {
    listenCancelToken?.cancel();
    switchCancelToken?.cancel();
    await _subscription?.cancel();
    return super.close();
  }

  // Future<void> initializeChatStructure() async {
  //   const baseUrl =
  //       'https://furniture-1a005-default-rtdb.firebaseio.com';
  //
  //   const user1 = 'FB1fPlfMogTXx6VkjfdEWPtjI8I3';
  //   const user2 = '7A7FAw6PEgbZdoA3lxVig8SMMkC2';
  //
  //   const conversationId = 'K8mP2xQ7VrL4nT9aBcDeF1GhJ3';
  //   const messageId = 'K8mP2xQ7VrL4nT9aBcDeF1GhJ3';
  //
  //   final timestamp = {
  //     '.sv': 'timestamp',
  //   };
  //
  //   final data = {
  //     'conversations': {
  //       conversationId: {
  //         'type': 'direct',
  //         'createdAt': timestamp,
  //         'createdBy': user1,
  //
  //         'members': {
  //           user1: {
  //             'role': 'member',
  //             'joinedAt': timestamp,
  //           },
  //           user2: {
  //             'role': 'member',
  //             'joinedAt': timestamp,
  //           },
  //         },
  //
  //         'messages': {
  //           messageId: {
  //             'isSeen': false,
  //             'deliveredAt': timestamp,
  //             'content': 'Hello 👋',
  //             'type': 'text',
  //             'createdAt': timestamp,
  //             'submittedAt': timestamp,
  //             'senderId': user1,
  //           },
  //         },
  //
  //         'typing': {
  //           user1: false,
  //           user2: false,
  //         },
  //       },
  //     },
  //
  //     'conversationsByUser': {
  //       user1: [conversationId],
  //       user2: [conversationId],
  //     },
  //
  //     'presence': {
  //       user1: {
  //         'state': 'offline',
  //         'lastSeen': timestamp,
  //       },
  //       user2: {
  //         'state': 'offline',
  //         'lastSeen': timestamp,
  //       },
  //     },
  //   };
  //
  //   try {
  //     final response = await Dio().patch(
  //       '$baseUrl/chats.json',
  //       data: data,
  //       options: Options(
  //         headers: {
  //           'Content-Type': 'application/json',
  //         },
  //       ),
  //     );
  //
  //     print('✅ Chat structure initialized');
  //     print(response.data);
  //   } on DioException catch (e) {
  //     print('❌ Error: ${e.response?.statusCode}');
  //     print(e.response?.data ?? e.message);
  //   }
  // }

  // void switchMethod()async {
  //   final Either<Failure, Unit> result = await switchMethodUseCase.call(data: TrzModel(trz: !state.trz).toJson());
  //   if(result.isLeft()) {
  //     final Failure failure = result.swap().getOrElse(() => throw Exception());
  //     print('Failed to switch method: ${failure.message}');
  //   } else {
  //     print('Switched method successfully');
  //   }
  // }

  Future<void> listenToChat() async {
    print('🔥 listenToChat() STARTED');

    listenCancelToken?.cancel();
    listenCancelToken = CancelToken();

    final Either<Failure, Stream<Map<String, ChatScreenEntity>>> result =
    await listenUseCase.call(userId: AppConstants.user!.id!, cancelToken: listenCancelToken!);

    print('🔥 listenUseCase.call() RETURNED');

    result.fold(
          (failure) {
        print('❌ Failed to open stream: ${failure.message}');
      },
          (stream) {
        print('✅ Stream received from repository');

        _subscription = stream.listen(
              (chatScreensById) {
            // final List<String> ids = chatScreensById.keys.toList();
            // emit(state.copyWith(
            //   isIdsStreamConnected: true,
            //   conversationIds: ids,
            //   chatScreensById: chatScreensById,
            // ));
                print(chatScreensById);
          },
          onError: (error, stackTrace) {
            print('❌ STREAM ERROR: $error');
            print(stackTrace);
          },
          onDone: () {
            print('🔴 STREAM DONE');
          },
        );
        },
    );
  }

}
