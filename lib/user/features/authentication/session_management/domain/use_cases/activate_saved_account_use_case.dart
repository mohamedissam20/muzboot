import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';

class ActivateSavedAccountUseCase {
  final SessionManagementRepositoryAbstraction
  sessionManagementRepositoryAbstraction;

  ActivateSavedAccountUseCase({
    required this.sessionManagementRepositoryAbstraction,
  });

  Future<Either<Failure, Unit>> call() {
    return sessionManagementRepositoryAbstraction.activateSavedAccount();
  }
}
