import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import '../../../../../core/failures/failure.dart';
import 'email_check_and_send_verification_remote_data_source_abstraction.dart';

class EmailCheckAndSendVerificationRemoteDataSourceImplementation
    extends EmailCheckAndSendVerificationRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  EmailCheckAndSendVerificationRemoteDataSourceImplementation({
    required this.dioHelper,
  });

  @override
  Future<Either<Failure, Response>> checkEmailExistence({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.post(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
      data: data,
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> sendEmailVerification({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.post(
      url: "https://api.emailjs.com/api/v1.0/email/send",
      data: data,
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response>> sendResetPasswordEmail({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.post(
      url: "https://identitytoolkit.googleapis.com/v1/accounts:sendOobCode",
      data: data,
      queryParameters: {"key": SecureApiKeys.wepApiKey},
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }
}
