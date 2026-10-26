// شرح: يصفّر بيانات الجلسة السابقة قبل تحميل المحادثة من جديد.
// يشمل الرسائل وعدد الظاهر منها ومؤشرات الاستريم والـpagination والـcursors، مع إبقاء الاعتماديات والاشتراكات في مكانها.
part of '../../chat_handler.dart';

extension ResetStartStatePart on ChatHandler {
  void _resetStartState() {
    loadedMessages.clear();
    visibleCount = ChatHandler.pageSize;
    messageStreamReceivedInitialSnapshot = false;
    ownStatusStreamReceivedInitialSnapshot = false;
    hasMoreOwn = false;
    hasMoreIncoming = false;
    isViewingLatest = true;
    ownCursor = null;
    incomingCursor = null;
    incomingStreamCursor = null;
    incomingCatchUpTarget = null;
    countIncomingCatchUpAsLive = false;
  }
}
