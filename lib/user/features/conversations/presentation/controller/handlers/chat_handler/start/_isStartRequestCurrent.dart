// شرح: يتحقق أن الـCubit ما زال مفتوحًا وأن الطلب الذي بدأ الجلسة هو الأحدث.
// عند تمرير رمز الإلغاء، يتحقق منه أيضًا حتى لا تكمل نتيجة تحميل قديم بعد بدء جلسة أحدث.
part of '../../chat_handler.dart';

extension StartRequestGuardPart on ChatHandler {
  bool _isStartRequestCurrent(int requestId, [CancelToken? token]) =>
      !cubit.isClosed &&
      requestId == startRequestId &&
      !(token?.isCancelled ?? false);
}
