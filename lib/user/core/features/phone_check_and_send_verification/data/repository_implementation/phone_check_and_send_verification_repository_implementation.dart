import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../../shared/failures/failure_mapper.dart';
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
    try {
      final bool result = await remoteDataSourceAbstraction.checkPhoneExistence(
        fullPhoneNumberWithPlusAndCountryKey:
            fullPhoneNumberWithPlusAndCountryKey,
        cancelToken: cancelToken,
      );
      return Right(result);
    } on Exception catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  @override
  Future<Either<Failure, String>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async {
    try {
      final String result = await remoteDataSourceAbstraction
          .sendPhoneVerification(
            fullPhoneNumberWithPlusAndCountryKey:
                fullPhoneNumberWithPlusAndCountryKey,
            cancelToken: cancelToken,
          );
      return Right(result);
    } on Exception catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
