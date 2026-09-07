import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/error_mapper.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/sse_service/firebase_streaming_mapper.dart';
import 'package:shopping/user/core/services/remote/sse_service/sse_parser.dart';
import 'package:shopping/user/features/chat/domain/repository_abstraction/chat_repository_abstraction.dart';

import '../data_sources/chat_remote_data_source_abstraction.dart';

class ChatRepositoryImplementation implements ChatRepositoryAbstraction{
  final ChatRemoteDataSourceAbstraction remoteDataSource;
  const ChatRepositoryImplementation({required this.remoteDataSource});

  @override
  Future<Either<Failure, Stream<FirebaseStreamEvent>>> listen() async {

    final Either<Failure,Response<ResponseBody>> result = await remoteDataSource.listen();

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

  @override
  Future<Either<Failure, Unit>> switchMethod({required Map<String,dynamic> data}) async{
    final Either<Failure,Response> result = await remoteDataSource.switchMethod(data: data);
    if(result.isLeft()){
      final Failure failure = result.swap().getOrElse(() => throw Exception());
      return Left(failure);
    }
    return const Right(unit);
  }


}