// شرح: هذا الملف مسؤول عن _next Local Timeline Timestamp داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension NextLocalTimelineTimestampPart on ChatHandler {
  int _nextLocalTimelineTimestamp() {
    final lowerBounds = loadedMessages.values.map((message) {
      // Both timestamps are recorded on this device for this user's view:
      // createdAt for outgoing messages, deliveredAt for incoming ones.
      return message.senderId == currentUserId
          ? message.createdAt.millisecondsSinceEpoch
          : message.deliveredAt?.millisecondsSinceEpoch ?? 0;
    });
    return localTimelineClock.next(
      now: DateTime.now(),
      lowerBounds: lowerBounds,
    );
  }
}
