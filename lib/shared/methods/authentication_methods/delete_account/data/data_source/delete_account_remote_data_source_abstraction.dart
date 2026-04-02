import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/methods/authentication_methods/delete_account/domain/models/delete_account_model.dart';

abstract class DeleteAccountRemoteDataSourceAbstraction {
  Future<Unit> deleteAccount({
    required DeleteAccountModel model,
    required CancelToken cancelToken,
  });
}
