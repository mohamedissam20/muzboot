import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/repository_abstraction/user_profile_repository_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/domain/repository_abstraction/relied_supabase_session_repository.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class CompleteMyProfileUseCase {
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;
  final SupabaseSessionRepositoryAbstraction
  supabaseSessionRepositoryAbstraction;

  CompleteMyProfileUseCase({
    required this.userProfileRepositoryAbstraction,
    required this.supabaseSessionRepositoryAbstraction,
  });

  Future<Either<Failure, CompletedUserProfileEntity>> call({
    required ProfileSetupInputEntity input,
    required CancelToken cancelToken,
  }) async {
    final String fullName = input.fullName.trim();
    if (fullName.isEmpty || fullName.length > 120) {
      return Left(
        InvalidArgumentFailure(
          message: 'Enter a name that is between 1 and 120 characters',
          rawError: ArgumentError.value(input.fullName, 'fullName'),
          stackTrace: StackTrace.current,
        ),
      );
    }
    if (!input.latitude.isFinite ||
        input.latitude < -90 ||
        input.latitude > 90 ||
        !input.longitude.isFinite ||
        input.longitude < -180 ||
        input.longitude > 180) {
      return Left(
        InvalidArgumentFailure(
          message: 'Choose a valid Home location from the map',
          rawError: ArgumentError('Invalid Home coordinates'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, SupabaseSessionEntity> sessionResult =
        await supabaseSessionRepositoryAbstraction.getValidSession(
          cancelToken: cancelToken,
        );
    if (sessionResult.isLeft()) {
      return Left(
        sessionResult.swap().getOrElse(
          () => throw StateError('Expected active-session failure'),
        ),
      );
    }

    final SupabaseSessionEntity session = sessionResult.getOrElse(
      () => throw StateError('Expected the active Supabase session'),
    );
    return await userProfileRepositoryAbstraction.completeMyProfile(
      userId: session.userId,
      accessToken: session.accessToken,
      input: ProfileSetupInputEntity(
        fullName: fullName,
        latitude: input.latitude,
        longitude: input.longitude,
        imagePath: input.imagePath,
        imageMimeType: input.imageMimeType,
      ),
      cancelToken: cancelToken,
    );
  }
}
