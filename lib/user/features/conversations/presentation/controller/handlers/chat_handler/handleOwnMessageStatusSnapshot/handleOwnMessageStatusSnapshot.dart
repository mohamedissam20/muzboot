// شرح: هذا الملف يعالج snapshot لحالات رسائل المستخدم، ويجمع معرّفات الرسائل المؤكدة ثم يصدر تحديثًا واحدًا للواجهة.
// دمج كل سجل مفصول في ملف مجاور لتبقى هذه الميثود قصيرة.
part of '../../chat_handler.dart';

extension HandleOwnMessageStatusSnapshotPart on ChatHandler {
  void handleOwnMessageStatusSnapshot(Map<String, dynamic> snapshot) {
    if (cubit.isClosed) return;
    var hasUpdates = false;
    final confirmedIds = <String>[];
    for (final entry in snapshot.entries) {
      if (_mergeOwnMessageStatusEntry(entry, confirmedIds)) hasUpdates = true;
    }
    discardPendingMessages(confirmedIds);
    ownStatusStreamReceivedInitialSnapshot = true;
    if (hasUpdates) emitMessages(loadingState: SuccessfulLoading());
  }
}
