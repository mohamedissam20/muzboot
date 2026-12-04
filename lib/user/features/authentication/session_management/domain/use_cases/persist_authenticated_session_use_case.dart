import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';

class PersistAuthenticatedSessionUseCase {
  final SessionManagementRepositoryAbstraction
  sessionManagementRepositoryAbstraction;

  PersistAuthenticatedSessionUseCase({
    required this.sessionManagementRepositoryAbstraction,
  });

  Future<Either<Failure, Unit>> call({
    required bool rememberMe,
    required String refreshToken,
    required String accessToken,
  }) {
    return sessionManagementRepositoryAbstraction.persistSession(
      rememberMe: rememberMe,
      refreshToken: refreshToken,
      accessToken: accessToken,
    );
  }
}
