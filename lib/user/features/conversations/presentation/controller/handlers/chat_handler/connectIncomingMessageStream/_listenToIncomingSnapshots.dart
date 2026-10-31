// شرح: ربط أحداث الاستريم بالمعالج، مع تجاهل الأحداث القديمة أو الملغاة ومعالجة أخطاء البث.
// هذه وظيفة صغيرة من فتح استريم الرسائل الواردة، وتستخدم حالة ChatHandler نفسها.
part of '../../chat_handler.dart';

extension ListenToIncomingSnapshotsPart on ChatHandler {
  void _listenToIncomingSnapshots(
    Stream<Either<Failure, Map<String, dynamic>>> stream,
    CancelToken token,
    int requestId,
  ) {
    messageSubscription = stream.listen(
      (result) {
        if (cubit.isClosed ||
            token.isCancelled ||
            requestId != startRequestId) {
          return;
        }
        result.fold(_emitIncomingStreamFailure, handleIncomingSnapshot);
        completeInitialIncomingSnapshotReadiness(requestId);
      },
      onError: (Object error, StackTrace stackTrace) {
        if (cubit.isClosed ||
            token.isCancelled ||
            requestId != startRequestId) {
          return;
        }
        _emitIncomingStreamFailure(FailureMapper.fromObject(error, stackTrace));
        completeInitialIncomingSnapshotReadiness(requestId);
      },
    );
  }
}
