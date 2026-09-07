import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/chat/data/model/trz_model.dart';
import 'package:shopping/user/features/chat/domain/use_cases/switch_method_use_case.dart';
import 'package:shopping/user/features/chat/presentation/controller/chat_states.dart';

import '../../../../core/services/remote/sse_service/firebase_streaming_mapper.dart';
import '../../domain/use_cases/listen_use_case.dart';

class ChatCubit extends Cubit<ChatStates> {
  final ListenUseCase listenUseCase;
  final SwitchMethodUseCase switchMethodUseCase;

  ChatCubit({required this.listenUseCase, required this.switchMethodUseCase}) : super(ChatStates.initial()) {
    print('🔥 ChatCubit CREATED');
    listenToChat();
  }

  CancelToken? listenCancelToken;
  CancelToken? switchCancelToken;

  @override
  void emit(ChatStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  StreamSubscription<FirebaseStreamEvent>? _subscription;

  @override
  Future<void> close() async {
    listenCancelToken?.cancel();
    switchCancelToken?.cancel();
    await _subscription?.cancel();
    return super.close();
  }

  void switchMethod()async {
    final Either<Failure, Unit> result = await switchMethodUseCase.call(data: TrzModel(trz: !state.trz).toJson());
    if(result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw Exception());
      print('Failed to switch method: ${failure.message}');
    } else {
      print('Switched method successfully');
    }
  }

  Future<void> listenToChat() async {
    print('🔥 listenToChat() STARTED');

    final Either<Failure, Stream<FirebaseStreamEvent>> result =
    await listenUseCase.call();

    print('🔥 listenUseCase.call() RETURNED');

    result.fold(
          (failure) {
        print('❌ Failed to open stream: ${failure.message}');
      },
          (stream) {
        print('✅ Stream received from repository');

        _subscription = stream.listen(
              (event) {
                print(event.data);
            final TrzModel trzModel = TrzModel.fromJson(event.data);
            print('📥 EVENT RECEIVED: ${trzModel.trz}');
            emit(state.copyWith(trz: trzModel.trz));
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
