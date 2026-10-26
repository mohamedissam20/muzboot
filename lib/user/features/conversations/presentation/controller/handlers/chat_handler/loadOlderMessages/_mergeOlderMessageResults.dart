// شرح: دمج نتيجة صفحة كل مرسل وتحديث المؤشر وعلامة وجود صفحات أخرى، مع الاحتفاظ بأول رسالة فشل.
// هذه خطوة مستقلة من تحميل الصفحة القديمة، وتستخدم نفس حالة ChatHandler دون تغيير الواجهة أو ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension MergeOlderMessageResultsPart on ChatHandler {
  String? _mergeOlderMessageResults(
    List<Either<Failure, ChatPage>?> results,
    String userId,
    String partnerId,
    String? initialFailure,
  ) {
    String? failureMessage = initialFailure;
    final ownResult = results[0];
    if (ownResult != null)
      ownResult.fold((failure) => failureMessage = failure.message, (page) {
        mergePage(page, senderId: userId);
        ownCursor = page.nextCursor;
        hasMoreOwn = page.hasMore;
      });
    final incomingResult = results[1];
    if (incomingResult != null)
      incomingResult.fold((failure) => failureMessage ??= failure.message, (
        page,
      ) {
        mergePage(page, senderId: partnerId);
        incomingCursor = page.nextCursor;
        hasMoreIncoming = page.hasMore;
      });
    return failureMessage;
  }
}
