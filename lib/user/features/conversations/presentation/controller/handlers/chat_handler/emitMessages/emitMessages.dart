// شرح: هذا الملف مسؤول عن Emit Messages داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension EmitMessagesPart on ChatHandler {
  void emitMessages({
    LoadingState? loadingState,
    bool? isLoadingOlder,
    ChatConnectionStatus? connectionStatus,
  }) {
    if (cubit.isClosed) return;
    final sorted = sortedLoadedMessages();
    final startIndex = (sorted.length - visibleCount)
        .clamp(0, sorted.length)
        .toInt();

    cubit.emit(
      cubit.state.copyWith(
        messages: sorted.sublist(startIndex),
        loadingState: loadingState,
        isLoadingOlder: isLoadingOlder,
        connectionStatus: connectionStatus ?? cubit.state.connectionStatus,
      ),
    );
  }
}
