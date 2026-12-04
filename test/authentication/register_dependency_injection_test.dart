import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/register_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_use_case.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/register_dependency_injection.dart';

void main() {
  test('registers each Register feature integration seam', () async {
    final GetIt serviceLocator = GetIt.asNewInstance();
    registerRegisterFeatureDependencies(serviceLocator: serviceLocator);

    expect(serviceLocator.isRegistered<RemoteDataSourceAbstraction>(), isTrue);
    expect(
      serviceLocator.isRegistered<RegisterRepositoryAbstraction>(),
      isTrue,
    );
    expect(serviceLocator.isRegistered<LoginUseCase>(), isTrue);
    expect(serviceLocator.isRegistered<RegisterCubit>(), isTrue);
  });
}
