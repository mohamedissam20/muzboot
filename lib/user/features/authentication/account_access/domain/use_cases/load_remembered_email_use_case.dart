import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';

class LoadRememberedEmailUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;

  LoadRememberedEmailUseCase({
    required this.accountAccessRepositoryAbstraction,
  });

  Future<Either<Failure, String?>> call() =>
      accountAccessRepositoryAbstraction.getRememberedEmail();
}
