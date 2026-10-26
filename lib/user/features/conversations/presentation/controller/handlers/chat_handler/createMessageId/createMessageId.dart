// شرح: هذا الملف مسؤول عن Create Message Id داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension CreateMessageIdPart on ChatHandler {
  String createMessageId(int createdAtMs) {
    final randomPart = List.generate(
      32,
      (_) => ChatHandler.random.nextInt(16).toRadixString(16),
    ).join();
    return '$createdAtMs-$randomPart';
  }
}
