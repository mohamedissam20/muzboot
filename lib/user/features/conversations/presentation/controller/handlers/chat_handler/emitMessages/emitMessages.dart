// شرح: هذا الملف مسؤول عن Emit Messages داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension EmitMessagesPart on ChatHandler {
  void emitMessages({
    List<MessageEntity>? messages,
    LoadingState? loadingState,
    bool? isLoadingOlder,
    ChatConnectionStatus? connectionStatus,
  }) {
    if (cubit.isClosed) return;
    final sorted = sortMessages(messages ?? cubit.state.messages);
    final effectiveLoadingState =
        isInitialStartSyncing && loadingState is SuccessfulLoading
        ? null
        : loadingState;

    cubit.emit(
      cubit.state.copyWith(
        messages: sorted,
        loadingState: effectiveLoadingState,
        isLoadingOlder: isLoadingOlder,
        connectionStatus: connectionStatus ?? cubit.state.connectionStatus,
      ),
    );
  }
}
