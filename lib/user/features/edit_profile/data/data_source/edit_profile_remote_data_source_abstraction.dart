import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class EditProfileRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> submitEdit({
    required String userId,
    required Map<String, dynamic> data,
    required List<String> fieldPaths,
    required CancelToken cancelToken,
  });
}
