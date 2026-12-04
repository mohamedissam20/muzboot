import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';

class SaveRememberedEmailUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;

  SaveRememberedEmailUseCase({
    required this.accountAccessRepositoryAbstraction,
  });

  Future<Either<Failure, Unit>> call({required String? email}) =>
      accountAccessRepositoryAbstraction.setRememberedEmail(email: email);
}
