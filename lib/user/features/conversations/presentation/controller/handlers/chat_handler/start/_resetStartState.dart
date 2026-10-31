// شرح: يصفّر بيانات الجلسة السابقة قبل تحميل المحادثة من جديد.
// يفرغ الدفعة المخفية ومؤشرات الاستريم والـpagination والـcursors.
part of '../../chat_handler.dart';

extension ResetStartStatePart on ChatHandler {
  void _resetStartState() {
    isInitialStartSyncing = false;
    initialPageFailureMessage = null;
    olderPageFailureMessage = null;
    paginationBuffer.clear();
    hasMoreOwn = false;
    hasMoreIncoming = false;
    isViewingLatest = true;
    ownCursor = null;
    incomingCursor = null;
    incomingStreamCursor = null;
    incomingCatchUpTarget = null;
  }
}
