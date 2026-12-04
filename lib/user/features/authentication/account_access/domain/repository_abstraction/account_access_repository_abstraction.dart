import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

abstract class AccountAccessRepositoryAbstraction {
  Future<Either<Failure, String?>> getRememberedEmail();

  Future<Either<Failure, Unit>> setRememberedEmail({required String? email});

  Future<Either<Failure, VerificationChallengeEntity>> signUpWithEmail({
    required String email,
    required String password,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, VerificationChallengeEntity>> requestPhoneOtp({
    required String phone,
    required bool createUser,
    required String countryCode,
    required String countryKey,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, SupabaseSessionEntity>> signInWithEmailPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, SupabaseSessionEntity>> verifyCode({
    required VerificationChallengeEntity challenge,
    required String code,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> resendCode({
    required VerificationChallengeEntity challenge,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, OAuthAuthorizationRequestEntity>> startOAuthSignIn({
    required OAuthProvider provider,
    required String redirectUri,
  });

  Future<Either<Failure, SupabaseSessionEntity>> completeOAuthSignIn({
    required OAuthCallbackEntity callback,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> cancelOAuthSignIn();

  Future<Either<Failure, Unit>> requestPasswordRecovery({
    required String email,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> updatePassword({
    required String password,
    required String accessToken,
    required CancelToken cancelToken,
  });
}
