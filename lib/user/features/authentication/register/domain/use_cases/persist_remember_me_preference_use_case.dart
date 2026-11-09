import 'package:shopping/user/features/authentication/register/domain/entities/remember_me_persistence_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/remember_me_repository_abstraction.dart';

class PersistRememberMePreferenceUseCase {
  final RememberMeRepositoryAbstraction repositoryAbstraction;

  PersistRememberMePreferenceUseCase({required this.repositoryAbstraction});

  Future<RememberMePersistenceEntity> call({
    required bool rememberMe,
    required String refreshToken,
  }) {
    return repositoryAbstraction.persistPreference(
      rememberMe: rememberMe,
      refreshToken: refreshToken,
    );
  }
}
