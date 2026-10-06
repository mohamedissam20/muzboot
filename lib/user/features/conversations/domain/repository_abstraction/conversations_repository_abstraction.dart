import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/services/remote/sse_service/firebase_streaming_mapper.dart';

abstract class ConversationsRepositoryAbstraction {
  Future<Either<Failure, Stream<FirebaseStreamEvent>>> listen({required String userId,required CancelToken cancelToken});
}