// شرح: طلب الصفحة القديمة الخاصة برسائل المستخدم فقط إذا كان هناك المزيد وما زال حجم الطلب موجبًا.
// خطوة محددة من loadOlderMessages، تستعمل الحالة الحالية دون إنشاء مخزن رسائل إضافي.
part of '../../chat_handler.dart';

extension FetchOlderOwnPagePart on ChatHandler {
  Future<Either<Failure, ChatPage>?> _fetchOlderOwnPage(
    String userId,
    String partnerId,
    int pageSize,
    CancelToken token,
  ) {
    if (!hasMoreOwn || ownCursor == null || pageSize == 0) {
      return Future.value(null);
    }
    return getOlderMessagesUseCase.call(
      messageOwnerId: partnerId,
      conversationId: cubit.conversationId,
      senderId: userId,
      orderBy: MessageModel.createdAtEndPoint,
      cursor: ownCursor,
      pageSize: pageSize,
      cancelToken: token,
    );
  }
}
