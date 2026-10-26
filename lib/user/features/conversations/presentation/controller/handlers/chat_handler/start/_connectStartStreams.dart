// شرح: يفتح استريم الرسائل الواردة ثم استريم حالات رسائل المستخدم بعد اكتمال التحميل الأولي.
// يفحص رقم الطلب بعد كل await حتى لا يفتح استريمًا تابعًا لجلسة لم تعد الحالية.
part of '../../chat_handler.dart';

extension ConnectStartStreamsPart on ChatHandler {
  Future<void> _connectStartStreams(
    String userId,
    String partnerId,
    int requestId,
  ) async {
    await connectIncomingMessageStream(partnerId, requestId);
    if (!_isStartRequestCurrent(requestId)) return;
    await connectOwnMessageStatusStream(partnerId, userId, requestId);
  }
}
