import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_status_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';

class GetSessionStatusUseCase {
  final SessionManagementRepositoryAbstraction
  sessionManagementRepositoryAbstraction;

  GetSessionStatusUseCase({
    required this.sessionManagementRepositoryAbstraction,
  });

  Future<Either<Failure, SessionStatusEntity>> call() {
    return sessionManagementRepositoryAbstraction.getSessionStatus();
  }
}
