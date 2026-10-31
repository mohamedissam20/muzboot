// شرح: عرض خطأ الاستريم وتحديث حالة الاتصال دون إزالة الرسائل المحملة.
// هذه وظيفة صغيرة من فتح استريم الرسائل الواردة، وتستخدم حالة ChatHandler نفسها.
part of '../../chat_handler.dart';

extension EmitIncomingStreamFailurePart on ChatHandler {
  void _emitIncomingStreamFailure(Failure failure) {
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
