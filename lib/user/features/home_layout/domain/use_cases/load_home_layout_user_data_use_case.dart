import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/repository_abstraction/user_profile_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/repository_abstraction/supabase_session_repository_abstraction.dart';

class LoadHomeLayoutUserDataUseCase {
  final SupabaseSessionRepositoryAbstraction
  supabaseSessionRepositoryAbstraction;
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;

  LoadHomeLayoutUserDataUseCase({
    required this.supabaseSessionRepositoryAbstraction,
    required this.userProfileRepositoryAbstraction,
  });

  Future<Either<Failure, CompletedUserProfileEntity?>> call({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, SupabaseSessionEntity?> sessionResult =
        await supabaseSessionRepositoryAbstraction.restoreSession(
          cancelToken: cancelToken,
        );
    if (sessionResult.isLeft()) {
      return Left(
        sessionResult.swap().getOrElse(
          () => throw StateError('Expected a session restore failure'),
        ),
      );
    }
    final SupabaseSessionEntity? session = sessionResult.getOrElse(
      () => throw StateError('Expected a restored session'),
    );
    if (session == null) return const Right(null);
    if (cancelToken.isCancelled) {
      return Left(
        CancelledRequestFailure(
          rawError: StateError('Home profile loading was cancelled'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, UserProfileLookupEntity> profileResult =
        await userProfileRepositoryAbstraction.getMyProfile(
          userId: session.userId,
          accessToken: session.accessToken,
          cancelToken: cancelToken,
        );
    if (cancelToken.isCancelled) {
      return Left(
        CancelledRequestFailure(
          rawError: StateError('Home profile loading was cancelled'),
          stackTrace: StackTrace.current,
        ),
      );
    }
    if (profileResult.isLeft()) {
      return Left(
        profileResult.swap().getOrElse(
          () => throw StateError('Expected profile loading failure'),
        ),
      );
    }
    final UserProfileLookupEntity profileLookup = profileResult.getOrElse(
      () => throw StateError('Expected a profile lookup result'),
    );
    final UserProfileEntity? profile = profileLookup.profile;
    final UserLocationEntity? homeLocation = profileLookup.homeLocation;
    if (profile == null || homeLocation == null) {
      return Left(
        InvalidResponseFailure(
          message: 'The account profile is not complete yet',
          rawError: profileLookup,
          stackTrace: StackTrace.current,
        ),
      );
    }

    return Right(
      CompletedUserProfileEntity(
        profile: profile,
        homeLocation: homeLocation,
      ),
    );
  }
}
