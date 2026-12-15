import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/data/models/user_profile_model.dart';

import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repository_abstraction/user_profile_repository_abstraction.dart';

class UserProfileRepositoryImplementation
    implements UserProfileRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  UserProfileRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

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
}
