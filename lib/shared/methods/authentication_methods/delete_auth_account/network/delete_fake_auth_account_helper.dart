import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';

import '../../../../failures/failure_mapper.dart';
import '../../../../secure/secure_api_keys.dart';

class DeleteAuthAccountHelper {
  final Dio dio;
  DeleteAuthAccountHelper({required this.dio});

  Future<Either<Failure, Unit>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    try {
      await dio.post(
        "https://identitytoolkit.googleapis.com/v1/accounts:delete",
        data: {'idToken': accessToken},
        options: Options(headers: {'Content-Type': 'application/json'}),
        queryParameters: {"key": SecureApiKeys.wepApiKey},
      );
      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
