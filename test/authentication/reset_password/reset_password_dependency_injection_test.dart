import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/features/authentication/reset_password/data/data.dart';
import 'package:shopping/user/features/authentication/reset_password/domain/domain.dart';
import 'package:shopping/user/features/authentication/reset_password/feature_dependency_injection.dart';
import 'package:shopping/user/features/authentication/reset_password/presentation/controller/reset_password_cubit.dart';

import 'reset_password_test_fakes.dart';

void main() {
  test(
    'repository override takes precedence over a remote-source override',
    () async {
      final GetIt serviceLocator = GetIt.asNewInstance();
      final FakeResetPasswordRepository repository =
          FakeResetPasswordRepository();
      final FakeResetPasswordRemoteDataSource remoteDataSource =
          FakeResetPasswordRemoteDataSource();

      registerResetPasswordFeatureDependencies(
        serviceLocator: serviceLocator,
        repositoryAbstraction: repository,
        remoteDataSource: remoteDataSource,
      );

      expect(
        serviceLocator<ResetPasswordRepositoryAbstraction>(),
        same(repository),
      );
      expect(
        serviceLocator.isRegistered<RemoteDataSourceAbstraction>(),
        isFalse,
      );
      expect(
        serviceLocator<SendResetPasswordEmailUseCase>()
            .resetPasswordRepositoryAbstraction,
        same(repository),
      );

      final ResetPasswordCubit firstCubit =
          serviceLocator<ResetPasswordCubit>();
      final ResetPasswordCubit secondCubit =
          serviceLocator<ResetPasswordCubit>();
      expect(firstCubit, isNot(same(secondCubit)));

      await firstCubit.sendResetPasswordMessage(email: 'person@example.test');

      expect(repository.sentEmails, <String>['person@example.test']);
      expect(remoteDataSource.requests, isEmpty);

      await firstCubit.close();
      await secondCubit.close();
      await serviceLocator.reset();
    },
  );

  test('remote-source override works without registering DioHelper', () async {
    final GetIt serviceLocator = GetIt.asNewInstance();
    final FakeResetPasswordRemoteDataSource remoteDataSource =
        FakeResetPasswordRemoteDataSource();

    registerResetPasswordFeatureDependencies(
      serviceLocator: serviceLocator,
      remoteDataSource: remoteDataSource,
    );

    final ResetPasswordCubit cubit = serviceLocator<ResetPasswordCubit>();
    await cubit.sendResetPasswordMessage(email: 'person@example.test');

    expect(remoteDataSource.requests, <Map<String, dynamic>>[
      <String, dynamic>{
        'requestType': 'PASSWORD_RESET',
        'email': 'person@example.test',
      },
    ]);
    expect(cubit.state.emailSent, isTrue);

    await cubit.close();
    await serviceLocator.reset();
  });

  test(
    'default registration wires Dio, remote source, repository, and Cubit',
    () async {
      final RecordingResetPasswordHttpClientAdapter adapter =
          RecordingResetPasswordHttpClientAdapter();
      final Dio dio = Dio()..httpClientAdapter = adapter;
      final GetIt serviceLocator = GetIt.asNewInstance()
        ..registerSingleton<DioHelper>(DioHelper(dio: dio));
      addTearDown(() => dio.close(force: true));

      registerResetPasswordFeatureDependencies(serviceLocator: serviceLocator);

      expect(
        serviceLocator<RemoteDataSourceAbstraction>(),
        isA<RemoteDataSourceImplementation>(),
      );
      expect(
        serviceLocator<ResetPasswordRepositoryAbstraction>(),
        isA<ResetPasswordRepositoryImplementation>(),
      );

      final ResetPasswordCubit cubit = serviceLocator<ResetPasswordCubit>();
      await cubit.sendResetPasswordMessage(email: 'person@example.test');

      expect(cubit.state.emailSent, isTrue);
      expect(adapter.requests, hasLength(1));
      expect(adapter.requests.single.data, <String, dynamic>{
        'requestType': 'PASSWORD_RESET',
        'email': 'person@example.test',
      });

      await cubit.close();
      await serviceLocator.reset();
    },
  );
}
