import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/session/domain/repository_abstraction/session_repository_abstraction.dart';

class PersistRememberMePreferenceUseCase {
  final SessionRepositoryAbstraction repositoryAbstraction;

  PersistRememberMePreferenceUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, Unit>> call({
    required bool rememberMe,
    required String refreshToken,
    String? accessToken,
  }) {
    return repositoryAbstraction.persistPreference(
      rememberMe: rememberMe,
      refreshToken: refreshToken,
      accessToken: accessToken,
    );
  }
}
