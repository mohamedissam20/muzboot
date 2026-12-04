import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/data/models/oauth_transaction_model.dart';

abstract class LocalDataSourceAbstraction {
  Future<Either<Failure, Unit>> saveOAuthTransaction({
    required OAuthTransactionModel transaction,
  });

  Future<Either<Failure, OAuthTransactionModel?>> getOAuthTransaction();

  Future<Either<Failure, Unit>> removeOAuthTransaction();

  Future<Either<Failure, String?>> getRememberedEmail();

  Future<Either<Failure, Unit>> setRememberedEmail({required String? email});
}
