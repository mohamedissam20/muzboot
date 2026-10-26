// شرح: هذا الملف يعالج snapshot كاملًا من استريم الرسائل الواردة. يجمع السجلات الصالحة، يحسب الرسائل الجديدة، ويحدث المؤشر والواجهة.
// قراءة سجل واحد وترتيب الإيصالات لهما ملفات مستقلة في المجلد نفسه.
part of '../../chat_handler.dart';

extension HandleIncomingSnapshotPart on ChatHandler {
  void handleIncomingSnapshot(Map<String, dynamic> snapshot) {
    if (cubit.isClosed) return;
    final partnerId = otherUserId;
    if (partnerId == null || partnerId.isEmpty) return;
    final messages = <MessageEntity>[];
    var newCount = 0;
    for (final entry in snapshot.entries) {
      if (_mergeIncomingSnapshotEntry(
        entry.key,
        entry.value,
        partnerId,
        messages,
      ))
        newCount++;
    }
    _sortAndMarkIncomingSnapshot(messages);
    final isInitial = !messageStreamReceivedInitialSnapshot;
    messageStreamReceivedInitialSnapshot = true;
    if (!isInitial) visibleCount += newCount;
    final latestCursor = latestSubmittedCursor(messages);
    if (incomingStreamCursor == null && latestCursor != null)
      incomingStreamCursor = latestCursor;
    else if (latestCursor != null)
      queueIncomingCatchUp(latestCursor, countAsLive: !isInitial);
    emitMessages(
      loadingState: SuccessfulLoading(),
      connectionStatus: ChatConnectionStatus.connected,
    );
  }
}
