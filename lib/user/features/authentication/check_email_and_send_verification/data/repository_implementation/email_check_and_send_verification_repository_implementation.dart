import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import '../../../../../core/failures/failure.dart';
import '../../../../../core/failures/network_failures/network_failures.dart';
import '../../domain/repository_abstraction/email_check_and_send_verification_repository_abstraction.dart';
import '../data_source/remote/remote_data_source_abstraction.dart';

class EmailCheckAndSendVerificationRepositoryImplementation
    extends EmailCheckAndSendVerificationRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  EmailCheckAndSendVerificationRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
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

    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .checkEmailExistence(data: data, cancelToken: cancelToken);

    return result.fold((failure) => Left(failure), (response) {
      final rawData = response.data;
      if (rawData is! List || rawData.any((item) => item is! Map)) {
        return Left(
          InvalidResponseFailure(
            rawError: rawData,
            stackTrace: StackTrace.current,
          ),
        );
      }

      var exists = false;
      for (final item in rawData) {
        if (item.containsKey('document')) {
          if (item['document'] is! Map) {
            return Left(
              InvalidResponseFailure(
                rawError: rawData,
                stackTrace: StackTrace.current,
              ),
            );
          }
          exists = true;
        }
      }

      return Right(exists);
    });
  }

  @override
  Future<Either<Failure, String>> sendEmailVerification({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final String subject = 'verify your account';
    final String name = "trz";
    final String serviceId = 'service_sdhe0vx';
    final String templateId = "template_wi5w5xw";
    final String publicKey = "LmR-tmIWPxtTS1ZuJ";
    final String smsCode = '${100000 + Random.secure().nextInt(900000)}';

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

    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .sendEmailVerification(data: data, cancelToken: cancelToken);

    return result.fold((failure) => Left(failure), (response) {
      return Right(smsCode);
    });
  }

  @override
  Future<Either<Failure, Unit>> sendResetPasswordEmail({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "requestType": "PASSWORD_RESET",
      "email": email,
    };

    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .sendResetPasswordEmail(data: data, cancelToken: cancelToken);

    return result.fold((failure) => Left(failure), (response) {
      return Right(unit);
    });
  }
}
