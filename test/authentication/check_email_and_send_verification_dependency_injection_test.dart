import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/text_form_fields/conditional_email_form_field/controller/conditional_email_form_field_cubit.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/data/data.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/domain/domain.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/feature_dependency_injection.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/presentation.dart';

void main() {
  test(
    'registers feature dependencies and host-owned email field integration',
    () async {
      final serviceLocator = GetIt.asNewInstance();
      final repository = FakeEmailRepository();
      registerCheckEmailAndSendVerificationFeatureDependencies(
        serviceLocator: serviceLocator,
        repositoryAbstraction: repository,
      );
      serviceLocator.registerFactory<ConditionalEmailFormFieldCubit>(
        () => ConditionalEmailFormFieldCubit(
          checkEmailExistenceUseCase:
              serviceLocator<CheckEmailExistenceUseCase>(),
        ),
      );

      expect(
        serviceLocator
            .isRegistered<EmailCheckAndSendVerificationRepositoryAbstraction>(),
        isTrue,
      );
      expect(serviceLocator.isRegistered<CheckEmailExistenceUseCase>(), isTrue);
      expect(
        serviceLocator.isRegistered<SendEmailVerificationUseCase>(),
        isTrue,
      );
      expect(
        serviceLocator.isRegistered<SendResetPasswordEmailUseCase>(),
        isTrue,
      );
      expect(serviceLocator.isRegistered<CheckMailCubit>(), isTrue);
      expect(
        serviceLocator
            .isRegistered<EmailFormFieldWithVerificationButtonCubit>(),
        isTrue,
      );

      final checkMailCubit = serviceLocator<CheckMailCubit>();
      final emailButtonCubit =
          serviceLocator<EmailFormFieldWithVerificationButtonCubit>();
      addTearDown(checkMailCubit.close);
      addTearDown(emailButtonCubit.close);

      expect(
        emailButtonCubit.emailFormFieldCubit,
        isA<ConditionalEmailFormFieldCubit>(),
      );
      expect(
        serviceLocator<CheckEmailExistenceUseCase>().repoAbstraction,
        same(repository),
      );
    },
  );

  test(
    'uses a host-supplied remote source when no repository override is given',
    () async {
      final serviceLocator = GetIt.asNewInstance();
      final remoteDataSource = FakeEmailRemoteDataSource();
      registerCheckEmailAndSendVerificationFeatureDependencies(
        serviceLocator: serviceLocator,
        remoteDataSource: remoteDataSource,
      );

      final result = await serviceLocator<CheckEmailExistenceUseCase>().call(
        email: 'person@example.test',
        cancelToken: CancelToken(),
      );

      expect(
        result.getOrElse(() => throw StateError('expected result')),
        isFalse,
      );
      expect(
        remoteDataSource.checkEmailData?['structuredQuery'],
        isA<Map<String, dynamic>>(),
      );
    },
  );
}

class FakeEmailRepository
    implements EmailCheckAndSendVerificationRepositoryAbstraction {
  @override
  Future<Either<Failure, bool>> checkEmailExistence({
    required String email,
    required CancelToken cancelToken,
  }) async => const Right(false);

  @override
  Future<Either<Failure, String>> sendEmailVerification({
    required String email,
    required CancelToken cancelToken,
  }) async => const Right('123456');

  @override
  Future<Either<Failure, Unit>> sendResetPasswordEmail({
    required String email,
    required CancelToken cancelToken,
  }) async => const Right(unit);
}

class FakeEmailRemoteDataSource extends RemoteDataSourceAbstraction {
  Map<String, dynamic>? checkEmailData;

  @override
  Future<Either<Failure, Response>> checkEmailExistence({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    checkEmailData = data;
    return Right(
      Response(
        requestOptions: RequestOptions(path: '/test'),
        data: [],
      ),
    );
  }

  @override
  Future<Either<Failure, Response>> sendEmailVerification({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async => Right(Response(requestOptions: RequestOptions(path: '/test')));

  @override
  Future<Either<Failure, Response>> sendResetPasswordEmail({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async => Right(Response(requestOptions: RequestOptions(path: '/test')));
}
