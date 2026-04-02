import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/secure/secure_api_keys.dart';

class SendResetPasswordEmailHelper{
  final Dio dio;
  SendResetPasswordEmailHelper({required this.dio});

  Future<Either<Failure,Unit>> sendResetPasswordEmail({required String email,required CancelToken cancelToken}) async {

    final Map<String,dynamic> data = {
      "requestType": "PASSWORD_RESET",
      "email": email,
    };

    try{
      await dio.post(
        "https://identitytoolkit.googleapis.com/v1/accounts:sendOobCode",
        data: data,
        queryParameters: {
          "key" : SecureApiKeys.wepApiKey,
        },
        cancelToken: cancelToken,
      );

      return Right(unit);

    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

}
