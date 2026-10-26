// شرح: ينشئ رمز إلغاء جديدًا لطلبات تحميل الرسائل الأولية ويحفظه في حالة ChatHandler.
// إرجاع الرمز نفسه يجعل كل الطلبات المتوازية قابلة للإلغاء معًا عند إغلاق الجلسة أو تبديلها.
part of '../../chat_handler.dart';

extension CreateStartLoadTokenPart on ChatHandler {
  CancelToken _createStartLoadToken() {
    final token = CancelToken();
    loadCancelToken = token;
    return token;
  }
}
