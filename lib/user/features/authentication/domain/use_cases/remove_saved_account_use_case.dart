import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/domain/entities/remove_saved_account_result_entity.dart';
import 'package:shopping/user/features/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';

class RemoveSavedAccountUseCase {
  final AuthenticationRepositoryAbstraction authenticationRepositoryAbstraction;

  RemoveSavedAccountUseCase({
    required this.authenticationRepositoryAbstraction,
  });

  Future<Either<Failure, RemoveSavedAccountResultEntity>> call() {
    return authenticationRepositoryAbstraction.removeSavedAccount();
  }
}
