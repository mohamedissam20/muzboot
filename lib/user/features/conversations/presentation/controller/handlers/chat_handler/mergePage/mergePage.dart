// شرح: هذا الملف ينسق دمج صفحة واحدة في مخزن الرسائل. يفوض معالجة كل سجل وترتيب الإيصالات إلى وظائف مستقلة.
// يحتفظ برسائل الطرفين في المخزن، ويحسب الجديدة الواردة فقط حتى يحدّث العرض عند الحاجة.
part of '../../chat_handler.dart';

extension MergePagePart on ChatHandler {
  int mergePage(
    ChatPage page, {
    required String senderId,
    bool countAsLive = false,
  }) {
    final incoming = <MessageEntity>[];
    final confirmedOutgoingIds = <String>[];
    var addedCount = 0;
    for (final item in page.items) {
      addedCount += _mergePageItem(
        item,
        senderId,
        incoming,
        confirmedOutgoingIds,
      );
    }
    discardPendingMessages(confirmedOutgoingIds);
    _sortAndMarkPageIncoming(incoming);
    if (countAsLive) visibleCount += addedCount;
    return addedCount;
  }
}
