import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/data/models/location_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/user_profile_model.dart';

import '../../domain/entities/gender_type.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repository_abstraction/user_profile_repository_abstraction.dart';

class UserProfileRepositoryImplementation
    implements UserProfileRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  UserProfileRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> saveBasicInfo({
    required String firstname,
    required String lastname,
    required int age,
    required GenderType gender,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .saveBasicInfo(
          firstname: firstname,
          lastname: lastname,
          age: age,
          gender: gender.name,
          cancelToken: cancelToken,
        );
    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a basic-information save failure'),
        ),
      );
    }

    final Response response = result.getOrElse(
      () => throw StateError('Expected a basic-information response'),
    );
    final Failure? failure = validateSuccessResponse(response);
    if (failure != null) return Left(failure);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> skipBasicInfo({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .skipBasicInfo(cancelToken: cancelToken);
    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a basic-information skip failure'),
        ),
      );
    }

    final Response response = result.getOrElse(
      () => throw StateError('Expected a basic-information skip response'),
    );
    final Failure? failure = validateSuccessResponse(response);
    if (failure != null) return Left(failure);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, LocationEntity>> saveLocation({
    required double latitude,
    required double longitude,
    required String name,
    required String written,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .saveLocation(
          latitude: latitude,
          longitude: longitude,
          name: name,
          written: written,
          cancelToken: cancelToken,
        );
    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a location save failure'),
        ),
      );
    }

    final Response response = result.getOrElse(
      () => throw StateError('Expected a location response'),
    );
    try {
      final Object? responseData = response.data;
      if (responseData is! Map || responseData['success'] != true) {
        throw const FormatException(
          'The location save response did not report success',
        );
      }
      final Object? location = responseData['location'];
      if (location is! Map) {
        throw const FormatException(
          'The location save response is missing the saved location',
        );
      }
      final LocationModel locationModel = LocationModel.fromJson(
        Map<String, dynamic>.from(location),
      );
      return Right(locationModel.toEntity());
    } catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: 'The server returned an invalid saved location.',
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> skipLocation({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .skipLocation(cancelToken: cancelToken);
    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a location skip failure'),
        ),
      );
    }

    final Response response = result.getOrElse(
      () => throw StateError('Expected a location skip response'),
    );
    final Failure? failure = validateSuccessResponse(response);
    if (failure != null) return Left(failure);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, UserProfileEntity?>> getUserProfile({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .getUserProfile(cancelToken: cancelToken);
    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a profile loading failure'),
        ),
      );
    }

    final Response response = result.getOrElse(
      () => throw StateError('Expected a profile response'),
    );
    try {
      final Object? responseData = response.data;
      if (responseData is! Map || responseData['success'] != true) {
        throw const FormatException('The profile response is malformed');
      }
      final Object? profile = responseData['profile'];
      if (profile == null) return const Right(null);
      if (profile is! Map) {
        throw const FormatException('The profile response is malformed');
      }
      final UserProfileModel userProfileModel = UserProfileModel.fromJson(
        Map<String, dynamic>.from(profile),
      );
      return Right(userProfileModel.toEntity());
    } catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: 'The server returned an invalid user profile.',
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  Failure? validateSuccessResponse(Response response) {
    final Object? responseData = response.data;
    if (responseData is Map && responseData['success'] == true) return null;

    return InvalidResponseFailure(
      message: 'The server returned an invalid profile update response.',
      rawError: responseData ?? const FormatException('Missing response body'),
      stackTrace: StackTrace.current,
    );
  }
}
