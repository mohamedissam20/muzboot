import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/repository_abstraction/phone_check_and_send_verification_repository_abstraction.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/use_cases/check_phone_existence_use_case.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/feature_dependency_injection.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/check_phone/controller/check_phone_cubit.dart';

void main() {
  test(
    'feature DI resolves phone verification against the injected fake',
    () async {
      final locator = GetIt.asNewInstance();
      final repository = _FakePhoneRepository();
      registerCheckPhoneAndSendVerificationFeatureDependencies(
        serviceLocator: locator,
        repositoryAbstraction: repository,
      );
      final cubit = locator<CheckPhoneCubit>();
      addTearDown(() async {
        await cubit.close();
        await locator.reset();
      });

      expect(
        locator<CheckPhoneExistenceUseCase>().repoAbstraction,
        same(repository),
      );
      expect(cubit.state, isNotNull);
    },
  );
}

class _FakePhoneRepository
    implements PhoneCheckAndSendVerificationRepositoryAbstraction {
  @override
  Future<Either<Failure, bool>> checkPhoneExistence({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async => const Right(true);

  @override
  Future<Either<Failure, String>> sendPhoneVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async => const Right('');
}
