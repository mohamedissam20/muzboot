import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_data/data/data_source/get_user_data_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/user_data/data/repository_implementation/get_user_data_repository_implementation.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/repository_implementation/register_repository_implementation.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';

void main() {
  late RecordingRemoteDataSource remote;
  late RegisterRepositoryImplementation registerRepository;
  late GetUserDataRepositoryImplementation userDataRepository;

  setUp(() {
    remote = RecordingRemoteDataSource();
    registerRepository = RegisterRepositoryImplementation(
      remoteDataSourceAbstraction: remote,
      localDataSourceAbstraction: TestLocalDataSource(),
    );
    userDataRepository = GetUserDataRepositoryImplementation(
      remoteDataSourceAbstraction: remote,
    );
  });

  test(
    'parses a valid Firebase login response into the result entity',
    () async {
      remote.loginResponse = {
        'idToken': 'firebase-id-token',
        'refreshToken': 'firebase-refresh-token',
        'localId': 'user-123',
      };

      final Either<Failure, LoginOrSignUpResultEntity> result =
          await registerRepository.loginWithEmailAndPassword(
            email: 'person@example.test',
            password: 'valid-password',
            cancelToken: CancelToken(),
          );

      expect(result.isRight(), isTrue);
      final LoginOrSignUpResultEntity entity = result.getOrElse(
        () => throw StateError('expected login result'),
      );
      expect(entity.accessToken, 'firebase-id-token');
      expect(entity.refreshToken, 'firebase-refresh-token');
      expect(entity.createdId, 'user-123');
    },
  );

  test(
    'returns malformed Firebase login responses as typed failures',
    () async {
      remote.loginResponse = {'localId': 'user-123'};

      final Either<Failure, LoginOrSignUpResultEntity> result =
          await registerRepository.loginWithEmailAndPassword(
            email: 'person@example.test',
            password: 'valid-password',
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        isA<InvalidResponseFailure>(),
      );
    },
  );

  test('cleans a missing profile before returning the profile failure', () async {
    final String rootPath =
        '${ServerEndPoints.userImageEndPoint}/user-123/${ServerEndPoints.userImageFolder}';
    remote.listings[rootPath] = [
      {'name': 'avatar.png', 'id': 'image-1'},
      {'name': 'older', 'id': null},
    ];
    remote.listings['$rootPath/older'] = [
      {'name': 'previous-avatar.webp', 'id': 'image-2'},
    ];

    final Either<Failure, UserDataEntity> result = await userDataRepository
        .getUserData(
          accessToken: 'firebase-id-token',
          userId: 'user-123',
          cancelToken: CancelToken(),
        );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('expected failure')),
      isA<NotFoundFailure>(),
    );
    expect(remote.deletedImagePaths, [
      '$rootPath/avatar.png',
      '$rootPath/older/previous-avatar.webp',
    ]);
    expect(remote.authAccountDeleted, isTrue);
    expect(remote.deletedAuthToken, 'firebase-id-token');
    expect(remote.listedFolders, contains(rootPath));
    expect(remote.storageAccessTokens, everyElement('firebase-id-token'));
  });

  test('does not delete the auth account when image listing fails', () async {
    final UnknownFailure failure = UnknownFailure(
      message: 'storage unavailable',
    );
    remote.listingFailure = failure;

    final Either<Failure, UserDataEntity> result = await userDataRepository
        .getUserData(
          accessToken: 'firebase-id-token',
          userId: 'user-123',
          cancelToken: CancelToken(),
        );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('expected failure')),
      same(failure),
    );
    expect(remote.authAccountDeleted, isFalse);
  });

  test(
    'does not delete the auth account when deleting an image fails',
    () async {
      final UnknownFailure failure = UnknownFailure(
        message: 'image deletion failed',
      );
      remote.listings['${ServerEndPoints.userImageEndPoint}/user-123/'
          '${ServerEndPoints.userImageFolder}'] = [
        {'name': 'avatar.png', 'id': 'image-1'},
      ];
      remote.imageDeleteFailure = failure;

      final Either<Failure, UserDataEntity> result = await userDataRepository
          .getUserData(
            accessToken: 'firebase-id-token',
            userId: 'user-123',
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(remote.authAccountDeleted, isFalse);
    },
  );

  test(
    'ignores a disappeared image and completes missing-profile cleanup',
    () async {
      final String rootPath =
          '${ServerEndPoints.userImageEndPoint}/user-123/${ServerEndPoints.userImageFolder}';
      remote.listings[rootPath] = [
        {'name': 'avatar.png', 'id': 'image-1'},
      ];
      remote.imageDeleteFailure = NotFoundFailure(
        rawError: StateError('image no longer exists'),
        stackTrace: StackTrace.current,
      );

      final Either<Failure, UserDataEntity> result = await userDataRepository
          .getUserData(
            accessToken: 'firebase-id-token',
            userId: 'user-123',
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('expected failure')),
        isA<NotFoundFailure>(),
      );
      expect(remote.authAccountDeleted, isTrue);
    },
  );

  test('storage pagination advances by the returned page size', () async {
    final String rootPath =
        '${ServerEndPoints.userImageEndPoint}/user-123/${ServerEndPoints.userImageFolder}';
    remote.pages[rootPath] = {
      0: List.generate(
        100,
        (index) => {'name': 'avatar-$index.png', 'id': 'image-$index'},
      ),
      100: [
        {'name': 'avatar-final.png', 'id': 'image-final'},
      ],
    };

    final Either<Failure, UserDataEntity> result = await userDataRepository
        .getUserData(
          accessToken: 'firebase-id-token',
          userId: 'user-123',
          cancelToken: CancelToken(),
        );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('expected failure')),
      isA<NotFoundFailure>(),
    );
    expect(remote.listingOffsets, [(rootPath, 0), (rootPath, 100)]);
    expect(remote.deletedImagePaths, hasLength(101));
    expect(remote.authAccountDeleted, isTrue);
  });

  test('an empty image folder completes orphan cleanup', () async {
    final String rootPath =
        '${ServerEndPoints.userImageEndPoint}/user-123/${ServerEndPoints.userImageFolder}';
    remote.listings[rootPath] = const [];

    final Either<Failure, UserDataEntity> result = await userDataRepository
        .getUserData(
          accessToken: 'firebase-id-token',
          userId: 'user-123',
          cancelToken: CancelToken(),
        );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('expected failure')),
      isA<NotFoundFailure>(),
    );
    expect(remote.authAccountDeleted, isTrue);
  });

  test('a missing-folder listing error blocks account deletion', () async {
    remote.listingFailure = NotFoundFailure(
      rawError: StateError('folder does not exist'),
      stackTrace: StackTrace.current,
    );

    final Either<Failure, UserDataEntity> result = await userDataRepository
        .getUserData(
          accessToken: 'firebase-id-token',
          userId: 'user-123',
          cancelToken: CancelToken(),
        );

    expect(result.isLeft(), isTrue);
    expect(remote.authAccountDeleted, isFalse);
  });

  test('repeated storage pages block account deletion', () async {
    final String rootPath =
        '${ServerEndPoints.userImageEndPoint}/user-123/${ServerEndPoints.userImageFolder}';
    final List<Map<String, Object?>> repeatedPage = List.generate(
      100,
      (index) => {'name': 'avatar-$index.png', 'id': 'image-$index'},
    );
    remote.pages[rootPath] = {0: repeatedPage, 100: repeatedPage};

    final Either<Failure, UserDataEntity> result = await userDataRepository
        .getUserData(
          accessToken: 'firebase-id-token',
          userId: 'user-123',
          cancelToken: CancelToken(),
        );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('expected failure')),
      isA<InvalidResponseFailure>(),
    );
    expect(remote.authAccountDeleted, isFalse);
  });

  test('malformed storage listing blocks account deletion', () async {
    remote.invalidListing = true;

    final Either<Failure, UserDataEntity> result = await userDataRepository
        .getUserData(
          accessToken: 'firebase-id-token',
          userId: 'user-123',
          cancelToken: CancelToken(),
        );

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('expected failure')),
      isA<InvalidResponseFailure>(),
    );
    expect(remote.authAccountDeleted, isFalse);
  });

  test(
    'rejects invalid and repeated storage names before deleting anything',
    () async {
      final String rootPath =
          '${ServerEndPoints.userImageEndPoint}/user-123/${ServerEndPoints.userImageFolder}';
      final List<List<dynamic>> invalidListings = [
        ['not an object'],
        [
          {'id': 'image-without-name'},
        ],
        [
          {'name': '', 'id': 'empty-name'},
        ],
        [
          {'name': '.', 'id': 'dot-name'},
        ],
        [
          {'name': '..', 'id': 'parent-name'},
        ],
        [
          {'name': 'nested/avatar.png', 'id': 'nested-path'},
        ],
        [
          {'name': r'nested\avatar.png', 'id': 'backslash-path'},
        ],
        [
          {'name': 'duplicate.png', 'id': 'first-copy'},
          {'name': 'duplicate.png', 'id': 'second-copy'},
        ],
      ];

      for (final List<dynamic> invalidListing in invalidListings) {
        remote = RecordingRemoteDataSource();
        registerRepository = RegisterRepositoryImplementation(
          remoteDataSourceAbstraction: remote,
          localDataSourceAbstraction: TestLocalDataSource(),
        );
        userDataRepository = GetUserDataRepositoryImplementation(
          remoteDataSourceAbstraction: remote,
        );
        remote.listings[rootPath] = invalidListing;

        final Either<Failure, UserDataEntity> result = await userDataRepository
            .getUserData(
              accessToken: 'firebase-id-token',
              userId: 'user-123',
              cancelToken: CancelToken(),
            );

        expect(result.isLeft(), isTrue);
        expect(
          result.swap().getOrElse(() => throw StateError('expected failure')),
          isA<InvalidResponseFailure>(),
        );
        expect(remote.deletedImagePaths, isEmpty);
        expect(remote.authAccountDeleted, isFalse);
      }
    },
  );
}

class TestLocalDataSource implements LocalDataSourceAbstraction {
  @override
  Future<Either<Failure, Unit>> saveRefreshToken({
    required String refreshToken,
  }) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> setWasRememberMe({
    required bool wasRememberMe,
  }) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> setSessionLoggedIn({
    required bool isLoggedIn,
  }) async => const Right(unit);
}

Response responseForTest(Object? data) => Response<dynamic>(
  requestOptions: RequestOptions(path: '/test'),
  data: data,
  statusCode: 200,
);

class RecordingRemoteDataSource
    implements
        RemoteDataSourceAbstraction,
        GetUserDataRemoteDataSourceAbstraction {
  Map<String, dynamic> loginResponse = {
    'idToken': 'firebase-id-token',
    'refreshToken': 'firebase-refresh-token',
    'localId': 'user-123',
  };
  final Map<String, List<dynamic>> listings = {};
  final Map<String, Map<int, List<dynamic>>> pages = {};
  final List<String> listedFolders = [];
  final List<String> storageAccessTokens = [];
  final List<(String, int)> listingOffsets = [];
  final List<String> deletedImagePaths = [];

  Failure? listingFailure;
  Failure? imageDeleteFailure;
  bool invalidListing = false;
  bool authAccountDeleted = false;
  String? deletedAuthToken;

  @override
  Future<Either<Failure, Response>> loginWithEmailAndPassword({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async => Right(responseForTest(loginResponse));

  @override
  Future<Either<Failure, Response>> getUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async => Left(
    NotFoundFailure(
      rawError: StateError('profile not found'),
      stackTrace: StackTrace.current,
    ),
  );

  @override
  Future<Either<Failure, Response>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async => Right(responseForTest({'documents': <Object>[]}));

  @override
  Future<Either<Failure, Response>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    authAccountDeleted = true;
    deletedAuthToken = accessToken;
    return Right(responseForTest({}));
  }

  @override
  Future<Either<Failure, Response>> deleteImage({
    required String fullPath,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    deletedImagePaths.add(fullPath);
    storageAccessTokens.add(accessToken);
    final Failure? failure = imageDeleteFailure;
    if (failure != null) return Left(failure);
    return Right(responseForTest({}));
  }

  @override
  Future<Either<Failure, Response>> listImageFolderContents({
    required String folderPath,
    required int limit,
    required int offset,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    listedFolders.add(folderPath);
    storageAccessTokens.add(accessToken);
    listingOffsets.add((folderPath, offset));
    final Failure? failure = listingFailure;
    if (failure != null) return Left(failure);
    if (invalidListing) return Right(responseForTest({'unexpected': 'object'}));
    final Map<int, List<dynamic>>? folderPages = pages[folderPath];
    if (folderPages != null) {
      return Right(responseForTest(folderPages[offset] ?? const []));
    }
    return Right(responseForTest(listings[folderPath] ?? const []));
  }
}
