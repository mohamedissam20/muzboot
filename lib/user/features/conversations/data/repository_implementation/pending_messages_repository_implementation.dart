import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/features/conversations/data/data_source/pending_messages_local_data_source_abstraction.dart';
import 'package:shopping/user/features/conversations/data/models/message_model.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/pending_messages_repository_abstraction.dart';

class PendingMessagesRepositoryImplementation
    implements PendingMessagesRepositoryAbstraction {
  final PendingMessagesLocalDataSourceAbstraction localDataSource;

  const PendingMessagesRepositoryImplementation({
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<MessageEntity>>> getPendingMessages({
    required String userId,
    required String conversationId,
  }) async {
    try {
      final messages = await localDataSource.getPendingMessages(
        userId: userId,
        conversationId: conversationId,
      );
      return Right(messages.map((message) => message.toEntity()).toList());
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, bool>> savePendingMessage({
    required String userId,
    required String conversationId,
    required MessageEntity message,
  }) async {
    try {
      await localDataSource.savePendingMessage(
        userId: userId,
        conversationId: conversationId,
        message: MessageModel.fromEntity(message),
      );
      return const Right(true);
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, bool>> markPendingMessageFailed({
    required String userId,
    required String conversationId,
    required String messageId,
  }) async {
    try {
      await localDataSource.markPendingMessageFailed(
        userId: userId,
        conversationId: conversationId,
        messageId: messageId,
      );
      return const Right(true);
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, bool>> deletePendingMessage({
    required String userId,
    required String conversationId,
    required String messageId,
  }) async {
    try {
      await localDataSource.deletePendingMessage(
        userId: userId,
        conversationId: conversationId,
        messageId: messageId,
      );
      return const Right(true);
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }
}
