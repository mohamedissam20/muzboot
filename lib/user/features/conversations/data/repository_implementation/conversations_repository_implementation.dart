import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/error_mapper.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/sse_service/firebase_streaming_mapper.dart';
import 'package:shopping/user/core/services/remote/sse_service/sse_parser.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

import '../data_source/conversations_remote_data_source_abstraction.dart';

class ConversationsRepositoryImplementation implements ConversationsRepositoryAbstraction{
  final ConversationsRemoteDataSourceAbstraction remoteDataSource;
  const ConversationsRepositoryImplementation({required this.remoteDataSource});

  @override
  Future<Either<Failure, Stream<FirebaseStreamEvent>>> listen({required String userId, required CancelToken cancelToken}) async {

    final Either<Failure,Response<ResponseBody>> result = await remoteDataSource.listen(userId: userId, cancelToken: cancelToken);

    if(result.isLeft()){
      final Failure failure = result.swap().getOrElse(() => throw Exception());
      return Left(failure);
    }

    final Response<ResponseBody> response = result.getOrElse(() => throw Exception());

    final ResponseBody? responseBody = response.data;

    if (responseBody == null) {
      return Left(NullArgumentFailure(rawError: null, stackTrace: null));
    }

    final Stream<SseEventModel> sseStream = SseParser.parse(responseBody.stream);
    final Stream<FirebaseStreamEvent> firebaseStream = FirebaseStreamingMapper.fromSseEvent(sseStream);
    return Right(firebaseStream);
  }

  // @override
  // Future<Either<Failure, Unit>> switchMethod({required Map<String,dynamic> data}) async{
  //   final Either<Failure,Response> result = await remoteDataSource.switchMethod(data: data);
  //   if(result.isLeft()){
  //     final Failure failure = result.swap().getOrElse(() => throw Exception());
  //     return Left(failure);
  //   }
  //   return const Right(unit);
  // }


}