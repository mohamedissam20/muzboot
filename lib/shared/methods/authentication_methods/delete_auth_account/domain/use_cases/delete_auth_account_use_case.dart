import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_auth_account/domain/repository_abstraction/delete_auth_account_repo_abstraction.dart';

class DeleteAuthAccountUseCase {
  final DeleteAuthAccountRepoAbstraction repoAbstraction;

  DeleteAuthAccountUseCase({required this.repoAbstraction});

  Future<Either<Failure, Unit>> call({
    required String accessToken,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.deleteAuthAccount(
      accessToken: accessToken,
      cancelToken: cancelToken,
    );
  }
}
