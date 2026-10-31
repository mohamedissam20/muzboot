// شرح: هذا الملف ينسق دمج صفحة واحدة في قائمة المرشحين. يفوض كل سجل والإيصالات لوظائف مستقلة.
// يدمج الصفحة في قائمة مؤقتة يملكها المستدعي، ويحسب الرسائل الواردة الجديدة.
part of '../../chat_handler.dart';

extension MergePagePart on ChatHandler {
  int mergePage(
    ChatPage page, {
    required String senderId,
    required List<MessageEntity> candidates,
    required List<MessageEntity> presentationMessages,
    bool showNewMessagesInPresentation = false,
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
        candidates,
        presentationMessages,
        showNewMessagesInPresentation,
      );
    }
    discardPendingMessages(confirmedOutgoingIds);
    _sortAndMarkPageIncoming(incoming);
    return addedCount;
  }
}
