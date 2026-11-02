import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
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
    sharedRepository = _RecordingSharedRepository();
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
  Map<String, dynamic>? authData;
  Map<String, dynamic>? documentData;
  String? documentUserId;
  String? documentAccessToken;
  Failure? authFailure;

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
      _response({
        'idToken': 'auth-access-token',
        'refreshToken': 'auth-refresh-token',
        'localId': 'created-user-id',
      }),
    );
  }

  @override
  Future<Either<Failure, Response>> createDocumentUser({
    required String accessToken,
    required String userId,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    documentAccessToken = accessToken;
    documentUserId = userId;
    documentData = data;
    return Right(_response(<String, Object?>{}));
  }
}

class _RecordingSharedRepository extends SharedRepositoryImplementationMethods {
  _RecordingSharedRepository()
    : super(
        firebaseSharedHelper: FirebaseSharedHelper(
          dioHelper: DioHelper(dio: Dio()),
        ),
      );

  String? uploadedPath;

  @override
  Future<Either<Failure, String>> uploadImage({
    required String fullPath,
    required File image,
    required CancelToken cancelToken,
  }) async {
    uploadedPath = fullPath;
    return const Right('https://images.example.test/avatar.png');
  }
}
