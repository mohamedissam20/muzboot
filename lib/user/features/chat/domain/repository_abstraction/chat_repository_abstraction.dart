import 'package:dartz/dartz.dart';
import '../../../../core/failures/failure.dart';
import '../../../../core/services/remote/sse_service/firebase_streaming_mapper.dart';

abstract class ChatRepositoryAbstraction {
  Future<Either<Failure, Stream<FirebaseStreamEvent>>> listen();
  Future<Either<Failure, Unit>> switchMethod({required Map<String,dynamic> data});
}