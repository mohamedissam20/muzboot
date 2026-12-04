import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/invalid_session_cleanup_result_entity.dart';

class ClearInvalidSessionUseCase {
  final SessionManagementRepositoryAbstraction
  sessionManagementRepositoryAbstraction;

  ClearInvalidSessionUseCase({
    required this.sessionManagementRepositoryAbstraction,
  });

  Future<InvalidSessionCleanupResultEntity> call() {
    return sessionManagementRepositoryAbstraction.clearInvalidSession();
  }
}
