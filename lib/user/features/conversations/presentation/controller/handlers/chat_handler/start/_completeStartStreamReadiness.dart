// يكمل إشارات أول لقطة للاستريمين كي يقدر start ينتظر المزامنة الأولية فقط.
part of '../../chat_handler.dart';

extension CompleteStartStreamReadinessPart on ChatHandler {
  void completeInitialIncomingSnapshotReadiness(int requestId) {
    if (requestId != startRequestId) return;
    final completer = initialIncomingSnapshotReady;
    if (completer != null && !completer.isCompleted) completer.complete();
  }

  void completeInitialOwnStatusSnapshotReadiness(int requestId) {
    if (requestId != startRequestId) return;
    final completer = initialOwnStatusSnapshotReady;
    if (completer != null && !completer.isCompleted) completer.complete();
  }

  void completeInitialStartStreamReadiness() {
    final incoming = initialIncomingSnapshotReady;
    if (incoming != null && !incoming.isCompleted) incoming.complete();
    final ownStatus = initialOwnStatusSnapshotReady;
    if (ownStatus != null && !ownStatus.isCompleted) ownStatus.complete();
    initialIncomingSnapshotReady = null;
    initialOwnStatusSnapshotReady = null;
  }
}
