import 'package:shopping/user/features/authentication/register/data/data_source/remember_me_local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/remember_me_persistence_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/remember_me_repository_abstraction.dart';

class RememberMeRepositoryImplementation
    implements RememberMeRepositoryAbstraction {
  final RememberMeLocalDataSourceAbstraction localDataSourceAbstraction;

  RememberMeRepositoryImplementation({
    required this.localDataSourceAbstraction,
  });

  @override
  Future<RememberMePersistenceEntity> persistPreference({
    required bool rememberMe,
    required String refreshToken,
  }) {
    return localDataSourceAbstraction.persistPreference(
      rememberMe: rememberMe,
      refreshToken: refreshToken,
    );
  }
}
