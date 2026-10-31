import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_older_conversations_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_conversations_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_typing_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/search_conversations_by_name_use_case.dart';
import 'package:shopping/user/features/conversations/presentation/controller/conversations_states.dart';
import 'handlers/conversations_handler.dart';

class ConversationsCubit extends Cubit<ConversationsStates> {
  late final ConversationsHandler handler;

  ConversationsCubit({
    required ListenConversationsUseCase listenConversationsUseCase,
    required ListenTypingUseCase listenTypingUseCase,
    required GetOlderConversationsUseCase getOlderConversationsUseCase,
    required SearchConversationsByNameUseCase searchConversationsByNameUseCase,
    required GetUserUseCase getUserUseCase,
  }) : _listenTypingUseCase = listenTypingUseCase,
       super(ConversationsStates.initial()) {
    handler = ConversationsHandler(
      this,
      listenConversationsUseCase: listenConversationsUseCase,
      getOlderConversationsUseCase: getOlderConversationsUseCase,
      searchConversationsByNameUseCase: searchConversationsByNameUseCase,
      getUserUseCase: getUserUseCase,
    );
  }

  @override
  void emit(ConversationsStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    await handler.dispose();
    await super.close();
  }

  Future<void> start() => handler.start();

  Future<void> loadOlderConversations() => handler.loadOlderConversations();

  Future<Stream<Map<String, dynamic>>?> listenTypingSnapshots({
    required String conversationId,
    required CancelToken cancelToken,
  }) async {
    final result = await _listenTypingUseCase.call(
      conversationId: conversationId,
      cancelToken: cancelToken,
    );
    return result.fold(
      (_) => null,
      (stream) => stream.map(
        (result) => result.fold(
          (_) => const <String, dynamic>{},
          (snapshot) => snapshot,
        ),
      ),
    );
  }

  void searchState() => handler.searchState();

  void cancelSearchState() => handler.cancelSearchState();

  void updateSearch(String query) => handler.updateSearch(query);

  final ListenTypingUseCase _listenTypingUseCase;
}
