import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_account/domain/models/delete_account_model.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_account/domain/repository_abstraction/delete_account_repository_abstraction.dart';

class DeleteAccountUseCase {
  final DeleteAccountRepoAbstraction repo;

  DeleteAccountUseCase({required this.repo});

  Future<Either<Failure, Unit>> call({
    required DeleteAccountModel model,
    required CancelToken cancelToken,
  }) async {
    return await repo.deleteAccount(
      model: model,
      cancelToken: cancelToken,
    );
  }
}
