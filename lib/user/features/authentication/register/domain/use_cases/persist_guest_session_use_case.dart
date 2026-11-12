import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/register_repository_abstraction.dart';

class PersistGuestSessionUseCase {
  final RegisterRepositoryAbstraction repositoryAbstraction;

  PersistGuestSessionUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, Unit>> call() {
    return repositoryAbstraction.persistGuestSession();
  }
}
