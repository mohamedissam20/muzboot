// شرح: هذا الملف مسؤول عن Cache Key داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension CacheKeyPart on ChatHandler {
  String cacheKey(MessageEntity message) => '${message.senderId}/${message.id}';
}
