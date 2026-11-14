import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/features/authentication/create_account/domain/entities/create_account_result_entity.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/features/authentication/create_account/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/create_account/data/repository_implementation/create_account_repo_implementation.dart';

void main() {
  late RecordingCreateAccountRemoteDataSource remote;
  late CreateAccountRepositoryImplementation repository;

  setUp(() {
    remote = RecordingCreateAccountRemoteDataSource();
    repository = CreateAccountRepositoryImplementation(
      remoteDataSourceAbstraction: remote,
    );
  });

  test('creates Firebase auth and Firestore profile records', () async {
    final Either<Failure, CreateAccountResultEntity> result = await repository
        .createAccount(
          user: user(),
          password: 'local-test-password',
          image: null,
          cancelToken: CancelToken(),
        );

    expect(result.isRight(), isTrue);
    expect(remote.authData, {
      'email': 'person@example.test',
      'password': 'local-test-password',
      'returnSecureToken': true,
    });
    expect(remote.documentUserId, 'created-user-id');
    expect(remote.documentAccessToken, 'auth-access-token');
    expect(remote.documentData?['fields'], {
      'user_email': {'stringValue': 'person@example.test'},
      'user_firstname': {'stringValue': 'First'},
      'user_lastname': {'stringValue': 'Last'},
      'user_phone': {'stringValue': '+201012345678'},
      'user_id': {'stringValue': 'created-user-id'},
      'user_pin': {'nullValue': null},
      'user_countryKey': {'stringValue': '+20'},
      'user_countryCode': {'stringValue': 'EG'},
      'user_country': {'stringValue': 'Egypt'},
      'user_city': {'stringValue': 'Fayoum'},
      'user_image': {'nullValue': null},
      'user_lat': {'doubleValue': 30.1},
      'user_lng': {'doubleValue': 31.2},
      'user_writtenLocation': {'stringValue': 'Cairo'},
    });
  });

  test(
    'uploads an avatar under a safe filename scoped to the new user',
    () async {
      await repository.createAccount(
        user: user(),
        password: 'local-test-password',
        image: File(r'C:\fake\temporary\avatar image.png'),
        cancelToken: CancelToken(),
      );

      expect(
        remote.uploadedPath,
        '${ServerEndPoints.userImageEndPoint}/created-user-id/'
        '${ServerEndPoints.userImageFolder}/avatar image.png',
      );
      expect(remote.uploadedPath, isNot(contains(r'C:\fake')));
      expect(remote.uploadedAccessToken, 'auth-access-token');
    },
  );

  test(
    'does not write a profile document if Firebase auth creation fails',
    () async {
      remote.authFailure = UnknownFailure(message: 'creation failed');

      final Either<Failure, CreateAccountResultEntity> result = await repository
          .createAccount(
            user: user(),
            password: 'local-test-password',
            image: null,
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(remote.documentData, isNull);
    },
  );

  test('rolls back Firebase auth if the avatar upload fails', () async {
    final UnknownFailure uploadFailure = UnknownFailure(
      message: 'upload failed',
    );
    remote.imageUploadFailure = uploadFailure;

    final Either<Failure, CreateAccountResultEntity> result = await repository
        .createAccount(
          user: user(),
          password: 'local-test-password',
          image: File(r'C:\fake\avatar.png'),
          cancelToken: CancelToken(),
        );

    expect(result.isLeft(), isTrue);
    expect(remote.deletedPath, remote.uploadedPath);
    expect(remote.accountDeleted, isTrue);
    expect(remote.events, ['upload', 'delete-image', 'delete-auth']);
    expect(remote.documentData, isNull);
  });

  test(
    'rolls back Firebase auth when avatar upload returns an empty URL',
    () async {
      remote.uploadedImageUrl = '  ';

      final Either<Failure, CreateAccountResultEntity> result = await repository
          .createAccount(
            user: user(),
            password: 'local-test-password',
            image: File(r'C:\fake\avatar.png'),
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(remote.documentData, isNull);
      expect(remote.accountDeleted, isTrue);
      expect(remote.events, ['upload', 'delete-image', 'delete-auth']);
    },
  );

  test(
    'removes uncertain profile and avatar before deleting Firebase auth',
    () async {
      remote.documentFailure = UnknownFailure(message: 'Firestore failed');

      final Either<Failure, CreateAccountResultEntity> result = await repository
          .createAccount(
            user: user(),
            password: 'local-test-password',
            image: File(r'C:\fake\avatar.png'),
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(remote.events, [
        'upload',
        'write-document',
        'delete-document',
        'delete-image',
        'delete-auth',
      ]);
      expect(remote.accountDeleted, isTrue);
      expect(remote.documentData, isNull);
    },
  );

  test('continues account cleanup if avatar cleanup fails', () async {
    remote.documentFailure = UnknownFailure(message: 'Firestore failed');
    remote.imageDeleteFailure = UnknownFailure(
      message: 'Storage cleanup failed',
    );

    final Either<Failure, CreateAccountResultEntity> result = await repository
        .createAccount(
          user: user(),
          password: 'local-test-password',
          image: File(r'C:\fake\avatar.png'),
          cancelToken: CancelToken(),
        );

    expect(result.isLeft(), isTrue);
    expect(remote.accountDeleted, isTrue);
    expect(remote.events, [
      'upload',
      'write-document',
      'delete-document',
      'delete-image',
      'delete-auth',
    ]);
    expect(
      result
          .swap()
          .getOrElse(() => throw StateError('expected failure'))
          .message,
      contains('Automatic account cleanup did not finish'),
    );
  });

  test(
    'reports malformed Firebase signup responses as typed failures',
    () async {
      remote.authResponse = {'localId': 'user-without-tokens'};

      final Either<Failure, CreateAccountResultEntity> result = await repository
          .createAccount(
            user: user(),
            password: 'local-test-password',
            image: null,
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        isA<InvalidResponseFailure>(),
      );
      expect(remote.documentData, isNull);
      expect(remote.accountDeleted, isFalse);
    },
  );

  test('cleans up a partial auth account when a token was returned', () async {
    remote.authResponse = {'idToken': 'partial-auth-token'};

    final Either<Failure, CreateAccountResultEntity> result = await repository
        .createAccount(
          user: user(),
          password: 'local-test-password',
          image: null,
          cancelToken: CancelToken(),
        );

    expect(result.isLeft(), isTrue);
    expect(remote.accountDeleted, isTrue);
    expect(remote.events, ['delete-auth']);
    expect(remote.documentData, isNull);
  });

  test('maps a thrown authentication transport call into a failure', () async {
    remote.throwOnCreateAccount = true;

    final Either<Failure, CreateAccountResultEntity> result = await repository
        .createAccount(
          user: user(),
          password: 'local-test-password',
          image: null,
          cancelToken: CancelToken(),
        );

    expect(result.isLeft(), isTrue);
    expect(remote.documentData, isNull);
    expect(remote.events, isEmpty);
  });

  test('preserves a typed failure thrown by the auth boundary', () async {
    final UnknownFailure thrownFailure = UnknownFailure(
      message: 'typed auth boundary failure',
    );
    remote.thrownFailures['create-account'] = thrownFailure;

    final Either<Failure, CreateAccountResultEntity> result = await repository
        .createAccount(
          user: user(),
          password: 'local-test-password',
          image: null,
          cancelToken: CancelToken(),
        );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('expected failure')),
      same(thrownFailure),
    );
    expect(remote.documentData, isNull);
  });

  test(
    'maps a thrown avatar upload and compensates the known image path',
    () async {
      remote.throwingOperations.add('upload');

      final Either<Failure, CreateAccountResultEntity> result = await repository
          .createAccount(
            user: user(),
            password: 'local-test-password',
            image: File(r'C:\fake\avatar.png'),
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(remote.deletedPath, remote.uploadedPath);
      expect(remote.accountDeleted, isTrue);
      expect(remote.events, ['upload', 'delete-image', 'delete-auth']);
    },
  );

  test(
    'maps a thrown profile write and compensates created resources',
    () async {
      remote.throwingOperations.add('write-document');

      final Either<Failure, CreateAccountResultEntity> result = await repository
          .createAccount(
            user: user(),
            password: 'local-test-password',
            image: File(r'C:\fake\avatar.png'),
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(remote.events, [
        'upload',
        'write-document',
        'delete-document',
        'delete-image',
        'delete-auth',
      ]);
      expect(remote.documentData, isNull);
      expect(remote.accountDeleted, isTrue);
    },
  );

  test(
    'reports profile cleanup failure and continues later cleanup steps',
    () async {
      remote.documentFailure = UnknownFailure(message: 'profile write failed');
      remote.documentDeleteFailure = UnknownFailure(
        message: 'profile cleanup failed',
      );

      final Either<Failure, CreateAccountResultEntity> result = await repository
          .createAccount(
            user: user(),
            password: 'local-test-password',
            image: File(r'C:\fake\avatar.png'),
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(remote.events, [
        'upload',
        'write-document',
        'delete-document',
        'delete-image',
        'delete-auth',
      ]);
      expect(remote.documentData, isNotNull);
      expect(remote.accountDeleted, isTrue);
      expect(
        result
            .swap()
            .getOrElse(() => throw StateError('expected failure'))
            .message,
        contains('Automatic account cleanup did not finish'),
      );
    },
  );

  test(
    'reports Auth cleanup failure after attempting every cleanup step',
    () async {
      remote.documentFailure = UnknownFailure(message: 'profile write failed');
      remote.authDeleteFailure = UnknownFailure(message: 'auth cleanup failed');

      final Either<Failure, CreateAccountResultEntity> result = await repository
          .createAccount(
            user: user(),
            password: 'local-test-password',
            image: File(r'C:\fake\avatar.png'),
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(remote.events, [
        'upload',
        'write-document',
        'delete-document',
        'delete-image',
        'delete-auth',
      ]);
      expect(
        result
            .swap()
            .getOrElse(() => throw StateError('expected failure'))
            .message,
        contains('Automatic account cleanup did not finish'),
      );
    },
  );
}

UserEntity user() => const UserEntity(
  firstname: 'First',
  lastname: 'Last',
  phone: '+201012345678',
  email: 'person@example.test',
  lat: 30.1,
  lng: 31.2,
  id: null,
  writtenLocation: 'Cairo',
  image: null,
  pin: null,
  countryKey: '+20',
  countryCode: 'EG',
  country: 'Egypt',
  city: 'Fayoum',
);

Response response(Object? data) => Response<dynamic>(
  requestOptions: RequestOptions(path: '/test'),
  data: data,
  statusCode: 200,
);

class RecordingCreateAccountRemoteDataSource
    implements RemoteDataSourceAbstraction {
  final List<String> events = <String>[];
  Map<String, dynamic>? authData;
  Map<String, dynamic>? documentData;
  Map<String, dynamic>? authResponse;
  String? documentUserId;
  String? documentAccessToken;
  Failure? authFailure;
  Failure? documentFailure;
  Failure? imageUploadFailure;
  Failure? imageDeleteFailure;
  Failure? authDeleteFailure;
  Failure? documentDeleteFailure;
  String? uploadedPath;
  String? uploadedAccessToken;
  String uploadedImageUrl = 'https://images.example.test/avatar.png';
  bool throwOnCreateAccount = false;
  final Set<String> throwingOperations = <String>{};
  final Map<String, Failure> thrownFailures = <String, Failure>{};
  String? deletedPath;
  bool accountDeleted = false;

  @override
  Future<Either<Failure, Response>> createAccount({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    authData = data;
    if (thrownFailures.containsKey('create-account')) {
      throw thrownFailures['create-account']!;
    }
    if (throwOnCreateAccount) throw StateError('fake transport exception');
    final Failure? failure = authFailure;
    if (failure != null) return Left(failure);
    return Right(
      response(
        authResponse ??
            {
              'idToken': 'auth-access-token',
              'refreshToken': 'auth-refresh-token',
              'localId': 'created-user-id',
            },
      ),
    );
  }

  @override
  Future<Either<Failure, Response>> createDocumentUser({
    required String accessToken,
    required String userId,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    events.add('write-document');
    documentAccessToken = accessToken;
    documentUserId = userId;
    documentData = data;
    if (throwingOperations.contains('write-document')) {
      throw StateError('fake profile write exception');
    }
    final Failure? failure = documentFailure;
    if (failure != null) return Left(failure);
    return Right(response(<String, Object?>{}));
  }

  @override
  Future<Either<Failure, Response>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    events.add('delete-auth');
    if (throwingOperations.contains('delete-auth')) {
      throw StateError('fake auth deletion exception');
    }
    if (authDeleteFailure != null) return Left(authDeleteFailure!);
    accountDeleted = true;
    return Right(response(<String, Object?>{}));
  }

  @override
  Future<Either<Failure, Response>> deleteDocumentUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    events.add('delete-document');
    if (throwingOperations.contains('delete-document')) {
      throw StateError('fake profile deletion exception');
    }
    if (documentDeleteFailure != null) return Left(documentDeleteFailure!);
    documentData = null;
    return Right(response(<String, Object?>{}));
  }

  @override
  Future<Either<Failure, String>> uploadUserImage({
    required String fullPath,
    required File image,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    events.add('upload');
    uploadedPath = fullPath;
    uploadedAccessToken = accessToken;
    if (throwingOperations.contains('upload')) {
      throw StateError('fake image upload exception');
    }
    if (imageUploadFailure != null) return Left(imageUploadFailure!);
    return Right(uploadedImageUrl);
  }

  @override
  Future<Either<Failure, Unit>> deleteUserImage({
    required String fullPath,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    events.add('delete-image');
    deletedPath = fullPath;
    if (throwingOperations.contains('delete-image')) {
      throw StateError('fake image deletion exception');
    }
    if (imageDeleteFailure != null) return Left(imageDeleteFailure!);
    return const Right(unit);
  }
}
