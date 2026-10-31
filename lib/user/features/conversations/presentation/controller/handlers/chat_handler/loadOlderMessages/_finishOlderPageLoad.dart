// شرح: يضيف أقدم 50 مرشحة لقائمة العرض، ويحتفظ بالـ50 السابقة لها للطلب القادم.
// وظيفة فرعية صغيرة من loadOlderMessages لتسهيل متابعة التنفيذ.
part of '../../chat_handler.dart';

extension FinishOlderPageLoadPart on ChatHandler {
  void _finishOlderPageLoad(
    String? failureMessage, {
    required bool revealCachedMessages,
    required bool pageLoaded,
    required List<MessageEntity> candidates,
    required List<MessageEntity> presentationUpdates,
  }) {
    if (pageLoaded || revealCachedMessages) {
      final sortedCandidates = sortMessages(candidates);
      final promoteStart = (sortedCandidates.length - ChatHandler.pageSize)
          .clamp(0, sortedCandidates.length)
          .toInt();
      final bufferStart = (promoteStart - ChatHandler.pageSize)
          .clamp(0, promoteStart)
          .toInt();
      final nextPresentation = cubit.state.messages.toList();
      mergeMessagesIntoPresentation(
        nextPresentation,
        presentationUpdates,
        showUnknownMessages: false,
      );
      for (final message in sortedCandidates.skip(promoteStart)) {
        final key = cacheKey(message);
        if (presentationMessageIndex(nextPresentation, key) < 0) {
          nextPresentation.add(message);
        }
      }
      paginationBuffer
        ..clear()
        ..addEntries(
          sortedCandidates
              .sublist(bufferStart, promoteStart)
              .map((message) => MapEntry(cacheKey(message), message)),
        );
      emitMessages(
        messages: nextPresentation,
        isLoadingOlder: true,
        loadingState: failureMessage == null
            ? null
            : FailureLoading(failureMessage),
      );
    } else {
      emitMessages(
        isLoadingOlder: true,
        loadingState: failureMessage == null
            ? null
            : FailureLoading(failureMessage),
      );
    }
    if (failureMessage != null) {
      showToast(text: failureMessage, state: ToastStates.error);
    }
  }
}
