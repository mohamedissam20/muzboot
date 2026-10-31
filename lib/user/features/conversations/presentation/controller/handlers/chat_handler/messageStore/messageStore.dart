// الرسائل المعروضة تعيش في cubit.state.messages.
// هذا المخزن يحتفظ فقط بالرسائل الأقدم الجاهزة للدفعة التالية من الـpagination.
part of '../../chat_handler.dart';

extension MessageStorePart on ChatHandler {
  Iterable<MessageEntity> get retainedMessages sync* {
    yield* cubit.state.messages;
    yield* paginationBuffer.values;
  }

  bool get hasRetainedMessages =>
      cubit.state.messages.isNotEmpty || paginationBuffer.isNotEmpty;

  MessageEntity? findStoredMessage(
    String key, {
    List<MessageEntity>? presentationMessages,
  }) {
    for (final message in presentationMessages ?? cubit.state.messages) {
      if (cacheKey(message) == key) return message;
    }
    return paginationBuffer[key];
  }

  int presentationMessageIndex(List<MessageEntity> messages, String key) {
    return messages.indexWhere((message) => cacheKey(message) == key);
  }

  bool mergeMessagesIntoPresentation(
    List<MessageEntity> presentationMessages,
    Iterable<MessageEntity> updates, {
    bool showUnknownMessages = true,
  }) {
    var changed = false;
    for (final message in updates) {
      final key = cacheKey(message);
      final index = presentationMessageIndex(presentationMessages, key);
      if (index >= 0) {
        if (presentationMessages[index] != message) {
          presentationMessages[index] = message;
          changed = true;
        }
      } else if (paginationBuffer.containsKey(key)) {
        paginationBuffer[key] = message;
      } else if (showUnknownMessages) {
        presentationMessages.add(message);
        changed = true;
      }
    }
    return changed;
  }

  void storeMessage(MessageEntity message, {bool showIfUnknown = false}) {
    final key = cacheKey(message);
    final presentationMessages = cubit.state.messages.toList();
    final index = presentationMessageIndex(presentationMessages, key);
    if (index >= 0) {
      presentationMessages[index] = message;
      emitMessages(messages: presentationMessages);
      return;
    }
    if (paginationBuffer.containsKey(key)) {
      paginationBuffer[key] = message;
      return;
    }
    if (showIfUnknown) {
      presentationMessages.add(message);
      emitMessages(messages: presentationMessages);
    }
  }

  List<MessageEntity> sortMessages(Iterable<MessageEntity> messages) {
    final sorted = messages.toList();
    sorted.sort((a, b) {
      final timeCmp = displayOrder(a).compareTo(displayOrder(b));
      if (timeCmp != 0) return timeCmp;
      final senderCmp = a.senderId.compareTo(b.senderId);
      if (senderCmp != 0) return senderCmp;
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  List<MessageEntity> storeInitialMessagePages(
    Iterable<MessageEntity> messages,
  ) {
    final sorted = sortMessages(messages);
    final visibleStart = (sorted.length - ChatHandler.pageSize)
        .clamp(0, sorted.length)
        .toInt();
    final bufferStart = (visibleStart - ChatHandler.pageSize)
        .clamp(0, visibleStart)
        .toInt();

    paginationBuffer
      ..clear()
      ..addEntries(
        sorted
            .sublist(bufferStart, visibleStart)
            .map((message) => MapEntry(cacheKey(message), message)),
      );
    return sorted.sublist(visibleStart);
  }
}
