import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';

import '../../../../failures/failure_mapper.dart';
import '../../../../secure/secure_api_keys.dart';

class DeleteFakeAuthAccountHelper{
  final Dio dio;
  DeleteFakeAuthAccountHelper({required this.dio});

  Future<Either<Failure,Unit>> deleteFakeAuthAccount({required String accessToken,required CancelToken cancelToken,})async{
    try{
      await dio.post(
        "https://identitytoolkit.googleapis.com/v1/accounts:delete",
        data: {
          'idToken': accessToken,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
        queryParameters: {
          "key" : SecureApiKeys.wepApiKey,
        }
      );
      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

}