// شرح: يحدد معرف الطرف الآخر من المعرف المتوفر، أو يطلب ملخص المحادثة عند غيابه.
// إذا لم يمكن تحديده، يصدر فشلًا للواجهة ثم يعيد null لكي تتوقف بداية الجلسة بأمان.
part of '../../chat_handler.dart';

extension ResolveStartPartnerPart on ChatHandler {
  Future<String?> _resolveStartPartner(String userId, int requestId) async {
    String? partnerId = cubit.otherUserId;
    String? failureMessage;
    final token = CancelToken();
    summaryCancelToken = token;
    if (partnerId?.isEmpty ?? true) {
      final result = await otherUserIdGetter(
        myId: userId,
        currentRequestId: requestId,
        otherUserIdGetterCancelToken: token,
      );
      result.fold(
        (failure) => failureMessage = failure.message,
        (value) => partnerId = value,
      );
    }
    if (partnerId?.isEmpty ?? true) {
      cubit.emit(
        cubit.state.copyWith(
          loadingState: FailureLoading(
            failureMessage ?? 'The other conversation member is missing.',
          ),
          connectionStatus: ChatConnectionStatus.disconnected,
        ),
      );
      return null;
    }
    return partnerId;
  }
}
