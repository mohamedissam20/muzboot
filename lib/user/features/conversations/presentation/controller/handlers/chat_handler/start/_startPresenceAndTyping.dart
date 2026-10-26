// شرح: يبدأ مستمعي الحضور والكتابة للطرف الآخر بعد التأكد من معرفه.
// هذه الخطوة لا تنتظر شبكة الرسائل؛ فهي تفوض عملها إلى ChatStatusHandler كما كان من قبل.
part of '../../chat_handler.dart';

extension StartPresenceAndTypingPart on ChatHandler {
  void _startPresenceAndTyping(String partnerId) {
    statusHandler.start(
      conversationId: cubit.conversationId,
      otherUserId: partnerId,
    );
  }
}
