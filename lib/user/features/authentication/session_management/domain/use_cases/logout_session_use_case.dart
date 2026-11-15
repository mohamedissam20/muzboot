import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_logout_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';

class LogoutSessionUseCase {
  final SessionManagementRepositoryAbstraction
  sessionManagementRepositoryAbstraction;

  LogoutSessionUseCase({required this.sessionManagementRepositoryAbstraction});

  Future<Either<Failure, SessionLogoutResultEntity>> call() {
    return sessionManagementRepositoryAbstraction.logout();
  }
}
