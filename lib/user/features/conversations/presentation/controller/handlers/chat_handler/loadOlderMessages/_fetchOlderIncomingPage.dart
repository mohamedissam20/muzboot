// شرح: طلب الصفحة القديمة الخاصة برسائل الطرف الآخر فقط إذا كان هناك المزيد وما زال حجم الطلب موجبًا.
// خطوة محددة من loadOlderMessages، تستعمل الحالة الحالية دون إنشاء مخزن رسائل إضافي.
part of '../../chat_handler.dart';

extension FetchOlderIncomingPagePart on ChatHandler {
  Future<Either<Failure, ChatPage>?> _fetchOlderIncomingPage(
    String userId,
    String partnerId,
    int pageSize,
    CancelToken token,
  ) {
    if (!hasMoreIncoming || incomingCursor == null || pageSize == 0) {
      return Future.value(null);
    }
    return getOlderMessagesUseCase.call(
      messageOwnerId: userId,
      conversationId: cubit.conversationId,
      senderId: partnerId,
      orderBy: MessageModel.deliveredAtEndPoint,
      cursor: incomingCursor,
      pageSize: pageSize,
      cancelToken: token,
    );
  }
}
