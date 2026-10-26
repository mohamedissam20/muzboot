// شرح: هذا الملف مسؤول عن Mark Message Locally Seen داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension MarkMessageLocallySeenPart on ChatHandler {
  void markMessageLocallySeen(String key) {
    if (cubit.isClosed) return;
    final message = loadedMessages[key];
    if (message == null || message.isSeen) return;

    loadedMessages[key] = message.copyWith(isSeen: true);
    emitMessages(loadingState: SuccessfulLoading());
  }
}
