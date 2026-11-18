import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/data/data_source/remote/remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/reset_password/data/data_source/remote/remote_data_source_implementation.dart'
    as reset_password;

void main() {
  late Dio dio;
  late RecordingAdapterFake adapter;
  late DioHelper dioHelper;
  late RemoteDataSourceImplementation dataSource;

  setUp(() {
    adapter = RecordingAdapterFake();
    dio = Dio()..httpClientAdapter = adapter;
    dioHelper = DioHelper(dio: dio);
    dataSource = RemoteDataSourceImplementation(dioHelper: dioHelper);
  });

  tearDown(() => dio.close(force: true));

  test(
    'email existence posts the query to Firestore without auth headers',
    () async {
      final data = {
        'structuredQuery': {
          'from': [
            {'collectionId': ServerEndPoints.usersCollection},
          ],
        },
      };

      final result = await dataSource.checkEmailExistence(
        data: data,
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(adapter.requests.single.method, 'POST');
      expect(
        adapter.requests.single.uri.path,
        contains(
          '/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery',
        ),
      );
      expect(adapter.requests.single.data, data);
      expect(adapter.requests.single.headers['Authorization'], isNull);
    },
  );

  test('verification email posts the prepared template to EmailJS', () async {
    final data = {
      'service_id': 'service-test',
      'template_id': 'template-test',
      'user_id': 'public-key',
      'template_params': {
        'to_email': 'person@example.test',
        'message': '123456',
      },
    };

    final result = await dataSource.sendEmailVerification(
      data: data,
      cancelToken: CancelToken(),
    );

    expect(result.isRight(), isTrue);
    expect(adapter.requests.single.uri.host, 'api.emailjs.com');
    expect(adapter.requests.single.uri.path, '/api/v1.0/email/send');
    expect(adapter.requests.single.data, data);
    expect(adapter.requests.single.headers['Authorization'], isNull);
  });

  test(
    'password reset sends the configured Firebase key and request body',
    () async {
      final reset_password.RemoteDataSourceImplementation
      resetPasswordDataSource = reset_password.RemoteDataSourceImplementation(
        dioHelper: dioHelper,
      );
      final data = {
        'requestType': 'PASSWORD_RESET',
        'email': 'person@example.test',
      };

      final result = await resetPasswordDataSource.sendResetPasswordEmail(
        data: data,
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(adapter.requests.single.uri.path, '/v1/accounts:sendOobCode');
      expect(
        adapter.requests.single.uri.queryParameters.containsKey('key'),
        isTrue,
      );
      expect(
        adapter.requests.single.uri.queryParameters['key']?.isNotEmpty,
        isTrue,
      );
      expect(adapter.requests.single.data, data);
      expect(adapter.requests.single.headers['Authorization'], isNull);
    },
  );

  test('all provider HTTP failures use the shared failure mapping', () async {
    adapter.statusCode = 503;
    adapter.responseData = {'error': 'provider unavailable'};
    final CancelToken cancelToken = CancelToken();
    final Map<String, dynamic> data = {'email': 'person@example.test'};

    final Either<Failure, Response> existenceResult = await dataSource
        .checkEmailExistence(data: data, cancelToken: cancelToken);

    expect(existenceResult.isLeft(), isTrue);
    expect(
      existenceResult.swap().getOrElse(
        () => throw StateError('expected failure'),
      ),
      isA<ServiceUnavailableFailure>(),
    );

    final Either<Failure, Response> verificationResult = await dataSource
        .sendEmailVerification(data: data, cancelToken: cancelToken);

    expect(verificationResult.isLeft(), isTrue);
    expect(
      verificationResult.swap().getOrElse(
        () => throw StateError('expected failure'),
      ),
      isA<ServiceUnavailableFailure>(),
    );
    expect(adapter.requests, hasLength(2));
  });

  test('a cancelled email request never reaches the adapter', () async {
    final cancelToken = CancelToken()..cancel('cancelled in the test');

    final result = await dataSource.sendEmailVerification(
      data: {'email': 'person@example.test'},
      cancelToken: cancelToken,
    );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('expected failure')),
      isA<CancelledRequestFailure>(),
    );
    expect(adapter.requests, isEmpty);
  });
}

class RecordingAdapterFake implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  int statusCode = 200;
  Object? responseData = {'ok': true};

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
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
