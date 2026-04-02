import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/authentication_methods/delete_fake_auth_account/domain/repository_abstraction/delete_fake_auth_account_repo_abstraction.dart';

class DeleteFakeAuthAccountUseCase {
  final DeleteFakeAuthAccountRepoAbstraction repoAbstraction;

  DeleteFakeAuthAccountUseCase({required this.repoAbstraction});

  Future<Either<Failure, Unit>> call({
    required String accessToken,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.deleteFakeAuthAccount(
      accessToken: accessToken,
      cancelToken: cancelToken,
    );
  }
}
