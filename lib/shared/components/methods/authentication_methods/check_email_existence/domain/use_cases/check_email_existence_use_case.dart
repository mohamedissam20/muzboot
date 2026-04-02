import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/authentication_methods/check_email_existence/domain/repository_abstraction/check_email_existence_repo_abstraction.dart';

class CheckEmailExistenceUseCase {
  final CheckEmailExistenceRepoAbstraction repoAbstraction;

  CheckEmailExistenceUseCase({required this.repoAbstraction});

  Future<Either<Failure, bool>> call({
    required String email,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.checkEmailExistence(
      email: email,
      cancelToken: cancelToken,
    );
  }
}
