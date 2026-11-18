import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/features/authentication/payment_pin/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/payment_pin/domain/repository_abstraction/payment_pin_repository_abstraction.dart';

class FakePaymentPinRemoteDataSource implements RemoteDataSourceAbstraction {
  final List<Map<String, dynamic>> requests = <Map<String, dynamic>>[];
  final List<String> userIds = <String>[];
  final List<CancelToken> cancelTokens = <CancelToken>[];
  Failure? failure;

  @override
  Future<Either<Failure, Response>> setPin({
    required Map<String, dynamic> data,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    requests.add(data);
    userIds.add(userId);
    cancelTokens.add(cancelToken);

    final Failure? currentFailure = failure;
    if (currentFailure != null) return Left(currentFailure);

    return Right(
      Response(
        requestOptions: RequestOptions(path: '/payment-pin'),
        data: <String, dynamic>{'name': 'fake-user-document'},
      ),
    );
  }
}

class FakePaymentPinRepository implements PaymentPinRepositoryAbstraction {
  final List<String> pins = <String>[];
  final List<String> userIds = <String>[];
  final List<CancelToken> cancelTokens = <CancelToken>[];
  final List<Either<Failure, Unit>> results = <Either<Failure, Unit>>[];
  Completer<Either<Failure, Unit>>? pendingResult;

  @override
  Future<Either<Failure, Unit>> setPin({
    required String pin,
    required String userId,
    required CancelToken cancelToken,
  }) {
    pins.add(pin);
    userIds.add(userId);
    cancelTokens.add(cancelToken);

    final Completer<Either<Failure, Unit>>? currentPendingResult =
        pendingResult;
    if (currentPendingResult != null) return currentPendingResult.future;

    final Either<Failure, Unit> result = results.isEmpty
        ? const Right(unit)
        : results.removeAt(0);
    return Future<Either<Failure, Unit>>.value(result);
  }
}

class RecordingPaymentPinHttpClientAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  int statusCode = 200;
  Object? responseData = <String, Object?>{
    'name': 'fake-project/databases/(default)/documents/users/fake-user',
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(responseData),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

UserDataEntity createPaymentPinUserData({String? userId = 'fake-user-id'}) {
  return UserDataEntity(
    userEntity: UserEntity(
      firstname: 'Test',
      lastname: 'User',
      phone: '5550000000',
      email: 'person@example.test',
      lat: null,
      lng: null,
      id: userId,
      writtenLocation: 'Test location',
      image: null,
      pin: null,
      countryKey: '+1',
      countryCode: 'US',
    ),
    likes: <ProductAddressHeadersEntity>[],
  );
}

String createTestPaymentPin() {
  return List<String>.generate(
    6,
    (int index) => ((index + 1) % 10).toString(),
  ).join();
}
