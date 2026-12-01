import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_supabase_session_repository.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_user_profile_repository.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class CompletePasswordRecoveryUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;
  final SupabaseSessionRepositoryAbstraction
  supabaseSessionRepositoryAbstraction;
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;

  CompletePasswordRecoveryUseCase({
    required this.accountAccessRepositoryAbstraction,
    required this.supabaseSessionRepositoryAbstraction,
    required this.userProfileRepositoryAbstraction,
  });

  Future<Either<Failure, AuthenticatedAccountEntity>> call({
    required VerificationChallengeEntity challenge,
    required String code,
    required String newPassword,
    required CancelToken cancelToken,
  }) async {
    if (challenge.purpose != VerificationPurpose.passwordRecovery ||
        !RegExp(r'^\d{4,10}$').hasMatch(code.trim()) ||
        newPassword.length < 8) {
      return Left(
        InvalidArgumentFailure(
          message:
              'Enter a valid code and a password with at least 8 characters',
          rawError: ArgumentError('Password recovery input was invalid'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, SupabaseSessionEntity> verificationResult =
        await accountAccessRepositoryAbstraction.verifyCode(
          challenge: challenge,
          code: code.trim(),
          cancelToken: cancelToken,
        );
    if (verificationResult.isLeft()) {
      return Left(
        verificationResult.swap().getOrElse(
          () => throw StateError('Expected recovery-code failure'),
        ),
      );
    }

    final SupabaseSessionEntity session = verificationResult.getOrElse(
      () => throw StateError('Expected a recovery session'),
    );
    if (!session.hasEmailPasswordIdentity) {
      final Either<Failure, Unit> revokeResult =
          await supabaseSessionRepositoryAbstraction.revokeUnpersistedSession(
            session: session,
          );
      final Failure? cleanupFailure = revokeResult.isLeft()
          ? revokeResult.swap().getOrElse(
              () =>
                  throw StateError('Expected recovery-session cleanup failure'),
            )
          : null;
      return Left(
        OperationNotAllowedFailure(
          message: cleanupFailure == null
              ? 'This account does not use email and password. Sign in with its existing method.'
              : 'This account does not use email and password. Sign in with its existing method; temporary session cleanup could not be confirmed.',
          rawError:
              cleanupFailure?.rawError ??
              StateError('Password recovery is not enabled for this identity'),
          stackTrace: cleanupFailure?.stackTrace ?? StackTrace.current,
        ),
      );
    }

    final Either<Failure, Unit> passwordResult =
        await accountAccessRepositoryAbstraction.updatePassword(
          password: newPassword,
          accessToken: session.accessToken,
          cancelToken: cancelToken,
        );
    if (passwordResult.isLeft()) {
      final Failure failure = passwordResult.swap().getOrElse(
        () => throw StateError('Expected password update failure'),
      );
      await supabaseSessionRepositoryAbstraction.revokeUnpersistedSession(
        session: session,
      );
      return Left(failure);
    }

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
