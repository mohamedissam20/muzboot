// شرح: هذا الملف يعالج snapshot لحالات رسائل المستخدم، ويجمع معرّفات الرسائل المؤكدة ثم يصدر تحديثًا واحدًا للواجهة.
// دمج كل سجل مفصول في ملف مجاور لتبقى هذه الميثود قصيرة.
part of '../../chat_handler.dart';

extension HandleOwnMessageStatusSnapshotPart on ChatHandler {
  void handleOwnMessageStatusSnapshot(Map<String, dynamic> snapshot) {
    if (cubit.isClosed) return;
    var hasUpdates = false;
    final confirmedIds = <String>[];
    final presentationMessages = cubit.state.messages.toList();
    final latestKnownOwnTimestamp = retainedMessages
        .where((message) => message.senderId == currentUserId)
        .map((message) => message.createdAt.millisecondsSinceEpoch)
        .fold<int?>(null, (latest, timestamp) {
          return latest == null || timestamp > latest ? timestamp : latest;
        });
    for (final entry in snapshot.entries) {
      if (_mergeOwnMessageStatusEntry(
        entry,
        confirmedIds,
        presentationMessages,
        latestKnownOwnTimestamp,
      )) {
        hasUpdates = true;
      }
    }
    discardPendingMessages(confirmedIds);
    if (hasUpdates) {
      emitMessages(
        messages: presentationMessages,
        loadingState: SuccessfulLoading(),
      );
    }
  }
}
