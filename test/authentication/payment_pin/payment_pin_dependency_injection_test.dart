import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/features/authentication/payment_pin/data/data.dart';
import 'package:shopping/user/features/authentication/payment_pin/domain/domain.dart';
import 'package:shopping/user/features/authentication/payment_pin/feature_dependency_injection.dart';
import 'package:shopping/user/features/authentication/payment_pin/presentation/controller/payment_pin_cubit.dart';
import 'package:shopping/user/features/authentication/payment_pin/presentation/controller/payment_pin_states.dart';

import 'payment_pin_test_fakes.dart';

void main() {
  test(
    'repository override takes precedence over remote-source override',
    () async {
      final GetIt serviceLocator = GetIt.asNewInstance();
      final FakePaymentPinRepository repository = FakePaymentPinRepository();
      final FakePaymentPinRemoteDataSource remoteDataSource =
          FakePaymentPinRemoteDataSource();

      registerPaymentPinFeatureDependencies(
        serviceLocator: serviceLocator,
        repositoryAbstraction: repository,
        remoteDataSource: remoteDataSource,
      );

      expect(
        serviceLocator<PaymentPinRepositoryAbstraction>(),
        same(repository),
      );
      expect(
        serviceLocator.isRegistered<RemoteDataSourceAbstraction>(),
        isFalse,
      );
      expect(
        serviceLocator<SetPinUseCase>().paymentPinRepositoryAbstraction,
        same(repository),
      );

      final PaymentPinCubit firstCubit = serviceLocator<PaymentPinCubit>();
      final PaymentPinCubit secondCubit = serviceLocator<PaymentPinCubit>();
      await firstCubit.createUserPinCaller(
        pin: createTestPaymentPin(),
        userData: createPaymentPinUserData(),
      );

      expect(repository.pins, <String>[createTestPaymentPin()]);
      expect(remoteDataSource.requests, isEmpty);

      await firstCubit.close();
      await secondCubit.close();
      await serviceLocator.reset();
    },
  );

  test('remote-source override works without registering DioHelper', () async {
    final GetIt serviceLocator = GetIt.asNewInstance();
    final FakePaymentPinRemoteDataSource remoteDataSource =
        FakePaymentPinRemoteDataSource();

    registerPaymentPinFeatureDependencies(
      serviceLocator: serviceLocator,
      remoteDataSource: remoteDataSource,
    );

    final PaymentPinCubit cubit = serviceLocator<PaymentPinCubit>();
    await cubit.createUserPinCaller(
      pin: createTestPaymentPin(),
      userData: createPaymentPinUserData(),
    );

    expect(remoteDataSource.requests, hasLength(1));
    expect(cubit.state, isA<PaymentPinSuccessfulState>());

    await cubit.close();
    await serviceLocator.reset();
  });

  test(
    'default registration wires the Dio path and creates fresh Cubits',
    () async {
      final RecordingPaymentPinHttpClientAdapter adapter =
          RecordingPaymentPinHttpClientAdapter();
      final Dio dio = Dio()..httpClientAdapter = adapter;
      final GetIt serviceLocator = GetIt.asNewInstance()
        ..registerSingleton<DioHelper>(DioHelper(dio: dio));
      addTearDown(() => dio.close(force: true));

      registerPaymentPinFeatureDependencies(serviceLocator: serviceLocator);

      expect(
        serviceLocator<RemoteDataSourceAbstraction>(),
        isA<RemoteDataSourceImplementation>(),
      );
      expect(
        serviceLocator<PaymentPinRepositoryAbstraction>(),
        isA<PaymentPinRepositoryImplementation>(),
      );

      final PaymentPinCubit firstCubit = serviceLocator<PaymentPinCubit>();
      final PaymentPinCubit secondCubit = serviceLocator<PaymentPinCubit>();
      await firstCubit.createUserPinCaller(
        pin: createTestPaymentPin(),
        userData: createPaymentPinUserData(),
      );

      expect(adapter.requests, hasLength(1));
      expect(adapter.requests.single.method, 'PATCH');
      expect(firstCubit.state, isA<PaymentPinSuccessfulState>());
      expect(firstCubit, isNot(same(secondCubit)));

      await firstCubit.close();
      await secondCubit.close();
      await serviceLocator.reset();
    },
  );
}
