// شرح: إلغاء اشتراك الرسائل الواردة ورمزه السابقين قبل فتح استريم جديد.
// هذه وظيفة صغيرة من فتح استريم الرسائل الواردة، وتستخدم حالة ChatHandler نفسها.
part of '../../chat_handler.dart';

extension CancelPreviousIncomingStreamPart on ChatHandler {
  Future<void> _cancelPreviousIncomingStream() async {
    final token = messageListenCancelToken;
    final subscription = messageSubscription;
    messageListenCancelToken = null;
    messageSubscription = null;
    token?.cancel('Replacing incoming message stream');
    await subscription?.cancel();
  }
}
