import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/remove_saved_account_result_entity.dart';

class RemoveSavedAccountUseCase {
  final SessionManagementRepositoryAbstraction
  sessionManagementRepositoryAbstraction;

  RemoveSavedAccountUseCase({
    required this.sessionManagementRepositoryAbstraction,
  });

  Future<RemoveSavedAccountResultEntity> call() {
    return sessionManagementRepositoryAbstraction.removeSavedAccount();
  }
}
