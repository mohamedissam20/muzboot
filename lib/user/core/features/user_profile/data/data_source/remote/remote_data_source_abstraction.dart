import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/data/models/completed_user_profile_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/uploaded_avatar_model.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';

abstract class RemoteDataSourceAbstraction {
  Future<Either<Failure, UserProfileEntity?>> getMyProfile({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, UserLocationEntity?>> getHomeLocation({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, UploadedAvatarModel>> uploadAvatar({
    required String userId,
    required Uint8List imageBytes,
    required String mimeType,
    required String extension,
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> deleteAvatar({
    required String objectPath,
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, CompletedUserProfileModel>> completeMyProfile({
    required String fullName,
    required String? imageLink,
    required double latitude,
    required double longitude,
    required String accessToken,
    required CancelToken cancelToken,
  });
}
