import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/failures/supabase_failure_mapper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/data/models/completed_user_profile_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/uploaded_avatar_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/user_location_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/user_profile_model.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';

class RemoteDataSourceImplementation implements RemoteDataSourceAbstraction {
  static const String avatarBucket = 'avatars';

  final DioHelper dioHelper;
  final SupabaseRestConfiguration configuration;

  RemoteDataSourceImplementation({
    required this.dioHelper,
    required this.configuration,
  });

  Options jsonOptions() => Options(
    headers: {
      'apikey': configuration.publishableKey,
      'Content-Type': 'application/json',
    },
  );

  Options authenticatedJsonOptions() => Options(
    headers: {
      'apikey': configuration.publishableKey,
      'Content-Type': 'application/json',
    },
  );

  @override
  Future<Either<Failure, UserProfileEntity?>> getMyProfile({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<List<dynamic>>> responseResult =
        await dioHelper.get<List<dynamic>>(
          url: '${configuration.restUrl}/users',
          queryParameters: {
            'select': 'id,full_name,image_link',
            'id': 'eq.$userId',
          },
          accessToken: SpecialAccessToken(accessToken),
          options: authenticatedJsonOptions(),
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      final Failure failure = responseResult.swap().getOrElse(
        () => throw StateError('Expected a profile read failure'),
      );
      return Left(
        SupabaseFailureMapper.mapFailure(
          failure: failure,
          context: SupabaseFailureContext.profile,
        ),
      );
    }

    final Response<List<dynamic>> response = responseResult.getOrElse(
      () => throw StateError('Expected a profile read response'),
    );
    final dynamic responseData = response.data;
    if (responseData is! List<dynamic> || responseData.length > 1) {
      return Left(
        InvalidResponseFailure(
          rawError: responseData,
          stackTrace: StackTrace.current,
        ),
      );
    }
    if (responseData.isEmpty) return const Right(null);

    try {
      final dynamic row = responseData.single;
      if (row is! Map<String, dynamic>) {
        throw const FormatException('Profile row was not an object');
      }
      return Right(UserProfileModel.fromJson(row).toEntity());
    } on FormatException catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: error.message,
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    } on TypeError catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(rawError: error, stackTrace: stackTrace),
      );
    }
  }

  @override
  Future<Either<Failure, UserLocationEntity?>> getHomeLocation({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<List<dynamic>>> responseResult =
        await dioHelper.get<List<dynamic>>(
          url: '${configuration.restUrl}/user_locations',
          queryParameters: {
            'select': 'id,user_id,name,latitude,longitude',
            'user_id': 'eq.$userId',
            'name': 'eq.Home',
          },
          accessToken: SpecialAccessToken(accessToken),
          options: authenticatedJsonOptions(),
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      final Failure failure = responseResult.swap().getOrElse(
        () => throw StateError('Expected a Home location read failure'),
      );
      return Left(
        SupabaseFailureMapper.mapFailure(
          failure: failure,
          context: SupabaseFailureContext.profile,
        ),
      );
    }

    final Response<List<dynamic>> response = responseResult.getOrElse(
      () => throw StateError('Expected a Home location read response'),
    );
    final dynamic responseData = response.data;
    if (responseData is! List<dynamic> || responseData.length > 1) {
      return Left(
        InvalidResponseFailure(
          rawError: responseData,
          stackTrace: StackTrace.current,
        ),
      );
    }
    if (responseData.isEmpty) return const Right(null);

    try {
      final dynamic row = responseData.single;
      if (row is! Map<String, dynamic>) {
        throw const FormatException('Home location row was not an object');
      }
      final UserLocationModel locationModel = UserLocationModel.fromJson(row);
      if (locationModel.userId != userId || locationModel.name != 'Home') {
        throw const FormatException('Home location ownership did not match');
      }
      return Right(locationModel.toEntity());
    } on FormatException catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: error.message,
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    } on TypeError catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(rawError: error, stackTrace: stackTrace),
      );
    }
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
    final Random secureRandom = Random.secure();
    final List<int> randomBytes = [];
    for (int byteIndex = 0; byteIndex < 18; byteIndex++) {
      randomBytes.add(secureRandom.nextInt(256));
    }
    final String randomName = base64Url.encode(randomBytes).replaceAll('=', '');
    final String fileName = '$randomName.$extension';
    final String objectPath = '$userId/$fileName';
    final String encodedPath = objectPath
        .split('/')
        .map(Uri.encodeComponent)
        .join('/');
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.storageUrl}/object/$avatarBucket/$encodedPath',
          data: imageBytes,
          accessToken: SpecialAccessToken(accessToken),
          options: Options(
            headers: {
              'apikey': configuration.publishableKey,
              'Content-Type': mimeType,
              'x-upsert': 'false',
            },
          ),
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      final Failure failure = responseResult.swap().getOrElse(
        () => throw StateError('Expected an avatar upload failure'),
      );
      return Left(
        SupabaseFailureMapper.mapFailure(
          failure: failure,
          context: SupabaseFailureContext.profile,
        ),
      );
    }

    final String publicUrl =
        '${configuration.storageUrl}/object/public/$avatarBucket/$encodedPath';
    return Right(
      UploadedAvatarModel(objectPath: objectPath, publicUrl: publicUrl),
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteAvatar({
    required String objectPath,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .delete<dynamic>(
          url: '${configuration.storageUrl}/object/$avatarBucket',
          data: {
            'prefixes': [objectPath],
          },
          accessToken: SpecialAccessToken(accessToken),
          options: jsonOptions(),
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      return Left(
        responseResult.swap().getOrElse(
          () => throw StateError('Expected an avatar cleanup failure'),
        ),
      );
    }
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
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.restUrl}/rpc/complete_my_profile',
          data: {
            'full_name_input': fullName,
            'image_link_input': imageLink,
            'latitude_input': latitude,
            'longitude_input': longitude,
          },
          accessToken: SpecialAccessToken(accessToken),
          options: jsonOptions(),
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      final Failure failure = responseResult.swap().getOrElse(
        () => throw StateError('Expected a profile completion failure'),
      );
      return Left(
        SupabaseFailureMapper.mapFailure(
          failure: failure,
          context: SupabaseFailureContext.profile,
        ),
      );
    }

    final Response<dynamic> response = responseResult.getOrElse(
      () => throw StateError('Expected a profile completion response'),
    );
    try {
      final dynamic responseData = response.data;
      if (responseData is! Map<String, dynamic>) {
        throw const FormatException('Profile completion response was invalid');
      }
      return Right(CompletedUserProfileModel.fromJson(responseData));
    } on FormatException catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: error.message,
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    } on TypeError catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(rawError: error, stackTrace: stackTrace),
      );
    }
  }
}
