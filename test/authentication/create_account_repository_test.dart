import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/firebase_helpers.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/features/authentication/create_account/data/data_source/create_account_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/create_account/data/repository_implementation/create_account_repo_implementation.dart';

void main() {
  late _RecordingCreateAccountRemoteDataSource remote;
  late _RecordingSharedRepository sharedRepository;
  late CreateAccountRepoImplementation repository;

  setUp(() {
    remote = _RecordingCreateAccountRemoteDataSource();
    sharedRepository = _RecordingSharedRepository(events: remote.events);
    repository = CreateAccountRepoImplementation(
      remoteDataSourceAbstraction: remote,
      sharedRepositoryImplementationMethods: sharedRepository,
    );
  });

  test('creates Firebase auth and Firestore profile records', () async {
    final result = await repository.createAccount(
      user: _user(),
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
        user: _user(),
        password: 'local-test-password',
        image: File(r'C:\fake\temporary\avatar image.png'),
        cancelToken: CancelToken(),
      );

      expect(
        sharedRepository.uploadedPath,
        '${ServerEndPoints.userImageEndPoint}/created-user-id/'
        '${ServerEndPoints.userImageFolder}/avatar image.png',
      );
      expect(sharedRepository.uploadedPath, isNot(contains(r'C:\fake')));
      expect(sharedRepository.uploadedAccessToken, 'auth-access-token');
    },
  );

  test(
    'does not write a profile document if Firebase auth creation fails',
    () async {
      remote.authFailure = UnknownFailure(message: 'creation failed');

      final result = await repository.createAccount(
        user: _user(),
        password: 'local-test-password',
        image: null,
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
      expect(remote.documentData, isNull);
    },
  );

  test('rolls back Firebase auth if the avatar upload fails', () async {
    final uploadFailure = UnknownFailure(message: 'upload failed');
    sharedRepository.uploadFailure = uploadFailure;

    final result = await repository.createAccount(
      user: _user(),
      password: 'local-test-password',
      image: File(r'C:\fake\avatar.png'),
      cancelToken: CancelToken(),
    );

    expect(result.isLeft(), isTrue);
    expect(sharedRepository.deletedPath, sharedRepository.uploadedPath);
    expect(remote.accountDeleted, isTrue);
    expect(remote.events, ['upload', 'delete-image', 'delete-auth']);
    expect(remote.documentData, isNull);
  });

  test(
    'deletes avatar before Firebase auth if profile creation fails',
    () async {
      remote.documentFailure = UnknownFailure(message: 'Firestore failed');

      final result = await repository.createAccount(
        user: _user(),
        password: 'local-test-password',
        image: File(r'C:\fake\avatar.png'),
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
      expect(remote.events, [
        'upload',
        'write-document',
        'delete-image',
        'delete-auth',
      ]);
      expect(remote.accountDeleted, isTrue);
    },
  );

  test('keeps Firebase auth if avatar cleanup fails', () async {
    remote.documentFailure = UnknownFailure(message: 'Firestore failed');
    sharedRepository.deleteFailure = UnknownFailure(
      message: 'Storage cleanup failed',
    );

    final result = await repository.createAccount(
      user: _user(),
      password: 'local-test-password',
      image: File(r'C:\fake\avatar.png'),
      cancelToken: CancelToken(),
    );

    expect(result.isLeft(), isTrue);
    expect(remote.accountDeleted, isFalse);
    expect(remote.events, ['upload', 'write-document', 'delete-image']);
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

      final result = await repository.createAccount(
        user: _user(),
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
}

UserEntity _user() => const UserEntity(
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
);

Response _response(Object? data) => Response<dynamic>(
  requestOptions: RequestOptions(path: '/test'),
  data: data,
  statusCode: 200,
);

class _RecordingCreateAccountRemoteDataSource
    implements CreateAccountRemoteDataSourceAbstraction {
  final events = <String>[];
  Map<String, dynamic>? authData;
  Map<String, dynamic>? documentData;
  Map<String, dynamic>? authResponse;
  String? documentUserId;
  String? documentAccessToken;
  Failure? authFailure;
  Failure? documentFailure;
  Failure? authDeleteFailure;
  bool accountDeleted = false;

  @override
  Future<Either<Failure, Response>> createAccount({
    required Map<String, dynamic> data,
    required File? image,
    required CancelToken cancelToken,
  }) async {
    authData = data;
    final failure = authFailure;
    if (failure != null) return Left(failure);
    return Right(
      _response(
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
    final failure = documentFailure;
    if (failure != null) return Left(failure);
    return Right(_response(<String, Object?>{}));
  }

  @override
  Future<Either<Failure, Response>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    events.add('delete-auth');
    if (authDeleteFailure != null) return Left(authDeleteFailure!);
    accountDeleted = true;
    return Right(_response(<String, Object?>{}));
  }
}

class _RecordingSharedRepository extends SharedRepositoryImplementationMethods {
  _RecordingSharedRepository({required this.events})
    : super(
        firebaseSharedHelper: FirebaseSharedHelper(
          dioHelper: DioHelper(dio: Dio()),
        ),
      );

  final List<String> events;
  String? uploadedPath;
  String? uploadedAccessToken;
  String? deletedPath;
  Failure? uploadFailure;
  Failure? deleteFailure;

  @override
  Future<Either<Failure, String>> uploadImage({
    required String fullPath,
    required File image,
    required CancelToken cancelToken,
    required String accessToken,
  }) async {
    events.add('upload');
    uploadedPath = fullPath;
    uploadedAccessToken = accessToken;
    if (uploadFailure != null) return Left(uploadFailure!);
    return const Right('https://images.example.test/avatar.png');
  }

  @override
  Future<Either<Failure, Unit>> deleteImage({
    required String fullPath,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    events.add('delete-image');
    deletedPath = fullPath;
    if (deleteFailure != null) return Left(deleteFailure!);
    return const Right(unit);
  }
}
