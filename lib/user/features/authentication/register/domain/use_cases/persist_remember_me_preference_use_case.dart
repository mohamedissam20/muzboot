import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/register_repository_abstraction.dart';

class PersistRememberMePreferenceUseCase {
  final RegisterRepositoryAbstraction repositoryAbstraction;

  PersistRememberMePreferenceUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, Unit>> call({
    required bool rememberMe,
    required String refreshToken,
  }) {
    return repositoryAbstraction.persistPreference(
      rememberMe: rememberMe,
      refreshToken: refreshToken,
    );
  }
}
