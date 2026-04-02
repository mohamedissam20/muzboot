import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/authentication_methods/check_phone_existence/domain/repository_abstraction/check_phone_existence_repo_abstraction.dart';

class CheckPhoneExistenceUseCase {
  final CheckPhoneExistenceRepoAbstraction repoAbstraction;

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
