import 'message_entity.dart';

class MessageTimelineOrder {
  const MessageTimelineOrder._();

  static int timestampFor(MessageEntity message, String currentUserId) {
    if (message.senderId == currentUserId) {
      return message.createdAt.millisecondsSinceEpoch;
    }
    return (message.deliveredAt ?? message.submittedAt).millisecondsSinceEpoch;
  }
}
