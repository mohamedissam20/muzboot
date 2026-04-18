import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';

import '../repository_abstraction/phone_check_and_send_verification_repository_abstraction.dart';

class CheckPhoneExistenceUseCase {
  final PhoneCheckAndSendVerificationRepositoryAbstraction repoAbstraction;

  CheckPhoneExistenceUseCase({required this.repoAbstraction});

  Future<Either<Failure, bool>> call({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.checkPhoneExistence(
      fullPhoneNumberWithPlusAndCountryKey:
          fullPhoneNumberWithPlusAndCountryKey,
      cancelToken: cancelToken,
    );
  }
}
