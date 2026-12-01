import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_supabase_session_repository.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_user_profile_repository.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class CompleteOAuthSignInUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;
  final SupabaseSessionRepositoryAbstraction
  supabaseSessionRepositoryAbstraction;
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;

  CompleteOAuthSignInUseCase({
    required this.accountAccessRepositoryAbstraction,
    required this.supabaseSessionRepositoryAbstraction,
    required this.userProfileRepositoryAbstraction,
  });

  Future<Either<Failure, AuthenticatedAccountEntity>> call({
    required OAuthCallbackEntity callback,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, SupabaseSessionEntity> exchangeResult =
        await accountAccessRepositoryAbstraction.completeOAuthSignIn(
          callback: callback,
          cancelToken: cancelToken,
        );
    if (exchangeResult.isLeft()) {
      return Left(
        exchangeResult.swap().getOrElse(
          () => throw StateError('Expected OAuth exchange failure'),
        ),
      );
    }

    final SupabaseSessionEntity session = exchangeResult.getOrElse(
      () => throw StateError('Expected an OAuth session'),
    );
    final Either<Failure, UserProfileLookupEntity> profileResult =
        await userProfileRepositoryAbstraction.getMyProfile(
          userId: session.userId,
          accessToken: session.accessToken,
          cancelToken: cancelToken,
        );
    if (profileResult.isLeft()) {
      await supabaseSessionRepositoryAbstraction.revokeUnpersistedSession(
        session: session,
      );
      return Left(
        profileResult.swap().getOrElse(
          () => throw StateError('Expected profile lookup failure'),
        ),
      );
    }

    final Either<Failure, Unit> persistResult =
        await supabaseSessionRepositoryAbstraction.persistSession(
          session: session,
          cancelToken: cancelToken,
        );
    if (persistResult.isLeft()) {
      return Left(
        persistResult.swap().getOrElse(
          () => throw StateError('Expected secure session persistence failure'),
        ),
      );
    }

    return Right(
      AuthenticatedAccountEntity(
        userId: session.userId,
        profileLookup: profileResult.getOrElse(
          () => throw StateError('Expected profile lookup result'),
        ),
      ),
    );
  }
}
