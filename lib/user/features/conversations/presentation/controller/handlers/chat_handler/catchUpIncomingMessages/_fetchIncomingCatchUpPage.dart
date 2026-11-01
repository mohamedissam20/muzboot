// شرح: إعادة محاولة جلب صفحة الرسائل الواردة حتى ثلاث مرات مع انتظار متزايد، وإيقاف الانتظار فور إلغاء الطلب.
// هذه خطوة صغيرة مفصولة لتسهيل فهمها ومراجعتها، وتستخدم نفس حالة ChatHandler دون نسخ أو تغيير في تدفق البيانات.
part of '../../chat_handler.dart';

extension FetchIncomingCatchUpPagePart on ChatHandler {
  Future<Either<Failure, ChatPage>> _fetchIncomingCatchUpPage(
    String userId,
    String partnerId,
    ChatPaginationCursor cursor,
    CancelToken token,
  ) async {
    late Either<Failure, ChatPage> result;
    for (var attempt = 0; attempt < 3; attempt++) {
      if (token.isCancelled || cubit.isClosed) {
        return Left(UnknownFailure(message: 'Incoming catch-up was cancelled'));
      }
      try {
        result = await getNewerMessagesUseCase.call(
          messageOwnerId: userId,
          conversationId: cubit.conversationId,
          senderId: partnerId,
          cursor: cursor,
          cancelToken: token,
        );
      } catch (error, stackTrace) {
        result = Left(FailureMapper.fromObject(error, stackTrace));
      }
      if (result.isRight()) return result;
      if (attempt < 2) {
        await Future.any<void>([
          Future<void>.delayed(Duration(seconds: 1 << attempt)),
          token.whenCancel.then<void>((_) {}),
        ]);
      }
    }
    return result;
  }
}
