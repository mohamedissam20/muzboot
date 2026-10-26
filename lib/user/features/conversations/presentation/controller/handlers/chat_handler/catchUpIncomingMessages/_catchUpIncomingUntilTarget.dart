// شرح: التقدم في صفحات الاستدراك حتى الوصول للمؤشر المطلوب أو ظهور فشل يحتاج إعادة المحاولة.
// خطوة محددة من catchUpIncomingMessages، تستعمل الحالة الحالية دون إنشاء مخزن رسائل إضافي.
part of '../../chat_handler.dart';

extension CatchUpIncomingUntilTargetPart on ChatHandler {
  Future<bool> _catchUpIncomingUntilTarget(
    String userId,
    String partnerId,
    int requestId,
    CancelToken token,
  ) async {
    while (!cubit.isClosed &&
        !token.isCancelled &&
        requestId == startRequestId) {
      final cursor = incomingStreamCursor;
      final target = incomingCatchUpTarget;
      if (cursor == null ||
          target == null ||
          compareCursors(cursor, target) >= 0) {
        incomingCatchUpTarget = null;
        countIncomingCatchUpAsLive = false;
        break;
      }
      final result = await _fetchIncomingCatchUpPage(
        userId,
        partnerId,
        cursor,
        token,
      );
      if (cubit.isClosed || token.isCancelled || requestId != startRequestId)
        return false;
      if (result.isLeft()) {
        final failure = result.fold(
          (value) => value,
          (_) => throw StateError(''),
        );
        _emitIncomingCatchUpFailure(failure);
        return true;
      }
      final page = result.getOrElse(() => throw StateError(''));
      if (_processIncomingCatchUpPage(page, cursor, target, partnerId)) break;
    }
    return false;
  }
}
