import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_account/domain/models/delete_account_model.dart';

abstract class DeleteAccountRepoAbstraction {
  Future<Either<Failure, Unit>> deleteAccount({
    required DeleteAccountModel model,
    required CancelToken cancelToken,
  });
}
