import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';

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
  Future<Either<AppError, bool>> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) {
    return remoteDataSourceAbstraction.checkPhoneExistence(
      fullPhoneNumberWithPlusAndCountryKey:
          fullPhoneNumberWithPlusAndCountryKey,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, String>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) {
    return remoteDataSourceAbstraction.sendPhoneVerification(
      fullPhoneNumberWithPlusAndCountryKey:
          fullPhoneNumberWithPlusAndCountryKey,
      cancelToken: cancelToken,
    );
  }
}
