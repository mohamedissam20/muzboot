// شرح: يحدّث حالة الواجهة لتعرض التحميل والاتصال الجاري، ويفرغ الرسائل القديمة ومؤشرات الحضور.
// يفصل تحديث العرض عن جلب البيانات كي يكون واضحًا متى تبدأ الواجهة جلسة جديدة.
part of '../../chat_handler.dart';

extension ShowStartLoadingPart on ChatHandler {
  void _showStartLoading() {
    cubit.emit(
      cubit.state.copyWith(
        loadingState: Loading(),
        connectionStatus: ChatConnectionStatus.connecting,
        messages: const [],
        isPresenceStreamConnected: false,
        isOtherUserOnline: false,
        isOtherUserTyping: false,
        clearOtherUserLastSeenAt: true,
        isLoadingOlder: false,
      ),
    );
  }
}
