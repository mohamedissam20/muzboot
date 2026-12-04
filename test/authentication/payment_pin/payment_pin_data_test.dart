import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/error_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/features/authentication/payment_pin/data/data.dart';
import 'package:shopping/user/features/authentication/payment_pin/domain/domain.dart';

import 'payment_pin_test_fakes.dart';

void main() {
  group('Payment PIN remote data source', () {
    late Dio dio;
    late RecordingPaymentPinHttpClientAdapter adapter;
    late RemoteDataSourceImplementation dataSource;

    setUp(() {
      adapter = RecordingPaymentPinHttpClientAdapter();
      dio = Dio()..httpClientAdapter = adapter;
      dataSource = RemoteDataSourceImplementation(
        dioHelper: DioHelper(dio: dio),
      );
    });

    tearDown(() => dio.close(force: true));

    test(
      'patches only the user PIN field through the shared Dio helper',
      () async {
        final String pin = createTestPaymentPin();
        final Map<String, dynamic> data = <String, dynamic>{
          'fields': <String, dynamic>{
            UserModel.pinEndPoint: <String, dynamic>{'stringValue': pin},
          },
        };
        final CancelToken cancelToken = CancelToken();

        final Either<Failure, Response> result = await dataSource.setPin(
          data: data,
          userId: 'fake-user-id',
          cancelToken: cancelToken,
        );

        expect(result.isRight(), isTrue);
        expect(adapter.requests, hasLength(1));
        expect(adapter.requests.single.method, 'PATCH');
        expect(adapter.requests.single.uri.host, 'firestore.googleapis.com');
        expect(
          adapter.requests.single.uri.path,
          '/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/fake-user-id',
        );
        expect(
          adapter.requests.single.queryParameters['updateMask.fieldPaths'],
          UserModel.pinEndPoint,
        );
        expect(adapter.requests.single.data, data);
        expect(adapter.requests.single.cancelToken, same(cancelToken));
      },
    );

    test(
      'maps a Firestore HTTP failure with the shared Dio failure mapper',
      () async {
        adapter.statusCode = 503;
        adapter.responseData = <String, Object?>{
          'error': <String, Object?>{'status': 'UNAVAILABLE'},
        };

        final Either<Failure, Response> result = await dataSource.setPin(
          data: <String, dynamic>{},
          userId: 'fake-user-id',
          cancelToken: CancelToken(),
        );

        expect(result.isLeft(), isTrue);
        expect(
          result.swap().getOrElse(() => throw StateError('Expected failure')),
          isA<ServiceUnavailableFailure>(),
        );
        expect(adapter.requests, hasLength(1));
      },
    );

    test('does not send a request with an already-cancelled token', () async {
      final CancelToken cancelToken = CancelToken()..cancel('cancelled');

      final Either<Failure, Response> result = await dataSource.setPin(
        data: <String, dynamic>{},
        userId: 'fake-user-id',
        cancelToken: cancelToken,
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        isA<CancelledRequestFailure>(),
      );
      expect(adapter.requests, isEmpty);
    });
  });

  group('Payment PIN repository', () {
    test(
      'encodes a six-digit PIN as a Firestore string and returns Unit',
      () async {
        final FakePaymentPinRemoteDataSource remoteDataSource =
            FakePaymentPinRemoteDataSource();
        final PaymentPinRepositoryImplementation repository =
            PaymentPinRepositoryImplementation(
              remoteDataSourceAbstraction: remoteDataSource,
            );
        final CancelToken cancelToken = CancelToken();
        final String pin = createTestPaymentPin();

        final Either<Failure, Unit> result = await repository.setPin(
          pin: pin,
          userId: 'fake-user-id',
          cancelToken: cancelToken,
        );

        expect(result, const Right(unit));
        expect(remoteDataSource.requests.single, <String, dynamic>{
          'fields': <String, dynamic>{
            UserModel.pinEndPoint: <String, dynamic>{'stringValue': pin},
          },
        });
        expect(remoteDataSource.userIds.single, 'fake-user-id');
        expect(remoteDataSource.cancelTokens.single, same(cancelToken));
      },
    );

    test('preserves the first remote Failure unchanged', () async {
      final UnknownFailure failure = const UnknownFailure(
        message: 'Fake provider failure',
      );
      final FakePaymentPinRemoteDataSource remoteDataSource =
          FakePaymentPinRemoteDataSource()..failure = failure;
      final PaymentPinRepositoryImplementation repository =
          PaymentPinRepositoryImplementation(
            remoteDataSourceAbstraction: remoteDataSource,
          );

      final Either<Failure, Unit> result = await repository.setPin(
        pin: createTestPaymentPin(),
        userId: 'fake-user-id',
        cancelToken: CancelToken(),
      );

      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        same(failure),
      );
    });
  });

  group('SetPinUseCase', () {
    test(
      'forwards a valid PIN and cancellation token to the repository',
      () async {
        final FakePaymentPinRepository repository = FakePaymentPinRepository();
        final SetPinUseCase useCase = SetPinUseCase(
          paymentPinRepositoryAbstraction: repository,
        );
        final CancelToken cancelToken = CancelToken();
        final String pin = createTestPaymentPin();

        final Either<Failure, Unit> result = await useCase.call(
          pin: pin,
          userId: 'fake-user-id',
          cancelToken: cancelToken,
        );

        expect(result, const Right(unit));
        expect(repository.pins, <String>[pin]);
        expect(repository.userIds, <String>['fake-user-id']);
        expect(repository.cancelTokens.single, same(cancelToken));
      },
    );

    test(
      'rejects invalid PINs and empty user IDs before provider access',
      () async {
        final FakePaymentPinRepository repository = FakePaymentPinRepository();
        final SetPinUseCase useCase = SetPinUseCase(
          paymentPinRepositoryAbstraction: repository,
        );
        final String validPin = createTestPaymentPin();
        final List<String> invalidPins = <String>[
          '',
          validPin.substring(1),
          '${validPin}0',
          '${validPin.substring(0, 5)}x',
        ];

        for (final String invalidPin in invalidPins) {
          final Either<Failure, Unit> result = await useCase.call(
            pin: invalidPin,
            userId: 'fake-user-id',
            cancelToken: CancelToken(),
          );

          expect(result.isLeft(), isTrue);
          expect(
            result.swap().getOrElse(
              () => throw StateError('Expected a validation failure'),
            ),
            isA<ArgumentErrorFailure>(),
          );
        }

        final Either<Failure, Unit> emptyUserResult = await useCase.call(
          pin: createTestPaymentPin(),
          userId: '  ',
          cancelToken: CancelToken(),
        );

        expect(emptyUserResult.isLeft(), isTrue);
        expect(
          emptyUserResult.swap().getOrElse(
            () => throw StateError('Expected a validation failure'),
          ),
          isA<ArgumentErrorFailure>(),
        );
        expect(repository.pins, isEmpty);
      },
    );
  });
}
