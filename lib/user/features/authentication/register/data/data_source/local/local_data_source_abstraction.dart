import 'package:shopping/user/features/authentication/register/domain/entities/remember_me_persistence_entity.dart';

abstract class LocalDataSourceAbstraction {
  Future<RememberMePersistenceEntity> persistPreference({
    required bool rememberMe,
    required String refreshToken,
  });
}
