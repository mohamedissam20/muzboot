import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/failures/failure.dart';

abstract class ConversationsRemoteDataSourceAbstraction {
  Future<Either<Failure, Response<ResponseBody>>> listen({required String userId,required CancelToken cancelToken});
  Future<Either<Failure, Response<ResponseBody>>> listenToConversation({required String conversationId,required CancelToken cancelToken});
  // Future<Either<Failure, Response>> switchMethod({required Map<String,dynamic> data});
}