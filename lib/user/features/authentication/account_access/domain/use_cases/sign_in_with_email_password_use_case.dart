import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:email_validator/email_validator.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_supabase_session_repository.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_user_profile_repository.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class SignInWithEmailPasswordUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;
  final SupabaseSessionRepositoryAbstraction
  supabaseSessionRepositoryAbstraction;
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;

  SignInWithEmailPasswordUseCase({
    required this.accountAccessRepositoryAbstraction,
    required this.supabaseSessionRepositoryAbstraction,
    required this.userProfileRepositoryAbstraction,
  });

  Future<Either<Failure, AuthenticatedAccountEntity>> call({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    if (!EmailValidator.validate(normalizedEmail) || password.isEmpty) {
      return Left(
        InvalidArgumentFailure(
          message: 'Enter your email and password',
          rawError: ArgumentError('Email or password was empty or invalid'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, SupabaseSessionEntity> signInResult =
        await accountAccessRepositoryAbstraction.signInWithEmailPassword(
          email: normalizedEmail,
          password: password,
          cancelToken: cancelToken,
        );
    if (signInResult.isLeft()) {
      return Left(
        signInResult.swap().getOrElse(
          () => throw StateError('Expected email sign-in failure'),
        ),
      );
    }

    final SupabaseSessionEntity session = signInResult.getOrElse(
      () => throw StateError('Expected an authenticated Supabase session'),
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
