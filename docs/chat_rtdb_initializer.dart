import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

Future<void> initializeChatStructure() async {
  const baseUrl = 'https://furniture-1a005-default-rtdb.firebaseio.com';

  const user1 = 'FB1fPlfMogTXx6VkjfdEWPtjI8I3';
  const user2 = '7A7FAw6PEgbZdoA3lxVig8SMMkC2';
  const user3 = 'uqc4zZd9r1PMTjtyOMsV4pGk99u1';

  final users = [user1, user2, user3];
  final now = DateTime.now().millisecondsSinceEpoch;
  final conversations = <String, dynamic>{};
  final conversationsByUser = <String, dynamic>{};
  final userChats = <String, dynamic>{};
  final presence = <String, dynamic>{};

  for (final userId in users) {
    conversationsByUser[userId] = <String, dynamic>{};
    presence[userId] = {'lastSeen': 0};
  }

  void createConversation({
    required String conversationId,
    required String firstUser,
    required String secondUser,
    required List<(String senderId, String content)> messages,
  }) {
    final messagesByRecipient = <String, dynamic>{};
    final conversationCreatedAt = now - messages.length * 1000;
    final lastActivityAt = conversationCreatedAt + messages.length * 1000;
    final lastMessage = messages.isEmpty ? null : messages.last;
    final unreadCounts = <String, int>{firstUser: 0, secondUser: 0};

    for (var i = 0; i < messages.length; i++) {
      final message = messages[i];
      final messageTimestamp = conversationCreatedAt + (i + 1) * 1000;
      final recipientId = message.$1 == firstUser ? secondUser : firstUser;
      final messageId =
          '${conversationId}_message_${(i + 1).toString().padLeft(4, '0')}';
      final recipientMessages =
          messagesByRecipient.putIfAbsent(
                recipientId,
                () => <String, dynamic>{},
              )
              as Map<String, dynamic>;
      final messagesBySender =
          recipientMessages.putIfAbsent(message.$1, () => <String, dynamic>{})
              as Map<String, dynamic>;

      messagesBySender[messageId] = {
        'isSeen': false,
        'deliveredAt': messageTimestamp,
        'content': message.$2,
        'type': 'text',
        'createdAt': messageTimestamp,
        'submittedAt': messageTimestamp,
        'senderId': message.$1,
      };

      unreadCounts[recipientId] = unreadCounts[recipientId]! + 1;
    }

    conversations[conversationId] = {
      'type': 'direct',
      'createdAt': conversationCreatedAt,
      'createdBy': firstUser,
      'members': {
        firstUser: {'role': 'member', 'joinedAt': conversationCreatedAt},
        secondUser: {'role': 'member', 'joinedAt': conversationCreatedAt},
      },
      'typing': {
        firstUser: {'lastTypingAt': 0},
        secondUser: {'lastTypingAt': 0},
      },
    };

    for (final entry in messagesByRecipient.entries) {
      final recipientConversations =
          userChats.putIfAbsent(entry.key, () => <String, dynamic>{})
              as Map<String, dynamic>;
      recipientConversations[conversationId] = {'messages': entry.value};
    }

    for (final userId in [firstUser, secondUser]) {
      final otherUserId = userId == firstUser ? secondUser : firstUser;
      (conversationsByUser[userId] as Map<String, dynamic>)[conversationId] = {
        'type': 'direct',
        'lastActivityAt': lastActivityAt,
        'otherUserId': otherUserId,
        'lastMessage': lastMessage == null
            ? null
            : {
                'content': lastMessage.$2,
                'senderId': lastMessage.$1,
                'createdAt': lastActivityAt,
              },
        'unreadCount': unreadCounts[userId],
      };
    }
  }

  createConversation(
    conversationId: 'K8mP2xQ7VrL4nT9aBcDeF1GhJ3Zx',
    firstUser: user1,
    secondUser: user2,
    messages: [
      (user1, 'Hello 👋'),
      (user2, 'Hey! How are you? 😊'),
      (user1, 'I am fine, thanks!'),
      (user2, 'What are you doing?'),
      (user1, 'I am working on my Flutter app.'),
      (user2, 'That sounds great! 🔥'),
      (user1, 'Thank you!'),
      (user2, 'You are welcome ❤️'),
    ],
  );

  createConversation(
    conversationId: 'N4vR8kW2pL7sM5aXcD9eF3GhJ6Yz',
    firstUser: user1,
    secondUser: user3,
    messages: [
      (user3, 'السلام عليكم 👋'),
      (user1, 'وعليكم السلام ورحمة الله ❤️'),
      (user3, 'عامل إيه؟'),
      (user1, 'الحمد لله، إنت أخبارك إيه؟'),
      (user3, 'تمام الحمد لله 😊'),
      (user1, 'كويس جدًا!'),
    ],
  );

  createConversation(
    conversationId: 'T6qB9mH3xK2vR7nPcL5aD8FgJ4Wy',
    firstUser: user2,
    secondUser: user3,
    messages: [
      (user2, 'Hey bro!'),
      (user3, 'Hey! What is up?'),
      (user2, 'Are you free today?'),
      (user3, 'Yes, I am free.'),
      (user2, 'Let us meet later.'),
      (user3, 'Sure! See you 😎'),
    ],
  );

  final data = {
    'conversations': conversations,
    'conversationsByUser': conversationsByUser,
    'userChats': userChats,
    'presence': presence,
  };

  try {
    final response = await Dio().patch(
      '$baseUrl/chats.json',
      data: data,
      options: Options(headers: {'Content-Type': 'application/json'}),
    );

    debugPrint('✅ Chat structure initialized');
    debugPrint('Total conversations: ${conversations.length}');
    debugPrint(response.data.toString());
  } on DioException catch (error) {
    debugPrint('❌ Error: ${error.response?.statusCode}');
    debugPrint((error.response?.data ?? error.message).toString());
  }
}
