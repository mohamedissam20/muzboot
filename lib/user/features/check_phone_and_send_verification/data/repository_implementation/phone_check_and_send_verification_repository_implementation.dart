import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';

import '../../domain/repository_abstraction/phone_check_and_send_verification_repository_abstraction.dart';
import '../data_source/phone_check_and_send_verification_remote_data_source_abstraction.dart';

class PhoneCheckAndSendVerificationRepositoryImplementation
    extends PhoneCheckAndSendVerificationRepositoryAbstraction {
  final PhoneCheckAndSendVerificationRemoteDataSourceAbstraction
  remoteDataSourceAbstraction;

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

    return result.fold((failure) => Left(failure), (response) {
      final dataList = response.data as List<dynamic>? ?? [];

      final bool exists = dataList.any((e) {
        return e is Map<String, dynamic> && e.containsKey('document');
      });

      return Right(exists);
    });
  }

  @override
  Future<Either<Failure, String>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async {
    final String smsCode = '${100000 + Random.secure().nextInt(900000)}';

    final Map<String, dynamic> data = {
      'phone_number_or_group_id': fullPhoneNumberWithPlusAndCountryKey
          .replaceFirst('+', ''),
      'is_group': false,
      'message': "the code is -> $smsCode",
    };

    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .sendPhoneVerification(
          fullPhoneNumberWithPlusAndCountryKey:
              fullPhoneNumberWithPlusAndCountryKey,
          smsCode: smsCode,
          data: data,
          cancelToken: cancelToken,
        );

    return result.fold(
      (failure) => Left(failure),
      (response) => Right(smsCode),
    );
  }
}
