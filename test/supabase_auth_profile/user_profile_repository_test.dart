import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/data/models/completed_user_profile_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/profile_image_data_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/uploaded_avatar_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/user_location_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/user_profile_model.dart';
import 'package:shopping/user/core/features/user_profile/data/repository_implementation/user_profile_repository_implementation.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';

import 'test_doubles.dart';

void main() {
  group('User profile repository', () {
    test('missing profile is returned without requesting Home', () async {
      final FakeProfileRemoteDataSource remoteDataSource =
          FakeProfileRemoteDataSource()..profileResult = const Right(null);
      final UserProfileRepositoryImplementation repository =
          createProfileRepository(remoteDataSource);

      final Either<Failure, UserProfileLookupEntity> result = await repository
          .getMyProfile(
            userId: 'user-test',
            accessToken: 'synthetic-access-token',
            cancelToken: CancelToken(),
          );

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => testProfileLookup()).profile, isNull);
      expect(remoteDataSource.homeCalls, 0);
    });

    test(
      'profile and Home are loaded sequentially for the signed-in owner',
      () async {
        final List<String> events = <String>[];
        final FakeProfileRemoteDataSource remoteDataSource =
            FakeProfileRemoteDataSource(events: events);
        final UserProfileRepositoryImplementation repository =
            createProfileRepository(remoteDataSource);

        final Either<Failure, UserProfileLookupEntity> result = await repository
            .getMyProfile(
              userId: 'user-test',
              accessToken: 'synthetic-access-token',
              cancelToken: CancelToken(),
            );

        expect(result.isRight(), isTrue);
        expect(events, <String>['profile', 'home']);
        expect(
          result.getOrElse(() => testProfileLookup()).homeLocation!.name,
          'Home',
        );
      },
    );

    test('owner mismatch is rejected before reading Home', () async {
      final FakeProfileRemoteDataSource remoteDataSource =
          FakeProfileRemoteDataSource()
            ..profileResult = Right(
              const UserProfileEntity(
                id: 'different-user',
                fullName: 'Test User',
                imageLink: null,
              ),
            );
      final UserProfileRepositoryImplementation repository =
          createProfileRepository(remoteDataSource);

      final Either<Failure, UserProfileLookupEntity> result = await repository
          .getMyProfile(
            userId: 'user-test',
            accessToken: 'synthetic-access-token',
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(remoteDataSource.homeCalls, 0);
    });

    test('profile-read failure prevents dependent Home request', () async {
      final Failure profileFailure = UnknownFailure(
        message: 'simulated profile request failure',
        rawError: StateError('offline'),
        stackTrace: StackTrace.current,
      );
      final FakeProfileRemoteDataSource remoteDataSource =
          FakeProfileRemoteDataSource()..profileResult = Left(profileFailure);
      final UserProfileRepositoryImplementation repository =
          createProfileRepository(remoteDataSource);

      final Either<Failure, UserProfileLookupEntity> result = await repository
          .getMyProfile(
            userId: 'user-test',
            accessToken: 'synthetic-access-token',
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        same(profileFailure),
      );
      expect(remoteDataSource.homeCalls, 0);
    });

    test(
      'profile completion supports Home without an optional photo',
      () async {
        final FakeProfileRemoteDataSource remoteDataSource =
            FakeProfileRemoteDataSource();
        final FakeProfileLocalDataSource localDataSource =
            FakeProfileLocalDataSource();
        final UserProfileRepositoryImplementation repository =
            createProfileRepository(remoteDataSource, localDataSource);

        final Either<Failure, CompletedUserProfileEntity> result =
            await repository.completeMyProfile(
              userId: 'user-test',
              accessToken: 'synthetic-access-token',
              input: const ProfileSetupInputEntity(
                fullName: ' Test User ',
                latitude: 30.1,
                longitude: 31.2,
                imagePath: null,
                imageMimeType: null,
              ),
              cancelToken: CancelToken(),
            );

        expect(result.isRight(), isTrue);
        expect(localDataSource.readCalls, 0);
        expect(remoteDataSource.uploadCalls, 0);
        expect(remoteDataSource.completedName, 'Test User');
        expect(remoteDataSource.completedImageLink, isNull);
      },
    );

    test('optional image uploads before profile completion', () async {
      final List<String> events = <String>[];
      final FakeProfileRemoteDataSource remoteDataSource =
          FakeProfileRemoteDataSource(events: events);
      final FakeProfileLocalDataSource localDataSource =
          FakeProfileLocalDataSource(events: events);
      final UserProfileRepositoryImplementation repository =
          createProfileRepository(remoteDataSource, localDataSource);

      final Either<Failure, CompletedUserProfileEntity> result =
          await repository.completeMyProfile(
            userId: 'user-test',
            accessToken: 'synthetic-access-token',
            input: const ProfileSetupInputEntity(
              fullName: 'Test User',
              latitude: 30.1,
              longitude: 31.2,
              imagePath: 'synthetic-image-path',
              imageMimeType: 'image/png',
            ),
            cancelToken: CancelToken(),
          );

      expect(result.isRight(), isTrue);
      expect(events, <String>['readImage', 'uploadAvatar', 'completeProfile']);
      expect(
        remoteDataSource.completedImageLink,
        'https://images.example.invalid/avatar.png',
      );
    });

    test('image upload failure prevents profile RPC', () async {
      final Failure uploadFailure = UnknownFailure(
        message: 'simulated upload failure',
        rawError: StateError('upload rejected'),
        stackTrace: StackTrace.current,
      );
      final FakeProfileRemoteDataSource remoteDataSource =
          FakeProfileRemoteDataSource()..uploadResult = Left(uploadFailure);
      final UserProfileRepositoryImplementation repository =
          createProfileRepository(
            remoteDataSource,
            FakeProfileLocalDataSource(),
          );

      final Either<Failure, CompletedUserProfileEntity> result =
          await repository.completeMyProfile(
            userId: 'user-test',
            accessToken: 'synthetic-access-token',
            input: const ProfileSetupInputEntity(
              fullName: 'Test User',
              latitude: 30.1,
              longitude: 31.2,
              imagePath: 'synthetic-image-path',
              imageMimeType: 'image/png',
            ),
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(remoteDataSource.completeCalls, 0);
    });

    test(
      'definitive profile rejection deletes the newly uploaded object',
      () async {
        final DioException dioException = DioException(
          requestOptions: RequestOptions(
            path: '/rest/v1/rpc/complete_my_profile',
          ),
          response: Response<dynamic>(
            requestOptions: RequestOptions(
              path: '/rest/v1/rpc/complete_my_profile',
            ),
            statusCode: 403,
          ),
        );
        final Failure writeFailure = NetworkFailure(
          rawError: dioException,
          stackTrace: StackTrace.current,
        );
        final FakeProfileRemoteDataSource remoteDataSource =
            FakeProfileRemoteDataSource()
              ..completionResult = Left(writeFailure);
        final UserProfileRepositoryImplementation repository =
            createProfileRepository(
              remoteDataSource,
              FakeProfileLocalDataSource(),
            );

        final Either<Failure, CompletedUserProfileEntity> result =
            await repository.completeMyProfile(
              userId: 'user-test',
              accessToken: 'synthetic-access-token',
              input: const ProfileSetupInputEntity(
                fullName: 'Test User',
                latitude: 30.1,
                longitude: 31.2,
                imagePath: 'synthetic-image-path',
                imageMimeType: 'image/png',
              ),
              cancelToken: CancelToken(),
            );

        expect(result.isLeft(), isTrue);
        expect(remoteDataSource.deletedPaths, <String>['user-test/avatar.png']);
      },
    );

    test('uncertain timeout does not delete an uploaded object', () async {
      final DioException dioException = DioException(
        requestOptions: RequestOptions(
          path: '/rest/v1/rpc/complete_my_profile',
        ),
        response: Response<dynamic>(
          requestOptions: RequestOptions(
            path: '/rest/v1/rpc/complete_my_profile',
          ),
          statusCode: 408,
        ),
      );
      final Failure writeFailure = NetworkFailure(
        rawError: dioException,
        stackTrace: StackTrace.current,
      );
      final FakeProfileRemoteDataSource remoteDataSource =
          FakeProfileRemoteDataSource()..completionResult = Left(writeFailure);
      final UserProfileRepositoryImplementation repository =
          createProfileRepository(
            remoteDataSource,
            FakeProfileLocalDataSource(),
          );

      final Either<Failure, CompletedUserProfileEntity> result =
          await repository.completeMyProfile(
            userId: 'user-test',
            accessToken: 'synthetic-access-token',
            input: const ProfileSetupInputEntity(
              fullName: 'Test User',
              latitude: 30.1,
              longitude: 31.2,
              imagePath: 'synthetic-image-path',
              imageMimeType: 'image/png',
            ),
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
      expect(remoteDataSource.deletedPaths, isEmpty);
    });

    test('completed profile with a different owner is rejected', () async {
      final FakeProfileRemoteDataSource remoteDataSource =
          FakeProfileRemoteDataSource()
            ..completionResult = Right(
              completedProfileModel(userId: 'other-user'),
            );
      final UserProfileRepositoryImplementation repository =
          createProfileRepository(remoteDataSource);

      final Either<Failure, CompletedUserProfileEntity> result =
          await repository.completeMyProfile(
            userId: 'user-test',
            accessToken: 'synthetic-access-token',
            input: const ProfileSetupInputEntity(
              fullName: 'Test User',
              latitude: 30.1,
              longitude: 31.2,
              imagePath: null,
              imageMimeType: null,
            ),
            cancelToken: CancelToken(),
          );

      expect(result.isLeft(), isTrue);
    });
  });
}

UserProfileRepositoryImplementation createProfileRepository(
  FakeProfileRemoteDataSource remoteDataSource, [
  FakeProfileLocalDataSource? localDataSource,
]) => UserProfileRepositoryImplementation(
  remoteDataSourceAbstraction: remoteDataSource,
  localDataSourceAbstraction: localDataSource ?? FakeProfileLocalDataSource(),
);

CompletedUserProfileModel completedProfileModel({
  String userId = 'user-test',
}) => CompletedUserProfileModel(
  profile: UserProfileModel(
    id: userId,
    fullName: 'Test User',
    imageLink: 'https://images.example.invalid/avatar.png',
  ),
  homeLocation: UserLocationModel(
    id: 'home-test',
    userId: userId,
    name: 'Home',
    latitude: 30.1,
    longitude: 31.2,
  ),
);

class FakeProfileLocalDataSource implements LocalDataSourceAbstraction {
  FakeProfileLocalDataSource({List<String>? events})
    : events = events ?? <String>[];

  final List<String> events;
  Either<Failure, ProfileImageDataModel> imageResult = Right(
    ProfileImageDataModel(
      bytes: Uint8List.fromList(<int>[1, 2, 3]),
      mimeType: 'image/png',
      extension: 'png',
    ),
  );
  int readCalls = 0;

  @override
  Future<Either<Failure, ProfileImageDataModel>> readProfileImage({
    required String imagePath,
    required String mimeType,
  }) async {
    readCalls++;
    events.add('readImage');
    return imageResult;
  }
}

class FakeProfileRemoteDataSource implements RemoteDataSourceAbstraction {
  FakeProfileRemoteDataSource({List<String>? events})
    : events = events ?? <String>[];

  final List<String> events;
  Either<Failure, UserProfileEntity?> profileResult = Right(testProfile());
  Either<Failure, UserLocationEntity?> homeResult = Right(testHome());
  Either<Failure, UploadedAvatarModel> uploadResult = const Right(
    UploadedAvatarModel(
      objectPath: 'user-test/avatar.png',
      publicUrl: 'https://images.example.invalid/avatar.png',
    ),
  );
  Either<Failure, CompletedUserProfileModel> completionResult = Right(
    completedProfileModel(),
  );
  final List<String> deletedPaths = <String>[];
  String? completedName;
  String? completedImageLink;
  int homeCalls = 0;
  int uploadCalls = 0;
  int completeCalls = 0;

  @override
  Future<Either<Failure, UserProfileEntity?>> getMyProfile({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    events.add('profile');
    return profileResult;
  }

  @override
  Future<Either<Failure, UserLocationEntity?>> getHomeLocation({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    events.add('home');
    homeCalls++;
    return homeResult;
  }

  @override
  Future<Either<Failure, UploadedAvatarModel>> uploadAvatar({
    required String userId,
    required Uint8List imageBytes,
    required String mimeType,
    required String extension,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    events.add('uploadAvatar');
    uploadCalls++;
    return uploadResult;
  }

  @override
  Future<Either<Failure, Unit>> deleteAvatar({
    required String objectPath,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    deletedPaths.add(objectPath);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, CompletedUserProfileModel>> completeMyProfile({
    required String fullName,
    required String? imageLink,
    required double latitude,
    required double longitude,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    events.add('completeProfile');
    completeCalls++;
    completedName = fullName;
    completedImageLink = imageLink;
    return completionResult;
  }
}
