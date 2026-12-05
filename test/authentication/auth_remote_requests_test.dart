import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/failures/timeout_failures/timeout_failures.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/features/user_data/data/data_source/get_user_data_remote_data_source_implementation.dart'
    as user_data;
import 'package:shopping/user/features/authentication/check_email_and_send_verification/data/data_source/remote/remote_data_source_implementation.dart'
    as email_verification;
import 'package:shopping/user/features/authentication/reset_password/data/data_source/remote/remote_data_source_implementation.dart'
    as reset_password;
import 'package:shopping/user/features/authentication/create_account/data/data_source/remote/remote_data_source_implementation.dart'
    as create_account;
import 'package:shopping/user/features/authentication/register/data/data_source/remote/remote_data_source_implementation.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/data/data_source/remote/remote_data_source_implementation.dart'
    as phone_check;

void main() {
  late Dio dio;
  late RecordingAdapterFake adapter;
  late DioHelper dioHelper;

  setUp(() {
    adapter = RecordingAdapterFake();
    dio = Dio()..httpClientAdapter = adapter;
    dioHelper = DioHelper(dio: dio);
  });

  tearDown(() => dio.close(force: true));

  test('sign in posts credentials to Firebase Authentication', () async {
    final dataSource = RemoteDataSourceImplementation(dioHelper: dioHelper);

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
    final dataSource = create_account.RemoteDataSourceImplementation(
      dioHelper: dioHelper,
      sharedRepository: SharedRepositoryImplementationMethods(
        firebaseSharedHelper: FirebaseSharedHelper(dioHelper: dioHelper),
      ),
    );

    final result = await dataSource.createAccount(
      data: {
        'email': 'new@example.test',
        'password': 'local-test-password',
        'returnSecureToken': true,
      },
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

  test(
    'account creation writes its Firestore profile under the Auth uid',
    () async {
      final create_account.RemoteDataSourceImplementation dataSource =
          create_account.RemoteDataSourceImplementation(
            dioHelper: dioHelper,
            sharedRepository: SharedRepositoryImplementationMethods(
              firebaseSharedHelper: FirebaseSharedHelper(dioHelper: dioHelper),
            ),
          );

      final result = await dataSource.createDocumentUser(
        accessToken: 'firebase-id-token',
        userId: 'created-user-id',
        data: {
          'fields': {
            'user_id': {'stringValue': 'created-user-id'},
          },
        },
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(adapter.requests.single.method, 'POST');
      expect(
        adapter.requests.single.uri.path,
        endsWith('/documents/${ServerEndPoints.usersCollection}'),
      );
      expect(
        adapter.requests.single.uri.queryParameters['documentId'],
        'created-user-id',
      );
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer firebase-id-token',
      );
      expect(adapter.requests.single.data, {
        'fields': {
          'user_id': {'stringValue': 'created-user-id'},
        },
      });
    },
  );

  test('account compensation deletes the matching Firestore profile', () async {
    final create_account.RemoteDataSourceImplementation dataSource =
        create_account.RemoteDataSourceImplementation(
          dioHelper: dioHelper,
          sharedRepository: SharedRepositoryImplementationMethods(
            firebaseSharedHelper: FirebaseSharedHelper(dioHelper: dioHelper),
          ),
        );

    final result = await dataSource.deleteDocumentUser(
      accessToken: 'firebase-id-token',
      userId: 'created-user-id',
      cancelToken: CancelToken(),
    );

    expect(result.isRight(), isTrue);
    expect(adapter.requests.single.method, 'DELETE');
    expect(
      adapter.requests.single.uri.path,
      endsWith('/documents/${ServerEndPoints.usersCollection}/created-user-id'),
    );
    expect(
      adapter.requests.single.headers['Authorization'],
      'Bearer firebase-id-token',
    );
  });

  test('cancelled account creation never reaches Firebase', () async {
    final create_account.RemoteDataSourceImplementation dataSource =
        create_account.RemoteDataSourceImplementation(
          dioHelper: dioHelper,
          sharedRepository: SharedRepositoryImplementationMethods(
            firebaseSharedHelper: FirebaseSharedHelper(dioHelper: dioHelper),
          ),
        );
    final CancelToken cancelToken = CancelToken()..cancel('cancelled by test');

    final result = await dataSource.createAccount(
      data: {
        'email': 'new@example.test',
        'password': 'local-test-password',
        'returnSecureToken': true,
      },
      cancelToken: cancelToken,
    );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('expected failure')),
      isA<CancelledRequestFailure>(),
    );
    expect(adapter.requests, isEmpty);
  });

  test(
    'account rollback posts its Firebase ID token to the delete endpoint',
    () async {
      final dataSource = create_account.RemoteDataSourceImplementation(
        dioHelper: dioHelper,
        sharedRepository: SharedRepositoryImplementationMethods(
          firebaseSharedHelper: FirebaseSharedHelper(dioHelper: dioHelper),
        ),
      );

      final result = await dataSource.deleteAuthAccount(
        accessToken: 'firebase-id-token',
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(adapter.requests.single.uri.path, contains('accounts:delete'));
      expect(adapter.requests.single.data, {'idToken': 'firebase-id-token'});
      expect(adapter.requests.single.headers['Authorization'], isNull);
    },
  );

  test('bad credentials are returned as a typed auth failure', () async {
    adapter.statusForRequest = 400;
    adapter.responseForRequest = {
      'error': {'code': 400, 'message': 'INVALID_LOGIN_CREDENTIALS'},
    };
    final dataSource = RemoteDataSourceImplementation(dioHelper: dioHelper);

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
    'Firebase signup service errors remain typed network failures',
    () async {
      adapter.statusForRequest = 503;
      adapter.responseForRequest = {
        'error': {'code': 503, 'message': 'SERVICE_UNAVAILABLE'},
      };
      final create_account.RemoteDataSourceImplementation dataSource =
          create_account.RemoteDataSourceImplementation(
            dioHelper: dioHelper,
            sharedRepository: SharedRepositoryImplementationMethods(
              firebaseSharedHelper: FirebaseSharedHelper(dioHelper: dioHelper),
            ),
          );

      final result = await dataSource.createAccount(
        data: {
          'email': 'new@example.test',
          'password': 'local-test-password',
          'returnSecureToken': true,
        },
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        isA<ServiceUnavailableFailure>(),
      );
    },
  );

  test('connection timeouts are returned as a typed network failure', () async {
    adapter.exceptionForRequest = DioException(
      requestOptions: RequestOptions(path: '/sign-in'),
      type: DioExceptionType.connectionTimeout,
    );
    final dataSource = RemoteDataSourceImplementation(dioHelper: dioHelper);

    final result = await dataSource.loginWithEmailAndPassword(
      data: {
        'email': 'person@example.test',
        'password': 'local-test-password',
        'returnSecureToken': true,
      },
      cancelToken: CancelToken(),
    );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('expected failure')),
      isA<ConnectionTimeoutFailure>(),
    );
  });

  test('cancelled requests never reach the network adapter', () async {
    final cancelToken = CancelToken()..cancel('cancelled by test');
    final dataSource = RemoteDataSourceImplementation(dioHelper: dioHelper);

    final result = await dataSource.loginWithEmailAndPassword(
      data: {
        'email': 'person@example.test',
        'password': 'local-test-password',
        'returnSecureToken': true,
      },
      cancelToken: cancelToken,
    );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('expected failure')),
      isA<CancelledRequestFailure>(),
    );
    expect(adapter.requests, isEmpty);
  });

  test(
    'image cleanup lists the user image folder through Storage API',
    () async {
      adapter.responseForRequest = [
        {'name': 'avatar.png', 'id': 'image-1'},
      ];
      final user_data.GetUserDataRemoteDataSourceImplementation dataSource =
          user_data.GetUserDataRemoteDataSourceImplementation(
            dioHelper: dioHelper,
            supabasePublishableKey: 'test-publishable-key',
          );

      final result = await dataSource.listImageFolderContents(
        folderPath: 'users_images/user-1/profile_picture',
        limit: 100,
        offset: 0,
        accessToken: 'firebase-id-token',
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
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer firebase-id-token',
      );
      expect(adapter.requests.single.headers['apikey'], 'test-publishable-key');
    },
  );

  test('image cleanup deletes an exact object path', () async {
    final user_data.GetUserDataRemoteDataSourceImplementation dataSource =
        user_data.GetUserDataRemoteDataSourceImplementation(
          dioHelper: dioHelper,
          supabasePublishableKey: 'test-publishable-key',
        );

    final result = await dataSource.deleteImage(
      fullPath: 'users_images/user-1/profile_picture/avatar.png',
      accessToken: 'firebase-id-token',
      cancelToken: CancelToken(),
    );

    expect(result.isRight(), isTrue);
    expect(adapter.requests.single.method, 'DELETE');
    expect(
      adapter.requests.single.uri.path,
      endsWith('/users_images/user-1/profile_picture/avatar.png'),
    );
    expect(
      adapter.requests.single.headers['Authorization'],
      'Bearer firebase-id-token',
    );
    expect(adapter.requests.single.headers['apikey'], 'test-publishable-key');
  });

  test(
    'image cleanup safely encodes reserved characters in object names',
    () async {
      final user_data.GetUserDataRemoteDataSourceImplementation dataSource =
          user_data.GetUserDataRemoteDataSourceImplementation(
            dioHelper: dioHelper,
            supabasePublishableKey: 'test-publishable-key',
          );

      final result = await dataSource.deleteImage(
        fullPath: 'users_images/user-1/profile_picture/avatar #1?.png',
        accessToken: 'firebase-id-token',
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(adapter.requests.single.uri.query, isEmpty);
      expect(
        adapter.requests.single.uri.toString(),
        contains('avatar%20%231%3F.png'),
      );
    },
  );

  test(
    'account rollback removes a Storage object with authenticated access',
    () async {
      final helper = FirebaseSharedHelper(
        dioHelper: dioHelper,
        supabasePublishableKey: 'test-publishable-key',
      );

      final result = await helper.deleteImage(
        fullPath: 'users_images/user-1/profile_picture/avatar.png',
        accessToken: 'firebase-id-token',
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(adapter.requests.single.method, 'DELETE');
      expect(adapter.requests.single.headers['apikey'], 'test-publishable-key');
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer firebase-id-token',
      );
    },
  );

  test(
    'storage cleanup fails closed when the public key is not configured',
    () async {
      final user_data.GetUserDataRemoteDataSourceImplementation dataSource =
          user_data.GetUserDataRemoteDataSourceImplementation(
            dioHelper: dioHelper,
          );

      final result = await dataSource.listImageFolderContents(
        folderPath: 'users_images/user-1/profile_picture',
        limit: 100,
        offset: 0,
        accessToken: 'firebase-id-token',
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
      expect(adapter.requests, isEmpty);
    },
  );

  test(
    'avatar upload sends a public key and does not rely on a service key',
    () async {
      final sharedHelper = FirebaseSharedHelper(
        dioHelper: dioHelper,
        supabasePublishableKey: 'test-publishable-key',
      );

      final result = await sharedHelper.uploadImage(
        fullPath: 'users_images/user-1/profile_picture/avatar.png',
        image: File('avatar.png'),
        cancelToken: CancelToken(),
        data: Uint8List.fromList([1, 2, 3]),
        accessToken: 'firebase-id-token',
      );

      expect(result.isRight(), isTrue);
      expect(adapter.requests.single.method, 'POST');
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer firebase-id-token',
      );
      expect(adapter.requests.single.headers['apikey'], 'test-publishable-key');
    },
  );

  test('avatar upload fails locally when the public key is missing', () async {
    final result = await FirebaseSharedHelper(dioHelper: dioHelper).uploadImage(
      fullPath: 'users_images/user-1/profile_picture/avatar.png',
      image: File('avatar.png'),
      cancelToken: CancelToken(),
      data: Uint8List.fromList([1, 2, 3]),
      accessToken: 'firebase-id-token',
    );

    expect(result.isLeft(), isTrue);
    expect(adapter.requests, isEmpty);
  });

  test(
    'Storage listing server failures are returned to the cleanup flow',
    () async {
      adapter.statusForRequest = 503;
      adapter.responseForRequest = {
        'statusCode': '503',
        'error': 'storage unavailable',
      };
      final user_data.GetUserDataRemoteDataSourceImplementation dataSource =
          user_data.GetUserDataRemoteDataSourceImplementation(
            dioHelper: dioHelper,
            supabasePublishableKey: 'test-publishable-key',
          );

      final result = await dataSource.listImageFolderContents(
        folderPath: 'users_images/user-1/profile_picture',
        limit: 100,
        offset: 0,
        accessToken: 'firebase-id-token',
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        isA<ServiceUnavailableFailure>(),
      );
    },
  );

  test('Storage RLS denials remain a typed authorization failure', () async {
    adapter.statusForRequest = 403;
    adapter.responseForRequest = {
      'statusCode': '403',
      'error': 'Unauthorized',
      'message': 'new row violates row-level security policy',
    };
    final user_data.GetUserDataRemoteDataSourceImplementation dataSource =
        user_data.GetUserDataRemoteDataSourceImplementation(
          dioHelper: dioHelper,
          supabasePublishableKey: 'test-publishable-key',
        );

    final result = await dataSource.listImageFolderContents(
      folderPath: 'users_images/user-1/profile_picture',
      limit: 100,
      offset: 0,
      accessToken: 'firebase-id-token',
      cancelToken: CancelToken(),
    );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('expected failure')),
      isA<ForbiddenFailure>(),
    );
  });

  test('password reset sends only the email and reset request type', () async {
    final reset_password.RemoteDataSourceImplementation dataSource =
        reset_password.RemoteDataSourceImplementation(dioHelper: dioHelper);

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

  test('email verification posts its template to EmailJS', () async {
    final dataSource = email_verification.RemoteDataSourceImplementation(
      dioHelper: dioHelper,
    );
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
    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.data, data);
  });

  test('phone verification posts to its configured provider', () async {
    final dataSource = phone_check.RemoteDataSourceImplementation(
      dioHelper: dioHelper,
    );
    final data = {
      'phone_number_or_group_id': '201069784231',
      'is_group': false,
      'message': 'the code is -> 123456',
    };

    final result = await dataSource.sendPhoneVerification(
      fullPhoneNumberWithPlusAndCountryKey: '+201069784231',
      smsCode: '123456',
      data: data,
      cancelToken: CancelToken(),
    );

    expect(result.isRight(), isTrue);
    expect(adapter.requests.single.uri.host, 'mywhinlite.p.rapidapi.com');
    expect(adapter.requests.single.uri.path, '/sendmsg');
    expect(adapter.requests.single.method, 'POST');
    expect(adapter.requests.single.data, data);
    expect(
      adapter.requests.single.headers['x-rapidapi-host'],
      'mywhinlite.p.rapidapi.com',
    );
    expect(
      adapter.requests.single.headers.containsKey('x-rapidapi-key'),
      isTrue,
    );
  });

  test(
    'email verification maps provider server errors to a network failure',
    () async {
      adapter.statusForRequest = 503;
      adapter.responseForRequest = {'error': 'provider unavailable'};
      final dataSource = email_verification.RemoteDataSourceImplementation(
        dioHelper: dioHelper,
      );

      final result = await dataSource.sendEmailVerification(
        data: {
          'template_params': {'to_email': 'person@example.test'},
        },
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        isA<ServiceUnavailableFailure>(),
      );
    },
  );

  test(
    'phone verification maps provider server errors to a network failure',
    () async {
      adapter.statusForRequest = 503;
      adapter.responseForRequest = {'error': 'provider unavailable'};
      final dataSource = phone_check.RemoteDataSourceImplementation(
        dioHelper: dioHelper,
      );

      final result = await dataSource.sendPhoneVerification(
        fullPhoneNumberWithPlusAndCountryKey: '+201069784231',
        smsCode: '123456',
        data: {'message': 'the code is -> 123456'},
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        isA<ServiceUnavailableFailure>(),
      );
    },
  );
}

class RecordingAdapterFake implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  int statusForRequest = 200;
  DioException? exceptionForRequest;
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
    final exception = exceptionForRequest;
    if (exception != null) throw exception;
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
