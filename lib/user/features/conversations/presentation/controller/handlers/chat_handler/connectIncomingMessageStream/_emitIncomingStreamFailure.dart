// شرح: عرض خطأ الاستريم وتحديث حالة الاتصال دون إزالة الرسائل المحملة.
// هذه وظيفة صغيرة من فتح استريم الرسائل الواردة، وتستخدم حالة ChatHandler نفسها.
part of '../../chat_handler.dart';

extension EmitIncomingStreamFailurePart on ChatHandler {
  void _emitIncomingStreamFailure(Failure failure) {
    cubit.emit(
      cubit.state.copyWith(
        loadingState: loadedMessages.isEmpty
            ? FailureLoading(failure.message)
            : cubit.state.loadingState,
        connectionStatus: isNetworkFailure(failure)
            ? ChatConnectionStatus.disconnected
            : ChatConnectionStatus.connecting,
      ),
    );
  }
}
