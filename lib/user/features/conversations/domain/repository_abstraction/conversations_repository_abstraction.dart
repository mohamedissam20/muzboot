import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/failures/failure.dart';
import '../../domain/entities/chat_screen_entity.dart';

abstract class ConversationsRepositoryAbstraction {
  Future<Either<Failure, Stream<Map<String, ChatScreenEntity>>>> listen({required String userId,required CancelToken cancelToken});
}