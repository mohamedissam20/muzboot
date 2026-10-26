// شرح: هذا الملف مسؤول عن _handle Network Restored داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension HandleNetworkRestoredPart on ChatHandler {
  Future<void> _handleNetworkRestored() async {
    if (cubit.isClosed) return;

    // Reopen the chat subscriptions and catch up messages missed while offline.
    await reconnect();
  }
}
