import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/data/models/completed_user_profile_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/profile_image_data_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/uploaded_avatar_model.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/repository_abstraction/user_profile_repository_abstraction.dart';

class UserProfileRepositoryImplementation
    implements UserProfileRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;
  final LocalDataSourceAbstraction localDataSourceAbstraction;

  UserProfileRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
    required this.localDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, UserProfileLookupEntity>> getMyProfile({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, UserProfileEntity?> profileResult =
        await remoteDataSourceAbstraction.getMyProfile(
          userId: userId,
          accessToken: accessToken,
          cancelToken: cancelToken,
        );
    if (profileResult.isLeft()) {
      return Left(
        profileResult.swap().getOrElse(
          () => throw StateError('Expected a profile-read failure'),
        ),
      );
    }

    final UserProfileEntity? profile = profileResult.getOrElse(() => null);
    if (profile == null) {
      return const Right(
        UserProfileLookupEntity(profile: null, homeLocation: null),
      );
    }
    if (profile.id != userId) {
      return Left(
        InvalidResponseFailure(
          message: 'The returned profile did not match the signed-in user',
          rawError: StateError('Supabase profile owner did not match'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, UserLocationEntity?> homeResult =
        await remoteDataSourceAbstraction.getHomeLocation(
          userId: userId,
          accessToken: accessToken,
          cancelToken: cancelToken,
        );
    if (homeResult.isLeft()) {
      return Left(
        homeResult.swap().getOrElse(
          () => throw StateError('Expected a Home-location failure'),
        ),
      );
    }

    final UserLocationEntity? homeLocation = homeResult.getOrElse(() => null);
    return Right(
      UserProfileLookupEntity(profile: profile, homeLocation: homeLocation),
    );
  }

  @override
  Future<Either<Failure, CompletedUserProfileEntity>> completeMyProfile({
    required String userId,
    required String accessToken,
    required ProfileSetupInputEntity input,
    required CancelToken cancelToken,
  }) async {
    final String? imagePath = input.imagePath;
    final String? imageMimeType = input.imageMimeType;
    if ((imagePath == null) != (imageMimeType == null)) {
      return Left(
        InvalidArgumentFailure(
          message: 'The selected profile image is incomplete',
          rawError: StateError('Profile image path and MIME type must match'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    UploadedAvatarModel? uploadedAvatar;
    String? imageLink;
    if (imagePath != null && imageMimeType != null) {
      final Either<Failure, ProfileImageDataModel> imageResult =
          await localDataSourceAbstraction.readProfileImage(
            imagePath: imagePath,
            mimeType: imageMimeType,
          );
      if (imageResult.isLeft()) {
        return Left(
          imageResult.swap().getOrElse(
            () => throw StateError('Expected a local-image failure'),
          ),
        );
      }

      final ProfileImageDataModel imageData = imageResult.getOrElse(
        () => throw StateError('Expected profile image bytes'),
      );
      final Either<Failure, UploadedAvatarModel> uploadResult =
          await remoteDataSourceAbstraction.uploadAvatar(
            userId: userId,
            imageBytes: imageData.bytes,
            mimeType: imageData.mimeType,
            extension: imageData.extension,
            accessToken: accessToken,
            cancelToken: cancelToken,
          );
      if (uploadResult.isLeft()) {
        return Left(
          uploadResult.swap().getOrElse(
            () => throw StateError('Expected an avatar-upload failure'),
          ),
        );
      }

      uploadedAvatar = uploadResult.getOrElse(
        () => throw StateError('Expected uploaded avatar metadata'),
      );
      imageLink = uploadedAvatar.publicUrl;
    }

    final Either<Failure, CompletedUserProfileModel> completionResult =
        await remoteDataSourceAbstraction.completeMyProfile(
          fullName: input.fullName.trim(),
          imageLink: imageLink,
          latitude: input.latitude,
          longitude: input.longitude,
          accessToken: accessToken,
          cancelToken: cancelToken,
        );
    if (completionResult.isLeft()) {
      final Failure originalFailure = completionResult.swap().getOrElse(
        () => throw StateError('Expected a profile-completion failure'),
      );
      if (uploadedAvatar != null &&
          isDefinitiveRejectedProfileWrite(originalFailure)) {
        final CancelToken cleanupToken = CancelToken();
        try {
          await remoteDataSourceAbstraction.deleteAvatar(
            objectPath: uploadedAvatar.objectPath,
            accessToken: accessToken,
            cancelToken: cleanupToken,
          );
        } finally {
          cleanupToken.cancel();
        }
      }
      return Left(originalFailure);
    }

    final CompletedUserProfileModel completedProfileModel = completionResult
        .getOrElse(() => throw StateError('Expected completed profile data'));
    final CompletedUserProfileEntity completedProfile = completedProfileModel
        .toEntity();
    if (completedProfile.profile.id != userId ||
        completedProfile.homeLocation.userId != userId ||
        completedProfile.homeLocation.name != 'Home') {
      return Left(
        InvalidResponseFailure(
          message: 'The completed profile did not match the signed-in user',
          rawError: StateError('Completed profile ownership did not match'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    if (uploadedAvatar != null &&
        completedProfile.profile.imageLink != uploadedAvatar.publicUrl) {
      final CancelToken cleanupToken = CancelToken();
      try {
        await remoteDataSourceAbstraction.deleteAvatar(
          objectPath: uploadedAvatar.objectPath,
          accessToken: accessToken,
          cancelToken: cleanupToken,
        );
      } finally {
        cleanupToken.cancel();
      }
    }

    return Right(completedProfile);
  }

  bool isDefinitiveRejectedProfileWrite(Failure failure) {
    final Object? rawError = failure.rawError;
    if (rawError is! DioException) return false;
    final int? statusCode = rawError.response?.statusCode;
    return statusCode != null &&
        statusCode >= 400 &&
        statusCode < 500 &&
        statusCode != 408;
  }
}
