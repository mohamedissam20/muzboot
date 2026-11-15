import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/remember_me/domain/repository_abstraction/session_management_repository_abstraction.dart';

class PrepareForAnotherAccountUseCase {
  final SessionManagementRepositoryAbstraction
  sessionManagementRepositoryAbstraction;

  PrepareForAnotherAccountUseCase({
    required this.sessionManagementRepositoryAbstraction,
  });

  Future<Either<Failure, Unit>> call() {
    return sessionManagementRepositoryAbstraction.prepareForAnotherAccount();
  }
}
