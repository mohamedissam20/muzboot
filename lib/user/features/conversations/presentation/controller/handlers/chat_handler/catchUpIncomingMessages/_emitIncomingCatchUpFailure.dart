// شرح: عرض فشل استدراك الرسائل وتحديث حالة الاتصال مع الإبقاء على الرسائل المحملة إن وجدت.
// هذه خطوة صغيرة مفصولة لتسهيل فهمها ومراجعتها، وتستخدم نفس حالة ChatHandler دون نسخ أو تغيير في تدفق البيانات.
part of '../../chat_handler.dart';

extension EmitIncomingCatchUpFailurePart on ChatHandler {
  void _emitIncomingCatchUpFailure(Failure failure) {
    cubit.emit(
      cubit.state.copyWith(
        loadingState: isInitialStartSyncing || hasRetainedMessages
            ? cubit.state.loadingState
            : FailureLoading(failure.message),
        connectionStatus: isNetworkFailure(failure)
            ? ChatConnectionStatus.disconnected
            : ChatConnectionStatus.connecting,
      ),
    );
  }
}
