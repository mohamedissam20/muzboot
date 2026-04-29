import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/features/phone_check_and_send_verification/data/data_source/phone_check_and_send_verification_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import '../../../../failures/failure_mapper.dart';
import '../../../../services/remote/dio_helper.dart';

class PhoneCheckAndSendVerificationRemoteDataSourceImplementation
    extends PhoneCheckAndSendVerificationRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  PhoneCheckAndSendVerificationRemoteDataSourceImplementation({
    required this.dioHelper,
  });

  @override
  Future<Either<AppError, bool>> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "structuredQuery": {
        "from": [
          {"collectionId": ServerEndPoints.usersCollection},
        ],
        "where": {
          "fieldFilter": {
            "field": {"fieldPath": UserModel.phoneEndPoint},
            "op": "EQUAL",
            "value": {"stringValue": fullPhoneNumberWithPlusAndCountryKey},
          },
        },
      },
    };

    final Either<AppError, Response> result = await dioHelper.postAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
      data: data,
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (failure) => Left(FailureMapper.fromObject(failure)),
      (response) {
        final dataList = response.data as List<dynamic>? ?? [];

        final bool exists = dataList.any((e) {
          return e is Map<String, dynamic> && e.containsKey('document');
        });

        return Right(exists);
      },
    );
  }

  @override
  Future<Either<AppError, String>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async {
    final String smsCode = '${100000 + Random().nextInt(900000)}';

    final Map<String, dynamic> data = {
      'phone_number_or_group_id': fullPhoneNumberWithPlusAndCountryKey
          .replaceFirst('+', ''),
      'is_group': false,
      'message': "the code is -> $smsCode",
    };

    final Either<AppError, Response> result = await dioHelper.postAppError(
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

    return result.fold(
      (failure) => Left(FailureMapper.fromObject(failure)),
      (response) => Right(smsCode),
    );
  }
}
