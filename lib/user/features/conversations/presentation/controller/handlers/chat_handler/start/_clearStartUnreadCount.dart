// شرح: يرسل طلب تصفير عداد الرسائل غير المقروءة لهذه المحادثة عند فتحها.
// يحتفظ برمز الإلغاء كطلب الملخص، ويتوقف إذا أغلقت الشاشة أو أُلغي الطلب أو بدأت جلسة أحدث؛ وأخطاء الخادم تظهر كت toast كما سابقًا.
part of '../../chat_handler.dart';

extension ClearStartUnreadCountPart on ChatHandler {
  Future<bool> _clearStartUnreadCount(String userId, int requestId) async {
    final token = CancelToken();
    summaryCancelToken = token;
    final result = await updateMessageReceiptUseCase
        .clearConversationUnreadCount(
          viewerId: userId,
          conversationId: cubit.conversationId,
          cancelToken: token,
        );
    if (!_isStartRequestCurrent(requestId, token)) return false;
    result.fold(
      (failure) => showToast(text: failure.message, state: ToastStates.error),
      (_) {},
    );
    return true;
  }
}
