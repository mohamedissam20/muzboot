// شرح: هذا الملف مسؤول عن Other User Id Getter داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension OtherUserIdGetterPart on ChatHandler {
  Future<Either<Failure, String>> otherUserIdGetter({
    required String myId,
    required int currentRequestId,
    required CancelToken otherUserIdGetterCancelToken,
  }) async {
    final summaryResult = await getConversationSummaryUseCase.call(
      userId: myId,
      conversationId: cubit.conversationId,
      cancelToken: otherUserIdGetterCancelToken,
    );
    if (cubit.isClosed ||
        otherUserIdGetterCancelToken.isCancelled ||
        currentRequestId != startRequestId) {
      return Left(UnknownFailure(message: 'Failed to get other user ID'));
    }

    return summaryResult.fold(
      (failure) => Left(failure),
      (summary) => Right(summary.otherUserId),
    );
  }
}
