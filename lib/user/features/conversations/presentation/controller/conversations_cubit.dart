import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/get_older_conversations_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_conversations_use_case.dart';
import 'package:shopping/user/features/conversations/presentation/controller/conversations_states.dart';
import 'handlers/conversations_handler.dart';

class ConversationsCubit extends Cubit<ConversationsStates> {
  final ListenConversationsUseCase listenConversationsUseCase;
  final GetOlderConversationsUseCase getOlderConversationsUseCase;

  late final ConversationsHandler handler;

  ConversationsCubit({
    required this.listenConversationsUseCase,
    required this.getOlderConversationsUseCase,
  }) : super(ConversationsStates.initial()) {
    handler = ConversationsHandler(
      this,
      listenConversationsUseCase: listenConversationsUseCase,
      getOlderConversationsUseCase: getOlderConversationsUseCase,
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

  void updateSearch(String query) => handler.updateSearch(query);
}
