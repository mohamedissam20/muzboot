import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/register_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/cleanup_orphaned_auth_account_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/get_likes_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/get_user_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_with_email_and_password_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/persist_remember_me_preference_use_case.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/register_dependency_injection.dart';

void main() {
  test('registers each Register feature integration seam', () async {
    final GetIt serviceLocator = GetIt.asNewInstance();
    registerRegisterFeatureDependencies(serviceLocator: serviceLocator);

    expect(serviceLocator.isRegistered<RemoteDataSourceAbstraction>(), isTrue);
    expect(serviceLocator.isRegistered<LocalDataSourceAbstraction>(), isTrue);
    expect(
      serviceLocator.isRegistered<RegisterRepositoryAbstraction>(),
      isTrue,
    );
    expect(
      serviceLocator.isRegistered<LoginWithEmailAndPasswordUseCase>(),
      isTrue,
    );
    expect(
      serviceLocator.isRegistered<CleanupOrphanedAuthAccountUseCase>(),
      isTrue,
    );
    expect(
      serviceLocator.isRegistered<PersistRememberMePreferenceUseCase>(),
      isTrue,
    );
    expect(serviceLocator.isRegistered<GetUserUseCase>(), isFalse);
    expect(serviceLocator.isRegistered<GetLikesUseCase>(), isFalse);
    expect(serviceLocator.isRegistered<RegisterCubit>(), isTrue);
  });
}
