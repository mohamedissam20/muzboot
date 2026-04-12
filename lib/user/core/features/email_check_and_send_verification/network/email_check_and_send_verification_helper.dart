import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/network_services/server_end_points.dart';
import '../../../../../shared/secure/secure_api_keys.dart';
import '../../get_user_data/data/models/user_model.dart';


class EmailCheckAndSendVerificationHelper {
  final Dio dio;

  EmailCheckAndSendVerificationHelper({required this.dio});

  Future<Either<Failure, bool>> checkEmailExistence({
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

    try {
      final Response result = await dio.post(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
        data: data,
        cancelToken: cancelToken,
      );

      final dataList = result.data as List<dynamic>? ?? [];

      final bool exists = dataList.any((e) {
        return e is Map<String, dynamic> && e.containsKey('document');
      });

      return Right(exists);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, String>> postDataToSendEmailVerification({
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

    try {
      await dio.post(
        "https://api.emailjs.com/api/v1.0/email/send",
        options: Options(headers: {"Content-Type": "application/json"}),
        data: data,
        cancelToken: cancelToken,
      );

      return Right(smsCode);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, Unit>> sendResetPasswordEmail({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "requestType": "PASSWORD_RESET",
      "email": email,
    };

    try {
      await dio.post(
        "https://identitytoolkit.googleapis.com/v1/accounts:sendOobCode",
        data: data,
        queryParameters: {"key": SecureApiKeys.wepApiKey},
        cancelToken: cancelToken,
      );

      return Right(unit);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
