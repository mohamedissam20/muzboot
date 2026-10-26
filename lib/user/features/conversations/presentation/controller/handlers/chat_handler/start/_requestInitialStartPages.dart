// شرح: تنفيذ طلبي أحدث الرسائل الصادرة والواردة بالتوازي.
// خطوة محددة من start، تستعمل الحالة الحالية دون إنشاء مخزن رسائل إضافي.
part of '../../chat_handler.dart';

extension RequestInitialStartPagesPart on ChatHandler {
  Future<List<Either<Failure, ChatPage>>> _requestInitialStartPages(
    String userId,
    String partnerId,
    CancelToken token,
  ) => Future.wait([
    getOlderMessagesUseCase.call(
      messageOwnerId: partnerId,
      conversationId: cubit.conversationId,
      senderId: userId,
      orderBy: MessageModel.createdAtEndPoint,
      cancelToken: token,
    ),
    getOlderMessagesUseCase.call(
      messageOwnerId: userId,
      conversationId: cubit.conversationId,
      senderId: partnerId,
      orderBy: MessageModel.deliveredAtEndPoint,
      cancelToken: token,
    ),
  ]);
}
