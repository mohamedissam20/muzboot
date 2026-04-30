import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/features/phone_check_and_send_verification/data/data_source/phone_check_and_send_verification_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import '../../../../services/remote/dio_helper.dart';

class PhoneCheckAndSendVerificationRemoteDataSourceImplementation
    extends PhoneCheckAndSendVerificationRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  PhoneCheckAndSendVerificationRemoteDataSourceImplementation({
    required this.dioHelper,
  });

  @override
  Future<Either<AppError, Response>> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.postAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
      data: data,
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, Response>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required String smsCode,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.postAppError(
      url: "https://mywhinlite.p.rapidapi.com/sendmsg",
      data: data,
      accessToken: NoAccessToken(),
      options: Options(
        headers: {
          'x-rapidapi-key':
              'f2abac5799mshf94882c226b6de1p14752ejsn7531abf57720',
          'x-rapidapi-host': 'mywhinlite.p.rapidapi.com',
        },
      ),
      cancelToken: cancelToken,
    );
  }
}
