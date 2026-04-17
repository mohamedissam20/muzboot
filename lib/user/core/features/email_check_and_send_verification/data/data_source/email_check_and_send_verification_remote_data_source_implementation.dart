import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/get_user_data/data/models/user_model.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import '../../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../../shared/failures/failure_mapper.dart';
import 'email_check_and_send_verification_remote_data_source_abstraction.dart';

class EmailCheckAndSendVerificationRemoteDataSourceImplementation
    extends EmailCheckAndSendVerificationRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  EmailCheckAndSendVerificationRemoteDataSourceImplementation({
    required this.dioHelper,
  });

  @override
  Future<bool> checkEmailExistence({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "structuredQuery": {
        "from": [
          {"collectionId": ServerEndPoints.usersCollection},
        ],
        "where": {
          "fieldFilter": {
            "field": {"fieldPath": UserModel.emailEndPoint},
            "op": "EQUAL",
            "value": {"stringValue": email},
          },
        },
      },
    };
    final Either<Failure, Response> result = await dioHelper.post(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
      data: data,
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold((failure) => throw FailureMapper.toException(failure), (
      response,
    ) {
      final dataList = response.data as List<dynamic>? ?? [];

      final bool exists = dataList.any((e) {
        return e is Map<String, dynamic> && e.containsKey('document');
      });

      return exists;
    });
  }

  @override
  Future<String> sendEmailVerification({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final String subject = 'verify your account';
    final String name = "trz";
    final String serviceId = 'service_sdhe0vx';
    final String templateId = "template_wi5w5xw";
    final String publicKey = "LmR-tmIWPxtTS1ZuJ";
    final String smsCode = '${100000 + Random().nextInt(900000)}';

    final Map<String, dynamic> data = {
      "service_id": serviceId,
      "template_id": templateId,
      "user_id": publicKey,
      "template_params": {
        'my_name': name,
        "to_email": email,
        "message": smsCode,
        "subject": subject,
      },
    };

    final Either<Failure, Response> result = await dioHelper.post(
      url: "https://api.emailjs.com/api/v1.0/email/send",
      data: data,
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold((failure) => throw FailureMapper.toException(failure), (
      response,
    ) {
      return smsCode;
    });
  }

  @override
  Future<Unit> sendResetPasswordEmail({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "requestType": "PASSWORD_RESET",
      "email": email,
    };

    final Either<Failure, Response> result = await dioHelper.post(
      url: "https://identitytoolkit.googleapis.com/v1/accounts:sendOobCode",
      data: data,
      queryParameters: {"key": SecureApiKeys.wepApiKey},
      accessToken: NoAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold((failure) => throw FailureMapper.toException(failure), (
      response,
    ) {
      return unit;
    });
  }
}
