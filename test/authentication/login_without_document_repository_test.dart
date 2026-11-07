import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/login_with_email_and_password_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/repository_implementation/login_with_email_and_password_repo_implementation.dart';

void main() {
  late _RecordingRemoteDataSource remote;
  late LoginWithEmailAndPasswordRepoImplementation repository;

  setUp(() {
    remote = _RecordingRemoteDataSource();
    repository = LoginWithEmailAndPasswordRepoImplementation(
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

      final result = await repository.loginWithEmailAndPassword(
        email: 'person@example.test',
        password: 'valid-password',
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      final entity = result.getOrElse(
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

      final result = await repository.loginWithEmailAndPassword(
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

  test(
    'deletes each user image before deleting the orphaned auth account',
    () async {
      final rootPath =
          '${ServerEndPoints.userImageEndPoint}/user-123/${ServerEndPoints.userImageFolder}';
      remote.listings[rootPath] = [
        {'name': 'avatar.png', 'id': 'image-1'},
        {'name': 'older', 'id': null},
      ];
      remote.listings['$rootPath/older'] = [
        {'name': 'previous-avatar.webp', 'id': 'image-2'},
      ];

      final result = await repository.cleanupOrphanedAuthAccount(
        accessToken: 'firebase-id-token',
        userId: 'user-123',
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(remote.deletedImagePaths, [
        '$rootPath/avatar.png',
        '$rootPath/older/previous-avatar.webp',
      ]);
      expect(remote.authAccountDeleted, isTrue);
      expect(remote.deletedAuthToken, 'firebase-id-token');
      expect(remote.listedFolders, contains(rootPath));
      expect(remote.storageAccessTokens, everyElement('firebase-id-token'));
    },
  );

  test('does not delete the auth account when image listing fails', () async {
    final failure = UnknownFailure(message: 'storage unavailable');
    remote.listingFailure = failure;

    final result = await repository.cleanupOrphanedAuthAccount(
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
      final failure = UnknownFailure(message: 'image deletion failed');
      remote.listings['${ServerEndPoints.userImageEndPoint}/user-123/'
          '${ServerEndPoints.userImageFolder}'] = [
        {'name': 'avatar.png', 'id': 'image-1'},
      ];
      remote.imageDeleteFailure = failure;

      final result = await repository.cleanupOrphanedAuthAccount(
        accessToken: 'firebase-id-token',
        userId: 'user-123',
        cancelToken: CancelToken(),
      );

      expect(result.isLeft(), isTrue);
      expect(remote.authAccountDeleted, isFalse);
    },
  );

  test(
    'deleting an image that disappeared after listing is idempotent',
    () async {
      final rootPath =
          '${ServerEndPoints.userImageEndPoint}/user-123/${ServerEndPoints.userImageFolder}';
      remote.listings[rootPath] = [
        {'name': 'avatar.png', 'id': 'image-1'},
      ];
      remote.imageDeleteFailure = NotFoundFailure(
        rawError: StateError('image no longer exists'),
        stackTrace: StackTrace.current,
      );

      final result = await repository.cleanupOrphanedAuthAccount(
        accessToken: 'firebase-id-token',
        userId: 'user-123',
        cancelToken: CancelToken(),
      );

      expect(result.isRight(), isTrue);
      expect(remote.authAccountDeleted, isTrue);
    },
  );

  test('storage pagination advances by the returned page size', () async {
    final rootPath =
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

    final result = await repository.cleanupOrphanedAuthAccount(
      accessToken: 'firebase-id-token',
      userId: 'user-123',
      cancelToken: CancelToken(),
    );

    expect(result.isRight(), isTrue);
    expect(remote.listingOffsets, [(rootPath, 0), (rootPath, 100)]);
    expect(remote.deletedImagePaths, hasLength(101));
    expect(remote.authAccountDeleted, isTrue);
  });

  test('an empty image folder is an idempotent cleanup success', () async {
    final rootPath =
        '${ServerEndPoints.userImageEndPoint}/user-123/${ServerEndPoints.userImageFolder}';
    remote.listings[rootPath] = const [];

    final result = await repository.cleanupOrphanedAuthAccount(
      accessToken: 'firebase-id-token',
      userId: 'user-123',
      cancelToken: CancelToken(),
    );

    expect(result.isRight(), isTrue);
    expect(remote.authAccountDeleted, isTrue);
  });

  test('a missing-folder listing error blocks account deletion', () async {
    remote.listingFailure = NotFoundFailure(
      rawError: StateError('folder does not exist'),
      stackTrace: StackTrace.current,
    );

    final result = await repository.cleanupOrphanedAuthAccount(
      accessToken: 'firebase-id-token',
      userId: 'user-123',
      cancelToken: CancelToken(),
    );

    expect(result.isLeft(), isTrue);
    expect(remote.authAccountDeleted, isFalse);
  });

  test('repeated storage pages block account deletion', () async {
    final rootPath =
        '${ServerEndPoints.userImageEndPoint}/user-123/${ServerEndPoints.userImageFolder}';
    final repeatedPage = List.generate(
      100,
      (index) => {'name': 'avatar-$index.png', 'id': 'image-$index'},
    );
    remote.pages[rootPath] = {0: repeatedPage, 100: repeatedPage};

    final result = await repository.cleanupOrphanedAuthAccount(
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

    final result = await repository.cleanupOrphanedAuthAccount(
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
}

Response _response(Object? data) => Response<dynamic>(
  requestOptions: RequestOptions(path: '/test'),
  data: data,
  statusCode: 200,
);

class _RecordingRemoteDataSource
    implements LoginWithEmailAndPasswordRemoteDataSourceAbstraction {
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
  }) async => Right(_response(loginResponse));

  @override
  Future<Either<Failure, Response>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    authAccountDeleted = true;
    deletedAuthToken = accessToken;
    return Right(_response({}));
  }

  @override
  Future<Either<Failure, Response>> deleteImage({
    required String fullPath,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    deletedImagePaths.add(fullPath);
    storageAccessTokens.add(accessToken);
    final failure = imageDeleteFailure;
    if (failure != null) return Left(failure);
    return Right(_response({}));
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
    final failure = listingFailure;
    if (failure != null) return Left(failure);
    if (invalidListing) return Right(_response({'unexpected': 'object'}));
    final folderPages = pages[folderPath];
    if (folderPages != null) {
      return Right(_response(folderPages[offset] ?? const []));
    }
    return Right(_response(listings[folderPath] ?? const []));
  }
}
