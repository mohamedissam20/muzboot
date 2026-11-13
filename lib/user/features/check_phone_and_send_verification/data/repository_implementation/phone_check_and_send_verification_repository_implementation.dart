import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import '../../domain/repository_abstraction/phone_check_and_send_verification_repository_abstraction.dart';
import '../data_source/remote/remote_data_source_abstraction.dart';

class PhoneCheckAndSendVerificationRepositoryImplementation
    extends PhoneCheckAndSendVerificationRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  PhoneCheckAndSendVerificationRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, bool>> checkPhoneExistence({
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

    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .checkPhoneExistence(
          fullPhoneNumberWithPlusAndCountryKey:
              fullPhoneNumberWithPlusAndCountryKey,
          data: data,
          cancelToken: cancelToken,
        );

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw Exception());
      return Left(failure);
    }

    final dynamic rawData = result.getOrElse(() => throw Exception()).data;
    if (rawData is! List || rawData.any((item) => item is! Map)) {
      return Left(
        InvalidResponseFailure(
          rawError: rawData,
          stackTrace: StackTrace.current,
        ),
      );
    }

    bool exists = false;
    for (final dynamic item in rawData) {
      final Map<dynamic, dynamic> queryResult = item as Map<dynamic, dynamic>;
      if (queryResult.containsKey('error')) {
        return Left(
          InvalidResponseFailure(
            rawError: queryResult,
            stackTrace: StackTrace.current,
          ),
        );
      }

      if (!queryResult.containsKey('document')) continue;

      final dynamic document = queryResult['document'];
      if (document is! Map || document['name'] is! String) {
        return Left(
          InvalidResponseFailure(
            rawError: queryResult,
            stackTrace: StackTrace.current,
          ),
        );
      }
      exists = true;
    }

    return Right(exists);
  }

  @override
  Future<Either<Failure, String>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async {
    final String verificationCode =
        '${100000 + Random.secure().nextInt(900000)}';

    final Map<String, dynamic> data = {
      'phone_number_or_group_id': fullPhoneNumberWithPlusAndCountryKey
          .replaceFirst('+', ''),
      'is_group': false,
      'message': "the code is -> $verificationCode",
    };

    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .sendPhoneVerification(
          fullPhoneNumberWithPlusAndCountryKey:
              fullPhoneNumberWithPlusAndCountryKey,
          smsCode: verificationCode,
          data: data,
          cancelToken: cancelToken,
        );

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw Exception());
      return Left(failure);
    }

    result.getOrElse(() => throw Exception());
    return Right(verificationCode);
  }
}
