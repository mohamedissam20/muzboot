// شرح: هذا الملف مسؤول عن Is Network Failure داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension IsNetworkFailurePart on ChatHandler {
  bool isNetworkFailure(Failure failure) {
    final msg = failure.message.toLowerCase();
    return failure.code == 'network' ||
        msg.contains('network') ||
        msg.contains('connection') ||
        msg.contains('socket') ||
        msg.contains('internet') ||
        msg.contains('offline');
  }
}
