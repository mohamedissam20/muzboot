class ChatPaginationCursor {
  final int timestamp;
  final String key;

  const ChatPaginationCursor({
    required this.timestamp,
    required this.key,
  });
}

class ChatPageItem {
  final String id;
  final Map<String, dynamic> data;

  const ChatPageItem({
    required this.id,
    required this.data,
  });
}

class ChatPage {
  final List<ChatPageItem> items;
  final ChatPaginationCursor? nextCursor;
  final bool hasMore;

  const ChatPage({
    required this.items,
    required this.nextCursor,
    required this.hasMore,
  });
}