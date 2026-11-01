// شرح: هذا الملف يعالج snapshot كاملًا من استريم الرسائل الواردة. يجمع السجلات الصالحة، يحسب الرسائل الجديدة، ويحدث المؤشر والواجهة.
// قراءة سجل واحد وترتيب الإيصالات لهما ملفات مستقلة في المجلد نفسه.
part of '../../chat_handler.dart';

extension HandleIncomingSnapshotPart on ChatHandler {
  void handleIncomingSnapshot(Map<String, dynamic> snapshot) {
    if (cubit.isClosed) return;
    final partnerId = otherUserId;
    if (partnerId == null || partnerId.isEmpty) return;
    final presentationMessages = cubit.state.messages.toList();
    final knownMessageKeys = <String>{
      ...presentationMessages.map(cacheKey),
      ...paginationBuffer.keys,
    };
    final receivedMessages = <MessageEntity>[];
    final initialUnknownMessages = <MessageEntity>[];
    for (final entry in snapshot.entries) {
      _mergeIncomingSnapshotEntry(
        entry.key,
        entry.value,
        partnerId,
        presentationMessages,
        receivedMessages,
        initialUnknownMessages,
      );
    }
    _sortAndMarkIncomingSnapshot(receivedMessages);
    List<MessageEntity>? initialMessages;
    if (incomingStreamCursor == null && initialUnknownMessages.isNotEmpty) {
      initialMessages = storeInitialMessagePages([
        ...presentationMessages,
        ...paginationBuffer.values,
        ...initialUnknownMessages,
      ]);
    }
    final latestCursor = latestSubmittedCursor(receivedMessages);
    final receivedNewMessage = receivedMessages.any(
      (message) => !knownMessageKeys.contains(cacheKey(message)),
    );
    if (receivedNewMessage &&
        !isInitialStartSyncing &&
        initialIncomingSnapshotReady == null) {
      statusHandler.onIncomingMessageReceived();
    }
    if (incomingStreamCursor == null && latestCursor != null) {
      incomingStreamCursor = latestCursor;
    } else if (latestCursor != null) {
      queueIncomingCatchUp(latestCursor);
    }
    emitMessages(
      messages: initialMessages ?? presentationMessages,
      loadingState: SuccessfulLoading(),
      connectionStatus: ChatConnectionStatus.connected,
    );
  }
}
