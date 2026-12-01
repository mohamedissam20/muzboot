import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_supabase_session_repository.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_user_profile_repository.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class RestoreAccountAccessUseCase {
  final SupabaseSessionRepositoryAbstraction
  supabaseSessionRepositoryAbstraction;
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;

  RestoreAccountAccessUseCase({
    required this.supabaseSessionRepositoryAbstraction,
    required this.userProfileRepositoryAbstraction,
  });

  Future<Either<Failure, AccountAccessResolutionEntity>> call({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, SupabaseSessionEntity?> sessionResult =
        await supabaseSessionRepositoryAbstraction.restoreSession(
          cancelToken: cancelToken,
        );
    if (sessionResult.isLeft()) {
      return Left(
        sessionResult.swap().getOrElse(
          () => throw StateError('Expected session restore failure'),
        ),
      );
    }

    final SupabaseSessionEntity? session = sessionResult.getOrElse(() => null);
    if (session == null) {
      return const Right(
        AccountAccessResolutionEntity(authenticatedAccount: null),
      );
    }

    final Either<Failure, UserProfileLookupEntity> profileResult =
        await userProfileRepositoryAbstraction.getMyProfile(
          userId: session.userId,
          accessToken: session.accessToken,
          cancelToken: cancelToken,
        );
    if (profileResult.isLeft()) {
      return Left(
        profileResult.swap().getOrElse(
          () => throw StateError('Expected profile lookup failure'),
        ),
      );
    }

    return Right(
      AccountAccessResolutionEntity(
        authenticatedAccount: AuthenticatedAccountEntity(
          userId: session.userId,
          profileLookup: profileResult.getOrElse(
            () => throw StateError('Expected profile lookup result'),
          ),
        ),
      ),
    );
  }
}
