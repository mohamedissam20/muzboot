// شرح: هذا الملف مسؤول عن Dispose داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension DisposePart on ChatHandler {
  Future<void> dispose() async {
    startRequestId++;
    await connectivitySubscription?.cancel();
    connectivitySubscription = null;
    await cancelActiveWork();
  }
}
