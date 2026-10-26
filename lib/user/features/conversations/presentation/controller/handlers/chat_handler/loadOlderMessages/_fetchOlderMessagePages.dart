// شرح: يجمع طلبي الرسائل القديمة بالتوازي، ويحول الاستثناء إلى حالة فشل للواجهة وتنبيه.
// بناء كل طلب موجود في ملف مستقل داخل هذا المجلد.
part of '../../chat_handler.dart';

extension FetchOlderMessagePagesPart on ChatHandler {
  Future<List<Either<Failure, ChatPage>?>?> _fetchOlderMessagePages({
    required String userId,
    required String partnerId,
    required int ownPageSize,
    required int incomingPageSize,
    required CancelToken token,
  }) async {
    try {
      return await Future.wait([
        _fetchOlderOwnPage(userId, partnerId, ownPageSize, token),
        _fetchOlderIncomingPage(userId, partnerId, incomingPageSize, token),
      ]);
    } catch (error, stackTrace) {
      if (cubit.isClosed || token.isCancelled) return null;
      final message = FailureMapper.fromObject(error, stackTrace).message;
      cubit.emit(
        cubit.state.copyWith(
          isLoadingOlder: false,
          loadingState: FailureLoading(message),
        ),
      );
      showToast(text: message, state: ToastStates.error);
      return null;
    }
  }
}
