import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../../shared/failures/failure_abstract_class.dart';

abstract class PhoneCheckAndSendVerificationRepositoryAbstraction {
  Future<Either<Failure, bool>> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, String>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  });
}
