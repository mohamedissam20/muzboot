import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

class UpdateMessageReceiptUseCase {
  final ConversationsRepositoryAbstraction repository;

  const UpdateMessageReceiptUseCase({required this.repository});

  Future<Either<Failure, bool>> call({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required String messageId,
    required bool markDeliveredAt,
    required DateTime? deliveredAt,
    required bool markSeen,
    required CancelToken cancelToken,
  }) {
    return repository.updateMessageReceipt(
      viewerId: viewerId,
      conversationId: conversationId,
      senderId: senderId,
      messageId: messageId,
      markDeliveredAt: markDeliveredAt,
      deliveredAt: deliveredAt,
      markSeen: markSeen,
      cancelToken: cancelToken,
    );
  }

  Future<Either<Failure, bool>> clearConversationUnreadCount({
    required String viewerId,
    required String conversationId,
    required CancelToken cancelToken,
  }) {
    return repository.clearConversationUnreadCount(
      viewerId: viewerId,
      conversationId: conversationId,
      cancelToken: cancelToken,
    );
  }
}
