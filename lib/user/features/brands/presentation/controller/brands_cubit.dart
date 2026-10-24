import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/brands/domain/use_cases/get_brands_use_case.dart';
import 'package:shopping/user/features/brands/presentation/controller/brands_states.dart';

import '../../../home/domain/entities/partition_entity.dart';
import '../../domain/entities/brand_entity.dart';
import 'handlers/brands_handler.dart';

class BrandsCubit extends Cubit<BrandsStates> {
  final GetBrandsUseCase getBrandsUseCase;

  late final BrandsHandler brandsHandler;

  BrandsCubit({required this.getBrandsUseCase}) : super(BrandsStates.initial()) {
    initializeChatStructure();
    brandsHandler = BrandsHandler(
      this,
      getBrandsUseCase: getBrandsUseCase,
    );
  }

  Future<void> initializeChatStructure() async {
    const baseUrl = 'https://furniture-1a005-default-rtdb.firebaseio.com';

    const user1 = 'FB1fPlfMogTXx6VkjfdEWPtjI8I3';
    const user2 = '7A7FAw6PEgbZdoA3lxVig8SMMkC2';
    const user3 = 'uqc4zZd9r1PMTjtyOMsV4pGk99u1';

    final users = [user1, user2, user3];
    final now = DateTime.now().millisecondsSinceEpoch;
    final data = <String, dynamic>{};
    var conversationCount = 0;

    for (final userId in users) {
      data['chats/presence/$userId'] = {'lastSeen': 0};
    }

    void createConversation({
      required String conversationId,
      required String firstUser,
      required String secondUser,
      required List<(String senderId, String content)> messages,
    }) {
      conversationCount++;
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

        data['userChats/$recipientId/$conversationId/messages/${message.$1}/$messageId'] =
        {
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

      data['chats/conversations/$conversationId/typing'] = {
        firstUser: {'lastTypingAt': 0},
        secondUser: {'lastTypingAt': 0},
      };

      for (final userId in [firstUser, secondUser]) {
        final otherUserId = userId == firstUser ? secondUser : firstUser;
        data['conversationsByUser/$userId/$conversationId'] = {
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

    try {
      final response = await Dio().patch(
        '$baseUrl/chats.json',
        data: data,
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      debugPrint('✅ Chat structure initialized');
      debugPrint('Total conversations: $conversationCount');
      debugPrint(response.data.toString());
    } on DioException catch (error) {
      debugPrint('❌ Error: ${error.response?.statusCode}');
      debugPrint((error.response?.data ?? error.message).toString());
    }
  }

  CancelToken? getBrandsCancelToken;

  @override
  void emit(BrandsStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    brandsHandler.dispose();
    await super.close();
  }

  List<BrandEntity> brands = [];

  Future<void> getBrands({required PartitionEntity partitionEntity}) =>
      brandsHandler.getBrands(partitionEntity: partitionEntity);
}
