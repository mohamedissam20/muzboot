import 'package:bloc/bloc.dart';
import 'package:shopping/user/features/chat/presentation/controller/chat_states.dart';

class ChatCubit extends Cubit<ChatStates>{
  ChatCubit(): super(ChatStates.initial());

  @override
  void emit(ChatStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    return super.close();
  }
}