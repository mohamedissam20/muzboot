// شرح: ينظف الرسائل المعروضة ويضع حالة فشل واضحة عندما لا يوجد مستخدم مسجل الدخول.
// لا يبدأ أي طلب شبكة في هذه الحالة؛ ويعيد واجهة المحادثة إلى حالة disconnected كما كان السلوك الأصلي.
part of '../../chat_handler.dart';

extension FailStartWithoutUserPart on ChatHandler {
  void _failStartWithoutUser() {
    paginationBuffer.clear();
    cubit.emit(
      cubit.state.copyWith(
        loadingState: const FailureLoading('User is not authenticated'),
        connectionStatus: ChatConnectionStatus.disconnected,
        messages: const [],
        isLoadingOlder: false,
        isOtherUserOnline: false,
        isOtherUserTyping: false,
        isPresenceStreamConnected: false,
        clearOtherUserLastSeenAt: true,
      ),
    );
  }
}
