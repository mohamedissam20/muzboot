import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/data/data_source/email_check_and_send_verification_remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/create_account/data/data_source/create_account_remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/login_with_email_and_password_remote_data_source_implementation.dart';

void main() {
  late Dio dio;
  late _RecordingAdapter adapter;
  late DioHelper dioHelper;

  setUp(() {
    adapter = _RecordingAdapter();
    dio = Dio()..httpClientAdapter = adapter;
    dioHelper = DioHelper(dio: dio);
  });

  tearDown(() => dio.close(force: true));

  test('sign in posts credentials to Firebase Authentication', () async {
    final dataSource = LoginWithEmailAndPasswordRemoteDataSourceImplementation(
      dioHelper: dioHelper,
    );

    final result = await dataSource.loginWithEmailAndPassword(
      data: {
        'email': 'person@example.test',
        'password': 'local-test-password',
        'returnSecureToken': true,
      },
      cancelToken: CancelToken(),
    );

    expect(result.isRight(), isTrue);
    expect(adapter.requests, hasLength(1));
    expect(
      adapter.requests.single.uri.path,
      contains('accounts:signInWithPassword'),
    );
    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.data, {
      'email': 'person@example.test',
      'password': 'local-test-password',
      'returnSecureToken': true,
    });
    expect(adapter.requests.single.headers['Authorization'], isNull);
    expect(adapter.requests.single.uri.queryParameters, contains('key'));
  });

  test('sign up posts credentials to the account creation endpoint', () async {
    final dataSource = CreateAccountRemoteDataSourceImplementation(
      dioHelper: dioHelper,
      sharedRepo: SharedRepositoryImplementationMethods(
        firebaseSharedHelper: FirebaseSharedHelper(dioHelper: dioHelper),
      ),
    );

    final result = await dataSource.createAccount(
      data: {
        'email': 'new@example.test',
        'password': 'local-test-password',
        'returnSecureToken': true,
      },
      image: null,
      cancelToken: CancelToken(),
    );

    expect(result.isRight(), isTrue);
    expect(adapter.requests.single.uri.path, contains('accounts:signUp'));
    expect(adapter.requests.single.data, {
      'email': 'new@example.test',
      'password': 'local-test-password',
      'returnSecureToken': true,
    });
  });

  test('bad credentials are returned as a typed auth failure', () async {
    adapter.statusForRequest = 400;
    adapter.responseForRequest = {
      'error': {'code': 400, 'message': 'INVALID_LOGIN_CREDENTIALS'},
    };
    final dataSource = LoginWithEmailAndPasswordRemoteDataSourceImplementation(
      dioHelper: dioHelper,
    );

    final result = await dataSource.loginWithEmailAndPassword(
      data: {
        'email': 'person@example.test',
        'password': 'wrong-password',
        'returnSecureToken': true,
      },
      cancelToken: CancelToken(),
    );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('expected failure')),
      isA<InvalidCredentialFailure>(),
    );
  });

  test(
    'image cleanup lists the user image folder through Storage API',
    () async {
      adapter.responseForRequest = [
        {'name': 'avatar.png', 'id': 'image-1'},
      ];
      final dataSource =
          LoginWithEmailAndPasswordRemoteDataSourceImplementation(
            dioHelper: dioHelper,
          );

      final result = await dataSource.listImageFolderContents(
        folderPath: 'users_images/user-1/profile_picture',
        limit: 100,
        offset: 0,
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(
        adapter.requests.single.uri.path,
        contains('/storage/v1/object/list/'),
      );
      expect(adapter.requests.single.method, 'POST');
      expect(adapter.requests.single.data, {
        'prefix': 'users_images/user-1/profile_picture',
        'limit': 100,
        'offset': 0,
      });
      expect(adapter.requests.single.headers['Authorization'], isNotNull);
    },
  );

  test('image cleanup deletes an exact object path', () async {
    final dataSource = LoginWithEmailAndPasswordRemoteDataSourceImplementation(
      dioHelper: dioHelper,
    );

    final result = await dataSource.deleteImage(
      fullPath: 'users_images/user-1/profile_picture/avatar.png',
      cancelToken: CancelToken(),
    );

    expect(result.isRight(), isTrue);
    expect(adapter.requests.single.method, 'DELETE');
    expect(
      adapter.requests.single.uri.path,
      endsWith('/users_images/user-1/profile_picture/avatar.png'),
    );
    expect(adapter.requests.single.headers['Authorization'], isNotNull);
  });

  test(
    'Storage listing server failures are returned to the cleanup flow',
    () async {
      adapter.statusForRequest = 503;
      adapter.responseForRequest = {
        'statusCode': '503',
        'error': 'storage unavailable',
      };
      final dataSource =
          LoginWithEmailAndPasswordRemoteDataSourceImplementation(
            dioHelper: dioHelper,
          );

      final result = await dataSource.listImageFolderContents(
        folderPath: 'users_images/user-1/profile_picture',
        limit: 100,
        offset: 0,
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
    },
  );

  test('password reset sends only the email and reset request type', () async {
    final dataSource =
        EmailCheckAndSendVerificationRemoteDataSourceImplementation(
          dioHelper: dioHelper,
        );

    final result = await dataSource.sendResetPasswordEmail(
      data: {'requestType': 'PASSWORD_RESET', 'email': 'person@example.test'},
      cancelToken: CancelToken(),
    );

    expect(result.isRight(), isTrue);
    expect(adapter.requests.single.uri.path, contains('accounts:sendOobCode'));
    expect(adapter.requests.single.data, {
      'requestType': 'PASSWORD_RESET',
      'email': 'person@example.test',
    });
  });
}

class _RecordingAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  int statusForRequest = 200;
  Object? responseForRequest = {
    'idToken': 'id-token',
    'refreshToken': 'refresh-token',
    'localId': 'user-1',
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(responseForRequest),
      statusForRequest,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
