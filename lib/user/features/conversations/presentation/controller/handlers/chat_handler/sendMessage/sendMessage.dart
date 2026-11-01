// شرح: هذا الملف ينسق إرسال رسالة جديدة: يتحقق من المدخلات، ينشئ نسخة متفائلة، يحفظها محليًا، ثم يبدأ طلب الإرسال.
// إنشاء الرسالة وإظهارها وحفظها خطوات صغيرة في ملفات مجاورة.
part of '../../chat_handler.dart';

extension SendMessagePart on ChatHandler {
  Future<void> sendMessage({
    required String content,
    MessageType type = MessageType.text,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty || cubit.isClosed) return;
    final senderId = currentUserId;
    final recipientId = otherUserId;
    if (senderId.isEmpty || recipientId == null || recipientId.isEmpty) {
      showToast(
        text: 'Could not identify the conversation member',
        state: ToastStates.error,
      );
      return;
    }
    statusHandler.updateTyping('');
    final createdAt = DateTime.fromMillisecondsSinceEpoch(
      _nextLocalTimelineTimestamp(),
    );
    final message = _createOptimisticMessage(
      trimmed,
      type,
      senderId,
      createdAt,
    );
    final key = _storeOptimisticMessage(message);
    if (!await _persistOptimisticMessage(message, recipientId, key) ||
        cubit.isClosed) {
      return;
    }
    unawaited(attemptMessageSend(message));
  }
}
